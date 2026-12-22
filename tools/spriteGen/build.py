"""Draws a mob with LibreSprite from its script here, into concept/mobs/sprites: the layered .ase, a sheet and a 4x gif.
Run from the repository root: python3 tools/spriteGen/build.py bombardier-beetle

LibreSprite can't add layers or frames without its window, so this first writes an empty .ase that has them, and the
script fills it in. Redrawing replaces the .ase: once you edit one by hand, stop running this for it."""
import os, struct, subprocess, sys, tempfile, zlib

APP = "/Applications/libresprite.app/Contents/MacOS/libresprite"
MOBS = {
    "bombardier-beetle": dict(
        w=240, h=100,
        layers="jet legsFar pod mouth belly chest shell head feelers legsNear eye".split(),  # the same as "order" in the script
        ms=[90] * 6 + [120, 120, 160, 60, 140] + [70, 80, 80, 110, 140],
        tags=[("walk", 0, 5), ("aim", 6, 10), ("fire", 11, 15)]),
}

def blank(path, w, h, layers, ms, tags):
    text = lambda s: struct.pack("<H", len(s)) + s.encode()
    chunk = lambda kind, d: struct.pack("<IH", len(d) + 6, kind) + d
    pixels, body = zlib.compress(b"\0" * (w * h * 4)), b""
    for f, d in enumerate(ms):
        c = []
        if f == 0:
            c = [chunk(0x2004, struct.pack("<HHHHHHB3x", 3, 0, 0, 0, 0, 0, 255) + text(n)) for n in layers]
            c.append(chunk(0x2018, struct.pack("<H8x", len(tags)) + b"".join(
                struct.pack("<HHB8x3sx", a, b, 0, b"\x60\x90\xc0") + text(n) for n, a, b in tags)))
        c += [chunk(0x2005, struct.pack("<HhhBH7x", i, 0, 0, 255, 2) + struct.pack("<HH", w, h) + pixels) for i in range(len(layers))]
        c = (len(c), b"".join(c))
        body += struct.pack("<IHHH2xI", len(c[1]) + 16, 0xF1FA, c[0], d, 0) + c[1]
    head = struct.pack("<IHHHHHIHIIB3xHBB", 128 + len(body), 0xA5E0, len(ms), w, h, 32, 1, 100, 0, 0, 0, 0, 1, 1)
    with open(path, "wb") as out:
        out.write(head.ljust(128, b"\0") + body)

def run(cwd, *args):
    r = subprocess.run([APP, "-b", *args], cwd=cwd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=30)
    return r.stdout + r.stderr

name = sys.argv[1]
mob, here = MOBS[name], os.path.dirname(os.path.abspath(__file__))
out = os.path.join(here, "../../concept/mobs/sprites", name)
with tempfile.TemporaryDirectory() as tmp:
    blank(os.path.join(tmp, "blank.ase"), **mob)
    log = run(tmp, "blank.ase", "--script", os.path.join(here, name + ".js"))
    made = os.path.join(tmp, "sprite.ase")
    if not os.path.exists(made):
        sys.exit("the script drew nothing:\n" + log)
    with open(made, "rb") as a, open(out + ".ase", "wb") as b:
        b.write(a.read())
run(None, out + ".ase", "--sheet", out + ".png", "--sheet-type", "rows", "--sheet-width", str(mob["w"] * 4))
run(None, out + ".ase", "--scale", "4", "--save-as", out + ".gif")
print("wrote", os.path.normpath(out) + ".ase, .png and .gif")

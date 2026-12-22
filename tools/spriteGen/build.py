"""Draws a mob with LibreSprite from its script here: a layered .ase to open and edit there, and the sheet it makes.
Run from the repository root: python3 tools/spriteGen/build.py [name...]; with no name, all of them.

LibreSprite can't add layers or frames without its window, so this first writes an empty .ase that has them, and the
script fills it in. Redrawing replaces the .ase: once you edit one by hand, stop running this for it."""
import os, struct, subprocess, sys, tempfile, zlib

APP = "/Applications/libresprite.app/Contents/MacOS/libresprite"
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))

# out: where the .ase and .png go. size: the cell; origin: in it, as the game's code has it. layers: bottom first.
# tags: each animation's frames and how long one lasts (ms). The game counts frames from 1, in this order.
# rows: how many files the script saves, one after another in the sheet: Tock with 0 to 3 plates, the frog without and
# with its throat puffed. wide: this many frames across, instead of all of a file's
MOBS = {
    "bombardier-beetle": dict(
        out="concept/mobs/sprites/bombardier-beetle", size=(240, 100), origin=(160, 88), wide=4, gif=True,
        layers="jet legsFar pod mouth belly chest shell head feelers legsNear eye",
        tags=[("walk", 6, 90), ("aim", 5, 120), ("fire", 5, 90)]),
    "fly": dict(
        out="sprites/enemies/fly", size=(44, 44), origin=(22, 25),
        layers="wingFar legsFar legsNear abdomen thorax head eye wingNear",
        tags=[("fly", 4, 22), ("aim", 4, 22), ("tired", 4, 22), ("caught", 1, 130), ("dart", 2, 40), ("sit", 2, 400), ("rub", 4, 80), ("wary", 2, 90)]),
    "beetle": dict(
        out="sprites/enemies/beetle", size=(80, 60), origin=(40, 54),
        layers="legsFar belly wings feelers head eye neck shell spots legsNear",
        tags=[("crawl", 8, 45), ("dazed", 4, 150), ("back", 4, 70), ("raise", 3, 40), ("scrape", 4, 75), ("charge", 6, 45), ("skid", 1, 500)]),
    "skater": dict(
        out="sprites/cradlewood/skater", size=(260, 90), origin=(120, 70),
        layers="legsFar abdomen chest cape feelers head eye lance arm legsNear",
        tags=[("glide", 8, 100), ("rest", 2, 400), ("dip", 1, 450), ("windup", 2, 60), ("lunge", 1, 300), ("lance", 1, 100)]),
    "bagling": dict(
        out="sprites/cradlewood/bagling", size=(120, 130), origin=(60, 40),
        layers="bag silk body feelers head eyes arm",
        tags=[("hang", 4, 260), ("drop", 1, 300), ("dazed", 6, 120)]),
    # the first 73 frames, then the attacks, whose frames the tongue's boxes in sprites/player/frog.lua go by
    "frog": dict(
        out="sprites/player/frog", size=(176, 168), origin=(80, 102), wide=16, rows=2,
        layers="smear armBack legBack body puff legFront eye armFront wrap tongue",
        tags=[("idle", 11, 155), ("run", 16, 31), ("rise", 5, 54), ("apex", 3, 57), ("fall", 8, 42), ("land", 5, 32), ("wall", 4, 60)]
        + [(d, 4, 40) for d in ("dash", "dashUpForward", "dashUp", "dashDownForward", "dashDown")] + [("dead", 1, 500)]
        + [(kind + " " + d, n, 40) for kind, n in (("swipe", 7), ("poke", 4)) for d in ("forward", "upForward", "up", "downForward", "down")]),
    "tock": dict(
        out="sprites/enemies/tock", size=(240, 132), origin=(114, 112), rows=4,
        layers="legsFar belly shell neck feelers head eye plate1 plate2 plate3 legsNear keys",
        tags=[("stand", 4, 170), ("sleep", 1, 500), ("claw", 2, 200), ("brace", 2, 80), ("run", 8, 45), ("dazed", 4, 200), ("back", 4, 80),
              ("bent", 1, 500), ("air", 1, 300), ("land", 1, 500), ("coil", 1, 400), ("dead", 1, 800)]),
}

# the places: what grows, hangs and stands in them. libs/decor.lua counts their frames in this order
def each(ms, frames, *names):
    return [(name, frames, ms) for name in names]
PLACES = {
    "flora": dict(
        out="sprites/places/flora", size=(96, 96), origin=(48, 72), wide=16,
        layers="back stem leaf bloom",
        tags=each(120, 4, *("%s %d" % (k, n + 1) for k, count in (
            ("lampwort", 2), ("glowcap", 2), ("cap", 2), ("airplant", 2), ("fern", 3), ("flower", 3), ("twigs", 3), ("stub", 2), ("wicker", 2),
            ("edge", 2), ("cover", 3), ("willow fern", 2), ("willow twigs", 3), ("willow edge", 2), ("lichen", 3)) for n in range(count)))),
    "shelf": dict(
        out="sprites/places/shelf", size=(64, 56), origin=(16, 10),
        layers="twig bough back leaf", tags=each(200, 5, "oak", "willow", "bare")),
    "trail": dict(
        out="sprites/places/trail", size=(72, 112), origin=(36, 6), wide=8,
        layers="back leaf", tags=each(120, 4, "willow 1", "willow 2", "willow 3", "lichen 1", "lichen 2")),
    "thorns": dict(
        out="sprites/places/thorns", size=(200, 200), origin=(100, 100), wide=9,
        layers="far cane hook", tags=each(200, 3, *("%s %d" % (d, n) for d in ("floor", "ceiling", "wall") for n in (1, 2, 3)))),
    "hanging": dict(
        out="sprites/places/hanging", size=(64, 72), origin=(32, 10),
        layers="inside light cage top", tags=each(180, 4, "pod", "cage")),
    "bough": dict(
        out="sprites/places/bough", size=(152, 112), origin=(76, 22),
        layers="twig bough leaf", tags=each(200, 3, "snag", "wall")),
    "gates": dict(
        out="sprites/places/gates", size=(144, 144), origin=(72, 132),
        layers="hole wood reed", tags=each(200, 1, "sealed", "open", "tied", "broom", "board", "threads 1", "threads 2")),
    # libs/obstacle.lua counts these
    "obstacles": dict(
        out="sprites/places/obstacles", size=(176, 160), origin=(88, 40), wide=8,
        layers="back wood moss", tags=each(200, 1, *(wood + thing for wood in ("", "grey ") for thing in (
            "log", "trunk", "stump 1", "stump 2", "stump 3", "swinging", "bole", "drifting"))) + each(120, 4, "leaf", "willow leaf")
        + [(wood + thing, n, 100) for wood in ("", "grey ") for thing, n in (("ram", 1), ("rollers", 4), ("hub", 1), ("wheel log", 1))]
        + [("flower", 3, 300), ("cap", 2, 200)]),
    "shrine": dict(
        out="sprites/shrine/lantern", size=(96, 128), origin=(68, 20),
        layers="post plants rope inside weave", tags=each(200, 1, "post", "empty", "dim") + [("lit", 4, 160)]),
    "cradle": dict(
        out="sprites/cradlewood/cradle", size=(96, 100), origin=(48, 16),
        layers="inside weave rim knot", tags=each(200, 1, "tied", "open")),
}
for place in PLACES.values():
    place["with"] = "swamp"
MOBS.update(PLACES)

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
    r = subprocess.run([APP, "-b", *args], cwd=cwd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=60)
    return r.stdout + r.stderr

def build(name):
    mob, here = MOBS[name], os.path.dirname(os.path.abspath(__file__))
    (w, h), layers, out = mob["size"], mob["layers"].split(), os.path.join(ROOT, mob["out"])
    ms, tags = [], []
    for tag, n, each in mob["tags"]:
        tags.append((tag, len(ms), len(ms) + n - 1))
        ms += [each] * n
    with tempfile.TemporaryDirectory() as tmp:
        blank(os.path.join(tmp, "blank.ase"), w, h, layers, ms, tags)
        with open(os.path.join(tmp, "draw.js"), "w") as js:
            js.write("var W = %d, H = %d, OX = %d, OY = %d, LAYERS = %s;\n" % (w, h, *mob["origin"], layers))
            for part in ["kit.js"] + [mob["with"] + ".js"] * ("with" in mob) + [name + ".js"]:
                with open(os.path.join(here, part)) as f:
                    js.write(f.read())
        log = run(tmp, "blank.ase", "--script", "draw.js")
        if os.environ.get("SHOW"):
            print(log)
        if "drew %d" % len(ms) not in log:
            sys.exit(name + ": the script did not draw its %d frames:\n%s" % (len(ms), log))
        with open(os.path.join(tmp, "sprite.ase"), "rb") as a, open(out + ".ase", "wb") as b:
            b.write(a.read())
        files = ["less%d.ase" % i for i in range(mob.get("rows", 1) - 1, 0, -1)] + ["sprite.ase"]
        run(tmp, *files, "--sheet", out + ".png", "--sheet-type", "rows", "--sheet-width", str(w * mob.get("wide", len(ms))))
        if mob.get("gif"):
            run(tmp, "sprite.ase", "--scale", "4", "--save-as", out + ".gif")
    with open(out + ".png", "rb") as png:
        print(name, len(ms), "frames, sheet %dx%d" % struct.unpack(">II", png.read(24)[16:]))

for name in sys.argv[1:] or MOBS:
    build(name)

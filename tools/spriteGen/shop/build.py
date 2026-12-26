"""Draws the snail's shop: everything in it that moves, picture by picture.   python3 tools/spriteGen/shop/build.py
Needs node, Pillow and numpy. It takes about a minute, and writes sprites/shop/: a file of pictures for each thing, and pictures.lua, which says what is
in them. libs/pictures.lua reads both.

These would be 150 MB of colors on the graphics card, so a pixel is one byte, a number in the thing's own list of colors. The files are
those bytes, packed (zlib): pages of pictures of one size, in rows."""
import json, os, subprocess, sys, tempfile, zlib
from concurrent.futures import ThreadPoolExecutor
from multiprocessing import Pool
import numpy as np

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "../../../sprites/shop"))
AT_ONCE = os.cpu_count() or 4
PAGE = 2048  # pixels across and down, at most
MS = 100     # one picture

SNAIL = (540, 310, 270, 290)
# what draw.js draws: width, height, origin and how many. As there
DRAWN = dict(idle=SNAIL + (64,), open=SNAIL + (51,), bye=SNAIL + (59,), settle=SNAIL + (28,), tent=(400, 310, 200, 290, 64), tall=(232, 250, 70, 244, 64),
    mid=(170, 170, 115, 164, 64), small=(86, 102, 42, 96, 64), rootsA=(170, 210, 85, 250, 64), rootsB=(210, 130, 105, 250, 64), rootsC=(120, 250, 60, 250, 64),
    pond=(184, 96, 92, 8, 64), bub=(184, 96, 92, 8, 64), veil=(184, 96, 92, 8, 1), face=(144, 16, 72, 7, 64), pads=(130, 14, 62, 7, 64), rim=(210, 44, 105, 14, 64),
    ribs=(960, 640, 0, 449, 1), bundles=(104, 64, 52, 58, 1))
SWINGS = ("tall", "mid", "small")                                                   # a stripe that passes by on these is movement, not flicker
STEADY = SWINGS + ("tent", "rootsA", "rootsB", "rootsC", "pond", "pads", "rim")
# the files: what they are put together from, bottom first, and how much of each can be seen
FILES = dict(idle=["idle"], open=["open"], bye=["bye"], settle=["settle"], tent=["tent"], tall=["tall"], mid=["mid"], small=["small"], rootsA=["rootsA"],
    rootsB=["rootsB"], rootsC=["rootsC"], ribs=["ribs"], bundles=["bundles"], pond=["pond", "bub"], veil=[("veil", 48)], water=[("face", 225), "pads", "rim"])
tmp = None

def load(name, folder):
    w, h, _, _, n = DRAWN[name]
    return np.stack([np.fromfile(f"{folder}/{name}{f}.rgba", np.uint32) for f in range(n)]).reshape(n, h, w)

def lone(mask):
    """only the single loose pixels of a mask"""
    g = np.pad(mask.astype(np.uint8), 1)
    near = sum(np.roll(g, (a, b), (0, 1)) for a in (-1, 0, 1) for b in (-1, 0, 1))
    return mask & (near[1:-1, 1:-1] <= 2)

def steady(name, a):
    """a pixel that changes for a picture or two and then changes back is flicker, not movement: it is left as it was"""
    fast, n = name in SWINGS, len(a)
    for _ in range(1 if fast else 2):
        for long in (1,) if fast else (1, 2):
            for f in range(n):
                before, after = a[f - 1], a[(f + long) % n]
                same = before == after
                for j in range(long):
                    now = a[(f + j) % n]
                    m = same & (now != before)
                    if fast: m = lone(m)
                    now[m] = before[m]
    return a

def pack(job):
    name, folder = job
    parts = [(p, 255) if isinstance(p, str) else p for p in FILES[name]]
    left, up = max(DRAWN[p][2] for p, _ in parts), max(DRAWN[p][3] for p, _ in parts)
    right, down = max(DRAWN[p][0] - DRAWN[p][2] for p, _ in parts), max(DRAWN[p][1] - DRAWN[p][3] for p, _ in parts)
    n = DRAWN[parts[0][0]][4]
    all = np.zeros((n, up + down, left + right), np.uint32)
    for p, alpha in parts:
        a = load(p, folder)
        if p in STEADY: a = steady(p, a)
        w, h, ox, oy, _ = DRAWN[p]
        there = a >> 24 > 0
        a = a & 0xFFFFFF | alpha << 24
        spot = all[:, up - oy:up - oy + h, left - ox:left - ox + w]
        spot[there] = a[there]
    ys, xs = np.nonzero((all >> 24).any(0))
    x0, x1, y0, y1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    all = all[:, y0:y1, x0:x1]
    colors, index = np.unique(all, return_inverse=True)
    assert colors[0] == 0 and len(colors) <= 256, f"{name}: {len(colors)} colors"
    index = index.reshape(all.shape).astype(np.uint8)
    w, h = int(x1 - x0), int(y1 - y0)
    across, down = min(n, PAGE // w), PAGE // h
    pages = []
    for start in range(0, n, across * down):
        some = index[start:start + across * down]
        page = np.zeros((-(-len(some) // across) * h, across * w), np.uint8)
        for i, one in enumerate(some): page[i // across * h:(i // across + 1) * h, i % across * w:(i % across + 1) * w] = one
        pages.append(page.tobytes())
    with open(f"{OUT}/{name}.pics", "wb") as f: f.write(zlib.compress(b"".join(pages), 9))
    glows = [json.load(open(f"{folder}/{parts[0][0]}{f}.json")) for f in range(n)]
    say = f'  {name} = {{ n = {n}, w = {w}, h = {h}, x = {int(left - x0)}, y = {int(up - y0)}, across = {across}, down = {down},\n    colors = "' + " ".join(
        "%02x%02x%02x%02x" % (c & 255, c >> 8 & 255, c >> 16 & 255, c >> 24) for c in map(int, colors)) + '"'
    if any(glows): say += ",\n    glows = { " + ", ".join("{ " + ", ".join("{ %.1f, %.1f, %d }" % tuple(g) for g in l) + " }" for l in glows) + " }"
    return say + " },\n"

if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as folder:
        jobs = [(name, i, min(AT_ONCE, d[4])) for name, d in DRAWN.items() for i in range(min(AT_ONCE, d[4]))]
        with ThreadPoolExecutor(AT_ONCE) as pool:
            list(pool.map(lambda j: subprocess.run(["node", HERE + "/draw.js", j[0], str(j[1]), str(j[2]), folder], check=True), jobs))
        with Pool(min(3, AT_ONCE)) as pool: said = pool.map(pack, [(name, folder) for name in FILES], 1)
    with open(OUT + "/pictures.lua", "w") as f:
        f.write("-- Written by tools/spriteGen/shop/build.py. n pictures of w by h, whose origin is at x, y in them, across and down on a page. glows: x, y from\n"
                f"-- the origin and how big, for each picture\nreturn {{ ms = {MS},\n" + "".join(said) + "}\n")

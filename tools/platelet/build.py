#!/usr/bin/env python3
"""Draws the acorn weevil and the nuthatch: every picture of every pose anew from the model, so nothing is ever turned or shifted as pixels.

It needs platelet 0.3.1 or later (https://github.com/corasan/platelet), on the path or named in PLATELET. Run it from anywhere:
    python3 tools/platelet/build.py
It writes sprites/enemies/<name>.png and sprites/platelet-cells.lua (read by libs/mob.lua, like cells.lua). In that, a picture's time is 1: the
mobs say themselves which one to show. The poses are the params at the top of each .platelet file.
"""
import json, math, os, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../sprites/enemies")
TOOL = os.environ.get("PLATELET") or shutil.which("platelet") or sys.exit("platelet is missing: https://github.com/corasan/platelet")
SCALE, TILT = 37, math.cos(math.radians(4)) # of hollow.platelet

def bob(i): return .012 if i % 4 < 2 else -.012
def walk(roll): return [dict(roll=roll, walk=1, t=i / 8, bob=bob(i)) for i in range(8)]
WEEVIL = {
    "crawl": walk(180), # on the ceiling
    "trudge": walk(0),
    "warn": [dict(roll=180, pitch=p, dip=d, bob=b) for p, d, b in [(6, -12, 0), (0, -20, -.02), (9, -26, -.03), (3, -32, -.04)]],
    "drop": [dict(roll=180, pitch=p, fold=f) for p, f in [(30, .4), (65, .8), (90, 1)]],
    "stuck": [dict(roll=180, pitch=90, tilt=p * 1.6, fold=.7, flail=1, t=i / 6) for i, p in enumerate([0, 4, 5, 0, -4, -5])],
    "free": [dict(roll=r, pitch=p, fold=f) for r, p, f in [(180, 84, .6), (140, 70, .5), (90, 46, .3), (40, 20, .2), (0, -8, 0), (0, 0, 0)]],
    "daze": [dict(roll=180, pitch=p, flail=1.4, t=i / 8) for i, p in enumerate([-6, -9, -10, -9, -6, -3, -2, -3])],
    "up": [dict(roll=r, pitch=p, flail=f, t=.2) for r, p, f in [(150, -12, 1), (100, -10, .8), (50, -6, .5), (15, -2, .2)]], # from its back onto its feet
    "flinch": [dict(pitch=-12, dip=-18, bob=-.02), dict(pitch=-7, dip=-10, bob=-.03), dict(pitch=-2, dip=-3)],
    "tumble": [dict(pitch=i * 30, flail=1, fold=.4, t=i / 6 % 1) for i in range(12)],
}
CLING = dict(pitch=82)
PITCHES = range(-60, 91, 15) # of a lunge: up is less than 0
NUTHATCH = {
    "climb": [dict(CLING, neck=n, reach_=q, step=s) for n, q, s in [(-34, 0, 1), (-30, .03, .5), (-34, .05, -.3), (-38, .03, -1), (-36, 0, -.5), (-34, -.02, .3)]],
    "tap": [dict(CLING, neck=n, reach_=q, step=.5) for n, q in [(-55, -.05), (-62, -.07), (-5, .02), (20, .05), (6, .03)]], # back, further, forth, on the wood, off it
    "rap": [dict(CLING, neck=n, reach_=.02, step=.5, fan=14) for n in [-70, -86, -96, -84]],
    "hop": [dict(pitch=62, neck=-24, wing=1, flap=f, sweep=6, tuck=.6) for f in [80, 20, -40, 10]],
    "fly": [dict(pitch=-12 + p, neck=8, wing=1, flap=f, sweep=w, tuck=1, fan=16) for p, f, w in [(0, 85, 0), (-2, 50, 0), (-4, 5, 2), (-2, -50, 6), (2, -20, 14), (3, 40, 10)]],
    "tumble": [dict(pitch=i * 30, neck=10, wing=1, flap=[60, 10, -30][i % 3], tuck=.5, fan=16) for i in range(12)],
}
for p in PITCHES:
    NUTHATCH["lunge%d" % p] = [dict(pitch=p, neck=-6, reach_=.06, wing=1, flap=f, sweep=s, tuck=1) for f, s in [(80, 20), (40, 28), (-25, 34), (30, 28)]]
    NUTHATCH["stuck%d" % p] = [dict(pitch=p, tilt=q, neck=-4, reach_=.04, wing=1, flap=f, sweep=8, tuck=.3, step=s) for q, f, s in [(0, 80, 1), (-3, 45, 0), (-5, -20, -1), (-2, -45, -.5), (2, 10, .5), (3, 60, 1)]]
SEED = {
    "swell": [dict(grow=g) for g in (.15, .4, .7, 1)],
    "fall": [dict(pitch=i * 45 + .01) for i in range(8)],
    "left": [dict(half=-1, pitch=-p) for p in (10, 50, 90)],
    "right": [dict(half=1, pitch=p) for p in (10, 50, 90)],
}
MOBS = { "weevil": (WEEVIL, (.1, .42)), "nuthatch": (NUTHATCH, (0, .5)), "seed": (SEED, (0, .5)) } # and what is at the cell's origin

def picture(job):
    tmp, name, i, pose = job
    out = os.path.join(tmp, "%s-%d" % (name, i))
    sets = [a for k, v in pose.items() for a in ("--set", "%s=%.4f" % (k, v))]
    done = subprocess.run([TOOL, "export", os.path.join(HERE, name + ".platelet"), "--dir", "e", "--to", "png", "--out", out, *sets], capture_output=True, text=True, cwd=tmp)
    if done.returncode: raise SystemExit(done.stdout + done.stderr)
    with open(os.path.join(out, name + ".json")) as f: x, y, w, h, ox, oy = json.load(f)["sprites"][name]
    return Image.open(os.path.join(out, name + ".png")).convert("RGBA").crop((x, y, x + w, y + h)), ox, oy

lines = []
for name, (tags, (mx, mz)) in MOBS.items():
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(4) as pool:
        shots = list(pool.map(picture, [(tmp, name, i, p) for i, p in enumerate(p for t in tags.values() for p in t)]))
    dx, dy = round(mx * SCALE), round(mz * SCALE * TILT)
    ox = max(o + dx for _, o, _ in shots) + 1
    oy = max(o - dy for _, _, o in shots) + 1
    w = ox + max(im.width - o - dx for im, o, _ in shots) + 1
    h = oy + max(im.height - o + dy for im, _, o in shots) + 1
    wide = 8
    sheet = Image.new("RGBA", (w * wide, h * -(-len(shots) // wide)))
    for i, (im, x, y) in enumerate(shots): sheet.paste(im, (i % wide * w + ox - x - dx, i // wide * h + oy - y + dy))
    sheet.save(os.path.join(OUT, name + ".png"), optimize=True)
    at, t = 1, []
    for tag, poses in tags.items(): t.append('["%s"] = { %d, %d, 1 }' % (tag, at, len(poses))) ; at += len(poses)
    lines.append('  ["%s"] = { w = %d, h = %d, ox = %d, oy = %d, wide = %d, tags = { %s } },\n' % (name, w, h, ox, oy, wide, ", ".join(t)))
    print(name, len(shots), "pictures, sheet %dx%d, cell %dx%d" % (*sheet.size, w, h))
with open(os.path.join(OUT, "../platelet-cells.lua"), "w") as f:
    f.write("-- written by tools/platelet/build.py: like cells.lua, but a picture's time is 1, as the mobs count them themselves\nreturn {\n" + "".join(lines) + "}\n")

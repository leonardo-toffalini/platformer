#!/usr/bin/env python3
"""Draws what the new first level is dressed in (libs/underwood.lua) with Platelet, and packs it: sprites/places/underwood.png, underwoodfront.png (black and
out of focus, for right before the eye) and libs/underwoodsheet.lua, which says where each piece is. Every kind is a model in a .platelet file beside this
one, in the style grotto.platelet. n is another shape of it, hue another color.
    python3 tools/plateletGen/build.py     needs Pillow, numpy and platelet 0.3 (https://github.com/corasan/platelet) in the path, or PLATELET=its file"""
import json, os, shutil, subprocess, sys, tempfile
from concurrent.futures import ThreadPoolExecutor
import numpy
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(os.path.dirname(HERE))
sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(ROOT, "tools", "spriteGen"))
from grotto import soft
from heap import sheet

TOOL = os.environ.get("PLATELET") or shutil.which("platelet") or sys.exit("platelet isn't installed: see https://github.com/corasan/platelet#install")
# by name in libs/underwood.lua: the model, how many shapes, and the colors they come in
KINDS = [("moss", "moss", 14, (0, )), ("olive", "moss", 12, (1, )), ("oak", "leaf", 12, (0, )), ("dry", "leaf", 12, (1, )), ("fallen", "leaf", 8, (2, )),
         ("rock", "rock", 16, (0, 1, 2)), ("log", "log", 12, (0, 1)), ("roots", "roots", 14, (0, 1)), ("stump", "stump", 6, (0, )), ("caps", "caps", 14, (0, 1, 2)),
         ("fern", "fern", 10, (0, 1, 2)), ("broad", "broad", 10, (0, 1, 2)), ("grass", "grass", 9, (0, 1, 2)), ("husk", "husk", 7, (0, )),
         ("bloom", "bloom", 8, (0, 1)), ("drape", "drape", 12, (0, 1)), ("tail", "tails", 12, (0, 1)), ("vine", "vine", 9, (0, 1)),
         ("trunk", "trunk", 6, (0, )), ("tall", "bigcaps", 6, (0, 1))]
# the black ones: the kind, then of each model how many shapes and how large
FRONT = [("swag", [("limb", 6, 1)]), ("fringe", [("tails", 5, 1.7), ("drape", 4, 1.5)]), ("tuft", [("broad", 5, 2.6), ("fern", 5, 2.2), ("grass", 4, 2.4)])]
BLUR = {"swag": 4.8, "fringe": 4.8} # the tufts are the closest; libs/heap.lua has the speeds these belong to
PAD = 12
MASS = {"moss": (12, 28, 11), "leaf": (13, 27, 13)} # these lie on one another by the hundred: a black line around each would make them things again


def draw(job):
    model, n, hue, tmp = job
    out = os.path.join(tmp, "%s-%d-%d" % (model, n, hue))
    p = subprocess.run([TOOL, "export", model + ".platelet", "--dir", "e", "--to", "png", "--out", out, "--set", "n=%d" % n, "--set", "hue=%d" % hue], cwd=HERE, capture_output=True, text=True)
    if p.returncode: sys.exit(model + ": " + p.stdout + p.stderr)
    x, y, w, h, ax, ay = json.load(open(os.path.join(out, model + ".json")))["sprites"][model]
    piece = type("Piece", (), {})()
    img = Image.open(os.path.join(out, model + ".png")).convert("RGBA").crop((x, y, x + w, y + h))
    if model in MASS:
        px = numpy.array(img)
        ink = (px[..., :3].max(axis=2) < 26) & (px[..., 3] > 0)
        line = MASS[model] if not (model == "leaf" and hue == 1) else (28, 21, 15)
        px[ink, :3] = line
        img = Image.fromarray(px)
    half = max(ax, w - ax) + PAD # the place it is held at is in the middle
    piece.img = Image.new("RGBA", (half * 2, h + PAD * 2), (0, 0, 0, 0))
    piece.img.paste(img, (half - ax, PAD))
    piece.ox, piece.oy = half, ay + PAD
    return piece


def black(piece, k, blur):
    i = piece.img.resize((int(piece.img.width * k), int(piece.img.height * k)), Image.LANCZOS)
    rim = int(blur * 3)
    out = Image.new("RGBA", (i.width + rim * 2, i.height + rim * 2), (3, 6, 6, 0))
    out.paste(Image.composite(Image.new("RGBA", i.size, (3, 6, 6, 255)), Image.new("RGBA", i.size, (3, 6, 6, 0)), i.getchannel("A")), (rim, rim))
    piece.img, piece.ox, piece.oy = soft(out, blur), int(piece.ox * k) + rim, int(piece.oy * k) + rim
    return piece


if __name__ == "__main__":
    with tempfile.TemporaryDirectory() as tmp, ThreadPoolExecutor(os.cpu_count() or 4) as pool:
        def all_(model, n, hues): return list(pool.map(draw, [(model, i, hues[i % len(hues)], tmp) for i in range(n)]))
        back = [(name, all_(model, n, hues)) for name, model, n, hues in KINDS]
        front = [(name, [black(p, k, BLUR.get(name, 9.8)) for model, n, k in of for p in all_(model, n, (0, ))]) for name, of in FRONT]
    P = os.path.join(ROOT, "sprites", "places")
    a, b = sheet(os.path.join(P, "underwood.png"), back, 8, 2048), sheet(os.path.join(P, "underwoodfront.png"), front, 4, 2048)
    open(os.path.join(ROOT, "libs", "underwoodsheet.lua"), "w").write("-- Written by tools/plateletGen/build.py: where each piece is in sprites/places/underwood.png and underwoodfront.png: { x, y, w, h, where it is held x, y }\nreturn {\n  heap = {\n%s\n  },\n  front = {\n%s\n  },\n}\n" % (a, b))

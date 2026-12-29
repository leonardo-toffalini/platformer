"""Draws the money, dew pearls and the leaf cups they gather in (draw.js).   python3 tools/spriteGen/pearls/build.py
Needs node and Pillow. Writes sprites/pearls/: pearl.png, small.png and large.png, whose cells and rows libs/pearls.lua knows."""
import os, subprocess, tempfile
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.normpath(os.path.join(HERE, "../../../sprites/pearls"))
SHEETS = dict(pearl=(32, 32, 16, 16), small=(88, 80, 44, 76), large=(136, 124, 68, 118))  # width, height and origin of a cell. As in libs/pearls.lua

def build(name, tmp):
    w, h, ox, oy = SHEETS[name]
    code = f"var W = {w}, H = {h}, OX = {ox}, OY = {oy}, LAYERS = [];\n"
    for f in (os.path.join(HERE, "../kit.js"), os.path.join(HERE, "draw.js")):
        with open(f) as s: code += s.read()
    code += f"""
var rows = DRAWN.{name}(), across = Math.max.apply(null, rows.map(function (r) {{ return r.length; }})), sheet = Buffer.alloc(W * across * H * rows.length * 4);
rows.forEach(function (row, r) {{ row.forEach(function (parts, c) {{ parts.forEach(function (p) {{ var d = p.data();
  for (var i = 0; i < W * H; i++) if (d[i * 4 + 3]) for (var k = 0; k < 4; k++) sheet[((r * H + Math.floor(i / W)) * across * W + c * W + i % W) * 4 + k] = d[i * 4 + k]; }}); }}); }});
require("fs").writeFileSync({name!r} + ".rgba", sheet); console.log(across, rows.length);"""
    with open(os.path.join(tmp, name + ".js"), "w") as s: s.write(code)
    across, rows = map(int, subprocess.run(["node", name + ".js"], cwd=tmp, check=True, capture_output=True, text=True).stdout.split())
    with open(os.path.join(tmp, name + ".rgba"), "rb") as s: image = Image.frombytes("RGBA", (w * across, h * rows), s.read())
    image.save(os.path.join(OUT, name + ".png"), optimize=True)
    print(name, image.size)

os.makedirs(OUT, exist_ok=True)
with tempfile.TemporaryDirectory() as tmp:
    for name in SHEETS: build(name, tmp)

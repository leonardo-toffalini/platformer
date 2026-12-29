#!/usr/bin/env python3
"""Paints the layers of the grotto (maps/grotto), a study after one screenshot of Silksong's Moss Grotto: whole pictures, one for each distance,
that libs/grotto.lua slides past each other. What it copies from there: the ground is no block with plants on it but is itself a heap of mounds,
each of hundreds of small round leaves, with stones and old husks between them; the same mounds stand behind, large and pale in a green fog; far
off there are only blurred lights and darks; and before it all a few branches, quite black, and the nearest things of all, black and far out of focus.
    python3 tools/spriteGen/grotto.py     needs Pillow and numpy; writes sprites/grotto/*.png"""
import math, os, random, re
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
OUT = os.path.join(ROOT, "sprites", "grotto")
CELL, W, H = 32, 960, 640
panes = re.findall(r"rows = \{(.*?)\}", open(os.path.join(ROOT, "maps", "grotto", "layout.lua")).read(), re.S)
grid = ["".join(p) for p in zip(*[re.findall(r'"(.*?)"', p) for p in panes])]
COLS, ROWS = len(grid[0]), len(grid)
WORLD = COLS * CELL
# how much slower (or, below 0, faster) than the ground each layer goes by; the same numbers as in libs/grotto.lua
LAG = {"far": 0.78, "blur": 0.6, "back": 0.36, "near": 0.18, "ground": 0, "lip": -0.05, "lip2": -0.12, "black": -0.34, "close": -0.75}
# The view is that of a camera focused on where the frog is: only that is sharp. With a lens, how blurred a thing is grows with how much faster or
# slower than the plane in focus it goes by, to both sides alike, so that one number gives both (LENS: the blur of a thing at no speed at all, or at twice the ground's)
LENS = 9
def blur(layer): return LENS * abs(LAG[layer])


def rgb(s): return tuple(int(s[i:i + 2], 16) for i in (1, 3, 5))
def mix(a, b, t): return tuple(int(round(p + (q - p) * t)) for p, q in zip(a, b))
def ramp(*c): return [rgb(x) for x in c]


INK = rgb("#070d0c")
MOSS = ramp("#0c1a0e", "#17330f", "#2b5711", "#437d15", "#62a31d", "#8cc934")
OLIVE = ramp("#0b150c", "#16290e", "#2a4611", "#446417", "#648421", "#8aa838")  # what hangs in the shade
STONE = ramp("#0e1420", "#1d2733", "#33404d", "#4e5d68", "#74828a", "#a7b2ae")
HUSK = ramp("#0d111c", "#1b2230", "#303a49", "#4d5a68", "#77858c", "#aab6ae")
LEAF = ramp("#0a120a", "#1b2c14", "#30471d", "#4a6528", "#6b8738", "#8fab52")


def width(layer): return int(W + (WORLD - W) * (1 - LAG[layer]))
def at(layer, x): return W / 2 + (x - W / 2) * (1 - LAG[layer])  # where a place of the world is in the picture: in line with the ground as it passes the middle of the view
def fogged(r, fog, t, lift=0): return [mix(mix(c, (255, 255, 255), lift), fog, t) for c in r]


def solid(c, r):
    if c < 0 or c >= COLS: return True
    return r >= ROWS or (r < 0) or grid[r][c] == "#"


class Layer:
    def __init__(self, name, ink=INK):
        self.name, self.w = name, width(name)
        self.img = Image.new("RGBA", (self.w, H), (0, 0, 0, 0))
        self.d, self.ink = ImageDraw.Draw(self.img), ink

    def disc(self, x, y, r, c): self.d.ellipse((x - r, y - r, x + r, y + r), fill=c + (255,))

    def grains(self, pts, colors, r, rnd, line=1.6):
        """small round leaves at pts [(x, y, how light 0..1)], the dark ones first, in one dark outline"""
        if self.ink:
            for x, y, _ in pts: self.disc(x, y, r + line, self.ink)
        n = len(colors) - 1
        for x, y, t in sorted(pts, key=lambda p: p[2] + rnd.random() * 0.25):
            v = max(0, min(n - 0.01, t * n))
            i = int(v + rnd.random() * 0.75)
            i = min(i, n)
            q = r * (0.8 + 0.4 * rnd.random())
            self.disc(x, y, q, colors[max(0, i - 1)])
            self.disc(x - q * 0.18, y - q * 0.22, q * 0.72, colors[i])

    def mound(self, x, y, rx, ry, colors, rnd, r=2.9, light=1.0, line=1.5):
        """a cushion of moss: its foot on y, rx to each side, ry high"""
        pts, n = [], int(rx * ry * 2.1 / (r * r))
        bumps = [(rnd.random() * 6.28, 3 + i * 2) for i in range(3)]
        for i in range(n):
            a = rnd.random() * math.pi * 2
            d = math.sqrt(rnd.random())
            e = 1 + sum(0.035 * math.sin(a * k + p) for p, k in bumps)
            u, v = math.cos(a) * d * e, math.sin(a) * d * e
            if v > 0.35: continue
            nz = math.sqrt(max(0, 1 - min(1, u * u + v * v)))
            t = 0.2 - 0.66 * v - 0.2 * u + 0.2 * nz  # light from above, a little from the left
            pts.append((x + u * rx, y + v * ry, max(0, min(1, t * light))))
        self.grains(pts, colors, r, rnd, line)

    def drape(self, x, y, w, long, colors, rnd, r=2.8, light=1.0, line=1.5):
        """moss that hangs down in a point"""
        pts = []
        sway, kink = (rnd.random() - 0.5) * w * 0.7, rnd.random() * 6
        for i in range(int(w * long * 0.62 / (r * r))):
            t = rnd.random()
            half = w / 2 * ((1 - t) ** 0.7) * (1 + 0.16 * math.sin(t * 9 + kink))
            u = rnd.random() * 2 - 1
            pts.append((x + sway * t * t + u * half, y + t * long, max(0, min(1, (0.5 - 0.22 * u - 0.3 * t + 0.14 * math.sin(u * 7 + t * 5 + kink)) * light))))
        self.grains(pts, colors, r, rnd, line)

    def rope(self, pts, thick, colors, rnd, r=2.6, line=1.3):
        """a vine wound about with moss, through pts"""
        p = curve(pts)
        out = []
        for i in range(0, len(p), 2):
            x, y = p[i]
            for _ in range(int(thick * 0.45) + 1):
                u = rnd.random() * 2 - 1
                k = math.sin(i * 0.16 + u * 1.6)
                out.append((x + u * thick * (0.75 + 0.25 * math.sin(i * 0.16)), y + rnd.random() * 3, 0.45 + 0.3 * k - 0.15 * u))
        self.grains(out, colors, r, rnd, line)

    def stone(self, x, y, rx, ry, a, colors, rnd):
        n, q = 9, []
        for i in range(n):
            t = i / n * 2 * math.pi + rnd.random() * 0.4
            k = 0.86 + 0.2 * rnd.random()
            u, v = math.copysign(abs(math.cos(t)) ** 0.75, math.cos(t)) * rx * k, math.copysign(abs(math.sin(t)) ** 0.75, math.sin(t)) * ry * k
            q.append((x + u * math.cos(a) - v * math.sin(a), y + u * math.sin(a) + v * math.cos(a)))
        q = curve(q + q[:1], closed=True)
        def scaled(k, dx, dy): return [(x + (p[0] - x) * k + dx, y + (p[1] - y) * k + dy) for p in q]
        if self.ink: self.d.polygon(scaled(1 + 2.4 / min(rx, ry), 0, 0), fill=self.ink + (255,))
        for k, dx, dy, c in ((1, 0, 0, 1), (0.88, -0.05, -0.1, 2), (0.7, -0.1, -0.24, 3), (0.42, -0.2, -0.42, 4)):
            self.d.polygon(scaled(k, dx * rx, dy * ry), fill=colors[c] + (255,))

    def husk(self, x, y, rx, ry, a0, a1, thick, colors, rnd, n=11):
        """the ribbed shell of something large and long dead: plates along an arch about x, y"""
        for i in range(n):
            t = i / (n - 1)
            a = a0 + (a1 - a0) * t
            cx, cy = x + math.cos(a) * rx, y + math.sin(a) * ry
            tx, ty = -math.sin(a) * rx, math.cos(a) * ry
            l = math.hypot(tx, ty)
            tx, ty = tx / l, ty / l
            ox, oy = math.cos(a), math.sin(a)
            h = thick * (0.7 + 0.5 * math.sin(math.pi * (0.15 + 0.75 * t)))
            wide = abs(a1 - a0) * (rx + ry) / 2 / (n - 1) * 0.56
            def plate(k, s): return [(cx + ox * h * u + tx * wide * v * k, cy + oy * h * u + ty * wide * v * k) for u, v in s]
            leg = [(-1.75, 0.1), (-0.5, 0.75), (0.1, 0.8), (0.1, -0.75), (-0.5, -0.65)]
            body = [(-0.55, -0.8), (-0.62, 0), (-0.5, 0.9), (0.4, 1.0), (0.8, 0.5), (0.86, -0.4), (0.5, -1.0)]
            for s, c in ((leg, 1), (body, 2)):
                p = plate(1, s)
                m = (sum(q[0] for q in p) / len(p), sum(q[1] for q in p) / len(p))
                if self.ink: self.d.polygon([(m[0] + (q[0] - m[0]) * 1.22, m[1] + (q[1] - m[1]) * 1.16) for q in p], fill=self.ink + (255,))
                self.d.polygon(p, fill=colors[c] + (255,))
            self.d.polygon(plate(0.8, [(0.05, -0.8), (0.1, 0.8), (0.6, 0.7), (0.72, -0.3), (0.5, -0.8)]), fill=colors[3] + (255,))
            self.d.polygon(plate(0.6, [(0.4, -0.8), (0.42, 0.6), (0.66, 0.4), (0.7, -0.4)]), fill=colors[4] + (255,))

    def leaf(self, x, y, a, long, wide, colors, line=2):
        def shape(k, g):
            p, q = [], []
            for i in range(13):
                t = i / 12
                w = wide * math.sin(math.pi * t ** 0.8) ** 0.9 * k + (g if 0 < i < 12 else 0)
                b = a + 0.5 * (t - 0.5)
                cx, cy = x + math.cos(b) * long * t, y + math.sin(b) * long * t
                p.append((cx - math.sin(b) * w, cy + math.cos(b) * w))
                q.append((cx + math.sin(b) * w, cy - math.cos(b) * w))
            return p + q[::-1]
        if self.ink: self.d.polygon(shape(1, line), fill=self.ink + (255,))
        if colors:
            self.d.polygon(shape(1, 0), fill=colors[2] + (255,))
            self.d.polygon([(px - 1.5, py - 1) for px, py in shape(0.62, 0)], fill=colors[3] + (255,))
            self.d.line([(x, y), (x + math.cos(a) * long * 0.8, y + math.sin(a) * long * 0.8)], fill=colors[1] + (255,), width=1)

    def sprig(self, x, y, tall, bend, colors, rnd, k=1.0):
        """a stalk with few large leaves"""
        q = curve([(x, y), (x + bend * 0.2, y - tall * 0.4), (x + bend, y - tall * 0.8)])
        w = max(2, int(3 * k))
        if self.ink: self.d.line(q, fill=self.ink + (255,), width=w + 4 if colors else w + 2, joint="curve")
        if colors: self.d.line(q, fill=colors[2] + (255,), width=w)
        side = 1
        for t in (0.18, 0.42, 0.66, 0.8):
            p = q[int(t * (len(q) - 1))]
            self.leaf(p[0], p[1], -math.pi / 2 + side * (0.95 - 0.35 * t), tall * 0.34 * (1.1 - 0.4 * t), tall * 0.062, colors)
            side = -side
        self.leaf(q[-1][0], q[-1][1], -math.pi / 2 + bend / tall, tall * 0.36, tall * 0.075, colors)

    def branch(self, pts, r0, r1, rnd, tendrils=5):
        """a black limb: rough bark, and thin tendrils that curl off it"""
        p, c = curve(pts), self.ink
        for i, (x, y) in enumerate(p):
            t = i / (len(p) - 1)
            r = (r0 + (r1 - r0) * t) * (1 + 0.07 * math.sin(i * 0.11) + 0.05 * math.sin(i * 0.31))
            self.disc(x, y, r, c)
            if rnd.random() < 0.45:
                a = rnd.random() * 6.28
                self.disc(x + math.cos(a) * r, y + math.sin(a) * r, 1.5 + rnd.random() * 2.4, c)
        for _ in range(tendrils):
            i = rnd.randrange(8, len(p) - 8)
            x, y = p[i]
            dx, dy = p[i + 4][0] - p[i - 4][0], p[i + 4][1] - p[i - 4][1]
            s = rnd.choice((-1, 1))
            a = math.atan2(dy, dx) + s * math.pi / 2
            t = i / (len(p) - 1)
            r = r0 + (r1 - r0) * t
            x, y = x + math.cos(a) * r * 0.8, y + math.sin(a) * r * 0.8
            q, turn, step = [(x, y)], s * rnd.choice((-1, 1)) * (0.09 + 0.08 * rnd.random()), 2.6
            for j in range(rnd.randrange(16, 30)):
                a += turn * (0.4 + j * 0.09)
                x, y = x + math.cos(a) * step, y + math.sin(a) * step
                q.append((x, y))
            self.d.line(q, fill=c + (255,), width=4, joint="curve")

    def save(self, blur=0, top=None):
        img = self.img
        if blur: img = soft(img, blur)
        if top: img = top(img)
        img.save(os.path.join(OUT, self.name + ".png"), optimize=True)


def soft(img, r):
    """blurred without the black of what is empty coming in"""
    a = np.asarray(img).astype(np.float32) / 255
    a[..., :3] *= a[..., 3:]
    ch = [np.asarray(Image.fromarray((a[..., i] * 255 + 0.5).astype(np.uint8)).filter(ImageFilter.GaussianBlur(r))).astype(np.float32) / 255 for i in range(4)]
    b = np.stack(ch, -1)
    b[..., :3] /= np.maximum(b[..., 3:], 1e-4)
    return Image.fromarray((np.clip(b, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def curve(p, closed=False):
    """a smooth line through points, a step a pixel or so"""
    out, n = [], len(p)
    for i in range(n - 1):
        a, b, c, d = p[i - 1] if i else (p[-2] if closed else p[0]), p[i], p[i + 1], p[i + 2] if i + 2 < n else (p[1] if closed else p[-1])
        m = max(2, int(math.hypot(c[0] - b[0], c[1] - b[1]) / 1.5))
        for j in range(m):
            t = j / m
            out.append(tuple(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    out.append(tuple(p[-1]))
    return out


def tint(img, colors):
    """a gradient over what is painted: [(x 0..1, y 0..1, reach, color, how much)]"""
    a = np.asarray(img).astype(np.float32)
    h, w = a.shape[:2]
    y, x = np.mgrid[0:h, 0:w].astype(np.float32)
    for cx, cy, reach, c, k in colors:
        d = np.hypot(x - cx, (y - cy) * 1.25) / reach
        m = (k * np.clip(1 - d, 0, 1) ** 1.5)[..., None]
        a[..., :3] = a[..., :3] * (1 - m) + np.array(c, np.float32) * m
    return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), "RGBA")


# ---------------------------------------------------------------- the ground, from the rows of the layout

def floors():
    """the stretches of floor: from, to, where, in cells; and those of ceiling"""
    f, g = [], []
    for r in range(ROWS + 1):
        for want, out in (("floor", f), ("roof", g)):
            c = 0
            while c < COLS:
                def is_(c): return solid(c, r) and (r > 0 and r < ROWS and not solid(c, r - 1) if want == "floor" else r < ROWS and r + 1 < ROWS and not solid(c, r + 1))
                if is_(c):
                    a = c
                    while c < COLS and is_(c): c += 1
                    out.append((a, c, r if want == "floor" else r + 1))
                else: c += 1
    return f, g


def wooden(x0, x1, y0, y1):
    """whether all of a box is solid"""
    return all(solid(c, r) for c in range(int(x0 // CELL), int(x1 // CELL) + 1) for r in range(max(0, int(y0 // CELL)), min(ROWS - 1, int(y1 // CELL)) + 1))


def ground(rnd):
    l = Layer("ground")
    for r in range(ROWS):
        for c in range(COLS):
            if solid(c, r): l.d.rectangle((c * CELL + 5 * (not solid(c - 1, r)), r * CELL + (16 if not solid(c, r - 1) else 0), c * CELL + 31 - 5 * (not solid(c + 1, r)), r * CELL + 31), fill=MOSS[0] + (255,))
    f, g = floors()
    # overhead: a mass of cushions, stones among them, and what hangs from its edge, the lowest first
    over = [(c, r) for r in range(15) for c in range(COLS) if solid(c, r) and any(not solid(c, q) for q in range(r, 16))]
    bits = []
    for c, r in over:
        if rnd.random() < 0.62:
            x, y = c * CELL + 32 * rnd.random(), r * CELL + 32 * rnd.random()
            left, right = not solid(c - 1, r), not solid(c + 1, r)
            bits.append((y, x + (10 if left else -10 if right else 0), "stone" if rnd.random() < 0.2 else "mound"))
    for a, b, r in g:
        x = a * CELL + 8
        while x < b * CELL - 8:
            bits.append((r * CELL - 6 + rnd.random() * 8, x, "drape" if rnd.random() < 0.6 else "stone" if rnd.random() < 0.45 else "mound"))
            x += 16 + 24 * rnd.random()
    for y, x, what in sorted(bits, key=lambda q: -q[0] + 26 * rnd.random()):
        edge = next((q for q in range(int(y // CELL), 16) if not solid(int(x // CELL), q)), 16) * CELL  # where the wood ends below it
        shade = 0.62 + 0.4 * rnd.random()
        if what == "stone":
            for i in range(rnd.choice((1, 2, 2))): l.stone(x + i * 26, min(y, edge - 4) - 6 + 10 * rnd.random(), 17 + 13 * rnd.random(), 9 + 6 * rnd.random(), (rnd.random() - 0.4) * 1.1, STONE, rnd)
        elif what == "drape": l.drape(x, y - 34, 34 + 40 * rnd.random(), 66 + 96 * rnd.random() ** 1.5, rnd.choice((OLIVE, OLIVE, MOSS)), rnd, light=shade)
        else: l.mound(x, min(y + 30, edge + 12), 28 + 22 * rnd.random(), 34 + 18 * rnd.random(), rnd.choice((OLIVE, OLIVE, MOSS)), rnd, light=shade + 0.12)
    for r in range(ROWS - 1, -1, -1):  # the sides of what stands
        for c in range(COLS):
            if solid(c, r) and r >= 8 and (not solid(c - 1, r) or not solid(c + 1, r)):
                l.mound(c * CELL + (28 if not solid(c - 1, r) else 4), r * CELL + 42, 30 + 6 * rnd.random(), 38 + 8 * rnd.random(), MOSS, rnd, light=0.8)
    # underfoot: cushion before cushion, down to the edge of the view
    rows = []
    for a, b, r in f:
        y0, y = r * CELL, r * CELL
        k = 0
        while y < H + 60:
            x = a * CELL - 10 + rnd.random() * 20
            while x < b * CELL + 10:
                rx, ry = 40 + 46 * rnd.random() ** 1.3, 34 + 26 * rnd.random()
                low = max(rx * 0.72, 0)
                xx = min(max(x, a * CELL + low), b * CELL - low) if k == 0 or not wooden(x - rx, x + rx, y + 8, y + 9) else x
                if k == 0 or wooden(xx - rx * 0.8, xx + rx * 0.8, y + 6, min(H - 1, y + 30)): rows.append((y + (rnd.random() * 26 if k else rnd.random() * 5), xx, rx, ry, k, y0))
                x += rx * (1.05 + 0.5 * rnd.random())
            y += 30
            k += 1
    rows.sort(key=lambda q: q[0])
    done = []
    for y, x, rx, ry, k, y0 in rows:
        if k and any(abs(x - px) < 50 and abs(y - py) < 24 for px, py in done): continue
        what = rnd.random()
        done.append((x, y))
        if k >= 1 and what < 0.27:
            for i in range(rnd.choice((1, 2, 3))): l.stone(x - 30 + i * 36, y + 10 + rnd.random() * 14, 20 + 20 * rnd.random(), 11 + 9 * rnd.random(), (rnd.random() - 0.5) * 0.6, STONE, rnd)
        else: l.mound(x, y + ry - (5 if k == 0 else 0), rx, ry, MOSS, rnd, light=(0.74 + 0.36 * rnd.random()) * (1 - 0.05 * min(k, 4)))
    l.husk(1560, 560, 90, 84, math.pi * 1.08, math.pi * 1.9, 17, HUSK, rnd)
    for x, y, rx in ((1478, 566, 48), (1640, 572, 54), (1560, 590, 60)): l.mound(x, y + 12, rx, 42, MOSS, rnd)
    l.husk(936, 78, 40, 108, -0.2, 1.75, 15, HUSK, rnd, 9)  # and one overhead
    l.mound(960, 214, 34, 40, OLIVE, rnd); l.mound(905, 160, 30, 34, OLIVE, rnd)
    l.husk(262, -34, 74, 62, 0.35, 2.8, 16, HUSK, rnd, 9)
    for c in range(COLS):  # the thin shelves
        for r in range(ROWS):
            if grid[r][c] == "=":
                l.drape(c * CELL + 16, r * CELL + 6, 30, 26 + 26 * rnd.random(), OLIVE, rnd, light=0.8)
                l.mound(c * CELL + 16, r * CELL + 17, 23, 18, MOSS, rnd)
    l.save()


def lips(rnd):
    """the same ground again nearer to the eye, further below its edge, never over the open"""
    for name, down, dark, size in (("lip", 40, 0.12, 1.15), ("lip2", 78, 0.42, 1.4)):
        l, drift = Layer(name), abs(LAG[name]) * W / 2 + 8
        colors = fogged(MOSS, rgb("#050d0a"), dark)
        rows = []
        for a, b, r in floors()[0]:
            y, k = r * CELL + down, 0
            while y < H + 70:
                x = a * CELL + rnd.random() * 30
                while x < b * CELL:
                    rx, ry = (46 + 30 * rnd.random()) * size, (30 + 18 * rnd.random()) * size
                    if wooden(x - rx - drift, x + rx + drift, y - 8, min(H - 1, y + 20)) and (k or rnd.random() < 0.8): rows.append((y + rnd.random() * 12, x, rx, ry))
                    x += rx * 1.2
                y += 34 * size
                k += 1
        for y, x, rx, ry in sorted(rows):
            if rnd.random() < 0.2: l.stone(at(name, x), y + 14, 30 * size, 15 * size, (rnd.random() - 0.5) * 0.5, fogged(STONE, rgb("#050d0a"), dark), rnd)
            if name == "lip2" and x < 700: continue
            l.mound(at(name, x), y + ry, rx, ry, colors, rnd, r=2.9 * size ** 0.6, light=0.7 + 0.3 * rnd.random())
        if name == "lip":  # as in the picture: a husk half sunk in the moss before the frog, and stones
            l.husk(430, 672, 112, 100, math.pi * 1.04, math.pi * 1.86, 21, HUSK, rnd, 12)
            for x, y, rx in ((318, 626, 56), (548, 640, 52), (430, 640, 66)): l.mound(x, y + 34, rx, 44, MOSS, rnd, light=0.85)
            for x, y, rx, ry in ((150, 588, 48, 17), (196, 612, 36, 14), (118, 616, 30, 12), (586, 604, 30, 20)): l.stone(x, y, rx, ry, 0.06, STONE, rnd)
        l.save(blur(name))


# ---------------------------------------------------------------- behind

FOG, DEEP, GLOW = rgb("#1f7049"), rgb("#12302f"), rgb("#3fae6a")


def far(rnd):
    w = width("far")
    y, x = np.mgrid[0:H, 0:w].astype(np.float32)
    base = np.zeros((H, w, 4), np.float32)
    top, low = np.array(rgb("#0f2326"), np.float32), np.array(rgb("#1b3f3c"), np.float32)
    t = (y / H)[..., None]
    base[..., :3] = top * (1 - t) + low * t
    for i in range(16):  # faint shafts of light
        cx, wide = rnd.random() * w, 8 + 22 * rnd.random()
        base[..., :3] += (np.exp(-((x - cx) / wide) ** 2) * (0.35 + 0.65 * y / H))[..., None] * np.array((13, 24, 24), np.float32) * rnd.random()
    base[..., 3] = 255
    Image.fromarray(np.clip(base, 0, 255).astype(np.uint8), "RGBA").save(os.path.join(OUT, "far.png"), optimize=True)


def blurred(rnd):
    """lights and darks with no edge: moss too far off to be made out"""
    l = Layer("blur", None)
    clumps = [(350, 330, 150), (440, 250, 130), (330, 470, 110), (520, 400, 150), (720, 380, 170)] + [(int(900 + i * 190 + 80 * rnd.random()), 230 + 260 * rnd.random(), 90 + 80 * rnd.random()) for i in range((l.w - 800) // 190)]
    for cx, cy, s in clumps:
        for i in range(16):
            a, d = rnd.random() * 6.28, rnd.random() ** 0.6
            x, y, r = cx + math.cos(a) * d * s, cy + math.sin(a) * d * s * 1.1, 22 + 30 * rnd.random()
            l.disc(x, y, r, mix(rgb("#1c4f36"), rgb("#3c8a2e"), 0.2 + 0.6 * rnd.random()))
            l.disc(x - r * 0.2, y - r * 0.25, r * 0.66, mix(rgb("#2a6a34"), rgb("#4aa032"), rnd.random()))
    a = np.asarray(soft(l.img, 17)).copy()
    a[..., 3] = (a[..., 3] * 0.82).astype(np.uint8)
    Image.fromarray(a, "RGBA").save(os.path.join(OUT, "blur.png"), optimize=True)


def behind(rnd):
    # the heap that rises behind the frog, pale in the fog, and its like further on
    l = Layer("back", rgb("#17553d"))
    pale = fogged(MOSS, FOG, 0.36, 0.03)
    paler = fogged(MOSS, rgb("#27784f"), 0.56, 0.03)
    def heap(x0, x1, peak, colors, big=1.0):
        rows, y = [], peak
        while y < H + 30:
            t = min(1, (y - peak) / (560 - peak))
            half = (x1 - x0) / 2 * min(1, 0.16 + 0.84 * t)
            x = x0 + (x1 - x0) * (0.66 - 0.16 * t) - half
            end = x + 2 * half
            while x <= end:
                rows.append((y + rnd.random() * 40, x + rnd.random() * 30, (44 + 44 * rnd.random()) * big, (60 + 44 * rnd.random()) * big))
                x += 74 * big
            y += 52 * big
        for y, x, rx, ry in sorted(rows): l.mound(x, y + ry, rx, ry, colors, rnd, r=3.2, light=0.8 + 0.4 * rnd.random(), line=1.1)
    heap(520, 1080, 190, paler, 1.2)
    def vines(x, y1, colors):
        l.rope([(x, -10), (x + 8, y1 * 0.4), (x - 14, y1 * 0.75), (x - 4, y1)], 9, colors, rnd)
        l.rope([(x + 34, -10), (x + 20, y1 * 0.35), (x + 46, y1 * 0.7), (x + 38, y1 * 0.94)], 8, colors, rnd)
    vines(478, 330, pale); vines(760, 390, pale)
    husk = fogged(HUSK, FOG, 0.55, 0.05)
    l.husk(560, 500, 120, 190, math.pi * 1.0, math.pi * 1.62, 24, husk, rnd, 13)
    heap(300, 760, 330, pale, 1.05)
    x = 1130
    while x < l.w + 100:
        wide, peak = 300 + 260 * rnd.random(), 260 + 150 * rnd.random()
        if rnd.random() < 0.6: vines(x + wide * 0.5, 240 + 160 * rnd.random(), pale)
        heap(x, x + wide * 1.2, peak - 60, paler, 1.15)
        if rnd.random() < 0.5: l.husk(x + wide * 0.4, 540, 100, 170, math.pi, math.pi * 1.7, 24, husk, rnd, 13)
        heap(x - 60, x + wide * 0.8, peak + 50, pale)
        x += wide * 1.05
    lights = [(640, 420, 300, GLOW, 0.42), (1040, 330, 330, DEEP, 0.85)] + [(x, 480, 300, GLOW, 0.4) for x in range(1400, l.w, 620)] + [(x, 260, 300, DEEP, 0.6) for x in range(1720, l.w, 620)]
    l.save(blur("back"), lambda i: tint(i, lights))
    # low cushions just behind the ground
    l = Layer("near", rgb("#0d3324"))
    colors = fogged(MOSS, rgb("#1b6440"), 0.3)
    for a, b, r in floors()[0]:
        if not all(solid(a, q) for q in range(r, ROWS)): continue  # not behind what hangs in the air: their feet would show
        x = a * CELL + 40
        while x < b * CELL - 30:
            if rnd.random() < 0.55 and not (0 < x < 290):
                for i in range(rnd.choice((2, 3, 4))): l.mound(at("near", x + (i - 1) * 52), r * CELL + 26 + i * 6, 38 + 22 * rnd.random(), 44 + 34 * rnd.random(), colors, rnd, r=3, line=1.3)
            x += 90 + 170 * rnd.random()
    l.save(blur("near"))


def plants(rnd):
    """what stands on the ground, by the frog"""
    l = Layer("plants")
    l.w = WORLD
    for x, k in ((196, 1), (232, 0.86), (452, 0.94), (488, 0.78)):
        l.sprig(x, 520, 112 * k, 14 if x in (232, 488) else -10, LEAF, rnd)
    for a, b, r in floors()[0]:
        x = a * CELL + 50
        while x < b * CELL - 40:
            if x > 1000 and rnd.random() < 0.5:
                l.sprig(x, r * CELL + 8, 78 + 36 * rnd.random(), rnd.choice((-12, 14)), LEAF, rnd)
                if rnd.random() < 0.6: l.sprig(x + 34, r * CELL + 8, 60 + 30 * rnd.random(), rnd.choice((-12, 14)), LEAF, rnd)
            x += 120 + 160 * rnd.random()
    l.save()


LAG["plants"] = 0


def black(rnd):
    l = Layer("black", rgb("#030606"))
    def tree(x, lean=0):  # the forked limb of the picture
        l.branch([(x - 8, 660), (x - 4, 560), (x + 6, 470), (x + 14, 385)], 17, 15, rnd, 6)
        l.branch([(x + 14, 392), (x - 44, 318), (x - 120, 238), (x - 188, 160), (x - 206, 60), (x - 200, -20)], 14, 11, rnd, 7)
        l.branch([(x + 14, 392), (x + 62, 306), (x + 92, 214), (x + 74, 110), (x + 28, -20)], 13, 13, rnd, 7)
        l.branch([(x + 70, 60), (x + 130, 98), (x + 230, 130)], 12, 10, rnd, 3)
    def swag(x, wide, deep): l.branch([(x, -24), (x + wide * 0.3, deep * 0.72), (x + wide * 0.55, deep), (x + wide * 0.8, deep * 0.62), (x + wide, -24)], 17, 13, rnd, 7)
    tree(772); swag(84, 320, 112)
    l.sprig(866, 660, 182, 12, None, rnd, 2); l.sprig(836, 668, 110, -8, None, rnd, 2); l.sprig(610, 668, 82, 14, None, rnd, 2)
    x = 1290
    while x < l.w - 200:
        what = rnd.random()
        if what < 0.42: swag(x, 260 + 160 * rnd.random(), 70 + 60 * rnd.random())
        elif what < 0.66: tree(x + 100); x += 260
        l.sprig(x + 190 + 120 * rnd.random(), 664, 110 + 80 * rnd.random(), 12, None, rnd, 2)
        x += 420 + 220 * rnd.random()
    l.save(blur("black"))


def close(rnd):
    """right before the eye: large leaves and cushions that only reach in from below and above, clear of where the frog goes"""
    l = Layer("close", rgb("#020504"))
    dark = ramp("#020504", "#040a07", "#06100a", "#0a180d", "#0e2010", "#132a13")
    x = -60
    while x < l.w + 100:
        what = rnd.random()
        if what < 0.5:
            for i in range(3): l.mound(x + (i - 1) * 90, 700 + 14 * abs(i - 1), 110 + 50 * rnd.random(), 104 + 34 * rnd.random(), dark, rnd, r=8)
        else:
            for i in range(5): l.leaf(x + i * 16, 690, -math.pi / 2 + (i - 2) * 0.42 + 0.2 * (rnd.random() - 0.5), 150 + 40 * rnd.random(), 24 + 8 * rnd.random(), None, 2)
        x += 420 + 380 * rnd.random()
    x = 250
    while x < l.w:
        for i in range(4): l.leaf(x + i * 34, -24, math.pi / 2 + (rnd.random() - 0.5) * 0.7, 88 + 46 * rnd.random(), 17 + 8 * rnd.random(), None, 2)
        x += 760 + 520 * rnd.random()
    l.save(blur("close"))


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for i, paint in enumerate((far, blurred, behind, ground, lips, plants, black, close)): paint(random.Random(11 + i))

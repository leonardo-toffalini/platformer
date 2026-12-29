#!/usr/bin/env python3
"""Paints the pieces the first level is heaped up of (libs/heap.lua): cushions of moss, of oak leaves and of dry ones, logs, roots, mushrooms, stones
and old husks, what hangs from above, and the black limbs and leaves before the eye. The same hand as the grotto's (grotto.py), but single pieces,
so that the game lays them itself from the rows of a layout. Writes sprites/places/heap.png, heapfront.png and libs/heapsheet.lua, which says where
each piece is.
    python3 tools/spriteGen/heap.py     needs Pillow and numpy"""
import math, os, random
from PIL import Image, ImageDraw
from grotto import (Layer, curve, soft, ramp, rgb, blur, INK, MOSS, OLIVE, STONE, HUSK, LEAF, ROOT)

OAK = ramp("#0b1a18", "#143028", "#214c38", "#336c45", "#54914c", "#8cc063")
DRY = ramp("#170f0f", "#2e1d18", "#4e3022", "#744a2b", "#9c6b3a", "#c99c5c")
BARK = ramp("#120e12", "#241b1c", "#3d2d29", "#5b4336", "#806048", "#ae8a66")
PALE = ramp("#10202a", "#1d3b46", "#315f66", "#52898a", "#84b6ac", "#c9ead6")
CAPS = ramp("#22100f", "#4a2019", "#7e3a22", "#b0602f", "#d79049", "#f3cb86")


class Piece(Layer):
    """a picture of its own, with 0, 0 where it is held: the middle of its foot, or for what hangs of its top"""
    def __init__(self, w, up, down, ink=INK):
        self.w, self.ox, self.oy = w, w // 2, up
        self.img = Image.new("RGBA", (w, up + down), (0, 0, 0, 0))
        self.d, self.ink = Shifted(ImageDraw.Draw(self.img), self.ox, self.oy), ink

    def blade(self, x, y, a, long, wide, c, light, ink=True):
        """one small leaf"""
        def shape(l, w): return [(x - math.cos(a) * l * 0.5, y - math.sin(a) * l * 0.5), (x - math.sin(a) * w, y + math.cos(a) * w), (x + math.cos(a) * l * 0.62, y + math.sin(a) * l * 0.62), (x + math.sin(a) * w, y - math.cos(a) * w)]
        self.d.polygon(shape(long, wide), fill=c + (255,))
        self.d.line([(x - math.cos(a) * long * 0.4, y - math.sin(a) * long * 0.4), (x + math.cos(a) * long * 0.4, y + math.sin(a) * long * 0.4)], fill=light + (255,), width=1)

    def leaves(self, x, y, rx, ry, colors, rnd, light=1.0, long=13):
        """a cushion of leaves that lie over each other like tiles, tips down and out"""
        pts, n = [], int(rx * ry * 0.16)
        for _ in range(n):
            a, d = rnd.random() * 2 * math.pi, math.sqrt(rnd.random())
            u, v = math.cos(a) * d, math.sin(a) * d
            if v > 0.35: continue
            pts.append((u, v, max(0, min(1, (0.22 - 0.64 * v - 0.2 * u + 0.2 * math.sqrt(max(0, 1 - u * u - v * v))) * light))))
        for u, v, _ in pts: self.disc(x + u * rx, y + v * ry, long * 0.5, self.ink)
        for u, v, t in sorted(pts, key=lambda q: q[2] + rnd.random() * 0.3):
            i = min(5, int(t * 5 + rnd.random() * 0.8))
            a = math.pi / 2 - u * 1.2 + (rnd.random() - 0.5) * 1.1
            l = long * (0.8 + 0.5 * rnd.random())
            self.blade(x + u * rx, y + v * ry + 1.5, a, l + 2, l * 0.36 + 1, colors[0], colors[0])
            self.blade(x + u * rx, y + v * ry, a, l, l * 0.34, colors[max(1, i)], colors[min(5, i + 1)])

    def limb(self, pts, r0, r1, colors, rnd):
        """a root or a branch, lit from above, with furrows along it"""
        p = curve(pts)
        n = len(p) - 1
        def r(i): return (r0 + (r1 - r0) * i / n) * (1 + 0.08 * math.sin(i * 0.13 + r0))
        if self.ink:
            for i, (x, y) in enumerate(p): self.disc(x, y, r(i) + 2, self.ink)
        for k, up, c in ((1, 0, 1), (0.84, 0.14, 2), (0.6, 0.32, 3), (0.28, 0.6, 4)):
            for i, (x, y) in enumerate(p): self.disc(x, y - r(i) * up, r(i) * k, colors[c])
        for f in (-0.55, -0.2, 0.12, 0.45, 0.72):
            i = rnd.randrange(0, 30)
            while i < n - 8:
                l = rnd.randrange(14, 46)
                self.d.line([(p[j][0], p[j][1] + r(j) * (f + 0.1 * math.sin(j * 0.15))) for j in range(i, min(n, i + l), 3)] or [(0, 0)], fill=colors[max(0, 2 - int(f * 2 + 1))] + (255,), width=2 if r0 > 12 else 1)
                i += l + rnd.randrange(8, 40)

    def cap(self, x, y, r, tall, colors, stalk, rnd):
        """a mushroom"""
        lean = (rnd.random() - 0.5) * 8
        self.d.line([(x, y), (x + lean * 0.4, y - tall * 0.5), (x + lean, y - tall)], fill=self.ink + (255,), width=int(r * 0.42) + 4)
        self.d.line([(x, y), (x + lean * 0.4, y - tall * 0.5), (x + lean, y - tall)], fill=stalk + (255,), width=max(2, int(r * 0.42)))
        cx, cy = x + lean, y - tall
        self.d.pieslice((cx - r - 2, cy - r * 0.95 - 2, cx + r + 2, cy + r * 0.95 + 2), 180, 360, fill=self.ink + (255,))
        self.d.ellipse((cx - r - 2, cy - r * 0.26 - 1, cx + r + 2, cy + r * 0.26 + 3), fill=self.ink + (255,))
        self.d.pieslice((cx - r, cy - r * 0.92, cx + r, cy + r * 0.92), 180, 360, fill=colors[2] + (255,))
        self.d.ellipse((cx - r, cy - r * 0.24, cx + r, cy + r * 0.24), fill=colors[1] + (255,))
        self.d.pieslice((cx - r * 0.9, cy - r * 0.86, cx + r * 0.6, cy + r * 0.6), 185, 345, fill=colors[3] + (255,))
        self.d.ellipse((cx - r * 0.62, cy - r * 0.76, cx - r * 0.02, cy - r * 0.4), fill=colors[4] + (255,))


class Shifted:
    """an ImageDraw whose 0, 0 lies elsewhere"""
    def __init__(self, d, ox, oy): self.d, self.ox, self.oy = d, ox, oy
    def move(self, p):
        if isinstance(p[0], (tuple, list)): return [(x + self.ox, y + self.oy) for x, y in p]
        return tuple(v + (self.oy if i % 2 else self.ox) for i, v in enumerate(p))
    def __getattr__(self, name):
        f = getattr(self.d, name)
        return lambda p, *a, **k: f(self.move(p), *a, **k)


def mound(kind, i, rnd):
    rx, ry = (52, 68, 84, 60)[i % 4] + rnd.random() * 6, (62, 76, 84, 90)[i % 4]
    p = Piece(int(rx * 2 + 30), int(ry + 14), int(ry * 0.35 + 10))
    if kind == "moss": p.mound(0, 0, rx, ry, MOSS, rnd, light=0.95)
    elif kind == "olive": p.mound(0, 0, rx, ry, OLIVE, rnd, light=0.95)
    elif kind == "oak": p.leaves(0, 0, rx, ry, OAK, rnd)
    elif kind == "dry": p.leaves(0, 0, rx, ry, DRY, rnd, light=0.92)
    elif kind == "caps":
        p = Piece(int(rx * 2 + 30), int(ry + 34), int(ry * 0.35 + 10))
        p.leaves(0, 0, rx, ry * 0.7, DRY, rnd, light=0.7)
        for k in range(7):
            u = (k * 0.37 % 1) * 1.7 - 0.85
            r = 8 + 11 * rnd.random()
            p.cap(u * rx, -ry * 0.62 * math.sqrt(1 - u * u * 0.9) + 26 + 6 * (k % 3), r, 14 + 16 * rnd.random(), PALE if (k + i) % 3 else CAPS, (140, 150, 130), rnd)
    return p


def lying(kind, i, rnd):
    if kind == "log":
        l = (70, 92, 60)[i % 3]
        r = (17, 22, 26)[i % 3]
        p = Piece(l * 2 + 70, r * 2 + 30, 16)
        p.limb([(-l, -r), (-l * 0.3, -r - 5), (l * 0.4, -r + 2), (l, -r - 3)], r, r * 0.86, BARK, rnd)
        p.disc(l + 4, -r - 3, r * 0.8 + 2, INK)
        for k, c in ((0.8, 3), (0.62, 4), (0.44, 3), (0.24, 4)): p.d.ellipse((l + 4 - r * k * 0.7, -r - 3 - r * k, l + 4 + r * k * 0.7, -r - 3 + r * k), fill=BARK[c] + (255,))
        p.grains([(x + rnd.random() * 9, -2 * r + 3 + 9 * rnd.random() + abs(x) * 0.04, 0.5 + 0.4 * rnd.random()) for x in range(int(-l * 0.8), int(l * 0.5), 4) if math.sin(x * 0.05 + i) > -0.2], MOSS, 2.9, rnd)
    elif kind == "knot":
        p = Piece(210, 78, 20)
        for k in range(5):
            y, s = -14 - 11 * (4 - k), rnd.choice((-1, 1))
            p.limb([(-88 * s, y + 24 * rnd.random()), (-30 * s, y - 10 + 16 * rnd.random()), (30 * s, y + 6 - 16 * rnd.random()), (88 * s, y + 24 * rnd.random())], 8 + 5 * rnd.random(), 4 + 3 * rnd.random(), BARK, rnd)
    elif kind == "stone":
        p = Piece(190, 60, 22)
        for k in range(1 + i % 3): p.stone(-23 * (i % 3) + k * 46, -18 + 6 * rnd.random(), 26 + 12 * rnd.random(), 15 + 8 * rnd.random(), (rnd.random() - 0.5) * 0.5, STONE, rnd)
    else:
        p = Piece(230, 110, 22)
        p.husk(0, 4, 84, 78, math.pi * 1.06, math.pi * 1.92, 17, HUSK, rnd)
        for x in (-78, 76): p.mound(x, 18, 32, 34, MOSS, rnd, light=0.8)
    return p


def hanging(kind, i, rnd):
    long = (90, 130, 170, 110)[i % 4]
    if kind == "drape":
        p = Piece(100, 12, long + 22)
        if i % 2: p.drape(-20, -4, 34, long * 0.6, OLIVE, rnd, light=0.8)
        p.drape(6, -4, 44 + 6 * i, long, (MOSS, OLIVE)[i % 2], rnd, light=0.85)
    elif kind == "tail":
        p = Piece(110, 12, long + 24)
        for k in range(5):
            x, l = -36 + 18 * k, long * (0.5 + 0.5 * rnd.random())
            p.limb([(x, -4), (x + 8 * math.sin(k * 2), l * 0.4), (x - 8 * math.sin(k * 3), l * 0.75), (x + 5, l)], 6 + 3 * rnd.random(), 1, BARK, rnd)
    else:
        p = Piece(90, 12, long * 2 + 24)
        p.rope([(-10, -6), (-2, long * 0.7), (-22, long * 1.4), (-12, long * 2)], 10, MOSS, rnd)
        p.rope([(16, -6), (6, long * 0.6), (26, long * 1.2), (18, long * 1.7)], 8, MOSS, rnd)
    return p


def dark(kind, i, rnd):
    ink = rgb("#030606")
    p = {"swag": lambda: Piece(470, 36, 170, ink), "tuft": lambda: Piece(420, 230, 40, ink), "fringe": lambda: Piece(300, 40, 190, ink)}[kind]()
    s = 1 if i % 2 == 0 else -1
    if kind == "swag":
        w, d = 190, 90 + 36 * i
        p.branch([(-w, -24), (-w * 0.4, d * 0.72), (w * 0.1, d), (w * 0.6, d * 0.62), (w, -24)], 16, 12, rnd, 7)
    elif kind == "tuft":
        for k in range(7): p.leaf(-50 + k * 17, 20, -math.pi / 2 + (k - 3) * 0.36 + 0.2 * (rnd.random() - 0.5), 150 + 50 * rnd.random(), 22 + 9 * rnd.random(), None, 2)
    else:
        for k in range(6): p.leaf(-80 + k * 32, -20, math.pi / 2 + (rnd.random() - 0.5) * 0.8, 100 + 70 * rnd.random(), 18 + 8 * rnd.random(), None, 2)
    b = blur("close" if kind in ("tuft", "fringe") else "black")
    p.img = soft(p.img, b)
    return p


def sheet(path, groups, pad, wide=1536):
    """packs the pieces in rows; what it returns is Lua: by kind the frames { x, y, w, h, where it is held x, y }"""
    all_ = [(k, i, p) for k, list_ in groups for i, p in enumerate(list_)]
    x, y, high, at = pad, pad, 0, {}
    for k, i, p in sorted(all_, key=lambda q: -q[2].img.height):
        if x + p.img.width + pad > wide: x, y, high = pad, y + high + pad, 0
        at[k, i] = (x, y)
        x += p.img.width + pad
        high = max(high, p.img.height)
    img = Image.new("RGBA", (wide, y + high + pad), (0, 0, 0, 0))
    out = []
    for k, list_ in groups:
        for i, p in enumerate(list_): img.paste(p.img, at[k, i])
        out.append("    %s = { %s }," % (k, ", ".join("{ %d, %d, %d, %d, %d, %d }" % (*at[k, i], *p.img.size, p.ox, p.oy) for i, p in enumerate(list_))))
    img.save(path, optimize=True)
    print(os.path.basename(path), img.size)
    return "\n".join(out)


if __name__ == "__main__":
    rnd, R = random.Random(5), os.path.join(ROOT, "sprites", "places")
    a = sheet(os.path.join(R, "heap.png"), [(k, [mound(k, i, rnd) for i in range(n)]) for k, n in (("moss", 4), ("olive", 4), ("oak", 4), ("dry", 4), ("caps", 3))]
              + [(k, [lying(k, i, rnd) for i in range(n)]) for k, n in (("log", 3), ("knot", 3), ("stone", 4), ("husk", 1))]
              + [(k, [hanging(k, i, rnd) for i in range(n)]) for k, n in (("drape", 4), ("tail", 3), ("vine", 2))], 14)
    b = sheet(os.path.join(R, "heapfront.png"), [(k, [dark(k, i, rnd) for i in range(n)]) for k, n in (("swag", 2), ("tuft", 2), ("fringe", 2))], 4)
    open(os.path.join(ROOT, "libs", "heapsheet.lua"), "w").write("-- Written by tools/spriteGen/heap.py: where each piece is in sprites/places/heap.png and heapfront.png: { x, y, w, h, where it is held x, y }\nreturn {\n  heap = {\n%s\n  },\n  front = {\n%s\n  },\n}\n" % (a, b))

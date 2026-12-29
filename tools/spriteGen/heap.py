#!/usr/bin/env python3
"""Paints the pieces the first level is heaped up of (libs/heap.lua): cushions of moss, of oak leaves, ivy and dry leaves, ferns, broad leaves, grass,
flowers, logs, stumps, roots, twigs, mushrooms, stones and old husks, each kind in many shapes, so that no two next to each other are the same, what hangs from above, and the black limbs and leaves before the eye. The same hand as the grotto's (grotto.py), but single pieces,
so that the game lays them itself from the rows of a layout. Writes sprites/places/heap.png, heapfront.png and libs/heapsheet.lua, which says where
each piece is.
    python3 tools/spriteGen/heap.py     needs Pillow and numpy"""
import math, os, random
from PIL import Image, ImageDraw
from grotto import (Layer, curve, soft, ramp, rgb, mix, blur, INK, MOSS, OLIVE, STONE, HUSK, LEAF, ROOT)

OAK = ramp("#0b1a18", "#143028", "#214c38", "#336c45", "#54914c", "#8cc063")
DRY = ramp("#170f0f", "#2e1d18", "#4e3022", "#744a2b", "#9c6b3a", "#c99c5c")
BARK = ramp("#120e12", "#241b1c", "#3d2d29", "#5b4336", "#806048", "#ae8a66")
PALE = ramp("#10202a", "#1d3b46", "#315f66", "#52898a", "#84b6ac", "#c9ead6")
CAPS = ramp("#22100f", "#4a2019", "#7e3a22", "#b0602f", "#d79049", "#f3cb86")

IVY = ramp("#0a1614", "#12302a", "#1d4a3a", "#2f6a4a", "#4f8f5c", "#9cc987")
FERN = ramp("#0b1a10", "#173216", "#28521d", "#3f7527", "#649c36", "#a0cc58")
BROAD = ramp("#0a1716", "#14302b", "#1f4b3f", "#346d50", "#5a9562", "#9cc884")
STRAW = ramp("#15150c", "#2c2c16", "#4a4a20", "#6d6a2c", "#98903f", "#c9bd68")
def tone(colors, c, k): return [mix(a, tuple(int(x * (0.25 + 0.15 * i)) for x in rgb(c)), k) for i, a in enumerate(colors)]


class Piece(Layer):
    """a picture of its own, with 0, 0 where it is held: the middle of its foot, or for what hangs of its top"""
    def __init__(self, w, up, down, ink=INK):
        self.w, self.ox, self.oy = w, w // 2, up
        self.img = Image.new("RGBA", (w, up + down), (0, 0, 0, 0))
        self.d, self.ink = Shifted(ImageDraw.Draw(self.img), self.ox, self.oy), ink

    def blade(self, x, y, a, long, wide, c, light, ink=True):
        """one small leaf"""
        def shape(l, w):
            if wide > long * 0.45: return [(x + math.cos(a) * l * u - math.sin(a) * w * v, y + math.sin(a) * l * u + math.cos(a) * w * v) for u, v in ((-0.36, 0), (-0.5, 0.5), (-0.36, 0.95), (0, 0.98), (0.3, 0.55), (0.62, 0), (0.3, -0.55), (0, -0.98), (-0.36, -0.95), (-0.5, -0.5))] # like a heart, as ivy has them
            return [(x - math.cos(a) * l * 0.5, y - math.sin(a) * l * 0.5), (x - math.sin(a) * w, y + math.cos(a) * w), (x + math.cos(a) * l * 0.62, y + math.sin(a) * l * 0.62), (x + math.sin(a) * w, y - math.cos(a) * w)]
        self.d.polygon(shape(long, wide), fill=c + (255,))
        self.d.line([(x - math.cos(a) * long * 0.4, y - math.sin(a) * long * 0.4), (x + math.cos(a) * long * 0.4, y + math.sin(a) * long * 0.4)], fill=light + (255,), width=1)

    def leaves(self, x, y, rx, ry, colors, rnd, light=1.0, long=13, broad=0.34):
        """a cushion of leaves that lie over each other like tiles, tips down and out"""
        pts, n = [], int(rx * ry * 0.16 * (13 / long) ** 1.3)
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
            self.blade(x + u * rx, y + v * ry + 1.5, a, l + 2, l * broad + 1.3, colors[0], colors[0])
            self.blade(x + u * rx, y + v * ry, a, l, l * broad, colors[max(1, i)], colors[min(5, i + 1)])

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

    def frond(self, x, y, a, long, bend, colors, rnd, back=False):
        """the frond of a fern: it rises and bows over, with leaflets to both sides, longest in the middle"""
        p, n = [(x, y)], int(long / 3)
        for i in range(n):
            a += bend * (0.4 + 1.4 * i / n) / n
            p.append((p[-1][0] + math.cos(a) * 3, p[-1][1] + math.sin(a) * 3))
        k = 1 if back else 2
        for ink in (True, False):
            self.d.line(p, fill=(self.ink if ink else colors[k]) + (255,), width=5 if ink else 2, joint="curve")
            for i in range(3, n, 2):
                t = i / n
                b = math.atan2(p[i + 1][1] - p[i][1], p[i + 1][0] - p[i][0]) if i + 1 < len(p) else a
                l = long * 0.2 * math.sin(math.pi * (0.12 + 0.86 * t)) + 3
                for side in (-1, 1):
                    c = b + side * 1.05
                    q = (p[i][0] + math.cos(c) * l * 0.5, p[i][1] + math.sin(c) * l * 0.5)
                    up = -math.sin(c)
                    if ink: self.blade(*q, c, l + 2, 3.4, self.ink, self.ink)
                    else: self.blade(*q, c, l, 2.1, colors[max(1, min(5, k + 1 + (up > 0.1) + (rnd.random() > 0.8)))], colors[min(5, k + 2)])

    def tussock(self, x, y, wide, tall, n, colors, rnd):
        """a tuft of grass"""
        blades = []
        for i in range(n):
            u = rnd.random() * 2 - 1
            blades.append((rnd.random(), u, tall * (0.55 + 0.45 * rnd.random()) * (1 - 0.35 * abs(u))))
        for z, u, h in sorted(blades):
            x0, lean = x + u * wide * 0.4, u * wide * 0.62 + (rnd.random() - 0.5) * 16
            q = curve([(x0, y), (x0 + lean * 0.3, y - h * 0.6), (x0 + lean, y - h * (0.98 - 0.16 * abs(u)))])
            w = 3 + 2 * rnd.random()
            q = q[:max(6, int(len(q) * 0.93))]
            for g, c in ((1.6, self.ink), (0, colors[min(5, 1 + int(z * 4))])):
                m = len(q) - 1
                self.d.polygon([(px - (w * (1 - i / m) + g), py) for i, (px, py) in enumerate(q)] + [(px + (w * (1 - i / m) + g), py) for i, (px, py) in reversed(list(enumerate(q)))], fill=c + (255,))

    def bell(self, x, y, r, c, light):
        """a small flower"""
        self.disc(x, y, r + 1.6, self.ink)
        for k in range(5):
            a = k * 1.257 + x
            self.disc(x + math.cos(a) * r * 0.55, y + math.sin(a) * r * 0.55, r * 0.5, c)
        self.disc(x, y, r * 0.36, light)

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


# the outlines of what grows in cushions: lobes { middle, foot, half its width, height }, the furthest first. None of them is a plain dome but the first
LOBES = [
    [(0, 0, 60, 70)],
    [(-34, 0, 48, 78), (30, 4, 58, 52)],
    [(0, 0, 100, 44)],
    [(26, 0, 44, 92), (-28, 4, 52, 60), (52, 8, 34, 36)],
    [(-56, 0, 40, 50), (0, 0, 46, 70), (58, 2, 42, 44)],
    [(12, 0, 40, 100)],
    [(-40, 0, 74, 40), (46, 0, 46, 66)],
    [(-70, 2, 30, 34), (-22, 0, 36, 48), (28, 2, 34, 38), (72, 4, 28, 28)],
    [(-18, 0, 80, 60), (56, 6, 40, 30), (-66, 8, 30, 26)],
    [(0, 0, 38, 42)],
    [(40, 0, 52, 84), (-10, 0, 46, 66), (-54, 4, 38, 44), (-88, 6, 22, 24)],
    [(0, 0, 66, 88), (-46, 8, 34, 34), (50, 8, 30, 30)],
    [(-30, 0, 34, 70), (22, 0, 32, 80), (0, 8, 56, 30)],
]
WHITE, BLUE, PINK = (rgb("#dfe6d2"), rgb("#e8c86a")), (rgb("#7f8fe0"), rgb("#d8defa")), (rgb("#c98aa8"), rgb("#f6e0d0"))


def on(lobes, u, k=0.7):
    """a place on the upper side of a cushion"""
    x, y, rx, ry = lobes
    return x + u * rx * 0.8, y - ry * k * math.sqrt(1 - u * u * 0.64)


def mound(kind, i, rnd):
    lobes = [(x * (0.92 + 0.16 * rnd.random()), y, rx * (0.92 + 0.16 * rnd.random()), ry * (0.92 + 0.16 * rnd.random())) for x, y, rx, ry in LOBES[(i + {"moss": 0, "olive": 5, "oak": 2, "dry": 7, "ivy": 3, "caps": 6, "bloom": 1}[kind]) % len(LOBES)]]
    if rnd.random() < 0.5: lobes = [(-x, y, rx, ry) for x, y, rx, ry in lobes]
    left, right = min(x - rx for x, _, rx, _ in lobes) - 26, max(x + rx for x, _, rx, _ in lobes) + 26
    lobes = [(x - (left + right) / 2, y, rx, ry) for x, y, rx, ry in lobes]
    p = Piece(int(right - left), int(max(ry - y for _, y, _, ry in lobes) + (40 if kind == "caps" else 18)), int(max(y + ry * 0.35 for _, y, _, ry in lobes) + 12))
    hue = [("#8fd070", 0), ("#c8d060", 0.22), ("#60c0a0", 0.2), ("#e0c060", 0.12), ("#70b0b0", 0.14)][i % 5]
    for n, (x, y, rx, ry) in enumerate(lobes):
        light = 0.82 + 0.16 * (n + 1) / len(lobes)
        if kind in ("moss", "bloom"): p.mound(x, y, rx, ry, tone(MOSS, *hue), rnd, r=(2.9, 3.6, 2.4)[i % 3], light=light)
        elif kind == "olive": p.mound(x, y, rx, ry, tone(OLIVE, *hue), rnd, r=(2.6, 3.4)[i % 2], light=light)
        elif kind == "oak": p.leaves(x, y, rx, ry, tone(OAK, *hue), rnd, light, (13, 17, 11)[i % 3], (0.34, 0.42, 0.28)[i % 3])
        elif kind == "ivy": p.leaves(x, y, rx, ry, tone(IVY, *hue), rnd, light, (17, 20, 14)[i % 3], 0.52)
        else: p.leaves(x, y, rx, ry * (0.8 if kind == "caps" else 1), tone(DRY, ("#d09050", "#b05030", "#a09070")[i % 3], 0.18 * (i % 4 > 0)), rnd, light * (0.76 if kind == "caps" else 0.94), (13, 18, 15)[i % 3], (0.34, 0.4, 0.3)[i % 3])
    if kind == "caps":
        for x, y, rx, ry in lobes:
            many, big = (3, 7, 5, 1)[i % 4], (13, 7, 10, 21)[i % 4]
            for k in range(max(1, int(many * rx / 60))):
                q = on((x, y, rx, ry * 0.8), rnd.random() * 1.8 - 0.9, 0.35 + 0.4 * rnd.random())
                p.cap(q[0], q[1] + 12, big * (0.7 + 0.6 * rnd.random()), big * (1.2 + 0.9 * rnd.random()), (PALE, CAPS, STRAW)[(i + (k % 3 == 2)) % 3], (140, 150, 130), rnd)
    elif kind == "bloom":
        c = (WHITE, BLUE, PINK)[i % 3]
        for x, y, rx, ry in lobes:
            for k in range(int(rx / 6)):
                q = on((x, y, rx, ry), rnd.random() * 2 - 1, 0.25 + 0.65 * rnd.random())
                p.bell(*q, 3.2 + 2 * rnd.random(), *c)
    else: # now and then something small lies or grows on it
        x, y, rx, ry = lobes[-1]
        k = (i * 5 + len(kind)) % 7
        if k == 1:
            for _ in range(4): p.cap(*on(lobes[-1], rnd.random() * 1.6 - 0.8, 0.45), 5 + 3 * rnd.random(), 9 + 5 * rnd.random(), CAPS if kind != "dry" else PALE, (140, 150, 130), rnd)
        elif k == 2: p.limb([(x - rx * 0.8, y - ry * 0.2), (x, y - ry * 0.5), (x + rx * 0.7, y - ry * 0.42)], 5, 2.5, BARK, rnd)
        elif k == 3:
            for j in range(3): p.frond(x + (j - 1) * 6, y - ry * 0.25, -math.pi / 2 + (j - 1) * 0.7, min(62, ry), (j - 1) * 0.9, FERN, rnd)
        elif k == 4: p.stone(x + rx * 0.3, y - ry * 0.12, 17, 11, 0.1, STONE, rnd)
        elif k == 5:
            for _ in range(9):
                q = on(lobes[-1], rnd.random() * 2 - 1, 0.2 + 0.6 * rnd.random())
                p.blade(*q, rnd.random() * 3, 13, 4.4, DRY[0], DRY[0]); p.blade(*q, rnd.random() * 3, 11, 3.6, DRY[3 + _ % 2], DRY[5])
    return p


def growing(kind, i, rnd):
    if kind == "fern":
        n, long = (7, 5, 9, 6)[i % 4], (104, 128, 84, 112)[i % 4]
        p = Piece(int(long * 2.3), int(long * 1.0 + 12), 26)
        c = tone(FERN, *(("#80c060", 0), ("#c0c060", 0.25), ("#50b0a0", 0.25))[i % 3])
        p.mound(0, 14, 44, 30, OLIVE, rnd, light=0.6)
        order = sorted(range(n), key=lambda k: abs(k - (n - 1) / 2) if i % 2 else -abs(k - (n - 1) / 2))
        for k in order:
            u = 2 * k / (n - 1) - 1 + 0.12 * (rnd.random() - 0.5)
            p.frond(u * 12, 4, -math.pi / 2 + u * 0.85, long * (0.8 + 0.25 * rnd.random()), u * 1.5 + 0.25 * (rnd.random() - 0.5), c, rnd, back=k % 2 == 0)
    elif kind == "broad":
        n, long = (6, 8, 5, 7)[i % 4], (74, 60, 92, 82)[i % 4]
        p = Piece(int(long * 2.5), long + 24, 26)
        c = tone(BROAD, *(("#80c060", 0), ("#d0c070", 0.22), ("#6090c0", 0.18))[i % 3])
        p.mound(0, 14, long * 0.5, 26, OLIVE, rnd, light=0.55)
        for k in sorted(range(n), key=lambda k: (k % 2, -abs(k - n / 2))):
            u = 2 * k / (n - 1) - 1
            a, l, w = -math.pi / 2 + u * 1.25 + 0.2 * (rnd.random() - 0.5), long * (0.8 + 0.3 * rnd.random()), long * (0.14 + 0.05 * (i % 3))
            p.leaf(u * 10, 6, a, l, w, c)
            for t in (0.25, 0.42, 0.58):
                x, y = u * 10 + math.cos(a - 0.1) * l * t, 6 + math.sin(a - 0.1) * l * t
                for side in (-1, 1): p.d.line([(x, y), (x + math.cos(a + side * 0.7) * w * 0.55, y + math.sin(a + side * 0.7) * w * 0.55)], fill=c[2] + (255,), width=1)
    else:
        wide, tall = (52, 80, 40, 66)[i % 4], (76, 56, 98, 84)[i % 4]
        p = Piece(wide * 3 + 40, tall + 16, 24)
        p.mound(0, 12, wide * 0.8, 24, OLIVE, rnd, light=0.6)
        p.tussock(0, 6, wide, tall, (34, 48, 28)[i % 3], tone((FERN, STRAW, IVY)[i % 3], "#a0b060", 0.12), rnd)
    return p


def rings(p, x, y, rx, ry):
    p.d.ellipse((x - rx - 2, y - ry - 2, x + rx + 2, y + ry + 2), fill=INK + (255,))
    for k, c in ((1, 2), (0.84, 4), (0.66, 3), (0.48, 4), (0.26, 3)): p.d.ellipse((x - rx * k, y - ry * k, x + rx * k, y + ry * k), fill=BARK[c] + (255,))


def lying(kind, i, rnd):
    bark = tone(BARK, *(("#806050", 0), ("#8a9a8a", 0.3), ("#a06040", 0.2), ("#707a60", 0.25))[i % 4])
    if kind == "log":
        l, r = (70, 96, 58, 110, 44, 84, 64, 100)[i % 8], (17, 22, 27, 14, 24, 18, 13, 25)[i % 8]
        bow = (rnd.random() - 0.5) * 26
        p = Piece(l * 2 + 100, r * 2 + 70, 40)
        if i % 3 == 1: p.limb([(-l * 0.3, -r - 6), (-l * 0.42, -r * 2 - 8), (-l * 0.5, -r * 2 - 18)], 7, 4, bark, rnd)
        p.limb([(-l, -r - bow * 0.2), (-l * 0.3, -r - 5 + bow * 0.4), (l * 0.4, -r + 2 + bow * 0.4), (l, -r - 3)], r, r * (0.86 if i % 2 else 0.7), bark, rnd)
        rings(p, l + 4, -r - 3, r * 0.58, r * 0.8)
        what = i % 4
        if what < 2:
            a, b = (-0.8, 0.5) if what else (-0.3, 0.75)
            p.grains([(x + rnd.random() * 9, -2 * r + 3 + 12 * rnd.random() + abs(x) * 0.04, 0.45 + 0.5 * rnd.random()) for x in range(int(l * a), int(l * b), 3) for _ in range(2)], MOSS, 2.9, rnd)
        elif what == 2:
            for k in range(4): p.cap(-l * 0.6 + k * l * 0.3, -r * 1.7 + 4 * rnd.random(), 6 + 5 * rnd.random(), 9 + 6 * rnd.random(), CAPS, (140, 150, 130), rnd)
        else: p.leaves(-l * 0.35, -r * 1.2, l * 0.4, r * 0.9, IVY, rnd, 0.95, 14, 0.52)
    elif kind == "knot": # roots that lie along each other, straight, bowed, crossing or round a hollow
        p = Piece(270, 140, 46)
        n, way = (5, 3, 6, 4)[i % 4], i % 4
        for k in range(n):
            y, s = -12 - (72 / n) * (n - 1 - k), rnd.choice((-1, 1))
            r = (44 / n) * (0.8 + 0.6 * rnd.random())
            bow = {0: -10, 1: 22, 2: -26, 3: 0}[way] + 14 * (rnd.random() - 0.5)
            tilt = (rnd.random() - 0.5) * (70 if way == 3 else 24)
            p.limb([(-98 * s, y - tilt * 0.5), (-32 * s, y + bow), (34 * s, y + bow * 0.7 + 8 * (rnd.random() - 0.5)), (98 * s, y + tilt * 0.5)], r, r * 0.5, bark, rnd)
    elif kind == "root": # roots that reach down and out from one place
        p = Piece(230, 110, 30)
        n = (4, 6, 5)[i % 3]
        for k in sorted(range(n), key=lambda k: rnd.random()):
            u = 2 * k / (n - 1) - 1
            x = u * 94 + 14 * (rnd.random() - 0.5)
            p.limb([(u * 14, -88), (u * 34, -66 + 18 * rnd.random()), (x * 0.75, -34 - 20 * rnd.random()), (x, 14)], 13 - 5 * abs(u), 4, bark, rnd)
        if i % 2: p.mound(0, -62, 34, 34, MOSS, rnd, light=0.9)
    elif kind == "stump":
        w, h = (44, 58, 36, 50)[i % 4], (62, 46, 84, 70)[i % 4]
        p = Piece(w * 2 + 120, h + 40, 26)
        for s in (-1, 1): p.limb([(s * w * 0.5, -h * 0.5), (s * w * 1.05, -14), (s * (w + 40), 10)], w * 0.32, 5, bark, rnd)
        for k in range(7):
            x = (k / 6 * 2 - 1) * w * 0.8
            p.limb([(x * 1.15, 8), (x, -h * 0.4), (x * 0.96, -h)], w * 0.23, w * 0.2, bark, rnd)
        rings(p, 0, -h, w, w * 0.32)
        if i % 2: p.mound(w * 0.5, -h + 12, w * 0.6, 26, MOSS, rnd, light=0.95)
        else:
            for k in range(3): p.cap(-w * 0.6 + k * 15, -h * 0.2 + 5 * k, 8 + 3 * k, 13, PALE, (140, 150, 130), rnd)
    elif kind == "twigs":
        p = Piece(270, 140, 60)
        for k in range((9, 13, 7)[i % 3]):
            a, l, x, y = (rnd.random() - 0.5) * (0.7 + 0.5 * (i % 2)), 46 + 40 * rnd.random(), (rnd.random() - 0.5) * 40, -8 - 48 * rnd.random()
            p.limb([(x - math.cos(a) * l, y - math.sin(a) * l), (x, y + 5 * (rnd.random() - 0.5)), (x + math.cos(a) * l, y + math.sin(a) * l)], 5 + 2 * rnd.random(), 2.4, bark, rnd)
    elif kind == "stone":
        rock = tone(STONE, *(("#8090a0", 0), ("#90a080", 0.25), ("#a09080", 0.3))[i % 3])
        p = Piece(230, 96, 30)
        for x, y, rx, ry in [[(0, -26, 44, 28)], [(-34, -18, 34, 22), (30, -22, 40, 27)], [(-52, -14, 27, 17), (0, -18, 30, 21), (50, -14, 28, 16)], [(8, -40, 34, 20), (-34, -14, 36, 20), (38, -13, 34, 19)],
                             [(0, -16, 66, 18)], [(-20, -34, 36, 40), (34, -14, 30, 20)], [(-60, -10, 20, 13), (-24, -16, 26, 18), (22, -30, 34, 34), (64, -10, 22, 13)], [(0, -40, 58, 44)]][i % 8]:
            p.stone(x, y, rx, ry, (rnd.random() - 0.5) * 0.5, rock, rnd)
        if i % 8 in (0, 4, 7): p.mound((rnd.random() - 0.5) * 30, (-34, -20, -62)[(0, 4, 7).index(i % 8)], 38, 24, MOSS, rnd, light=0.95)
    elif kind == "pebbles":
        p = Piece(210, 80, 24)
        for k in range((9, 13, 7)[i % 3]):
            r = 9 + 11 * rnd.random()
            x = (rnd.random() - 0.5) * 140
            p.stone(x, -(1 - abs(x) / 90) * 46 * (1 - k / 14) - 4, r * 1.25, r * 0.85, (rnd.random() - 0.5) * 0.8, tone(STONE, ("#a08a70", "#80a090", "#8088b0")[k % 3], 0.22), rnd)
    else:
        p = Piece(270, 128, 26)
        if i % 4 == 0: p.husk(0, 4, 84, 78, math.pi * 1.06, math.pi * 1.92, 17, HUSK, rnd)
        elif i % 4 == 1: p.husk(-6, 8, 100, 44, math.pi * 1.04, math.pi * 1.8, 20, HUSK, rnd, 9)
        elif i % 4 == 2: p.husk(10, 0, 56, 92, math.pi * 0.98, math.pi * 1.7, 15, tone(HUSK, "#a09070", 0.3), rnd, 12)
        else:
            for x, r in ((44, 44), (-36, 58)): p.husk(x, 4, r, r * 1.1, math.pi * 1.05, math.pi * 1.95, 13, HUSK, rnd, 8)
        for x in (-82, 74): p.mound(x + 16 * (rnd.random() - 0.5), 18, 26 + 14 * rnd.random(), 24 + 18 * rnd.random(), (MOSS, OLIVE)[i % 2], rnd, light=0.8)
    return p


def hanging(kind, i, rnd):
    long = (90, 130, 170, 110, 70, 150, 100, 190)[i % 8]
    if kind == "drape":
        p = Piece(170, 14, long + 26)
        c = tone((MOSS, OLIVE, IVY)[i % 3], "#90c060", 0.1)
        for x, w, l in ([(4, 50, 1)], [(-22, 36, 0.6), (16, 46, 1)], [(-38, 34, 0.7), (0, 40, 1), (38, 32, 0.5)], [(0, 90, 1)], [(-46, 26, 1), (-14, 30, 0.6), (18, 28, 0.9), (48, 24, 0.45)])[i % 5]:
            p.drape(x, -4, w, long * l, c, rnd, light=0.85)
    elif kind == "tail":
        p = Piece(150, 14, long + 26)
        n = (5, 3, 7, 4)[i % 4]
        for k in range(n):
            x, l, w = (k - (n - 1) / 2) * 100 / n + 8 * (rnd.random() - 0.5), long * (0.4 + 0.6 * rnd.random()), rnd.random() * 6
            p.limb([(x, -4), (x + 11 * math.sin(w), l * 0.4), (x - 11 * math.sin(w * 1.7), l * 0.75), (x + 8 * math.sin(w * 2.3), l)], (22 / n + 2) * (0.8 + 0.5 * rnd.random()), 1, tone(BARK, "#a08a70", 0.12 * (i % 3)), rnd)
    else:
        p = Piece(130, 14, long * 2 + 26)
        for k in range(1 + i % 3):
            x, l, w = (k - (i % 3) / 2) * 34, long * (1 + rnd.random() * 0.9), rnd.random() * 6
            p.rope([(x, -6)] + [(x + (10 + 10 * rnd.random()) * math.sin(w + j * 1.9), l * j / 4) for j in range(1, 5)], 6 + 4 * rnd.random(), (MOSS, OLIVE)[(i + k) % 2], rnd)
    return p


def dark(kind, i, rnd):
    ink = rgb("#030606")
    p = {"swag": lambda: Piece(470, 36, 190, ink), "tuft": lambda: Piece(560, 260, 70, ink), "fringe": lambda: Piece(320, 40, 210, ink)}[kind]()
    if kind == "swag":
        w, d, low = 190, (90, 126, 60)[i % 3], (0.1, -0.3, 0.4)[i % 3]
        p.branch([(-w, -24), (w * (low - 0.5), d * 0.72), (w * low, d), (w * (low + 0.5), d * 0.62), (w, -24)], 16, 12, rnd, 7)
    elif kind == "tuft":
        if i % 2:
            for k in range(6): p.frond((k - 2.5) * 12, 20, -math.pi / 2 + (k - 2.5) * 0.36, 170 + 30 * rnd.random(), (k - 2.5) * 0.5, [ink] * 6, rnd)
        else:
            for k in range(7): p.leaf(-50 + k * 17, 20, -math.pi / 2 + (k - 3) * 0.36 + 0.2 * (rnd.random() - 0.5), 150 + 50 * rnd.random(), 22 + 9 * rnd.random(), None, 2)
    elif i % 3 == 0:
        for k in range(6): p.leaf(-80 + k * 32, -20, math.pi / 2 + (rnd.random() - 0.5) * 0.8, 100 + 70 * rnd.random(), 18 + 8 * rnd.random(), None, 2)
    elif i % 3 == 1:
        for k in range(5): p.frond(-84 + k * 42, -20, math.pi / 2 + (rnd.random() - 0.5) * 0.7, 120 + 70 * rnd.random(), rnd.random() - 0.5, [ink] * 6, rnd)
    else:
        for k in range(11): p.limb([(-100 + k * 20, -24), (-100 + k * 20 + 12 * math.sin(k * 2), 40), (-100 + k * 20 - 10 * math.sin(k * 3), 60 + 100 * rnd.random())], 9, 2, [ink] * 6, rnd)
    p.img = soft(p.img, blur("close" if kind in ("tuft", "fringe") else "black"))
    return p


def trim(p):
    """cuts off what is empty, but for a rim; the place it is held at stays in the middle"""
    l, t, r, b = p.img.getbbox()
    half, top, low = max(p.ox - l, r - p.ox) + 12, max(0, t - 12), min(p.img.height, b + 4)
    img = Image.new("RGBA", (half * 2, low - top), (0, 0, 0, 0))
    img.paste(p.img, (half - p.ox, -top))
    p.img, p.ox, p.oy = img, half, p.oy - top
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
    def all_(paint, **many): return [(k, [trim(paint(k, i, rnd)) for i in range(n)]) for k, n in many.items()]
    a = sheet(os.path.join(R, "heap.png"), all_(mound, moss=13, olive=11, oak=13, dry=12, ivy=9, caps=9, bloom=6) + all_(growing, fern=8, broad=8, grass=7)
              + all_(lying, log=8, knot=8, root=6, stump=4, twigs=5, stone=8, pebbles=5, husk=4) + all_(hanging, drape=10, tail=8, vine=6), 14, 2048)
    b = sheet(os.path.join(R, "heapfront.png"), all_(dark, swag=3, tuft=4, fringe=6), 4)
    open(os.path.join(ROOT, "libs", "heapsheet.lua"), "w").write("-- Written by tools/spriteGen/heap.py: where each piece is in sprites/places/heap.png and heapfront.png: { x, y, w, h, where it is held x, y }\nreturn {\n  heap = {\n%s\n  },\n  front = {\n%s\n  },\n}\n" % (a, b))

// Latch, the other doorkeeper, in pieces that libs/latch.lua strings along the way he goes: a head, rings with a pair of legs, a
// tail. A house centipede in old lock plates, with light in the keyholes. Faces right, the ground 24 below the origin. Then his
// doors: one for the floor (turned for walls and ceiling), opening upward, and one that stands at the back of the room.
R.hide = ["#160f18", "#2c1f2c", "#4a3440", "#6e4e50", "#9a7264", "#cfa688"];
R.shank = ["#1a1018", "#3c2628", "#6a4434", "#9c6c44", "#cc9c62", "#f0d49a"];
R.brass = ["#23201e", "#4a4232", "#7c6a3e", "#ae9450", "#d8c27a", "#f8ecb4"];
R.wood = ["#1c1216", "#382422", "#5a3a2c", "#7e563a", "#a67a50", "#d2aa78"];
R.fang = ["#1a0c10", "#4a1c1c", "#8a3a26", "#c0683a", "#e8a868", "#fff0cc"];

function fat() { return big(new Part(), 1.3); }
// one leg: it stands on the ground, or curls when he is limp. g: [forward, up]
function shank(p, hx, side, g, dim, limp) {
  var k, f;
  if (limp) { k = [hx + side * 9, 11]; f = [hx + side * 1, 17]; }
  else { k = [hx + side * 13 + g[0] * 0.5, -11 + g[1] * 0.6]; f = [hx + side * 21 + g[0], 18 + g[1]]; }
  var m = [k[0] + (f[0] - k[0]) * 0.55 + side * 2, k[1] + (f[1] - k[1]) * 0.5];
  p.limb([[hx, 4, 2.6], [k[0], k[1], 2]], "shank", dim);
  p.limb([[k[0], k[1], 1.9], [m[0], m[1], 1.5]], "shank", dim - 1); p.limb([[m[0], m[1], 1.5], [f[0], f[1], 0.8]], "shank", dim);
  p.body(k[0], k[1], 2.2, 2.2, 0, "hide", 0); p.limb([[f[0], f[1], 0.8], [f[0] + 4, f[1], 0.8]], "shank", dim);
}
function ring(o, L) {
  var far = L.far = fat(), near = L.near = fat(), b = L.body = fat(), pl = L.plate = fat(), s = o.tail ? 0.8 : 1;
  if (!o.tail) { shank(far, 3, 1, o.limp ? [0, 0] : gait(o.t + 0.45, 7, 6), 1, o.limp); far.ink(); shank(near, -2, -1, o.limp ? [0, 0] : gait(o.t, 7, 6), 0, o.limp); near.ink(); }
  b.body(0, 3, 14 * s, 9.5 * s, 0, "hide", 0, function (u, v, k) { return Math.abs(v - 0.55) < 0.12 ? k - 1 : hash(Math.round(u * 12), Math.round(v * 8)) > 0.86 ? k + 1 : k; });
  if (o.tail) [-1, 1].forEach(function (d) { b.tube([[-8, 3 + d * 3, 2.4], [-22, 2 + d * 9, 1.6], [-36, 1 + d * (13 + 3 * wave(o.t)), 1], [-50, 5 + d * (12 - 4 * wave(o.t)), 0.6]], "shank", function (t, v, k, q) { return q % 8 < 2 ? 1 : k; }); });
  b.ink();
  // the plate: worn brass, bent over his back, riveted, a keyhole in it with light behind
  pl.body(-1, -3, 13 * s, 9 * s, 0, "brass", 0.06, function (u, v, k) {
    if (v > 0.42) return null;
    if (v > 0.26) return 1;
    if (Math.abs(u) > 0.62 && Math.abs(Math.abs(u) - 0.74) < 0.1 && Math.abs(v + 0.1) < 0.12) return 5;
    return hash(Math.floor(u * 7), Math.floor(v * 6) + 3) > 0.8 ? Math.max(0, k - 2) : k; });
  pl.ink();
  if (!o.tail) { pl.keep = true; pl.body(-1, -6, 2, 2, 0, "glow", 0, function () { return o.limp ? 0 : 3; }); pl.limb([[-1, -5, 0.8], [-1, -2, 1.2]], o.limp ? "ink" : "glow", 0); }
}
function head(o, L) {
  var j = o.jaw || 0, far = L.far = fat(), b = L.body = fat(), pl = L.plate = fat(), n = L.near = fat(), d = o.droop || 0;
  // feelers, longer than his head is
  [[-1, 1], [0, 0]].forEach(function (f) { far.tube([[10 + f[0] * 3, -7, 1.8], [24, -24 + d * 14 + f[1] * 7, 1.5], [38, -31 + d * 34 + f[1] * 12 + 2 * wave(o.t), 1.1], [51, -22 + d * 36 + f[1] * 16 - 3 * wave(o.t), 0.7]], "shank", function (t, v, k, q) { return q % 6 < 1.5 ? 0 : k - f[1]; }); }); far.ink();
  shank(n, -4, -1, [0, 0], 0, o.limp); n.ink();
  // the claw behind, then his face, then the claw in front
  function claw(p, x, dim) { // s: the near one swings down, the far one up
    var s = dim ? -1 : 1;
    p.tube([[x - 5, 8, 3.6], [x + 6, 11 + s * j * 3, 3.8], [x + 17, 10 + s * j * 9, 2.4], [x + 25 - j * 3, 4 + s * j * 9, 0.6]], "fang", function (t, v, k) { return t > 0.66 ? (v < 0 ? 0 : 1) : Math.abs(t - 0.4) < 0.03 ? 0 : k - dim; });
  }
  var c = fat(); claw(c, 5, 1); c.ink(); b.stamp(c);
  c = fat(); c.body(0, 1, 18, 13, 0.06, "hide", -0.08, function (u, v, k) { return Math.abs(u + 0.5) < 0.05 ? 0 : hash(Math.round(u * 15), Math.round(v * 11)) > 0.85 ? k + 1 : k; });
  c.limb([[13, 7, 3], [18, 10 + j * 3, 1.6]], "fang", 1); c.ink(); b.stamp(c);
  c = fat(); claw(c, 0, 0); c.ink(); b.stamp(c);
  pl.body(-5, -5, 14, 9, -0.05, "brass", 0.1, function (u, v, k) { if (v > 0.4) return null; if (v > 0.24) return 1; if (Math.abs(u + 0.72) < 0.1 && Math.abs(v + 0.1) < 0.14) return 5; return hash(Math.floor(u * 8), Math.floor(v * 6) + 8) > 0.8 ? k - 2 : k; });
  pl.limb([[2, -9, 2.4], [11, -11, 1.4]], "brass", 0); // a brow of it, over his eye
  pl.ink(); pl.keep = true;
  // a many-sided eye: it holds the light, and dims with him
  pl.body(9, -3, 5.6, 4.8, 0.2, "amber", 0, function (u, v, k) { if (u * u + v * v > 0.72) return 0; if (o.eye === 0) return 1; return clamp(Math.round(o.eye * 3.1 + v * 1.2 - (u * u + v * v)), 1, 4); });
  pl.body(15, -1, 1.7, 1.7, 0, "amber", 0, function () { return o.eye === 0 ? 1 : 3; });
}
function hatch(o, L) { // o.open: 0 only a crack; the leaves stand on both sides of it
  var b = L.body = new Part(), p = L.plate = new Part(), a = o.open * 1.9, half = 47;
  b.keep = true;
  if (o.open > 0) for (var y = -7; y <= 4; y++) for (var x = -half; x <= half; x++) { var e = x * x / (half * half) + (y + 1) * (y + 1) / 36; if (e <= 1) b.dot(x, y, e > 0.8 ? "wood" : "glow", e > 0.8 ? 0 : clamp(Math.round(4.6 - e * 4.4), 0, 5)); }
  else b.limb([[-half, -1, 2.6], [half, -1, 2.6]], "wood", 1);
  b.ink();
  [-1, 1].forEach(function (s) { var q = new Part(), c = Math.cos(a), n = Math.sin(a), len = 45, i;
    if (o.open === 0) q.limb([[s * half, -3, 3], [s * 2, -3, 3]], "wood", 0);
    else { q.limb([[s * half, -2, 3.4], [s * (half - c * len), -2 - n * len, 3.4]], "wood", 0); q.line([[s * half, -4], [s * (half - c * len), -4 - n * len]], "wood", 4); }
    for (i = 1; i < 4; i++) { var t = i / 3.6, X = o.open ? s * (half - c * len * t) : s * (half - 45 * t), Y = o.open ? -2 - n * len * t : -3; q.body(X, Y, 2, 2, 0, "brass", 0); }
    q.body(s * half, -2, 4.4, 4.4, 0, "brass", 0); q.ink(); p.stamp(q); });
}
function backDoor(o, L) { // 104 high, on the ground at 52
  var b = L.far = new Part(), d = L.body = new Part(), p = L.plate = new Part();
  function arch(x, y, w, top) { return y > top + w ? Math.abs(x) <= w : x * x + (y - top - w) * (y - top - w) <= w * w; }
  for (var y = -54; y <= 52; y++) for (var x = -40; x <= 40; x++) {
    if (arch(x, y, 33, -52) && !arch(x, y, 26, -44)) b.dot(x, y, "wood", (x * 0.5 + 60 + 2 * wave(y / 40)) % 5 < 1.2 ? 0 : x < 0 ? 3 : 2);
    else if (arch(x, y, 26, -44)) { // what is behind it: light, and then bark
      if (o.open) { var u = (x + 26) / 52; b.dot(x, y, "glow", clamp(Math.round((2.2 + 1.2 * Math.min(1, o.open) - 0.8 * Math.max(0, o.open - 1)) - Math.abs(y - 10) / 38 - (u > 0.75 ? 1 : 0)), 0, 4)); }
      var edge = o.open <= 1 ? 26 - 11 * o.open : 15 - 25 * (o.open - 1); // the leaf turns on its left side
      if (x <= edge) { var X = (x + 26) / (edge + 26) * 52, dark = o.open; d.dot(x, y, "wood", clamp((X % 13 < 1.6 ? 0 : hash(Math.floor(X / 13), Math.floor(y / 9)) > 0.6 ? 2 : 3) - (dark > 1 ? 1 : 0), 0, 5)); }
    }
  }
  b.ink(); d.ink();
  var e = o.open <= 1 ? 26 - 11 * o.open : 15 - 25 * (o.open - 1), w = (e + 26) / 52;
  [-22, 28].forEach(function (y) { p.limb([[-25, y, 2.4], [-26 + 40 * w, y, 1.4]], "brass", 1); });
  p.body(-26 + 43 * w, 6, 4.5 * Math.max(0.5, w), 7, 0, "brass", 0); p.ink(); p.keep = true;
  p.body(-26 + 43 * w, 4, 1.5, 1.8, 0, o.open ? "glow" : "ink", 0, function () { return o.open ? 3 : 0; }); p.limb([[-26 + 43 * w, 5, 0.8], [-26 + 43 * w, 9, 1]], o.open ? "glow" : "ink", 0);
}
function pose(o) { var L = {}; ({ head: head, ring: ring, hatch: hatch, back: backDoor })[o.kind](o, L); if (L.plate) L.plate.out = L.plate.out.filter(function (d) { return !L.plate.r[d[0]]; }); return L; }
var frames = [];
seq(2, function (t) { frames.push({ kind: "head", t: t + 0.2, eye: 1 }); }); // calm
frames.push({ kind: "head", t: 0, jaw: -0.1, eye: 0.9, droop: 0.2 }, { kind: "head", t: 0.1, jaw: 0.6, eye: 1.3 }, { kind: "head", t: 0.3, jaw: 1.05, eye: 1.5, droop: -0.15 }); // jaws
frames.push({ kind: "head", t: 0.3, jaw: 1.05, eye: 1.5, droop: -0.15 }, { kind: "head", t: 0.4, jaw: -0.3, eye: 1.5, droop: 0.3 }, { kind: "head", t: 0.5, jaw: 0.05, eye: 1.3, droop: 0.1 }); // bite
seq(2, function (t) { frames.push({ kind: "head", t: t, jaw: 0.6, eye: 0.5 + 0.3 * t, droop: 0.8 }); }); // dazed
frames.push({ kind: "head", t: 0, jaw: 0.2, eye: 0, droop: 1.05, limp: true }); // limp
seq(8, function (t) { frames.push({ kind: "ring", t: t }); }); frames.push({ kind: "ring", t: 0, limp: true });
seq(2, function (t) { frames.push({ kind: "ring", tail: true, t: t + 0.25 }); });
[0, 0.35, 0.7, 1].forEach(function (k) { frames.push({ kind: "hatch", open: k }); });
[0, 1, 2].forEach(function (k) { frames.push({ kind: "back", open: k }); });
SNAP = { limp: 1, tail: 1 };
draw(frames, pose);

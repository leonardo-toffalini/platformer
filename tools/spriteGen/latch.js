// Latch, the other doorkeeper, in pieces that libs/latch.lua strings along the way he goes: a head, rings with a pair of legs, a
// tail. A house centipede in old lock plates, with light in the keyholes. Faces right, the ground 24 below the origin. Then his
// doors: one for the floor (turned for walls and ceiling), opening upward, and one that stands at the back of the room.
R.hide = ["#160f18", "#2c1f2c", "#4a3440", "#6e4e50", "#9a7264", "#cfa688"];
R.shank = ["#1a1018", "#3c2628", "#6a4434", "#9c6c44", "#cc9c62", "#f0d49a"];
R.brass = ["#2a1a1e", "#5a3a2a", "#94682e", "#cc9a42", "#f0cc74", "#fff4c0"];
R.verd = ["#12292e", "#1f4a4a", "#357468", "#5aa088", "#94ccaa", "#d4f0d0"]; // brass gone green
R.wood = ["#1c1216", "#382422", "#5a3a2c", "#7e563a", "#a67a50", "#d2aa78"];
R.fang = ["#1a0c10", "#4a1c1c", "#8a3a26", "#c0683a", "#e8a868", "#fff0cc"];

function fat() { return big(new Part(), 1.3); }
// one leg: it stands on the ground, or curls when he is limp. g: [forward, up]
function shank(p, hx, side, g, dim, limp) {
  var k, f;
  if (limp) { k = [hx + side * 9, 11]; f = [hx + side * 1, 17]; }
  else { k = [hx + side * 14 + g[0] * 0.5, -15 + g[1] * 0.6]; f = [hx + side * 23 + g[0], 18 + g[1]]; }
  function band(t, v, k, q) { return q % 9 < 3 ? ["hide", Math.max(1, k)] : k; } // banded, as house centipedes are
  p.tube([[hx, 4, 3], [mix(hx, k[0], 0.5), mix(4, k[1], 0.5), 3.1], [k[0], k[1], 1.9]], "shank", band, dim);
  p.tube([[k[0], k[1], 2], [mix(k[0], f[0], 0.5) + side * 2.5, mix(k[1], f[1], 0.5), 1.6], [f[0], f[1], 0.8]], "shank", band, dim);
  if (!limp) for (var i = 1; i < 4; i++) { var x = mix(k[0], f[0], i / 4) + side * 2, y = mix(k[1], f[1], i / 4); p.limb([[x, y, 0.8], [x + side * 4, y + 2.5, 0.4]], "shank", dim); }
  p.body(k[0], k[1], 2.4, 2.4, 0, "brass", 0, function (u, v, q) { return Math.max(0, q - dim); }); p.limb([[f[0], f[1], 0.8], [f[0] + 5, f[1], 0.6]], "shank", dim);
}
// brass, tarnished green where the hand of time didn't rub it
function worn(u, v, k, seed) { var h = hash(Math.floor(u * 7), Math.floor(v * 6) + seed); return v > -0.25 && h > 0.6 || h > 0.9 ? ["verd", clamp(k, 1, 4)] : h < 0.12 ? Math.max(0, k - 1) : k; }
// a keyhole in its shield, z times as big. lit 0..1
function keyhole(p, x, y, z, lit) {
  p.keep = true; p.body(x, y + 1.4 * z, 4 * z, 5.2 * z, 0, "brass", 0, function (u, v) { return u * u + v * v > 0.62 ? (u + v < 0 ? 5 : 2) : 0; });
  p.body(x, y, 1.9 * z, 1.9 * z, 0, "glow", 0, function () { return lit ? 4 : 0; }); p.limb([[x, y + z, 0.7 * z], [x, y + 4 * z, 1.2 * z]], lit ? "glow" : "ink", -1);
}
function ring(o, L) {
  var far = L.far = fat(), near = L.near = fat(), b = L.body = fat(), pl = L.plate = fat(), s = o.tail ? 0.8 : 1;
  if (!o.tail) { shank(far, 3, 1, o.limp ? [0, 0] : gait(o.t + 0.45, 7, 6), 1, o.limp); far.ink(); shank(near, -2, -1, o.limp ? [0, 0] : gait(o.t, 7, 6), 0, o.limp); near.ink(); }
  b.body(0, 3, 14 * s, 9.5 * s, 0, "hide", 0, function (u, v, k) { return Math.abs(v - 0.55) < 0.12 ? k - 1 : hash(Math.round(u * 12), Math.round(v * 8)) > 0.86 ? k + 1 : k; });
  if (o.tail) [-1, 1].forEach(function (d) { b.tube([[-8, 3 + d * 3, 2.4], [-22, 2 + d * 9, 1.6], [-36, 1 + d * (13 + 3 * wave(o.t)), 1], [-50, 5 + d * (12 - 4 * wave(o.t)), 0.6]], "shank", function (t, v, k, q) { return q % 8 < 2 ? 1 : k; }); });
  b.ink();
  // the plate: worn brass, bent over his back, riveted, its hind edge lifted; in it a keyhole with light behind
  pl.limb([[-8 * s, -8 * s, 4 * s], [-15 * s, -11 * s, 0.8]], "brass", 1);
  pl.body(-1, -3, 13.5 * s, 10 * s, 0, "brass", 0.06, function (u, v, k) { return v > 0.42 ? null : v > 0.28 ? (Math.floor(u * 9 + 40) % 2 ? 1 : 3) : v > 0.2 ? 0 : worn(u, v, k, 3); });
  [-0.72, 0.68].forEach(function (u) { pl.body(-1 + u * 13 * s, -4 * s, 1.5, 1.5, 0, "brass", 0, function (a, b) { return a + b < 0 ? 5 : 2; }); });
  if (!o.tail) keyhole(pl, -1, -5.5, 1, o.limp ? 0 : 1);
  pl.ink();
}
function head(o, L) {
  var j = o.jaw || 0, far = L.far = fat(), b = L.body = fat(), pl = L.plate = fat(), n = L.near = fat(), d = o.droop || 0;
  // feelers, longer than his head is
  [[-1, 1], [0, 0]].forEach(function (f) { far.tube([[10 + f[0] * 3, -7, 1.8], [24, -24 + d * 14 + f[1] * 7, 1.5], [38, -31 + d * 34 + f[1] * 12 + 2 * wave(o.t), 1.1], [51, -22 + d * 36 + f[1] * 16 - 3 * wave(o.t), 0.7]], "shank", function (t, v, k, q) { return q % 6 < 1.5 ? 0 : k - f[1]; }); }); far.ink();
  shank(n, -4, -1, [0, 0], 0, o.limp); n.ink();
  // the claw behind, then his face, then the claw in front
  function claw(p, x, dim) { // s: the near one swings down, the far one up
    var s = dim ? -1 : 1;
    p.tube([[x - 5, 8, 3.6], [x + 6, 12 + s * j * 3, 4.6], [x + 18, 11 + s * j * 9, 3], [x + 28 - j * 3, 3 + s * j * 9, 0.6]], "fang", function (t, v, k) { return t > 0.86 ? 5 - dim : t > 0.62 ? (v < 0 ? 1 : 0) : Math.abs(t - 0.4) < 0.03 || Math.abs(t - 0.2) < 0.02 ? 0 : k - dim; });
  }
  var c = fat(); claw(c, 5, 1); c.ink(); b.stamp(c);
  c = fat(); c.body(0, 1, 18, 13, 0.06, "hide", -0.08, function (u, v, k) { return Math.abs(u + 0.5) < 0.05 ? 0 : hash(Math.round(u * 15), Math.round(v * 11)) > 0.85 ? k + 1 : k; });
  c.limb([[13, 7, 3], [18, 10 + j * 3, 1.6]], "fang", 1); c.ink(); b.stamp(c);
  c = fat(); claw(c, 0, 0); c.ink(); b.stamp(c);
  [[-13, -9, -25, -17], [-8, -12, -18, -24], [-1, -13, -8, -26]].forEach(function (q, i) { pl.limb([[q[0], q[1], 3.4], [q[2], q[3] + d * 3, 0.7]], i % 2 ? "verd" : "brass", 0); }); // a crest, cut like the bit of a key
  pl.body(-4, -5, 16, 10.5, -0.05, "brass", 0.1, function (u, v, k) { return v > 0.42 ? null : v > 0.28 ? (Math.floor(u * 10 + 40) % 2 ? 1 : 3) : v > 0.21 ? 0 : worn(u, v, k, 8); });
  pl.limb([[-2, -11, 2.6], [8, -11, 2.4], [18, -6, 0.9]], "brass", 0); // the visor, over his eye
  [[-16, -4], [-13, -9]].forEach(function (q) { pl.body(q[0], q[1], 1.5, 1.5, 0, "brass", 0, function (a, b) { return a + b < 0 ? 5 : 2; }); });
  keyhole(pl, -6, -6, 1.15, o.eye === 0 ? 0 : 1);
  pl.ink(); pl.keep = true;
  // a many-sided eye: it holds the light, and dims with him
  pl.body(9.5, -2.5, 6.8, 5.6, 0.25, "amber", 0, function (u, v) { var e = u * u + v * v; if (e > 0.76) return 0; if (v < -0.35 + u * 0.3) return 0; if (o.eye === 0) return 1;
    return clamp(Math.round(o.eye * 3.3 + 0.8 - Math.sqrt((u - 0.2) * (u - 0.2) + (v - 0.15) * (v - 0.15)) * 2.2 - ((Math.floor(u * 4.6 + 20) + Math.floor(v * 3.8 + 20)) % 2) * 0.9), 1, 5); });
  pl.body(16, 0.5, 1.8, 1.8, 0, "amber", 0, function () { return o.eye === 0 ? 1 : 4; });
}
function hatch(o, L) { // o.open: 0 only a crack; the leaves stand on both sides of it
  var b = L.body = new Part(), p = L.plate = new Part(), a = o.open * 1.9, half = 47;
  b.keep = true;
  if (o.open > 0) for (var y = -7; y <= 4; y++) for (var x = -half; x <= half; x++) { var e = x * x / (half * half) + (y + 1) * (y + 1) / 36; if (e <= 1) b.dot(x, y, e > 0.8 ? "wood" : "glow", e > 0.8 ? 0 : clamp(Math.round(4.6 - e * 4.4), 0, 5)); }
  else b.limb([[-half, -1, 2.6], [half, -1, 2.6]], "wood", 1);
  b.ink();
  [-1, 1].forEach(function (s) { var q = new Part(), c = Math.cos(a), n = Math.sin(a), len = 45, i;
    if (o.open === 0) q.limb([[s * half, -3, 3], [s * 2, -3, 3]], "wood", 0);
    else { q.limb([[s * half, -2, 3.4], [s * (half - c * len), -2 - n * len, 3.4]], "wood", 0); q.line([[s * half, -4], [s * (half - c * len), -4 - n * len]], "wood", 4); q.body(s * (half - c * len), -2 - n * len, 3.6, 3.6, 0, "verd", 0); }
    for (i = 1; i < 4; i++) { var t = i / 3.6, X = o.open ? s * (half - c * len * t) : s * (half - 45 * t), Y = o.open ? -2 - n * len * t : -3; q.body(X, Y, 2, 2, 0, "brass", 0); }
    q.body(s * half, -2, 4.4, 4.4, 0, "brass", 0); q.ink(); p.stamp(q); });
}
function frame(x, y) { // staves up the sides, wedges round the top; lit from the left
  var top = y < -19, a = Math.atan2(y + 19, x), r = top ? Math.sqrt(x * x + (y + 19) * (y + 19)) : Math.abs(x), cut = top ? (a + 7) % (PI / 7) < 0.045 : (y + 80) % 18 < 1;
  return cut ? 0 : r > 31.5 ? (x < 0 || y < -40 ? 4 : 1) : r < 27.5 ? 1 : hash(Math.floor(top ? a * 9 : y / 7), Math.floor(r / 2)) > 0.7 ? 2 : x < 6 ? 3 : 2;
}
function backDoor(o, L) { // 104 high, on the ground at 52
  var b = L.far = new Part(), d = L.body = new Part(), p = L.plate = new Part();
  function arch(x, y, w, top) { return y > top + w ? Math.abs(x) <= w : x * x + (y - top - w) * (y - top - w) <= w * w; }
  for (var y = -54; y <= 52; y++) for (var x = -40; x <= 40; x++) {
    if (arch(x, y, 33, -52) && !arch(x, y, 26, -44)) b.dot(x, y, "wood", frame(x, y));
    else if (arch(x, y, 26, -44)) { // what is behind it: light, and then bark
      if (o.open) { var u = (x - 6) / 26, v = (y - 8) / 46; b.dot(x, y, "glow", clamp(Math.floor(3.9 + 0.5 * Math.min(1, o.open) - 0.5 * Math.max(0, o.open - 1) - (u * u + v * v) * 2.6 + ((x + y) % 2 ? 0.25 : -0.25)), 0, 5)); }
      var edge = o.open <= 1 ? 26 - 11 * o.open : 15 - 25 * (o.open - 1); // the leaf turns on its left side
      if (x <= edge) { var X = (x + 26) / (edge + 26) * 52, dark = o.open; d.dot(x, y, "wood", clamp((X % 13 < 1.6 ? 0 : X % 13 < 3 ? 4 : hash(Math.floor(X / 2.2), Math.floor((y + 6 * hash(Math.floor(X / 2.2), 2)) / 14)) > 0.62 ? 2 : 3) - (dark > 1 ? 1 : 0), 0, 5)); }
    }
  }
  b.ink(); d.ink();
  var e = o.open <= 1 ? 26 - 11 * o.open : 15 - 25 * (o.open - 1), w = (e + 26) / 52;
  [-22, 28].forEach(function (y) { p.limb([[-25, y, 2.6], [-26 + 38 * w, y, 1.5]], "verd", 0); // strap hinges that end in a curl
    [[0, 0], [2, -3], [5, -4.5], [6, -2]].reduce(function (a, b) { p.limb([[-26 + (38 + a[0]) * w, y + a[1], 1.2], [-26 + (38 + b[0]) * w, y + b[1], 1]], "verd", 0); return b; }); [-0.02, 0.22, 0.46].forEach(function (t) { p.body(-23 + 52 * t * w, y, 1.2, 1.2, 0, "brass", 0, function () { return 5; }); }); });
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

// What hangs with a light in it, the origin where its vine is tied on: a seed pod grown round a glow, and a cage of roots
// with fireflies caught in it. Four frames each: the lights in them move. t: 0..1 through that
// NAME "pods": the pod again, in every way it swings (SWINGS, radians, libs/decor.lua has the same), four frames for each.
// NAME "cagehalves": the two halves of a cage that has split, the left one first, each swung out further and further
function fly(p, x, y, k) { p.dot(x, y, "glow", 5); [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) { p.dot(x + d[0], y + d[1], "glow", k); }); }
// wood: what it is made of, rib: every other stay, tie: what is wound round it, green: its leaves
var MADE = NAME !== "hanging-wilds" ? [["bark", "grey", "reed", "oak"]] : [["wine", "bark", "pale", "vine"], ["straws", "grass", "grass", "grass"], ["paper", "root", "reed", "rush"]];
function pod(L, t, m) {
  var b = L.light = new Part(), c = L.cage = new Part(), h = L.top = new Part(); b.keep = true;
  b.body(0, 14, 9, 12.5, 0, "glow", 0, function (u, v, k) { var d = u * u + (v - 0.15) * (v - 0.15) * 1.3; return d < 0.12 + 0.05 * wave(t) ? 5 : d < 0.38 ? 4 : d < 0.7 ? 3 : 2; }); b.ink(true);
  [-1, -0.42, 0.18, 0.72].forEach(function (k, i) { var q = []; for (var j = 0; j <= 10; j++) { var a = j / 10; q.push([k * 9.6 * Math.sin(PI * (0.12 + a * 0.88)), 2 + a * 25, 0.9]); } c.line(q, m[0], i < 2 ? 3 : 2); });
  c.limb([[0, 26, 1.8], [0.5, 30, 0.8], [-0.5, 33, 0.4]], m[0], 0);
  h.body(0, 2, 7, 3.6, 0, m[0], 0); h.limb([[0, -3, 1.4], [0, 1, 2]], m[0], 0);
  for (var i = 0; i < 4; i++) h.leaf(0, 1, [2.75, 2.2, 0.95, 0.4][i], 11, 2.1, m[3], i > 1 ? 1 : 0);
  h.ink(true);
}
function cage(L, t, m) {
  var b = L.inside = new Part(), l = L.light = new Part(), c = L.cage = new Part(), h = L.top = new Part(), i; l.keep = true;
  b.body(0, 22, 14, 18, 0, m[0], 0, function (u, v) { return u * u + v * v < 0.45 ? 1 : 0; });
  for (i = 0; i < 6; i++) { var a = 2 * PI * (t + i / 6); fly(l, [-11, -4, 4, 11][i % 4] + Math.round(Math.sin(a) * 1.4), Math.round(14 + (i * 7) % 17 + 3 * Math.cos(a)), i % 2 ? 3 : 4); }
  for (i = -2; i <= 2; i++) { var q = []; for (var j = 0; j <= 12; j++) { var s = j / 12; q.push([Math.sin(PI * Math.pow(s, 0.85)) * i * 7.6 + Math.sin(s * 9 + i) * 1.1, 1 + 41 * s, 1.5]); } if (m[0] === "paper") q.forEach(function (p) { p[2] = 2.3; }); // leaves of paper, light between them
    c.limb(q, i % 2 ? m[0] : m[1], Math.abs(i) > 1 ? 1 : 0); }
  [12, 31].forEach(function (y) { var q = []; for (var j = 0; j <= 10; j++) q.push([-15 + 3 * j, y + Math.sin(PI * j / 10) * 4, 1.3]); c.limb(q, m[2], 1); });
  c.ink(true);
  h.limb([[0, -4, 1.6], [0, 1, 3.4], [-3, 5, 1.6]], m[0], 0); h.limb([[0, 41, 2.8], [2, 46, 1.4], [0, 51, 0.6]], m[0], 0); h.limb([[-4, 40, 1.6], [-7, 46, 0.6]], m[0], 1); h.ink(true);
}
function half(d) { return function (L, t, m) { // d: -1 the left side, 1 the right one
  var b = L.inside = new Part(), c = L.cage = new Part(), h = L.top = new Part(), i, j;
  b.body(0, 22, 14, 18, 0, m[0], 0, function (u, v) { return u * d < 0 ? null : u * u + v * v < 0.45 ? 1 : 0; });
  for (i = 0; i <= 2; i++) { var q = []; for (j = 0; j <= 12; j++) { var s = j / 12; q.push([Math.sin(PI * Math.pow(s, 0.85)) * d * Math.max(i, 0.12) * 7.6 + Math.sin(s * 9 + i * d) * (i ? 1.1 : 0.7), 1 + 41 * s, i ? 1.5 : 1.1]); }
    c.limb(q, i % 2 ? m[0] : m[1], i > 1 ? 1 : 0); }
  [12, 31].forEach(function (y, n) { var q = []; for (j = 0; j <= 5; j++) q.push([d * 3 * j, y + Math.sin(PI * (j + 5) / 10) * 4, 1.3]); c.limb(q, m[2], 1); // what was wound round it, torn: its end hangs
    c.limb([[0, y + 4, 1.2], [-d * 2, y + 6 + n, 0.9], [-d * 2.5, y + 10 + n * 2, 0.5]], m[2], 0); });
  c.ink(true);
  h.limb([[0, -4, 1.6], [d * 0.8, 1, 2.6], [d * 3, 5, 1.6]], m[0], d > 0 ? 1 : 0); h.limb([[d, 41, 2.2], [d * 3, 46, 1.2], [d * (d > 0 ? 2 : 4), d > 0 ? 51 : 48, 0.6]], m[0], d > 0 ? 1 : 0); h.ink(true);
}; }
var frames = [], SWINGS = [0, 0.03, 0.06, 0.09, 0.13, 0.19, 0.28, 0.4, 0.56, 0.75], OPENS = 16;
if (NAME === "pods") SWINGS.slice(1).reverse().map(function (a) { return -a; }).concat(SWINGS).forEach(function (a) { for (var i = 0; i < 4; i++) frames.push([pod, i / 4, MADE[0], a]); });
else if (NAME === "cagehalves") [-1, 1].forEach(function (d) { for (var i = 0; i < OPENS; i++) frames.push([half(d), 0, MADE[0], -d * i * 0.06]); });
else MADE.forEach(function (m) { [pod, cage].forEach(function (k) { for (var i = 0; i < 4; i++) frames.push([k, i / 4, m]); }); });
draw(frames, function (f) { var L = {}; SPUN = f[3] || 0; f[0](L, f[1], f[2]); return L; });

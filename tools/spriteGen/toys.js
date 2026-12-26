// What the frog can play with (libs/toy.lua), its foot on the origin, or its thread for what hangs. Nothing here ends in a point: only
// what hurts does. libs/toy.lua counts the frames, in the order at the end.
var frames = [];
function add(f) { for (var i = 1; i < arguments.length; i++) frames.push([f, arguments[i]]); }
function each(n, fn) { for (var i = 0; i < n; i++) fn(i); }

// f(a, s) once for every way it can lean
function eachLean(tall, f, a) { LEANS.forEach(function (s) { add(function (L) { f(a)(L, gives(s, tall)); bend(0); }, 0); }); }

// one reed, to be cut anywhere: its stem stands straight up from the origin. n: which, s: how hard the breeze blows, -1..1
function reed(n) { return function (L, s) {
  var st = L.stem = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(), h = [62, 52, 44][n], lean = s * 7, side = n === 1 ? -1 : 1, i;
  stem(st, 0, 3, h, lean, 1.7, "willow", 0);
  [0.3, 0.55].forEach(function (t) { var q = stalk(0, 3, h, lean, t); st.dot(q[0], q[1], "reed", 1); st.dot(q[0] + 1, q[1], "reed", 1); }); // its knots
  [[0.12, 22, side], [0.32, 19, -side], [0.5, 14, side]].slice(0, 3 - (n === 2 ? 1 : 0)).forEach(function (f, j) { // long leaves, bent over by their own weight
    var q = stalk(0, 3, h, lean, f[0]), p = [];
    for (i = 0; i <= 9; i++) { var t = i / 9; p.push([q[0] + f[2] * f[1] * 0.62 * t + s * 5 * t, q[1] - f[1] * Math.sin(t * 2.4) * 0.8, 1.7 * Math.sin(PI * (0.2 + t * 0.72)) + 0.2]); }
    lf.limb(p, "willow", j % 2 ? 0 : -1);
  });
  var e = stalk(0, 3, h, lean, 1);
  if (n === 1) b.body(e[0] + s, e[1] - 1, 10, 3.4, PI / 2 + s * 0.12, "rust", 0); // a round brown head
  else for (i = 0; i < 9; i++) { // a soft plume, nodding
    var t2 = i / 8, x = e[0] + side * (t2 * t2 * 11) + s * 5 * t2, y = e[1] + 5 - Math.sin(t2 * 2.3) * 13;
    b.body(x, y, 3.6 - t2 * 1.5, 2.8 - t2, 0.5 * side, "reed", 0, function (u, v, k) { return Math.min(5, k + 1 + (hash(Math.round(u * 4) + i, Math.round(v * 4)) > 0.7 ? 1 : 0)); });
  }
  if (PIECE) { [st, lf, b].forEach(PIECE); whole([st, lf, b]); }
  st.ink(true); lf.ink(true); b.ink(true);
}; }
// leaves only the largest of what hangs together in these parts: the tip of a leaf that grew below the cut falls off by itself
function whole(parts) {
  var seen = [], best = [];
  function filled(i) { return parts.some(function (p) { return p.r[i]; }); }
  for (var i = 0; i < W * H; i++) if (!seen[i] && filled(i)) {
    var bit = [i]; seen[i] = true;
    for (var k = 0; k < bit.length; k++) for (var dy = -1; dy <= 1; dy++) for (var dx = -1; dx <= 1; dx++) {
      var j = bit[k] + dy * W + dx; if (j >= 0 && j < W * H && !seen[j] && filled(j)) { seen[j] = true; bit.push(j); }
    }
    if (bit.length > best.length) best = bit;
  }
  var keep = []; best.forEach(function (i) { keep[i] = true; });
  parts.forEach(function (p) { p.r.forEach(function (_, i) { if (!keep[i]) p.r[i] = undefined; }); });
}
var PIECE = null; // what cuts it down to a piece (tools/spriteGen/cutreeds.js)
[0, 1, 2].forEach(function (n) { eachLean(80, reed, n); });

// a seed clock, and what is left once its seeds have flown
function clock(full) { return function (L, lean) {
  var s = lean * 5, st = L.stem = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(), e = stalk(0, 3, 38, s, 1), i, r; b.keep = true;
  stem(st, 0, 3, 38, s, 1.2, "fern", 0);
  [-2.75, -2.2, -0.95, -0.4].forEach(function (d, j) { lf.leaf(0, 2, d, 14 + j % 2 * 3, 2.4, "fern", j % 2); });
  var m = b.at(e[0], e[1]).concat(turning(e[1])); // the ball stays round, however far its stalk is bent
  if (full) for (r = 4; r <= 10; r += 1) for (i = 0; i < 22; i++) { // spokes of down, and the round of their tufts
    if (r < 8 && i % 2) continue;
    var q = i / 22 * 2 * PI + (r >= 8 ? 0.07 * r : 0), up = Math.sin(q) < 0.3 ? 1 : 0;
    b.set(m[0] + Math.cos(q + m[2]) * r, m[1] + Math.sin(q + m[2]) * r, "pale", (r >= 9 ? 4 : r >= 8 ? 3 : 2) + (r >= 8 ? up : 0));
  }
  b.body(e[0], e[1], full ? 2.6 : 3, full ? 2.6 : 2.2, 0, full ? "rust" : "reed", 0);
  st.ink(true); lf.ink(true); if (!full) b.ink(true);
}; }
[1, 0].forEach(function (full) { eachLean(38, clock, full); });

// a puffball: full, pressed (2), blowing (3), empty, and filling again (6). f: half as wide and as high, and its mouth: 1 blowing, 2 slack
[[12, 11.5, 0], [13.6, 8.6, 0], [15, 6.5, 0], [16, 5, 1], [15.4, 4.7, 1], [14.4, 4.5, 1], [13.5, 4.5, 2], [13.2, 5.2, 2], [12.9, 6.1, 2], [12.5, 7, 2], [12.3, 8.2, 2], [12, 9.5, 0], [12, 10.6, 0]].forEach(function (f) { add(function (L) {
  var b = L.bloom = new Part(), st = L.stem = new Part(), y = 3 - f[1];
  [-8, -3, 4, 9].forEach(function (x, i) { st.limb([[x * 0.7, 0, 1.2], [x * 1.4, 4, 0.7]], "pale", 1); });
  b.body(0, y, f[0], f[1], 0, "pale", 0, function (u, v, k) {
    if (f[2] && v < -0.55 && Math.abs(u) < 0.3) return ["rust", 0]; // the mouth it blows through
    if (f[2] === 2 && Math.abs(Math.sin(u * 8 + v)) > 0.9) return Math.max(1, k - 1); // slack
    return v < 0.1 && hash(Math.round(u * f[0] / 2), Math.round(v * f[1] / 2)) > 0.74 ? ["rust", 3] : k + (k < 4 ? 1 : 0);
  });
  b.keep = true; b.ink(true); st.ink(true);
}, 0); });

// leaves swept together: a heap, what is left of it after a kick, and a few that nobody would call a heap
[[80, 25, 17], [40, 27, 8], [9, 27, 1]].forEach(function (f, n) { add(function (L) {
  var b = L.back = new Part(), lf = L.leaf = new Part(), i;
  for (i = 0; i < f[0]; i++) {
    var x = (hash(i, n) * 2 - 1) * f[1], top = f[2] * Math.pow(Math.max(0, 1 - x * x / f[1] / f[1]), 0.8), y = 1 - top * Math.pow(i / f[0], 0.7), p = i < f[0] / 2 ? b : lf;
    p.leaf(x, y, hash(i, 3) * 0.9 - 0.45 + (hash(i, 5) > 0.5 ? PI : 0), 7 + hash(i, 9) * 4, 2.6, hash(i, 7) > 0.72 ? "oak" : hash(i, 7) > 0.34 ? "rust" : "bark", i < f[0] / 2 ? 1 : hash(i, 8) > 0.6 ? -1 : 0);
  }
  b.ink(true); lf.ink(true);
}, 0); });
// one of them in the air, turning over
["rust", "oak"].forEach(function (ramp) { [[8, 2.8], [7, 1.5], [6, 0.6], [7, 2]].forEach(function (f, i) { add(function (L) {
  var p = L.leaf = new Part(); p.leaf(-f[0] / 2, 0, 0.25 - i * 0.2, f[0], f[1], ramp, i === 2 ? 0 : -1); p.ink(true);
}, 0); }); });

// a shy fern: open, then rolling up, in twelve steps. c: how far, 0..1
function shy(i) { return function (L, s) {
  var c = i / 11, lf = L.leaf = new Part(), bk = L.back = new Part(), st = L.stem = new Part();
  [[-1, 36, 1.5, 0], [1, 38, 1.4, 0], [-1, 32, 0.75, 1], [1, 31, 0.8, 1], [1, 34, 0.12, 1]].forEach(function (f, j) {
    var p = f[3] ? bk : lf, x = f[0] * 2, y = 3, a = -PI / 2 + f[0] * f[2] * (0.45 - 0.3 * c) + s * 0.06, len = f[1] * (1 - 0.12 * c), n = 26, pts = [[x, y]];
    for (var k = 1; k <= n; k++) {
      var t = k / n;
      a += f[0] * ((1 - c) * 1.15 / n * (0.4 + f[2]) + c * 9.5 / n * Math.pow(t, 2.6) * 1.8);
      x += Math.cos(a) * len / n; y += Math.sin(a) * len / n; pts.push([x, y]);
      var w = 7.5 * Math.sin(PI * Math.pow(t, 0.7)) * (1 - 0.85 * c);
      if (k % 2 && w > 1.2) { p.leaf(x, y, a - 1.2, w, 1.3, "fern", f[3]); p.leaf(x, y, a + 1.2, w, 1.3, "fern", f[3] + (f[0] > 0 ? 0 : 1)); }
    }
    p.limb(pts.map(function (q, m) { return [q[0], q[1], 1.5 - m / n * 0.6 + c * 0.5]; }), c > 0.5 ? "willow" : "fern", f[3] - 1);
  });
  lf.ink(true); bk.ink(true);
}; }
each(12, function (i) { eachLean(36, shy, i); });

// bells of light: asleep, going out, lit, struck, and springing back in four. f: how bright, how wide and how high
function bells(f) { return function (L, s) {
  var st = L.stem = new Part(), b = L.bloom = new Part();
  [[-12, 15, 5.5], [11, 20, 6.5], [-1, 31, 8.5]].forEach(function (c, i) {
    var h = c[1] * (0.7 + 0.3 * f[2]), r = c[2], q = new Part(), x = c[0], tx = x + (i === 1 ? 3 : i ? 1 : -3) + s * h * 0.05;
    st.limb([[x * 0.5, 3, 2], [x, 2 - h * 0.5, 1.5], [tx, 2 - h, 1.3]], "pale", 1);
    q.body(tx, 2 - h, r * f[1], r * f[2] * 1.15, 0, "teal", 0, function (u, v, k) {
      if (v > 0.55 + 0.12 * Math.cos(u * 10)) return null; // a scalloped rim
      if (v > 0.3) return f[0] ? ["glow", 2 + Math.round(f[0] * 3)] : 3;
      return clamp(k + Math.round(f[0] * 2) - (Math.abs(Math.sin(u * 5)) > 0.93 ? 1 : 0), f[0] === 1 ? 2 : 1, 5);
    });
    q.keep = true; q.ink(true); b.stamp(q);
    b.dot(tx, 2 - h + r * f[2] * 0.95, f[0] ? "glow" : "teal", 4); b.dot(tx + 1, 2 - h + r * f[2] * 0.95, f[0] ? "glow" : "teal", 3);
  });
  st.ink(true);
}; }
[[0, 1, 1], [0.5, 1, 1], [1, 1, 1], [1, 1.25, 0.72], [1, 1.07, 0.9], [1, 0.88, 1.16], [1, 0.96, 1.06]].forEach(function (f) { eachLean(31, bells, f); });

// a chime: the twig it hangs from, as it tips to and fro, then an acorn, a beech husk and a hollow stem, each on its own thread, in
// every way it swings (TIPS and SWINGS, radians; libs/toy.lua has the same)
var TIPS = [-0.08, -0.04, 0, 0.04, 0.08], SWINGS = [0, 0.08, 0.17, 0.28, 0.42, 0.6, 0.9, 1.3];
SWINGS = SWINGS.slice(1).reverse().map(function (a) { return -a; }).concat(SWINGS);
function swung(angles, f) { angles.forEach(function (a) { add(function (L) { SPUN = a; f(L); SPUN = 0; }, 0); }); }
swung(TIPS, function (L) { var p = L.stem = new Part(); p.limb([[-25, 1, 1.4], [-8, -1, 2.1], [9, 0, 2.2], [25, -2, 1.3]], "bark", -1); p.limb([[12, 0, 1.2], [18, -6, 0.9]], "bark", 0); L.leaf = new Part(); L.leaf.leaf(18, -6, -0.5, 8, 2.4, "oak", 0); p.ink(true); L.leaf.ink(true); });
swung(SWINGS, function (L) { var p = L.bloom = new Part(), b = L.stem = new Part(); b.body(0, 8, 4.2, 5.6, 0, "rust", 0); p.body(0, 3.5, 5.6, 3.4, 0, "bark", 0, function (u, v, k) { return (Math.round(u * 6) + Math.round(v * 4)) % 2 ? k + 2 : k + 1; }); b.ink(true); p.ink(true); });
swung(SWINGS, function (L) { var b = L.bloom = new Part(); [-0.65, 0.65, 0].forEach(function (a, i) { b.leaf(0, 0, PI / 2 + a, 13, 3.4, "reed", i < 2 ? 1 : 0); }); b.ink(true); });
swung(SWINGS, function (L) { var b = L.bloom = new Part(); b.limb([[0, 1, 2.6], [0, 14, 2.6]], "willow", 0); b.body(0, 15.5, 2.6, 1.2, 0, "ink", 0); b.line([[-2, 7], [2, 7]], "reed", 4); b.ink(true); });

// a seed of the clock on its down
[0, 1].forEach(function (i) { add(function (L) {
  var b = L.bloom = new Part(); b.keep = true;
  b.line([[0, 4], [i, 0]], "pale", 3); b.dot(0, 5, "rust", 3);
  [-3, -1, 1, 3].forEach(function (x) { b.line([[i, 0], [x + i, -3 + Math.abs(x) * 0.5]], "pale", 5); });
}, 0); });
// what the tongue cuts off a reed: each kind between two of its heights, turned all the way over in sixteen steps, around its middle
if (NAME === "cutreeds") {
  frames = [];
  [0, 1, 2].forEach(function (n) { [[0.1, 1], [0.3, 1], [0.5, 1], [0.72, 1], [0.1, 0.7], [0.4, 0.7], [0.1, 0.4]].forEach(function (c) { each(16, function (i) { add(function (L) {
    var tall = [74, 60, 56][n], low = tall * c[0], high = c[1] === 1 ? 999 : tall * c[1], mid = (low + Math.min(high, tall)) / 2, a = i * PI / 8, u = Math.cos(a), v = Math.sin(a);
    Part.prototype.at = function (x, y) { y += mid; return [x * u - y * v, x * v + y * u]; }; // stood up from its foot, then turned
    Part.prototype.a = a;
    PIECE = function (p) { for (var y = 0; y < H; y++) for (var x = 0; x < W; x++) { var h = mid + (x - OX) * v - (y - OY) * u; if (h < low || h > high) p.r[y * W + x] = undefined; } };
    reed(n)(L, 0);
  }, 0); }); }); });
}
draw(frames, function (f) { var L = {}; f[0](L); return L; });

// Eddy: an otter who drowned, his head to the right; his feet at the origin. Moss has grown over his back and reed through it, his eyes
// shine as eyes do under water, and his fur never stops dripping. Asleep he is an island.
R.pelt = ["#0d1216", "#1d2a2e", "#33464a", "#52686a", "#7a908c", "#aabfb4"];
R.pale = ["#2c3436", "#56605c", "#868e80", "#b4b8a2", "#d8d8c0", "#f4f2e0"];
R.weed = ["#0c1a18", "#1c3a28", "#366036", "#5a8a3e", "#8ab858", "#c6e68c"];
R.wet = ["#1c4a58", "#347c8a", "#5cb0b4", "#94dcd6", "#ccf8ee", "#ffffff"];
R.dead = ["#0c2a2c", "#2a7a74", "#62ccb8", "#a4f4dc", "#e4fff4", "#ffffff"];
R.claw = ["#12100e", "#2c2a28", "#504c46", "#8a8478", "#c0b8a4", "#ece4d0"];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var q, i;
  function hair(t, v, k, s) { var n = hash(Math.floor(s / 5 + v * 2), Math.floor(v * 5)); return n > 0.76 ? k + 1 : n < 0.2 ? k - 1 : k; }
  function moss(p, x, y, r, n) { for (var j = 0; j < n; j++) { var mx = x + (j - (n - 1) / 2) * r * 1.3, my = y + Math.abs(j - (n - 1) / 2) * 2.4; p.body(mx, my, r * (1.1 - 0.15 * (j % 2)), r * 0.66, 0, "weed", 0, function (u, v, k) { return hash(Math.floor(u * 6 + j), Math.floor(v * 5)) > 0.6 ? k + 1 : k; }); } }
  if (o.island) { q = L.body; q.body(0, -8, 62, 32, 0, "weed", 0, function (u, v, k) { if (v > 0.24) return null; var n = hash(Math.floor(u * 22), Math.floor(v * 13)); return v > 0.02 && n > 0.4 ? ["pelt", k] : n > 0.7 ? k + 1 : n < 0.2 ? k - 1 : k; });
    [[-34, 20, -4], [-26, 30, 2], [-18, 17, 5], [20, 22, 3], [28, 14, 7]].forEach(function (r) { q.limb([[r[0], -30 + Math.abs(r[0]) * 0.18, 1.3], [r[0] + r[2] * 0.4, -30 - r[1] * 0.6, 1.1], [r[0] + r[2], -30 - r[1], 0.6]], "weed", 0); });
    q.body(47, -6, 15, 10, 0.1, "pelt", 0.1, function (u, v, k) { return v > 0.55 ? null : hash(Math.floor(u * 9), Math.floor(v * 6)) > 0.6 ? ["weed", k] : k; }); q.ink();
    var e = L.head; e.keep = true; if (o.island > 1.5) { e.body(52, -9, 3.6, 2.6, 0, "ink", 0, function () { return 0; }); e.body(52.4, -9, 2.4, 1.7, 0, "dead", 0, function (u, v) { return u * u + v * v < 0.4 ? 5 : 3; }); } else e.line([[49, -8], [55, -8]], "ink", 0);
    return L; }
  var s = o.s; // hip, waist, chest, neck, head
  function P(k) { return s[k]; }
  // tail: long, flat, never still
  var tl = o.tail || [[-22, 4], [-44, 12], [-62, 6]];
  q = L.tail; q.tube([[P(0)[0], P(0)[1], 9]].concat(tl.map(function (a, n) { return [P(0)[0] + a[0], Math.min(-2, P(0)[1] + a[1]), [8, 5.4, 2][n]]; })), "pelt", hair); q.ink();
  function limb(part, a, f, dim, web) { var k = [(a[0] + f[0]) / 2 + (o.bend || -4), (a[1] + f[1]) / 2 + 1]; part.limb([[a[0], a[1], 6.6], [k[0], k[1], 5], [f[0], f[1] - 2, 3.4]], "pelt", dim);
    [-4, 0, 4].forEach(function (c) { var d = web || [1, 0.15]; part.limb([[f[0], f[1] - 2, 2.4], [f[0] + d[0] * 9 - d[1] * c, f[1] - 1 + d[1] * 9 + d[0] * c * 0.4, 1]], "claw", dim ? 0 : -1); }); }
  var g = o.feet; limb(L.legsFar, [P(0)[0] + 4, P(0)[1] + 4], g[0], 1, g[0][2]); limb(L.legsFar, [P(2)[0] + 4, P(2)[1] + 4], g[1], 1, g[1][2]); L.legsFar.ink();
  q = L.body; q.tube([[P(0)[0] - 6, P(0)[1] + 1, 10], [P(0)[0], P(0)[1], 14.5], [P(1)[0], P(1)[1], 13], [P(2)[0], P(2)[1], 14], [P(3)[0], P(3)[1], 10.5], [P(4)[0] - 2, P(4)[1], 9]], "pelt", function (t, v, k, d) {
    if (v * (o.flip || 1) > 0.42 && t > 0.2) return ["pale", clamp(hair(t, v, k, d), 0, 4)]; // his belly
    return hair(t, v, k, d); }); q.ink();
  limb(L.legsNear, [P(0)[0] - 2, P(0)[1] + 3], g[2], 0, g[2][2]); limb(L.legsNear, [P(2)[0] - 2, P(2)[1] + 3], g[3], 0, g[3][2]); L.legsNear.ink();
  // moss down his back, and reed that has gone through him
  q = L.moss; for (i = 0; i < 3; i++) { var a = P(i), b = P(i + 1), dx = b[0] - a[0], dy = b[1] - a[1], l = Math.sqrt(dx * dx + dy * dy) || 1, f = o.flip || 1, nx = dy / l * f, ny = -dx / l * f;
    for (var j = 0; j < 3; j++) { var u = j / 3, mx = a[0] + dx * u + nx * 12, my = a[1] + dy * u + ny * 12; q.body(mx, my, 7.4 - (j % 2) * 1.4, 5, Math.atan2(dy, dx), "weed", 0, function (uu, v, k) { return hash(Math.floor(uu * 5 + i), Math.floor(v * 4 + j)) > 0.62 ? k + 1 : k; });
      if ((i + j) % 2) q.limb([[mx, my, 1.2], [mx + nx * (12 + 5 * j) - dx / l * 5, my + ny * (12 + 5 * j) - dy / l * 5, 0.6]], "weed", 0);
      if (j === 1) q.limb([[mx - nx * 6, my - ny * 6, 1.6], [mx - nx * 10, my - ny * 6 + 9, 0.6]], "weed", 1); } } q.ink();
  // head: broad and flat, all whisker
  var h = P(4), A = o.look || 0; q = turned(A, 0, 0, h[0], h[1]);
  q.body(-7, -8, 4, 4, 0, "pelt", 0); q.body(3, 0, 17, 11.4, 0.08, "pelt", 0.16, function (u, v, k) { return v > 0.35 && u > -0.4 ? ["pale", clamp(k + 1, 1, 5)] : hash(Math.floor(u * 7), Math.floor(v * 5)) > 0.72 ? k + 1 : k; }); q.body(14, 2, 8, 6.6, 0.1, "pale", 0, function (u, v, k) { return hash(Math.floor(u * 4), Math.floor(v * 4)) > 0.7 ? 1 : clamp(k, 1, 4); }); q.ink(); L.head.stamp(q);
  q = turned(A, 0, 0, h[0], h[1]); q.keep = true; q.body(20, -1.4, 3.2, 2.6, 0, "claw", 0, function (u, v) { return v < -0.2 ? 2 : 0; });
  if (o.gape) { q.body(13, 7 + o.gape, 7.4, 2 + 3 * o.gape, 0.25, "ink", 0, function () { return 0; }); [[9, 5], [18, 5]].forEach(function (t) { q.limb([[t[0], t[1], 1.4], [t[0], t[1] + 4, 0.6]], "claw", -2); }); q.limb([[13, 10 + 3 * o.gape, 1.2], [13.4, 7 + 2 * o.gape, 0.6]], "claw", -1); } else q.line([[8, 7], [14, 8], [20, 5]], "claw", 0);
  if (o.shut > 0.5) q.line([[3, -3], [6, -2], [9, -3]], "ink", 0); else { q.body(6, -3.4, 4, 3.4, 0, "ink", 0, function () { return 0; }); q.body(6.4, -3.4, 2.8, 2.3, 0, "dead", 0, function (u, v) { return u * u + v * v < 0.3 ? 5 : 3; }); q.line([[1, -7], [6, -7], [11, -5]], "pelt", 0); }
  [[-9, -2], [-13, 3], [-12, 8]].forEach(function (w) { q.line([[14, 4], [20, 5 + w[1] * 0.6], [30, 3 + w[1] * 1.4]], "pale", 4); }); L.head.stamp(q);
  (o.drops || []).forEach(function (d) { q = new Part(); q.keep = true; q.body(d[0], d[1], d[2], d[2], 0, "wet", 0); L.head.stamp(q); });
  return L;
}
var F = [], D = [0.3, 1], U = [0.4, -0.9];
F.push({ island: 1 }, { island: 2 });
seq(2, function (t, i) { F.push({ s: [[-34, -20], [-10, -25 - i * 2], [14, -23 - i], [30, -28 - i * 2], [42, -32 - i * 2]], feet: [[-22, 0], [26, 0], [-36, 0], [14, 0]], look: 0.05 }); });
F.push({ s: [[-36, -22], [-12, -20], [12, -14], [30, -14], [46, -14]], feet: [[-20, 0], [32, 0], [-36, 0], [22, 0]], tail: [[-20, -8], [-40, -20], [-58, -16]], look: 0, gape: 0.4 });
F.push({ s: [[-30, -24], [-10, -24], [10, -15], [26, -11], [41, -10]], feet: [[-16, 0], [30, 0], [-32, 0], [20, 0]], tail: [[-20, -14], [-38, -30], [-52, -30]], look: 0.06, gape: 0.7 });
// a hop: down, off, over, and in again
F.push({ s: [[-32, -19], [-12, -22], [10, -16], [26, -17], [40, -18]], feet: [[-18, 0], [28, 0], [-32, 0], [18, 0]], tail: [[-22, -4], [-42, -10], [-58, -4]], look: 0, gape: 0.2 });
F.push({ s: [[-36, -14], [-14, -21], [9, -33], [23, -44], [35, -53]], feet: [[-46, 0], [24, -32, [0.8, 0.4]], [-56, -1], [14, -28, [0.8, 0.4]]], tail: [[-22, 8], [-44, 11], [-62, 12]], look: -0.35, gape: 0.4 });
F.push({ s: [[-34, -28], [-12, -34], [12, -34], [28, -32], [42, -30]], feet: [[-54, -20, [-1, 0.1]], [32, -15, [0.8, 0.5]], [-62, -14, [-1, 0.1]], [22, -12, [0.8, 0.5]]], tail: [[-22, 4], [-44, 8], [-62, 4]], look: 0.1, gape: 0.4 });
F.push({ s: [[-34, -38], [-12, -40], [11, -32], [25, -22], [36, -13]], feet: [[-54, -36, [-1, -0.1]], [30, -6, D], [-56, -28, [-1, 0.1]], [20, -5, D]], tail: [[-20, -10], [-38, -20], [-54, -20]], look: 0.55, gape: 0.3 });
seq(2, function (t, i) { F.push({ s: [[-40, -14], [-12, -14], [18, -14], [36, -15], [52, -16]], feet: [[-62, -3, [-1, 0]], [2, -3, [-1, 0.1]], [-70, -5 - i * 4, [-1, 0]], [-6, -4, [-1, 0.1]]], tail: [[-26, 2 - i * 8], [-50, 6], [-70, 2 + i * 6]], look: -0.05, gape: 0.7 }); });
seq(4, function (t, i) { var f = i === 2 ? -1 : 1, m = [0, -4, 0, 4][i]; F.push({ flip: i === 1 ? -0.5 : i === 3 ? 0.5 : f, s: [[-38, -20 + m], [-14, -20 - m * 1.6], [14, -20 + m * 1.6], [34, -20 - m], [50, -20]], feet: [[-56, -26 - m, [-1, -0.3]], [2, -30, [-1, -0.4]], [-58, -14 + m, [-1, 0.3]], [0, -9, [-1, 0.4]]], tail: [[-24, m * 2.5], [-46, -m * 2.5], [-66, m * 2]], look: 0, gape: 0.6 }); }); // corkscrew
seq(4, function (t, i) { var w = wave(t), c = Math.cos(t * 2 * PI); F.push({ s: [[-16, -16], [-12, -36], [-4, -56], [2, -70], [10, -82 - w * 2]], feet: [[2, 0], [34, -84 + w * 10, U], [-18, 0], [30, -66 - w * 10, U]], tail: [[-20, 10], [-42, 14], [-62, 4 - w * 6]], look: -0.4, gape: 0.4, drops: [[36 + c * 14, -104 + w * 10, 5], [36 - c * 14, -104 - w * 10, 4], [36, -120 + c * 6, 3]] }); }); // it goes round and round
F.push({ s: [[-30, -40], [-8, -44], [14, -34], [28, -20], [36, -6]], feet: [[-54, -44, [-1, -0.2]], [30, -8, D], [-56, -34, [-1, 0.1]], [22, -8, D]], tail: [[-20, -16], [-38, -26], [-54, -22]], look: 0.9 });
F.push({ s: [[-6, -14], [-4, -38], [2, -60], [6, -78], [14, -92]], feet: [[4, 4, D], [26, -92, U], [-14, 6, D], [18, -84, U]], tail: [[-6, 12], [-14, 12], [-26, 12]], look: -0.9, gape: 1, drops: [[-22, -40, 3], [28, -52, 4], [-18, -70, 2.4], [34, -30, 3]] });
F.push({ s: [[-22, -18], [-16, -36], [-10, -54], [-6, -68], [4, -78]], feet: [[0, 0], [-10, -90, [-0.6, -0.8]], [-24, 0], [-26, -86, [-0.6, -0.8]]], tail: [[-18, 8], [-34, 0], [-46, -14]], look: 0.1, gape: 0.5 });
F.push({ s: [[-24, -18], [-4, -26], [18, -30], [32, -34], [44, -36]], feet: [[-8, 0], [64, -14, [1, 0.6]], [-30, 0], [72, -5, [1, 0.3]]], tail: [[-20, -12], [-38, -26], [-50, -40]], look: 0.25, gape: 1, drops: [[84, -14, 4], [92, -26, 3], [78, -32, 2.4]] });
seq(4, function (t, i) { var w = wave(t) * 2; F.push({ s: [[-34, -17], [-10, -20 - w], [14, -19 - w], [30, -18 - w * 0.6], [44, -15 - w * 0.4]], feet: [[-18, 0], [30, 0], [-40, 0], [18, 0]], tail: [[-24, 10], [-46, 12], [-64, 13]], look: 0.35, gape: 0.6 + w * 0.12 }); });
seq(2, function (t, i) { F.push({ flip: -1, s: [[-32, -13], [-10, -15], [14, -14], [32, -12], [48, -10]], feet: [[-20, -34 - i * 2, U], [20, -34, U], [-34, -32, U], [8, -36 + i * 3, U]], tail: [[-24, 8], [-46, 11], [-64, 11]], look: 0.1, shut: i, gape: 0.4 }); });
F.forEach(function (o) { if (o.feet) o.feet = o.feet.map(function (f) { return f.length < 3 ? f.concat([[1, 0.15]]) : f; }); });
DEF = { flip: 1, tail: [[-22, 4], [-44, 12], [-62, 6]] };
draw(F, pose);

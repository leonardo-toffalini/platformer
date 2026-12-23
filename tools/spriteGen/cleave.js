// Cleave: a mantis who sets a table for one, her face to the right; her feet at the origin. Thin as a closed fan, in the reds of dead leaves,
// with blades of split reed that have cut so much they have gone red along the edge. A skirt of wings, a collar, a face like a mask.
R.husk = ["#1a0c10", "#401c20", "#6e322c", "#9c5238", "#c88050", "#ecb67c"];
R.bone = ["#2c1c1c", "#5e4438", "#94765a", "#c4aa82", "#e8d6ac", "#fff8e0"];
R.edge = ["#4a0a14", "#a01822", "#e83a38", "#ff7a60", "#ffc8a8", "#fff4e8"];
R.veil = ["#240e18", "#5a2430", "#8c3e3e", "#b8644c", "#dc9468", "#f8cc98"];
R.look = ["#0a0608", "#3a1014", "#a02420", "#f0603c", "#ffc890", "#fffbe8"];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var q, i, H = o.hip || [0, -46], C = o.chest || [14, -86], hd = o.head || [20, -108];
  // a blade: shoulder, elbow, wrist, and which way the edge lies from there
  function blade(p, sh, e, w, a, dim) {
    p.limb([[sh[0], sh[1], 3.6], [e[0], e[1], 4.4]], "husk", dim); p.limb([[e[0], e[1], 5], [(e[0] + w[0]) / 2, (e[1] + w[1]) / 2, 5.4], [w[0], w[1], 3]], "husk", dim);
    for (var n = 1; n < 6; n++) { var t = n / 6, x = e[0] + (w[0] - e[0]) * t, y = e[1] + (w[1] - e[1]) * t, dx = w[0] - e[0], dy = w[1] - e[1], l = Math.sqrt(dx * dx + dy * dy); p.limb([[x, y, 1.6], [x - dy / l * 9 * (o.side || 1), y + dx / l * 9 * (o.side || 1), 0.5]], "bone", dim); }
    var c = Math.cos(a), s = Math.sin(a), long = o.long || 58, k = [w[0] + c * long * 0.5 - s * 9, w[1] + s * long * 0.5 + c * 9], tip = [w[0] + c * long + s * 4, w[1] + s * long - c * 4];
    p.tube([[w[0], w[1], 3.4], [k[0], k[1], 5.6], [tip[0], tip[1], 0.8]], "bone", function (t, v, z, d) { return v > 0.35 ? ["edge", clamp(z + 1, 2, 5)] : v < -0.7 ? 1 : d % 13 < 1.2 ? 1 : z; }, dim); p.ink(); }
  // wings: a torn skirt, or open
  function wing(p, a, dim) { q = p; [0.0, 0.22, 0.44].forEach(function (d, n) { q.wing(C[0] - 6, C[1] + 6, a - d * (0.5 + 1.2 * (o.open || 0)), 84 + 12 * (o.open || 0) - n * 10, 9 + 6 * (o.open || 0), "veil", dim, n % 2); }); q.ink(true); }
  var wa = o.wing === undefined ? -PI + 0.62 : o.wing;
  if (o.open) wing(L.wingFar, wa - 0.5, 1);
  var f = o.feet || [[-26, 0], [22, 0], [-40, 0], [36, 0]];
  function leg(p, h, t, dim, bend) { var k = knee(h, t, 38, 44, bend); p.limb([[h[0], h[1], 2.8], [k[0], k[1], 2.2]], "husk", dim); p.limb([[k[0], k[1], 2.2], [t[0], t[1] - 1, 1.1]], "bone", dim + 1); p.limb([[t[0], t[1] - 1, 1], [t[0] + 6, t[1], 0.6]], "bone", dim + 1); }
  leg(L.legsFar, [H[0] - 2, H[1]], f[0], 1, 1); leg(L.legsFar, [H[0] + 6, H[1] - 4], f[1], 1, -1); L.legsFar.ink();
  if (o.blades[1]) { var b = o.blades[1]; blade(L.bladeFar, [C[0] + 4, C[1] + 2], b[0], b[1], b[2], 1); }
  var T = o.tail || [[-22, 12], [-46, 16], [-64, 8]]; q = L.abdomen;
  q.tube([[H[0] + 2, H[1] - 2, 6], [H[0] + T[0][0], H[1] + T[0][1], 10], [H[0] + T[1][0], H[1] + T[1][1], 8], [H[0] + T[2][0], H[1] + T[2][1], 2]], "husk", function (t, v, k, s) { return s % 10 < 1.6 ? 0 : v > 0.4 ? ["bone", clamp(k, 1, 4)] : hash(Math.floor(s / 10), Math.floor(v * 3)) > 0.7 ? k + 1 : k; }); q.ink();
  leg(L.legsNear, [H[0] - 4, H[1] + 1], f[2], 0, 1); leg(L.legsNear, [H[0] + 5, H[1] - 2], f[3], 0, -1); L.legsNear.ink();
  q = L.chest; q.tube([[H[0], H[1], 6.4], [(H[0] + C[0]) / 2 - 2, (H[1] + C[1]) / 2, 5], [C[0], C[1], 7.6], [(C[0] + hd[0]) / 2, (C[1] + hd[1]) / 2, 4]], "husk", function (t, v, k, s) { return Math.abs(v) < 0.14 ? ["bone", k] : s % 14 < 1.3 ? k - 1 : k; });
  [-1, 0, 1, 2].forEach(function (n) { q.limb([[C[0] + 2, C[1] - 6, 3], [C[0] - 10 + n * 8, C[1] - 13 - (n % 2 ? 2 : 0), 0.7]], "bone", 1); }); q.ink(); // the collar
  if (!o.open) wing(L.wingNear, wa, 0); else wing(L.wingNear, wa, 0);
  // the mask
  var A = o.look || 0; q = turned(A, 0, 0, hd[0], hd[1]); q.limb([[-3, -8, 1.1], [-12, -26, 0.8], [-26, -36, 0.5]], "husk", 1); q.limb([[4, -8, 1.1], [6, -28, 0.8], [-4, -42, 0.5]], "husk", 0);
  q.tube([[-9, -8, 5], [0, -4, 8.6], [6, 4, 5.4], [9, 13, 1.4]], "bone", function (t, v, k) { return clamp(k + 1, 1, 5); }); q.body(-6, -8, 6.4, 5.4, -0.4, "husk", 0); q.body(8, -9, 5.4, 5, 0.4, "husk", 0); q.ink(); L.head.stamp(q);
  q = turned(A, 0, 0, hd[0], hd[1]); q.keep = true;
  if (o.shut > 0.5) { q.line([[-9, -7], [-3, -6]], "ink", 0); q.line([[6, -8], [11, -8]], "ink", 0); } else { q.body(-5.6, -8, 4.4, 3.6, -0.4, "look", 0, function (u, v) { var d = u * u + v * v; return d < 0.16 ? 5 : d < 0.6 ? 3 : 1; }); q.body(8.4, -9, 3.6, 3.2, 0.4, "look", 0, function (u, v) { var d = u * u + v * v; return d < 0.16 ? 5 : d < 0.6 ? 3 : 1; }); }
  q.line([[1, -2], [3, 5]], "edge", 1); q.line([[-3, 0], [-1, 5]], "edge", 1); // she has wept, or eaten
  q.limb([[7, 11, 1.3], [12, 15 + (o.gape || 0) * 3, 0.6]], "husk", 0); L.head.stamp(q);
  if (o.blades[0]) { b = o.blades[0]; blade(L.bladeNear, [C[0], C[1] + 3], b[0], b[1], b[2], 0); }
  return L;
}
var F = [];
seq(2, function (t, i) { F.push({ hip: [-6, -26], chest: [2, -66 - i], head: [6, -90 - i], feet: [[-34, 0], [26, 0], [-44, 0], [34, 0]], tail: [[-20, 10], [-42, 16], [-60, 17]], blades: [[[20, -56], [6, -40], -1.35], [[24, -60], [14, -42], -1.2]], long: 46, shut: 1, look: 0.18 }); }); // at table: folded, still
seq(2, function (t, i) { F.push({ hip: [0, -48 - i], chest: [12, -88 - i * 2], head: [18, -112 - i * 2], blades: [[[32, -74], [22, -98], 0.9 + i * 0.06], [[38, -78], [30, -102], 0.8]] }); });
seq(2, function (t, i) { F.push({ hip: [-10, -38 + i * 3], chest: [12, -66 + i * 5], head: [26, -86 + i * 6], feet: [[-44, 0], [28, 0], [-58, 0], [40, 0]], blades: [[[-8, -56], [-28, -44], 2.9 + i * 0.1], [[24, -48], [2, -36], 2.9]], look: 0.1, gape: 1 }); }); // hand to the hilt
F.push({ hip: [-28, -34], chest: [10, -48], head: [36, -56], feet: [[-66, -4], [-14, 0], [-80, -10], [2, 0]], tail: [[-26, -2], [-52, -4], [-74, -8]], blades: [[[30, -36], [52, -30], 0.05], [[26, -48], [52, -44], -0.05]], wing: PI - 0.05, look: 0.1, gape: 1 });
seq(2, function (t, i) { F.push({ hip: [-6, -42 + i * 2], chest: [16, -76 + i * 4], head: [30, -96 + i * 5], feet: [[-36, 0], [28, 0], [-52, 0], [44, 0]], blades: [[[40, -62], [62, -52 + i * 8], 0.25 + i * 0.5], [[0, -70], [-22, -78], -2.8 + i * 0.1]], look: 0.05 }); });
F.push({ open: 1, wing: PI * 0.72, hip: [-6, -48], chest: [14, -84], head: [26, -104], feet: [[-34, -12], [14, -4], [-46, -18], [24, -8]], tail: [[-22, 14], [-42, 26], [-54, 34]], blades: [[[10, -112], [-6, -128], -2.2], [[32, -112], [22, -132], -1.9]], gape: 1 });
F.push({ open: 1, wing: PI * 0.62, hip: [-14, -58], chest: [10, -78], head: [28, -86], feet: [[-44, -34], [2, -20], [-56, -44], [12, -22]], tail: [[-20, -8], [-42, -18], [-62, -30]], blades: [[[30, -58], [40, -36], 1.2], [[42, -64], [56, -44], 1.05]], look: 0.4, gape: 1 });
seq(2, function (t, i) { F.push({ open: 1, wing: PI * 0.8 - i * 0.1, hip: [-2, -48], chest: [8, -88 - i * 2], head: [16, -112 - i * 2], blades: [[[-14, -104], [-36, -112 - i * 4], -2.5], [[38, -104], [60, -112 - i * 4], -0.7]], gape: 1 }); });
F.push({ hip: [-2, -44], chest: [20, -78], head: [32, -98], feet: [[-34, 0], [30, 0], [-50, 0], [46, 0]], blades: [[[44, -92], [66, -104], -0.5], [[48, -72], [72, -72], 0.1]], gape: 1, look: 0.1 }, { hip: [0, -42], chest: [24, -72], head: [38, -90], feet: [[-34, 0], [32, 0], [-50, 0], [50, 0]], blades: [[[50, -58], [74, -44], 0.7], [[52, -66], [78, -58], 0.35]], gape: 1, look: 0.2 });
seq(4, function (t, i) { var w = wave(t); F.push({ hip: [-6, -36 + w], chest: [18, -60 + w * 2], head: [32, -72 + w * 3], feet: [[-36, 0], [28, 0], [-52, 0], [42, 0]], tail: [[-22, 14], [-46, 22], [-66, 24]], blades: [[[36, -42], [46, -22 + w], 0.55], [[44, -46], [56, -26 + w], 0.5]], look: 0.5, gape: 0.6, long: 50 }); });
seq(2, function (t, i) { F.push({ hip: [-20, -12], chest: [16, -12], head: [40, -10 + i], feet: [[-34, -40 - i * 3], [6, -44], [-46, -34], [16, -40 + i * 3]], tail: [[-22, 4], [-44, 6], [-64, 7]], blades: [[[28, -26], [44, -14], 0.12], [[4, -26], [-12, -32], -2.6]], wing: PI + 0.02, look: 1.2, shut: i, long: 48 }); });
DEF = { hip: [0, -46], chest: [14, -86], head: [20, -108], feet: [[-26, 0], [22, 0], [-40, 0], [36, 0]], tail: [[-22, 12], [-46, 16], [-64, 8]], wing: -PI + 0.62, long: 58 }; TURN = { wing: 2 * PI };
draw(F, pose);

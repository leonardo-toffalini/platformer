// The undergrowth (libs/grove.lua): what stands a little behind the frog's ground, and what grows a little in front of it. Each has a
// frame for each of LEANS (kit.js), from bent far to the left to far to the right. What stands has its foot on the origin. What is in front (mound, sprays, tuft, bank)
// reaches at most 16 pixels over the origin, so that it never hides more than the frog's feet, and hangs down over the face of the wood.
// n: which of its variants, s: -1..1, how hard it blows
function crown(p, cx, cy, rx, ry, n, s, ramp, dim, many) { // a rounded mass of leaves, lit from up and left
  p.body(cx, cy, rx * 0.86, ry * 0.84, 0, ramp, 0, function (u, v, k) { return Math.max(0, Math.min(k, 2) - dim); });
  for (var i = 0; i < many; i++) {
    var a = hash(i, n) * 2 * PI, d = Math.sqrt(hash(i, n + 31)), x = cx + Math.cos(a) * d * rx * 0.94, y = cy + Math.sin(a) * d * ry * 0.94;
    var up = -(y - cy) / ry - (x - cx) / rx * 0.5; // how much light this place gets
    p.leaf(x + s * (3 - (y - cy) / ry * 2), y, a * 0.35 + (Math.cos(a) < 0 ? PI : 0) * 0.65 + (hash(i, n + 7) - 0.5) * 1.6 + s * 0.12, 7 + hash(i, n + 3) * 4, 2.6, ramp, dim + (up > 0.35 ? 0 : up > -0.35 ? 1 : 2));
  }
}
function berries(b, cx, cy, rx, ry, n, s, ramp) { for (var i = 0; i < 9; i++) { var x = cx + (hash(i, n + 50) - 0.5) * rx * 1.7 + s * 3, y = cy + (hash(i, n + 51) - 0.5) * ry * 1.4; b.body(x, y, 2, 2, 0, ramp, 0, function (u, v, k) { return k + 1; }); } }
// a long fern leaf from x, y: up by len and over by lean
function plume(p, x, y, len, lean, r, dim) {
  var i, n = Math.floor(len / 4), px = x, py = y, side = lean < 0 ? -1 : 1, bend = Math.min(1, Math.abs(lean) / len);
  for (i = 1; i <= n; i++) {
    var t = i / n, qx = x + lean * Math.pow(t, 1.5), qy = y - len * (t - 0.6 * bend * t * t * t), a = Math.atan2(qy - py, qx - px), l = r * Math.pow(Math.sin(PI * (0.14 + 0.82 * t)), 0.8);
    p.line([[px, py], [qx, qy]], "fern", 1);
    if (i > 2) { p.leaf(qx, qy, a + 1.1, l, 1.5, "fern", dim + (side > 0 ? 1 : 0)); p.leaf(qx, qy, a - 1.1, l, 1.5, "fern", dim + (side > 0 ? 0 : 1)); }
    px = qx; py = qy;
  }
}
var KINDS = {
  bush: function (L, n, s) {
    var w = L.back = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(), d = n ? -1 : 1;
    [[-18, -34], [2, -50], [20, -30]].forEach(function (q, i) { w.limb([[d * (i - 1) * 5, 8, 3], [d * q[0] * 0.6, q[1] * 0.5, 2.2], [d * q[0], q[1], 1.2]], "bark", 1); }); w.ink(true);
    [[-34, -22, 26, 20, 1], [34, -20, 27, 19, 1], [4, -46, 32, 26, 0], [-14, -20, 27, 19, 0], [20, -17, 24, 17, 0]].forEach(function (c, i) {
      var p = new Part(); crown(p, d * c[0] + s * 2, c[1] + (n ? 3 : 0), c[2], c[3], n * 9 + i, s, "oak", c[4], 60); p.ink(true); lf.stamp(p); });
    if (n) { berries(b, -6, -44, 26, 20, n, s, "rust"); b.keep = true; b.ink(true); }
  },
  ferns: function (L, n, s) {
    var b = L.back = new Part(), lf = L.leaf = new Part(), i;
    for (i = 0; i < 6; i++) { var e = (i - 2.5) / 2.5; plume(b, e * 12, 5, 78 - 22 * Math.abs(e) + hash(i, n) * 12, e * 52 + s * 7, 13, 1); }
    for (i = 0; i < 5; i++) { var q = (i - 2) / 2; plume(lf, q * 16 + (n ? 5 : -5), 5, 52 - 14 * Math.abs(q) + hash(i, n + 4) * 14, q * 48 + (n ? -6 : 6) + s * 6, 11, 0); }
    b.ink(true); lf.ink(true);
  },
  spires: function (L, n, s) { // foxgloves among broad leaves
    var st = L.back = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(), i, j; b.keep = true;
    for (i = 0; i < 15; i++) lf.leaf(-26 + i * 3.8, 4, -PI / 2 + (i - 7) * 0.13 + s * 0.08, 17 + hash(i, 2) * 12, 3.6, "fern", i % 2);
    [[-22, 58, -5], [-5, 84, 3], [13, 68, 5], [28, 44, 7]].forEach(function (f, k) {
      stem(st, f[0], 4, f[1], f[2] + s * 9, 1.3, "fern", 1);
      for (j = 0; j < 9; j++) { var t = 0.45 + j * 0.06, q = stalk(f[0], 4, f[1], f[2] + s * 9, t), z = 4.2 * (1.25 - t);
        b.body(q[0] + (j % 2 ? 3.4 : -3.4) * (1.3 - t), q[1] + 2, z, z * 1.25, j % 2 ? -0.4 : 0.4, k === 2 ? "pale" : "lilac", 0, function (u, v, c) { return Math.max(1, c); }); }
    });
    st.ink(true); lf.ink(true); b.ink(true);
  },
  sapling: function (L, n, s) { // a thin young tree
    var w = L.back = new Part(), lf = L.leaf = new Part(), p = [], i;
    for (i = 0; i <= 10; i++) { var t = i / 10; p.push([6 * Math.sin(t * 3) + s * 6 * t * t, 8 - 92 * t, 3.4 * (1 - t * 0.7)]); }
    w.limb(p, "bark", 0); [[4, -26, -14], [6, 24, -16], [8, -14, -12]].forEach(function (q) { var o = p[q[0]]; w.limb([o, [o[0] + q[1], o[1] + q[2], 1]], "bark", 0); }); w.ink(true);
    [[-24, -46, 17, 12, 1], [30, -64, 18, 13, 1], [-12, -78, 21, 14, 0], [10, -88, 20, 13, 0]].forEach(function (c, i) { var q = new Part(); crown(q, c[0] + s * 5, c[1], c[2], c[3], i + 40, s, "oak", c[4], 34); q.ink(true); lf.stamp(q); });
  },
  curtain: function (L, n, s) { // ivy hanging down behind: the origin is under the wood it hangs from
    var b = L.back = new Part(), lf = L.leaf = new Part(), i, k;
    for (k = 0; k < 9; k++) {
      var x = -36 + k * 9 + hash(k, n) * 4, len = 22 + 40 * hash(k, n + 5), p = k % 3 ? lf : b, m = Math.floor(len / 5), last = [x, -8];
      for (i = 0; i <= m; i++) { var t = i / m, q = [x + Math.sin(t * 5 + k) * 2 + s * 6 * t, -8 + (len + 8) * t]; p.line([last, q], "fern", 1); p.leaf(q[0], q[1], (i % 2 ? 0.5 : PI - 0.5) + s * 0.1, 8 - 3 * t, 2.6, "oak", (k % 3 ? 0 : 1) + (i % 2)); last = q; }
    }
    b.ink(true); lf.ink(true);
  },
  tallcaps: function (L, n, s) { // in the hollow trunk: tall pale mushrooms among roots
    var w = L.back = new Part(), st = L.leaf = new Part(), b = L.bloom = new Part(), i, d = n ? -1 : 1;
    for (i = 0; i < 4; i++) w.limb([[d * (-44 + i * 24), 8, 5], [d * (-36 + i * 24), -10 - 12 * hash(i, n), 3.4], [d * (-20 + i * 24), -4, 3], [d * (-14 + i * 24), 8, 3]], "bark", 1); w.ink(true);
    [[-24, 40, 15], [22, 32, 13], [0, 66, 21], [38, 18, 8], [-40, 17, 8]].forEach(function (c, j) {
      var x = d * c[0], tx = x + s * 2 + (hash(j, n) - 0.5) * 8, p = new Part(), q = new Part();
      p.limb([[x, 6, c[2] * 0.24 + 1], [x + (tx - x) * 0.3, -c[1] * 0.5, c[2] * 0.17 + 1], [tx, -c[1], c[2] * 0.15 + 1]], "pale", 1); p.ink(true); st.stamp(p);
      q.body(tx, -c[1], c[2], c[2] * 0.72, 0, "lichen", 0, function (u, v, k) { return v > 0.3 ? null : v > 0.02 ? ["pale", Math.round(u * c[2]) % 3 ? 3 : 1] : hash(Math.round(u * c[2] / 3), Math.round(v * c[2] / 3) + j) > 0.88 ? Math.min(4, k + 1) : k; });
      q.keep = true; q.ink(true); b.stamp(q);
    });
  },
  shrub: function (L, n, s) { // small, for narrow ground: a round bush, or a few fern leaves with a sprig
    var w = L.back = new Part(), lf = L.leaf = new Part(), i;
    if (n) { for (i = 0; i < 5; i++) { var e = (i - 2) / 2; plume(i % 2 ? w : lf, e * 7, 5, 50 - 16 * Math.abs(e) + hash(i, 9) * 10, e * 26 + s * 6, 9, i % 2); } w.ink(true); lf.ink(true); return; }
    w.limb([[0, 8, 2.6], [-3, -20, 1.6]], "bark", 1); w.ink(true);
    [[-15, -13, 17, 14, 1], [16, -14, 17, 14, 1], [0, -27, 21, 16, 0]].forEach(function (c, j) { var p = new Part(); crown(p, c[0] + s * 2, c[1], c[2], c[3], j + 60, s, "oak", c[4], 36); p.ink(true); lf.stamp(p); });
  },
  mound: function (L, n, s) { // in front: a bush that grows over the edge
    var b = L.back = new Part(), lf = L.leaf = new Part(), i;
    [[-40, 16, 22, 17, 1], [38, 18, 24, 18, 1], [-10, 14, 30, 19, 0], [20, 26, 26, 20, 0], [-28, 32, 20, 15, 0]].forEach(function (c, j) { var p = new Part(); crown(p, (n ? -1 : 1) * c[0], c[1], c[2], c[3], n * 13 + j + 20, s * 0.6, "oak", c[4], 46); p.ink(true); (c[4] ? b : lf).stamp(p); });
    for (i = 0; i < 5; i++) lf.leaf(-30 + i * 14, 44, PI / 2 + (hash(i, n) - 0.5), 11, 2.6, "oak", i % 2);
  },
  sprays: function (L, n, s) { // in front: ferns that arch out and down
    var b = L.back = new Part(), lf = L.leaf = new Part(), i, j;
    for (i = 0; i < 9; i++) {
      var e = (i - 4) / 4, p = i % 2 ? b : lf, x0 = e * 16 + (n ? 4 : -4), out = e * 46, last = [x0, 12], drop = 26 + 16 * hash(i, n);
      for (j = 1; j <= 14; j++) { var t = j / 14, q = [x0 + out * t + s * 4 * t, 12 - 38 * t * (1 - t) * (1.1 - 0.4 * Math.abs(e)) * 1.5 + drop * t * t], a = Math.atan2(q[1] - last[1], q[0] - last[0]), l = 11 * Math.pow(Math.sin(PI * (0.12 + 0.84 * t)), 0.8);
        p.line([last, q], "fern", 1); if (j > 1) { p.leaf(q[0], q[1], a + 1.1, l, 1.5, "fern", i % 2); p.leaf(q[0], q[1], a - 1.1, l, 1.5, "fern", i % 2 + (e > 0 ? 0 : 1)); } last = q; }
    }
    b.ink(true); lf.ink(true);
  },
  tuft: function (L, n, s) { // in front: long grass over the edge, a few small flowers in it
    var b = L.back = new Part(), lf = L.leaf = new Part(), f = L.bloom = new Part(), i, j; f.keep = true;
    for (i = 0; i < 34; i++) { var x = -46 + i * 2.8, down = i % 3 === 0, len = down ? 24 + 14 * hash(i, 1) : 13 + 9 * hash(i, 1), lean = (hash(i, 2) - 0.5) * 16 + s * 5, q = [];
      for (j = 0; j <= 7; j++) { var t = j / 7; q.push([x + lean * t * t, down ? 6 + len * t - 7 * Math.sin(PI * t) : 8 - len * t, 1.6 * (1 - t) + 0.4]); } (i % 2 ? b : lf).limb(q, i % 4 === 1 ? "oak" : "fern", i % 2 ? 1 : 0); }
    b.body(0, 12, 46, 7, 0, "oak", 0, function (u, v, k) { return Math.max(0, k - 1); });
    [[-30, 2], [-8, 8], [16, 1], [34, 9]].forEach(function (q) { for (j = 0; j < 5; j++) f.leaf(q[0] + s * 2, q[1], j * 1.257 - 1.57, 3.6, 1.4, "pale", 0); f.dot(q[0] + s * 2, q[1], "glow", 3); });
    b.ink(true); lf.ink(true); f.ink(true);
  },
  bank: function (L, n, s) { // in front, in the hollow trunk: moss over the edge, small mushrooms on it
    var b = L.back = new Part(), lf = L.leaf = new Part(), m = L.bloom = new Part(), i; m.keep = true;
    for (i = 0; i < 9; i++) b.body(-40 + i * 10, 7 + hash(i, 3) * 4, 9, 8 + hash(i, 4) * 4, 0, "lichen", 0, function (u, v, k) { return Math.max(0, k - 1 - (hash(Math.round(u * 5), Math.round(v * 5) + i) > 0.7 ? 1 : 0)); }); b.ink(true);
    for (i = 0; i < 14; i++) lf.leaf(-42 + i * 6.4, 13, PI / 2 + (hash(i, 5) - 0.5) * 0.4 - s * 0.12, 10 + 18 * hash(i, 6), 1.5, "lichen", 1 + i % 2); lf.ink(true);
    [[-26, 11], [-17, 7], [14, 12], [25, 8]].forEach(function (c) { m.limb([[c[0], 8, 1.4], [c[0] + s, 5 - c[1], 1.1]], "pale", 1); m.body(c[0] + s, 4 - c[1], 5, 3.4, 0, "rust", 0, function (u, v, k) { return v > 0.35 ? null : k; }); }); m.ink(true);
  }
};
// in this order in the sheet: libs/grove.lua counts on it
// only what libs/grove.lua uses, as each has 15 pictures. The other kinds: ["bush", 2], ["curtain", 2], ["mound", 2], ["sprays", 2], ["tuft", 1], ["bank", 1], ["shrub", 2]
var LIST = [["ferns", 2], ["spires", 1], ["sapling", 1], ["tallcaps", 2]], frames = [];
LIST.forEach(function (k) { for (var n = 0; n < k[1]; n++) LEANS.forEach(function (s) { frames.push([k[0], n, s]); }); });
draw(frames, function (f) { var L = {}; KINDS[f[0]](L, f[1], gives(f[2], 130, f[0] === "curtain")); return L; });

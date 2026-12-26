// What grows and lies close around the frog in the first level (libs/brush.lua): each a piece of its own, many kinds, so that not all is
// moss. What stands or lies has its foot on the origin; what hangs is held at 84 over it. The game darkens each by the layer it is in.
// 0-3 a sprig with round leaves, 4-5 broad leaves, 6-8 grass, 9-10 a fern, 11-12 mushrooms, 13-14 a ribbed stone, 15 a fallen branch,
// 16-17 a root that comes up and goes down again, 18-20 a low heap of leaves, twigs and grass, 21-23 a vine, 24-25 thin roots that hang,
// 26-27 long leaves that hang, 28-29 bellflowers
R.leaf = ["#0c1e26", "#173c38", "#286044", "#468a4c", "#7cb458", "#bade80"];
R.sage = ["#101e2a", "#203c44", "#365e58", "#568468", "#86aa7a", "#bed09a"];
R.grass = ["#161e20", "#303e2c", "#546636", "#829044", "#b2b85a", "#e0dc8e"];
R.bark = ["#120c14", "#281a20", "#442e2c", "#66483a", "#8c6a4e", "#b49268"];
R.dry = ["#1e1018", "#421e1e", "#743828", "#a65e34", "#cc8e4a", "#eabf74"];
R.stone = ["#121824", "#243040", "#3e4c5a", "#5e7078", "#88989a", "#b8c4bc"];
R.pale = ["#2a2434", "#524a5a", "#847c84", "#b4aaa4", "#dcd2c0", "#f4ecd8"];
R.bell = ["#1c1838", "#363064", "#5a529a", "#8880cc", "#b8b0ec", "#e2dcfc"];
function curve(x, y, len, lean, t) { return [x + lean * t * t, y - len * (t - 0.12 * t * t * Math.min(1, Math.abs(lean) / len) * 3)]; }
// a leaf with a rib, a light side and a dark one; a: where it points
function blade(p, x, y, a, len, wide, ramp, dim) {
  if (BEND) { var q = p.at(x, y); a += turning(y + Math.sin(a) * len / 2); x = q[0]; y = q[1]; } // turned as a whole, by how far over its middle is
  var c = Math.cos(a), s = Math.sin(a), m = Math.ceil(len) + 2, xx, yy;
  for (yy = Math.floor(y - m); yy <= y + m; yy++) for (xx = Math.floor(x - m); xx <= x + m; xx++) {
    var dx = xx - x, dy = yy - y, t = (dx * c + dy * s) / len, v = -dx * s + dy * c;
    if (t < 0 || t > 1) continue;
    var w = wide * Math.pow(Math.sin(PI * Math.pow(t, 0.72)), 0.75);
    if (Math.abs(v) > w + 0.2) continue;
    var over = v * (c >= 0 ? 1 : -1) < 0; // the side that is up
    p.set(xx, yy, ramp, clamp((Math.abs(v) < 0.6 && t < 0.85 ? 1 : over ? 3 : 2) + (over && t > 0.35 && Math.abs(v) > w - 1.3 ? 1 : 0) - dim, 0, 5));
  }
}
function heap(p, n) {
  var i, e, x, y;
  for (i = 0; i < 46; i++) {
    x = (hash(i, n) - 0.5) * 96; e = 1 - Math.pow(x / 54, 2); y = 14 - (i / 46) * (20 + 7 * Math.sin(x / 13 + n * 2)) * e;
    var h = hash(i, n + 9), d = i < 14 ? 2 : i < 30 ? 1 : 0;
    blade(p, x, y, ((x / 60 + hash(i, n + 6) - 0.5) > 0 ? 0 : PI) + ((x / 60 + hash(i, n + 6) - 0.5) > 0 ? 1 : -1) * (hash(i, n + 3) - 0.62) * 1.5, 12 + 8 * hash(i, n + 4), 3.6 + 1.4 * h, h > 0.86 ? "dry" : h > 0.5 ? "sage" : "leaf", d);
  }
}
var KINDS = {
  sprig: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), k, j;
    [[-9, 46 + n * 5, -13], [6, 66 - n * 4, 12]].concat(n % 2 ? [[14, 34, 20]] : []).forEach(function (q, k) {
      var p = k === 1 ? f : b, last = null, m = Math.round(q[1] / 12);
      for (j = 0; j <= 12; j++) { var z = curve(q[0], 6, q[1], q[2], j / 12); if (last) p.limb([[last[0], last[1], 1.5 - j * 0.06], [z[0], z[1], 1.4 - j * 0.06]], "leaf", 1); last = z; }
      for (j = 1; j < m; j++) { var t = j / m + 0.06, o = curve(q[0], 6, q[1], q[2], t), l = 17 - 6 * t, s = (j + k) % 2 ? 1 : -1;
        blade(p, o[0], o[1], s > 0 ? -0.55 - 0.3 * t : PI + 0.55 + 0.3 * t, l, l * 0.3, n > 1 ? "sage" : "leaf", k === 1 ? 0 : 1); if (j > 1) blade(p, o[0], o[1] + 3, s > 0 ? PI + 0.4 : -0.4, l * 0.8, l * 0.25, n > 1 ? "sage" : "leaf", 1); }
      blade(p, last[0], last[1] + 2, -PI / 2 + q[2] * 0.03, 13, 3.8, n > 1 ? "sage" : "leaf", k === 1 ? -1 : 0);
    });
    b.ink(true); f.ink(true);
  },
  dock: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), i;
    for (i = 0; i < 9; i++) { var e = (i - 4) / 4, p = i % 2 ? b : f, len = 44 - 14 * Math.abs(e) + 8 * hash(i, n); blade(p, e * 9, 7, -PI / 2 + e * 1.15 + (hash(i, n + 2) - 0.5) * 0.2, len, 6 + 1.5 * hash(i, n + 1), n ? "sage" : "leaf", i % 2); }
    b.ink(true); f.ink(true);
  },
  grass: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), i, j;
    for (i = 0; i < 26; i++) { var e = (i - 12.5) / 12.5, len = (n === 1 ? 26 : 40) * (1 - 0.45 * e * e) + 14 * hash(i, n), q = [], lean = e * 20 + (hash(i, n + 1) - 0.5) * 22;
      for (j = 0; j <= 7; j++) { var t = j / 7, z = curve(e * 26, 8, len, lean, t); q.push([z[0], z[1] + (n === 1 ? 0 : Math.max(0, t - 0.7) * 12), 1.7 * (1 - t) + 0.35]); }
      (i % 2 ? b : f).limb(q, n === 2 ? "sage" : hash(i, 5) > 0.3 ? "grass" : "leaf", i % 2 ? 1 : 0);
      if (n === 0 && i % 5 === 2) for (j = 0; j < 5; j++) f.body(q[7][0] + (j % 2 ? 1.4 : -1.4), q[7][1] - 5 + j * 2.6, 1.8, 2.2, 0, "dry", 0, function (u, v, k) { return Math.max(2, k); }); }
    b.ink(true); f.ink(true);
  },
  fern: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), i, j;
    for (i = 0; i < 7; i++) { var e = (i - 3) / 3, p = i % 2 ? b : f, len = 62 - 24 * Math.abs(e) + 8 * hash(i, n), last = [e * 6, 7];
      for (j = 1; j <= 15; j++) { var t = j / 15, q = [e * 6 + e * 48 * Math.pow(t, 1.3), 7 - len * (t - 0.42 * Math.abs(e) * t * t * t) + (t > 0.8 ? (t - 0.8) * 22 : 0)], a = Math.atan2(q[1] - last[1], q[0] - last[0]), l = 12 * Math.pow(Math.sin(PI * (0.12 + 0.84 * t)), 0.8);
        p.line([last, q], "leaf", 1); if (j > 2) { blade(p, q[0], q[1], a + 1.15, l, 1.7, n ? "sage" : "leaf", i % 2 + (e >= 0 ? 1 : 0)); blade(p, q[0], q[1], a - 1.15, l, 1.7, n ? "sage" : "leaf", i % 2 + (e >= 0 ? 0 : 1)); } last = q; } }
    b.ink(true); f.ink(true);
  },
  caps: function (L, n) {
    var st = L.back = new Part(), c = L.leaf = new Part(); c.keep = true;
    (n ? [[-20, 18, 9], [-4, 34, 13], [15, 22, 10], [27, 11, 6]] : [[-24, 10, 6], [-12, 24, 11], [8, 15, 8], [21, 28, 12]]).forEach(function (q, j) {
      st.limb([[q[0], 7, 3], [q[0] + 1, -q[1] * 0.5, 2.2], [q[0] - 1, -q[1], 2]], "pale", 1); var p = new Part(); p.keep = true;
      p.body(q[0] - 1, -q[1] + 1, q[2], q[2] * 0.75, 0, n ? "dry" : "pale", 0, function (u, v, k) { return v > 0.25 ? null : v > 0.02 ? ["pale", Math.round(u * q[2]) % 3 ? 2 : 1] : hash(Math.round(u * q[2] / 3), Math.round(v * q[2] / 3) + j) > 0.86 ? 5 : k; }); p.ink(true); c.stamp(p); });
    st.ink(true);
  },
  stone: function (L, n) { // ribbed like a shell, half in the ground
    var p = L.back = new Part(), f = L.leaf = new Part(), d = n ? -1 : 1, i;
    [[d * -20, 5, 22, 15], [d * 14, 2, 28, 21]].forEach(function (c, j) { var q = new Part(); q.keep = true; q.body(c[0], c[1], c[2], c[3], d * 0.12, "stone", 0, function (u, v, k) { var r = Math.abs(((u * c[2] + v * v * 7 * d) / 6.5 + 40) % 1 - 0.5); return v > 0.75 ? null : r > 0.38 ? Math.max(0, k - 2) : k; }); q.ink(true); p.stamp(q); });
    for (i = 0; i < 7; i++) blade(f, -40 + i * 13 + 4 * hash(i, n), 12, -PI / 2 + (hash(i, n + 1) - 0.5) * 1.8, 10 + 7 * hash(i, n + 2), 3, i % 3 ? "leaf" : "grass", i % 2); f.ink(true);
  },
  log: function (L) { // a fallen branch, with a stub and a few leaves on it
    var p = L.back = new Part(), f = L.leaf = new Part(), i; p.keep = true;
    p.limb([[-52, 9, 6], [-24, 3, 8], [10, 1, 7.5], [36, -4, 6], [54, -12, 4]], "bark", 0); p.limb([[14, 0, 5], [22, -16, 3.6], [21, -25, 2.6]], "bark", 0);
    for (i = 0; i < 13; i++) p.line([[-46 + i * 7, 2 + 3 * hash(i, 1) - i * 0.4], [-38 + i * 7, 2 + 4 * hash(i, 2) - i * 0.5]], "bark", 1); p.ink(true);
    [[-34, -3], [-27, -4], [40, -11], [2, -6]].forEach(function (q, j) { blade(f, q[0], q[1], -PI / 2 + (j % 2 ? 0.8 : -0.7), 12, 3.6, "leaf", j % 2); }); f.ink(true);
  },
  root: function (L, n) {
    var b = L.back = new Part(), p = L.leaf = new Part(), d = n ? -1 : 1;
    b.limb([[d * -30, 14, 4], [d * -20, -4, 4], [d * 2, -12, 3.6], [d * 20, -2, 3.6], [d * 30, 14, 4]], "bark", 1); b.ink(true);
    p.limb([[d * -54, 14, 4.5], [d * -40, 1, 6], [d * -18, -5, 6.5], [d * 4, 3, 6], [d * 12, 16, 6]], "bark", 0); p.limb([[d * 16, 16, 4], [d * 28, 1, 4.6], [d * 44, 2, 4], [d * 56, 14, 3]], "bark", 0); p.limb([[d * -22, -6, 3], [d * -14, -17, 2], [d * -18, -25, 1.2]], "bark", 0); p.ink(true);
  },
  heap: function (L, n) { var p = L.leaf = new Part(); p.keep = true; heap(p, n * 17 + 3); p.ink(true); },
  vine: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), k, j;
    for (k = 0; k < 3 + n % 2; k++) { var x = -20 + k * 15 + 6 * hash(k, n), len = 40 + 52 * hash(k, n + 3), p = k % 2 ? b : f, last = [x, -86], m = Math.round(len / 7);
      for (j = 1; j <= m; j++) { var t = j / m, q = [x + Math.sin(t * 4 + k + n) * 5, -86 + len * t], l = 11 - 4 * t; p.line([last, q], "bark", 2); blade(p, q[0], q[1], j % 2 ? 0.75 : PI - 0.75, l, l * 0.34, n === 1 ? "sage" : "leaf", k % 2); last = q; }
      blade(p, last[0], last[1], PI / 2, 9, 2.6, "leaf", 0); }
    b.ink(true); f.ink(true);
  },
  dangle: function (L, n) {
    var b = L.back = new Part(), k, j;
    for (k = 0; k < 6; k++) { var x = -30 + k * 11 + 5 * hash(k, n), len = 26 + 50 * hash(k, n + 7), q = []; for (j = 0; j <= 9; j++) { var t = j / 9; q.push([x + Math.sin(t * 5 + k * 2) * 4 * t + (k - 2.5) * 2 * t, -88 + len * t, 3 * (1 - t) + 0.5]); }
      b.limb(q, "bark", k % 2); b.limb([[q[5][0], q[5][1], 1], [q[5][0] + (k % 2 ? 8 : -8), q[5][1] + 12, 0.5]], "bark", 1); }
    b.ink(true);
  },
  drape: function (L, n) {
    var b = L.back = new Part(), f = L.leaf = new Part(), i;
    for (i = 0; i < 11; i++) { var e = (i - 5) / 5; blade(i % 2 ? b : f, e * 28, -89, PI / 2 - e * 0.55 + (hash(i, n) - 0.5) * 0.3, 34 + 26 * hash(i, n + 1), 4.6 + hash(i, n + 2) * 1.6, n ? "sage" : "leaf", i % 2 ? 2 : 1); }
    b.ink(true); f.ink(true);
  },
  bells: function (L, n) {
    var s = L.back = new Part(), f = L.leaf = new Part(), i, j; f.keep = true;
    for (i = 0; i < 9; i++) blade(s, -16 + i * 4, 7, -PI / 2 + (i - 4) * 0.2, 20 + 6 * hash(i, n), 2.6, "leaf", i % 2);
    [[-12, 38, -12], [2, 52, 9], [12, 34, 18]].forEach(function (q, k) { var last = [q[0], 6]; for (j = 1; j <= 10; j++) { var z = curve(q[0], 6, q[1], q[2], j / 10); s.line([last, z], "leaf", 2); last = z;
      if (j > 4 && j % 2 === (n ? 1 : 0)) { var d = q[2] > 0 ? 1 : -1; f.body(z[0] + d * 4, z[1] + 5, 3.6, 4.2, 0, n ? "pale" : "bell", 0, function (u, v, c) { return v > 0.6 && Math.round(u * 3) % 2 ? null : Math.max(2, c); }); } } });
    s.ink(true); f.ink(true);
  }
};
var frames = [];
[["sprig", 4], ["dock", 2], ["grass", 3], ["fern", 2], ["caps", 2], ["stone", 2], ["log", 1], ["root", 2], ["heap", 3], ["vine", 3], ["dangle", 2], ["drape", 2], ["bells", 2]].forEach(function (k) { for (var i = 0; i < k[1]; i++) frames.push([k[0], i]); });
var STILL = { caps: 1, stone: 1, log: 1, root: 1, heap: 1 };
if (NAME === "brush-sway") { // the same as they sway (libs/brush.lua): a row for each that does, 15 ways from left to right, then those that lie still
  var still = frames.filter(function (f) { return STILL[f[0]]; }), all = [];
  frames.forEach(function (f) { if (!STILL[f[0]]) for (var i = -7; i <= 7; i++) all.push([f[0], f[1], i / 7]); });
  frames = all.concat(still);
}
draw(frames, function (f) {
  var L = {}, hangs = f[0] === "vine" || f[0] === "dangle" || f[0] === "drape";
  bend((f[2] || 0) * 0.2, 80, hangs, hangs ? -84 : 0);
  KINDS[f[0]](L, f[1]); bend(0); return L;
});

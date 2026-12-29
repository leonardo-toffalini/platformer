// What stands between the eye and the solid wood in the first level (libs/thicket.lua): large pieces that lie over each other in several
// layers, so that the inside of a wall is a thicket one looks into and no black field. Few tones, so that they grow together into one mass,
// and one light edge, up and to the left, so that each can still be made out. The game darkens each by its layer.
// Foot on the origin: 0-2 great leaves, 3-4 fern fronds, 5-7 curled ferns, 8-9 a tangle of roots, 10-11 a mound of leaves, 12 the ribbed husk
// of something large, 13 shelves of fungus on a stump. Held at 216 over it: 14-16 ivy, 17 hanging roots
R.leaf = ["#0b1a20", "#13302e", "#1f4a3c", "#33694a", "#5b9258", "#a2cc7c"];
R.sage = ["#0c1a24", "#162e38", "#24484c", "#3a665e", "#648c74", "#a8c49a"];
R.bark = ["#100e16", "#1e1a22", "#352b30", "#524240", "#7a6252", "#b4967a"];
R.husk = ["#0e1420", "#1a2632", "#2c3e4a", "#465c66", "#708488", "#b2c4bc"];
R.dry = ["#1a1018", "#341e20", "#5a3228", "#8a5434", "#ba804a", "#e6bc7e"];
var UP = -PI / 2;
// a point on a stem that starts at x, y toward a and turns by bow until its end; t: 0..1
function along(x, y, a, len, bow, t) {
  if (Math.abs(bow) < 0.01) return [x + Math.cos(a) * len * t, y + Math.sin(a) * len * t, a];
  var r = len / bow, b = a + bow * t;
  return [x + r * (Math.sin(b) - Math.sin(a)), y - r * (Math.cos(b) - Math.cos(a)), b];
}
// a leaf that bends along its length, with a rib and side veins; the side toward the light is lighter, with one bright edge
function leaf(p, x, y, a, len, wide, bow, ramp, dim, tone) {
  var n = Math.ceil(len * 2.2), i, v;
  for (i = 0; i <= n; i++) {
    var t = i / n, z = along(x, y, a, len, bow, t), w = wide * Math.pow(Math.sin(PI * Math.pow(t, 0.8)), 0.8), nx = -Math.sin(z[2]), ny = Math.cos(z[2]);
    var lit = -0.5 * nx - 0.85 * ny > 0 ? 1 : -1; // which side is toward the light
    for (v = -w; v <= w; v += 0.45) {
      var s = v * lit > 0 ? 2 : 1, vein = Math.abs((t * len - Math.abs(v) * 0.9) % 13);
      if (wide > 9 && vein < 1.1 && Math.abs(v) < w - 2 && t < 0.9) s -= 1;
      if (Math.abs(v) < Math.max(0.8, wide * 0.06)) s = 3;
      if (v * lit > w - Math.max(1.2, wide * 0.09) && t > 0.12) s = t > 0.3 && t < 0.92 ? 4 : 3;
      p.set(z[0] + nx * v, z[1] + ny * v, ramp, clamp(s - dim - (t < 0.18 ? 1 : 0), 0, 5));
    }
  }
}
function stem(p, x, y, a, len, bow, r0, r1, ramp, dim) {
  var q = [], i; for (i = 0; i <= 14; i++) { var z = along(x, y, a, len, bow, i / 14); q.push([z[0], z[1], r0 + (r1 - r0) * i / 14]); }
  p.limb(q, ramp, dim); return q;
}
function three(L) { L.back = new Part(); L.mid = new Part(); L.front = new Part(); return [L.back, L.mid, L.front]; }
function inked(L) { L.back.ink(true); L.mid.ink(true); L.front.ink(true); }
var KINDS = {
  fan: function (L, n) {
    var P = three(L), i, m = 9;
    for (i = 0; i < m; i++) { var e = (i - (m - 1) / 2) / ((m - 1) / 2), k = i % 3, len = 172 - 62 * e * e + 26 * (hash(i, n) - 0.5);
      leaf(P[k], e * 16, 4, UP + e * 0.95 + (hash(i, n + 3) - 0.5) * 0.2, len, [19, 22, 24][k] * (0.85 + 0.3 * hash(i, n + 5)) * (n === 1 ? 0.62 : 1), e * 0.95 + (hash(i, n + 7) - 0.5) * 0.5, n === 2 ? "sage" : "leaf", k === 0 ? 1 : 0); }
    inked(L);
  },
  frond: function (L, n) {
    var P = three(L), i, j;
    for (i = 0; i < 7; i++) { var e = (i - 3) / 3, k = i % 3, len = 192 - 56 * Math.abs(e) + 20 * (hash(i, n) - 0.5), bow = e * 1.35 + (hash(i, n + 2) - 0.5) * 0.4, a = UP + e * 0.6;
      stem(P[k], e * 10, 4, a, len, bow, 2.6, 0.8, "leaf", 1);
      for (j = 4; j < 30; j++) { var t = j / 30, z = along(e * 10, 4, a, len, bow, t), l = 40 * Math.pow(Math.sin(PI * Math.pow(t, 0.62)), 0.9) + 3;
        leaf(P[k], z[0], z[1], z[2] + 1.05, l, 3.4, -0.5, n ? "sage" : "leaf", k === 0 ? 1 : 0); leaf(P[k], z[0], z[1], z[2] - 1.05, l, 3.4, 0.5, n ? "sage" : "leaf", k === 0 ? 1 : 0); } }
    inked(L);
  },
  crook: function (L, n) { // the young fronds of a giant fern, still rolled up
    var P = three(L), i, j;
    [[-30, 118, -0.35, 0.5, -1], [26, 142, 0.3, -0.5, 1], [-2, 186, -0.06, 0.24, n === 1 ? -1 : 1], [46, 84, 0.6, -0.4, 1]].slice(0, n === 2 ? 3 : 4).forEach(function (q, k) {
      var p = P[k === 2 ? 2 : k % 2], ramp = n === 2 ? "sage" : "leaf", d = k === 2 ? 0 : 1, len = q[1] - n * 9, w = 8 - k * 0.6, s = stem(p, q[0] * 0.5, 4, UP + q[2], len, q[3], w, w * 0.72, ramp, d), z = along(q[0] * 0.5, 4, UP + q[2], len, q[3], 1);
      var c = [], r = 25 - k * 2, side = q[4], a0 = z[2] - side * PI / 2, cx = z[0] - Math.cos(a0) * r, cy = z[1] - Math.sin(a0) * r;
      for (j = 0; j <= 60; j++) { var t = j / 60, rr = r * Math.pow(1 - t, 0.85) + 1.5, a = a0 + side * t * 4.4 * PI * 0.92; c.push([cx + Math.cos(a) * rr, cy + Math.sin(a) * rr, w * 0.72 * (1 - 0.62 * t)]); }
      p.limb(c, ramp, d);
      for (j = 3; j < 13; j++) { var o = along(q[0] * 0.5, 4, UP + q[2], len, q[3], j / 14), g = j % 2 ? 1 : -1; leaf(p, o[0], o[1], o[2] + g * 0.8, 15 + 7 * hash(j, k + n), 3.6, -g * 0.7, ramp, d); }
      for (j = 0; j < 9; j++) { var u = c[j * 3], b = Math.atan2(u[1] - cy, u[0] - cx); leaf(p, u[0], u[1], b + side * 0.5, 10 - j * 0.5, 2.8, side * 0.6, ramp, d); }
    });
    inked(L);
  },
  roots: function (L, n) {
    var P = three(L), i, j;
    for (i = 0; i < 9; i++) { var k = i % 3, x = -78 + i * 18 + 14 * (hash(i, n) - 0.5), s = hash(i, n + 1) > 0.5 ? 1 : -1, q = [], r = [13, 10, 7][k] * (0.8 + 0.5 * hash(i, n + 2)), h = 150 + 56 * hash(i, n + 3), w = 18 + 20 * hash(i, n + 4);
      for (j = 0; j <= 16; j++) { var t = j / 16; q.push([x + s * w * Math.sin(t * 3.6 + i) + s * 18 * t, 10 - h * t, r * (1 - 0.93 * t) * (1 + 0.14 * Math.sin(t * 17 + i))]); }
      P[k].limb(q, "bark", k === 0 ? 1 : 0);
      for (j = 4; j < 15; j += 3) { var z = q[j], g = hash(i, j) > 0.5 ? 1 : -1; P[k].limb([[z[0], z[1], z[2] * 0.4], [z[0] + g * 17, z[1] - 13, 2], [z[0] + g * 26, z[1] - 32 - 9 * hash(j, i), 0.7]], "bark", k === 0 ? 1 : 0); }
      if (k) for (j = 2; j < 13; j += 2) leaf(P[k], q[j][0], q[j][1] - q[j][2] * 0.6, UP + (hash(i, j + 2) - 0.5) * 2.4, 11 + 6 * hash(j, i), 4, 0.4, "leaf", 0); }
    inked(L);
  },
  mound: function (L, n) {
    var P = three(L), i;
    P[0].body(0, 0, 92, 70, 0, n ? "sage" : "leaf", 0, function () { return 0; });
    for (i = 0; i < 150; i++) { var u = hash(i, n + 1) * 2 - 1, up = Math.pow(i / 150, 0.8), top = (1 - u * u) * (118 + 26 * Math.sin(u * 5 + n * 2)), y = 6 - top * (1 - up * 0.92), x = u * 98, k = i < 60 ? 0 : i < 110 ? 1 : 2;
      leaf(P[k], x, y + 10, UP + u * 1.2 + (hash(i, n + 4) - 0.5) * 1.7, 26 + 16 * hash(i, n + 5), 8 + 3 * hash(i, n + 6), (hash(i, n + 7) - 0.5) * 1.2, n ? "sage" : "leaf", up > 0.62 ? 1 : 0); }
    inked(L);
  },
  husk: function (L) { // plates that lie over each other, along an arch that rises out of the leaves
    var P = three(L), i, j;
    for (i = 13; i >= 0; i--) { var t = i / 13, a = PI + t * PI * 0.86, cx = Math.cos(a) * 74 + 4, cy = Math.sin(a) * 108 + 2, r = 34 - 15 * Math.abs(t - 0.32) - t * 8, q = Math.atan2(Math.cos(a) * 108, -Math.sin(a) * 74);
      P[1].body(cx, cy, 13, r, q, "husk", 0, function (u, v, k) { return u < -0.62 ? 0 : u > 0.5 && v < 0.2 ? 4 : Math.abs(v) > 0.86 ? 1 : Math.abs((v * 9) % 2) < 0.4 ? 1 : v < -0.1 ? 3 : 2; });
      if (i % 2) P[0].limb([[cx + Math.cos(a) * -r * 0.7, cy - Math.sin(a) * r * 0.7, 3.5], [cx * 0.45, cy * 0.5 + 6, 2.6], [cx * 0.32, cy * 0.28 + 12, 1]], "husk", 1); }
    for (i = 0; i < 16; i++) leaf(P[2], -100 + i * 13, 8, UP + (hash(i, 3) - 0.5) * 1.3, 30 + 26 * hash(i, 4), 7, (hash(i, 5) - 0.5), i % 4 ? "leaf" : "sage", 0);
    inked(L);
  },
  shelves: function (L) {
    var P = three(L), i;
    P[0].limb([[-16, 8, 46], [-10, -60, 38], [-14, -120, 33], [-20, -152, 22], [-26, -186, 5]], "bark", 1);
    for (i = 0; i < 22; i++) { var x = -48 + (i % 8) * 11; P[0].line([[x, 4 - 50 * hash(i, 1)], [x + 3, -40 - 60 * hash(i, 1)], [x + 5, -70 - 80 * hash(i, 1)]], "bark", i % 3 ? 0 : 2); }
    [[24, -34, 48], [-40, -62, 40], [22, -92, 42], [-36, -122, 32], [18, -146, 30]].forEach(function (q, k) {
      P[1 + k % 2].body(q[0], q[1], q[2], q[2] * 0.36, (k % 2 ? 1 : -1) * 0.12, k % 2 ? "husk" : "dry", 0, function (u, v, s) { return v > 0.34 ? null : v > 0.1 ? 0 : v > -0.12 ? 4 : Math.abs(((u * u + v * v) * 5) % 1.4) < 0.45 ? 1 : 2; }); });
    for (i = 0; i < 14; i++) leaf(P[2], -80 + i * 12, 8, UP + (hash(i, 13) - 0.5) * 1.3, 26 + 22 * hash(i, 14), 6, 0.5, "leaf", 0);
    inked(L);
  },
  ivy: function (L, n) {
    var P = three(L), i, j;
    for (i = 0; i < 11; i++) { var k = i % 3, x = -100 + i * 20 + 9 * (hash(i, n) - 0.5), len = 70 + 138 * hash(i, n + 1) * (0.6 + 0.4 * Math.cos((i - 5) / 5 * 1.4)), m = Math.round(len / 10), last = [x, -218];
      for (j = 1; j <= m; j++) { var t = j / m, z = [x + Math.sin(t * 4 + i * 2) * 8, -218 + len * t], g = j % 2 ? 1 : -1, l = 23 - 9 * t; P[k].limb([[last[0], last[1], 1.7], [z[0], z[1], 1.4]], "bark", 1);
        leaf(P[k], z[0], z[1], PI / 2 - g * 1.0, l, l * 0.36, g * 0.7, n === 1 ? "sage" : "leaf", k === 0 ? 1 : 0); last = z; }
      leaf(P[k], last[0], last[1], PI / 2, 17, 5, 0.2, "leaf", 0); }
    inked(L);
  },
  tendrils: function (L, n) {
    var P = three(L), i, j;
    for (i = 0; i < 12; i++) { var k = i % 3, x = -100 + i * 18, len = 90 + 120 * hash(i, n), r = [9, 7, 5][k], q = [];
      for (j = 0; j <= 14; j++) { var t = j / 14; q.push([x + Math.sin(t * 5 + i * 1.7) * 13 * t, -222 + len * t, r * (1 - 0.9 * t) + 0.5]); }
      P[k].limb(q, "bark", k === 0 ? 1 : 0); for (j = 5; j < 13; j += 3) P[k].limb([[q[j][0], q[j][1], q[j][2] * 0.5], [q[j][0] + (j % 2 ? 11 : -11), q[j][1] + 18, 0.6]], "bark", 1); }
    inked(L);
  }
};
var frames = [];
[["fan", 3], ["frond", 2], ["crook", 3], ["roots", 2], ["mound", 2], ["husk", 1], ["shelves", 1], ["ivy", 3], ["tendrils", 1]].forEach(function (k) { for (var i = 0; i < k[1]; i++) frames.push([k[0], i]); });
draw(frames, function (f) { var L = {}; KINDS[f[0]](L, f[1]); return L; });

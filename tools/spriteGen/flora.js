// Everything that grows on the wood: its foot on the origin, its roots a little under it, since the ground is drawn over
// them. Each has a frame for each of LEANS (kit.js), from bent far to the left to far to the right, all drawn anew; libs/decor.lua picks one
// by the breeze and by what runs into it. k: the kind, n: which of its variants, s: -1..1, how hard it blows
var KINDS = {
  lampwort: function (L, n, s) { // a nodding flower with a lamp in it
    var d = n ? -1 : 1, st = L.stem = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(), dx = s * 3;
    [[-1, 13, -2.7], [1, 15, -0.5], [-1, 9, -2.2], [1, 10, -1.0]].forEach(function (a, i) { lf.leaf(0, 1, a[2] + s * 0.06, a[1] + 3, 2.6, "fern", i > 1 ? 1 : 0); });
    var p = []; for (var i = 0; i <= 14; i++) { var t = i / 14; p.push([-d * 5 + d * 15 * t * t + dx * t, 3 - 52 * Math.sin(t * 2.05), 1.5 - t * 0.5]); }
    st.limb(p, "fern", 0); var e = p[14], hx = e[0], hy = e[1] - 1;
    st.leaf(p[5][0], p[5][1], d > 0 ? -2.5 : -0.6, 9, 2, "fern", 0);
    b.body(hx, hy + 6, 6.2, 7.6, 0, "glow", 0, function (u, v, k) { return v > 0.72 && Math.sin(u * 9) > 0.1 ? null : Math.abs(u) < 0.3 && v > -0.1 ? 5 : Math.abs(u * 6.2) % 3 < 0.7 ? 2 : Math.max(3, k + 1); });
    b.ink(true);
    [-1.0, -0.35, 0.35, 1.0].forEach(function (a) { b.leaf(hx, hy - 2, PI / 2 + a, 8, 1.7, "fern", a > 0 ? 1 : 0); });
    b.dot(hx, hy + 15, "glow", 4); b.dot(hx + 1, hy + 18, "glow", 3);
    st.ink(true); lf.ink(true);
  },
  glowcap: function (L, n, s) { caps(L, n, s, "teal", [[-13, 13, 5], [9, 11, 5], [-3, 24, 7.5], [16, 6, 3.5], [-19, 5, 3]], 1); },
  cap: function (L, n, s) { caps(L, n, s, "rust", [[-9, 11, 6], [11, 8, 5], [2, 18, 8], [-17, 4, 3.5]], 0); },
  airplant: function (L, n, s) { // straps of leaves round a pale violet spike: only emberthorn is red
    var lf = L.leaf = new Part(), st = L.stem = new Part(), b = L.bloom = new Part(), i;
    st.limb([[0, 2, 1.5], [s * 2, -20, 1.2], [s * 5, -40, 1]], "fern", 0); st.ink(true);
    for (i = 0; i < 11; i++) { var t = i / 10, x = s * (2 + 3 * t), y = -18 - i * 2.3, w = 4.6 * (1 - t * 0.7); b.leaf(x, y, -2.5 + n * 0.1, w + 1, 1.3, "lilac", 0); b.leaf(x, y, -0.64, w + 1, 1.3, "lilac", 1); }
    b.ink(true);
    for (i = -4; i <= 4; i++) { if (!i) continue;
      var far = i * 6.4, up = 25 - Math.abs(i) * 3.4, q = [];
      for (var j = 0; j <= 7; j++) { var a = j / 7; q.push([far * Math.pow(a, 0.8) + s * a * 2, 2 - up * Math.sin(a * 2.1), 2.1 * (1 - a) + 0.5]); }
      lf.limb(q, i % 2 ? "fern" : "oak", Math.abs(i) < 3 ? 0 : i > 0 ? 1 : 0);
    }
    lf.ink(true);
  },
  fern: function (L, n, s, ramp) {
    var lf = L.leaf = new Part(), b = L.back = new Part();
    [[-28, 22, 1], [30, 20, 1], [-13, 34, 0], [15, 31, 0], [-34, 9, 0], [33, 8, 0]].slice(0, n === 1 ? 4 : 6).forEach(function (f, i) {
      var p = f[2] ? b : lf, last, len = 1 - 0.12 * n * hash(i, n);
      for (var j = 0; j <= 15; j++) {
        var t = j / 15, x = f[0] * len * Math.pow(t, 0.85) + s * 4 * t * t, y = 2 - f[1] * len * Math.sin(t * 2.3) * 1.15, w = (1.5 + 6.5 * Math.sin(PI * Math.pow(t, 0.6))) * (f[2] ? 0.9 : 1);
        if (last) { p.line([last, [x, y]], ramp, 1);
          var a = Math.atan2(y - last[1], x - last[0]);
          if (j % 2 || w < 5) { p.leaf(x, y, a - 1.15, w, 1.1, ramp, f[2]); p.leaf(x, y, a + 1.15, w, 1.1, ramp, f[2] + 1); } }
        last = [x, y];
      }
    });
    lf.ink(true); b.ink(true);
  },
  flower: function (L, n, s) {
    var st = L.stem = new Part(), lf = L.leaf = new Part(), b = L.bloom = new Part(); b.keep = true;
    [[-14, 15], [-5, 26], [5, 18], [13, 23], [19, 11]].forEach(function (f, i) {
      var h = f[1] + hash(i, n) * 6, q = stalk(f[0], 2, h, s * 4 + (hash(i, n + 3) - 0.5) * 8, 1), x = Math.round(q[0]), y = Math.round(q[1]);
      stem(st, f[0], 2, h, q[0] - f[0], 0.8, "fern", 0);
      lf.leaf(f[0], 2, -1.57 - 0.8 + (i % 2) * 1.6 + s * 0.08, 10 + hash(i, 7) * 4, 1.6, "fern", i % 2);
      if (n === 0) { for (var k = 0; k < 5; k++) b.leaf(x, y, k * 1.257 - 1.57, 4.4, 1.5, "pale", k > 1 && k < 4 ? 0 : -1); b.dot(x, y, "glow", 3); b.dot(x + 1, y, "glow", 2); }
      else if (n === 1) { b.body(x + 2, y + 3, 2.8, 3.8, -0.2, "lilac", 0, function (u, v, k) { return v > 0.6 && Math.abs(u) < 0.25 ? null : k + 1; }); b.dot(x + 2, y + 7, "pale", 5); }
      else for (var m = 0; m < 4; m++) b.body(x + (m % 2 ? 1.5 : -1.5), y + m * 3.2, 2.1, 2, 0, "teal", 0, function (u, v, k) { return k + 2; }); // a spike of small bells
    });
    b.ink(true); lf.ink(true); st.ink(true);
  },
  twigs: function (L, n, s, ramp) { // young shoots
    var st = L.stem = new Part(), lf = L.leaf = new Part(), b = L.back = new Part(), narrow = ramp === "willow";
    [[-9, 34, -15], [1, 48, 4], [9, 36, 17]].slice(0, n === 1 ? 2 : 3).forEach(function (f, i) {
      var h = f[1] * (0.72 + 0.32 * hash(i, n + 5)), lean = f[2] + s * 6, p = i === 0 ? b : lf;
      stem(st, f[0] * 0.5, 3, h, lean, 1.2, ramp === "willow" ? "grey" : "bark", 0);
      for (var j = 3; j <= 9; j++) {
        var q = stalk(f[0] * 0.5, 3, h, lean, j / 9), d = j % 2 ? 1 : -1, size = narrow ? 11 : 9 - Math.abs(j - 6) * 0.5;
        p.leaf(q[0], q[1], j === 9 ? -1.4 + lean * 0.02 : (d > 0 ? -0.35 : PI + 0.35) + s * 0.12 * d, size, narrow ? 1.5 : 2.5, ramp, (i === 0 ? 1 : 0) + (d > 0 ? 0 : hash(j, i) > 0.5 ? 1 : 0));
      }
    });
    st.ink(true); lf.ink(true); b.ink(true);
  },
  stub: function (L, n) { // what is left of broken branches
    var st = L.stem = new Part(), b = L.bloom = new Part(), lf = L.leaf = new Part();
    [[-12, 24, 5, -3], [9, 15, 4.4, 4], [0, 37, 6.4, 2]].slice(n).forEach(function (f, i) {
      var p = new Part(), x = f[0], top = 2 - f[1];
      p.limb([[x, 5, f[2] * 1.35], [x, -2, f[2]], [x + f[3], top, f[2] * 0.8]], n ? "grey" : "bark", 0);
      for (var y = top - 6; y < 3; y++) for (var q = -8; q <= 8; q++) { var g = Math.sin((q + Math.sin(y * 0.18 + i) * 1.5) * 1.7); if (y > top + 2 && g > 0.75 && p.r[(Math.round(y) + OY) * W + Math.round(x + q) + OX]) p.dot(x + q, y, n ? "grey" : "bark", 1); }
      [-3, -1, 1, 3].forEach(function (q, j) { var h = 3 + hash(j, i + n) * 7; p.limb([[x + f[3] + q * f[2] / 5, top, 1.2], [x + f[3] + q * f[2] / 5 + 0.5, top - h, 0.5]], n ? "grey" : "bark", j > 2 ? 0 : -2); }); // splinters
      p.ink(true); st.stamp(p);
    });
    [[7, -13, 5], [6, -20, 3.6]].forEach(function (f) { b.body(f[0] + 1, f[1], f[2], 2, 0.1, "rust", 0, function (u, v, k) { return v > 0.3 ? ["pale", 3] : k + 1; }); });
    b.ink(true);
    for (var i = 0; i < 13; i++) lf.leaf(-20 + i * 3.3, 3, -1.57 + (hash(i, n) - 0.5) * 1.6, 5 + hash(i, 4) * 4, 1.3, "oak", i % 2);
    lf.ink(true);
  },
  wicker: function (L, n) { // a woven fence, mended with paler reed
    var st = L.stem = new Part(), b = L.bloom = new Part(), lf = L.leaf = new Part(), i, row; b.keep = true;
    for (i = -2; i <= 2; i++) st.limb([[i * 9 + hash(i, n), 4, 2], [i * 9 + (hash(i, n + 2) - 0.5) * 3, -31 - hash(i, n + 1) * 8, 1.6]], "bark", 0);
    st.ink(true);
    for (row = 0; row < 7; row++) { if (n && row === 5) continue;
      for (var x = -21; x <= 21; x++) {
        var o = Math.sin((x / 9 + row) * PI + PI / 2), y = -3 - row * 4 + Math.sin(x * 0.13 + row) * 0.8, r = (row + n) % 3 === 1 ? "reed" : "bark";
        if (o < -0.55) continue; // behind a stake
        b.dot(x, y - 1, r, o > 0.4 ? 4 : 3); b.dot(x, y, r, o > 0.4 ? 3 : 2); b.dot(x, y + 1, r, 1);
      }
    }
    b.limb([[20, -7, 1.1], [27, -10, 0.8], [29, -15, 0.5]], "reed", 0); b.limb([[-20, -19, 1.1], [-26, -17, 0.8], [-28, -12, 0.5]], "reed", 0); // loose ends
    b.ink(true);
    for (i = 0; i < 6; i++) lf.leaf(-22 + i * 9, 3, -1.57 + (hash(i, n + 8) - 0.5) * 1.5, 7, 1.5, "oak", i % 2);
    lf.ink(true);
  },
  edge: function (L, n, s, ramp) { // leaves hanging over the corner of a ledge to the right; the corner is on the origin
    var lf = L.leaf = new Part(), b = L.back = new Part(), narrow = ramp === "willow", N = narrow ? 13 : 11;
    for (var i = 0; i < N; i++) {
      var t = i / (N - 1), p = i % 3 === 0 ? b : lf, a = 0.15 + t * 1.55 + (hash(i, n) - 0.5) * 0.5;
      p.leaf(-13 + t * 13, 1 + t * 5 - hash(i, 3) * 3, a - s * 0.1, (narrow ? 12 : 9) + hash(i, n + 2) * 4, narrow ? 1.5 : 2.6, ramp, i % 3 === 0 ? 1 : 0);
    }
    b.ink(true); lf.ink(true);
  },
  cover: function (L, n, s, ramp) { // low cushions of moss, a shoot or two and a fallen leaf
    var lf = L.leaf = new Part(), b = L.back = new Part(), i;
    for (i = 0; i < 5; i++) { var x = -18 + i * 9 + hash(i, n) * 4; b.body(x, 3, 6 + hash(i, n + 1) * 3, 4 + hash(i, n + 2) * 3, 0, ramp, 0, function (u, v, k) { return Math.max(1, k - (hash(Math.round(u * 6), Math.round(v * 4) + i) > 0.6 ? 1 : 0)); }); }
    b.ink(true);
    for (i = 0; i < 4 + n; i++) lf.leaf(-18 + hash(i, n + 4) * 36, 0, -1.57 + (hash(i, n + 5) - 0.5) + s * 0.25, 6 + hash(i, n + 6) * 5, 0.9, ramp, i % 2 - 1);
    if (n === 1) lf.leaf(4, 0, -0.2, 7, 2, "rust", 1);
    lf.ink(true);
  }
};
function caps(L, n, s, ramp, list, glows) { // mushrooms: glowing ones shine from the gills
  var st = L.stem = new Part(), b = L.bloom = new Part();
  list.forEach(function (c, i) {
    var x = (n ? -c[0] : c[0]), h = c[1] * (0.85 + 0.3 * hash(i, n)), r = c[2], tx = x + s * h * 0.06 + (hash(i, n + 1) - 0.5) * 4, p = new Part(), q = new Part();
    p.limb([[x, 3, r * 0.3 + 0.4], [x + (tx - x) * 0.3, 2 - h * 0.5, r * 0.22 + 0.3], [tx, 2 - h, r * 0.2 + 0.3]], "pale", glows); p.ink(true); st.stamp(p);
    q.body(tx, 2 - h, r, r * (glows ? 0.95 : 0.7), (hash(i, 6) - 0.5) * 0.3, ramp, 0, function (u, v, k) {
      if (v > 0.32) return null;
      if (v > 0.02) return glows ? (Math.round(u * r) % 2 ? 5 : 3) : ["pale", Math.round(u * r) % 2 ? 4 : 2];
      return hash(Math.round(u * r / 2), Math.round(v * r / 2) + i) > 0.86 ? Math.min(5, k + 2) : glows ? Math.max(1, k) : k + (k < 3 ? 1 : 0);
    });
    q.keep = true; q.ink(true); b.stamp(q);
  });
}
// in this order in the sheet: libs/decor.lua counts on it. TALLS: how tall each is, where it isn't about 48; what hangs is below 0
var LIST = [["lampwort", 2], ["glowcap", 2], ["cap", 2], ["airplant", 2], ["fern", 3, "fern"], ["flower", 3], ["twigs", 3, "oak"], ["stub", 2], ["wicker", 2],
  ["edge", 2, "oak"], ["cover", 3, "oak"], ["fern", 2, "willow"], ["twigs", 3, "willow"], ["edge", 2, "willow"], ["cover", 3, "lichen"]];
var frames = [], TALLS = { fern: 36, flower: 34, glowcap: 30, cap: 30, stub: 110, wicker: 90, edge: -30, cover: 20 };
LIST.forEach(function (k) { for (var n = 0; n < k[1]; n++) LEANS.forEach(function (s) { frames.push([k[0], n, s, k[2]]); }); });
draw(frames, function (f) { var L = {}, t = TALLS[f[0]] || 48; KINDS[f[0]](L, f[1], gives(f[2], Math.abs(t), t < 0), f[3]); return L; });

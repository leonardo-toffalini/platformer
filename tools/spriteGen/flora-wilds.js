// What grows in the Tangle, the Flagmead and the Rushes. As in flora.js: the foot on the origin, its roots a little under
// it, four frames from standing still to leaning in a gust. s: 0..1, how hard it blows. libs/decor.lua counts on the order
function P() { return new Part(); }
function shroom(L, list, s, ramp, glows, tall) {
  var st = L.stem = P(), b = L.bloom = P();
  list.forEach(function (c, i) {
    var x = c[0], h = c[1], r = c[2], tx = x + s * h * 0.07 + (hash(i, 3) - 0.5) * 4, p = P(), q = P();
    p.limb([[x, 3, r * 0.26 + 0.4], [tx, 2 - h, r * 0.16 + 0.4]], "pale", glows); p.ink(true); st.stamp(p);
    q.body(tx, 3 - h, r, r * tall, 0, ramp, 0, function (u, v, k) { return v > 0.3 + (Math.round(u * r) % 2 ? 0.12 : 0) ? null : v > 0.05 ? (Math.round(u * r) % 2 ? (glows ? 5 : 2) : 3) : Math.round((u + v * 0.2) * r) % 3 === 0 ? Math.max(1, k - 1) : glows ? Math.max(2, k) : k + 1; });
    q.keep = true; q.ink(true); b.stamp(q);
  });
}
function tufts(L, list, s, ramp, w, droop) { // x, height, lean
  var lf = L.leaf = L.leaf || P(), bk = L.back = L.back || P();
  list.forEach(function (b, i) { (i % 3 === 0 ? bk : lf).blade(b[0], 3, b[1], b[2] + s * b[1] * 0.16, w * (0.8 + 0.4 * hash(i, b[1])), ramp, i % 3 === 0 ? 1 : 0, droop * hash(i, 5)); });
  bk.ink(true); lf.ink(true);
}
function bound(L, ramp, n, h, s, bind, tips) { // a sheaf standing on the ground, tied round its middle
  var st = L.stem = P(), b = L.bloom = P(), bk = L.back = P();
  for (var i = 0; i < n; i++) { var u = (i + 0.5) / n * 2 - 1, p = i % 3 === 0 ? bk : st, top = h * (0.8 + 0.3 * hash(i, 2));
    var pts = [[u * 15, 4, 1.5], [u * 7, -h * 0.42, 1.6], [u * 17 + s * 3, -top, 1]]; p.limb(pts, ramp, i % 3 === 0 ? 1 : 0); if (tips) tips(p, pts[2][0], -top, u, i); }
  bk.ink(true); st.ink(true);
  for (i = 0; i < 3; i++) b.limb([[-9, -h * 0.42 - 3 + i * 3, 1.3], [0, -h * 0.42 - 1 + i * 3, 1.5], [9, -h * 0.42 - 3 + i * 3, 1.3]], bind, i > 1 ? 1 : 0);
  b.ink(true);
}
function litter(L, n, ramp, dead) { // what has fallen and lies there
  var bk = L.back = P(), lf = L.leaf = P(), i;
  for (i = 0; i < 5; i++) bk.limb([[-19 + i * 8, 2 - hash(i, n) * 2, 1.2], [-9 + i * 8, 1 - hash(i, n + 3) * 3, 1]], dead, i % 2 + 1);
  bk.ink(true);
  for (i = 0; i < 7; i++) lf.leaf(-19 + i * 6 + hash(i, n) * 3, 2, (hash(i, n + 1) > 0.5 ? -0.25 : PI + 0.25) + (hash(i, n + 2) - 0.5) * 0.7, 6 + hash(i, 7) * 3, 1.6, i % 3 ? ramp : dead, i % 2);
  lf.ink(true);
}
var TANGLE = {
  T: function (L, n, s) { // honeysuckle, every trumpet with a light in its throat
    var st = L.stem = P(), lf = L.leaf = P(), b = L.bloom = P(), p = [], i;
    for (i = 0; i <= 14; i++) { var t = i / 14; p.push([-9 + 20 * t * t + s * 4 * t, 3 - 54 * Math.sin(t * 1.9), 1.8 - t * 0.6]); }
    st.limb(p, "wine", 0); st.limb(p.map(function (q, i) { return [q[0] + Math.sin(i * 1.1) * 3, q[1] + 2, 1]; }), "wine", 1); st.ink(true);
    [3, 6, 9].forEach(function (i) { lf.leaf(p[i][0], p[i][1], -0.5 + s * 0.1, 11, 3.6, "vine", 0); lf.leaf(p[i][0], p[i][1], PI + 0.5, 11, 3.6, "vine", 1); }); lf.ink(true);
    var e = p[13]; [[2.75, 13], [2.2, 15], [1.5, 16], [0.9, 15], [0.3, 13], [-0.4, 10]].forEach(function (q, i) { var a = q[0] - s * 0.12, c = Math.cos(a), d = Math.sin(a), w = P();
      w.limb([[e[0], e[1], 0.9], [e[0] + c * q[1] * 0.7, e[1] + d * q[1] * 0.7, 1.6], [e[0] + c * q[1], e[1] + d * q[1], 2.8]], "glow", i % 2 ? 0 : -1);
      w.dot(e[0] + c * q[1], e[1] + d * q[1], "glow", 5); w.line([[e[0] + c * q[1], e[1] + d * q[1]], [e[0] + c * (q[1] + 5), e[1] + d * (q[1] + 5)]], "glow", 4); w.ink(true); b.stamp(w); });
  },
  m: function (L, n, s) { shroom(L, [[-12, 17, 4], [-3, 31, 5.5], [6, 21, 4.6], [14, 12, 3.6], [-18, 8, 3]], s, "teal", 1, 1.5); },
  o: function (L, n, s) { shroom(L, [[-10, 9, 6.5], [9, 6, 5.5], [0, 15, 9], [18, 3, 4]], s, "rust", 0, 0.62); },
  r: function (L, n, s) { // spindle: pink fruits hanging open
    var st = L.stem = P(), b = L.bloom = P(), lf = L.leaf = P();
    [[-6, 38, -15], [2, 46, 3], [7, 34, 19]].forEach(function (f, i) { stem(st, f[0], 3, f[1], f[2] + s * 6, 1.3, "wine", 0);
      for (var j = 4; j <= 8; j += 1) { var q = stalk(f[0], 3, f[1], f[2] + s * 6, j / 8); if (j % 2) lf.leaf(q[0], q[1], i ? -0.4 : PI + 0.4, 9, 2.4, "vine", i % 2);
        else { b.line([[q[0], q[1]], [q[0] + s * 2, q[1] + 5]], "wine", 2); b.body(q[0] + s * 2, q[1] + 8, 3.6, 3, 0, "lilac", 0, function (u, v, k) { return v > 0.35 ? ["gold", 3] : k + 1; }); } } });
    st.ink(true); lf.ink(true); b.ink(true);
  },
  f: function (L, n, s) { // dogwood: opposite leaves, their veins bending along the edge, and white berries
    var st = L.stem = P(), lf = L.leaf = P(), b = L.bloom = P(), bk = L.back = P();
    (n ? [[-4, 30, -13], [4, 40, 9]] : [[-7, 32, -20], [0, 48, -3], [7, 36, 18]]).forEach(function (f, i) { stem(st, f[0], 3, f[1], f[2] + s * 6, 1.6, "wine", -1);
      for (var j = 3; j <= 8; j++) { var q = stalk(f[0], 3, f[1], f[2] + s * 6, j / 8), z = 12 - Math.abs(j - 5); if (j === 8) { lf.leaf(q[0], q[1], -1.5 + f[2] * 0.02, 10, 3, "vine", 0); continue; } if (j % 2 === 0) continue;
        (i ? lf : bk).leaf(q[0], q[1], -0.45 + s * 0.15, z, 3.8, "vine", 0); (i ? lf : bk).leaf(q[0], q[1], PI + 0.45 + s * 0.15, z, 3.8, "vine", 1); }
      if (i === 1) { var e = stalk(f[0], 3, f[1], f[2] + s * 6, 0.93); [[-4, -3], [0, -5], [4, -3], [2, 0], [-2, 0]].forEach(function (d) { b.body(e[0] + d[0], e[1] + d[1], 2.2, 2.2, 0, "pale", 0, function (u, v, k) { return k + 1; }); }); } });
    bk.ink(true); st.ink(true); lf.ink(true); b.ink(true);
  },
  w: function (L, n, s) {
    var st = L.stem = P(), lf = L.leaf = P(), b = L.bloom = P(); b.keep = true;
    [[-14, 14], [-6, 24], [3, 17], [11, 26], [18, 12]].forEach(function (f, i) { var h = f[1] + hash(i, n) * 5, q = stalk(f[0], 2, h, s * 4 + (hash(i, n + 3) - 0.5) * 9, 1), x = Math.round(q[0]), y = Math.round(q[1]);
      stem(st, f[0], 2, h, q[0] - f[0], 0.8, "vine", 0); lf.leaf(f[0], 1, i % 2 ? -0.6 : PI + 0.6, 8, 3, "vine", i % 2);
      if (n === 0) { b.body(x, y, 5, 4, -0.2, "pale", 0, function (u, v, k) { return u * u + v * v < 0.12 ? ["gold", 3] : Math.abs(Math.sin(Math.atan2(v, u) * 2.5)) < 0.2 ? 3 : 4; }); b.limb([[x, y + 3, 1.6], [x, y + 7, 0.8]], "pale", 1); } // bindweed
      else if (n === 1) { [-2.4, -1.57, -0.7, 0.4, 2.7].forEach(function (a, j) { b.leaf(x, y, a, 4.6, 1.7, "lilac", j > 2 ? 0 : 1); }); b.dot(x, y, "gold", 4); } // violets
      else for (var m = 0; m < 5; m++) b.body(x + Math.cos(m * 1.3) * 3, y + Math.sin(m * 1.3) * 2.4, 1.6, 1.6, 0, "sky", 0, function (u, v, k) { return k + 1; }); }); // sloes
    st.ink(true); lf.ink(true); b.ink(true);
  },
  g: function (L, n, s) { // red shoots, still bare
    var st = L.stem = P(), bk = L.back = P(), lf = L.leaf = P();
    [[-10, 32, -16], [-3, 46, -5], [3, 50, 6], [9, 34, 17], [1, 26, 22]].slice(n % 2, 5 - (n > 1 ? 1 : 0)).forEach(function (f, i) { var h = f[1] * (0.75 + 0.3 * hash(i, n)), p = i % 2 ? bk : st; stem(p, f[0] * 0.6, 3, h, f[2] + s * 7, 1.3, "wine", i % 2 - 1 + (i % 2 ? 1 : 0));
      for (var j = 3; j <= 8; j++) { var q = stalk(f[0] * 0.6, 3, h, f[2] + s * 7, j / 8), d = j % 2 ? 1 : -1; lf.leaf(q[0], q[1], -PI / 2 + d * 0.8, j > 6 ? 5 : 3.5, 1, j > 5 ? "vine" : "wine", 0); } });
    bk.ink(true); st.ink(true); lf.ink(true);
  },
  k: function (L, n, s) { // cut to the ground every winter, and up again every spring
    var st = L.stem = P(), b = L.bloom = P(), lf = L.leaf = P();
    st.limb([[-9, 4, 9], [-3, -5, 8], [6, 4, 9]], "bark", 0); st.ink(true);
    [[-10, -14, -4], [-3, -19, -1], [5, -16, 3], [11, -10, 5]].forEach(function (q) { var p = P(); p.limb([[q[0] - q[2] * 0.5, -3, 3.2], [q[0], q[1], 2.8]], "wine", 0); p.body(q[0], q[1], 3.2, 1.8, 0, "reed", 0, function (u, v) { return u * u + v * v < 0.15 ? 1 : v < 0 ? 4 : 3; }); p.ink(true); b.stamp(p); });
    [[-14, -4, 28, -9], [1, -8, 34, 4], [13, -3, 26, 12]].forEach(function (q) { stem(lf, q[0], q[1], q[2], q[3] + s * 5, 1, "wine", -1); var e = stalk(q[0], q[1], q[2], q[3] + s * 5, 1); lf.leaf(e[0], e[1], -1.2, 6, 1.7, "vine", 0); lf.leaf(e[0], e[1], -2, 6, 1.7, "vine", 1); }); lf.ink(true);
  },
  h: function (L, n, s) { bound(L, "wine", 13, 38, s, "pale"); },
  edge: function (L, n, s) { var tw = L.stem = P(), lf = L.leaf = P(), i;
    for (i = 0; i < 6; i++) tw.limb([[-13, 2 + i * 1.6, 1.5], [1 + hash(i, n) * 4, 1 + i * 2.4, 1.2], [5 + hash(i, n + 2) * 7, 3 + i * 4.6 - s * 2, 0.6]], "wine", i % 2 - (i < 2 ? 1 : 0)); tw.ink(true);
    for (i = 0; i < 6; i++) lf.leaf(-9 + i * 2.6, 1 + i * 0.8, 0.1 + i * 0.24 - s * 0.12, 8 + hash(i, n) * 4, 2.3, "vine", i % 2); lf.ink(true); },
  cover: function (L, n) { litter(L, n, "vine", "wine"); }
};
var MEADOW = {
  T: function (L, n, s) { // a flag with a lamp in it
    tufts(L, [[-6, 38, -15], [5, 44, 9], [-2, 30, -5], [9, 30, 17], [-10, 22, -12]], s, "grass", 2.6, 0.2);
    var st = L.stem = P(), b = L.bloom = P(), g = P(); stem(st, 0, 3, 52, 2 + s * 5, 1.5, "grass", 0); st.ink(true); iris(b, 2 + s * 5, -50, 1.45, "gold"); g.body(2 + s * 5, -47, 3, 4, 0, "gold", 0, function () { return 5; }); b.ink(true); b.stamp(g);
  },
  m: function (L, n, s) { // clocks of seeds, each seed alight
    var st = L.stem = P(), b = L.bloom = P(); b.keep = true;
    [[-13, 22, 7], [1, 40, 10], [13, 27, 7.5]].forEach(function (f, i) { stem(st, f[0], 3, f[1], (i - 1) * 4 + s * 6, 0.9, "grass", 0); var e = stalk(f[0], 3, f[1], (i - 1) * 4 + s * 6, 1);
      for (var k = 0; k < f[2] * 5; k++) { var a = k * 2.4, r = f[2] * Math.sqrt(k / f[2] / 5), x = e[0] + Math.cos(a) * r, y = e[1] + Math.sin(a) * r; if (k % 3 === 0) b.line([[e[0], e[1]], [x, y]], "teal", 1); b.dot(x, y, "teal", r > f[2] * 0.75 ? 5 : 4); } b.body(e[0], e[1], 1.8, 1.8, 0, "teal", 0, function () { return 2; }); });
    st.ink(true);
  },
  o: function (L, n, s) { shroom(L, [[-12, 8, 6], [10, 11, 6.5], [-1, 17, 9], [20, 4, 4]], s, "root", 0, 0.8); },
  r: function (L, n, s) { // a marsh orchid
    var st = L.stem = P(), b = L.bloom = P(), lf = L.leaf = P(), i; stem(st, 0, 3, 44, s * 6, 1.4, "grass", 0); st.ink(true);
    for (i = 0; i < 22; i++) { var t = i / 21, q = stalk(0, 3, 44, s * 6, 0.5 + t * 0.5), w = 7 * (1 - t * 0.75), a = i * 2.2; b.body(q[0] + Math.cos(a) * w, q[1] + Math.sin(a) * 1.5, 2.6, 2.2, 0, "lilac", 0, function (u, v, k) { return k + (Math.sin(a) > 0 ? 1 : 0); }); } b.ink(true);
    [[-1, 24, -13], [2, 27, 13], [-3, 16, -18], [3, 15, 19]].forEach(function (q, i) { lf.blade(q[0], 3, q[1], q[2] + s * 2, 3, "grass", i % 2, 0.5); }); lf.ink(true);
  },
  f: function (L, n, s) { // flags, in leaf and in flower
    tufts(L, [[-9, 40, -17], [-3, 50, -6], [3, 46, 6], [8, 38, 16], [-12, 26, -22], [12, 24, 24], [0, 34, 2]].slice(n), s, "grass", 3, 0.25);
    if (n) { var st = L.stem = P(), b = L.bloom = P(); stem(st, 2, 3, 47, 7 + s * 6, 1.3, "grass", 0); st.ink(true); iris(b, 9 + s * 6, -44, 1.1, "gold"); b.leaf(6 + s * 5, -32, -1.2, 10, 1.8, "gold", 1); b.ink(true); }
  },
  w: function (L, n, s) { var st = L.stem = P(), b = L.bloom = P(); b.keep = true;
    [[-15, 16], [-7, 27], [1, 19], [9, 30], [16, 17]].forEach(function (f, i) { var h = f[1] + hash(i, n) * 6, q = stalk(f[0], 2, h, s * 5 + (hash(i, n + 3) - 0.5) * 9, 1), x = Math.round(q[0]), y = Math.round(q[1]); stem(st, f[0], 2, h, q[0] - f[0], 0.8, "grass", 0);
      if (n === 0) b.body(x, y, 4, 3, 0, "gold", 0, function (u, v) { return v < -0.3 ? 2 : u * u + v * v < 0.2 ? 5 : 4; }); // buttercups
      else if (n === 1) for (var k = 0; k < 4; k++) b.leaf(x, y, k * PI / 2 + 0.78, 4.6, 1.9, "lilac", -1); // cuckooflower
      else { for (k = 0; k < 9; k++) b.line([[x, y], [x + Math.cos(k * 0.7) * 5, y + Math.sin(k * 0.7) * 3.6]], "pale", k > 1 && k < 5 ? 3 : 5); b.body(x, y, 2, 1.6, 0, "gold", 0, function () { return 3; }); } }); // moon daisies
    tufts(L, [[-12, 14, -7], [-2, 17, 5], [6, 13, -4], [14, 15, 8]], s, "grass", 1.2, 0.4); st.ink(true); b.ink(true);
  },
  g: function (L, n, s) { var i, list = []; for (i = 0; i < 9 - n; i++) list.push([-12 + i * 3.2, 22 + hash(i, n) * 26, -14 + i * 3.6 + (hash(i, n + 2) - 0.5) * 8]); tufts(L, list, s, "grass", 1.3, 0.35);
    var st = L.stem = P(); [[-5, 44, -8], [3, 54, 5], [9, 40, 13]].slice(0, 3 - (n === 1 ? 1 : 0)).forEach(function (f, j) { stem(st, f[0], 3, f[1], f[2] + s * 9, 0.7, "straws", 0); for (var k = 0; k < 8; k++) { var q = stalk(f[0], 3, f[1], f[2] + s * 9, 1 - k * 0.035); st.leaf(q[0], q[1], (k % 2 ? -0.9 : PI + 0.9) + s * 0.2, 5, 1.1, "straws", k % 2 - 1); } }); st.ink(true); },
  k: function (L, n, s) { // an old tussock
    var b = L.stem = P(), i, list = []; b.body(0, 1, 15, 13, 0, "straws", 0, function (u, v, k) { return Math.max(0, k - (Math.sin(u * 22 + v * 3) > 0.2 ? 1 : 0)); }); b.ink(true);
    for (i = 0; i < 13; i++) list.push([-11 + i * 1.8, 22 + hash(i, 4) * 12, -26 + i * 4.3]); tufts(L, list, s, "grass", 1.3, 0.9); },
  h: function (L, n, s) { bound(L, "straws", 17, 40, s, "grass", function (p, x, y, u, i) { for (var k = 0; k < 4; k++) p.leaf(x, y + k * 2.5, (k % 2 ? -0.8 : PI + 0.8), 5, 1.2, "straws", -1); }); },
  edge: function (L, n, s) { var lf = L.leaf = P(), bk = L.back = P(), i; for (i = 0; i < 12; i++) { var t = i / 11, p = i % 3 ? lf : bk, x = -14 + t * 14, q = []; for (var j = 0; j <= 8; j++) { var a = j / 8, far = (6 + t * 8 + hash(i, n) * 5); q.push([x + far * Math.sin(a * 1.6), 1 - 5 * Math.sin(a * 2.6) * (1 - t) + (10 + hash(i, n + 2) * 13) * a * a * (0.4 + t * 0.6) - s * 4 * a, 1.5 * (1 - a) + 0.4]); } p.limb(q, "grass", (i % 3 ? 0 : 1) - (t < 0.5 ? 1 : 0)); } bk.ink(true); lf.ink(true); },
  cover: function (L, n, s) { var i, list = []; for (i = 0; i < 15; i++) list.push([-20 + i * 2.8, 8 + hash(i, n) * 9, (hash(i, n + 1) - 0.5) * 12]); tufts(L, list, s, "grass", 1.1, 0.3); }
};
var RUSHES = {
  T: function (L, n, s) { // a cattail that burns like a candle
    tufts(L, [[-7, 34, -14], [6, 40, 12], [10, 22, 18], [-11, 18, -15]], s, "rush", 2.2, 0.3);
    var st = L.stem = P(), b = L.bloom = P(); stem(st, 0, 3, 36, s * 3, 1.6, "rush", 0); st.ink(true); cattail(b, s * 3, -31, 22, 4.6, s * 2, "glow"); for (var i = 0; i < 9; i++) b.dot(-3 + (i * 5) % 7 + s * 3, -34 - i * 2, "glow", 5); b.ink(true);
  },
  m: function (L, n, s) { // stonewort, alight at every joint
    var st = L.stem = P(), b = L.bloom = P(); b.keep = true;
    [[-10, 26, -9], [0, 42, 2], [9, 31, 12]].forEach(function (f) { stem(st, f[0], 3, f[1], f[2] + s * 7, 1, "teal", 1); for (var j = 2; j <= 7; j++) { var q = stalk(f[0], 3, f[1], f[2] + s * 7, j / 7), w = 8 - j * 0.7;
      [-1, -0.5, 0.5, 1].forEach(function (d) { var x = q[0] + d * w, y = q[1] - 4 + Math.abs(d) * 2; st.line([[q[0], q[1]], [x, y]], "teal", 2); b.dot(x, y, "teal", 5); }); b.body(q[0], q[1], 1.6, 1.4, 0, "teal", 0, function () { return 4; }); } }); st.ink(true);
  },
  o: function (L, n, s) { shroom(L, [[-11, 10, 5], [-4, 17, 6], [5, 12, 5.4], [13, 7, 4], [-18, 5, 3.4]], s, "velvet", 0, 0.9); },
  r: function (L, n, s) { // flowering rush
    var st = L.stem = P(), b = L.bloom = P(); tufts(L, [[-5, 34, -8], [5, 38, 8], [9, 24, 15]], s, "rush", 1.4, 0.2); stem(st, 0, 3, 44, 2 + s * 6, 1.2, "rush", 0);
    var e = stalk(0, 3, 44, 2 + s * 6, 1); for (var i = 0; i < 8; i++) { var a = -PI + 0.15 + i * 0.41, x = e[0] + Math.cos(a) * 13, y = e[1] + Math.sin(a) * 11; st.line([e, [x, y]], "rush", 2); [0, 2.1, 4.2].forEach(function (c) { b.leaf(x, y, c, 4, 1.6, "lilac", -1); }); b.dot(x, y, "wine", 3); } st.ink(true); b.ink(true);
  },
  f: function (L, n, s) { if (n) return tufts(L, [[-10, 36, -26], [-5, 48, -11], [0, 54, 3], [5, 44, 15], [10, 34, 27], [2, 30, -8]], s, "rush", 2, 0.5);
    var st = L.stem = P(), lf = L.leaf = P(); [[-9, 24, -13], [-1, 40, -3], [7, 31, 12], [2, 18, 20]].forEach(function (f, i) { stem(st, f[0], 3, f[1], f[2] + s * 5, 1.3, "rush", 0); var e = stalk(f[0], 3, f[1], f[2] + s * 5, 1), a = -PI / 2 + f[2] * 0.03 + s * 0.2; // arrowhead
      lf.leaf(e[0], e[1], a, 14, 4.4, "rush", 0); lf.leaf(e[0], e[1], a + 2.6, 10, 2.2, "rush", 1); lf.leaf(e[0], e[1], a - 2.6, 10, 2.2, "rush", 0); }); st.ink(true); lf.ink(true); },
  w: function (L, n, s) { var st = L.stem = P(), b = L.bloom = P(), lf = L.leaf = P(); b.keep = true;
    [[-13, 17], [-5, 28], [4, 21], [12, 29]].forEach(function (f, i) { var h = f[1] + hash(i, n) * 5, q = stalk(f[0], 2, h, s * 5 + (hash(i, n + 3) - 0.5) * 8, 1), x = Math.round(q[0]), y = Math.round(q[1]); stem(st, f[0], 2, h, q[0] - f[0], 0.9, "rush", 0); lf.leaf(f[0], 1, i % 2 ? -0.7 : PI + 0.7, 9, 2.2, "rush", i % 2);
      if (n === 0) { [-PI / 2, 0.52, 2.6].forEach(function (a) { b.leaf(x, y, a, 5.4, 2.6, "pale", -1); }); b.dot(x, y, "lilac", 1); b.dot(x + 1, y, "lilac", 1); }
      else if (n === 1) [[-3, 0], [2, -2], [3, 3], [-1, 4]].forEach(function (d) { b.body(x + d[0], y + d[1], 2, 1.8, 0, "sky", 0, function (u, v) { return u * u + v * v < 0.15 ? ["gold", 4] : 3; }); });
      else for (var k = 0; k < 5; k++) { b.leaf(x, y + k * 3 - 6, k % 2 ? -0.5 : PI + 0.5, 4.5, 1.6, "pale", k > 3 ? 0 : -1); } }); st.ink(true); lf.ink(true); b.ink(true); },
  g: function (L, n, s) { tufts(L, [[-9, 30, -10], [-4, 46, -5], [1, 56, 3], [6, 42, 9], [10, 28, 14]].slice(n % 2, 5 - (n > 1 ? 1 : 0)), s, "rush", 1.8, 0.15); if (n !== 1) { var b = L.bloom = P(); stem(b, -2, 3, 34, -4 + s * 5, 1.1, "rush", 0); cattail(b, -6 + s * 5, -28, 13, 2.7, s * 2); b.ink(true); } },
  k: function (L, n, s) { // chewed off, every one almost level
    var st = L.stem = P(), lf = L.leaf = P(); [[-12, 12, 4], [-3, 23, 4.6], [6, 16, 4.4], [14, 9, 3.6]].forEach(function (q, i) { var p = P(), x, y; for (y = -q[1]; y < 5; y++) for (x = -q[2]; x <= q[2]; x++) { if (y < -q[1] + (x + q[2]) * 0.22) continue; var u = x / q[2]; p.set(q[0] + x, y, y < -q[1] + (x + q[2]) * 0.22 + 2 ? "reed" : i % 2 ? "rush" : "reed", y < -q[1] + (x + q[2]) * 0.22 + 2 ? 4 - (x & 1) : (y + 40) % 13 === 0 ? 1 : u < -0.6 ? 2 : u < 0.1 ? 3 : u < 0.6 ? 2 : 1); } p.ink(true); st.stamp(p); });
    for (var i = 0; i < 6; i++) lf.leaf(-18 + i * 7, 3, -0.5 - hash(i, 2) * 2, 7, 1.2, "reed", 1); lf.ink(true); },
  h: function (L) { // a scrap of the nest, fallen
    var st = L.stem = P(), b = L.bloom = P(); st.body(0, -9, 21, 15, 0.1, "paper", 0.15, function (u, v, k) { if (v > 0.75) return null; var r = Math.sqrt(u * u + (v + 0.6) * (v + 0.6)); return clamp(k + (Math.sin(r * 22 + Math.sin(u * 7)) > 0.3 ? 1 : -1), 0, 5); }); st.ink(true);
    for (var y = 0; y < 3; y++) for (var x = 0; x < 4 - (y & 1); x++) b.body(-9 + x * 6 + (y & 1) * 3, -12 + y * 5, 2.4, 2.4, 0, "velvet", 0, function (u, v) { return v < 0 ? 0 : 1; }); b.ink(true); },
  edge: function (L, n, s) { var lf = L.leaf = P(), bk = L.back = P(); for (var i = 0; i < 8; i++) { var p = i % 3 ? lf : bk, t = i / 7, k = 8 + hash(i, n) * 9; p.limb([[-14 + t * 9, 1 + t * 3, 1.7], [-1 + t * 3, -1 + t * 5, 1.7], [k * 0.7, 4 + t * 9 - s * 2, 1.2], [k + 2, 12 + t * 14 - s * 5, 0.5]], i % 4 === 0 ? "reed" : "rush", i % 3 ? 0 : 1); } bk.ink(true); lf.ink(true); },
  cover: function (L, n) { litter(L, n, "rush", "reed"); }
};
var ORDER = [["T", 1], ["m", 1], ["o", 1], ["r", 1], ["f", 2], ["w", 3], ["g", 3], ["k", 1], ["h", 1], ["edge", 2], ["cover", 2]], frames = [];
[TANGLE, MEADOW, RUSHES].forEach(function (kit) { ORDER.forEach(function (k) { for (var n = 0; n < k[1]; n++) for (var i = 0; i < 4; i++) frames.push([kit[k[0]], n, i / 3]); }); });
draw(frames, function (f) { var L = {}; f[0](L, f[1], f[2]); return L; });

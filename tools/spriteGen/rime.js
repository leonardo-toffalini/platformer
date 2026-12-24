// Rime: a lantern moth who went to sleep in the hollow tree, while its resin ran down on her for four summers. Seen from in front, her
// head turned right; her feet at the origin, the middle of her 34 above it (hanging, the ceiling is 98 above it). KIND: how much
// resin is left on her, 1 a collar on her shoulders, 2 drops on her wings too, 3 a crown as well; a break takes one off. Every picture
// is one drawing on one canvas: her wings bend from root to tip, one body runs from tail to brow, and one outline goes round all of it.
R.wing = ["#2a0f1a", "#6a2018", "#ae4119", "#e2741f", "#fba838", "#ffd878"];
R.resin = ["#6e2a08", "#b85a0c", "#ef9a18", "#ffcb3c", "#fff09a", "#ffffff"];
var CY = -34;
var FORE = smooth([[0, 4, 1], [34, -34], [84, -62], [132, -76, 1], [130, -46], [116, -18], [96, 4], [58, 14], [18, 16]]), HIND = smooth([[0, 0, 1], [40, -8], [80, 6], [90, 30], [74, 52], [62, 60], [56, 88, 1], [42, 66], [18, 42]]), SEEN = {};
function spot(x, y, cx, cy, r, lit) { // an eye on her wing; lit, it burns
  var d = hyp(x - cx, y - cy) / r; if (d > 1) return null;
  if (!lit && hyp(x - cx + r * 0.2, y - cy + r * 0.22) < r * 0.17) return ["cream", 5];
  return d > 0.84 ? ["ink", 0] : d > 0.66 ? ["cream", lit ? 5 : 4] : d > 0.42 ? ["teal", lit || x - cx + y - cy < 0 ? 4 : 3] : lit ? ["teal", d < 0.24 ? 5 : 1] : ["ink", 0];
}
function pattern(name, x, y, lit) {
  var id = name + lit + Math.round(x * 2) + "," + Math.round(y * 2), k = SEEN[id];
  return k || (SEEN[id] = (name === "f" ? fore : hind)(x, y, lit));
}
function root(x, y) { // her fur runs out over the wing in strands, so that nothing shows where one ends
  var d = hyp(x, y), an = Math.atan2(y, x), l = 26 + 20 * hash(Math.floor(an * 13), 9);
  return d < l * 0.55 ? ["cream", 2] : d < l * 0.8 ? ["fur", 4] : d < l ? ["fur", 3] : null;
}
function fore(x, y, lit) {
  var f = root(x, y); if (f) return f;
  var o = rim(FORE, x, y, 23, 46), t = hyp(x, y) / 140, an = Math.atan2(y, x), s = spot(x, y, 80, -28, 19, lit); if (s) return s;
  if (o < 6) return ["wing", 1]; if (o < 13 + 2.5 * Math.sin(an * 40)) return ["cream", o < 9 ? 3 : 4]; if (o < 16) return ["wing", 0];
  if (rim(FORE, x, y, 0, 24) < 4.5) return ["cream", 3];
  if (hyp(x - 80, y + 28) < 23) return ["wing", 5];
  if (Math.abs(t - 0.29 - 0.02 * Math.sin(an * 16)) < 0.028) return ["wing", 1];
  return ["wing", (t < 0.27 ? 2 : t < 0.55 ? 3 : 4) - (t > 0.16 && Math.abs((an * 7.2 + 20) % 1 - 0.5) < 0.07 ? 1 : 0)];
}
function hind(x, y, lit) {
  var f = root(x, y); if (f) return f;
  var o = rim(HIND, x, y, 14, 66), t = hyp(x, y) / 90, an = Math.atan2(y, x), s = spot(x, y, 56, 24, 12, lit); if (s) return s;
  if (o < 4) return ["wing", 1]; if (o < 8.5) return ["cream", 4]; if (o < 10.5) return ["wing", 0];
  return ["wing", (t < 0.35 ? 2 : t < 0.7 ? 3 : 4) - (Math.abs((an * 5 + 20) % 1 - 0.5) < 0.07 ? 1 : 0)];
}
function drip(p, x, y, l, w) { p.tube([[x, y, w * 0.7], [x, y + l * 0.45, w * 0.55], [x, y + l * 0.8, w], [x, y + l, w * 0.6]], "resin", function (t, v, k) { return v > 0.35 && t > 0.5 ? 5 : t > 0.6 ? clamp(k + 1, 2, 4) : k; }); }
function beads(p, list, r) { list.forEach(function (q, i) { var m = r * (0.8 + 0.5 * hash(i, 3)); p.body(q[0], q[1], m, m * 0.85, 0, "resin", 0, function (u, v, k) { return hyp(u + 0.35, v + 0.4) < 0.28 ? 5 : clamp(k + 1, 1, 4); }); }); }
// puts a part on her with no line round it: what lies next to it is in its shade
function lay(M, p, shade) {
  var i, x, y, y0 = Math.max(1, p.y0 - 1), y1 = Math.min(H - 5, p.y1 + 4), low = [];
  if (shade) for (y = y0; y <= y1; y++) for (x = 3; x < W - 3; x++) { i = y * W + x;
    if (!M.r[i] || p.r[i]) continue;
    if (p.r[i - 1] || p.r[i - W] || p.r[i + 1] || p.r[i + W]) low.push(i, shade + 1); else if (p.r[i - 3 * W - 2] || p.r[i - W - 1]) low.push(i, shade); }
  for (i = 0; i < low.length; i += 2) M.s[low[i]] = Math.max(0, M.s[low[i]] - low[i + 1]);
  for (i = Math.max(0, p.y0) * W; i < (p.y1 + 1) * W; i++) if (p.r[i]) { M.r[i] = p.r[i]; M.s[i] = p.s[i]; }
  M.y0 = Math.min(M.y0, p.y0); M.y1 = Math.max(M.y1, p.y1);
}
// a wing that bends: the further out, the more it is turned, up to curl at its tip
function bent(x, y, curl) { var a = curl * (x * x + y * y) / 19600, c = Math.cos(a), s = Math.sin(a); return [x * c - y * s, x * s + y * c]; }
function membrane(p, poly, m, curl, name, lit, dim) {
  var w = poly.map(function (q) { var b = bent(q[0], q[1], curl); return on(m, b[0], b[1]); }), xs = w.map(function (q) { return q[0]; }), ys = w.map(function (q) { return q[1]; }), det = m[0] * m[3] - m[1] * m[2];
  if (Math.abs(det) < 0.004) return;
  for (var y = Math.floor(Math.min.apply(null, ys)); y <= Math.max.apply(null, ys) + 1; y++) for (var x = Math.floor(Math.min.apply(null, xs)); x <= Math.max.apply(null, xs) + 1; x++) {
    if (!within(w, x, y)) continue;
    var X = x - m[4], Y = y - m[5], b = bent((m[3] * X - m[1] * Y) / det, (-m[2] * X + m[0] * Y) / det, 0), a = -curl * (b[0] * b[0] + b[1] * b[1]) / 19600, c = Math.cos(a), s = Math.sin(a), k = pattern(name, b[0] * c - b[1] * s, b[0] * s + b[1] * c, lit);
    p.set(x, y, k[0], k[1] - dim);
  }
}
function face(M, o, x, y, a) {
  var q, lit = o.eye, j; q = sized(1.24, a, x, y); q.keep = true;
  tufts(q, 0, -2, 10, 9, 195, 345, 9, 4, "cream", -1, 4);
  [[-5, 1, 5.4, 6.4], [9, 1, 4.6, 6.2]].forEach(function (e) {
    if (lit <= 0.15) { q.line([[e[0] - 4, 2], [e[0], 4], [e[0] + 4, 2]], "wing", 0); return; }
    q.body(e[0], e[1], e[2], e[3] * Math.min(1, 0.4 + lit * 0.6), 0, "ink", 0, function (u, v) { return lit > 1.05 ? (u * u + v * v < 0.62 ? ["teal", hyp(u + 0.2, v + 0.2) < 0.35 ? 5 : 3] : 0) : v > 0.66 ? ["teal", 3] : 0; });
    if (lit <= 1.05) q.body(e[0] - 1.5, e[1] - 1, 1.6, 1.6, 0, "cream", 0, function () { return 5; });
  });
  if (lit > 0.15) { q.limb([[-13, -8, 1.6], [-5, -5, 2], [1, -1, 1.2]], "cream", -1); q.limb([[15, -8, 1.6], [9, -5, 2], [4, -1, 1.2]], "cream", -1); q.line([[-12, -6], [-4, -3], [1, 1]], "wing", 0); q.line([[15, -6], [9, -3], [4, 1]], "wing", 0); }
  j = o.jaw; if (j > 0.25) q.body(3, 9 + j, 2 + j * 1.4, 1.2 + j * 2.4, 0, "ink", 0, function (u, v) { return v > 0.3 ? ["wing", 2] : 0; }); else q.limb([[2.5, 8, 1], [2.5, 10, 0.8]], "wing", 0);
  lay(M, q, 0);
}
function feelers(M, o, x, y, a) { // up .. laid back .. hanging, and they curve on after her head
  var q = sized(1.24, a, x, y);
  [[-1, -128], [1, -52]].forEach(function (e) {
    var pts = [], i, an = (e[1] + e[0] * o.ant * 90) * D, sag = e[0] * (6 + 10 * o.lag);
    for (i = 0; i <= 8; i++) { var t = i / 8; pts.push([e[0] * 5 + Math.cos(an) * 48 * t + sag * Math.sin(t * 2.4), -8 + Math.sin(an) * 44 * t + 8 * o.lag * t * t]); }
    for (i = 1; i < 8; i++) { var l = 13 * Math.sin(i / 8 * PI * 0.85 + 0.35), nx = -Math.sin(an), ny = Math.cos(an); [-1, 1].forEach(function (s) { q.limb([[pts[i][0], pts[i][1], 1.2], [pts[i][0] + (nx * s * 0.75 + Math.cos(an) * 0.45) * l, pts[i][1] + (ny * s * 0.75 + Math.sin(an) * 0.45) * l, 0.7]], "cream", 0); }); }
    q.limb(pts.map(function (z) { return [z[0], z[1], 1.2]; }), "cream", -2);
  });
  lay(M, q, 1);
}
// bend: how her body lies, 0 upright .. 1.5 along the floor, her head to the right; r and l: her wings, { a: how far
// turned down, x and y: how much of them is seen }; lag: how far their tips are behind; shut: they are in front of her
var KEPT = [];
function pose(o) {
  var rot = o.rot, C = Math.cos(rot), S = Math.sin(rot), mid = CY + o.y, wide = 0.35 + 0.65 * o.yaw, c = Math.cos(o.bend), s = Math.sin(o.bend), hooks = [], q, k, M = new Part();
  function to(x, y) { return [x * C - y * S, mid + x * S + y * C]; } // from the middle of her
  function along(x, y) { return to(x * c - y * s, x * s + y * c); } // the same, turned as her body lies
  var hx = o.head[0] * (0.2 + 0.8 * o.yaw), hy = o.head[1], HD = to(hx, hy);
  function wings() {
    [[1, o.r], [-1, o.l]].forEach(function (w) {
      var side = w[0], g = w[1], at = to(side * 6 * wide * c + 5 * s, -4), z = o.big, kx = g.x * wide * z, dim = !o.shut && o.dim && side > 0 ? 1 : 0, lit = o.lit > 0.5 ? 1 : 0;
      var mh = put(side, g.a + (o.shut ? -0.1 : 0) + o.lag * 0.35, kx * (o.shut ? 0.8 : 1), g.y * z * (o.shut ? 0.55 : 1), at[0], at[1] + 6 * g.y, rot), mf = put(side, g.a, kx, g.y * z, at[0], at[1], rot), p = new Part();
      if (!o.shut || g.a < 1.35) membrane(p, HIND, mh, o.lag * 1.5, "h", lit, dim); q = new Part(); membrane(q, FORE, mf, o.lag, "f", lit, dim); lay(p, q, 1); lay(M, p, 1);
      function hook(m, x, y, curl, l) { var b = bent(x, y, curl); hooks.push([on(m, b[0], b[1]), l]); }
      if (o.shut) { hook(mf, 112, -14, o.lag, 13); hook(mf, 72, 12, o.lag, 17); }
      else { hook(mf, 122, -30, o.lag, 11); hook(mf, 98, 2, o.lag, 17); hook(mh, 82, 40, o.lag * 1.5, 14); hook(mh, 57, 84, o.lag * 1.5, 11); }
    });
  }
  function legs() {
    q = new Part();
    function leg(x, y, kx, ky, fx, fy, fixed) { var a = to(x, y), b = fixed ? [kx, ky] : to(kx, ky), f = fixed ? [fx, fy] : to(fx, fy); q.limb([[a[0], a[1], 3.6], [b[0], b[1], 2.2], [f[0], f[1], 1.2]], "bark", -1, true); q.limb([[f[0], f[1], 1.2], [f[0] + 4, f[1], 0.8]], "bark", -1, true); }
    if (o.legs === "stand") { leg(-8, 10, -21, -16, -17, 0, true); leg(8, 10, 22, -16, 20, 0, true); leg(12, 6, 32, -20, 34, 0, true); }
    else if (o.legs === "hang") { leg(-6, -8, -13, -84, -7, -97, true); leg(6, -8, 13, -84, 7, -97, true); }
    else if (o.legs === "reach") { leg(8, 10, 24, 18, 36, 14); leg(4, 12, 18, 26, 30, 26); }
    else { leg(-8, 12, -17, 22, -12, 33); leg(8, 12, 17, 22, 12, 33); }
    lay(M, q, 1);
  }
  function trunk() { // tail to brow in one piece
    var t = o.tail, h = o.shortTail, f = o.fat, pts = [[-8 + t * 20, 64 * h, 2], [-5 + t * 10, 50 * h, 9], [-2 + t * 3, 30 * h, 13 * f], [0, 10, 14 * f]].map(function (p) { var a = along(p[0], p[1]); return [a[0], a[1], p[2]]; }), i, a = to(0, 0), n = to(hx * 0.55, hy * 0.55), waist = 0;
    for (i = 1; i < 4; i++) waist += hyp(pts[i][0] - pts[i - 1][0], pts[i][1] - pts[i - 1][1]);
    pts.push([a[0], a[1], 17 * f], [n[0], n[1], 13.5], [HD[0], HD[1], 16]);
    var neck = waist + hyp(a[0] - pts[3][0], a[1] - pts[3][1]) + hyp(n[0] - a[0], n[1] - a[1]);
    q = new Part(); if (!o.shut) for (i = 0; i < 22; i++) { var A = i / 22 * 2 * PI, l = 19 * f + 8 * hash(i, 2), e = to(Math.cos(A) * l * (0.4 + 0.6 * wide), Math.sin(A) * l * 0.95 + 2), b = to(Math.cos(A) * 9, Math.sin(A) * 9); q.limb([[b[0], b[1], 4], [e[0], e[1], 0.7]], "cream", Math.sin(A) > 0.2 ? 1 : 0, true); }
    q.tube(pts, "cream", function (T, v, K, L) {
      if (L < waist - 4 + 9 * hash(Math.floor(v * 7), 5)) return (L * h + 60) % 11 < 4 ? ["cream", clamp(K + 1, 1, 5)] : ["wing", K + 1];
      if (Math.abs(L - neck - 2) < 2.5) return K - 1;
      return L > neck ? K + 1 : hash(Math.round(L / 3), Math.round(v * 5)) > 0.72 ? K + 1 : K;
    });
    lay(M, q, 1);
  }
  k = KEPT[HERE];
  if (!k) {
    if (o.shut) { legs(); trunk(); wings(); q = new Part(); // folded, her fur lies over their roots
      for (k = 0; k < 13; k++) { var u = (k - 6) / 6, e = to(u * 17, 15 - 7 * u * u + 6 * hash(k, 3)), b = to(u * 9, -6); q.limb([[b[0], b[1], 6], [e[0], e[1], 0.7]], "cream", Math.abs(u) > 0.6 ? 1 : 0, true); }
      var n = to(hx * 0.5, hy * 0.5); q.limb([[n[0], n[1] + 4, 13], [HD[0], HD[1], 16]], "cream", 0, true); lay(M, q, 1); }
    else { wings(); legs(); trunk(); }
    feelers(M, o, HD[0], HD[1], rot + o.tilt); face(M, o, HD[0], HD[1], rot + o.tilt);
    k = KEPT[HERE] = { r: M.r, s: M.s, y0: M.y0, y1: M.y1, hooks: hooks };
  }
  M = new Part(); M.r = k.r.slice(); M.s = new Int8Array(k.s); M.y0 = k.y0; M.y1 = k.y1;
  if (KIND > 1) { q = new Part(); k.hooks.forEach(function (h) { drip(q, h[0][0], h[0][1] - 2, h[1], 3); }); lay(M, q, 1); } // straight down, whichever way she flies
  if (KIND > 0) { q = new Part(); beads(q, [[-17, 2], [-11, 7], [-4, 10], [4, 10], [11, 7], [17, 2]].map(function (b) { return to(b[0] * wide + (o.bend > 0.5 ? 3 : 0), b[1] - (o.bend > 0.5 ? 2 : 0)); }), 3.8); var gem = to(0, 11); drip(q, gem[0], gem[1], 12, 4.4); lay(M, q, 1); }
  if (KIND > 2) { q = sized(1.24, rot + o.tilt, HD[0], HD[1]); [[-7, -12, -26, 9], [-2, -13, -9, 14], [4, -13, 8, 19], [9, -11, 25, 10]].forEach(function (c) { // her crown
      var A = (c[2] - 90) * D; q.tube([[c[0], c[1], 2.4], [c[0] + Math.cos(A) * c[3] * 0.6, c[1] + Math.sin(A) * c[3] * 0.6, 2.1], [c[0] + Math.cos(A) * c[3], c[1] + Math.sin(A) * c[3], 0.7]], "resin", function (t, v, k) { return Math.abs(v + 0.2) < 0.22 ? 5 : clamp(k + 1, 1, 4); }); });
    beads(q, [[-8, -11], [-3, -13], [3, -13], [9, -11]], 2.3); lay(M, q, 1); }
  M.keep = true; M.ink();
  if (o.low) { M.cut(2); M.out = M.out.filter(function (d) { return d[0] < (OY + 2) * W; }); }
  return { moth: M };
}
function two(a, x, y) { return { r: { a: a, x: x, y: y }, l: { a: a, x: x, y: y } }; }
function mk(w, more) { var o = {}, k; for (k in w) o[k] = w[k]; for (k in more) o[k] = more[k]; return o; }
DEF = { head: [5, -24], yaw: 1, fat: 1, tail: 0, eye: 1, ant: 0, jaw: 0, y: 0, rot: 0, bend: 0, tilt: 0.04, lag: 0, lit: 0, big: 1, shortTail: 1, legs: "tuck" };
var frames = [], ASLEEP = { shut: true, big: 0.82, y: -13, head: [0, -17], tilt: 0, ant: 1.35, eye: 0, legs: "hang", shortTail: 0.7 };
function add() { for (var i = 0; i < arguments.length; i++) frames.push(arguments[i]); }
add(mk(two(1.72, 0.95, 0.5), ASLEEP), mk(two(1.69, 0.95, 0.54), ASLEEP)); // hang: folded like a dead leaf
add(mk(two(1.68, 0.95, 0.56), mk(ASLEEP, { eye: 0.4, ant: 1.1 })), mk(two(1.6, 0.95, 0.64), mk(ASLEEP, { eye: 0.7, ant: 0.7 })), mk(two(1.42, 0.95, 0.74), mk(ASLEEP, { eye: 1.1, ant: 0.3, lit: 1 })), mk(two(1.1, 0.95, 0.8), mk(ASLEEP, { eye: 1.2, ant: 0, lit: 1, jaw: 0.6 }))); // stir: the eyes open
function flap(rot, more) { [-0.5, -0.24, 0.12, 0.36, 0.2, -0.2].forEach(function (a, i) { add(mk(two(a, [0.94, 1, 1, 0.93, 0.8, 0.84][i], [0.94, 1, 1, 0.94, 0.86, 0.88][i]),
  mk({ rot: rot, y: [3, 1, -3, -5, -2, 2][i], lag: [0.24, -0.12, -0.36, -0.2, 0.26, 0.4][i], head: [5 + rot * 14, -24 + [1, 1.5, 0, -1, -1.5, 0][i]], tail: [0.3, 0.5, 0.1, -0.3, -0.4, 0][i] - rot * 3, ant: [0.1, 0.05, 0, 0.08, 0.15, 0.12][i], fat: [0.97, 0.98, 1.03, 1.05, 1.02, 0.98][i] }, more || {}))); }); }
flap(0);
add(mk(two(0.1, 0.9, 0.9), { y: 5, bend: 0.15, eye: 1.1 }), mk(two(-0.42, 0.95, 0.96), { rot: -0.14, y: -1, eye: 1.2, jaw: 0.4, legs: "reach" }), mk(two(-0.62, 0.95, 0.94), { rot: -0.2, y: -3, eye: 1.3, jaw: 0.7, legs: "reach", ant: 0.1 })); // rear
function dive(z, i) { return { r: { a: -1.05 + 0.1 * z, x: 0.9, y: 0.68 }, l: { a: 0.06 - 0.2 * z + 0.05 * i, x: 0.96, y: 0.66 }, dim: true, rot: 0, bend: 0.85 + 0.5 * z, y: -2, head: [21 + 2 * z, -9 + 11 * z], tilt: 0.25 + 0.3 * z, eye: 1.3, jaw: 0.8, ant: 0.5, legs: "tuck", tail: 0.2 * i, lag: -0.1 }; }
add(dive(0.3, 0), dive(0.3, 1));
[0, 1].forEach(function (i) { add(mk(two(0.3 + 0.08 * i, 1.04, 0.42), { bend: 1.35, y: 2, head: [20, -5], tilt: 0.15, eye: 1.3, jaw: 0.4, ant: 0.45, lag: -0.18, tail: 0.15 * i })); }); // glide: flat
add(mk(two(0.3, 0.88, 0.9), { head: [4, -19], eye: 1, fat: 1.08 }), mk(two(-0.35, 0.98, 0.98), { head: [2, -23], tilt: -0.14, eye: 1.3, lit: 1, y: -4, fat: 1.14 })); // her breath: the eyes on her wings light up
[0, 1].forEach(function (i) { add(mk(two(-0.1 + 0.07 * i, 1.04, 1.04), { head: [7, -21], eye: 1.4, lit: 1, jaw: 1.3, ant: 0.05 + 0.08 * i, y: -1 })); }); // call
var BELL = { shut: true, big: 0.68, y: -46, head: [2, -20], legs: "tuck", shortTail: 0.6, ant: 0.1 };
add(mk(two(1.66, 0.95, 0.74), mk(BELL, { eye: 1.2 })), mk(two(1.74, 1, 0.56), mk(BELL, { eye: 1.4, ant: 0.2, jaw: 0.5 }))); // bell
[-1, 1].forEach(function (s) { add(mk(two(1.72, 0.95, 0.84), mk(BELL, { eye: 0.4, rot: 0.1 * s, tilt: 0.16 * s, ant: 0.5 + 0.1 * s, low: true }))); }); // stuck
[0.4, 0.8, 1].forEach(function (k) { add(mk(two(0.1 - 0.75 * k, 0.75 + 0.25 * k, 0.8 + 0.2 * k), { rot: -0.1 * k, jaw: 0.5 * k, eye: 1 + 0.35 * k, legs: "stand", lit: k > 0.5 ? 1 : 0, y: -4, shortTail: 0.8 })); }); // spread
add({ r: { a: 0.3, x: 0.95, y: 0.8 }, l: { a: -1.5, x: 0.98, y: 0.8 }, rot: 0.12, eye: 1.4, jaw: 1, legs: "stand", y: -4, head: [12, -18], shortTail: 0.8 }, { r: { a: 0.72, x: 0.85, y: 0.6 }, l: { a: -2.3, x: 0.95, y: 0.7 }, rot: 0.2, eye: 1.4, jaw: 0.6, legs: "stand", y: -4, head: [15, -16], shortTail: 0.8 }); // wrap: over herself and together in front
for (var i = 0; i < 4; i++) { var w = wave(i / 4); add(mk(two(0.32 + 0.05 * w, 0.95, 0.5), { bend: 1.05, y: 1 + 1.5 * w, head: [19, -8 + 1.5 * w], tilt: 0.3, jaw: 0.7 + 0.3 * w, eye: 0.5, ant: 0.75 + 0.05 * w, legs: "stand", lag: -0.25, fat: 1 + 0.05 * w, low: true })); } // pant
[0, 1].forEach(function (i) { add(mk(two(0.22, 1, 0.24), { bend: 1.5, y: 20, head: [20, 1], tilt: 0.7, eye: i ? 0 : 0.3, ant: 1 + 0.1 * i, lag: -0.2, low: true })); }); // limp
flap(-0.22); flap(0.22);
[1, 0.5, 0.06].forEach(function (y, i) { add(mk(two(-0.2 - 0.25 * i, 1, 1), { yaw: y, y: -i, tail: 0.3 * i })); }); // turn
[0, 0.5, 1].forEach(function (z) { add(dive(z, 0)); }); // plunge
for (i = 0; i < 12; i++) { var v = wave(i / 6); add({ r: { a: 0.3 + 0.3 * v, x: 0.6, y: 0.62 }, l: { a: 0.3 - 0.3 * v, x: 0.6, y: 0.62 }, rot: -i / 12 * 2 * PI, eye: 0.4, jaw: 0.6, ant: 0.6 + 0.3 * v, tail: 0.8 * v, tilt: 0.2 * v }); } // tumble
TURN = { rot: 2 * PI }; SNAP = { shut: 1, low: 1, dim: 1, legs: 1, lit: 1 };
frames.forEach(function (f) { for (var k in DEF) if (f[k] === undefined) f[k] = DEF[k]; });
draw(frames, pose, null, 4);

// The black shapes right before the eye in the first level (libs/veil.lua): only outlines, drawn black by the game and twice as large.
// 0-3 stand: a bank of earth that goes on down out of sight, with what grows on it; y = 0 is a little under the ground the frog walks on.
// 4-6 trunks, from the top of the view to its foot. 7-9 hang in from the top. The kinds in the order of FRONTS in libs/veil.lua.
var frames = [], TOP = -169, FOOT = 169;
function curve(x0, y0, x1, y1, bow, r0, r1, n) {
  var p = [], i; n = n || 14; for (i = 0; i <= n; i++) { var t = i / n; p.push([x0 + (x1 - x0) * t + bow * Math.sin(PI * t), y0 + (y1 - y0) * t, r0 + (r1 - r0) * t]); } return p; }
// a low hill, falling away to both sides
function bank(w, high, half, n) {
  for (var x = -half; x <= half; x++) {
    var u = x / half, top = 28 - high + 92 * Math.pow(Math.abs(u), 1.9) + (hash(Math.floor(x / 7), n) - 0.5) * 4 + 3 * Math.sin(x * 0.11 + n);
    for (var y = Math.round(top); y <= FOOT; y++) w.set(x, y, "bark", 1);
  }
}
function frond(lf, x, y, len, lean, r) { // a fern leaf, bending over at the end
  var i, n = Math.floor(len / 3.2), px, py;
  for (i = 0; i <= n; i++) {
    var t = i / n, qx = x + lean * t * t, qy = y - len * (t - 0.42 * t * t * Math.min(1, Math.abs(lean) / len)), a = Math.atan2(qy - (py == null ? qy + 1 : py), qx - (px == null ? qx : px));
    lf.limb([[qx, qy, 1.6 - t], [px == null ? qx : px, py == null ? qy : py, 1.6 - t]], "fern", 1);
    var l = r * Math.sin(PI * (0.1 + 0.88 * t));
    lf.leaf(qx, qy, a + 1.15, l, 2.6, "fern", 1); lf.leaf(qx, qy, a - 1.15, l, 2.6, "fern", 1);
    px = qx; py = qy;
  }
}
function ferns(n, high) { return function (L) {
  var w = L.back = new Part(), lf = L.leaf = new Part(), k; bank(w, 16, 112, n);
  for (k = 0; k < 11; k++) { var d = (k - 5) / 5 + (hash(k, n) - 0.5) * 0.25; frond(lf, d * 40, 18 + 10 * d * d, high * (0.65 + 0.45 * hash(k, n + 2)) * (1 - 0.35 * d * d), d * 62 + (hash(k, n + 4) - 0.5) * 26, 15); }
}; }
function shrooms(n) { return function (L) { // tall mushrooms among grass
  var w = L.back = new Part(), lf = L.leaf = new Part(), k, i; bank(w, 18, 112, n);
  [[-44, 44, 17], [-14, 66, 23], [22, 36, 13], [50, 54, 18]].forEach(function (q, j) {
    var x1 = q[0] + (hash(j, n) - 0.5) * 16, y1 = 14 - q[1];
    w.limb(curve(q[0], 22, x1, y1, (hash(j, n + 1) - 0.5) * 10, 4, 2.4), "bark", 1);
    for (var x = -q[2]; x <= q[2]; x++) { var u = x / q[2], h = q[2] * 0.62 * Math.sqrt(1 - u * u); for (var y = -h; y <= 2 - 2 * u * u; y++) w.set(x1 + x, y1 + y, "bark", 1); }
  });
  for (k = 0; k < 26; k++) { var gx = -84 + k * 6.6, len = 14 + 22 * hash(k, n + 5), lean = (hash(k, n + 6) - 0.5) * 24, p = []; for (i = 0; i <= 8; i++) { var t = i / 8; p.push([gx + lean * t * t, 24 - len * t, 1.9 * (1 - t) + 0.5]); } lf.limb(p, "fern", 1); }
}; }
function arch(n) { return function (L) { // a root that comes out of the earth and goes back in
  var w = L.back = new Part(), lf = L.leaf = new Part(), i, k, p = [], q = []; bank(w, 13, 112, n);
  for (i = 0; i <= 24; i++) { var t = i / 24; p.push([-74 + 128 * t, 26 - 74 * Math.pow(Math.sin(PI * t), 0.75), 9 - 4 * t]); q.push([-30 + 108 * t, 28 - 40 * Math.sin(PI * t), 4.5 - 1.5 * t]); }
  w.limb(p, "bark", 1); w.limb(q, "bark", 1);
  for (k = 0; k < 9; k++) { var a = p[4 + k * 2]; w.limb(curve(a[0], a[1], a[0] + (hash(k, n) - 0.5) * 8, a[1] + 14 + 22 * hash(k, n + 1), 2, 1.3, 0.5), "bark", 1); }
  for (k = 0; k < 6; k++) { var d = (k - 2.5) / 2.5; frond(lf, 62 + d * 12, 24, 32 + 14 * hash(k, n + 3), d * 34, 10); frond(lf, -84 + d * 8, 40, 30, d * 24, 9); }
}; }
function trunk(n, r, forked) { return function (L) {
  var w = L.back = new Part(), lf = L.leaf = new Part(), y, x, k, i;
  function mid(y) { return 9 * Math.sin(y * 0.013 + n * 2) + 3 * Math.sin(y * 0.05 + n); }
  for (y = TOP; y <= FOOT; y++) {
    var flare = r * 1.5 * Math.exp((y - 150) / 26) + r * 0.7 * Math.exp((TOP + 6 - y) / 30), hw = r + flare + 2 * Math.sin(y * 0.07 + n * 3) + (hash(Math.floor(y / 5), n) - 0.5) * 2;
    for (x = -hw; x <= hw; x++) w.set(mid(y) + x, y, "bark", 1);
  }
  for (k = 0; k < 4; k++) { // stubs and twigs, short, and none low down, where thorns lie
    var by = -132 + k * 36 + hash(k, n) * 18, d = (k + n) % 2 ? 1 : -1, len = 12 + 13 * hash(k, n + 1), p = curve(mid(by) + d * (r - 3), by, mid(by) + d * (r + len), by - 10 - 18 * hash(k, n + 2), 3, 4.2, 0.9);
    w.limb(p, "bark", 1); w.limb(curve(p[8][0], p[8][1], p[8][0] + d * 13, p[8][1] + 9, 2, 1.7, 0.6), "bark", 1);
    for (i = 7; i < 14; i += 2) for (var m = 0; m < 2; m++) lf.leaf(p[i][0], p[i][1], hash(i + m * 5, k + n) * 6.28, 9, 3.4, "oak", 1);
  }
  if (forked) { // an ivy winding up it
    for (k = 0; k < 60; k++) { var iy = FOOT - k * 5.6, ix = mid(iy) + (r + 2) * Math.sin(iy * 0.035); lf.leaf(ix, iy, hash(k, n) * 6.28, 9, 4, "oak", 1); lf.leaf(ix, iy, hash(k, n + 1) * 6.28, 8, 3.6, "oak", 1); }
  }
}; }
function boughs(n) { return function (L) { // the underside of a crown, with creepers
  var w = L.back = new Part(), lf = L.leaf = new Part(), k, i, m;
  var p = curve(-118, TOP + 6, 118, TOP + 14, 0, 9, 5, 30); for (i = 0; i < p.length; i++) p[i][1] += 14 * Math.sin(i / 30 * PI) + 4 * Math.sin(i * 0.8 + n);
  w.limb(p, "bark", 1);
  for (k = 0; k < 9; k++) { // twigs, each heavy with leaves
    var a = p[2 + k * 3], len = (30 + 36 * hash(k, n)) * (1 - 0.45 * Math.abs(k - 4) / 4), q = curve(a[0], a[1], a[0] + (hash(k, n + 1) - 0.5) * 44, a[1] + len, (hash(k, n + 2) - 0.5) * 14, 3.4, 0.9);
    w.limb(q, "bark", 1);
    for (i = 1; i < 15; i++) for (m = 0; m < 4; m++) lf.leaf(q[i][0] + (hash(i, m + k) - 0.5) * 12, q[i][1], hash(i * 4 + m, k + n * 9) * PI * 1.4 - 0.6, 10 + 6 * hash(i, m + n), 4.4, "oak", 1);
  }
  for (k = 0; k < 6; k++) { // creepers, thin and long
    var c = p[3 + k * 5], cl = 50 + 80 * hash(k, n + 5), s = curve(c[0], c[1], c[0] + (hash(k, n + 6) - 0.5) * 12, c[1] + cl, 4, 1.2, 0.6, 20);
    w.limb(s, "bark", 1); for (i = 2; i <= 20; i++) if (hash(i, k + n) < 0.8) lf.leaf(s[i][0], s[i][1], (i % 2 ? 1.05 : 2.1) + (hash(i, k) - 0.5) * 0.5, 7 + 3 * hash(i, k + 2), 2, "oak", 1);
  }
}; }
function drape(n) { return function (L) { // roots and moss from a ceiling
  var w = L.back = new Part(), lf = L.leaf = new Part(), k, i;
  for (var x = -116; x <= 116; x++) { var u = Math.abs(x) / 116, h = 26 * (1 - u * u) + 6 * hash(Math.floor(x / 4), n) + 5 * Math.sin(x * 0.09 + n); for (var y = 0; y < h; y++) w.set(x, TOP + y, "bark", 1); }
  for (k = 0; k < 22; k++) {
    var x0 = -98 + k * 9.4, v = Math.abs(x0) / 116, len = (24 + 86 * Math.pow(hash(k, n + 1), 1.6)) * (1 - 0.5 * v), q = curve(x0, TOP + 4, x0 + (hash(k, n + 2) - 0.5) * 26, TOP + 16 + len, (hash(k, n + 3) - 0.5) * 16, k % 4 ? 2 : 5, 0.6, 16);
    w.limb(q, "bark", 1);
    if (k % 3 === 1) for (i = 3; i < 16; i++) lf.limb([[q[i][0], q[i][1], 1], [q[i][0] + (hash(i, k) - 0.5) * 7, q[i][1] + 9, 0.5]], "fern", 1);
  }
}; }
[ferns(1, 74), ferns(7, 58), shrooms(3), arch(5), trunk(1, 17), trunk(2, 23, true), trunk(4, 13), boughs(2), boughs(5), drape(3)].forEach(function (f) { frames.push([f]); });
draw(frames, function (f) { var L = {}; f[0](L); return L; });

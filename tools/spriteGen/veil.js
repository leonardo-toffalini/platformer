// What passes close before the eye (libs/veil.lua): only shapes, drawn nearly black by the game, faster than the world. Four of a kind, two
// hanging from the top of the cell, two standing on its foot; the kinds in the order of KINDS in libs/veil.lua.
var frames = [], TOP = -47, FOOT = 47;
function add(f, a) { frames.push([f, a]); }
function curve(x0, y0, x1, y1, bow, r0, r1, n) { // from one place to another, bowed to the side
  var p = [], i; for (i = 0; i <= (n || 10); i++) { var t = i / (n || 10); p.push([x0 + (x1 - x0) * t + bow * Math.sin(PI * t), y0 + (y1 - y0) * t, r0 + (r1 - r0) * t]); } return p; }

function oak(n) { return function (L) { // the end of a bough, heavy with leaves
  var w = L.back = new Part(), lf = L.leaf = new Part(), b, i, s = n ? -1 : 1;
  for (b = 0; b < 4; b++) {
    var x0 = s * (-38 + b * 21), x1 = x0 + s * (12 + hash(b, n) * 12), y1 = TOP + 30 + hash(b, n + 3) * 34, p = curve(x0, TOP - 1, x1, y1, s * 6, 3.2, 1);
    w.limb(p, "bark", 1);
    for (i = 3; i < 11; i++) for (var m = 0; m < 3; m++) lf.leaf(p[i][0], p[i][1], hash(i * 3 + m, b + n * 9) * PI * 1.3 - 0.4, 11 + hash(i, m + b) * 6, 4, "oak", m % 2);
  }
}; }
function fern(n) { return function (L) {
  var lf = L.leaf = new Part(), f, i;
  for (f = 0; f < 7; f++) {
    var d = (f - 3) / 3 + (hash(f, n) - 0.5) * 0.3, len = 62 + hash(f, n + 2) * 22, x0 = d * 9;
    for (i = 0; i < 17; i++) { var t = i / 16, x = x0 + d * 36 * t * t + d * 6 * t, y = FOOT - len * t * (1 - 0.32 * Math.abs(d) * t), r = 12 * Math.sin(PI * (0.12 + 0.86 * t)) * 0.9;
      lf.limb([[x, y, 1.4], [x + d * 2, y - 3, 1.2]], "fern", 1);
      lf.leaf(x, y, -0.5 + d * 0.6, r, 2.4, "fern", 0); lf.leaf(x, y, PI + 0.5 + d * 0.6, r, 2.4, "fern", 1); }
  }
}; }
function strands(n) { return function (L) { // willow
  var w = L.back = new Part(), lf = L.leaf = new Part(), k, i;
  for (k = 0; k < 11; k++) {
    var x = -40 + k * 8 + hash(k, n) * 5, len = 26 + 62 * Math.pow(hash(k, n + 5), 0.8), p = curve(x, TOP - 1, x + (hash(k, n + 7) - 0.5) * 12, TOP + len, 3, 1.3, 0.7, 14);
    w.limb(p, "willow", 1);
    for (i = 1; i < 15; i++) if (i / 14 * len > 5) lf.leaf(p[i][0], p[i][1], PI / 2 + (i % 2 ? 0.55 : -0.55), 9, 1.9, "willow", i % 2);
  }
}; }
function blades(n, tall, up) { return function (L) { // rushes and long grass, up from the foot or down from the top
  var lf = L.leaf = new Part(), b = L.back = new Part(), k, s = up ? -1 : 1, y0 = up ? FOOT + 1 : TOP - 1;
  for (k = 0; k < 13; k++) {
    var x = -34 + k * 5.6, len = tall * (0.5 + 0.5 * hash(k, n)), lean = (hash(k, n + 4) - 0.5) * 34, p = [], i;
    for (i = 0; i <= 10; i++) { var t = i / 10; p.push([x + lean * t * t, y0 + s * len * t, 2.4 * (1 - t) + 0.5]); }
    lf.limb(p, "willow", k % 2);
    if (up && n && k % 4 === 1) b.body(p[10][0], p[10][1] + 5, 3.2, 9, 0, "rust", 1);
  }
}; }
function roots(n, up) { return function (L) {
  var w = L.back = new Part(), k, s = up ? -1 : 1, y0 = up ? FOOT + 1 : TOP - 1;
  for (k = 0; k < 6; k++) {
    var x = -36 + k * 14 + hash(k, n) * 6, len = (up ? 26 : 34) + 40 * hash(k, n + 3), p = curve(x, y0, x + (hash(k, n + 6) - 0.5) * 30, y0 + s * len, (hash(k, n + 8) - 0.5) * 22, 5 - k % 3, 0.8, 12);
    w.limb(p, "bark", 1);
    [4, 7, 9].forEach(function (i) { var d = hash(i, k + n) > 0.5 ? 1 : -1; w.limb(curve(p[i][0], p[i][1], p[i][0] + d * 11, p[i][1] + s * 13, d * 3, 1.5, 0.6), "bark", 2); });
  }
}; }
function bramble(n, up) { return function (L) {
  var w = L.back = new Part(), lf = L.leaf = new Part(), k, i, s = up ? -1 : 1, y0 = up ? FOOT + 1 : TOP - 1;
  for (k = 0; k < 4; k++) {
    var x = -34 + k * 18, d = hash(k, n) > 0.5 ? 1 : -1, tall = 40 + 36 * hash(k, n + 2), p = [];
    for (i = 0; i <= 14; i++) { var t = i / 14; p.push([x + d * 34 * t * t, y0 + s * tall * Math.sin(t * 2.3), 2.4 - t * 1.6]); }
    w.limb(p, "bark", 1);
    for (i = 2; i < 14; i++) { lf.leaf(p[i][0], p[i][1], (i % 2 ? -0.7 : 2.4) + d * 0.3, 10, 3.6, "fern", i % 2); }
  }
}; }
[oak(0), oak(1), fern(0), fern(1), strands(0), strands(1), blades(0, 74, true), blades(1, 80, true), roots(0), roots(1), roots(2, true), roots(3, true),
 bramble(0), bramble(1), bramble(2, true), bramble(3, true), blades(2, 52, false), blades(3, 60, false), blades(4, 78, true), blades(5, 84, true)].forEach(function (f) { add(f, 0); });
draw(frames, function (f) { var L = {}; f[0](L); return L; });

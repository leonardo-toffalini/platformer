// Flat things with a pattern of their own, a wing or a flap of skin, on top of kit.js and critters.js.
R.cream = ["#4a2c30", "#94694e", "#cda271", "#eed3a0", "#fcefcf", "#fffef6"];
R.teal = ["#0a2a30", "#14585a", "#1f918a", "#48cfb4", "#a4f6da", "#f2fffa"];
R.fur = ["#2c121a", "#6b2a1c", "#a94a20", "#d8752c", "#f3a34a", "#ffd08a"];
R.bark = ["#1e1218", "#442a24", "#6d4630", "#98693f", "#c4935a", "#e8c488"];
var D = PI / 180;
function hyp(x, y) { return Math.sqrt(x * x + y * y); }
function off(x, y, a, b) { var vx = b[0] - a[0], vy = b[1] - a[1], t = clamp(((x - a[0]) * vx + (y - a[1]) * vy) / (vx * vx + vy * vy || 1), 0, 1); return hyp(x - a[0] - vx * t, y - a[1] - vy * t); }
// how far from the edge of a shape, along its points i0 to i1
function rim(q, x, y, i0, i1) { var d = 99; for (var i = i0 || 0; i < (i1 || q.length); i++) d = Math.min(d, off(x, y, q[i], q[(i + 1) % q.length])); return d; }
function within(q, x, y) { var c = false; for (var i = 0, j = q.length - 1; i < q.length; j = i++) if ((q[i][1] > y) !== (q[j][1] > y) && x < (q[j][0] - q[i][0]) * (y - q[i][1]) / (q[j][1] - q[i][1]) + q[i][0]) c = !c; return c; }
// a closed line through points [x, y], 8 for each; a third number makes a corner, and between two corners it is straight
function smooth(q) {
  var o = [], n = q.length;
  for (var i = 0; i < n; i++) {
    var a = q[(i + n - 1) % n], b = q[i], c = q[(i + 1) % n], d = q[(i + 2) % n];
    if (b[2] && c[2]) { o.push([b[0], b[1]]); continue; }
    for (var j = 0; j < 8; j++) { var t = j / 8, p = [];
      for (var k = 0; k < 2; k++) p.push((2 * t * t * t - 3 * t * t + 1) * b[k] + (t * t * t - 2 * t * t + t) * (b[2] ? 0 : (c[k] - a[k]) / 2) + (3 * t * t - 2 * t * t * t) * c[k] + (t * t * t - t * t) * (c[2] ? 0 : (d[k] - b[k]) / 2));
      o.push(p); }
  }
  return o;
}
// where such a thing goes: side 1 or -1 (mirrored), turned down by a, sx and sy as large, its origin at x, y; all of it turned by rot
function put(side, a, sx, sy, x, y, rot) { var c = Math.cos(a), s = Math.sin(a), m = [side * c * sx, -side * s * sy, s * sx, c * sy], C = Math.cos(rot || 0), S = Math.sin(rot || 0); return [C * m[0] - S * m[2], C * m[1] - S * m[3], S * m[0] + C * m[2], S * m[1] + C * m[3], x, y]; }
function on(m, x, y) { return [m[0] * x + m[1] * y + m[4], m[2] * x + m[3] * y + m[5]]; }
// color(x, y), in the thing's own measure, gives [ramp, step]
function sheet(p, poly, m, color, dim) {
  var w = poly.map(function (q) { return on(m, q[0], q[1]); }), xs = w.map(function (q) { return q[0]; }), ys = w.map(function (q) { return q[1]; }), det = m[0] * m[3] - m[1] * m[2], x1 = Math.max.apply(null, xs) + 1, y1 = Math.max.apply(null, ys) + 1;
  if (Math.abs(det) < 0.004) return;
  for (var y = Math.floor(Math.min.apply(null, ys)); y <= y1; y++) for (var x = Math.floor(Math.min.apply(null, xs)); x <= x1; x++) {
    if (!within(w, x, y)) continue;
    var X = x - m[4], Y = y - m[5], k = color((m[3] * X - m[1] * Y) / det, (-m[2] * X + m[0] * Y) / det); if (k) p.set(x, y, k[0], k[1] - (dim || 0));
  }
  p.keep = true; p.ink();
}
// tufts standing out all round an oval, from one angle to another
function tufts(p, cx, cy, rx, ry, from, end, n, len, ramp, dim, seed) { for (var i = 0; i < n; i++) { var a = (from + (end - from) * i / (n - 1)) * D, l = len * (0.7 + 0.6 * hash(i, seed)), c = Math.cos(a), s = Math.sin(a); p.limb([[cx + c * rx * 0.6, cy + s * ry * 0.6, 3.6], [cx + c * (rx + l), cy + s * (ry + l) + 2, 0.6]], ramp, (dim || 0) + (s > 0.2 ? 1 : 0)); } }
// a part whose shapes are all k as large, turned by a around its origin at x, y
function sized(k, a, x, y) {
  var q = turned(a || 0, 0, 0, x || 0, y || 0), at = q.at, body = q.body, limb = q.limb, tube = q.tube;
  function fat(p) { return p.map(function (z) { return [z[0], z[1], z[2] * k]; }); }
  q.at = function (X, Y) { return at.call(q, X * k, Y * k); };
  q.body = function (X, Y, rx, ry, r, c, e, m) { body.call(q, X, Y, rx * k, ry * k, r, c, e, m); };
  q.limb = function (p, c, d, f) { limb.call(q, f ? p : fat(p), c, d, f); };
  q.tube = function (p, c, m, d) { return tube.call(q, fat(p), c, m, d); };
  return q;
}

// What the concept mobs share, on top of kit.js: common ramps, a curved body, legs that don't stretch, eyes and captive lights.
R.glow = ["#b0402a", "#f08030", "#ffb040", "#ffd868", "#fff4c0", "#fffffe"];
R.thorn = ["#3a2c34", "#74604e", "#ac946c", "#d8c494", "#f2e6c2", "#fffbe8"];
R.reed = ["#33262c", "#6a5238", "#9c8450", "#c8b274", "#e8d8a0", "#fbf4d0"];
R.moss = ["#122428", "#24483a", "#417240", "#6c9c4a", "#a2c664", "#dcee9c"];
R.soil = ["#2a1c24", "#4a3430", "#6c4e3a", "#8e6e4c", "#b09468", "#d4bf90"];
R.drop = ["#4a7a88", "#7fb0b4", "#a8d4cc", "#cdebdf", "#e8faf0", "#ffffff"];
R.amber = ["#1a0e14", "#5e2a1c", "#b0581e", "#eC9a34", "#ffd674", "#fff8d8"];

// a part turned by a around px, py and then moved by dx, dy
Part.prototype.at = function (x, y) { var c = Math.cos(this.a || 0), s = Math.sin(this.a || 0), px = this.px || 0, py = this.py || 0, dx = x - px, dy = y - py; return [px + dx * c - dy * s + (this.dx || 0), py + dx * s + dy * c + (this.dy || 0)]; };
function turned(a, px, py, dx, dy) { var p = new Part().turn(a || 0, px || 0, py || 0); p.dx = dx || 0; p.dy = dy || 0; return p; }
// a smooth line through points [x, y, r], as one sample for each pixel of its length
function curve(q) {
  var out = [], i, k, j;
  for (i = 0; i < q.length - 1; i++) {
    var a = q[Math.max(0, i - 1)], b = q[i], c = q[i + 1], d = q[Math.min(q.length - 1, i + 2)], n = Math.max(2, Math.ceil(Math.sqrt((c[0] - b[0]) * (c[0] - b[0]) + (c[1] - b[1]) * (c[1] - b[1])) * 1.15));
    for (j = 0; j < n + (i === q.length - 2 ? 1 : 0); j++) { var t = j / n, v = [];
      for (k = 0; k < 3; k++) v.push(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t));
      v[2] = Math.max(0.6, v[2]); out.push(v); }
  }
  return out;
}
// a round body along a curve. mark(t, v, step, s, nx, ny): t 0..1 and s in pixels along it, v -1..1 across it (1: its right
// hand side). Where it crosses itself the later stretch lies on top, with a dark seam
Part.prototype.tube = function (q, ramp, mark, dim) {
  var me = this, c = curve(q.map(function (p) { var w = me.at(p[0], p[1]); return [w[0], w[1], p[2]]; })), T = [], D = [], S = [], j, x, y, i, x0 = 1e9, y0 = 1e9, x1 = -1e9, y1 = -1e9;
  for (j = 0; j < c.length; j++) { var e0 = Math.ceil(c[j][2]) + 1; x0 = Math.min(x0, Math.round(c[j][0]) - e0); x1 = Math.max(x1, Math.round(c[j][0]) + e0); y0 = Math.min(y0, Math.round(c[j][1]) - e0); y1 = Math.max(y1, Math.round(c[j][1]) + e0); }
  var tw = x1 - x0 + 1; for (i = tw * (y1 - y0 + 1); i--;) T[i] = -1;
  for (j = 0; j < c.length; j++) { var r = c[j][2], m = Math.ceil(r);
    for (y = Math.round(c[j][1]) - m; y <= Math.round(c[j][1]) + m; y++) for (x = Math.round(c[j][0]) - m; x <= Math.round(c[j][0]) + m; x++) {
      var ex = x - c[j][0], ey = y - c[j][1], d = Math.sqrt(ex * ex + ey * ey) / (r + 0.2); if (d > 1) continue;
      i = (y - y0) * tw + x - x0;
      if (T[i] < 0) { T[i] = j; D[i] = d; } else if (j - T[i] > r * 2.6 + 4) { T[i] = j; D[i] = d; S[i] = 1; } else if (d < D[i]) { T[i] = j; D[i] = d; }
    } }
  for (i = 0; i < T.length; i++) { j = T[i]; if (j < 0) continue; x = i % tw + x0; y = Math.floor(i / tw) + y0;
    var p = c[Math.max(0, j - 1)], n = c[Math.min(c.length - 1, j + 1)], tx = n[0] - p[0], ty = n[1] - p[1], l = Math.sqrt(tx * tx + ty * ty) || 1, R0 = c[j][2] + 0.2, nx = (x - c[j][0]) / R0, ny = (y - c[j][1]) / R0;
    var k = c[j][2] < 1.2 ? 2 : light(nx, ny); k -= dim || 0;
    if (mark) k = mark(j / (c.length - 1), (tx * ny - ty * nx) / l, k, j / 1.15, nx, ny);
    if (S[i] && D[i] > 1 - 1.5 / R0) k = ["ink", 0];
    if (k === null) continue;
    if (typeof k === "number") this.set(x, y, ramp, k); else this.set(x, y, k[0], k[1]); }
  return this;
};
// where the knee is between two points for bones of these lengths; bend: 1 or -1, the side it points to
function knee(a, f, l1, l2, bend) {
  var dx = f[0] - a[0], dy = f[1] - a[1], d = Math.max(Math.abs(l1 - l2) + 0.1, Math.sqrt(dx * dx + dy * dy)), e = Math.min(d, l1 + l2 - 0.1), t = (e * e + l1 * l1 - l2 * l2) / (2 * e), h = Math.sqrt(Math.max(0, l1 * l1 - t * t)) * bend;
  return [a[0] + dx / d * t + dy / d * h, a[1] + dy / d * t - dx / d * h];
}
// a leg from a hip on the part to a foot that stands where it is, whatever the part does. toe: length of its foot
Part.prototype.leg = function (hip, foot, l1, l2, bend, r, ramp, dim, toe) {
  var h = this.at(hip[0], hip[1]), k = knee(h, foot, l1, l2, bend);
  this.limb([[h[0], h[1], r], [k[0], k[1], r * 0.8]], ramp, dim, true); this.limb([[k[0], k[1], r * 0.72], [foot[0], foot[1], Math.max(0.7, r * 0.42)]], ramp, dim, true);
  if (toe) this.limb([[foot[0], foot[1], 0.8], [foot[0] + toe, foot[1], 0.8]], ramp, dim, true);
  return k;
};
// an eye: a ball of color, a pupil looking to lx, ly, and a glint. lid 0..1 closes it from above; slit: 1 upright, 2 lying
Part.prototype.eye = function (x, y, r, ramp, lx, ly, lid, slit, skin) {
  var q = this.at(x, y), w = r * 0.5; this.keep = true; lx = lx || 0; ly = ly || 0;
  for (var j = -Math.ceil(r); j <= r; j++) for (var i = -Math.ceil(r); i <= r; i++) { if (i * i + j * j > r * r + 0.3) continue;
    var px = (i - lx * r * 0.4) / (slit === 1 ? w * 0.5 : slit === 2 ? w * 1.5 : w), py = (j - ly * r * 0.4) / (slit === 1 ? w * 1.5 : slit === 2 ? w * 0.65 : w), k = i * i + j * j > (r - 1) * (r - 1) + 0.3 && r > 3 ? 1 : px * px + py * py <= 1 ? 0 : j > r * 0.25 ? 4 : 3;
    if (i <= -r * 0.25 && i > -r * 0.25 - Math.max(1, r * 0.3) && j <= -r * 0.25 && j > -r * 0.25 - Math.max(1, r * 0.3)) k = 5;
    if (lid && j < -r + lid * 2 * r) { this.set(q[0] + i, q[1] + j, skin, j > -r + lid * 2 * r - 1.1 ? 0 : 2); continue; }
    this.set(q[0] + i, q[1] + j, ramp, k); }
};
// a light that something has swallowed or carries; heat 0..1
Part.prototype.spark = function (x, y, r, heat) { heat = heat == null ? 1 : heat; this.body(x, y, r, r, 0, "glow", 0, function (u, v) { return clamp(Math.round(1.2 + heat * 3.8 - Math.sqrt(u * u + v * v) * 2.4), 0, 5); }); };
// nothing below this line of the cell
Part.prototype.cut = function (y0) { for (var y = Math.max(0, Math.round(y0) + OY); y < H; y++) for (var x = 0; x < W; x++) this.r[y * W + x] = undefined; return this; };
// clods or drops thrown up from x, y; t 0..1 through their flight
Part.prototype.spray = function (x, y, n, t, wide, high, ramp, seed, r) { this.keep = true;
  for (var i = 0; i < n; i++) { var v = hash(i, seed) * 2 - 1, u = high * (0.5 + 0.5 * hash(i, seed + 1)), py = y - u * 4 * t * (1 - t) - 2, q = (r || 1.6) * (0.6 + 0.6 * hash(i, seed + 2)); this.body(x + v * wide * (0.25 + t * 0.75), py, q, q, 0, ramp, 0, function (a, b, k) { return k + 1; }); } };
function seq(n, f) { var out = [], i; for (i = 0; i < n; i++) out.push(f(i / n, i)); return out; }
function mix(a, b, t) { return a + (b - a) * t; }
// what is drawn on this part from now on comes out z times as big
function big(p, z) {
  var P = Part.prototype; function up(q) { return q.map(function (a) { return a.map(function (n) { return n * z; }); }); }
  p.body = function (x, y, rx, ry, rot, ramp, egg, mark) { P.body.call(p, x * z, y * z, rx * z, ry * z, rot, ramp, egg, mark); };
  p.tube = function (q, ramp, mark, dim) { return P.tube.call(p, up(q), ramp, mark, dim); };
  p.limb = function (q, ramp, dim) { P.limb.call(p, up(q), ramp, dim); };
  p.line = function (q, ramp, step) { P.line.call(p, up(q), ramp, step); };
  p.dot = function (x, y, ramp, step) { P.dot.call(p, x * z, y * z, ramp, step); };
  return p;
}
// puts a part on a drawing with no line round it: what lies next to it is in its shade. So a creature stays one drawing; ink it at the end
function lay(M, p, shade) {
  var i, x, y, y0 = Math.max(1, p.y0 - 1), y1 = Math.min(H - 5, p.y1 + 4), low = [];
  if (shade) for (y = y0; y <= y1; y++) for (x = 3; x < W - 3; x++) { i = y * W + x;
    if (!M.r[i] || p.r[i]) continue;
    if (p.r[i - 1] || p.r[i - W] || p.r[i + 1] || p.r[i + W]) low.push(i, shade + 1); else if (p.r[i - 3 * W - 2] || p.r[i - W - 1]) low.push(i, shade); }
  for (i = 0; i < low.length; i += 2) M.s[low[i]] = Math.max(0, M.s[low[i]] - low[i + 1]);
  for (i = Math.max(0, p.y0) * W; i < (p.y1 + 1) * W; i++) if (p.r[i]) { M.r[i] = p.r[i]; M.s[i] = p.s[i]; }
  M.y0 = Math.min(M.y0, p.y0); M.y1 = Math.max(M.y1, p.y1);
}

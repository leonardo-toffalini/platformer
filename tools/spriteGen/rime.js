// Rime: a long-eared bat, four winters old in one sleep. Seen from in front with her head turned right; her feet at the origin, the
// middle of her 32 above it (hanging, the ceiling is 98 above it). frost1 lies on her shoulders, frost2 hangs from her wings, frost3 is a
// crown of icicles: a break takes them off in the order 3, 2, 1, each a set of rows of its own.
R.pelt = ["#10121e", "#232a3e", "#3c4860", "#5e6e86", "#90a2b2", "#d0dee2"];
R.skin = ["#140e1c", "#2a1f38", "#46345a", "#695079", "#987a9c", "#cdb2c2"];
R.web = ["#120f20", "#221c38", "#352c54", "#4c4274", "#6c649a", "#a4a4cc"];
R.bony = ["#1c1626", "#3e3448", "#6e6072", "#a0929a", "#ccc2c0", "#f4eee4"];
R.frost = ["#48688c", "#7ca2be", "#a8cadc", "#cfe6ee", "#eef8fa", "#ffffff"];
R.ice = ["#4a7cb0c8", "#7cb0d8d0", "#a8d6ecd8", "#d0effae8", "#f0fcfff0", "#ffffff"];
R.cold = ["#0c1420", "#2a5c84", "#58a8d0", "#9ce0f4", "#dcfbff", "#ffffff"];
R.hoar = ["#2c3c6c", "#4c6ca4", "#7ca4d0", "#aed4ec", "#def4fc", "#ffffff"]; // frost that has grown into her wings
R.ruff = ["#3c4864", "#6a7c98", "#9cb0c4", "#c8d8e2", "#eaf2f4", "#ffffff"];
var D = PI / 180;
function to(p, a, l) { return [p[0] + Math.cos(a * D) * l, p[1] + Math.sin(a * D) * l]; }
function inside(q, x, y) { var c = false; for (var i = 0, j = q.length - 1; i < q.length; j = i++) if ((q[i][1] > y) !== (q[j][1] > y) && x < (q[j][0] - q[i][0]) * (y - q[i][1]) / (q[j][1] - q[i][1]) + q[i][0]) c = !c; return c; }
function near(p, a, b) { var vx = b[0] - a[0], vy = b[1] - a[1], t = clamp(((p[0] - a[0]) * vx + (p[1] - a[1]) * vy) / (vx * vx + vy * vy || 1), 0, 1), dx = p[0] - a[0] - vx * t, dy = p[1] - a[1] - vy * t; return Math.sqrt(dx * dx + dy * dy); }
// a wing from the shoulder s to the hip h. w: { a: the way its leading edge goes (degrees), fan: how far the fingers open from there
// (signed), bend: at the elbow, k: how long the fingers are, arm }. Gives its finger tips, for the frost
function membrane(p, s, h, w, dim) {
  var arm = w.arm || 30, e = to(s, w.a + (w.bend || 0), arm), r = to(e, w.a - (w.bend || 0) * 0.7, arm + 2), tips = [], i, k = w.k == null ? 1 : w.k, poly = [s, e, r], lens = [70, 76, 66, 50];
  for (i = 0; i < 4; i++) tips.push(to(r, w.a + w.fan * i / 3, lens[i] * k));
  poly.push(tips[0]);
  for (i = 0; i < 4; i++) { var a = tips[i], b = i < 3 ? tips[i + 1] : h, m = [(a[0] + b[0]) / 2 + (r[0] - (a[0] + b[0]) / 2) * 0.32, (a[1] + b[1]) / 2 + (r[1] - (a[1] + b[1]) / 2) * 0.32]; // scalloped between the fingers
    for (var t = 0.2; t < 1.01; t += 0.2) poly.push([(1 - t) * (1 - t) * a[0] + 2 * t * (1 - t) * m[0] + t * t * b[0], (1 - t) * (1 - t) * a[1] + 2 * t * (1 - t) * m[1] + t * t * b[1]]); }
  poly = poly.map(function (q) { return p.at(q[0], q[1]); });
  var S = p.at(s[0], s[1]), E = p.at(e[0], e[1]), Q = p.at(r[0], r[1]), F = tips.map(function (q) { return p.at(q[0], q[1]); }), xs = poly.map(function (q) { return q[0]; }), ys = poly.map(function (q) { return q[1]; });
  for (var y = Math.floor(Math.min.apply(null, ys)); y <= Math.max.apply(null, ys); y++) for (var x = Math.floor(Math.min.apply(null, xs)); x <= Math.max.apply(null, xs); x++) {
    if (!inside(poly, x, y)) continue;
    var d = 99, far = Math.sqrt((x - Q[0]) * (x - Q[0]) + (y - Q[1]) * (y - Q[1])), an = Math.atan2(y - Q[1], x - Q[0]);
    F.forEach(function (f) { d = Math.min(d, near([x, y], Q, f)); });
    var c = d < 3 ? 1 : d < 8 ? 2 : 3; // it sags between the bones, and light comes through there
    if (Math.abs(Math.sin(an * 21 + far * 0.05)) < 0.1 && far > 14 && hash(Math.floor(far / 7), Math.floor(an * 9)) > 0.4) c -= 1; // small veins
    if (far > 52 * k && hash(Math.floor(an * 30), Math.floor(far / 4)) > 0.75) c += 1;
    var reach = (far - 24 * k) / (52 * k) + 0.35 * (hash(Math.floor(an * 14), 6) - 0.5), fern = reach > 0 && d < 3 + reach * 13 && ((far + d * 1.25) % 7 + 7) % 7 < 1.7;
    if (fern || reach > 0.92 && d < 14) { p.set(x, y, "hoar", clamp(Math.round(1 + reach * 2.4 - d * 0.06), 1, 4) - dim); continue; }
    p.set(x, y, "web", c - dim);
  }
  p.keep = true; p.ink();
  var b = turned(p.a, p.px, p.py, p.dx, p.dy); b.at = p.at;
  F.forEach(function (f, i) { b.limb([[Q[0], Q[1], 1.6], [f[0], f[1], 0.7]], "bony", 1 + dim, true); });
  b.limb([[S[0], S[1], 4.4], [E[0], E[1], 3]], "skin", dim, true); b.limb([[E[0], E[1], 2.9], [Q[0], Q[1], 2.1]], "bony", dim, true);
  var th = [Q[0] + (Q[0] - E[0]) * 0.1, Q[1] - 1]; b.limb([[Q[0], Q[1], 1.6], [th[0] + (Q[0] > S[0] ? 5 : -5), th[1] - 7, 0.6]], "bony", 0, true); // a thumb like a hook
  b.ink(true); p.stamp(b);
  return { tips: tips, wrist: r, elbow: e };
}
function icicle(p, x, y, l, w) { p.tube([[x, y, w || 2], [x + 0.3, y + l * 0.5, (w || 2) * 0.6], [x, y + l, 0.6]], "ice", function (t, v, k) { return v > 0.3 ? 4 : t > 0.8 ? 4 : k; }); }
function crust(p, list, r) { list.forEach(function (q, i) { p.body(q[0], q[1], r * (0.8 + 0.5 * hash(i, 3)), r * (0.6 + 0.3 * hash(i, 5)), 0, "frost", 0, function (u, v, k) { return clamp(k + 1, 1, 5); }); }); }
function hair(p, cx, cy, rx, ry, from, end, n, len, ramp, seed) { for (var i = 0; i < n; i++) { var a = (from + (end - from) * i / (n - 1)) * D, l = len * (0.6 + 0.7 * hash(i, seed)); p.line([[cx + Math.cos(a) * rx, cy + Math.sin(a) * ry], [cx + Math.cos(a) * (rx + l), cy + Math.sin(a) * (ry + l) + 2]], ramp, 2 + (i % 3 === 0 ? 1 : 0)); } }

// a coat of tufts, one row over another. mark(u, v): how much lighter, or null for none there
function fur(p, cx, cy, rx, ry, ramp, seed, mark) {
  for (var y = ry; y >= -ry; y -= 4) for (var x = -rx; x <= rx; x += 4) {
    var ox = x + (Math.round((y + ry) / 4) % 2) * 2, u = ox / rx, v = y / ry; if (u * u + v * v > 1) continue;
    var h = hash(Math.round(ox * 3) + seed, Math.round(y * 5)), more = mark(u, v); if (more === null) continue;
    var len = 5 + 4 * h, step = clamp(Math.round(2.2 - v * 1.1 - u * 0.9 + (h - 0.5) * 1.6 + more), 0, 5), q = [[cx + ox, cy + y - 1], [cx + ox + u * 2, cy + y + len * 0.5], [cx + ox + u * 4, cy + y + len]];
    p.limb([[q[0][0], q[0][1], 2.3], [q[1][0], q[1][1], 1.7], [q[2][0], q[2][1], 0.5]], ramp, 0); p.line(q, ramp, step); p.line(q.map(function (a) { return [a[0] - 1, a[1]]; }), ramp, Math.min(5, step + 1));
  }
}
function face(L, o, hx, hy, tilt, up) { // her head, turned by tilt around itself; up: 1, or -1 hanging
  var h = L.head, e = L.eyes, j = o.jaw || 0, lit = o.eye == null ? 1 : o.eye, q;
  function part() { return big(turned(tilt, 0, 0, hx, hy), 1.3); }
  var ear = o.ears == null ? 0 : o.ears; // 0 pricked .. 1 flat
  [[-8, -100 - ear * 50, 1], [5, -68 - ear * 78, 0]].forEach(function (a) { // ears nearly as long as she is, ribbed, one with a tear
    q = part(); var m = to([a[0], -7], a[1], 18), t = to(m, a[1] + 14, 20);
    q.tube([[a[0], -5, 5], [m[0], m[1], 7.5], [t[0], t[1], 1.2]], "skin", function (t, v, k, s) { if (a[2] && t > 0.62 && t < 0.72 && v > 0.1) return null; return Math.abs(v + 0.1) < 0.6 ? (s % 5 < 1.3 ? 1 : Math.abs(v + 0.1) < 0.3 ? 3 : 2) : t > 0.75 ? ["hoar", clamp(k, 1, 4)] : k; }, a[2]); q.ink(); h.stamp(q);
  });
  q = part(); // a ruff, stiff with rime, then her skull
  for (var g = 0; g < 15; g++) { var ga = (70 + g * 12.5) * D, gl = 17 + 6 * hash(g, 3), gx = Math.cos(ga), gy = Math.sin(ga); q.limb([[gx * 9, 1 + gy * 8, 3.4], [gx * gl, 2 + gy * gl * 0.86 + 2, 0.6]], "ruff", g % 2 + (g > 8 ? 0 : 1)); }
  q.ink(); h.stamp(q);
  q = part(); q.body(0, -1, 13, 11.5, 0, "pelt", 0, function (u, v, k) { return hash(Math.round(u * 9 + v * 3), Math.round(v * 6)) > 0.72 ? k + 1 : k; });
  [[-9, 3], [-6, 7], [-1, 9]].forEach(function (a, i) { q.limb([[a[0] + 3, a[1] - 3, 3], [a[0] - 4, a[1] + 4, 0.6]], "pelt", i - 2); }); q.ink(); h.stamp(q);
  if (j > 0) { q = part(); q.body(9, 8 + j * 5, 8, 3.4 + j * 2.6, 0.25 + j * 0.2, "skin", 0, function (u, v, k) { return v < 0.25 ? u * u + v * v < 0.35 && j > 0.8 ? ["cold", 1] : ["ink", 0] : k; }); q.ink(); h.stamp(q);
    q = part(); q.keep = true; [[7, 0], [13, 0]].forEach(function (a) { q.limb([[a[0], 9 + j * 8 + a[1], 1.1], [a[0] + 0.5, 5.5 + j * 6, 0.5]], "bony", -2); }); h.stamp(q); }
  q = part(); q.body(9, 2.5, 8.5, 6, 0.16, "skin", 0.08, function (u, v, k) { return Math.abs(v - 0.5 + u * 0.2) < 0.13 && u > -0.4 ? 0 : v < 0 && Math.abs((u * 3 + v * 2 + 9) % 1) < 0.22 ? k - 1 : k; }); // muzzle, wrinkled in a snarl
  q.tube([[11, 0, 3.4], [13, -6, 3], [11.5, -14, 0.7]], "skin", function (t, v, k) { return Math.abs(v) < 0.25 ? 1 : k + 1; }); // the leaf on her nose, that aims her voice
  q.ink(); q.keep = true; q.limb([[14.5, 1.5, 1.2], [15.5, 2.5, 0.8]], "ink", 0); q.dot(10, 1.5, "ink", 0);
  [[5.5, 4], [9.5, 3], [14.5, 5.5]].forEach(function (x) { q.limb([[x[0], 7, 1.3], [x[0] + 0.5, 7 + x[1], 0.5]], "bony", -2); }); h.stamp(q);
  q = part(); q.keep = true; // blind eyes, narrow, with cold in them
  [[1.5, -3, 5.4, 3, 0.38], [16, -3.5, 2.8, 2.3, -0.3]].forEach(function (a) {
    q.body(a[0], a[1], a[2] + 1.2, a[3] + 1.2, a[4], lit > 0 ? "ink" : "pelt", 0, function (u, v, k) { return lit > 0 ? 0 : k; });
    if (lit > 0) q.body(a[0], a[1], a[2], a[3], a[4], "cold", 0, function (u, v) { return v < -0.45 ? 0 : clamp(Math.round(1.1 + lit * 2.9 - Math.sqrt((u - 0.2) * (u - 0.2) * 1.4 + v * v) * 2), 1, 5); }); else q.line([[a[0] - 3, a[1] - 1], [a[0] + 3, a[1] + 1]], "ink", 0); });
  q.limb([[-6, -9, 1.6], [2, -7.5, 1.9], [8, -3.5, 0.9]], "pelt", -1); q.limb([[13, -6, 0.8], [18, -8.5, 1.2]], "pelt", -1); e.stamp(q); // a hard brow
  var c = L.frost3; q = part(); crust(q, [[-9, -8], [-3, -12], [3, -12]], 4.5); // her crown
  [[-12, -9, 115, 10], [-8, -12, 105, 17], [-2, -14, 92, 23], [4, -13, 78, 16]].forEach(function (a) { var t = to([a[0], a[1]], -a[2], a[3]); q.tube([[a[0], a[1], 2.8], [t[0], t[1], 0.6]], "ice", function (t, v, k) { return v > 0.2 ? 4 : k; }); }); q.ink(true); c.stamp(q);
}
function cloak(L, o) { // wrapped in her wings. o.hang: head down from the ceiling; else she falls feet first, or stands stuck in the floor
  var b = L.body, s = o.hang ? -1 : 1, cy = o.hang ? -56 : -36, open = o.open || 0, q = new Part();
  function Y(y) { return cy + s * y; }
  if (o.hang) { q = L.legs; q.limb([[-5, -84, 2.4], [-6, -97, 1.6]], "skin", 0); q.limb([[5, -84, 2.4], [6, -97, 1.6]], "skin", 0); [-9, -6, -3, 3, 6, 9].forEach(function (x) { q.limb([[x < 0 ? -6 : 6, -95, 1.2], [x, -98, 0.8]], "bony", 0); }); q.ink(); }
  var lean = (o.tilt || 0) * 16; function off(y) { var k = clamp((cy + 36 - y) / 72, 0, 1); return o.hang ? 0 : lean * k * k; }
  b.shape(function (x, y) { x -= off(y); var v = (y - cy) * s / 36, w = (v < 0 ? 25 + 7 * v : 25 * Math.sqrt(Math.max(0, 1 - v * v * (o.hang ? 0.55 : 0.8)))) + open * 9 * (1 - Math.abs(v)); return Math.max(Math.abs(x) - w, Math.abs(v) * 36 - 36) ; }, 13, [[-40, cy - 38], [40, cy + 38]], 2, "web", function (x, y, k) {
    x -= off(y); var v = (y - cy) * s / 36, u = x / 28; // both wings closed over each other, their fingers showing
    var seam = Math.abs(x - 5 * Math.sin(v * 2)) < 1.1; if (seam) return 0;
    var fold = (u * 3.2 + v * 0.9 + 10) % 1, hem = v + 0.12 * Math.sin(fold * PI * 2);
    if (Math.abs(fold - 0.5) < 0.09) return ["bony", 2];
    if (hem > 0.25 && ((v * 36 + Math.abs(fold - 0.5) * 16) % 6 + 6) % 6 < 1.8 || hem > 0.8) return ["hoar", clamp(k + (hem > 0.6 ? 1 : 0), 1, 4)]; // frost ferns here too
    return clamp((fold > 0.5 ? -1 : 0) + k + (hash(Math.floor(x / 3), Math.floor(y / 6)) > 0.8 ? 1 : 0), 1, 4); });
  b.ink();
  if (!o.hang) { q = L.legs; [-6, 6].forEach(function (x) { q.limb([[x, -8, 3], [x * 1.2, 1, 1.4]], "skin", 0); }); q.ink(); }
  q = turned(0, 0, 0, 0, 0); crust(q, [[-20, Y(-25) - 2], [-10, Y(-30) - 2], [2, Y(-31) - 2], [13, Y(-28) - 2], [21, Y(-22) - 2]].map(function (a) { return [a[0] + off(a[1]), a[1]]; }), 7); q.ink(true); if (!o.hang || true) L.frost1.stamp(q);
  q = new Part(); [[-22, 8, 15], [-13, 20, 19], [-2, 27, 13], [10, 22, 21], [21, 10, 14]].forEach(function (a) { icicle(q, a[0], cy + (o.hang ? a[1] - 6 : a[1] - 22), a[2], 2.6); }); q.ink(true); L.frost2.stamp(q);
}
// She is one drawing: her head pulls her neck, and that her shoulders and wings, while her hips stay behind, so nothing slides over
// anything else. yaw: 1 as ever .. 0 as she turns round, narrow, with her wings folding past her
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  if (o.cloak) { cloak(L, o); if (o.hang) face(L, o, o.shake || 0, -22, PI, 1); else face(L, o, 5 + (o.tilt || 0) * 19, -76 + Math.abs(o.tilt || 0) * 3, o.tilt || 0, 1); return L; }
  var y = o.y || 0, rot = o.rot || 0, i, hd = o.head, yaw = o.yaw, pull = (hd[0] - 17) * 0.45, lift = (hd[1] + 57) * 0.35;
  // how far a place on her has gone along with her head: her hips not at all, her shoulders all the way
  function gone(Y) { var t = clamp((-8 - Y) / 36, 0, 1.2); return t * t * (3 - 2 * Math.min(1, t)); }
  function part() { var p = turned(rot, 0, -30, 0, y); p.at = function (X, Y) { var k = gone(Y); return Part.prototype.at.call(p, X * (0.45 + 0.55 * yaw) + pull * k, Y + lift * k); }; return p; }
  function wing(w) { var q = {}, k; for (k in w) q[k] = w[k]; q.k = (w.k == null ? 1 : w.k) * (0.3 + 0.7 * yaw); q.arm = (w.arm || 30) * (0.55 + 0.45 * yaw); return q; }
  // a wing is stiff: all of it goes where her shoulder goes
  function flying(sx, sy) { var p = turned(rot, 0, -30, 0, y), k = gone(sy); p.at = function (X, Y) { return Part.prototype.at.call(p, X + pull * k - sx * (1 - yaw) * 0.55, Y + lift * k); }; return p; }
  var f = L.wingFar = flying(14, -42), n = L.wingNear = flying(-15, -42), wf = membrane(f, [14, -42], [12, -18], wing(o.right), o.dimRight == null ? 1 : 0), wn = membrane(n, [-15, -42], [-12, -16], wing(o.left), 0);
  var g = L.legs = part();
  if (o.stand) [-8, 8].forEach(function (x) { g.limb([[x, -16, 4], [x * 1.7, -7, 2.6], [x * 1.5, 0, 1.6]], "skin", 0); g.limb([[x * 1.5, 0, 1.4], [x * 1.5 + 6, 0, 0.8]], "bony", 0); });
  else { var t = o.tuck || 0, w = o.trail; [-9, -5, 0, 5, 9].forEach(function (x) { g.limb([[x, -15, 4], [x * 0.9 + w * 0.5, -6 - t * 2, 3], [x * 0.6 + w, 1 - t * 5, 1]], "web", 0); }); [-7, 7].forEach(function (x) { g.limb([[x, -16, 3.6], [x * 1.3 + w * 0.6, -4 - t * 4, 2.2], [x * 1.6 + w * 1.5, 3 - t * 6, 1.2]], "skin", 0); g.limb([[x * 1.6 + w * 1.5, 3 - t * 6, 1], [x * 1.6 + 3 + w * 1.8, 6 - t * 7, 0.6]], "bony", 0); }); } // her feet hang after her
  g.ink();
  var b = L.body = part(), wide = o.wide, c = Math.cos(rot), s = Math.sin(rot), hx = hd[0] * (0.25 + 0.75 * yaw) * c - (hd[1] + 30) * s, hy = -30 + hd[0] * (0.25 + 0.75 * yaw) * s + (hd[1] + 30) * c + y; // a barrel of matted fur, that swells and draws out with her wings
  for (i = 0; i <= 10; i++) { var bt = i / 10, by = -50 + 40 * bt, br = 17.5 * wide * Math.sqrt(Math.max(0.08, 1 - Math.pow(Math.abs(bt * 2 - 0.95), 2.4) * 0.8)); b.limb([[-br * 0.35, by, br * 0.65], [br * 0.35, by, br * 0.65]], "pelt", 1); }
  fur(b, 0, -31, 17 * wide, 21, "pelt", 2, function (u, v) { return Math.abs(u + 0.1) < 0.5 && v < 0.35 ? 0.9 : 0; });
  // her neck: thick fur from her chest up into the ruff, wherever her head has gone
  var chest = b.at(0, -40), nk = [];
  for (i = 0; i <= 6; i++) { var nt = i / 6, bow = Math.sin(nt * PI) * 3; nk.push([chest[0] + (hx - 3 - chest[0]) * nt + bow * s - 1, chest[1] + (hy + 6 - chest[1]) * nt - bow, 15 - 3.5 * nt]); }
  b.limb(nk, "ruff", 2, true);
  var up = Math.atan2(hy + 6 - chest[1], hx - 3 - chest[0]);
  for (i = 0; i < 42; i++) { // its tufts lie back along it, the lower ones first
    var tt = 1 - Math.floor(i / 6) / 6.5, across = (i % 6 - 2.5) / 2.7 + (Math.floor(i / 6) % 2 ? 0.16 : -0.16), at = nk[Math.min(6, Math.round(tt * 6))], h2 = hash(i, 8);
    if (Math.abs(across) > 1.15) continue; tt = tt; var nx = -Math.sin(up), ny = Math.cos(up), tx = at[0] + nx * across * at[2], ty = at[1] + ny * across * at[2], len = 7 + 5 * h2, ex = tx - Math.cos(up) * len * 0.8 + nx * across * 3, ey = ty - Math.sin(up) * len * 0.5 + 3;
    var st = clamp(Math.round(2.6 - (nx * across * 0.8 + ny * across * 0.9) * 1.3 + (h2 - 0.5) * 1.5), 1, 5);
    b.limb([[tx, ty, 2.6], [(tx + ex) / 2, (ty + ey) / 2, 1.9], [ex, ey, 0.5]], "ruff", 1, true); b.line([[tx, ty], [ex, ey]], "ruff", st, true); b.line([[tx - 1, ty], [ex - 1, ey]], "ruff", Math.max(0, st - 1), true);
  }
  b.ink();
  face(L, o, hx, hy, rot + (o.tilt || 0), 1);
  var q = part(); crust(q, [[-20, -46], [-12, -51], [-3, -53], [8, -50], [17, -45]], 6.5); [[-20, 11], [-11, 8], [-2, 7], [14, 9]].forEach(function (a) { icicle(q, a[0], -44, a[1], 2.2); }); q.ink(true); L.frost1 = q;
  q = new Part(); [[f, wf], [n, wn]].forEach(function (w) { // it hangs from the arms, straight down whichever way she flies
    var a = w[0].at(w[1].elbow[0], w[1].elbow[1]), r = w[0].at(w[1].wrist[0], w[1].wrist[1]), t = w[0].at(w[1].tips[0][0], w[1].tips[0][1]);
    crust(q, [a, r, [(a[0] + r[0]) / 2, (a[1] + r[1]) / 2 - 1]], 4);
    [[a, r, 0.1, 10], [a, r, 0.5, 15], [a, r, 0.9, 11], [r, t, 0.3, 12], [r, t, 0.6, 8]].forEach(function (m) { icicle(q, m[0][0] + (m[1][0] - m[0][0]) * m[2], m[0][1] + (m[1][1] - m[0][1]) * m[2], m[3], 2); }); }); q.ink(true); L.frost2 = q;
  if (o.low) for (var name in L) { L[name].cut(2); L[name].out = L[name].out.filter(function (d) { return d[0] < (OY + 2) * W; }); }
  return L;
}
function both(a, fan, bend, k, arm) { return { right: { a: a, fan: fan, bend: bend || 0, k: k, arm: arm }, left: { a: 180 - a, fan: -fan, bend: -(bend || 0), k: k, arm: arm } }; }
function mk(w, more) { var o = {}, k; for (k in w) o[k] = w[k]; for (k in more) o[k] = more[k]; return o; }
DEF = { head: [17, -57], yaw: 1, wide: 1, trail: 0, eye: 1 }; // what a key leaves out
var frames = [];
frames.push({ cloak: true, hang: true, eye: 0, ears: 0.5 }, { cloak: true, hang: true, eye: 0, ears: 0.55, open: 0.12 }); // hang
frames.push({ cloak: true, hang: true, eye: 0.4, ears: 0.3, open: 0.2 }, { cloak: true, hang: true, eye: 0.6, ears: 0.1, open: 0.35, shake: 1 }, { cloak: true, hang: true, eye: 1.1, ears: 0, open: 0.7, jaw: 0.3 }, { cloak: true, hang: true, eye: 1.3, ears: 0, open: 1, jaw: 1 }); // stir
function flap(rot, more) { // six keys of a wing beat: she hangs from the stroke down, and her head and feet come after her
  [-58, -40, -8, 22, 30, -22].forEach(function (a, i) { frames.push(mk(mk(both(a, [60, 78, 88, 74, 62, 70][i], [-14, -22, -18, -8, -26, -40][i], [0.95, 1, 1, 0.95, 0.85, 0.72][i]),
    { y: [3, 1, -3, -5, -2, 2][i], head: [17 + [0, 1.5, 2.5, 1, -1, -1.5][i] + rot * 14, -57 + [2.5, 3.5, 1.5, -2, -3, -0.5][i] + Math.abs(rot) * 5], tilt: [-0.08, 0, 0.1, 0.08, -0.02, -0.1][i] - rot * 0.4, wide: [0.94, 0.97, 1.05, 1.08, 1.03, 0.96][i], ears: [0.1, 0, 0, 0.12, 0.25, 0.2][i], trail: [1.5, 2.5, 0.5, -2, -2.5, 0][i] - rot * 26, rot: rot }), more || {})); });
}
flap(0); // flap
frames.push(mk(both(-14, 70, -34, 0.8), { rot: 0.14, y: 7, eye: 1.1, ears: 0.3, head: [18, -52], tuck: 0.4 }));
seq(2, function (t, i) { frames.push(mk(both(-68 - 4 * i, 52, -18, 1), { rot: -0.18, y: -2 * i, jaw: 0.6, eye: 1.4, tuck: 1 })); }); // rear
seq(2, function (t, i) { frames.push({ right: { a: -112 - 5 * i, fan: -42, bend: -10, k: 0.95 }, left: { a: 196 + 4 * i, fan: 34, bend: 14, k: 1 }, dimRight: 1, rot: 0.3, y: -7, head: [25, -50], jaw: 1, eye: 1.5, ears: 0.8, tuck: 1 }); }); // dive
seq(2, function (t, i) { frames.push(mk(both(-7 - 5 * i, 58, -9, 1), { rot: 0.1, head: [26, -46], jaw: 0.3, eye: 1.4, ears: 0.55, tuck: 1 })); }); // glide
frames.push(mk(both(-10, 74, -30, 0.9), { head: [18, -55], tilt: 0.1, eye: 1 }), mk(both(-50, 62, -34, 0.85), { head: [12, -60], tilt: -0.42, eye: 1.3, jaw: 0.1, y: -4, ears: 0.2 })); // call: a breath in
seq(2, function (t, i) { frames.push(mk(both(-24 - 4 * i, 84, -16, 1), { head: [22, -56], tilt: -0.12 + 0.05 * i, eye: 1.5, jaw: 1.35 })); }); 
frames.push({ cloak: true, eye: 1.3, ears: 0.3, open: 0.2 }, { cloak: true, eye: 1.5, ears: 1, open: 0, jaw: 0.6 }); // bell
seq(2, function (t, i) { frames.push({ cloak: true, eye: 0.45, ears: 0.8, open: 0.45 + 0.15 * i, tilt: 0.2 - 0.3 * i, jaw: 0.4 }); }); // stuck
[0.4, 0.8, 1].forEach(function (k) { frames.push(mk(both(-20 - 42 * k, 50 + 40 * k, -30 + 14 * k, 0.75 + 0.27 * k), { rot: -0.1 * k, jaw: 0.4 * k, eye: 1 + 0.4 * k, stand: true })); }); // spread
frames.push({ right: { a: -14, fan: 44, bend: -26, k: 0.95 }, left: { a: -42, fan: 46, bend: 20, k: 1 }, dimRight: 1, rot: 0.2, head: [24, -51], jaw: 1.2, eye: 1.5, stand: true, ears: 0.5 },
  { right: { a: 12, fan: 40, bend: -34, k: 0.85 }, left: { a: -8, fan: 40, bend: 16, k: 0.95 }, dimRight: 1, rot: 0.28, head: [25, -49], jaw: 0.6, eye: 1.5, stand: true, ears: 0.6 }); // wrap
seq(4, function (t, i) { var w = wave(t); frames.push(mk({ right: { a: 24 + w * 2, fan: 58, bend: -62, k: 0.42, arm: 27 }, left: { a: 156 - w * 2, fan: -58, bend: 62, k: 0.42, arm: 27 } }, { y: 5 + 1.5 * w, rot: 0.16, head: [26, -42 + w * 1.5], tilt: 0.25, jaw: 0.7 + 0.3 * w, eye: 0.5, ears: 0.75, stand: true, low: true })); }); // pant
seq(2, function (t, i) { frames.push(mk({ right: { a: -4, fan: 15, bend: 8, k: 0.8, arm: 24 }, left: { a: 171 + i * 3, fan: -9, bend: 12, k: 0.9, arm: 28 } }, { y: 26, rot: 0.12, head: [31, -38], tilt: 0.75, jaw: 0.5, eye: i ? 0 : 0.3, ears: 1, low: true })); }); // limp
// what the game used to make by leaning, squeezing and spinning one picture, drawn: leaning back and into her way, turning round, steeper dives,
// and over and over through the air
flap(-0.22); flap(0.22);
seq(3, function (t, i) { frames.push(mk(both([-30, -48, -64][i], [70, 60, 46][i], -20, 0.95), { yaw: [1, 0.5, 0.08][i], y: -i, head: [17 - i, -57 - i], ears: 0.2 * i, wide: 1 - 0.05 * i, trail: 2 * i })); }); // turn
[0, 0.3, 0.6].forEach(function (z) { frames.push({ right: { a: -112, fan: -42, bend: -10, k: 0.95 }, left: { a: 196, fan: 34, bend: 14, k: 1 }, dimRight: 1, rot: z, y: -7, head: [23 + z * 5, -52 + z * 5], tilt: 0.1 - z * 0.5, jaw: 1, eye: 1.5, ears: 0.5 + z, tuck: 1, trail: -6 - z * 12, wide: 0.94 }); }); // plunge
seq(12, function (t, i) { var w = wave(t * 2); frames.push({ right: { a: -4 + 26 * w, fan: 30, bend: 20 * w, k: 0.42, arm: 22 }, left: { a: 176 + 26 * w, fan: -28, bend: 14 * w, k: 0.45, arm: 24 }, rot: -t * 2 * PI, y: 0, head: [21 + 4 * w, -50 - 4 * w], tilt: 0.3 * w, jaw: 0.6, eye: 0.4, ears: 0.6 + 0.4 * w, trail: 7 * w }); }); // tumble
TURN = { a: 360 }; SNAP = { stand: 1, low: 1, dimRight: 1 };
frames.forEach(function (f) { for (var k in DEF) if (f[k] === undefined) f[k] = DEF[k]; });
draw(frames, pose, ["frost3", "frost2", "frost1"]);

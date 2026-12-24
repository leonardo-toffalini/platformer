// The flying squirrel: gliding on the skin between its hands and feet, up on its haunches with an acorn, asleep in its own tail, hanging from a twig; and
// what becomes of an acorn it has thrown.
// The origin is the ground under it.
var K = 0.74;
function at(a, x, y) { return sized(K, a, x, y); }
function plume(L, a, x, y, pts) {
  var q = at(a, x, y), c = curve(pts), i;
  for (i = 0; i < c.length; i += 6) { var u = c[i], n = c[Math.min(c.length - 1, i + 3)], an = Math.atan2(n[1] - u[1], n[0] - u[0]); [-1, 1].forEach(function (s) { var b = an + s * 0.95; q.limb([[u[0], u[1], 3], [u[0] + Math.cos(b) * u[2] * 1.38, u[1] + Math.sin(b) * u[2] * 1.38, 0.7]], "fur", s > 0 ? 1 : 0); }); }
  q.tube(pts, "fur", function (t, v, k) { var z = t + 0.03 * Math.sin(v * 9); return z > 0.86 ? ["cream", clamp(k + 1, 1, 5)] : (z * 5.2) % 1 > 0.72 ? ["bark", clamp(k, 1, 3)] : k + (Math.abs(v) < 0.3 ? 1 : 0); });
  q.ink(); L.stamp(q);
}
function acorn(L, a, x, y) { var q = at(a, x, y); q.body(0, 3, 6.5, 8, 0, "fur", 0, function (u, v, k) { return k + 1; }); q.limb([[0, 10, 1.4], [0, 12, 0.7]], "bark", 0); q.body(0, -3, 8, 5, 0, "bark", 0, function (u, v, k) { return v > 0.5 ? null : k; }); q.limb([[0, -7, 1.4], [-1, -11, 1]], "bark", 0); q.ink(); L.stamp(q); }
function head(L, x, y, a, asleep) {
  var q = at(a, x, y); tufts(q, -6, 3, 16, 12, 95, 190, 7, 7, "cream", -2, 3); q.ink(); L.stamp(q);
  [[-13, -15, -0.5], [2, -19, 0.15]].forEach(function (e) { q = at(a, x, y); q.body(e[0], e[1], 5.5, 10, e[2], "fur", 0, function (u, v) { return u * u + v * v < 0.4 ? ["cream", 2] : 3; }); q.ink(); L.stamp(q); });
  q = at(a, x, y); q.body(0, 0, 22, 18, 0.1, "fur", 0.1, function (u, v, k) { return v > 0.28 + 0.15 * Math.sin(u * 4) ? ["cream", clamp(k + 2, 2, 5)] : k + 1; }); q.ink(); L.stamp(q);
  q = at(a, x, y); q.body(19, 5, 7.5, 6, 0.1, "cream", 0, function (u, v, k) { return k + 1; }); q.ink(true); L.stamp(q);
  q = at(a, x, y); q.keep = true;
  if (asleep) q.line([[-1, -1], [4, 2], [9, -1]], "fur", 0);
  else { q.body(5, -2, 8, 8, 0, "cream", 0, function () { return 4; }); q.body(6, -2, 6.2, 6.6, 0, "ink", 0, function (u, v) { return v > 0.5 ? ["amber", 2] : 0; }); q.body(4, -4.5, 1.9, 1.9, 0, "cream", 0, function () { return 5; }); }
  q.body(25, 2, 2.8, 2.4, 0, "glow", 0, function () { return 0; }); q.line([[16, 10], [22, 9]], "fur", 0); L.stamp(q);
  q = at(a - 0.15, x + Math.sin(a) * 13 * K - 1, y - Math.cos(a) * 13 * K); // its cap: the cup of an acorn
  q.body(0, -3, 17, 9.5, 0, "bark", 0, function (u, v, k) { return v > 0.42 ? null : (Math.floor(u * 7 + v * 4) + Math.floor(v * 6)) % 2 ? k + 1 : k; }); q.limb([[-15, 1, 2.2], [15, 1, 2.2]], "bark", -1); q.limb([[0, -11, 2.2], [-3, -20, 1.6]], "bark", 0); q.ink(); L.stamp(q);
}
function skin(poly, top) { return function (x, y) { var e = rim(poly, x, y), rib = Math.abs(Math.sin(x * 0.09 + y * 0.02)) < 0.12 ? 1 : 0; return e < 3 ? ["fur", top ? 1 : 4] : e < 6 ? ["bark", 2] : top ? ["fur", 2 - rib] : ["cream", 3 - rib]; }; }
function limbTo(L, a, x, y, l) { var q = at(a, x, y); q.limb([[l[0], l[1], 6.5], [(l[0] + l[2]) / 2 + 4, (l[1] + l[3]) / 2, 4.5], [l[2], l[3], 3]], "fur", 0); [-4, 0, 4].forEach(function (d) { q.limb([[l[2], l[3], 1.8], [l[2] + 6, l[3] + d + 3, 1]], "cream", 0); }); q.ink(); L.stamp(q); }
function glide(L, o) {
  var w = wave(o.t), v = wave(o.t - 0.2), a = -0.06 + 0.05 * w, y = -70 + 2 * w, i;
  plume(L.tail, a, 0, y, [[-46, 2, 9], [-74, 8 + 3 * v, 16], [-104, -6 + 9 * v, 21], [-124 + 3 * v, -38 + 14 * v, 19], [-116 + 8 * v, -70 + 16 * v, 8]]);
  var far = smooth([[26, -6, 1], [56, -62 - 3 * w, 1], [10, -44 - 6 * v], [-66, -58 - 3 * w, 1], [-44, -2, 1]]), near = smooth([[28, 2, 1], [62, 52 + 3 * w, 1], [4, 36 - 7 * v], [-70, 54 + 3 * w, 1], [-46, 6, 1]]);
  sheet(L.skinFar, far, put(1, a, K, K, 0, y), skin(far, true));
  var q = at(a, 0, y); q.tube([[-52, 3, 12], [-30, 3, 20], [-8, 2, 19], [16, -3, 22], [38, -12, 16]], "fur", function (t, u, k) { return u > 0.45 ? ["cream", clamp(k + 2, 2, 5)] : Math.abs(u + 0.45) < 0.12 ? ["bark", 1] : k + 1; }); q.ink(); L.body.stamp(q);
  sheet(L.skinNear, near, put(1, a, K, K, 0, y), skin(near, false));
  [[24, 0, 62, 52 + 3 * w], [-42, 6, -70, 54 + 3 * w]].forEach(function (l) { limbTo(L.limbs, a, 0, y, l); });
  var h = at(a, 0, y).at(52, -20); head(L.head, h[0], h[1], a * 0.6 - 0.03 * v);
}
function up(L, o) { // k: 0 with the acorn at its chest .. 1 thrown
  var k = o.k, lean = -0.12 + 0.34 * k, q;
  plume(L.tail, 0, 0, 0, [[-14, -8, 10], [-44, -10, 17], [-62, -44, 21], [-50, -84 - 4 * k, 18], [-70 + 6 * k, -106, 8]]);
  q = at(0, 0, 0); q.tube([[-10, -16, 21], [-4 + 6 * lean, -36, 19], [4 + 40 * lean, -62, 15]], "fur", function (t, u, s) { return u > 0.25 ? ["cream", clamp(s + 2, 2, 5)] : Math.abs(u + 0.4) < 0.12 ? ["bark", 1] : s + 1; }); q.ink(); L.body.stamp(q);
  q = at(0, 0, 0); q.body(-6, -14, 15, 12, -0.3, "fur", 0, function (u, v, s) { return s + 1; }); q.limb([[-6, -4, 4], [16, -2, 3]], "fur", 0); q.ink(); L.limbs.stamp(q);
  var sx = 8 + 34 * lean, hands = [[[sx, -52], [22, -46], [28, -52]], [[sx, -54], [-10, -74], [-6, -100]], [[sx, -56], [26, -78], [46, -88]], [[sx, -52], [34, -50], [54, -40]]][o.i];
  head(L.head, (12 + 46 * lean) * K, -80 * K, lean * 0.6);
  q = at(0, 0, 0); q.limb(hands.map(function (p, i) { return [p[0], p[1], 5.5 - i * 1.3]; }), "fur", 0); q.ink(); (o.i ? L.nut : L.limbs).stamp(q);
  if (o.i < 2) acorn(L.nut, o.i ? -0.5 : 0, hands[2][0] * K, (hands[2][1] - (o.i ? 9 : 0)) * K); else if (o.i === 2) acorn(L.nut, 0.9, 74 * K, -90 * K);
}
function asleep(L, o) { // 110 over the ground
  function at(a, x, y) { return sized(K, a, x, y - 110); }
  var w = wave(o.t) * 1.5, q = at(0, 0, 0); q.limb([[-8, 28, 5], [-10, 2, 3]], "fur", 0); q.limb([[8, 28, 5], [10, 2, 3]], "fur", 0); q.ink(); L.body.stamp(q);
  q = at(0, 0, 0); q.body(0, 64, 32 + w, 40 + w, 0, "fur", 0); q.ink(); L.body.stamp(q);
  plume(L.tail, 0, 0, -110, [[6, 32, 9], [34 + w, 48, 14], [36 + w, 82, 17], [10, 98 + w, 17], [-20, 86 + w, 15], [-30 - w, 64, 11], [-24, 48, 6]]);
  head(L.head, -2 * K, (86 + w) * K - 110, PI - 0.35, true);
}
function sprout(L, o) { // it falls, stands in the ground, and is a small oak
  var i = o.i, q;
  if (i === 0) { acorn(L.nut, 0.5, 0, -46); return; }
  var h = [0, 14, 44, 66, 74][i], b = [0, 0.4, 1, 1.35, 1.45][i];
  q = new Part(); q.tube([[0, 2, 3.4 * b], [2, -h * 0.5, 2.6 * b], [0, -h, 1.4 * b]], "bark"); if (i > 2) { q.limb([[1, -h * 0.55, 2], [-20, -h * 0.72, 1.2]], "bark", 0); q.limb([[1, -h * 0.65, 2], [22, -h * 0.86, 1.2]], "bark", 0); } [-1, 1].forEach(function (s) { q.limb([[0, 0, 2.4], [s * 9 * b, 2, 1]], "bark", 1); }); q.ink(); L.nut.stamp(q);
  q = new Part();
  (i === 1 ? [[-5, -16, 6, 3, -0.4], [6, -17, 6, 3, 0.4]] : i === 2 ? [[-9, -44, 10, 6, -0.3], [9, -47, 10, 6, 0.3], [0, -53, 9, 6, 0]] : [[-24, -h * 0.74, 14, 8, 0], [24, -h * 0.9, 14, 8, 0], [0, -h - 3, 17, 10, 0], [-10, -h + 8, 12, 7, 0]]).forEach(function (l, n) { q.body(l[0], l[1], l[2], l[3], l[4], "moss", 0, function (u, v, k) { return hash(Math.round(u * 5 + n), Math.round(v * 4)) > 0.66 ? k + 2 : k + 1; }); });
  q.ink(); L.head.stamp(q);
}
function pose(o) { var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); }); ({ glide: glide, up: up, asleep: asleep, sprout: sprout })[o.what](L, o); return L; }
var frames = [], i;
for (i = 0; i < 6; i++) frames.push({ what: "glide", t: i / 6 });
for (i = 0; i < 4; i++) frames.push({ what: "up", i: i, k: [0, 0.05, 0.75, 1][i] });
for (i = 0; i < 4; i++) frames.push({ what: "asleep", t: i / 4 });
for (i = 0; i < 5; i++) frames.push({ what: "sprout", i: i });
draw(frames, pose);

// Dirge: a star-nosed mole who leads the singing, his face to the right; his feet at the origin. Where his nose should be a star of flesh
// opens, and light comes out of it when he sings. Hands like spades, that he conducts with. He has no eyes, and a stole of roots.
R.velvet = ["#0e0b12", "#201a26", "#372e3c", "#544856", "#786a74", "#a4949a"];
R.flesh = ["#2e1018", "#642834", "#a04a50", "#d07870", "#f0a890", "#ffdcc0"];
R.nail = ["#2a2420", "#5c5044", "#94846c", "#c8b896", "#ece0c0", "#fffbe8"];
R.root = ["#1a1210", "#3c2a20", "#664a34", "#94704c", "#c09c6c", "#e4c894"];
R.song = ["#7a2c10", "#c8581c", "#ff9438", "#ffc868", "#fff0b4", "#fffff0"];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var rot = o.rot || 0, y = o.y || 0, big = o.big || 0, q, i;
  function part() { return turned(rot, 0, -26, 0, y); }
  function nap(u, v, k) { var n = hash(Math.floor(u * 13 + v * 2), Math.floor(v * 9)); return n > 0.8 ? k + 1 : n < 0.14 ? k - 1 : k; }
  function hand(p, sh, e, h, a, dim) { // shoulder, elbow, wrist; a: where the fingers point
    p.limb([[sh[0], sh[1], 10], [e[0], e[1], 8.4], [h[0], h[1], 7]], "velvet", dim);
    var c = Math.cos(a), s = Math.sin(a); p.body(h[0] + c * 7, h[1] + s * 7, 11, 9.6, a, "flesh", 0, function (u, v, k) { return Math.abs(v * 3 - Math.round(v * 3)) < 0.14 && u > 0 ? 1 : k - dim; });
    for (var n = -2; n <= 2; n++) { var b = a + n * 0.3, x = h[0] + c * 7 + Math.cos(b) * 9, z = h[1] + s * 7 + Math.sin(b) * 9; p.limb([[x, z, 2.7], [x + Math.cos(b - n * 0.05) * 9, z + Math.sin(b - n * 0.05) * 9, 2], [x + Math.cos(b - n * 0.14) * 16, z + Math.sin(b - n * 0.14) * 16, 0.6]], "nail", dim); } }
  var A = o.arms; // near and far: [elbow, wrist, angle]
  function arm(p, a, sh, dim) { var w = part().at(sh[0], sh[1]); hand(p, w, a[0], a[1], a[2], dim); p.ink(); }
  arm(L.armFar, A[1], [16, -44], 1);
  q = L.legs; [[-20, 1], [4, 0]].forEach(function (f) { var h = part().at(f[0], -14); q.limb([[h[0], h[1], 8], [f[0] - 20 * (o.limp || 0), -4, 5]], "velvet", f[1]); for (i = -1; i < 2; i++) q.limb([[f[0] + 2 - 22 * (o.limp || 0), -3, 3], [f[0] + 13 - 45 * (o.limp || 0) + i, -2 + i * 1.6, 1]], "flesh", f[1]); }); q.ink();
  q = L.body = part(); q.limb([[-34, -14, 4], [-46, -10, 3], [-56, -16, 1.6]], "flesh", 1);
  q.body(-6, -34, 36 + big * 4, 30 + big * 6, -0.5, "velvet", -0.06, nap); q.body(12, -48, 23 + big * 3, 21 + big * 4, -0.6, "velvet", 0.08, nap);
  for (i = 0; i < 12; i++) q.line([[-34 + i * 5, -46 + Math.abs(i - 7) * 2], [-37 + i * 5, -39 + Math.abs(i - 7) * 2]], "velvet", 4);
  q.ink();
  // the stole: two long roots over his shoulders, with things that ring tied into them
  var st = part(); st.tube([[-20, -62, 3], [0, -58 - big * 3, 4.4], [18, -38, 4], [16, -16, 3], [20, -2, 1]], "root", function (t, v, k, s) { return s % 9 < 1.4 ? 0 : k; }); st.tube([[-16, -64, 3], [-8, -44, 3.6], [-12, -22, 3], [-8, -6, 1]], "root", function (t, v, k, s) { return s % 9 < 1.4 ? 0 : k; });
  [[17, -30], [17, -14], [-10, -30], [-11, -13]].forEach(function (b, n) { st.body(b[0], b[1], 3.4, 3, 0, "nail", 0); st.limb([[b[0], b[1] + 3, 1], [b[0], b[1] + 6, 0.7]], "nail", 1); if (n % 2) st.limb([[b[0] + 3, b[1], 1.2], [b[0] + 9, b[1] + 7, 0.6]], "root", 0); }); st.ink(); L.body.stamp(st);
  // head: a blind wedge, and the star
  var hd = part().at(28, -56), a = rot * 0.5 + (o.look || 0), n = o.sing || 0; hd = [hd[0] + (o.hx || 0), hd[1] + (o.hy || 0)];
  q = turned(a, 0, 0, hd[0], hd[1]); q.body(-2, 0, 21, 15.4, 0.06, "velvet", 0.3, nap); q.line([[2, -5], [6, -4], [10, -5]], "velvet", 0); q.line([[2, -4], [6, -3], [10, -4]], "velvet", 4); q.ink(); L.head.stamp(q);
  var rays = 11, sx = 19, c0 = turned(a, 0, 0, hd[0], hd[1]);
  for (i = 0; i < rays; i++) { var b = i / rays * 2 * PI + 0.2 + (o.turn || 0), l = 9 + 7 * n + (i % 2) * 2 - 4 * (o.shut || 0), ex = sx + Math.cos(b) * l * 0.62 + 3, ey = Math.sin(b) * l; c0.limb([[sx, 0, 3.4], [sx + Math.cos(b) * l * 0.3 + 2, Math.sin(b) * l * 0.55, 2.8], [ex + n * 2, ey, 1.4]], "flesh", Math.cos(b) < -0.2 ? 1 : 0); } c0.ink(); L.head.stamp(c0);
  q = turned(a, 0, 0, hd[0], hd[1]); q.keep = true; q.body(sx + 2, 0, 2.6 + 3 * n, 3 + 4.6 * n, 0, n ? "song" : "flesh", 0, function (u, v) { var d = u * u + v * v; return n ? (d < 0.3 ? 5 : d < 0.7 ? 3 : 1) : d < 0.5 ? 0 : 1; }); L.head.stamp(q);
  if (!o.nearBehind) arm(L.armNear, A[0], [6, -40], 0);
  return L;
}
var F = [], down = PI / 2;
seq(2, function (t, i) { F.push({ y: 4, arms: [[[18, -26], [28, -14 - i], down * 0.6], [[34, -30], [42, -16], down * 0.6]], look: 0.5, hy: 12 + i, shut: 1 }); });
seq(2, function (t, i) { F.push({ arms: [[[10, -26], [28, -30 - i * 2], -0.2], [[36, -36], [50, -44 - i * 3], -0.5]], sing: 0.15, hy: -i, turn: i * 0.2 }); });
seq(3, function (t, i) { F.push({ rot: -0.1, arms: [[[12, -30], [30, -44 - i * 12], -1 - i * 0.2], [[38, -52], [54, -52 + i * 10], -0.6]], sing: 0.7 + 0.15 * (i % 2), look: -0.15, turn: i * 0.25, hy: -2 - i % 2 * 2 }); });
seq(2, function (t, i) { F.push({ rot: -0.22, big: 0.6 + i * 0.7, arms: [[[-8, -22], [-2, -8], down * 1.2], [[34, -34], [32, -18], down]], sing: 0.1, look: -0.35, hx: -3 - i * 2, hy: -6 - i * 3 }); });
seq(2, function (t, i) { F.push({ rot: 0.2, arms: [[[-10, -32], [-26, -28 + i * 3], PI * 0.9], [[30, -26], [36, -12], down]], sing: 1.3 + i * 0.3, look: 0, hx: 8, hy: 2, turn: i * 0.3 }); });
seq(2, function (t, i) { F.push({ rot: -0.14, arms: [[[-4, -62 - i * 6], [4, -88 - i * 8], -down - 0.1], [[36, -72 - i * 6], [46, -92 - i * 8], -down + 0.2]], sing: 0.4 + i * 0.3, look: -0.4, hy: -4 }); });
F.push({ rot: 0.3, y: -6, arms: [[[24, -22], [30, -2], down], [[44, -26], [50, -6], down * 0.9]], sing: 0.5, look: 0.5, hx: 4, hy: 6 });
F.push({ rot: -0.2, arms: [[[-14, -60], [-24, -80], -down - 0.5], [[32, -58], [30, -82], -down - 0.2]], sing: 0.5, look: -0.05 });
F.push({ rot: 0.26, arms: [[[34, -30], [58, -16], 0.45], [[50, -38], [70, -26], 0.3]], sing: 0.9, look: 0.1, hx: 6, hy: 4 });
seq(4, function (t, i) { var w = wave(t); F.push({ rot: 0.14, y: 3 + w, arms: [[[18, -22], [30, -8], 0.5], [[40, -26], [48, -9], 0.5]], sing: 0.25, look: 0.45, hx: 3, hy: 12 + w * 2, turn: i * 0.08 }); });
seq(2, function (t, i) { F.push({ rot: -1.35, y: 0, limp: 1, arms: [[[-20, -46], [-38, -34 + i * 3], PI * 0.8], [[14, -58], [30, -62 - i * 2], -0.6]], shut: 1, look: 0.9, hx: 14, hy: 14 + i }); });
draw(F, pose);

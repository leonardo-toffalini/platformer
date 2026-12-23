// Withy: a stick bug as long as the room is high, her head up (or to the right); her feet at the origin. Bark that has healed over old
// breaks, twigs that never took leaf, and a face in a split of the wood. libs/withy.lua turns the first two for all she does lying down.
R.bark = ["#140f12", "#33262a", "#574238", "#80654a", "#aa8e62", "#d6be8c"];
R.raw = ["#4a2c1e", "#8a5a34", "#c08c50", "#e4bc78", "#f6e0a8", "#fff6d8"];
R.sap = ["#2c4418", "#5c8a24", "#98c838", "#ccee68", "#eeffb0", "#fdfff0"];
R.leaf = ["#1c1a18", "#3c4422", "#64702c", "#8e9c40", "#b8c468", "#dce4a0"];
var LONG = [0, 0.3, 0.62, 0.8, 0.93, 1];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  if (o.shoot) { var q = L.body, n = o.shoot; // a sapling, up in one push
    q.tube([[0, 4, 5], [-3 + n * 2, -22, 4], [4 - n * 3, -46, 2.6], [1, -64 - n * 3, 0.8]], "bark", function (t, v, c, s) { return hash(Math.floor(s / 4), Math.floor(v * 2 + n)) > 0.7 ? c + 1 : c; });
    [[-14, 13], [-28, -12], [-42, 10], [-52, -8]].forEach(function (b, i) { q.limb([[0, b[0], 2], [b[1] * 0.7, b[0] - 9, 1.3], [b[1], b[0] - 17, 0.6]], "bark", 0); q.body(b[1], b[0] - 18, 4, 2, b[1] > 0 ? -0.9 : -2.2, "leaf", 0.3); });
    q.limb([[0, -58, 1.4], [1, -72, 0.6]], "raw", 0); q.ink(); return L; }
  var c = curve(o.s.map(function (p, i) { return [p[0], p[1], 1]; })), N = c.length - 1;
  function on(t) { var i = clamp(Math.round(t * N), 1, N - 1), a = c[i - 1], b = c[i + 1], l = Math.sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[1] - a[1]) * (b[1] - a[1])) || 1; return { x: c[i][0], y: c[i][1], dx: (b[0] - a[0]) / l, dy: (b[1] - a[1]) / l }; }
  // legs: [where along her, foot x, foot y, bend, far]. always the three far ones first, and thigh and shin last
  o.legs.forEach(function (g, i) {
    var p = on(g[0]), far = g[4] > 0.5 ? 1 : 0, part = L[far ? "legsFar" : "legsNear"], s = far ? 1 : -1;
    var kn = knee([p.x, p.y], [g[1], g[2]], g[5] || 46, g[6] || 50, g[3]);
    part.limb([[p.x, p.y, 3], [kn[0], kn[1], 2.4]], "bark", far); part.limb([[kn[0], kn[1], 2.3], [g[1], g[2], 1.1]], "bark", far); part.body(kn[0], kn[1], 3.4, 2.8, 0, "bark", 0); part.limb([[kn[0], kn[1], 1.2], [kn[0] + 5 * clamp(g[3] * 4, -1, 1), kn[1] - 8, 0.6]], "bark", far);
    part.limb([[g[1], g[2], 0.9], [g[1] + 5, g[2] + 1, 0.6]], "bark", far);
  });
  L.legsFar.ink(); L.legsNear.ink();
  var b = L.body;
  b.tube(o.s.map(function (p, i) { return [p[0], p[1], [3.4, 8, 6.6, 9.6, 7, 5.4][i]]; }), "bark", function (t, v, k, s) {
    var ring = s % 31; if (ring < 2) return ["bark", 0]; if (ring < 5) return ["bark", clamp(k + 1, 1, 5)];
    if (Math.abs(v - 0.2 + Math.sin(s * 0.12) * 0.25) < 0.14 && t > 0.2 && t < 0.86 && Math.floor(s / 31) % 2) return ["sap", ring > 10 && ring < 24 ? 3 : 1]; // light in the old breaks
    return hash(Math.floor(s / 6), Math.floor(v * 3)) > 0.66 ? k + 1 : hash(Math.floor(s / 5), Math.floor(v * 4) + 9) > 0.8 ? k - 1 : k; });
  [[0.12, 1, 13], [0.27, -1, 17], [0.41, 1, 12], [0.52, -1, 11], [0.72, 1, 15]].forEach(function (w, i) { var p = on(w[0]), s = w[1], l = w[2], e = [p.x + p.dy * s * l + p.dx * l * 0.7, p.y - p.dx * s * l + p.dy * l * 0.7];
    b.limb([[p.x, p.y, 2.2], [e[0], e[1], 0.7]], "bark", 0); if (i % 2 === 0) b.body(e[0], e[1], 4.4, 1.9, Math.atan2(p.dy, p.dx) - s * 0.7, "leaf", 0.3); });
  b.ink();
  // her head: a long knot of wood, split, with two lights in it
  var e = on(0.995), a = Math.atan2(e.dy, e.dx) + (o.nod || 0), h = L.head, q2 = turned(a, 0, 0, e.x, e.y);
  [[-0.55, 1], [0.35, 0]].forEach(function (f, i) { q2.limb([[8, i ? 3 : -3, 1.8], [24 - i * 3, f[0] * 22, 1.3], [40, f[0] * (30 + 22 * (o.wild || 0)), 0.6]], "bark", f[1]); q2.limb([[24 - i * 3, f[0] * 22, 1], [32, f[0] * 14, 0.5]], "bark", f[1]); });
  q2.body(6, 0, 18, 9.4, 0, "bark", 0.22, function (u, v, k) { return Math.abs(Math.sin(u * 9 + v * 2)) < 0.25 ? k - 1 : k; }); q2.limb([[17, 2, 3], [23, 4, 1]], "bark", 0); q2.limb([[-6, -6, 3], [-12, -13, 0.8]], "bark", 0); q2.ink(); h.stamp(q2);
  q2 = turned(a, 0, 0, e.x, e.y); q2.keep = true;
  if (!(o.shut > 0.5)) { q2.body(6, -1.5, 5.4, 2.8, 0.2, "ink", 0, function () { return 0; }); q2.body(12.5, -0.5, 3.4, 2.2, 0.1, "ink", 0, function () { return 0; }); q2.body(6.5, -1.4, 2.7, 1.5, 0, "sap", 0, function (u, v) { return u * u + v * v < 0.35 ? 5 : 3; }); q2.body(12.8, -0.4, 1.7, 1.2, 0, "sap", 0, function () { return 4; }); }
  else q2.line([[1, -1], [6, 0], [14, -1]], "bark", 0);
  h.stamp(q2);
  return L;
}
var UP = [[0, 0], [1, -52], [-2, -104], [1, -150], [0, -182], [2, -196]], F = [];
F.push({ s: UP, shut: 1 }, { s: [[0, 0], [-2, -52], [2, -104], [-1, -150], [1, -182], [0, -197]] }); // a branch, and one that looks
[[14, 0.2], [34, 0.5], [52, 0.8]].forEach(function (k) { var b = k[0]; F.push({ s: [[-8, -2], [-b * 0.8, -40 + b * 0.1], [-b * 1.1, -84 + b * 0.35], [-b * 0.6, -122 + b * 0.6], [b * 0.1, -146 + b * 0.75], [b * 0.4, -152 + b * 0.8]], nod: k[1], wild: b > 30 ? 1 : 0, // drawn like a bow
  legs: [[0.3, -34, 0, 1, 1], [0.45, 30, 0, -1, 1], [0.35, -20, 0, 1, 0], [0.55, 44, 0, -1, 0], [0.75, 40 + b * 0.3, -40, -1, 1], [0.8, 58, -52, -1, 0]] }); });
seq(2, function (t, i) { F.push({ s: [[-62, -52 - i * 3], [-30, -66], [2, -72 - i * 2], [26, -92 - i * 2], [38, -114 - i * 3], [46, -124 - i * 3]], nod: 0.7, // on her legs
  legs: [[0.35, -48, 0, 1, 1], [0.55, 10, 0, 1, 1], [0.72, 62, 0, -1, 1], [0.4, -66, 0, 1, 0], [0.6, -8, 0, 1, 0], [0.8, 76, -2 - i * 8, -1, 0]] }); });
seq(2, function (t, i) { F.push({ s: [[-66, -30 - i], [-34, -44 - i * 3], [0, -50 - i * 4], [28, -44 - i * 4], [46, -30 - i * 3], [54, -22 - i * 3]], nod: 0.5, // worn out
  legs: [[0.35, -60, 0, 1, 1], [0.55, 4, 0, 1, 1], [0.72, 58, 0, -1, 1], [0.4, -78, 0, 1, 0], [0.6, -14, 0, 1, 0], [0.78, 74, 0, -1, 0]] }); });
F.push({ s: [[-34, -4], [-28, -46], [-4, -80], [34, -86], [66, -62], [80, -40]], nod: 0.3, wild: 1, legs: [[0.25, -58, 0, 1, 1], [0.35, -4, 0, -1, 1], [0.3, -46, 0, 1, 0], [0.42, 12, 0, -1, 0], [0.75, 98, -44, -1, 1], [0.82, 106, -20, -1, 0]] }); // the lash
F.push({ s: [[-34, -4], [-27, -44], [0, -75], [38, -74], [66, -46], [77, -22]], nod: 0.5, wild: 0.6, legs: [[0.25, -58, 0, 1, 1], [0.35, -4, 0, -1, 1], [0.3, -46, 0, 1, 0], [0.42, 12, 0, -1, 0], [0.75, 96, -30, -1, 1], [0.82, 102, -8, -1, 0]] });
seq(2, function (t, i) { F.push({ s: [[-70, -8], [-38, -20], [-6, -10], [26, -18], [52, -10], [64, -8]], shut: i, nod: 0.2, legs: [[0.3, -52, -44 - i * 4, 1, 1, 24, 26], [0.5, 6, -50, 1, 1, 24, 28], [0.7, 50, -46 + i * 4, -1, 1, 24, 26], [0.35, -34, -48, -1, 0, 24, 26], [0.55, 22, -52 + i * 3, 1, 0, 24, 28], [0.75, 66, -40, -1, 0, 24, 26]] }); }); // on her back
[0, 1, 2].forEach(function (n) { F.push({ shoot: n + 0.01 }); });
var FOLDED = [[0.58, -6, -52, 1, 1, 34, 32], [0.7, -6, -75, 1, 1, 34, 32], [0.84, -6, -103, 1, 1, 34, 32], [0.62, 6, -60, -1, 0, 34, 32], [0.76, 6, -87, -1, 0, 34, 32], [0.88, 6, -110, -1, 0, 34, 32]];
F.forEach(function (o) { if (o.s) o.legs = o.legs ? o.legs.map(function (g) { return g.concat([46, 50].slice(g.length - 5)); }).sort(function (a, b) { return b[4] - a[4]; }) : FOLDED; });
SNAP = { shoot: 1 };
draw(F, pose);

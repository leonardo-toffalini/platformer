// The Swallower: a grass snake who was given a light once, and has never been full since. Only her head is here, its middle at the origin and
// facing right, with what grows on her coils and what comes out of her at the end; her body can take any shape, so the game wraps it in
// swallower-skin.js (libs/swallower.lua). Flags and marsh marigolds have grown over her yellow collar. KIND 1: the empty skin.
R.scale = ["#0e151b", "#1c2c31", "#304a46", "#4d6a5a", "#788f70", "#b3bf92"];
R.lip = ["#2c2a2c", "#5e5648", "#8f866a", "#bcb48c", "#dcd8b0", "#f4f2d4"];
R.gum = ["#1c0812", "#3c1220", "#642030", "#8e3640", "#b85a54", "#dc8c78"];
R.husk = ["#24262a", "#464844", "#6a6a5c", "#928e78", "#b8b298", "#dcd6bc"];
R.gold = ["#5c3014", "#a4641c", "#d89428", "#f0bc40", "#fbdc78", "#fff6c8"];
R.lamp = ["#7a3a14", "#c8701c", "#ffa838", "#ffd068", "#fff0b0", "#fffff0"];
R.tongue = ["#2a0e20", "#54182c", "#8a2c3c", "#b84c50", "#dc7c74", "#f4b4a4"];
DEF.jaw = 0; TURN.a = 2 * PI;
function skin() { return KIND ? "husk" : "scale"; }
function plates(u, v, k) { // the big scales on a snake's head
  var a = Math.abs((u * 3.1 + v * 0.7 + 9) % 1 - 0.5), b = Math.abs((v * 2.3 - u * 0.5 + 9) % 1 - 0.5), n = hash(Math.floor(u * 3.1 + v * 0.7 + 9), Math.floor(v * 2.3 - u * 0.5 + 9));
  return a < 0.05 || b < 0.05 ? k - 1 : n > 0.75 ? k + 1 : k; }
function flower(p, x, y, r, n) {
  if (KIND) { p.body(x, y, r * 0.8, r * 0.6, n, "husk", 0.3); return; }
  for (var j = 0; j < 5; j++) { var b = j * 1.257 + n; p.body(x + Math.cos(b) * r * 0.62, y + Math.sin(b) * r * 0.62, r * 0.56, r * 0.46, b, "gold", 0, function (u, v, k) { return k + (u > 0.2 ? 1 : 0); }); }
  p.body(x, y, r * 0.3, r * 0.3, 0, "gold", 0, function () { return 1; }); }
function blade(p, x, y, a, l, w, dim) { var c = Math.cos(a), s = Math.sin(a); p.limb([[x, y, w], [x + c * l * 0.5, y + s * l * 0.5, w * 0.9], [x + c * l * 0.85 + s * l * 0.1, y + s * l * 0.88, w * 0.5], [x + c * l + s * l * 0.24, y + s * l + 2, 0.6]], KIND ? "husk" : "moss", dim); }
function pose(o) {
  var L = {}, i, q; LAYERS.forEach(function (n) { L[n] = new Part(); });
  if (o.small) { // what she was all along, no longer than an arm: its middle at the origin, on the ground
    var pts = []; for (i = 0; i <= 8; i++) pts.push([-44 + i * 9.5, -4 + Math.sin(i * 1.15 - o.t * 2 * PI) * 3.2 * (i < 7 ? 1 : 0.4), Math.min(4.4, 0.8 + i * 0.8)]);
    q = L.head; q.tube(pts, "scale", function (t, v, k, s, nx, ny) { return ny > 0.55 ? ["lip", 3] : s % 8 < 2 && Math.abs(v) < 0.4 ? k - 1 : k; });
    q.body(38, -7, 8.4, 5, 0, "scale", 0.2, function (u, v, k) { return v > 0.4 ? ["lip", 4] : u < -0.45 ? ["gold", k] : k; }); q.ink(); L.eye.eye(41, -9, 2, "lip", 0.3, 0, 0, 0, "scale"); return L; }
  if (o.tuft) { // what grows on her back, its foot at the origin
    q = L.crown; var n = Math.round(o.tuft), rows = [[[-30, -1.9, 34], [-23, -1.65, 46], [-16, -1.35, 30], [30, -1.3, 26]], [[26, -1.25, 38], [20, -1.6, 50], [32, -1, 26], [-32, -1.85, 24]], [[-34, -2, 22], [34, -1.15, 24], [27, -1.5, 32]]][n - 1];
    rows.forEach(function (b, j) { blade(q, b[0], 1, b[1], b[2], 3, j % 2); });
    for (i = -5; i <= 5; i++) q.body(i * 9 + hash(i, n) * 5, 1 - 2 * hash(i, n + 3), 8 + 3 * hash(i, n + 1), 5 + 2.6 * hash(i, n + 2), 0, KIND ? "husk" : "moss", 0, function (u, v, k) { return hash(Math.floor(u * 5), Math.floor(v * 4) + i) > 0.7 ? k + 1 : k; });
    if (n < 3) flower(q, n === 1 ? -21 : 19, -47, 7, n); flower(q, n * 11 - 26, -5, 4.4, n); q.ink(); return L; }
  var g = o.gape || 0, lift = -0.42 * g, drop = 0.62 * g + (o.jaw || 0), glow = o.glow || 0;
  function top() { return turned(lift, -34, 6); }
  function low() { return turned(drop, -34, 8); }
  // inside: dark, with the light of what she has swallowed at the back of it
  q = L.throat; if (g > 0.04) { var A = top().at(46, 8), B = low().at(44, 12);
    q.shape(function (x, y) { // the wedge between the jaws
      function side(p, r) { return ((r[0] - p[0]) * (y - p[1]) - (r[1] - p[1]) * (x - p[0])) / Math.sqrt((r[0] - p[0]) * (r[0] - p[0]) + (r[1] - p[1]) * (r[1] - p[1])); }
      return Math.max(-side([-40, 4], A), side([-40, 10], B), x - 40 + Math.abs(y - (A[1] + B[1]) / 2) * 0.35); }, 9, [[-40, 0], A, B], 6, "gum", function (x, y, k) {
      var d = Math.sqrt((x + 26) * (x + 26) + (y - 9) * (y - 9) * 1.6) / (16 + 42 * glow); return glow > 0.05 && d < 1 && !KIND ? ["lamp", clamp(Math.round(4.6 - d * 5), 0, 5)] : d < 1.4 ? 0 : k > 2 ? 2 : 1; });
    q.ink(); }
  if (o.tongue) { q = L.tongue = part0(drop * 0.45); var l = o.tongue, f = o.flick || 0, h = o.loll || 0; q.tube([[-14, 10, 3], [20 + 14 * l, 12, 2.8], [44 + 26 * l, 12 + f * 6 + h * 16, 2.4], [58 + 32 * l, 12 + f * 12 + h * 44, 1.8]], "tongue");
    q.limb([[58 + 32 * l, 12 + f * 12 + h * 44, 1.6], [70 + 36 * l - h * 16, 4 + f * 14 + h * 66, 0.7]], "tongue"); q.limb([[58 + 32 * l, 12 + f * 12 + h * 44, 1.6], [72 + 36 * l - h * 24, 17 + f * 16 + h * 58, 0.7]], "tongue"); q.ink(); }
  function part0(a) { return turned(a, -34, 8); }
  // below: a long jaw, and the pouch behind it where a light sits before it goes down
  q = L.jaw = low(); var sw = o.swell || 0;
  q.tube([[-60, 8, 19], [-40, 13 + sw * 5, 18 + sw * 9], [-14, 17 + sw * 5, 13 + sw * 8], [18, 17, 8.4], [46, 14, 8], [58, 12, 6]], KIND ? "husk" : "lip", function (t, v, k, s, nx, ny) {
    var c = 1 - Math.sqrt(Math.pow((t - 0.26) / 0.2, 2) + v * v); if (glow > 0.1 && sw > 0 && c > 0 && !KIND) return ["lamp", clamp(Math.round(c * 5 * glow + 0.6), 0, 5)];
    return s % 11 < 1.6 ? k - 1 : v < -0.3 && t < 0.5 ? [skin(), k] : k; });
  if (g > 0.12) for (i = 0; i < 4; i++) q.limb([[52 - i * 11, 9 + i * 0.7, 1.7], [47 - i * 11, 1 + i, 0.6]], "thorn");
  q.ink();
  // above: skull, brow and the lip
  q = L.head = top();
  q.tube([[-74, 2, 24], [-52, -2, 28], [-26, -5, 30], [2, -5, 27], [28, -3, 22], [48, 0, 17], [58, 1, 13.5]], skin(), function (t, v, k, s, nx, ny) {
    if (ny > 0.52 && t > 0.2) return [KIND ? "husk" : "lip", clamp(k + 1 - ((s + 3) % 13 < 1.7 ? 2 : 0), 0, 5)];
    if (ny > 0.4 && t > 0.2) return 0;
    if (t < 0.2 && !KIND && ny > -0.75) return ["gold", clamp(k - 2 + (hash(Math.floor(s / 4), Math.floor(v * 5)) > 0.6 ? 1 : 0), 0, 3)];
    return plates(t * 2.6, v, k); });
  q.limb([[-16, -29, 3], [4, -27, 4.6], [22, -21, 3]], skin()); [[62, -4], [63, -4], [62, -3], [63, -3]].forEach(function (d) { q.dot(d[0], d[1], "ink", 0); }); // brow, nostril
  if (KIND) q.body(12, -11, 9, 7, 0.1, "ink", 0, function () { return 0; });
  if (g > 0.12) [[56, 26, 3], [42, 11, 1.8], [30, 9, 1.6], [18, 8, 1.4], [6, 7, 1.2]].forEach(function (f, j) { q.limb([[f[0], 14 + j * 1.4, f[2]], [f[0] - 2, 14 + j + f[1] * 0.5, f[2] * 0.8], [f[0] - 7, 14 + j + f[1], 0.6]], "thorn"); });
  q.ink();
  if (!KIND) { q = L.eye = top(); q.eye(12, -11, 9, "amber", o.look == null ? 0.7 : o.look, o.down || 0, 0.18 + (o.lid || 0) * 0.82, 0, "scale"); q.limb([[-2, -20 - 3 * (1 - (o.angry || 0)), 2.4], [14, -21 + 3 * (o.angry || 0), 2.8], [26, -14 + 5 * (o.angry || 0), 1.4]], "scale", -1); }
  // the collar: flags and marigolds, that stand up when she does
  q = L.crown = top(); var b = o.bristle || 0;
  [[-66, 2.15, 40], [-58, 1.95, 56], [-50, 1.8, 44], [-42, 2.05, 34], [-70, 2.5, 30]].forEach(function (c, j) { blade(q, c[0], -20 + Math.abs(j - 2) * 2, -PI + (PI - c[1]) * (0.62 + 0.55 * b) + 0.05 * wave((o.sway || 0) + j * 0.2), c[2] * (1 + 0.12 * b), 3.6, j % 2); });
  q.ink(); q = L.bloom = top();
  [[-60, -22, 9], [-45, -27, 7.4], [-74, -10, 8], [-57, -5, 7], [-70, 6, 8.4], [-54, 11, 7.6], [-66, 21, 6.6], [-34, -31, 5]].forEach(function (c, j) { flower(q, c[0], c[1], c[2] * (1 + 0.1 * b), j * 0.9); });
  q.ink(); return L;
}
var F = [];
seq(2, function (t, i) { F.push({ gape: 0.03 * i, bristle: 0.1 * i, look: 0.6, sway: t }); });
seq(4, function (t, i) { F.push({ gape: 0.06, tongue: [0.3, 1, 1, 0.5][i], flick: [0, -1, 1, 0][i], look: 0.8, bristle: 0.15, sway: t }); });
seq(3, function (t, i) { F.push({ gape: 0.1 * i, swell: i / 2, glow: i / 2, bristle: 0.3 + 0.35 * i, angry: i / 2, look: 0.9, down: 0.3, lid: 0.12 * i }); });
seq(3, function (t, i) { F.push({ gape: 0.2 + 0.4 * i, glow: 0.3 + 0.35 * i, look: 0.7, down: 0.4, bristle: 0.3 + 0.1 * i }); });
seq(2, function (t, i) { F.push({ gape: 0.95 - 0.1 * i, glow: 0.4, bristle: -0.5, angry: 1, look: 1, lid: 0.15 }); });
seq(2, function (t, i) { F.push({ gape: 0.14 + 0.1 * i, jaw: 0.03 * i, tongue: 0.4, loll: 0.2 + 0.1 * i, lid: 0.45 - 0.1 * i, look: -0.2, bristle: -0.2, down: 0.4 }); });
seq(2, function (t, i) { F.push({ gape: 0.42 + 0.06 * i, tongue: 0.7, loll: -0.7 - 0.12 * i, lid: 0.1, look: 0.9 - 1.5 * i, down: -0.8, bristle: -0.4 }); });
seq(3, function (t, i) { F.push({ gape: 0.5 + 0.25 * i, swell: 1 - 0.4 * i, glow: 1, lid: 0.7, look: 0.4, bristle: 0.2 * i }); });
seq(4, function (t) { F.push({ small: 1, t: t }); });
seq(3, function (t, i) { F.push({ tuft: i + 1 }); });
draw(F, pose, null, 2);

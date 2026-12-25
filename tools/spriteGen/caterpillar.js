// The spiky caterpillar: a fat ringed grub with a small hard head, one pincer and tiny bone thorns (libs/caterpillar.lua). Its walk is one
// inching step: the front claws hold while its tail is pulled up under it and its back arches, then the tail holds and the front reaches out
// until it lies flat. Its head stays put in the cell: how far it has come in each picture is STEP in the game's file.
R.bone = ["#3c3040", "#80706c", "#bca890", "#e4d4b4", "#f8f0d8", "#ffffff"];
R.skin = ["#3a2c34", "#685450", "#988068", "#c4ac84", "#e4d0a4", "#f8ecc8"];
R.jade = ["#16304c", "#28607c", "#3c9494", "#6cc4a4", "#b0e8bc", "#ffffff"];
R.horn = ["#3a1826", "#7c3a28", "#bc6c30", "#e8a848", "#fcdc8c", "#fffbe0"];
R.head = ["#300c20", "#702020", "#b44420", "#ec8028", "#ffc058", "#fff4d0"];
R.gold = ["#4c2024", "#94482c", "#d88828", "#f8bc38", "#ffe878", "#ffffff"];
// a thorn, drawn as a sharp triangle: a = 0 straight up, to the right above 0; w: half its foot
function spike(p, x, y, a, len, w, ramp) {
  var dx = Math.sin(a), dy = -Math.cos(a), nx = -dy, ny = dx, m = len + w + 1;
  for (var yy = Math.floor(y - m); yy <= y + m; yy++) for (var xx = Math.floor(x - m); xx <= x + m; xx++) {
    var t = ((xx - x) * dx + (yy - y) * dy) / len, v = (xx - x) * nx + (yy - y) * ny, r = Math.max(0.52, w * (1 - t * 1.02));
    if (t < -0.15 || t > 1 || Math.abs(v) > r) continue;
    p.set(xx, yy, ramp, t > 0.8 ? 5 : t > 0.45 ? (v < 0.4 ? 4 : 3) : t > 0.22 ? (v < 0.2 ? 3 : 2) : (v < 0 ? 2 : 1));
  }
}

// little claws under a body, at these x: on the ground they stand, higher up they hang. lean: how far their tips point forward
function hang(f, b, xs, claw, len, lean) {
  xs.forEach(function (x) { for (var y = 0; y > -40; y--) if (b.r[(y + OY) * W + x + OX]) break;
    var l = Math.min(len, -y); [0, 1].forEach(function (c) { f.dot(x + c, y, claw, 2 - c); if (y < 0) f.dot(x + c, y + 1, claw, 3 - c); }); // two wide where they grow, then a point
    for (var k = 2; k <= l && y + k <= 0; k++) f.dot(x + (k > 2 ? 1 : 0) + Math.round(lean * k), y + k, claw, k === l || y + k === 0 ? 5 : 4); });
}
// its body along points [x, y, r]: n fat folds from the tail to the front, each lapping over the one behind it, wide half as long as they are thick.
// round (0 to 1, lying flat): every fold then bulges with a shine of its own. Gives where each fold sits and which way it leans
function folds(b, P, n, wide, round) {
  var last = P.length - 1, D = [], i;
  function pt(t) { t = clamp(t, 0, 0.9999) * last; var k = Math.floor(t), u = t - k, a = P[Math.max(0, k - 1)], c = P[k], d = P[k + 1], e = P[Math.min(last, k + 2)]; return [0, 1, 2].map(function (m) { return 0.5 * (2 * c[m] + (d[m] - a[m]) * u + (2 * a[m] - 5 * c[m] + 4 * d[m] - e[m]) * u * u + (3 * c[m] - a[m] - 3 * d[m] + e[m]) * u * u * u); }); }
  for (i = 0; i < n; i++) {
    var t = i / (n - 1), q = pt(t), s = pt(t - 0.03), e = pt(t + 0.03), a = Math.atan2(e[1] - s[1], e[0] - s[0]), rx = i === 0 ? q[2] * 0.8 : wide;
    if (i) b.body(q[0], q[1], rx + 1.1, q[2] + 0.3, a, "jade", 0, function (u, v, k, nx, ny) { return ny > 0.2 ? 0 : 1; }); // the fold's shadow
    b.body(q[0], q[1], rx, q[2] + (i ? 0.6 : 0), a, "jade", 0, function (u, v, k, nx, ny) {
      if (round > 0.3 && i && ny <= 0.1) { if (v < -0.55 && v > -0.8 && u > -0.75 && u < 0) return 5; if (v < -0.38 && v > -0.92 && u < 0.35) return 4; return v < -0.12 ? 3 : 2; }
      if (v > 0.3) return ["skin", clamp(k + 1, 1, 4)]; // the belly
      if (ny > 0.1) return nx < 0.25 && ny < 0.75 ? 2 : Math.min(k, 2) || 1;
      if (u < -0.05 && u > -0.75 && v < -0.5 && v > -0.72) return 5;
      if (u < 0.2 && v < -0.35 && v > -0.85) return Math.max(3, k + 1 > 4 ? 4 : k + 1);
      return v > 0.55 ? 1 : v > 0 ? 2 : Math.max(2, k);
    });
    D.push([q, a]);
  }
  for (i = OY * W; i < W * H; i++) b.r[i] = undefined; // flat on the ground
  b.ink(); return D;
}
// the head and its pincer, pixel by pixel: the step of the ramp each one takes
var HEAD = [
    "...33333.....",
    ".334443332...",
    "3345544333...",
    "33454433332..",
    "334443333322.",
    "3333333333322",
    "2333333333322",
    "2233333332221",
    ".223333222211",
    "..2222221111.",
    "....21111...."];
var HOOK = [
    ".....5...",
    "......4..",
    "......44.",
    "......344",
    "122..344.",
    "2333344..",
    ".22223..."];
var EYE = [".##.", "##3#", "####", ".##."]; // a dark bead with a speck of gold
var NOD = 21, NECK = [10, -10]; // how far its head tips down in the arch, in degrees, and what it turns around
function nodded(x, y, a) { var c = Math.cos(a), n = Math.sin(a), dx = x - NECK[0], dy = y - NECK[1]; return [NECK[0] + dx * c - dy * n, NECK[1] + dx * n + dy * c]; }
// rows with their corner at x0, y0, tipped by a: every pixel takes the step that most of it lies on, so that nothing gets ragged
function tipped(p, x0, y0, lift, ramp, rows, a) {
  var N = 5, x, y, i;
  for (y = -30; y <= 0; y++) for (x = 0; x < 34; x++) {
    var n = {}, all = 0, best = -1;
    for (i = 0; i < N * N; i++) { var q = nodded(x + (i % N + 0.5) / N - 0.5, y + (Math.floor(i / N) + 0.5) / N - 0.5, -a), r = rows[Math.round(q[1]) - y0], c = r && r[Math.round(q[0]) - x0]; if (c && c !== ".") { n[c] = (n[c] || 0) + 1; all++; } }
    if (all * 2 < N * N) continue;
    for (var s in n) if (best < 0 || n[s] > n[best]) best = s;
    p.dot(x, y + lift, ramp, +best);
  }
  p.ink();
}
// its back, lying flat and arched, from the tail to the neck
var FLAT = [[-25, -7.6, 6.6], [-16.6, -9, 8], [-8.2, -9.6, 8.6], [0.2, -9.6, 7.8], [8.5, -9.4, 5.8]];
var ARCHED = [[-11, -6.5, 6], [-13, -14, 7.2], [-5, -19.5, 8], [4, -17.5, 7.6], [8.5, -11, 5.8]];
var THORNS = [1.8, 3.5, 5.2, 7]; // the folds they grow between
// a: how far it is arched, 0 to 1. reach: it is letting go in front instead of pulling up its tail. t: how far through that half
function pose(o) {
  var L = {}, a = o.a, t = o.t, mid = Math.sin(a * PI);
  LAYERS.forEach(function (n) { L[n] = new Part(); L[n].keep = true; });
  var P = FLAT.map(function (f, i) { return [0, 1, 2].map(function (c) { return f[c] + (ARCHED[i][c] - f[c]) * a; }); });
  P[1][1] += mid * (o.reach ? 2 : -2.2); P[3][1] += mid * (o.reach ? -1.2 : 1.6); // the hump rises at the tail and sinks away at the front
  var lift = Math.round(o.reach ? -2 * Math.sin(t * PI) + 1 - a : 1 - a); // the head is raised while it reaches
  P[4][1] += lift - (1 - a); P[3][1] += lift * 0.3;
  var D = folds(L.body, P, 9, 4.4 - 1.3 * (1 - a), 1 - a);
  hang(L.claws, L.body, [0, 3, 6], "horn", 4, o.reach ? 0.45 * Math.sin(t * PI) : -0.3 * mid); L.claws.ink();
  THORNS.forEach(function (f) {
    var i = Math.floor(f), u = f - i, A = D[i], B = D[Math.min(i + 1, D.length - 1)], q = [0, 1, 2].map(function (c) { return A[0][c] * (1 - u) + B[0][c] * u; }), lean = A[1] * (1 - u) + B[1] * u;
    if (Math.abs(lean) < 0.16) lean = 0;
    spike(L.thorns, Math.round(q[0] + Math.sin(lean) * (q[2] - 0.6)), Math.round(q[1] - Math.cos(lean) * (q[2] - 0.6)), lean, 5.8, 1.6, "bone");
  }); L.thorns.ink();
  var nod = NOD * a * PI / 180, e = nodded(16, -10, nod);
  tipped(L.head, 8, -15, lift, "head", HEAD, nod);
  EYE.forEach(function (r, y) { for (var x = 0; x < r.length; x++) if (r[x] !== ".") L.eye.dot(Math.round(e[0]) - 2 + x, Math.round(e[1]) - 2 + lift + y, r[x] === "#" ? "ink" : "gold", r[x] === "#" ? 0 : +r[x]); });
  tipped(L.pincer, 17, -11, lift, "bone", HOOK, nod);
  return L;
}
var PULL = [0, 0, 1, 4, 7, 10, 13, 14], frames = []; // how far its tail has come up to its head, of 14 pixels
PULL.forEach(function (d, i) { frames.push({ a: d / 14, t: i / 7 }); });
PULL.forEach(function (d, i) { frames.push({ a: 1 - d / 14, t: i / 7, reach: true }); });
draw(frames, pose);

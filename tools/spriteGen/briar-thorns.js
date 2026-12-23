// What Briar throws and grows (libs/briar.lua): a thorn in flight, the shoots in the floor (their foot at the origin) from a tip to full
// flower, and what she has hung up on the walls of her room.
R.cane = ["#1a0d14", "#3a1a22", "#612a2c", "#8c4238", "#b9684a", "#e29c6c"];
R.spine = ["#3c1420", "#7c2430", "#b83c3c", "#e06a50", "#f8a878", "#ffe0b8"];
R.petal = ["#3a0a20", "#8a1c3c", "#cc3a50", "#f0707a", "#ffb0a8", "#fff0e0"];
R.cloth = ["#1c1a26", "#34364a", "#54586c", "#7c8290", "#a8aeb0", "#d8dcd4"];
function pose(o) {
  var p = new Part(), i, q;
  if (o.thorn) { p.tube([[-20, 0, 2.6], [0, -1, 3.8], [21, 0, 0.6]], "spine", function (t, v, k) { return t < 0.18 ? ["cane", k] : v < -0.3 ? k + 1 : k; }); p.limb([[-12, -2, 1.4], [-18, -8, 0.5]], "spine", 0); p.limb([[-10, 2, 1.4], [-16, 7, 0.5]], "spine", 1); p.ink(); }
  else if (o.shoot) { var n = o.shoot, tall = 32 * n, open = clamp((n - 0.6) / 0.4, 0, 1); // canes that cross, with thorns, and a flower at full height
    [[-14, -9, 0.7], [-4, 3, 1], [6, 13, 0.85], [15, 8, 0.6]].forEach(function (a, j) { var h = tall * a[2]; p.tube([[a[0], 4, 2.6], [a[0] + (a[1] - a[0]) * 0.5 + 3, -h * 0.55, 2], [a[1], -h, 0.6]], "cane"); for (i = 1; i < 4 && n > 0.4; i++) { var y = -h * i / 4, x = a[0] + (a[1] - a[0]) * i / 4 + 2, s = (i + j) % 2 ? 1 : -1; p.limb([[x, y, 1.4], [x + s * 6, y - 3, 0.5]], "spine", 0); } }); p.ink();
    if (open > 0) { q = new Part(); [[3, -33, 4], [13, -27, 3], [-9, -22, 3]].forEach(function (a) { a = [a[0], a[1] * n, a[2] * (0.4 + 0.6 * open)]; for (i = 0; i < 5; i++) { var t = i / 5 * 2 * PI; q.body(a[0] + Math.cos(t) * a[2] * 0.8, a[1] + Math.sin(t) * a[2] * 0.7, a[2] * 0.7, a[2] * 0.55, t, "petal", 0, function (u, v, k) { return k + 1; }); } q.body(a[0], a[1], 1.6, 1.4, 0, "glow", 0, function () { return 4; }); }); q.ink(); p.stamp(q); } }
  else { // hung: a thorn in the wall, and on it a rag, a broken lantern pod, a small wooden shoe
    p.limb([[0, -20, 2.6], [5, -9, 0.7]], "spine", 1); p.ink(); q = new Part();
    if (o.hung === 1) q.shape(function (x, y) { return Math.max(Math.abs(x - 3 - Math.sin(y * 0.2) * 2) - 5 - (y + 12) * 0.22, -(y + 13), y - 13 - 3 * Math.sin(x * 1.3)); }, 4, [[-10, -13], [16, 14]], 2, "cloth", function (x, y, k) { return (x + 40) % 5 < 1 ? k - 1 : k; });
    if (o.hung === 2) { q.limb([[4, -11, 0.8], [4, -5, 0.8]], "reed", 1); q.body(4, 4, 8, 9, 0, "reed", 0, function (u, v, k) { return Math.abs(u) < 0.18 || Math.abs(Math.abs(u) - 0.7) < 0.12 ? 1 : u > 0.2 && v > -0.2 ? null : k; }); }
    if (o.hung === 3) { q.limb([[4, -11, 0.8], [2, -3, 0.8]], "cloth", 1); q.body(5, 2, 10, 5, 0.35, "soil", 0.2, function (u, v, k) { return u < -0.2 && v < -0.1 ? ["ink", 0] : k + 1; }); }
    q.ink(); p.stamp(q); }
  return { thorn: p };
}
SNAP = { hung: 1 };
draw([{ thorn: 1 }, { shoot: 0.05 }, { shoot: 0.22 }, { shoot: 0.65 }, { shoot: 1 }, { hung: 1 }, { hung: 2 }, { hung: 3 }], pose);

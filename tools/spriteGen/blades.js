// What hurts and moves (libs/blade.lua): a lash from a floor and from a ceiling, a reaper in brown and in grey wood, stakes,
// a horned chestnut and a teasel. Everything that hurts ends in pale points, the only thing here that does.
R.cane = ["#1a0e16", "#3a1c22", "#5e3028", "#844a34", "#b07048", "#e0a870"];
R.ember = ["#3a1020", "#6a1a28", "#a42c30", "#d85038", "#f88850", "#ffc880"];
R.hook = ["#4a3438", "#a88c74", "#e4d2ac", "#f8ecc8", "#fffae8", "#ffffff"];
R.nut = ["#160e1c", "#2c1c30", "#483046", "#6c4a5c", "#98707c", "#d0a8a8"];
// a skin: the cane and where its spines sit, how the lash is built, the reaper's wood, the chestnut, the head on a stalk
var SKINS = NAME !== "blades-wilds" ? [{ cane: "cane", seat: "ember", woods: ["bark", "grey"], nut: "nut", heads: ["oak", "willow"] }] : [
  { cane: "wine", seat: "wine", woods: ["wine"], nut: "wine", heads: ["vine"] },
  { cane: "grass", seat: "grass", leafy: true, woods: ["straws"], nut: "grass", burr: true, heads: ["grass"], thistle: true },
  { cane: "rush", seat: "rush", saw: true, woods: ["reed"], nut: "nut", heads: ["rush"], round: true }], SKIN;
var DEG = PI / 180;
function spine(p, x, y, a, len, r, bend, seat) { // curved, broad at its foot
  var b = a + (bend || 0), mx = x + Math.cos(a) * len * 0.55, my = y + Math.sin(a) * len * 0.55;
  p.limb([[x, y, r], [mx, my, r * 0.65], [mx + Math.cos(b) * len * 0.5, my + Math.sin(b) * len * 0.5, 0.4]], "hook", 0);
  if (seat) { p.set(x, y, seat, 3); p.set(x + 1, y, seat, 2); }
}
function lash(k, up) { return function (L) { // k: lying, drawn back, then seven pictures of the blow, from right to left
  var deg = [78, 88, 72, 48, 20, -10, -40, -64, -78][k], bend = [0.1, 0.5, 0.55, 0.75, 0.8, 0.75, 0.6, 0.35, -0.1][k];
  var c = L.wood = new Part(), h = L.edge = new Part(), g = L.back = new Part(), pts = [], n = 20, i, x = 0, y = 6;
  // the tip is where the game says; the cane trails behind it on the way
  var tx = Math.sin(deg * DEG) * 97, ty = -Math.cos(deg * DEG) * 97;
  for (i = 0; i <= n; i++) { var t = i / n, off = Math.sin(PI * t) * bend * -14 * (k > 1 && k < 8 ? -1 : 1);
    pts.push([tx * t + Math.cos(deg * DEG) * off, 5 * (1 - t) + ty * t + Math.sin(deg * DEG) * off, 4.2 * (1 - t) + 1.3]); }
  if (!up) pts.forEach(function (q) { q[1] = -q[1]; });
  if (SKIN.saw) pts.forEach(function (q, i) { q[2] = 5.4 * Math.pow(1 - i / n, 0.6) + 1; });
  c.limb(pts, SKIN.cane, 0);
  for (i = 3; i < n; i++) { var a = Math.atan2(pts[i][1] - pts[i - 1][1], pts[i][0] - pts[i - 1][0]), s = i % 2 ? 1 : -1;
    if (SKIN.saw) [-1, 1].forEach(function (d) { h.limb([[pts[i][0] + Math.cos(a + d * 1.5) * 3, pts[i][1] + Math.sin(a + d * 1.5) * 3, 1.6], [pts[i][0] + Math.cos(a + d * 0.9) * 8, pts[i][1] + Math.sin(a + d * 0.9) * 8, 0.4]], "hook", d > 0 ? 1 : 0); }); // sedge: a saw on both edges
    else spine(h, pts[i][0], pts[i][1], a + s * 1.0, 7 + hash(i, 3) * 4 + (SKIN.leafy ? 3 : 0), 1.6, -s * 0.5, SKIN.seat);
    if (SKIN.leafy && i % 3 === 0) c.leaf(pts[i][0], pts[i][1], a - s * 0.9, 13, 3.4, "grass", 1); }
  var e = pts[n], ea = Math.atan2(e[1] - pts[n - 1][1], e[0] - pts[n - 1][0]); spine(h, e[0], e[1], ea, 11, 1.9, 0.5, SKIN.seat);
  [-9, 8].forEach(function (d, i) { g.limb([[d, up ? 10 : -10, 3.4], [d * 0.5, up ? -2 : 2, 3], [0, up ? -9 : 9, 2]], SKIN.cane, 1); }); g.ink();
  if (k > 2 && k < 8) for (i = 6; i <= n; i += 1) { var q = pts[i], w = 5 + i * 0.7; // the air it cuts
    for (var j = 3; j < w; j++) if ((i + j) % 2 === 0) g.set(q[0] + Math.cos(deg * DEG) * j, q[1] + (up ? 1 : -1) * Math.sin(deg * DEG) * j, "hook", 1); }
  c.ink(); h.ink();
}; }
function reaper(deg, wood) { return function (L) { // a bough torn off along the grain: heavy above, and below it the split edge, thin and uneven
  var A = -deg * DEG, b = L.wood = new Part().turn(A, 0, 0), e = L.edge = new Part().turn(A, 0, 0), t = L.back = new Part().turn(A, 0, 0), x, y;
  for (x = -42; x <= 40; x += 0.5) { var u = x / 41, under = 33 - Math.pow(Math.abs(u), 1.7) * 25 + (hash(Math.floor(x / 5), 4) - 0.5) * 3.5, over = 5 - Math.pow(Math.abs(u), 2) * 7 + (x > 0 ? 2 : 0), edge = under - 6 * (1 - Math.abs(u) * 0.5);
    for (y = over; y <= under; y += 0.5) {
      if (y > edge - (Math.floor(x / 3) % 2) * 2) e.dot(x, y, "hook", y > under - 2 ? 4 : y > under - 4 ? 2 : 1);
      else b.dot(x, y, wood, Math.floor(y * 0.55 + Math.sin(x * 0.13) * 2.2) % 3 === 0 ? 1 : y < over + 3 ? 4 : y < over + 9 ? 3 : 2);
    } }
  [[-29, 21, 2.2, 13], [-12, 30, 1.8, 11], [9, 31, 1.3, 14], [27, 23, 0.9, 12]].forEach(function (q) { var at = e.at(q[0], q[1]); // the few thorns it grew
    spine2(e, at[0], at[1], q[2] + A, q[3]); });
  t.limb([[-15, -11, 2.4], [-5, 2, 3.4], [-1, 10, 3]], SKIN.cane, 0); t.limb([[-1, -34, 1.8], [2, -12, 2.4], [6, 4, 3.4]], "reed", 1); t.limb([[17, -9, 1.2], [9, 1, 2.6]], SKIN.cane, 1);
  b.limb([[-6, 3, 2.4], [-3, 13, 2.4], [-7, 22, 1.8]], SKIN.cane, 0); b.limb([[8, 2, 2.2], [5, 12, 2.2], [9, 21, 1.6]], SKIN.cane, 1);
  t.ink(); e.ink(); b.ink();
}; }
function spine2(p, x, y, a, len) { p.limb([[x, y, 2.4], [x + Math.cos(a) * len, y + Math.sin(a) * len, 0.4]], "hook", 0, true); }
function stakes(k, v) { return function (L) { // roots with sharpened ends. k: only the tips, trembling, halfway, all the way out; or how many pixels
  var tall = k > 3 ? k : [14, 17, 29, 47][k], w = L.wood = new Part(), e = L.edge = new Part(), g = L.back = new Part();
  [[-10, 0.78, -9], [1, 1, 5], [11, 0.66, 8], [-4, 0.56, -13], [7, 0.86, 13]].forEach(function (s, i) {
    if (v) s = [-s[0] + 2, s[1] * (i === 0 ? 1.15 : 1), -s[2]];
    var far = i > 2, p = far ? g : w, top = tall * s[1], n = 20, q = [];
    for (var j = 0; j <= n; j++) { var t = j / n, d = 54 * (1 - t); // d: how far below its point
      q.push([s[0] + s[2] * Math.pow(t, 2.2) * 0.8 + Math.sin(d * 0.16 + i) * 0.8, -top + d, (far ? 3.6 : 4.6) * Math.pow(1 - t, 0.62) + 0.3]); }
    p.limb(q.slice(0, 14), SKIN.cane, far ? 1 : 0);
    (far ? g : e).limb(q.slice(12), "hook", far ? 1 : 0);
    if (!far) { p.limb(q.slice(11, 14), SKIN.cane, 0); [8, 10].forEach(function (j) { w.line([[q[j][0] - 2, q[j][1]], [q[j][0] + 1, q[j][1] + 2]], SKIN.cane, 1); }); }
  });
  g.ink(); w.ink(); e.ink();
}; }
function nut(k) { return function (L) { // a water chestnut, black and horned: 0 whole, 1 stuck, 2 in pieces, 3 and 4 growing
  var b = L.wood = new Part(), e = L.edge = new Part(), g = L.back = new Part(), z = [1, 1, 1, 0.4, 0.7][k], i;
  if (k === 2) { for (i = 0; i < 6; i++) { var a = PI + i * PI / 5, d = 9 + hash(i, 2) * 9, p = i % 2 ? b : e; p.limb([[Math.cos(a) * d, Math.sin(a) * d * 0.7 + 2, 3.4], [Math.cos(a) * (d + 6), Math.sin(a) * (d + 6) * 0.7 + 4, 0.6]], i % 2 ? SKIN.nut : "hook", 0); } b.ink(); e.ink(); return; }
  if (SKIN.burr) { // a burr: hooks all round
    for (i = 0; i < 17; i++) { var a = i / 17 * 2 * PI, h = (15 + hash(i, 3) * 4) * z, c = Math.cos(a), d = Math.sin(a); e.limb([[c * 7 * z, 1 + d * 7 * z, 1.7 * z], [c * h, 1 + d * h, 0.8], [c * h - d * 3, 1 + d * h + c * 3, 0.4]], "hook", d > 0.3 ? 1 : 0); }
    b.body(0, 1, 9 * z, 9 * z, 0, "straws", 0, function (u, v, k) { return (Math.round(u * 5) + Math.round(v * 5)) % 2 ? Math.max(0, k - 1) : k; });
  } else [-1, 1].forEach(function (s) { // two great horns, out and then down, and a small one under each
    b.limb([[s * 4 * z, -2 * z, 5.5 * z], [s * 13 * z, -5 * z, 4 * z], [s * 19 * z, -1 * z, 2.8 * z]], SKIN.nut, s > 0 ? 1 : 0);
    e.limb([[s * 18 * z, -2 * z, 2.6 * z], [s * 21 * z, 5 * z, 1.8 * z], [s * 18 * z, 14 * z, 0.4]], "hook", 0);
    e.limb([[s * 6 * z, 6 * z, 2.4 * z], [s * 8 * z, 12 * z, 1.4 * z], [s * 6 * z, 18 * z, 0.4]], "hook", s > 0 ? 1 : 0);
  });
  if (!SKIN.burr) { b.body(0, 1 * z, 9 * z, 10 * z, 0, SKIN.nut, 0); b.limb([[0, -7 * z, 3.4 * z], [0, 9 * z, 1.6 * z]], SKIN.nut, -1);
  b.line([[-4 * z, -5 * z], [-5 * z, 6 * z]], SKIN.nut, 1); b.line([[4 * z, -5 * z], [5 * z, 6 * z]], SKIN.nut, 0); }
  if (k !== 1) { g.limb([[0, -16 * z, 1.4], [0, -6 * z, 2.2]], "reed", 1); g.leaf(-1, -11 * z, PI + 0.4, 9 * z, 2.2, "oak", 1); g.leaf(1, -11 * z, -0.4, 9 * z, 2.2, "oak", 1); g.ink(); }
  e.ink(); b.ink();
}; }
function teasel(leaf) { return function (L) { // last year's: a dry egg-shaped head, all its spines raised, in a cage of long bracts
  var b = L.wood = new Part(), e = L.edge = new Part(), g = L.back = new Part(), i, j;
  g.limb([[0, 10, 2.4], [1, 26, 2.2], [0, 44, 1.8]], leaf, 1); for (i = 0; i < 4; i++) g.set(i % 2 ? 4 : -3, 21 + i * 5, "hook", 2);
  [[-1, 20, 27], [1, 21, 24], [-1, 12, 31], [1, 13, 33]].forEach(function (q) { e.limb([[0, 12, 2.2], [q[0] * q[1] * 0.75, 11, 1.8], [q[0] * q[1], 2, 1.3], [q[0] * (q[1] - 3), 12 - q[2], 0.4]], "hook", 1); });
  for (j = 0; j < 6; j++) for (i = -2; i <= 2; i++) { // rows of short spines, pointing up and out
    var y = 9 - j * 4.4, half = 10 * Math.sqrt(Math.max(0, 1 - Math.pow((y + 2) / 15, 2))), x = (i + (j % 2) * 0.5) / 2.2 * half;
    e.limb([[x, y, 1.3], [x + i * 1.5, y - 7, 0.4]], "hook", Math.abs(i) < 2 ? 1 : 0); }
  e.limb([[0, -14, 1.8], [0, -24, 0.4]], "hook", 0);
  if (SKIN.thistle) { for (i = -5; i <= 5; i++) b.limb([[i * 0.8, -8, 1.6], [i * 2.1, -21 + Math.abs(i) * 0.7, 1]], "lilac", i < 0 ? 0 : 1); }
  b.body(0, -1, 10, SKIN.round ? 11 : 14, 0, SKIN.thistle || SKIN.round ? SKIN.cane : "rust", 0, function (u, v) { return (Math.floor((u + v) * 5) + Math.floor((u - v) * 5)) % 2 ? 1 : v < 0 && u < 0.2 ? 3 : 2; });
  b.ink(); g.ink(); var over = new Part();
  for (j = 0; j < 5; j++) for (i = -1; i <= 1; i++) { var y2 = 8 - j * 4.6, x2 = i * 5 + (j % 2) * 2.4 - 1; over.limb([[x2, y2, 0.9], [x2 + i, y2 - 4, 0.3]], "hook", 1); }
  b.stamp(over); e.ink();
}; }
var frames = [], k;
SKINS.forEach(function (skin) {
  function add(f) { frames.push([f, skin]); }
  [true, false].forEach(function (up) { for (k = 0; k < 9; k++) add(lash(k, up)); });
  skin.woods.forEach(function (w) { for (k = 0; k < 10; k++) add(reaper(k * 6, w)); });
  [0, 1].forEach(function (v) { for (k = 0; k < 4; k++) add(stakes(k, v)); });
  for (k = 0; k < 5; k++) add(nut(k));
  skin.heads.forEach(function (leaf) { add(teasel(leaf)); });
});
if (NAME === "stakes") { // those of the first two levels at every height, as they come up and sink (libs/blade.lua)
  frames = [];
  [0, 1].forEach(function (v) { for (k = 14; k < 48; k += 3) frames.push([stakes(k, v), SKINS[0]]); });
}
draw(frames, function (f) { var L = {}; SKIN = f[1]; f[0](L); return L; });

// Snarl: one rat of three, its head to the right; its feet at the origin. Its tail is drawn by libs/snarl.lua. Every pose three times over:
// the fat one, the thin one, and the pale one who has stopped sleeping.
R.fur0 = ["#150e10", "#33221f", "#573a2e", "#7e5840", "#a67e58", "#cfab7e"];
R.fur1 = ["#101016", "#26262f", "#40404b", "#62606a", "#8a8688", "#b8b2aa"];
R.fur2 = ["#241a1e", "#584448", "#8c7470", "#baa294", "#dcc8b2", "#f6ead2"];
R.skin = ["#2c1218", "#5c2c30", "#96524c", "#c4806c", "#e4ac90", "#fadcc4"];
R.tooth = ["#4a3420", "#8c6a3c", "#c8a458", "#e8d088", "#faf0c0", "#fffef0"];
R.lit = ["#4a1408", "#a03810", "#f08020", "#ffc050", "#fff0a0", "#fffff0"];
var WIDE = [1.18, 0.82, 0.96];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var w = KIND, C = "fur" + w, fat = WIDE[w], q, i;
  function fur(u, v, k) { var n = hash(Math.floor(u * 11 + v * 3), Math.floor(v * 7) + w); if (w === 2 && hash(Math.floor(u * 4), Math.floor(v * 3)) > 0.82) return ["skin", clamp(k, 1, 4)]; return n > 0.74 ? k + 1 : n < 0.18 ? k - 1 : k; }
  function paw(p, a, f, dim) { p.limb([[a[0], a[1], 5 * fat], [(a[0] + f[0]) / 2 - 2, (a[1] + f[1]) / 2, 3.6]], C, dim); p.limb([[(a[0] + f[0]) / 2 - 2, (a[1] + f[1]) / 2, 2.6], [f[0], f[1] - 1, 1.8]], "skin", dim); for (var c = -1; c < 2; c++) p.limb([[f[0], f[1] - 1, 1.2], [f[0] + 5 + c, f[1] + c * 1.4, 0.5]], "skin", dim); }
  if (o.ball) { q = L.body; q.body(0, -22, 23 * (0.7 + fat * 0.3), 21, 0, C, 0, function (u, v, k) { return fur(u, v, k); }); // rolled up, spine out
    for (i = 0; i < 15; i++) { var a = i / 15 * 2 * PI, r = 21; q.limb([[Math.cos(a) * r, -22 + Math.sin(a) * r, 1.8], [Math.cos(a - 0.22) * (r + 7 + (i % 3) * 2), -22 + Math.sin(a - 0.22) * (r + 7 + (i % 3) * 2), 0.5]], C, 0); }
    q.ink(); q = new Part(); q.body(9, -17, 13, 9, 0.9, C, 0.4, fur); q.ink(); L.head.stamp(q); q = new Part(); q.keep = true; q.body(9, -20, 2.4, 2, 0, "lit", 0, function () { return 4; }); q.limb([[14, -10, 1.4], [11, -6, 0.8]], "tooth", 0); q.body(-1, -25, 5, 4, 0, "skin", 0); L.head.stamp(q); return L; }
  var rot = o.rot || 0, y = o.y || 0;
  function part() { return turned(rot, -22, -8, 0, y); }
  q = L.legsFar; [o.hind || [-24, 0], o.fore || [22, 0]].forEach(function (f, n) { var h = part().at(n ? 17 : -18, -18); paw(q, h, [f[0] + (n ? 7 : 8) + (o.step ? -o.step * (n ? 9 : -9) : 0), f[1]], 1); }); q.ink();
  q = L.body = part(); q.body(-11, -21, 29, 15 * fat, -0.06 + (o.hump || 0), C, -0.12, fur); q.body(14, -23, 17, 13 * fat, 0.1, C, 0.1, fur);
  for (i = 0; i < 9; i++) { var bx = -34 + i * 6.8, by = -21 - 14 * fat * Math.sqrt(Math.max(0.1, 1 - Math.pow((bx + 9) / 34, 2))); q.limb([[bx, by + 2, 2], [bx - 9 - hash(w, i) * 4, by - 1 - 5 * (o.mad || 0) - hash(i, w) * 4, 0.6]], C, 0); } // staring coat
  if (w === 1) for (i = 0; i < 4; i++) q.line([[-14 + i * 6, -30], [-16 + i * 6, -18]], C, 1); // ribs
  if (w === 0) { q.limb([[-6, -38, 1.6], [-2, -10, 1.4]], "skin", 1); }                       // an old rope that has grown in
  q.ink();
  q = L.legsNear; [o.hind || [-24, 0], o.fore || [22, 0]].forEach(function (f, n) { var h = part().at(n ? 14 : -20, -16); paw(q, h, [f[0] + (o.step ? o.step * (n ? 9 : -9) : 0), f[1]], 0); }); q.ink();
  // head: long, scarred, all teeth, on a neck
  var hd = part().at(28, -27), b = turned((o.look || 0) + rot * 0.6, 0, 0, hd[0] + (o.reach || 0), hd[1] + (o.low || 0)), g = o.gape || 0;
  if (o.reach) b.tube([[-o.reach - 10, 2, 10 * fat], [-o.reach * 0.4, 1, 8.5 * fat], [4, 1, 7.5]], C, function (t, v, k, s) { return fur(t, v, k); });
  b.body(-4, -9, 6.4, 7.6, -0.4, "skin", 0, function (u, v, k) { return u * u + v * v > 0.66 ? [C, k] : hash(Math.floor(u * 5), Math.floor(v * 5)) > 0.8 ? 0 : clamp(k - 1, 0, 4); });
  b.body(7, 0.5, 19, 9.2 * (0.6 + fat * 0.4), 0.14, C, 0.5, fur); b.limb([[2, 6, 4], [15, 7 + g * 9, 1.8]], C, 1); b.body(25, 3, 2.6, 2.2, 0, "skin", 0);
  if (w === 0) b.line([[4, -8], [9, -2], [8, 3]], "skin", 2); b.ink(); L.head.stamp(b);
  b = turned((o.look || 0) + rot * 0.6, 0, 0, hd[0] + (o.reach || 0), hd[1] + (o.low || 0)); b.keep = true;
  if (g > 0.3) b.body(12, 5 + g * 2.5, 6, 1 + g * 3.4, 0.3, "ink", 0, function () { return 0; });
  b.limb([[20, 5, 1.5], [18, 10 + g * 1.5, 0.9]], "tooth", 0); if (g) { b.limb([[15, 9 + g * 7, 1.2], [16, 4 + g * 6, 0.7]], "tooth", 1); }
  if (o.shut > 0.5) b.line([[5, -2], [10, -1]], "ink", 0); else { b.body(8, -2.4, 3, 2.6, 0, "ink", 0, function () { return 0; }); b.body(8.3, -2.4, 2, 1.6, 0, "lit", 0, function (u, v) { return u * u + v * v < 0.4 ? 5 : 3; }); }
  [[-3, -10], [0, -3], [2, 5]].forEach(function (m) { b.line([[22, 4], [22 + 7, 4 + m[1] * 0.8], [22 + 11, 4 + m[1] * 1.3]], C, 4); }); L.head.stamp(b);
  return L;
}
var F = [];
function f(o) { F.push(o); }
f({ shut: 1, low: 12, look: 0.3, y: 5 }); f({ shut: 1, low: 13, look: 0.33, y: 3.4, hump: 0.02 });
[1, 0.2, -1, -0.2].forEach(function (s, i) { f({ step: s, y: i % 2 ? -3 : 0, rot: i % 2 ? -0.05 : 0.04, look: 0.05, gape: 0.2 }); });
f({ y: 7, low: 3, look: -0.1, hump: -0.12, mad: 1, gape: 0.4, hind: [-28, 0], fore: [28, 0] }); f({ y: 8.6, low: 4, look: -0.16, hump: -0.15, mad: 1.2, gape: 0.6, hind: [-29, 0], fore: [29, 0] });
f({ rot: -0.75, look: 0.55, mad: 1, gape: 0.8, hind: [-20, 0], fore: [16, -34] }); f({ rot: -0.82, look: 0.44, mad: 1.3, gape: 1.05, hind: [-20, 0], fore: [20, -42] });
f({ rot: 0.35, y: -8, look: 0.1, mad: 1, gape: 1, hind: [-44, -16], fore: [30, -2], reach: 2 }); f({ rot: 0.4, y: -9, look: 0.04, mad: 1.3, gape: 1.1, hind: [-47, -21], fore: [32, -7], reach: 4 });
f({ ball: 1 });
f({ rot: -0.12, reach: 8, look: -0.15, gape: 1, mad: 1, fore: [32, 0] }); f({ rot: 0.12, reach: 17, low: 3, look: 0.1, gape: 0.1, mad: 1, fore: [36, 0], hind: [-20, 0] });
f({ low: 9, look: 0.35, gape: 0.7, y: 3 }); f({ low: 11, look: 0.4, gape: 0.5, y: 5 });
f({ y: 9, low: 13, look: 0.35, gape: 0.4, shut: 1, hind: [-46, -1], fore: [40, -1] }); f({ y: 8, low: 12, look: 0.3, gape: 0.55, shut: 1, hind: [-46, -2], fore: [41, -2] });
DEF = { hind: [-24, 0], fore: [22, 0] };
draw(F, pose, null, 3);

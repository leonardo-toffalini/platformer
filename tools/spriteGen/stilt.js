// Stilt's body: a harvestman's, no bigger than a barrel, seen from the side with his face to the right; his middle at the origin. Bark-grey
// shell with moss on it, two eyes on a mast, and a pair of long hands he keeps folded. His legs are in stilt-legs.js.
R.husk = ["#120e12", "#2a2224", "#483a36", "#6c5a4c", "#988068", "#cbb48e"];
R.mossy = ["#121c14", "#243822", "#3e5630", "#5e7a40", "#8ca25a", "#c4d08c"];
R.lampy = ["#2a1408", "#7a3c14", "#d07a20", "#ffb440", "#ffe08c", "#fffbe4"];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var rot = o.rot || 0; function part() { return turned(rot, 0, 0, 0, 0); }
  function hand(p, e, c, dim) { p.limb([[16, 8, 3.6], [e[0], e[1], 3], [c[0], c[1], 1.8]], "husk", dim); p.limb([[c[0], c[1], 1.7], [c[0] + 3, c[1] + 6, 0.7]], "husk", dim - 1); p.limb([[c[0], c[1], 1.5], [c[0] - 4, c[1] + 5, 0.6]], "husk", dim); }
  var h = o.hand || [[30, 14], [27, 24]]; hand(L.handFar = part(), [h[0][0] + 5, h[0][1] - 2], [h[1][0] + 6, h[1][1] - 1], 1); L.handFar.ink();
  var b = L.body = part(), i;
  b.body(-3, 0, 31, 21, 0.06, "husk", 0.16, function (u, v, k) { // ridged like a walnut, and cracked where the light comes through
    if (o.lit && Math.abs(v - 0.28 - 0.12 * Math.sin(u * 9)) < 0.05 && Math.abs(u) < 0.7) return ["lampy", 3];
    var r = Math.sin(u * 13 + Math.sin(v * 6) * 1.4); if (v < -0.42 + 0.14 * Math.sin(u * 11)) return ["mossy", hash(Math.floor(u * 12), Math.floor(v * 9)) > 0.55 ? k + 1 : k]; return r < -0.72 ? k - 1 : r > 0.8 ? k + 1 : k; });
  for (i = 0; i < 5; i++) b.limb([[-24 + i * 10, -14 - (i === 2 ? 3 : i % 2), 2.6], [-28 + i * 10, -23 - (i % 2) * 4, 0.7]], "husk", 0);
  [[-18, 17, 7], [-8, 19, 11], [3, 18, 8]].forEach(function (m) { b.line([[m[0], m[1]], [m[0] - 1, m[1] + m[2]]], "mossy", 2); b.line([[m[0] + 2, m[1]], [m[0] + 2, m[1] + m[2] - 3]], "mossy", 3); }); b.ink();
  var m = L.mast = part(), e = o.eyes || [21, -25]; // the mast his eyes sit on
  m.limb([[13, -10, 6], [e[0], e[1] + 4, 3.6]], "husk", 0); m.limb([[18, 2, 6], [26, 6, 3]], "husk", 0); m.limb([[27, 7, 1.6], [25, 14, 0.7]], "husk", -1); m.ink();
  var q = part(); q.body(e[0] - 4, e[1], 6, 6, 0, "ink", 0, function () { return 0; }); q.body(e[0] + 5, e[1] + 1, 5, 5.4, 0, "ink", 0, function () { return 0; });
  if (!o.shut) [[e[0] - 3, e[1], 4.4], [e[0] + 6, e[1] + 1, 3.6]].forEach(function (c) { q.body(c[0], c[1], c[2], c[2], 0, "lampy", 0, function (u, v) { return clamp(Math.round((o.dim ? 2.4 : 4.6) - (u * u + v * v) * 2.4), 0, 5); }); }); else { q.line([[e[0] - 8, e[1]], [e[0], e[1] + 1]], "husk", 4); q.line([[e[0] + 2, e[1] + 2], [e[0] + 9, e[1] + 1]], "husk", 4); }
  q.keep = true; q.ink(); m.stamp(q);
  hand(L.handNear = part(), h[0], h[1], 0); L.handNear.ink();
  return L;
}
DEF = { eyes: [21, -25], hand: [[30, 14], [27, 24]] }; SNAP = { shut: 1, lit: 1, dim: 1 };
draw([{ shut: 1 }, { shut: 1, eyes: [21, -24] }, {}, { eyes: [21, -26], hand: [[30, 13], [27, 22]] }, { lit: 1, rot: 0.12, eyes: [24, -27], hand: [[34, 2], [42, 14]] }, { lit: 1, rot: 0.12, eyes: [25, -26], hand: [[34, 0], [43, 11]] },
  { lit: 1, rot: -0.1, eyes: [20, -29], hand: [[26, 6], [20, 0]] }, { lit: 1, eyes: [20, -15], hand: [[24, 18], [14, 25]] }, { dim: 1, rot: 0.2, eyes: [25, -15], hand: [[27, 16], [36, 19]] }, { dim: 1, rot: 0.24, eyes: [26, -13], hand: [[27, 16], [37, 19]] }, { shut: 1, rot: 2.8, eyes: [24, -18], hand: [[28, 4], [36, -6]] }, { dim: 1, rot: 2.86, eyes: [24, -19], hand: [[28, 2], [35, -9]] }], pose);

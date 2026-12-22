// The sundew: three round leaves on stalks, red hairs with a bright drop on each. Its root is on the origin.
R.pad = ["#22301e", "#48602a", "#74903a", "#a6b84e", "#d2d878", "#f6f4b4"];
R.hair = ["#4a1030", "#86203e", "#c23c4a", "#ea6a5e", "#ffa284", "#ffd8b8"];
R.dew = ["#c25868", "#ee94a0", "#ffc4c0", "#ffe6da", "#fffaf0", "#ffffff"];
// fold: how far each leaf's hairs have closed, 0..1; sway in px
function pose(o) {
  var L = { stalks: new Part(), back: new Part(), pads: new Part(), hairs: new Part(), drops: new Part() };
  L.drops.keep = true; L.hairs.keep = true; // thin on purpose
  function leaf(i, x, y, r, fold) {
    var s = o.sway * (i === 2 ? 1.4 : i ? -1 : 1), cx = x + s, cy = y + fold * 3, k, n = 18;
    L.stalks.tube([[i === 1 ? 5 : i === 0 ? -5 : 0, 2, 2.6], [x * 0.55, i === 2 ? y * 0.45 : -3, 2.4], [cx, cy + r * 0.7, 2]], "pad", function (t, v, k2, q) { return q % 7 < 1.2 ? ["hair", 2] : k2; });
    for (k = 0; k < 9; k++) { var b = -0.3 - k * 0.32, l = r * (1.55 - 0.5 * fold); L.back.line([[cx + Math.cos(b) * r * 0.7, cy + Math.sin(b) * r * 0.6], [cx + Math.cos(b) * l, cy + Math.sin(b) * l * 0.95]], "hair", 1); } // hairs behind
    L.pads.body(cx, cy, r, r * (0.86 - 0.12 * fold), 0, "pad", 0, function (u, v, q) { var h = hash(Math.round(u * r / 2), Math.round(v * r / 2) + i * 7); return h > 0.8 && u * u + v * v < 0.8 ? ["hair", q > 1 ? 3 : 2] : q; });
    for (k = 0; k < n; k++) { // each hair stands out, then bows over the middle of the leaf
      var a = k / n * 2 * PI + 0.12 + i, len = r * (0.72 + 0.16 * hash(k, i)), rx = cx + Math.cos(a) * r * 0.86, ry = cy + Math.sin(a) * r * 0.74, late = clamp(fold * 1.5 - hash(k, i + 5) * 0.5, 0, 1), turn = late * 2.7 * (Math.cos(a) > 0 ? -1 : 1), w = o.sway * 0.03 * (k % 2 ? 1 : -1);
      var mx = rx + Math.cos(a + turn * 0.3 + w) * len * 0.55, my = ry + Math.sin(a + turn * 0.3 + w) * len * 0.5, tx = mx + Math.cos(a + turn + w) * len * 0.55, ty = my + Math.sin(a + turn + w) * len * 0.5 + (late > 0.1 ? 0 : 0.5);
      L.hairs.limb([[rx, ry, 1.1], [mx, my, 0.9], [tx, ty, 0.5]], "hair", k % 3 ? 0 : -1);
      var g = hash(k, i + 11) > 0.76, dr = g ? 2.6 : 2.1; L.drops.body(tx, ty, dr, dr, 0, g ? "glow" : "dew", 0, function (u, v) { return u < 0 && v < 0 ? 5 : v > 0.45 ? 1 : 3; });
      if ((k + o.t) % 7 === 0) L.drops.dot(tx - 1, ty - 2, "dew", 5);
    }
  }
  leaf(0, -48, -33, 17, o.fold[0]); leaf(1, 47, -39, 18, o.fold[1]); leaf(2, 0, -76, 21, o.fold[2]);
  L.stalks.ink(); L.back.keep = true; L.pads.ink(); L.hairs.ink(true); L.drops.ink(true); return L;
}
var f = seq(6, function (t, i) { return { sway: wave(t) * 1.6, t: i, fold: [0, 0, 0] }; })
  .concat([0.15, 0.4, 0.7, 0.9, 1].map(function (q, i) { return { sway: (i % 2 ? 1 : -1) * (1 - q) * 3, t: i, fold: [q * 0.1, q * 0.1, q] }; }))
  .concat([{ sway: 0.6, t: 1, fold: [0.9, 1, 1] }, { sway: -0.6, t: 4, fold: [0.9, 1, 1] }]).concat([0.7, 0.4, 0.15].map(function (q, i) { return { sway: i - 1, t: i, fold: [q, q, q] }; }));
draw(f, pose);

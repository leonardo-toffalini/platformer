// Three more kinds of thorns, as long as the others and in the same places (after thorns.js, for sharp): blackthorn in the
// Tangle, thistles in the Flagmead, and in the Rushes stems broken off along the grain
R.black = ["#120c18", "#2a1c2e", "#48304a", "#6e4c64", "#a07c88", "#d8b8b4"];
R.thistle = ["#1a2c34", "#36545a", "#5e8478", "#94b494", "#d0e0b4", "#fbfde4"];
function spike(p, x, y, a, len, r) { p.limb([[x, y, r], [x + Math.cos(a) * len * 0.5, y + Math.sin(a) * len * 0.5, r * 0.55], [x + Math.cos(a) * len, y + Math.sin(a) * len, 0.4]], "hook", 0); }
function blackthorn(f) { return sharp(f, function (L, reach, rnd) { // crooked black twigs, and thorns longer than the twigs are thick
  function twig(p, h, x, len, lean, r, dim, s) { var q = [[x, 13, r + 1]], n = 3 + f.n * 2, i; for (i = 1; i <= n; i++) { var t = i / n; q.push([x + lean * t + (i % 2 ? 3.4 : -3.4) * (1 - t * 0.5), 2 - (len - 7) * t, r * (1 - t * 0.55)]); } p.limb(q, "black", dim);
    for (i = 1; i <= n; i++) { var up = q[i][1], d = (i + s) % 2 ? 1 : -1; if (n > 5 && (i + s) % 3 === 0) continue; spike(h, q[i][0], up, -PI / 2 + d * (0.75 + rnd(i + s) * 0.3), Math.min(8 + f.n * 2, reach + up + 1), 1.6); } spike(h, q[n][0], q[n][1], -PI / 2 + lean * 0.012, reach + q[n][1], 1.7); }
  var far = new Part().turn(L.far.a, 0, 0);
  twig(L.far, far, -11 + rnd(1) * 5, reach * 0.8, -9, 1.8, 1, 0); twig(L.far, far, 8 + rnd(2) * 6, reach * 0.74, 10, 1.8, 1, 1); far.ink(); L.far.ink(); L.far.stamp(far);
  twig(L.cane, L.hook, -5 + rnd(3) * 5, reach, -5 + rnd(4) * 10, 2.4, 0, f.v); if (f.n > 1) twig(L.cane, L.hook, 7, reach * 0.86, 7, 2.2, 0, f.v + 1); else twig(L.cane, L.hook, 10, reach * 0.7, 6, 1.9, 0, f.v + 1);
}); }
function thistle(f) { return sharp(f, function (L, reach, rnd) { // leaves cut into lobes, a pale spine on the end of every one, and a head now and then
  function lobed(p, h, x, len, lean, w, dim) { var n = Math.max(3, Math.round(len / 7)), i, k; for (i = 0; i <= n; i++) { var t = i / n, cx = x + lean * t * t, cy = 6 - (len + 1) * t, half = w * Math.pow(1 - t, 0.6) + 1.2; p.limb([[cx, cy, half * 0.5], [x + lean * Math.pow(Math.min(1, t + 1 / n), 2), 6 - (len + 1) * Math.min(1, t + 1 / n), half * 0.45]], "thistle", dim);
      if (i && i < n) for (k = -1; k <= 1; k += 2) { p.limb([[cx, cy, 2], [cx + k * half, cy - 3, 1.2]], "thistle", dim + (k > 0 ? 1 : 0)); if (-cy + 7 < reach) spike(h, cx + k * half, cy - 3, k > 0 ? -0.7 : PI + 0.7, 5, 1); } } spike(h, x + lean, 5 - len, -PI / 2 + lean * 0.02, Math.max(3, reach - len + 5), 1.4); }
  var far = new Part().turn(L.far.a, 0, 0);
  lobed(L.far, far, -10, reach * 0.68, -8, 5, 1); lobed(L.far, far, 11, reach * 0.62, 9, 5, 1); far.ink(); L.far.ink(); L.far.stamp(far);
  lobed(L.cane, L.hook, -6 + rnd(1) * 4, reach * (f.v === 1 ? 0.95 : 0.78), -4, 5.5, 0); lobed(L.cane, L.hook, 6 + rnd(2) * 4, reach * (f.v === 1 ? 0.72 : 0.92), 5, 5.5, 0);
  if (f.n > 1 && f.v !== 2) { var y = -reach * 0.7; L.cane.limb([[0, 6, 2], [1, y, 1.6]], "thistle", 0); L.cane.body(1, y, 5, 5.5, 0, "thistle", 0); for (var i = -4; i <= 4; i++) L.cane.limb([[1 + i * 0.7, y - 4, 1.4], [1 + i * 1.7, y - 12 + Math.abs(i) * 0.6, 0.8]], "lilac", i > 1 ? 1 : 0); }
}); }
function broken(f) { return sharp(f, function (L, reach, rnd) { // hollow stems, split where they broke
  function culm(p, h, x, len, lean, r, dim) { var top = len * (f.n > 1 ? 0.52 : 0.1), d, q; // short ones are all splinter for (d = -12; d <= top; d += 0.5) for (q = -r; q <= r; q += 0.5) { var u = q / r; p.dot(x + lean * d + q, -d, dim || hash(x, 3) > 0.45 ? "reed" : "rush", clamp((u < -0.7 ? 1 : u < 0 ? 3 : u < 0.5 ? 2 : 1) - dim - ((d + 40 + x) % 15 < 1 ? 1 : 0) - (d < 2 ? 1 : 0), 0, 5)); }
    [[-0.75, 0.62], [-0.15, 1], [0.45, 0.8], [0.85, 0.55]].forEach(function (s, i) { var e = top + (len - top) * s[1]; h.limb([[x + lean * top + s[0] * r, -top + 3, r * 0.42], [x + lean * e + s[0] * r * 1.5, -e, 0.4]], "hook", dim + (i > 1 ? 1 : 0)); }); }
  var far = new Part().turn(L.far.a, 0, 0), z = 3 + f.n * 0.5;
  culm(L.far, far, -13 + rnd(1) * 4, reach * 0.72, -0.16, z * 0.8, 1); culm(L.far, far, 3 + rnd(2) * 5, reach * 0.8, 0.12, z * 0.8, 1); far.ink(); L.far.ink(); L.far.stamp(far);
  culm(L.cane, L.hook, -6, reach * [1, 0.76, 0.88][f.v], (rnd(3) - 0.6) * 0.3, z, 0); culm(L.cane, L.hook, 8, reach * [0.74, 1, 0.8][f.v], (rnd(4) - 0.3) * 0.3, z, 0);
}); }
frames = [];
[blackthorn, thistle, broken].forEach(function (kind) { ["floor", "ceiling", "wall"].forEach(function (d) { for (var n = 1; n < 4; n++) for (var v = 0; v < 3; v++) frames.push({ kind: kind, dir: d, n: n, v: v }); }); });
draw(frames, function (f) { return f.kind(f); });

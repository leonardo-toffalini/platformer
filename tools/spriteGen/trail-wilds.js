// What hangs from the undersides past the great tree, like trail.js: loose twigs and old web in the Tangle, grass and root
// hair in the Flagmead, dead leaves in the Rushes, bare rootlets under the ground
function pose(f) {
  var L = {}, lf = L.leaf = new Part(), bk = L.back = new Part(), n = [6, 13, 7, 8][f.k], i, y;
  function path(x, len, sway) { var at = []; for (var y = 0; y <= len; y++) { var t = y / len; at.push([x + Math.sin(y * 0.07 + x) * 1.6 + f.s * 9 * t * t * (len / 60) * sway, y - 5]); } return at; }
  for (i = 0; i < n; i++) {
    var p = i % 3 === 1 ? bk : lf, dim = i % 3 === 1 ? 1 : 0, x = -28 + 56 * (i + hash(i, f.n) * 0.7) / n, u = x / 30, len = (18 + 58 * Math.pow(hash(i, f.n + 3), 1.3)) * (1 - 0.5 * u * u), at = path(x, len, 1), d;
    if (f.k === 0) { p.limb(at.filter(function (q, j) { return j % 5 === 0; }).map(function (q, j, l) { return [q[0], q[1], 1.6 - 1.1 * j / l.length]; }), "wine", dim); for (y = 9; y < len; y += 8) { d = (y >> 3) % 2 ? 1 : -1; p.leaf(at[y][0], at[y][1], PI / 2 - d * 0.8 - f.s * 0.2, 8, 2.3, "vine", dim); } }
    else if (f.k === 1) { if (i % 3 === 2) p.line(at, "root", 3); else p.limb(at.filter(function (q, j) { return j % 5 === 0; }).map(function (q, j, l) { return [q[0], q[1], 1.5 - 1.1 * j / l.length]; }), i % 4 === 0 ? "straws" : "grass", dim + 1); }
    else if (f.k === 2) { at = path(x, len * 1.25, 1.2); p.limb(at.filter(function (q, j) { return j % 5 === 0; }).map(function (q, j, l) { var t = j / l.length; return [q[0], q[1], (t < 0.15 ? 1 : 2.3) * (1 - t) + 0.4]; }), i % 2 ? "reed" : "rush", dim + 1); }
    else { p.limb(at.filter(function (q, j) { return j % 5 === 0; }).map(function (q, j, l) { return [q[0], q[1], 1.7 - 1.3 * j / l.length]; }), "root", dim + 1); for (y = 10; y < len; y += 9) { d = (y + i) % 2 ? 1 : -1; p.line([at[y], [at[y][0] + d * 5, at[y][1] + 5]], "root", 2 - dim); } }
  }
  if (f.k === 0) for (i = 0; i < 3; i++) { var a = -22 + i * 15 + f.n * 3, w = 15 + i * 2; for (var r = 0; r < 3; r++) for (y = 0; y <= w; y++) { var t = y / w; bk.set(a + y, -3 + Math.sin(PI * t) * (7 + r * 6) + f.s * 2 * Math.sin(PI * t), "pale", 3 - r); } } // what is left of a web
  lf.ink(true); if (f.k) bk.ink(true); return L;
}
var frames = [];
for (var k = 0; k < 4; k++) for (var n = 0; n < 2; n++) for (var i = 0; i < 4; i++) frames.push({ k: k, n: n, s: i / 3 });
draw(frames, pose);

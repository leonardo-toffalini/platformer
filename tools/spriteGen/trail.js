// What hangs from the undersides: willow twigs in curtains, and in the oak long beards of lichen. The origin is where it
// grows from; four frames, from hanging still to blown aside in a gust, like flora.js
function pose(f) {
  var L = {}, lf = L.leaf = new Part(), bk = L.back = new Part(), willow = f.kind === "willow", n = willow ? 11 : 9;
  for (var i = 0; i < n; i++) {
    var p = i % 3 === 1 ? bk : lf, dim = i % 3 === 1 ? 1 : 0, x = -28 + 56 * (i + hash(i, f.n) * 0.7) / n, u = x / 30;
    var len = (willow ? 26 + 66 * Math.pow(hash(i, f.n + 3), 1.2) : 16 + 34 * hash(i, f.n + 6)) * (1 - 0.55 * u * u), at = [];
    for (var y = 0; y <= len; y++) { var t = y / len; at.push([x + Math.sin(y * 0.05 + i * 2) * 1.5 + f.s * 9 * t * t * (len / 60) + Math.sin(f.s * 3 + i) * t, y - 4]); }
    if (willow) {
      p.line(at, "willow", 1);
      for (y = 5; y < len; y += 4) { var d = (y >> 2) % 2 ? 1 : -1; p.leaf(at[y][0], at[y][1], PI / 2 - d * 0.5 - f.s * 0.15, 8 - 3 * y / len, 1.1, "willow", dim + (d > 0 ? 1 : 0) - (y > len * 0.75 ? 1 : 0)); }
    } else for (y = 0; y < len; y++) { // a tangle, thinning toward its end
      var w = 2.6 * (1 - y / len) + 0.4;
      for (var q = -w; q <= w; q++) if (hash(Math.round(q) + i * 7, y >> 1) > 0.22 + 0.2 * y / len) p.set(at[y][0] + q, at[y][1], "lichen", (q < 0 ? 3 : 2) - dim + (hash(y >> 2, i) > 0.7 ? 1 : 0));
    }
  }
  if (!willow) { lf.ink(true); bk.ink(true); }
  return L;
}
var frames = [];
[["willow", 3], ["lichen", 2]].forEach(function (k) { for (var n = 0; n < k[1]; n++) for (var i = 0; i < 4; i++) frames.push({ kind: k[0], n: n, s: i / 3 }); });
draw(frames, pose);

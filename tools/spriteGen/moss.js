// What the moss of the first level is laid of (libs/moss.lua): small pieces that the game puts over one another by the hundred, so that they
// grow together into one mass. Bright as they are here; the game darkens each by how deep it lies.
// 0-7 a clump of small leaves, lit from above; 8-11 a tassel that hangs down from y = -26; 12-15 the same clump far off in the haze, soft and
// pale; 16-17 stones that lie in the moss; 18-19 a tassel in the haze; 20-23 a piece of a twisted branch, many of which in a row make one
R.moss = ["#0f2a26", "#1d4a30", "#2f7236", "#569a3a", "#92c648", "#d6ee80"];
R.haze = ["#2f6058", "#376c5c", "#427a60", "#508a66", "#62996c", "#76a874"];
R.branch = ["#0a0c14", "#12151e", "#1b2028", "#283032", "#38443c", "#4c5c48"];
R.stone = ["#141c26", "#283642", "#43545c", "#64767a", "#8c9c98", "#b8c4b8"];
var frames = [], i;
function clump(p, n, ramp, rx, ry, soft) {
  p.body(0, 0, rx - 3, ry - 3, 0, ramp, 0, function (u, v, k) { return Math.min(k, 1); });
  // rows of round little leaves that droop, from the foot up, each over the one under it, like shingles; along the top they stand up
  var len = soft ? 7 : 6, wide = soft ? 3.4 : 2.7;
  for (var row = 0; row < 7; row++) {
    var y = ry - 7 - row * (2 * ry - 9) / 6.5, w = (rx - 3) * Math.sqrt(Math.max(0.05, 1 - Math.pow(y / ry, 2))), m = Math.max(2, Math.round(w / 3.1));
    for (var j = 0; j <= m; j++) {
      var x = -w + 2 * w * (j + (row % 2) * 0.5) / (m + 0.5) + (hash(j + row * 9, n) - 0.5) * 3, up = -y / ry * 0.8 - x / rx * 0.35 + (hash(j, row + n * 7) - 0.5) * 0.8;
      var dim = up > 0.62 ? -1 : up > 0.05 ? 0 : up > -0.5 ? 1 : 2, a = PI / 2 - x / rx * 1.3 + (hash(j + 3, row + n) - 0.5) * 1.5;
      if (row > 5) y = -ry + 9 + Math.pow(x / rx, 2) * 9, a = -PI / 2 + x / rx * 1.4 + (hash(j, n + 2) - 0.5) * 1.2;
      p.leaf(x, y + (hash(row, j + n) - 0.5) * 3, a, len + (hash(j, n + 5) - 0.5) * 2, wide, ramp, soft ? Math.max(0, Math.min(1, dim + 1)) : dim);
    }
  }
}
function tassel(p, n, ramp, dim) {
  for (var k = 0; k < 6; k++) {
    var x = -11 + k * 4.4 + hash(k, n) * 2, len = 18 + 34 * hash(k, n + 3) * (1 - Math.abs(k - 2.5) / 5), m = Math.ceil(len / 3.4);
    for (var j = 0; j <= m; j++) { var t = j / m; p.leaf(x + Math.sin(t * 4 + k) * 1.5, -26 + len * t, PI / 2 + (j % 2 ? 0.7 : -0.7), 6 - 2.4 * t, 1.8, ramp, dim + (t < 0.35 ? 0 : 1) - (hash(j, k + n) > 0.8 ? 1 : 0)); }
  }
}
var KINDS = {
  clump: function (L, n) { var p = L.leaf = new Part(); p.keep = true; clump(p, n, "moss", 21 + hash(n, 1) * 5, 16 + hash(n, 2) * 4); p.ink(true); },
  tassel: function (L, n) { var p = L.leaf = new Part(); p.keep = true; tassel(p, n, "moss", 0); p.ink(true); },
  far: function (L, n) { var p = L.leaf = new Part(); p.keep = true; clump(p, n + 20, "haze", 25, 20, true); },
  stone: function (L, n) { var p = L.back = new Part(); (n ? [[-9, 5, 11, 7], [8, 2, 13, 10]] : [[-11, 4, 9, 8], [2, 0, 12, 11], [14, 6, 8, 6]]).forEach(function (c) { var q = new Part(); q.body(c[0], c[1], c[2], c[3], 0.15, "stone", 0, function (u, v, k) { return Math.abs(u + v * 0.6 - 0.2) < 0.05 ? 0 : k; }); q.ink(true); p.stamp(q); }); },
  branch: function (L, n) { var p = L.back = new Part(); p.body(0, 0, 13 + n % 2, 13, 0, "branch", 0, function (u, v, k) { return Math.sin((u * 5 + n * 1.7 + v * 1.4) * 2) > 0.55 ? Math.max(0, k - 1) : k; }); },
  farTassel: function (L, n) { var p = L.leaf = new Part(); p.keep = true; tassel(p, n + 30, "haze", 1); }
};
[["clump", 8], ["tassel", 4], ["far", 4], ["stone", 2], ["farTassel", 2], ["branch", 4]].forEach(function (k) { for (i = 0; i < k[1]; i++) frames.push([k[0], i]); });
draw(frames, function (f) { var L = {}; KINDS[f[0]](L, f[1]); return L; });

// What the frog stands on in mid-air: a crooked bough, grown over with leaves. Built of pieces one cell (32 px) long: the
// left end, three middles, the right end. The origin is the piece's top left corner, and its top is where the feet go.
// i: which piece, 0..4; kind: "oak", "willow" or "bare" (inside a hollow trunk nothing grows)
function pose(f) {
  var L = {}, i = f.i, bare = f.kind === "bare", left = i === 0, right = i === 4, wood = f.kind === "willow" ? "grey" : "bark", j;
  var top = bare ? 1 : 7, b = L.bough = new Part();
  function edge(x) { return top + (bare ? 0 : Math.sin(x / 32 * 2 * PI) * 1.2); } // the same at both ends of a piece, so that they join
  function under(x) { return top + (bare ? 14 : 9) + Math.sin(x / 32 * 2 * PI + 1) * (bare ? 2.4 : 1.4) + Math.sin(x / 16 * 2 * PI) * 0.8; }
  for (var x = left ? 1 : -1; x <= (right ? 30 : 32); x++) {
    var e = left ? clamp((x + 2) / 9, 0, 1) : right ? clamp((33 - x) / 9, 0, 1) : 1, y0 = edge(x), y1 = y0 + (under(x) - y0) * Math.sqrt(e);
    for (var y = Math.round(y0); y <= y1; y++) {
      var v = (y - y0) / (under(x) - y0), g = Math.sin(y * 1.9 + Math.sin(x / 32 * 2 * PI) * 1.6 + Math.sin(x / 16 * 2 * PI + 2) * 0.8);
      b.set(x, y, wood, (v < 0.12 ? 4 : v < 0.45 ? 3 : v < 0.75 ? 2 : 1) - (g > 0.7 && v > 0.12 ? 1 : 0) + (bare && v < 0.75 ? 1 : 0));
    }
  }
  if (i === 2) { b.body(15, top + 5, 3.4, 2.4, 0, wood, 0, function (u, v) { return u * u + v * v < 0.25 ? 0 : 1; }); }
  if (bare && i === 3) b.limb([[12, 13, 2.8], [15, 18, 1.8], [14, 23, 0.9]], wood, 1);
  b.ink(true);
  b.out = b.out.filter(function (o) { var x = o[0] % W - OX; return (left || x >= 0) && (right || x < 32); }); // no line where the next piece goes on
  if (bare) { // the split top is pale, dry wood: it is dark in there, and the ledge has to read as a floor
    for (x = left ? 1 : 0; x < (right ? 31 : 32); x++) {
      b.set(x, 0, "reed", hash(x, i + 5) > 0.7 ? 5 : 4); b.set(x, 1, "reed", hash(x, i) > 0.3 ? 4 : 3);
      b.set(x, 2, "reed", hash(x, i + 2) > 0.5 ? 4 : 3); b.set(x, 3, "reed", hash(x, i + 3) > 0.5 ? 3 : 2); if (hash(x, i + 4) > 0.5) b.set(x, 4, "reed", 2);
    }
    b.out = b.out.filter(function (o) { return Math.floor(o[0] / W) - OY > 0; }); // no dark line over it
    return L;
  }
  var ramp = f.kind, narrow = ramp === "willow", lf = L.leaf = new Part(), bk = L.back = new Part(), tw = L.twig = new Part();
  var x0 = left ? -1 : 0, x1 = right ? 32 : 31, n = narrow ? 11 : 9;
  for (j = 0; j < n; j++) { // hanging from the underside, behind the bough
    var hx = x0 + (x1 - x0) * (j + hash(j, i) * 0.8) / n, a = PI / 2 + (hash(j, i + 4) - 0.5) * 1.1;
    tw.leaf(hx, 14, a, (narrow ? 11 : 8) + hash(j, i + 2) * 5, narrow ? 1.4 : 2.2, ramp, 1);
  }
  tw.ink(true);
  for (j = 0; j <= n; j++) { // over its side
    var q = x0 + (x1 - x0) * j / n, d = q < 16 ? 1 : -1, out = (q - (left ? 26 : right ? 6 : 16)) / 26;
    bk.leaf(q, 4 + hash(j, i + 6) * 2, PI / 2 - out * 1.1 + (hash(j, i + 7) - 0.5) * 0.8, (narrow ? 11 : 9) + hash(j, i + 8) * 3, narrow ? 1.6 : 2.6, ramp, 1);
  }
  bk.ink(true);
  for (j = 0; j <= n + 1; j++) { // the top: flat and light, so that it reads as a floor
    var t = x0 + (x1 - x0) * j / (n + 1), dir = hash(j, i + 9) > 0.5 ? 0.35 : PI - 0.35;
    if (left && j < 2) dir = PI - 0.5; if (right && j > n - 1) dir = 0.5;
    lf.leaf(t, 2, dir, narrow ? 9 : 8, narrow ? 1.6 : 2.4, ramp, hash(j, i + 3) > 0.6 ? 0 : -1);
  }
  for (x = x0; x <= x1; x++) { lf.set(x, 0, ramp, hash(x, i + 1) > 0.3 ? 4 : 5); lf.set(x, 1, ramp, hash(x, i + 2) > 0.5 ? 4 : 3); }
  lf.ink(true);
  for (j = 0; j < 2; j++) if (hash(j, i + 11) > 0.35) lf.leaf(6 + j * 15 + hash(j, i) * 5, 0, -1.1 - hash(i, j) * 0.9, 6, 1.4, ramp, 0);
  lf.out = lf.out.filter(function (o) { return Math.floor(o[0] / W) - OY > 0 || left && o[0] % W - OX < 0 || right && o[0] % W - OX > 31; });
  return L;
}
var frames = [];
["oak", "willow", "bare"].forEach(function (k) { for (var i = 0; i < 5; i++) frames.push({ kind: k, i: i }); });
draw(frames, pose);

// A dead bough for a fly to sit on: bare and grey, level at its end, which is on the origin. Three heights of a snag that
// stands on the ground (24, 56 or 88 px under the fly's feet), then three lengths of a bough out of a wall on the left
// (20, 52 or 84 px away). Both go on into the wood, which is drawn over them.
var WOODS = NAME === "bough" ? ["grey"] : ["wine", "straws", "reed"]; // the Tangle, the Flagmead, the Rushes
function pose(f) {
  var L = {}, b = L.bough = new Part(), tw = L.twig = new Part(), lf = L.leaf = new Part(), n = f.n;
  function twig(x, y, dx, dy, r) { tw.limb([[x, y, r], [x + dx * 0.5, y + dy * 0.35, r * 0.7], [x + dx, y + dy, 0.5]], f.wood, 1); }
  if (f.snag) {
    var h = 24 + 32 * n - 12;
    b.limb([[13, h + 20, 6.5], [12, h + 8, 4.6], [10, h * 0.6 + 6, 3.9], [13, h * 0.3 + 5, 3.4], [7, 4, 2.9], [0, 2.4, 2.3], [-19, 3, 1.6]], f.wood, 0);
    b.limb([[12, h + 6, 3], [3, h + 13, 2], [-2, h + 20, 1.4]], f.wood, 1); b.limb([[13, h + 6, 3], [21, h + 14, 2]], f.wood, 1);
    twig(12, h * 0.45 + 5, 17, -13, 2); if (n) twig(11, h * 0.7 + 4, -18, -12, 2); if (n > 1) twig(13, h * 0.25 + 5, 20, -4, 1.7);
  } else {
    var far = 20 + 32 * n;
    b.limb([[-far - 26, 26, 6], [-far - 4, 17, 5], [-far * 0.5 - 4, 8 + n * 2, 3.8], [-9, 3.5, 2.8], [2, 2.4, 2.2], [20, 3, 1.5]], f.wood, 0);
    if (n) { twig(-far * 0.55, 9 + n * 2, 6, -19, 2); twig(-far * 0.8, 14, 14, 13, 1.7); }
  }
  twig(f.snag ? -12 : 14, 2, f.snag ? -13 : 13, -13, 1.5); twig(f.snag ? -15 : 17, 3, f.snag ? -8 : 9, 9, 1.2);
  b.ink(true); tw.ink(true);
  for (var x = -14; x < 15; x++) if (hash(x, n) > 0.35) b.dot(x, 1, f.wood, 4); // worn smooth where they sit
  var d = f.snag ? -1 : 1; lf.leaf(d * 26, -11, d > 0 ? 0.7 : PI - 0.7, 7, 1.8, "rust", 1); lf.leaf(d * 24, 12, PI / 2, 6, 1.6, "oak", 1); lf.ink(true);
  return L;
}
var frames = [];
WOODS.forEach(function (w) { [true, false].forEach(function (s) { for (var n = 0; n < 3; n++) frames.push({ snag: s, n: n, wood: w }); }); });
draw(frames, pose);

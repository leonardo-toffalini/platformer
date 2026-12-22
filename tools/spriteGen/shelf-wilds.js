// What the frog stands on in mid-air past the great tree, built like shelf.js of a left end, three middles and a right end,
// one cell (32 px) each, the top at the origin. twig: a mat of red twigs. flag: blades of iris bent flat over each other.
// rush: a raft of fresh stems; straw: of dead ones. root: a root grown bare. paper: a shelf of the nest
function shelf(f) {
  var L = {}, i = f.i, left = i === 0, right = i === 4, x0 = left ? 1 : 0, x1 = right ? 30 : 31, b = L.bough = new Part(), lf = L.leaf = new Part(), tw = L.twig = new Part(), x, y, j;
  function end(x) { return left ? clamp((x + 1) / 8, 0, 1) : right ? clamp((32 - x) / 8, 0, 1) : 1; }
  function rods(ramps, n, h, sag) { // stems lying side by side, the front ones lower
    for (j = 0; j < n; j++) for (x = x0; x <= x1; x++) { var r = h / n, y0 = 1 + j * r + Math.sin(x / 32 * 2 * PI + j * 1.9) * sag, cut = end(x) < 1 && hash(j, i + 3) * 6 > (left ? x : 31 - x); if (cut) continue;
      for (y = 0; y < r + 0.5; y++) { var v = y / r; b.set(x, y0 + y, ramps[j % ramps.length], (v < 0.3 ? 4 : v < 0.65 ? 3 : 1) - (j > n * 0.6 ? 1 : 0) - ((x + j * 11 + i * 32) % 29 < 1.5 ? 2 : 0)); } }
  }
  function ties(ramp, h) { [8, 24].forEach(function (x, k) { if (hash(i, k) < 0.75) for (var q = 0; q < 2; q++) lf.limb([[x + q * 3, 1, 1.2], [x + q * 3 + 1, h * 0.5, 1.4], [x + q * 3, h, 1.1]], ramp, q); }); }
  function hang(ramp, n, a, len, w, y0) { for (j = 0; j < n; j++) tw.leaf(x0 + (x1 - x0) * (j + hash(j, i)) / n, y0, PI / 2 + (hash(j, i + 4) - 0.5) * a, len * (0.6 + 0.8 * hash(j, i + 2)), w, ramp, 2); }
  if (f.kind === "twig") { rods(["wine", "bark", "wine"], 5, 14, 1.1); ties("pale", 13);
    for (j = 0; j < 5; j++) { x = x0 + hash(j, i + 5) * 30; tw.limb([[x, 11, 1.4], [x + (hash(j, i + 6) - 0.5) * 12, 17 + hash(j, i) * 9, 0.6]], "wine", 1); } hang("vine", 4, 1.4, 9, 2.4, 13); }
  else if (f.kind === "flag") { rods(["grass", "straws", "grass"], 4, 11, 0.8);
    for (j = 0; j < 7; j++) { x = x0 + (x1 - x0) * j / 6; var d = x < 16 && !right || left ? -1 : 1, q = []; for (var k = 0; k <= 6; k++) q.push([x + d * k * 1.8, 8 + k * k * (0.3 + hash(j, i) * 0.35), 1.7 - k * 0.2]); tw.limb(q, "grass", j % 2); } }
  else if (f.kind === "rush" || f.kind === "straw") { var dry = f.kind === "straw"; rods(dry ? ["reed", "straws", "reed"] : ["rush", "rush", "reed"], 3, 14, 0.5); ties(dry ? "wine" : "reed", 14); hang(dry ? "reed" : "rush", 3, 1.2, 14, 1.3, 13);
    if (left || right) for (j = 0; j < 3; j++) b.body(left ? 3 : 28, 3 + j * 4.7, 2, 2.3, 0, "reed", 0, function (u, v) { return u * u + v * v < 0.2 ? 0 : 4; }); }
  else if (f.kind === "root") { for (x = x0; x <= x1; x++) { var t = 1 + Math.sin(x / 32 * 2 * PI) * 0.6, h = (11 + Math.sin(x / 16 * 2 * PI + 1) * 2) * Math.sqrt(end(x)); for (y = 0; y < h; y++) { var v = y / h; b.set(x, t + y, "root", (v < 0.15 ? 4 : v < 0.45 ? 3 : v < 0.75 ? 2 : 1) - (Math.sin(y * 1.7 + Math.sin(x / 32 * 2 * PI) * 2) > 0.7 ? 1 : 0)); } }
    for (j = 0; j < 4; j++) { x = 3 + j * 8 + hash(j, i) * 4; tw.limb([[x, 9, 1.5], [x + (hash(j, i + 1) - 0.5) * 8, 16, 1], [x + (hash(j, i + 2) - 0.5) * 12, 18 + hash(j, i + 3) * 7, 0.7]], "root", 2); } }
  else { for (x = x0; x <= x1; x++) { var deep = (13 + 4 * Math.sin((x % 16) / 16 * PI)) * Math.sqrt(end(x)); for (y = 1; y < deep; y++) { var s = Math.sqrt(Math.pow((x % 16 - 8) * 0.9, 2) + y * y); b.set(x, y, Math.sin(s * 0.9 + i) > 0.6 ? "root" : "paper", (y < 3 ? 4 : 3) - (Math.sin(s * 1.7 + (x >> 4)) > 0.2 ? 1 : 0) - (y > deep - 2 ? 2 : y > deep * 0.6 ? 1 : 0)); } } }
  function open(p) { p.out = p.out.filter(function (o) { var x = o[0] % W - OX, y = Math.floor(o[0] / W) - OY; return y > 0 && (left || x >= 0) && (right || x < 32); }); }
  tw.ink(true); b.ink(true); open(b); lf.ink(true); open(lf);
  var top = { twig: "reed", flag: "reed", rush: "reed", straw: "reed", root: "root", paper: "paper" }[f.kind];
  for (x = x0; x <= x1; x++) { b.set(x, 0, top, 5); b.set(x, 1, top, hash(x + i * 32, 1) > 0.3 ? 5 : 4); b.set(x, 2, top, hash(x + i * 32, 2) > 0.5 ? 4 : 3); } // flat and light, so that it reads as a floor
  return L;
}
var frames = [];
["twig", "flag", "rush", "root", "straw", "paper"].forEach(function (k) { for (var i = 0; i < 5; i++) frames.push({ kind: k, i: i }); });
draw(frames, shelf);

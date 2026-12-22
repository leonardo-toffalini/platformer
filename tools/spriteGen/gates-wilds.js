// What shuts a way (|) past the great tree, one cell of it at a time, two of each, every strand the same all the way down so
// that cells join: her silk in the Tangle, flags that have not opened yet in the Flagmead, water weed in the Rushes
function each(L, fn) { var r = L.reed = new Part(); r.keep = true; for (var y = -32; y < 0; y++) for (var x = -16; x < 16; x++) { var k = fn(x, y, y / 32 * 2 * PI); if (k) r.set(x, y, k[0], k[1]); } }
function silk(n) { return function (L) { each(L, function (x, y, t) {
  var c = Math.abs(((x + 16 + Math.sin(t + n) * 2) % 8) - 4 + Math.sin(t * 2 + x * 0.2) * 0.5), a = (y + 32 + Math.sin((x + 16) / 32 * 2 * PI) * 3 + 32) % 16; // long strands, and rungs hung between them
  if (c < 0.7) return ["pale", 4 + (Math.sin(t * 3 + x) > 0.6 ? 1 : 0)]; if (a < 1.1) return ["pale", 3]; if ((a - 6) * (a - 6) < 0.4) return ["pale", 2]; if (hash(x + n * 40, 3) > 0.62) return ["pale", 1]; return null; }); }; }
function buds(n) { return function (L) { each(L, function (x, y, t) {
  var w = 32 / 3, at = x + 16 + n * 5, i = Math.floor(at / w), u = (at - i * w) / w * 2 - 1, twist = (y + 32 + u * 6 + i * 11 + 64) % 32; // long buds, wound shut, gold along the seam
  if (Math.abs(u) > 0.93) return ["grass", 0]; if (twist < 4) return ["gold", twist < 1 || twist > 3 ? 1 : u < 0 ? 3 : 2]; return ["grass", (u < -0.6 ? 2 : u < -0.05 ? 4 : u < 0.5 ? 3 : 1) - (twist < 6 ? 1 : 0)]; }); }; }
function weed(n) { return function (L) { each(L, function (x, y, t) {
  for (var i = 0; i < 6; i++) { var c = -14 + i * 5.6 + Math.sin(t + i * 1.7 + n) * 2.6, w = 2.6 + Math.sin(t * 2 + i) * 1; var d = x - c; if (Math.abs(d) < w) return [i % 3 === n ? "teal" : "rush", Math.abs(d) < 0.6 ? 4 : d < 0 ? 3 : 1]; } return ["rush", 0]; }); }; }
draw([silk(0), silk(1), buds(0), buds(1), weed(0), weed(1)], function (f) { var L = {}; f(L); return L; });

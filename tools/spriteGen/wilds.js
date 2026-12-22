// What the three levels past the great tree are made of: the Tangle's red twigs, the Flagmead's grass and flags, the
// Rushes' cattails and grey paper. build.py puts it after swamp.js for the sprites that have with="swamp wilds".
R.wine = ["#21121f", "#4a2432", "#7d3f45", "#ab6458", "#d39a80", "#f2d4b4"];
R.vine = ["#1c2a2c", "#36503c", "#5c7c48", "#8ea85c", "#c2d080", "#eef4b8"];
R.grass = ["#1c3430", "#2f5c3e", "#528c48", "#88ba58", "#c0de7c", "#f0f8b4"];
R.rush = ["#18302e", "#2c5246", "#4c7e5c", "#7eaa78", "#b4ce94", "#e8f2bc"];
R.velvet = ["#22141c", "#452a2c", "#70442f", "#9c663e", "#c89258", "#ecc890"];
R.gold = ["#6a4420", "#b07c28", "#e4b03c", "#f8d860", "#fff0a0", "#fffce0"];
R.paper = ["#2c2a34", "#56535a", "#88847f", "#b6b0a4", "#dcd6c6", "#f8f4e6"];
R.root = ["#2a2228", "#54464a", "#8a7868", "#b8a688", "#e0d2b0", "#faf2d8"];
R.sky = ["#24305c", "#3c5490", "#6484c0", "#98b8e0", "#ccdff4", "#ffffff"];
var KIT = [ // the materials of each level: its stems, its leaves, what it is bound with, the flat pale top
  { wood: "wine", green: "vine", bind: "pale", top: "reed" },
  { wood: "straws", green: "grass", bind: "grass", top: "reed" },
  { wood: "rush", green: "rush", bind: "reed", top: "reed" }];
R.straws = ["#33291f", "#62502f", "#96803f", "#c4ac58", "#e8d888", "#fcf6c4"];

// a long narrow blade from x, y: h long, its tip off to the side by lean and hanging back down by droop
Part.prototype.blade = function (x, y, h, lean, w, ramp, dim, droop) {
  var n = Math.ceil(h * 1.3), i, q, last = [x, y];
  for (i = 0; i <= n; i++) {
    var t = i / n, px = x + lean * Math.pow(t, 1.5), py = y - h * t + (droop || 0) * h * t * t * t, half = w * Math.pow(1 - t, 0.7) * Math.min(1, 0.6 + t * 3);
    for (q = -half; q <= half; q += 0.5) this.dot(px + q, py, ramp, (Math.abs(q) < 0.4 && w > 1.3 ? 4 : q < 0 ? 3 : 1) - (dim || 0) - (t < 0.12 ? 1 : 0) + (t > 0.85 ? 1 : 0));
    last = [px, py];
  }
  return last;
};
// a cattail's head: brown velvet round its stem, from x, y up
function cattail(p, x, y, len, r, lean, ramp) {
  p.limb([[x + lean * 0.8, y - len, 0.8], [x + lean * 1.3, y - len - r * 4, 0.5]], "reed", 0);
  p.limb([[x, y, r * 0.8], [x + lean * 0.15, y - len * 0.2, r], [x + lean * 0.75, y - len * 0.85, r], [x + lean * 0.9, y - len, r * 0.7]], ramp || "velvet", 0);
}
// a yellow flag: two petals up, three hanging
function iris(p, x, y, s, ramp) {
  p.leaf(x, y, -1.9, 7 * s, 1.6 * s, ramp, 1); p.leaf(x, y, -1.2, 7 * s, 1.6 * s, ramp, 0);
  p.leaf(x, y, 2.5, 9 * s, 2.6 * s, ramp, 1); p.leaf(x, y, 0.65, 9 * s, 2.6 * s, ramp, 0); p.leaf(x, y, 1.55, 8 * s, 2.8 * s, ramp, 0);
  p.dot(x, y + 2, "rust", 2); p.dot(x, y + 1, "rust", 1);
}

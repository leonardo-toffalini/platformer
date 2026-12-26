// What the places are made of: the ramps that plants, wood and wicker share, and how a leaf is drawn. build.py puts it
// after kit.js for the sprites that have with="swamp". Quieter than the mobs' colors, so that those stand out.
R.oak = ["#12282c", "#1f4638", "#357048", "#5c9a50", "#9cc862", "#dcec94"];
R.willow = ["#232e30", "#40523c", "#677c4a", "#939f5a", "#c4c878", "#eeeeb0"];
R.fern = ["#142c30", "#22504a", "#3a7a5c", "#66a468", "#a4cc7c", "#dcf0a8"];
R.lichen = ["#26323a", "#43565a", "#6a8078", "#98aa94", "#c4d0b0", "#e8ecd0"];
R.bark = ["#1e1220", "#3e2430", "#673c36", "#945c42", "#c08a58", "#e8c080"];
R.grey = ["#1e2028", "#3a3e46", "#5e625e", "#8a8a7c", "#b6b29a", "#dedabc"]; // dead wood
R.reed = ["#3c3030", "#6a5644", "#9c845a", "#c8b078", "#e8d8a0", "#fff8d0"];
R.pale = ["#3a3444", "#6c6470", "#a09690", "#ccc2ac", "#ece4cc", "#fffcec"]; // mushroom flesh, silk
R.glow = ["#7a3820", "#c0662a", "#f0a040", "#ffcc64", "#ffeca0", "#fffce0"];
R.teal = ["#14404c", "#1e7078", "#36a89c", "#70dcc0", "#b4fae0", "#f0fff8"];
R.rust = ["#321c28", "#6a3430", "#a85c38", "#d88c4c", "#f4bc74", "#ffe8b0"];
R.toadstool = ["#3a1026", "#7e1a30", "#bc2a30", "#e24a38", "#f67e58", "#ffc4a0"]; // the caps that throw the frog, and nothing else
R.lilac = ["#2c2850", "#544c84", "#8478b4", "#b4a8dc", "#dcd4f4", "#ffffff"];

// a leaf from its stalk at x, y: a its direction (0 = right, down is positive), a lit half and a shaded one along the rib
Part.prototype.leaf = function (x, y, a, len, wide, ramp, dim) {
  if (this.a || BEND) { a += (this.a || 0) + turning(y); var o = this.at(x, y); x = o[0]; y = o[1]; }
  var c = Math.cos(a), s = Math.sin(a), up = c >= 0 ? 1 : -1, m = Math.ceil(len) + 1;
  for (var yy = -m; yy <= m; yy++) for (var xx = -m; xx <= m; xx++) {
    var t = (xx * c + yy * s) / len, v = (-xx * s + yy * c) * up;
    if (t < 0 || t > 1) continue;
    var w = wide * Math.sin(PI * Math.pow(t, 0.75));
    if (Math.abs(v) > w + 0.2) continue;
    this.set(x + xx, y + yy, ramp, (Math.abs(v) < 0.5 && len > 6 ? 4 : v > w - 0.9 ? 1 : v < 0 ? 3 : 2) - (dim || 0));
  }
};
// a point on a stalk that starts at x, y going up len, bent sideways by lean at its tip
function stalk(x, y, len, lean, t) { return [x + lean * t * t, y - len * t * (1 - 0.12 * Math.abs(lean) / len * t)]; }
function stem(p, x, y, len, lean, r, ramp, dim) {
  var l = []; for (var i = 0; i <= 8; i++) { var q = stalk(x, y, len, lean, i / 8); l.push([q[0], q[1], r * (1 - i * 0.07)]); }
  p.limb(l, ramp, dim);
}

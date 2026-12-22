// The reed skater. Faces right, its middle on the water on the origin. The game draws the lance itself, aimed, in the
// windup and the lunge: it holds it at (8, -7) and at (52, -14) then, where the arm has to reach (HELD in libs/skater.lua).
R.shell = ["#111a2c", "#1e3340", "#335656", "#58806c", "#92b48c", "#dcecc0"];
R.pale = ["#2a3a4c", "#4c6670", "#7c9c98", "#b0ccba", "#dcecd4", "#ffffff"];
R.leaf = ["#1c3030", "#37562e", "#5e8634", "#94b846", "#ccdc74", "#f6f8b4"];
R.thorn = ["#4a2c34", "#84604c", "#bc9a6c", "#e4cc98", "#faecc4", "#ffffff"];
R.reed = ["#5a3428", "#946434", "#cc9c4c", "#f0cc78", "#fff0b4", "#ffffff"];
R.amber = ["#4e142c", "#9c301e", "#e06a1e", "#ffa636", "#ffd87a", "#fffbe0"];

function lance(p, x, y) { // one long pale thorn, bound with reed where it is held
  p.limb([[x - 30, y + 3, 3.4], [x - 24, y + 2.4, 2.3], [x + 8, y, 2.8], [x + 50, y - 2.6, 1.5], [x + 78, y - 4, 0.6]], "thorn", 0);
  p.ink();
  for (var q = 0; q < 4; q++) p.line([[x - 9 + q * 3, y - 2], [x - 7 + q * 3, y + 4]], "reed", 3 - q % 2);
}
// row: 0..1 through a pull of its legs; low: how far the body is let down; pull: the lance arm and the head drawn back
// (< 0) or thrust out; droop: its feelers and lance sinking; own: false for the frames where the game draws the lance
function pose(o) {
  var L = {};
  if (o.alone) { lance(L.lance = new Part(), 0, 0); return L; }
  var cy = -19 + (o.low || 0), pull = o.pull || 0, hx = pull * 0.35, d = o.droop || 0, t = o.row, i;
  // the legs row: a hard pull back, then forward again with the feet just off the water
  var g = t == null ? [0, 0] : t < 0.4 ? [Math.cos(t / 0.4 * PI) * 9, 0] : [-Math.cos((t - 0.4) / 0.6 * PI) * 9, -Math.sin((t - 0.4) / 0.6 * PI) * 3];
  function leg(p, x, kx, ky, fx, dim, side) {
    fx += g[0] * side; kx += g[0] * 0.4 * side; var fy = g[1] * (side > 0 ? 1 : 0.6);
    p.limb([[x, cy + 2, 2], [kx, cy + ky, 1.4]], "shell", dim); p.limb([[kx, cy + ky, 1.4], [fx, fy - 0.6, 0.6]], "shell", dim);
  }
  function feet(p, xs, step) { xs.forEach(function (f) { var x = f[0] + g[0] * f[1]; if (g[1] > -1) p.line([[x - 5, 0], [x + 5, 0]], "pale", step); else p.line([[x - 2, g[1]], [x + 4, g[1]]], "pale", step); }); } // the dimples it stands on
  var far = L.legsFar = new Part(); leg(far, -4, -34, -19, -62, 1, 1); leg(far, 4, 28, -23, 54, 1, 0.8); far.ink(); feet(far, [[-62, 1], [54, 0.8]], 1);
  var tail = L.abdomen = new Part(); // ringed, silver below, where the water sees it
  tail.body(-14, cy + 0.5, 30, 6, 0.04, "shell", -0.12, function (u, v, k) { var ring = (u * 30 + 60) % 7 < 1.2; if (v > 0.35) return ["pale", ring ? 0 : 2 - (v > 0.7 ? 1 : 0)]; return ring ? 0 : k; });
  tail.limb([[-42, cy, 1.2], [-49, cy - 1 + d * 0.3, 0.7]], "shell", 0); tail.ink();
  var chest = L.chest = new Part(); chest.body(12, cy - 1, 13.5, 7.6, -0.08, "shell", 0, function (u, v, k) { return v > 0.5 ? ["pale", 1] : k; }); chest.ink();
  // a folded leaf for a cape, tied at the neck with reed
  var cape = L.cape = new Part(), flap = t == null ? 0 : wave(t) * 0.02;
  cape.body(-13, cy - 5.4, 30, 5.6, 0.03 + flap, "leaf", 0.1, function (u, v, k) { if (v > 0.42 + (Math.floor(u * 9 + 20) % 2) * 0.16) return null; if (Math.abs(v + 0.12) < 0.1) return 4; return Math.abs((u * 30 + v * 9 + 60) % 7 - 3) < 0.5 ? k - 1 : k; });
  cape.ink(); cape.limb([[15, cy - 8, 1.2], [17, cy + 1, 1.2]], "reed", 0); cape.limb([[16, cy - 7, 1], [12, cy - 11, 0.7]], "reed", 0);
  var feel = L.feelers = new Part(); [[50, -16, 0], [45, -23, -1]].forEach(function (a) { feel.limb([[32 + hx, cy - 7, 1], [a[0] - 9 + hx, cy + a[1] + 4 + d, 0.8], [a[0] + 6 + hx, cy + a[1] + 3 + d * 2 + (t == null ? 0 : wave(t + a[2] * 0.2) * 1.5), 0.6]], "shell", a[2]); }); feel.ink(true);
  var head = L.head = new Part();
  head.limb([[34 + hx, cy + 2, 2], [39 + hx, cy + 4, 1.2], [37 + hx, cy + 8, 0.8]], "shell", 0); // its beak, folded under
  head.body(28.5 + hx, cy - 2, 8.6, 7.2, 0.1, "shell"); head.ink();
  var eye = L.eye = new Part(), ex = 31 + hx, ey = cy - 4; eye.keep = true;
  eye.body(ex, ey, 4.8, 5, 0, "shell", 0, function () { return 0; });
  eye.body(ex, ey, 3.9, 4.1, 0, "amber", 0, function (u, v, k) { if (o.shut && v < 0.1) return ["shell", v > -0.2 ? 0 : 2]; return k + (o.glare ? 1 : 0); });
  if (!o.shut) eye.body(ex - 1, ey - 1.6, 1.1, 1.1, 0, "amber", 0, function () { return 5; });
  if (o.glare) eye.limb([[ex - 5, ey - 5, 1.1], [ex + 4, ey - 2, 1]], "shell", 1);
  if (o.own !== false) lance(L.lance = new Part(), 38 + pull, cy + 5 + d);
  var arm = L.arm = new Part();
  arm.limb([[19, cy + 3, 2.6], [29 + pull * 0.5, cy + 13, 2.1]], "shell", 0); arm.limb([[29 + pull * 0.5, cy + 13, 1.9], [38 + pull, cy + 6 + d, 1.6]], "shell", -1); arm.ink();
  var near = L.legsNear = new Part(); leg(near, -10, -46, -15, -84, 0, 1); leg(near, 0, 38, -20, 74, 0, 0.8); near.ink(); feet(near, [[-84, 1], [74, 0.8]], 3);
  return L;
}
var frames = [];
for (var i = 0; i < 8; i++) frames.push({ row: i / 8, low: Math.round(wave(i / 8)) });
frames.push({ low: 3, droop: 3, shut: true }, { low: 4, droop: 4, shut: true });
frames.push({ low: 12, shut: true });
frames.push({ low: 7, pull: -30, own: false, glare: true }, { low: 8, pull: -30, own: false, glare: true });
frames.push({ pull: 14, own: false, glare: true });
frames.push({ alone: true });
draw(frames, pose);

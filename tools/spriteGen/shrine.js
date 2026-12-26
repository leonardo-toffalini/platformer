// A shrine: the post, with a lamplighter's lantern to hang from it. The origin is the top of the lantern's rope, where the
// game swings it from; the post's foot is 106 px below and 40 to the left. Frames: the post, then the lantern empty, dim
// and lit (four: its lights turn), each in the nine ways it hangs as it swings (libs/shrine.lua has the same).
R.moss = ["#173438", "#2a5a48", "#468456", "#74b064", "#b4dc84", "#ecfab8"];
function post(L) {
  var p = L.post = new Part(), g = L.plants = new Part(), i, x, y, a = new Part();
  p.limb([[-41, 108, 9], [-40, 96, 6.6], [-39, 60, 5.6], [-41, 20, 5.4], [-40, -8, 5]], "bark", 0); // a young tree, grown to this
  p.limb([[-40, 12, 3.4], [-28, 2, 3], [-19, -6, 2.2]], "bark", 1);
  p.limb([[-56, -9, 2.4], [-48, -6, 4], [-30, -7, 4.2], [-8, -6, 3.8], [3, -7, 3.2], [9, -11, 2.4], [8, -15, 1.6], [4, -14, 1]], "bark", 0);
  p.limb([[-56, -9, 2.4], [-60, -13, 1.8], [-57, -16, 1.1]], "bark", 0);
  for (y = 16; y < 104; y++) { x = -44 + Math.sin(y * 0.08) * 1.4; if (hash(1, y >> 2) > 0.3) p.set(x + 2, y, "bark", 1); if (hash(2, y >> 2) > 0.4) p.set(x + 6, y, "bark", 1); }
  p.ink(true);
  [[-44, 40], [-38, 40]].forEach(function (e) { p.limb([[e[0], e[1], 1.6]].concat([[e[0] + 0.1, e[1], 1.6]]), "reed", 0); p.set(e[0], e[1], "bark", 0); }); // a frog, cut into it
  p.line([[-45, 45], [-46, 50], [-43, 53], [-39, 53], [-36, 50], [-37, 45], [-45, 45]], "reed", 2); p.line([[-46, 50], [-48, 54], [-45, 55]], "reed", 2); p.line([[-36, 50], [-34, 54], [-37, 55]], "reed", 2);
  a.limb([[-46, 7, 1.6], [-34, 10, 1.6]], "reed", 0); a.limb([[-46, 11, 1.6], [-34, 14, 1.6]], "reed", 1); a.limb([[-46, 14, 1.6], [-35, 8, 1.5]], "reed", 0); a.ink(true); p.stamp(a); // bound with reed
  for (i = 0; i < 17; i++) g.leaf(-54 + i * 2.6 + (i > 9 ? 10 : 0), -10, PI / 2 + (hash(i, 2) - 0.5) * 0.9, 5 + hash(i, 5) * 7, 1.4, "moss", i % 2);
  for (i = 0; i < 7; i++) g.leaf(-46 + i * 2, 94 + hash(i, 3) * 6, PI / 2 + (hash(i, 6) - 0.5), 8, 1.6, "moss", i % 2);
  [[-60, 66], [-54, 52], [-26, 70], [-20, 56], [-62, 84]].forEach(function (r, n) { // cattails
    g.limb([[r[0], 110, 1.1], [r[0] + (n % 2 ? 2 : -2), r[1], 0.8]], "fern", 0); x = r[0] + (n % 2 ? 2 : -2);
    g.limb([[x, r[1] + 1, 2.3], [x, r[1] - 10, 2.2]], "rust", 1); g.line([[x, r[1] - 12], [x, r[1] - 17]], "reed", 3);
    g.leaf(r[0], 110, -1.57 + (n % 2 ? 0.2 : -0.12), 34, 1.6, "fern", n % 2);
  });
  g.ink(true);
}
function lantern(state, t) { return function (L) {
  var r = L.rope = new Part(), b = L.inside = new Part(), w = L.weave = new Part(), y, i, cy = 40, lit = state === 2; b.keep = w.keep = true;
  for (y = -3; y < 18; y++) { r.dot(y % 4 < 2 ? 0 : 1, y, "reed", 3); r.dot(y % 4 < 2 ? 1 : 0, y, "reed", 1); } r.body(0, 0, 3.4, 2.6, 0, "reed", 0); r.ink(true);
  b.body(0, cy, 17, 21.5, 0, state ? "glow" : "bark", 0.04, function (u, v) {
    var d = Math.sqrt(u * u + (v - 0.12) * (v - 0.12) * 1.1);
    if (!state) return d < 0.6 ? 0 : 1;
    if (!lit) return d < 0.3 ? 1 : d < 0.6 ? 0 : ["bark", 1];
    return d < 0.34 + 0.03 * wave(t) ? 5 : d < 0.55 ? 4 : d < 0.78 ? 3 : 2;
  });
  if (state) for (i = 0; i < (lit ? 6 : 2); i++) { var a = 2 * PI * (t + i / 6), fx = Math.round(Math.sin(a + i) * 9), fy = cy + 2 + Math.round(Math.cos(a * (i % 2 ? 1 : -1)) * 11); b.dot(fx, fy, "glow", lit ? 5 : 4); b.dot(fx + 1, fy, "glow", lit ? 5 : 3); }
  // willow canes up and down, and rings of reed woven through them
  for (y = -21; y <= 21; y++) { var half = 17.5 * Math.sqrt(1 - Math.pow(y / 22, 2));
    for (i = -3; i <= 3; i++) { var x = Math.sin(i * 0.43) / Math.sin(1.45) * half; w.dot(x, cy + y, "bark", i < 0 ? 4 : i < 2 ? 3 : 2); if (Math.abs(i) < 3) w.dot(x + 1, cy + y, "bark", 1); }
    if ((y + 22) % 7 < 2) for (x = -half; x <= half; x++) { var o = Math.sin((x / half * 3 + Math.floor((y + 22) / 7)) * PI); if (o > -0.6) w.dot(x, cy + y + Math.round(2 * (1 - x * x / half / half)) - 1, "reed", ((y + 22) % 7 ? 1 : 3) - (x > half * 0.4 ? 1 : 0)); }
  }
  w.ink(true);
  var h = new Part(); h.body(0, 19, 9, 4, 0, "bark", 0); h.body(0, 61, 7, 3, 0, "bark", 0); h.limb([[0, 63, 1.4], [0, 70, 0.8], [1, 74, 0.5]], "reed", 0); h.limb([[-2, 63, 1], [-3, 70, 0.5]], "reed", 1); h.ink(true); w.stamp(h);
}; }
var frames = [[post, 0]];
[lantern(0, 0), lantern(1, 0.1), lantern(2, 0), lantern(2, 0.25), lantern(2, 0.5), lantern(2, 0.75)].forEach(function (f) { for (var i = -4; i <= 4; i++) frames.push([f, i * 0.02]); });
draw(frames, function (f) { var L = {}; SPUN = f[1]; f[0](L); return L; });

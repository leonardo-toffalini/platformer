// The swamp beetle. Faces right, its middle on the ground on the origin. Glowing spots show it in the dark.
R.violet = ["#160c32", "#2a1a54", "#432e80", "#5f46a4", "#8468c4", "#c0aeee"];
R.leg = ["#170f30", "#352650", "#5a4474", "#886c96", "#b898b4", "#e4ccd0"];
R.belly = ["#260f34", "#4a2048", "#743a5e", "#a45e74", "#d09090", "#f0c4b0"];
R.horn = ["#3e1c2c", "#74402e", "#ac7040", "#d8a45c", "#f4d490", "#fff4cc"];
R.lime = ["#2c4c1c", "#5c8420", "#9cc42c", "#d0ec3c", "#f0ff80", "#ffffff"];
R.amber = ["#4e142c", "#9c301e", "#e06a1e", "#ffa636", "#ffd87a", "#fffbe0"];
R.wing = ["#4c4878", "#7c80ac", "#a8b4d4", "#8088b4", "#d4e0f0", "#f8fcff"];

// walk: 0..1 through its stride, far: how long it is; tilt: its wing cases swung up; daze: 0..1 through its swaying;
// rock: how far its body is tipped over its feet, radians, dazed; kick: 0..1, on its back, legs flailing; spin: and how far it has turned over in
// the air, radians; rake: 0..1, a front foot scraping
function pose(o) {
  var L = {}, up = o.tilt != null, dazed = o.daze != null, back = o.kick != null, w = o.walk, far = o.far || 5, rise = o.rise == null ? 1 : o.rise;
  function by(down, high) { return down + (high - down) * rise; } // rise: how far it has come from walking to standing behind its raised wing cases
  var bob = w == null ? 0 : Math.round(0.5 - 0.5 * Math.cos(w * 4 * PI)), cy = (up ? by(-8.5, -6.5) : -8.5) - bob + (dazed ? 1.5 : 0), cx = -4;
  var spin = o.spin || 0, rock = o.rock || 0;
  function part(whole) { return back ? new Part().turn(PI + (whole ? 0 : spin), 0, -13.5) : rock ? new Part().turn(rock, 0, -3) : new Part(); }
  function spun(q) { var c = Math.cos(spin), s = Math.sin(spin), x = q[0], y = q[1] + 13.5; return [x * c - y * s, x * s + y * c - 13.5, q[2]]; }
  function leg(p, hip, out, phase, dim, front) {
    if (back) { // held up and jerking about
      var j = wave(o.kick + phase + hip * 0.03), h = part(true).at(hip, cy + 1), n = [h[0] - out * 0.7 + j * 2.5, h[1] - 7], t = [n[0] - out * 0.3 + j * 3.5, n[1] - 5 + Math.abs(j) * 2];
      p.limb([[h[0], h[1], 2.1], [n[0], n[1], 1.6]].map(spun), "leg", dim, true); p.limb([[n[0], n[1], 1.4], [t[0], t[1], 0.8]].map(spun), "leg", dim, true); return;
    }
    var g = w == null ? [0, 0] : gait(w + phase, far, 3.4), fx = hip + out * (up ? by(1, 1.6) : dazed ? 1.7 : 1) + g[0], fy = g[1];
    if (front && o.rake != null) { var q = gait(o.rake, 5, 5); fx = hip + out + 3 + q[0]; fy = q[1]; }
    var kx = hip + out * (up ? by(0.8, 0.7) : 0.8) + (fx - hip - out) * 0.45, ky = cy + (up ? by(1.5, -0.5) : 1.5) + fy * 0.5;
    var hp = rock ? p.at(hip, cy + 1) : [hip, cy + 1]; kx += (hp[0] - hip) * 0.6; ky += (hp[1] - cy - 1) * 0.6; // the feet stay where they are
    p.limb([[hp[0], hp[1], 1.9], [kx, ky, 1.5]], "leg", dim, true); p.limb([[kx, ky, 1.3], [fx, fy - 1, 0.8]], "leg", dim, true); p.limb([[fx, fy, 0.7], [fx + 2.4, fy, 0.7]], "leg", dim - 1, true);
  }
  var hips = [[-11, -5], [-2, 0.5], [7, 5]], i;
  var lf = L.legsFar = part(), ln = L.legsNear = part();
  for (i = 0; i < 3; i++) { leg(lf, hips[i][0] + 2, hips[i][1], (i + 1) * 0.5, 1); leg(ln, hips[i][0], hips[i][1], i * 0.5, 0, i === 2); }
  lf.ink(); ln.ink();
  var belly = L.belly = part();
  belly.body(cx + 1, cy + (up ? by(0, -1) : 0), 14, up ? by(4, 6) : 4, 0, "belly", 0, function (u, v, k) { if (up && v > 0.55) return null; return (u * 14 + 40) % 4.6 < 1.1 ? k - 1 : k; });
  belly.ink();
  var hang = dazed ? Math.round(wave(o.daze)) : 0, hx = up ? by(15.5, 14) : dazed ? 14.5 + hang * 0.5 : 15.5, hy = cy + (up ? by(-1.5, -0.5) : dazed ? 1 : -1.5 + (w == null ? 0 : wave(w) * 0.6));
  var feel = L.feelers = part(), fw = dazed ? hang * 2 : w == null ? 0 : wave(w + 0.2) * 1.5;
  if (up) { feel.line([[hx - 1, hy - 3], [hx + by(4, -6), hy - by(9, 6)], [hx + by(10, -12), hy - by(8.5, 6)]], "leg", 3); } // laid back, out of harm's way
  else [[0, 0, 3], [-3, 1.5, 2]].forEach(function (f) { var d = dazed ? 5 : 0; feel.line([[hx + 2, hy - 4], [hx + 5 + f[0] * 0.3, hy - 9 + d + f[1]], [hx + 11 + f[0], hy - 8.5 + d * 1.4 + fw + f[1]]], "leg", f[2]); feel.limb([[hx + 11 + f[0], hy - 8.5 + d * 1.4 + fw + f[1], 1.5], [hx + 12 + f[0], hy - 8.5 + d * 1.4 + fw + f[1], 1.2]], "horn", 1 - f[2] % 2); });
  feel.ink(true);
  var head = L.head = part(), jaw = o.jaw || 0, tip = up ? by(0, 0.1) : 0; // jaws that open and shut
  function J(x, y) { var c = Math.cos(tip), s = Math.sin(tip); return [hx + x * c - y * s, hy + x * s + y * c]; }
  function claw(a, b, c, dim) { a = J(a[0], a[1]); b = J(b[0], b[1]); c = J(c[0], c[1]); head.limb([[a[0], a[1], 1.7], [b[0], b[1], 1.3], [c[0], c[1], 0.7]], "horn", dim); }
  claw([3, 3], [7, 4.5 + jaw], [9.6, 2 + jaw], 0); claw([4, 2], [8.4, 1.5 - jaw], [10.8, -1.6 - jaw], -1);
  head.body(hx, hy, 5.8, 5, tip, "leg"); head.ink();
  var eye = L.eye = part(), e = J(2.2, -0.8); eye.keep = true;
  if (dazed || back) for (i = -1; i < 2; i++) { eye.dot(e[0] + i, e[1] + i, "horn", 5); eye.dot(e[0] + i, e[1] - i, "horn", 5); }
  else { eye.body(e[0], e[1], 2.5, 2.6, 0, "amber", 0, function (u, v, k) { return k + (up ? 1 : 0); }); eye.dot(e[0] - 1, e[1] - 1, "amber", 5); if (up) eye.line([[e[0] - 2, e[1] - 3], [e[0] + 2, e[1] - 1]], "leg", 0); }
  var neck = L.neck = part();
  neck.body(up ? by(9, 10) : 9, cy - 2, 5.8, 7.4, up ? by(0.1, 0.55) : 0.1, "violet", 0, function (u, v, k) { return v > 0.62 ? null : v > 0.44 ? 0 : Math.abs(v + 0.1) < 0.08 ? k - 1 : k; });
  neck.ink();
  var W2 = L.wings = part(); // the flight wings, folded on the bare back
  if (up) { W2.wing(10, cy - 6, PI - 0.1 - (o.flutter || 0) * 0.03, by(26, 33), 1.9, "wing", 1, true); W2.wing(9, cy - 4, PI - 0.02 - (o.flutter || 0) * 0.02, 26, 2.2, "wing", 0, true); W2.ink(true); }
  // the wing cases: a dome cut flat below, grooved from front to tail, with a pale rim
  var shell = L.shell = up ? new Part().turn(o.tilt, cx + 13, cy - 1) : part(), sx = up ? cx + by(0, 1.5) : cx, sy = cy + 0.5;
  shell.body(sx, sy, 16, 14.4, 0, "violet", 0.06, function (u, v, k) {
    if (v > 0.1) return null;
    if (v > 0) return up || back ? 1 : 3;
    if (v > -0.09) return 0;
    var lat = Math.asin(clamp(v / Math.sqrt(Math.max(0.02, 1 - u * u * 0.94)), -1, 1)) / PI * 2, g = (-lat * 3.6 + 0.12) % 1;
    if (Math.abs(u) < 0.92 && g < 0.16) return k - 1;
    return g < 0.36 && k === 2 && u < 0.4 ? 3 : k;
  });
  if (!back) { shell.body(sx - 6, sy - 10.2, 4.6, 1.2, -0.3, "violet", 0, function () { return 5; }); shell.body(sx + 1, sy - 12.3, 1.4, 0.8, 0, "violet", 0, function () { return 5; }); }
  shell.ink();
  var spots = L.spots = up ? new Part().turn(o.tilt, cx + 13, cy - 1) : part(); spots.keep = true;
  [[-8.5, -4.8, 2.6], [0, -7.6, 3.5], [8.5, -4.8, 2.6]].forEach(function (s) { spots.body(sx + s[0], sy + s[1], s[2], s[2], 0, "lime", 0, function (u, v) { var d = u * u + v * v; return d > 0.62 ? 0 : d > 0.36 ? 2 : d > 0.12 ? 3 : 4; }); });
  if (back) for (i in L) L[i].mirror(); // its head stays on the right
  return L;
}
var frames = [], i;
for (i = 0; i < 8; i++) frames.push({ walk: i / 8, jaw: i > 5 ? 1 : 0 });
for (i = 0; i < 4; i++) frames.push({ daze: i / 4 });
for (i = 0; i < 4; i++) frames.push({ kick: i / 4 });
frames.push({ tilt: 0.3 }, { tilt: 0.75, flutter: 2 }, { tilt: 1.12 });
for (i = 0; i < 4; i++) frames.push({ tilt: 1 + 0.04 * (i % 2), rake: i / 4, jaw: 1 });
for (i = 0; i < 6; i++) frames.push({ tilt: 1 + 0.05 * wave(i / 3), walk: i / 6, far: 7, flutter: i % 2 * 2, jaw: 1 });
frames.push({ tilt: 0.9 });
if (NAME === "beetle-turns") { // libs/beetle.lua: dazed, rocking on its feet: seven tilts for each of its four; then turning over in the air
  frames = [];
  for (i = 0; i < 28; i++) frames.push({ daze: (i % 4) / 4, rock: (Math.floor(i / 4) - 3) * 0.055 });
  for (i = 0; i < 24; i++) frames.push({ kick: (i % 8) / 8, spin: i * PI / 12 });
  [[0.08, 0.1], [0.28, 0.25], [0.52, 0.45], [0.78, 0.65], [1.02, 0.85], [1.14, 1], [1.07, 1]].forEach(function (q) { frames.push({ tilt: q[0], rise: q[1], flutter: 2 * q[1] }); }); // its shield goes up
  [1.12, 0.96, 0.84, 0.9].forEach(function (t) { frames.push({ tilt: t }); }); // it stops short, and the shield nods
}
draw(frames, pose);

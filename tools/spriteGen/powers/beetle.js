// The beetle's shield keeps every blow it takes: each lights a spot. With all three lit it gives them back.
function keeps(o) {
  var L = pose(o), s = L.spots = new Part().turn(o.tilt, 9, -7.5), i, j; s.keep = true;
  [[-8.5, -4.8, 2.6], [0, -7.6, 3.5], [8.5, -4.8, 2.6]].forEach(function (q, n) { var on = [2, 1, 0][n] < o.lit; s.body(-2.5 + q[0], -6 + q[1], q[2] + (on ? 0.9 : 0), q[2] + (on ? 0.9 : 0), 0, on ? "lime" : "violet", 0, function (u, v) { var d = u * u + v * v; return on ? (d > 0.75 ? 2 : d > 0.4 ? 4 : 5) : d > 0.6 ? 0 : 1; }); });
  var w = L.blow = new Part(); w.keep = true;
  if (o.hit) { for (i = 0; i < 7; i++) { var a = -1.2 + i * 0.4; w.limb([[21 + Math.cos(a) * 5, -20 + Math.sin(a) * 7, 1.3], [21 + Math.cos(a) * (9 + 4 * (i % 2)), -20 + Math.sin(a) * (11 + 4 * (i % 2)), 0.6]], "lime", -3); } }
  if (o.wave != null) for (i = 0; i < 3; i++) { var r = 14 + o.wave * 78 - i * 13; if (r < 8) continue; for (j = 0; j <= 40; j++) { var b = -1.15 + j / 40 * 1.75, th = (3.6 - i) * Math.cos((j / 40 - 0.5) * PI) * (1.15 - o.wave * 0.5); if (th < 0.6) continue; var X = 12 + Math.cos(b) * r, Y = -14 + Math.sin(b) * r * 0.86; if (Y < 0) w.body(X, Y, th, th, 0, "lime", 0, function (u) { return u > 0.2 ? 5 : 4 - i; }); } }
  return L;
}
var hold = function (lit, hit, t) { return { tilt: 1 + (hit ? 0.1 : 0.03 * t), rake: null, lit: lit, hit: hit, jaw: hit ? 0 : 1, walk: hit ? 0.1 : null }; };
paint([hold(0, 0, 0), hold(0, 0, 1), hold(1, 1, 0), hold(1, 0, 0), hold(1, 0, 1), hold(2, 1, 0), hold(2, 0, 0), hold(2, 0, 1), hold(3, 1, 0), hold(3, 0, 0), hold(3, 0, 1), hold(3, 0, 0)]
  .concat([{ tilt: 1.3, lit: 3, jaw: 1, flutter: 2 }, { tilt: 0.7, lit: 3, wave: 0.05, jaw: 1 }, { tilt: 0.55, lit: 0, wave: 0.35, jaw: 1 }, { tilt: 0.6, lit: 0, wave: 0.65 }, { tilt: 0.8, lit: 0, wave: 0.95 }]), keeps);

// The leech: loops along, feels for you, drinks light until it glows, and rolls off full. Goes right; it is on the origin.
R.olive = ["#1a2028", "#36442c", "#5c6c34", "#889644", "#b8c06a", "#e8e8a8"];
R.rusty = ["#4a1420", "#8c3024", "#cc5c2c", "#f09444", "#ffc87c", "#ffecc0"];
function skin(full) { return function (t, v, k, s) {
  if (full) { var q = Math.abs(v), g = full * (1.25 - q * q * 1.3) * Math.sin(PI * clamp(t, 0.04, 0.96)); if (g > 0.35) return ["glow", clamp(Math.round(g * 4.4), 1, 5)]; }
  if (Math.abs(Math.abs(v + 0.15) - 0.4) < 0.16 && s % 6 < 2.2) return ["rusty", k > 1 ? 3 : 2];
  return s % 3 < 1 ? k - 1 : k; }; }
// p: its body from tail to head; full 0..1; feet: which ends sit on the ground
function pose(o) {
  var L = {}, b = L.body = new Part(), p = o.p, h = p[p.length - 1], g = p[0];
  b.tube(p, "olive", skin(o.full || 0)); if (!o.air) b.cut(0); b.ink();
  var s = L.suckers = new Part(); s.body(g[0], Math.min(-2, g[1]), o.air ? 4 : 7, o.air ? 5 : 3, 0, "olive", 0, function (u, v, k) { return k + 1; });
  var m = p[p.length - 2], a = Math.atan2(h[1] - m[1], h[0] - m[0]); if (o.down) s.body(h[0], -2, 5, 2.6, 0, "olive", 0, function (u, v, k) { return k + 1; }); else { s.body(h[0] + Math.cos(a) * 2, h[1] + Math.sin(a) * 2, 2.4, 5, a, "olive", 0, function (u, v, k) { return k + 1; }); s.body(h[0] + Math.cos(a) * 3, h[1] + Math.sin(a) * 3, 1.4, 3.2, a, "rusty", 0, function () { return 1; }); }
  s.ink(); return L;
}
// a loop between two suckers x0 and x1, as high as is left of its length
function loop(x0, x1, lift) { var w = x1 - x0, h = Math.sqrt(Math.max(30, 62 * 62 - w * w)) * 0.62; return [[x0, -3, 5], [x0 + w * 0.12, -h * 0.62 - 3, 6.4], [x0 + w * 0.5, -h - 5, 6.4], [x0 + w * 0.88, -h * 0.62 - 3 - lift * 0.5, 5], [x1, -3 - lift, 3.4]]; }
function sway(x, y) { return [[-22, -3, 5.4], [-21, -18, 6.6], [-12 + x * 0.25, -33 + y * 0.4, 5.8], [x * 0.7 + 2, -44 + y * 0.8, 4.6], [x + 14, -46 + y, 3]]; }
var f = [[-26, 28, 0], [-14, 28, 0], [2, 28, 0], [12, 28, 0], [12, 46, 12], [12, 60, 4]].map(function (q, i) { var d = -i * 0; return { p: loop(q[0] - 14 + d, q[1] - 14 + d, q[2]), down: q[2] === 0 }; })
  .concat(seq(4, function (t) { return { p: sway(wave(t) * 13, -Math.abs(wave(t)) * -4) }; }))
  .concat([{ p: [[-22, -3, 5.4], [-24, -14, 7], [-18, -24, 7.4], [-6, -24, 6], [4, -20, 3.6]] }, { p: [[-22, -3, 5], [-4, -14, 5], [18, -21, 4.4], [42, -28, 3]] }])
  .concat(seq(4, function (t, i) { var q = 0.35 + i * 0.2, r = wave(i / 2 + 0.25) * 1; return { full: q, p: [[-28, -3, 4.4], [-26, -18, 6 + i * 0.8], [-12, -30, 7 + i + r], [4, -24, 6 + i * 0.7 - r], [12, -14, 3.6]] }; }))
  .concat(seq(4, function (t, i) { var a = t * 2 * PI, c = Math.cos(a), s = Math.sin(a), q = function (x, y, r) { return [x * c - y * s, -14 - 11 * Math.abs(s) + x * s + y * c, r]; }; return { full: 1, air: true, p: [q(-23, 3, 4), q(-12, -1, 11), q(0, -2, 14), q(12, -1, 11), q(23, 3, 4)] }; }));
draw(f, pose);

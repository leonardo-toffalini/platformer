// The full leech has drunk more than a light: it takes the frog's shape, and hops off with the frog's jump.
function as(full) { return function (u, v, k) { var g = full * (1.2 - u * u * 0.7 - v * v * 0.9); if (Math.abs(Math.abs(v + 0.1) - 0.45) < 0.12 && Math.abs(u * 7 % 1) < 0.4) return ["rusty", 3]; return g > 0.45 ? ["glow", clamp(Math.round(g * 3.9), 1, 5)] : k; }; }
// air 0..1: legs stretched out behind; m: how much of a frog it is yet
function frog(o) {
  if (o.p) return pose(o);
  var L = {}, m = o.m, air = o.air || 0, y = o.y || 0, w = o.wob || 0, b = L.body = turned(o.a || 0, 0, -14, 0, y);
  function leg(dim, d) { var hip = [-11 + d, -10], kn = [mix(-4, -24, air) + d, mix(-19, -8, air)], ft = [mix(-13, -40, air) + d, mix(-2, 2, air)]; b.limb([[hip[0], hip[1], 6 * m], [kn[0], kn[1], 4.2 * m], [ft[0], ft[1], 2.8 * m]], "olive", dim); b.body(ft[0] + mix(5, -2, air), ft[1], 5 * m, 2 * m, air * 0.5, "olive", 0, function (u, v, k) { return k + 1; }); }
  function arm(dim, d) { b.limb([[10 + d, -9, 3.4 * m], [mix(15, 23, air) + d, mix(-5, -9, air), 2.6 * m], [mix(16, 31, air) + d, mix(-2, -13, air), 2.4 * m]], "olive", dim); b.body(mix(18, 32, air) + d, mix(-1.6, -13, air), 3.4 * m, 1.8 * m, 0, "olive", 0, function (u, v, k) { return k + 1; }); }
  leg(1, 4); arm(1, 4); b.body(-2, -14 - w, 18 + w, 11.5 + (1 - m) * 2 + w, -0.28 * m, "olive", 0, as(o.full)); b.body(14 * m + 2, -20 * m - 8 * (1 - m), 11, 9, -0.1, "olive", 0, as(o.full)); leg(0, 0); arm(0, 0); if (!o.y) b.cut(0); b.ink();
  var s = L.suckers = turned(o.a || 0, 0, -14, 0, y); // no face: two suckers where the eyes should be, and the wet ring of its mouth
  if (m > 0.5) { [[10, -29], [18, -28]].forEach(function (e) { s.body(e[0], e[1], 4.6, 4.6, 0, "olive", 0, function (u, v, k) { return k + 1; }); s.body(e[0] + 1, e[1], 2.6, 2.8, 0, "rusty", 0, function (u, v) { return u * u + v * v < 0.3 ? 0 : 2; }); }); }
  s.body(25 * m + 1, -17 * m - 7 * (1 - m), 2, 4.4, 0, "rusty", 0, function (u) { return u > 0 ? 1 : 3; }); s.ink();
  if (o.go != null) { var g = L.light = new Part(); g.keep = true; for (var i = 0; i < 3; i++) { var q = clamp(o.go - i * 0.12, 0, 1); g.spark(4 - q * 30 + wave(q + i / 3) * 5, -24 - q * 42, 4.6 - i * 1.3, 1); } }
  return L;
}
var F0 = seq(4, function (t) { var a = t * 2 * PI, c = Math.cos(a), s = Math.sin(a), q = function (x, y, r) { return [x * c - y * s, -14 - 11 * Math.abs(s) + x * s + y * c, r]; }; return { full: 1, air: true, p: [q(-23, 3, 4), q(-12, -1, 11), q(0, -2, 14), q(12, -1, 11), q(23, 3, 4)] }; });
paint(F0.concat([0.15, 0.4, 0.65, 0.85, 1].map(function (m, i) { return { m: m, full: 1, wob: i % 2 ? 2 : 0 }; }),
  [0, 1, 0, 0.5].map(function (w) { return { m: 1, full: 1, wob: w }; }),
  [[-0.05, 0, 0], [-0.4, -14, 0.9], [-0.25, -30, 1], [0, -36, 0.8], [0.25, -24, 0.4], [0.05, 0, 0]].map(function (q) { return { m: 1, full: 1, a: q[0], y: q[1], air: q[2] }; }),
  seq(4, function (t, i) { return { m: [0.9, 0.6, 0.35, 0.15][i], full: [0.6, 0.3, 0, 0][i], go: 0.2 + i * 0.26 }; })), frog);

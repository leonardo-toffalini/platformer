// The backswimmer: lives upside down in half a seed pod, with two long oars. Its head is to the right; the origin is its middle.
R.husk = ["#2c1a24", "#5c3a30", "#8c6040", "#b88c54", "#dcbc80", "#f6e8b8"];
R.under = ["#2a2a2c", "#565a3c", "#878c4e", "#b4b868", "#dcdc98", "#f8f6cc"];
R.ruby = ["#2c0a1e", "#701a30", "#b83440", "#ea6456", "#ffa684", "#fff0dc"];
// a: turned; oar: -1 back .. 1 forward; bow: 0..1 feathered; wet: drops; w: legs folding
function pose(o) {
  var L = {}, a = o.a || 0, y = o.y || 0; function part() { return turned(a, 0, 0, 0, y); }
  function oar(p, x, q, dim) { // swings from its root at the shoulder; the fringe spreads on the pull
    var an = -PI / 2 + q * 1.05, ex = x + Math.cos(an) * 19, ey = -8 + Math.sin(an) * 13, bn = an + q * 0.35, fx = ex + Math.cos(bn) * 28, fy = ey + Math.sin(bn) * 12, i;
    p.limb([[x, -7, 3], [ex, ey, 2.3]], "under", dim); p.limb([[ex, ey, 2.1], [fx, fy, 1.1]], "under", dim);
    for (i = 1; i < 8; i++) { var t = i / 8, sx = mix(ex, fx, t), sy = mix(ey, fy, t), l = o.shut ? 2 : 6 - t * 2; p.line([[sx, sy], [sx - Math.sin(bn) * l * (q > 0 ? -1 : 1) - 1, sy + Math.abs(Math.cos(bn)) * l]], "under", 3 - dim); }
  }
  var f = L.oarFar = part(); oar(f, 9, o.far == null ? o.oar * 0.85 + 0.1 : o.far, 1); f.ink();
  var hull = L.hull = part(); // the pod: ribbed, with a chipped rim
  hull.body(-2, -2, 35, 16, 0, "husk", 0.12, function (u, v, k) { if (v < 0.02 + 0.05 * wave(u * 3)) return null; var q = (Math.asin(clamp(v / Math.sqrt(Math.max(0.03, 1 - u * u)), -1, 1)) * 3 + 10) % 1; return q < 0.22 ? k - 1 : v < 0.2 ? k + 2 : k + (q < 0.5 ? 1 : 0); });
  hull.limb([[-35, -2, 1.8], [-42, -5, 1]], "husk"); hull.ink();
  var b = L.belly = part(); // the pale belly it shows to the sky, keeled and ringed
  b.body(-3, -5, 30, 9.5, 0, "under", 0.12, function (u, v, k) { if (v > 0.55) return null; var q = (u * 5 + v * 0.8 + 20) % 1; return q < 0.17 ? k - 1 : Math.abs(v + 0.25) < 0.1 ? k + 1 : k; }); b.ink();
  var h = L.head = part(); h.body(29, -4, 9.5, 9, 0, "under"); h.limb([[36, -6, 2.4], [43, -10, 1.6], [47, -13, 0.7]], "thorn", -1); h.ink();
  var e = L.eye = part(); e.body(31, -2, 6, 6.4, 0, "ruby", 0, function (u, v, k) { return u < -0.15 && u > -0.6 && v < -0.2 && v > -0.6 ? 5 : k + 1; }); e.ink();
  var s = L.legs = part(); [[14, 0], [20, 0.4]].forEach(function (q, i) { var c = wave(o.t + q[1]) * 2; s.limb([[q[0], -9, 2], [q[0] + 3, -17 + c * 0.4, 1.6], [q[0] + 11, -15 + c, 0.9]], "under", i); }); s.ink();
  var n = L.oarNear = part(); oar(n, 1, o.oar, 0); n.ink();
  if (o.wet != null) { var d = L.drops = new Part(); d.spray(0, 34, 9, o.wet, 38, 34, "drop", 5, 1.5); }
  return L;
}
draw(seq(6, function (t) { return { t: t, oar: -0.95 + wave(t) * 0.16, far: 0.95 - wave(t) * 0.16, y: Math.round(wave(t + 0.2)) }; }).concat(
  [{ t: 0, oar: 0.8, a: -0.25, y: 2 }, { t: 0.2, oar: 1.05, a: -0.6, y: 4 }, { t: 0.4, oar: -0.7, a: -0.95, shut: true, wet: 0.2 }, { t: 0.5, oar: -1.1, a: -1.05, shut: true, wet: 0.5 }],
  [{ t: 0.7, oar: -0.5, a: -0.3, wet: 0.8 }, { t: 0.8, oar: 0.2, a: 0.4 }, { t: 0.95, oar: -0.7, far: 0.7, a: 0.7 }]), pose);

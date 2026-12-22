// The caddisfly larva: a shy pedlar in a case of whatever it found. Faces right; the case lies on the origin.
R.twig = ["#201822", "#46343a", "#705444", "#9a7858", "#c4a47c", "#e8d4a8"];
R.grey = ["#262634", "#4a4c58", "#74787c", "#a0a49c", "#c8ccbc", "#eeeede"];
R.larva = ["#54402e", "#9c8250", "#d0b878", "#eedca0", "#fff6cc", "#ffffff"];
R.berry = ["#3c0a24", "#8c1c34", "#d03a44", "#ff7466", "#ffb49c", "#ffffff"];
R.snail = ["#3a2028", "#6e4430", "#a4703c", "#d09c54", "#eecb84", "#fff0c4"];
// out 0..1: how far it leans out; walk; look; ring: the bell; hop: the case jolts
function pose(o) {
  var L = {}, out = o.out, q = o.walk == null ? 0 : wave(o.walk), dy = -(o.hop || 0) - (o.walk == null ? 0 : Math.max(0, q) * 1.5), a = -(o.hop || 0) * 0.02, i; function part() { return turned(a, -30, 0, 0, dy); }
  var dr = L.door = part(); dr.body(47, -17, 6, 14, 0, "ink", 0, function (u, v) { return u * u + v * v > 0.7 ? ["twig", 1] : 0; }); dr.ink();
  if (out > 0.02) {
    var bd = L.larva = part(), hx = 38 + out * 24, hy = -18 - out * 2 + (o.nod || 0), gx = o.walk == null ? 0 : q * 4;
    bd.tube([[36, -15, 8], [38 + out * 10, -14, 8], [hx - 3, -15, 6.5]], "larva", function (t, v, k, s) { return s % 6 < 1.3 ? k - 1 : k; });
    if (out > 0.5) [[0, 0], [6, 0.35], [12, 0.7]].forEach(function (z, j) { var g = o.walk == null ? [0, 0] : gait(o.walk + z[1], 5, 4), f = [48 + z[0] + g[0] + (j === 2 ? 4 : 0), Math.min(0, g[1]) - dy]; bd.leg([44 + z[0] + gx * 0.2, -11], f, 7, 8, -1, 2, "larva", j % 2, 2); }); bd.ink();
    var hd = L.head = part(); hd.body(hx + 3, hy, 11.5, 11.5, 0, "larva", 0, function (u, v, k) { return Math.abs(u + 0.55 - v * v * 0.2) < 0.08 ? k - 1 : k; }); hd.limb([[hx + 9, hy + 8, 2], [hx + 13, hy + 9, 0.9]], "larva", 0); hd.ink();
    var ey = L.eye = part(); ey.eye(hx + 6, hy - 1, 6.6, "amber", o.look == null ? 0.4 : o.look, o.lookY || 0, o.blink ? 0.7 : 0, 0, "larva"); if (!o.blink) { ey.dot(hx + 4, hy - 4, "larva", 5); ey.dot(hx + 5, hy - 4, "larva", 5); }
    if (o.wave) { var hn = L.hand = part(); hn.limb([[hx - 3, -10, 2], [hx + 9, -4 - o.wave * 3, 1.6], [hx + 16, -10 - o.wave * 7, 1]], "larva", 0); hn.ink(); }
  }
  var c = L.case = part(), n = 0; // twigs laid along it like shingles, the back ones first, all bound with silk
  c.body(-4, -16, 52, 15, 0, "twig", 0, function (u, v, k) { return k - 1; });
  for (i = 0; i < 62; i++) { var u = i / 61, x = -60 + u * 92, v = i * 0.382 % 1 * 2 - 1, y = -16 + v * 14.5, l = 13 + hash(i, 2) * 15, d = (hash(i, 3) - 0.5) * 5, kind = hash(i, 4), r = 1.5 + hash(i, 5) * 0.9, z = v < -0.4 ? -1 : v > 0.5 ? 1 : 0;
    if (x + l > 52) l = 52 - x; var tw = part(); tw.limb([[x, clamp(y - d, -32, -2), r * 0.7], [x + l, clamp(y, -30, -2), r]], kind > 0.8 ? "grey" : kind < 0.12 ? "moss" : "twig", z); if (kind < 0.8 && kind > 0.55) tw.dot(x + l, y, "twig", 4); tw.ink(i % 3 !== 0); c.stamp(tw); }
  c.keep = true; [-26, 8, 36].forEach(function (x, j) { c.line([[x, -31], [x + 3, -20], [x + 3, -10], [x, -2]], "drop", 3); }); c.ink();
  var g = L.goods = part(); // what it couldn't leave behind
  g.body(-14, -18, 8, 7.6, 0, "snail", 0, function (u, v, k) { var r = Math.sqrt(u * u + v * v), th = Math.atan2(v, u) / (2 * PI); return ((r * 2 - th) % 1 + 1) % 1 < 0.24 ? Math.max(0, k - 2) : k + 1; }); g.ink();
  var e = part(); e.body(15, -7, 4.6, 4.6, 0, "berry"); e.dot(14, -9, "berry", 5); e.body(-33, -9, 4.6, 3.4, 0.2, "grey", 0, function (u, v, k) { return k + 1; }); e.ink(); g.stamp(e);
  var lg = L.light = part(); lg.body(25, -22, 6.4, 6.4, 0, "reed", 0, function (u, v, k) { return u * u + v * v > 0.5 ? k : null; }); lg.ink(); lg.spark(25, -22, 4.6, 0.8 + (o.glow || 0) * 0.2);
  var bl = L.bell = part(), s = o.ring || 0; bl.tube([[34, -29, 1.8], [40, -42, 1.6], [52, -46, 1.3], [58, -42, 1]], "reed"); bl.line([[58, -42], [58 + s * 2, -37]], "reed", 4); bl.body(58 + s * 4, -32, 4.6, 5.4, -s * 0.35, "reed", 0, function (u, v, k) { return v > 0.72 ? 0 : v > 0.4 ? k + 1 : k; }); bl.dot(58 + s * 5.5, -26, "reed", 1); bl.ink();
  return L;
}
draw([{ out: 0.35, look: 0.6, glow: 0 }, { out: 0.7, look: 0.6, lookY: -0.3, glow: 1 }, { out: 1, look: 0.6, wave: 0.4 }, { out: 1, look: 0.6, wave: 1, nod: -1, glow: 1 }, { out: 1, look: 0.6, wave: 0.5, glow: 0 }, { out: 1, blink: true, glow: 1 }].concat(
  seq(6, function (t) { return { out: 1, walk: t, look: 0.4, ring: wave(t) * 0.4, glow: t }; }), [{ out: 0.5, look: 0.7, lookY: 0, hop: 2, ring: -1 }, { out: 0, hop: 1, ring: 1 }, { out: 0, ring: -0.7 }], [{ out: 0, ring: 0.4, glow: 1 }, { out: 0, ring: 0, glow: 0 }]), pose);

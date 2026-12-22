// The pond turtle: old, slow, with a garden on its back. Faces right; its feet are on the origin.
R.slate = ["#141a26", "#28343e", "#445458", "#687a74", "#98a894", "#d2dabc"];
R.fleck = ["#6a4418", "#b07c20", "#e0b030", "#f8d850", "#fff098", "#fffcd8"];
R.under = ["#33241e", "#64482a", "#98753c", "#c4a458", "#e6d08c", "#faf0c4"];
R.cap = ["#5a2028", "#a04434", "#dc7a48", "#f8ac70", "#ffd8a4", "#fff4dc"];
// walk/swim 0..1; tuck 0..1: head and legs in; a: turned; dip: pressed down by a landing
function pose(o) {
  var L = {}, a = o.a || 0, t = o.tuck || 0, dy = (o.dy || 0) + (o.dip || 0) + (o.walk == null ? 0 : -Math.abs(wave(o.walk)) * 1.2), dx = o.dx || 0, i; function part() { return turned(a, 0, -30, dx, dy); }
  function skin(tt, v, k, s) { return hash(Math.floor(s / 3), Math.floor((v + 1) * 4)) > 0.86 && v < 0.6 ? ["fleck", 2] : k; }
  function legs(p, ph, dim) { [[-46, -16, -50, 0], [36, -16, 44, 0.5]].forEach(function (q, j) { if (o.swim != null) { var w = wave(o.swim + ph + q[3]) * (j ? 14 : 9), x = q[0] + (j ? 4 : -4); p.tube([[x, -16, 9], [x + (j ? 8 : -14) - w * 0.5, -2 + Math.abs(w) * 0.2, 8], [x + (j ? 4 : -28) - w * 1.3, 11 - Math.abs(w) * 0.4, 5]], "slate", function (tt, v, k, s, nx, ny) { return skin(tt, v, k, s) === k ? k - dim : skin(tt, v, k, s); }); return; }
      var g = o.walk == null ? [0, 0] : gait(o.walk + ph + q[3], 8, 6), fx = q[2] + g[0] + (dim ? 8 : 0) - (j ? 1 : -1) * t * 12, h = p.at(q[0], q[1] - 2); p.limb([[h[0], h[1], 10], [fx + dx * 0.5, -6 + g[1], 8]], "slate", dim, true); p.limb([[fx - 2 + dx * 0.5, -4 + g[1], 4.6], [fx + 6 + dx * 0.5, -3.4 + g[1], 3.8]], "slate", dim, true); for (i = 0; i < 3; i++) p.limb([[fx + 4 + i * 3 + dx * 0.5, -2 + g[1], 1.2], [fx + 7 + i * 3 + dx * 0.5, -1 + g[1], 0.7]], "thorn", dim, true); }); }
  var lf = L.legsFar = part(); legs(lf, 0.5, 1); lf.ink();
  var tl = L.tail = part(); tl.tube([[-58 + t * 8, -18, 6], [-74 + t * 10, -12, 4], [-86 + t * 16, -6 + wave((o.walk || o.swim || 0)) * 3, 1.2]], "slate", skin); tl.ink();
  var nk = 1 - t, hx = 58 + nk * 32, hy = -28 - nk * 14 * (o.low ? -0.1 : 1) + (o.nod || 0), n = L.neck = part(); n.tube([[46, -24, 11], [56 + nk * 10, -26 - nk * 3, 9.5], [hx - 4, hy + 3, 8.5]], "slate", function (tt, v, k, s) { return Math.abs(v + 0.1) < 0.12 || Math.abs(v - 0.5) < 0.1 ? ["fleck", 2] : s % 6 < 1.3 ? k - 1 : k; }); n.ink();
  var h = L.head = part(); h.body(hx + 6, hy, 15, 11, 0.06, "slate", 0.16, function (u, v, k) { if (v > 0.42 && v < 0.54 && u > -0.1) return 0; return hash(Math.round(u * 8), Math.round(v * 6)) > 0.7 && u * u + v * v < 0.8 && Math.abs(v) > 0.1 ? ["fleck", v > 0 ? 3 : 2] : k; }); h.ink();
  var e = L.eye = part(); e.eye(hx + 10, hy - 3, 3.6, "amber", 0.4, 0, o.blink ? 1 : 0.28, 0, "slate");
  var u0 = L.under = part(); u0.body(-2, -17, 64, 9, 0, "under", 0, function (u, v, k) { return (u * 5 + 20) % 1 < 0.05 ? k - 1 : k; }); u0.ink();
  var s = L.shell = part(); // tall plates with growth rings, moss creeping down from the top
  s.body(-6, -23, 72, 43, 0, "slate", 0, function (u, v, k, nx, ny) { if (v > 0.05) return null;
    var rim = v > -0.24 - 0.02 * Math.cos(u * 6), n0 = rim ? 7 : 4.4, w = u * n0 / 2 + 20.5, f = w % 1, e0 = Math.min(f, 1 - f) * 2; if (Math.abs(v + 0.24) < 0.025) return 0; if (e0 < (rim ? 0.09 : 0.055)) return 0;
    var edge = rim ? 0 : 0.18 * Math.sin(u * 13) + 0.1 * Math.sin(u * 29 + 1), m = v < -0.5 - edge * 0.8 - 0.16 * u * u, c = hash(Math.round(u * 26), Math.round(v * 15));
    if (!rim && m) return ["moss", clamp(k + (c > 0.72 ? 1 : c < 0.25 ? -1 : 0), 0, 4)]; if (!rim) { var ring = (Math.max(e0 * 0.8, 0) * 5 + Math.abs(v + 0.55) * 7) % 1; return ring < 0.25 ? k - 1 : k; } return e0 < 0.3 ? k + 1 : k; }); s.ink();
  var g = L.garden = part(), sw = wave(o.t || 0) * 1.2; function shroom(x, y, h0, r) { g.limb([[x, y, 1.8], [x + sw * 0.4, y - h0, 1.5]], "thorn", -1); g.body(x + sw * 0.5, y - h0 - 1, r, r * 0.8, 0, "cap", 0, function (u, v, k) { return v > 0.35 ? null : v > 0.12 ? 1 : k + (hash(Math.round(u * 5), Math.round(v * 5)) > 0.8 ? 1 : 0); }); }
  shroom(-42, -57, 10, 7); shroom(-31, -61, 14, 6); shroom(24, -62, 8, 5.4);
  g.tube([[42, -53, 1.4], [44 + sw * 0.5, -64, 1.2], [48 + sw, -74, 0.8]], "moss"); [[44, -64, -2.5, 9], [46, -68, -0.5, 9], [48, -74, -1.5, 8]].forEach(function (q) { g.body(q[0] + sw + Math.cos(q[2]) * q[3] * 0.6, q[1] + Math.sin(q[2]) * q[3] * 0.6, q[3] * 0.6, 2.8, q[2], "moss", 0, function (u, v, k) { return Math.abs(v) < 0.2 ? k : k + 1; }); }); g.ink();
  var ln = L.legsNear = part(); legs(ln, 0, 0); ln.ink(); return L;
}
draw(seq(4, function (t, i) { return { t: t, blink: i === 3, nod: [0, 0, 1, 1][i] }; }).concat(seq(8, function (t) { return { walk: t, t: t * 2, nod: wave(t * 2) }; }), [{ dip: 1, tuck: 0.4, t: 0.2 }, { dip: 2, tuck: 0.9, t: 0.6 }],
  seq(6, function (t) { return { swim: t, low: true, t: t, dy: Math.round(wave(t) * 1.4) }; }), [{ swim: 0.2, a: 0.2, low: true, t: 0.1, dy: 4 }, { swim: 0.45, a: 0.42, low: true, t: 0.4, dy: 14 }, { swim: 0.7, a: 0.55, low: true, t: 0.7, dy: 30 }]), pose);

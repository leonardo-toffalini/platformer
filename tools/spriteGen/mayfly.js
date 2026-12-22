// The mayfly: lives for a day, and holds the frog up once. Faces right; the origin is its middle.
R.paper = ["#6a4a4c", "#b08c70", "#dcc498", "#f6e8be", "#fffbe2", "#ffffff"];
R.leafw = ["#c8b89840", "#e8dcc070", "#fff4d890", "#fff8e4d0", "#fffdf0f0", "#ffffffff"];
function pose(o) {
  var L = {}, a = o.a || 0, y = o.y || 0, f = o.flap; function part() { return turned(a, 0, 0, 0, y); }
  var t = L.tails = part(); [[-11, -1], [0, 0], [10, 1]].forEach(function (q) { var s = wave(o.t + q[1] * 0.12) * 3; t.tube([[-19, 3, 1.1], [-32, 6 + q[0] * 0.4 + s * 0.4, 0.8], [-54, 8 + q[0] + s, 0.6]], "paper", function (u, v, k, p) { return p % 7 < 1.5 ? 2 : 4; }); });
  function wing(p, x, up, dim) { p.keep = true; // upright, rounded like a petal, veined from the root
    var an = up, l = 38 - dim * 4, c = Math.cos(an), s = Math.sin(an); p.body(x + c * l / 2, -5 + s * l / 2, l / 2, 11 - dim * 1.5 - (o.fold || 0) * 3, an, "leafw", -0.22, function (u, v) { if (u * u + v * v > 0.86) return 4 - dim; var q = Math.atan2(v, u + 1.15) * 5.2; return Math.abs(q - Math.round(q)) < 0.13 || Math.abs((u + 1) * 2.6 % 1 - 0.5) < 0.05 ? 3 - dim : v < 0 ? 2 - dim : 1; }); }
  var wf = L.wingFar = part(); wing(wf, 3, -PI / 2 + 0.28 + f * 0.6, 1);
  var b = L.body = part(); b.tube([[-20, 3, 2], [-8, 1, 3], [2, -2, 4], [11, -4, 5], [17, -5, 3.4]], "paper", function (u, v, k, s) { if (u < 0.62 && Math.abs(v) < 0.55 && !o.old) return ["glow", s % 5 < 1.2 ? 3 : 4]; return s % 5 < 1.2 ? k - 1 : k + 1; }); b.ink(true);
  var g = L.legs = part(); if (o.old) [[4, 0], [9, 2]].forEach(function (q) { g.limb([[q[0], 0, 1], [q[0] - 2, 7, 0.8], [q[0] - 7, 9 + q[1], 0.6]], "paper", 0); }); else { g.limb([[14, -3, 1.2], [24, -4 + wave(o.t), 1], [33, -10 + wave(o.t) * 2, 0.6]], "paper", -1); g.limb([[8, 0, 1.1], [5, 6, 0.8], [0, 8, 0.6]], "paper", 0); }
  g.ink(true);
  var h = L.head = part(); h.body(19, -6, 4.4, 4.2, 0, "paper"); h.ink(true); var e = L.eye = part(); e.keep = true; e.body(20.5, -8, 3.6, 3.4, 0, "amber", 0, function (u, v) { return o.old ? 1 : u < 0 && v < -0.2 ? 5 : v > 0.4 ? 1 : 3; });
  var wn = L.wingNear = part(); wing(wn, 0, -PI / 2 - 0.22 - f * 0.7, 0); return L;
}
draw(seq(6, function (t) { return { t: t, flap: 0.35 + wave(t) * 0.55, y: Math.round(-wave(t) * 2), a: -0.18 }; }).concat([{ t: 0.1, flap: 1.6, y: 6, a: 0 }, { t: 0.3, flap: 1.2, y: 10, a: 0.1 }, { t: 0.5, flap: 0.5, y: 5, a: 0.3 }],
  seq(4, function (t) { return { t: t, flap: -0.12 + 0.05 * wave(t), fold: 1, old: true, a: 1.05 + wave(t) * 0.16, y: 0 }; })), pose);

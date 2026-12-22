// The dragonfly: takes a light in the basket of its legs. Faces right; the origin is its chest.
R.petrol = ["#0e1c34", "#174058", "#1f6e80", "#38a4a0", "#80d8bc", "#e0fff0"];
R.ruby = ["#30081e", "#7c1c30", "#c84038", "#f87c4a", "#ffc080", "#fff4d8"];
R.dry = ["#2a1c22", "#5c4236", "#8c6a4a", "#b89664", "#dcc490", "#f6ecc4"];
R.lace = ["#c8b88038", "#d8cc9854", "#e8dcac90", "#f4ecc8d0", "#fffae0f0", "#ffffffff"];
// a: nose down; beat 0..3; carry; grab; t
function pose(o) {
  var L = {}, a = o.a || 0, i;
  if (o.shell) { var s = L.shell = new Part(); // what its young left on a reed: split down the back
    [[-6, -30, -1], [-7, -20, -1], [-5, -10, -1], [8, -30, 1], [9, -20, 1], [8, -8, 1]].forEach(function (q) { s.limb([[q[0], q[1], 2.4], [q[0] + q[2] * 13, q[1] - 6, 1.8], [q[0] + q[2] * 17, q[1] + 6, 0.9]], "dry", q[2] > 0 ? 1 : 0); });
    s.body(1, 12, 12, 28, 0, "dry", 0, function (u, v, k) { return (v * 4 + 20) % 1 < 0.18 ? k - 1 : k; }); s.body(1, -24, 13, 17, 0, "dry", 0, function (u, v, k) { return Math.abs(u - 0.1) < 0.24 - Math.abs(v) * 0.22 ? ["ink", 0] : Math.abs(u - 0.1) < 0.36 - Math.abs(v) * 0.22 ? 4 : k; }); s.body(1, -43, 12, 8, 0, "dry"); s.body(-8, -46, 5, 5, 0, "dry", 0, function (u, v, k) { return k + 1; }); s.body(10, -46, 5, 5, 0, "dry", 0, function (u, v, k) { return k + 1; }); s.ink(); return L; }
  function part() { return turned(a, 0, 0, 0, o.y || 0); }
  function wing(p, x, an, len, w, dim) { p.keep = true; var q = p.at(x, -13), A = an + a, c = Math.cos(A), s = Math.sin(A), f = Math.cos(an) < 0 ? -1 : 1; // the skeleton of a leaf: midrib, side veins, and a net between
    for (var yy = Math.floor(q[1] - len); yy <= q[1] + len; yy++) for (var xx = Math.floor(q[0] - len); xx <= q[0] + len; xx++) { var dx = xx - q[0], dy = yy - q[1], u = (dx * c + dy * s) / len, v = (-dx * s + dy * c); if (u < 0 || u > 1) continue; var h = w * Math.pow(Math.sin(PI * Math.pow(u, 0.85)), 0.72); if (Math.abs(v) > h) continue;
      var side = (u * len - Math.abs(v) * 1.1 + 200) % 9, net = (u * len + Math.abs(v) * 1.3) % 6, k = Math.abs(v) > h - 1.1 ? 4 : Math.abs(v) < 0.6 ? 5 : side < 1 ? 3 : net < 1 ? 2 : v * f < 0 ? 1 : 0; if (u > 0.82 && u < 0.89 && v * f < -h * 0.4) { p.set(xx, yy, "amber", 2); continue; } p.set(xx, yy, "lace", Math.max(0, k - dim)); } }
  var bt = [[-2.15, -2.45, -0.95, -0.7], [-2.5, -2.85, -0.6, -0.3], [-2.95, 3.0, -0.2, 0.12], [-2.6, -2.9, -0.5, -0.2]][o.beat % 4];
  var wf = L.wingsFar = part(); wing(wf, -6, bt[0] + 0.22, 92, 15, 1); wing(wf, 9, bt[2] - 0.2, 94, 14, 1);
  var tl = L.tail = part(), pts = [], w = o.t || 0; for (i = 0; i < 11; i++) pts.push([-18 - i * 14.6, 2 + i * i * 0.13 * (o.droop == null ? 1 : o.droop) + wave(w + i * 0.05) * i * 0.25, i === 0 ? 8 : 5.2 + (i > 7 ? 1.6 : 0) - (i === 10 ? 2 : 0)]);
  tl.tube(pts, "petrol", function (t, v, k, s) { var q = s % 15.5; return q < 2.6 ? ["amber", clamp(k + 1, 1, 4)] : q < 4 ? 0 : v < -0.3 && v > -0.6 ? k + 1 : k; }); var e = pts[10]; tl.limb([[e[0], e[1] - 1, 1.6], [e[0] - 10, e[1] - 6, 0.8]], "petrol"); tl.limb([[e[0], e[1] + 1, 1.6], [e[0] - 10, e[1] + 4, 0.8]], "petrol"); tl.ink();
  function legs(p, dim) { for (i = 0; i < 3; i++) { var x = -4 + i * 9, z = dim ? 3 : 0; if (o.carry) { var q = [[-27, 36], [-19, 48], [19, 42]][i]; p.limb([[x + z, 13, 2.4], [q[0] * (dim ? -0.75 : 1) + 8, q[1] * 0.7, 1.9]], "dry", dim); p.limb([[q[0] * (dim ? -0.75 : 1) + 8, q[1] * 0.7, 1.8], [8 + (i - 1) * 4, 60, 0.9]], "dry", dim); } else { var g = o.grab || 0, kx = x + z + (i - 1) * 7 + 3 + g * 9, ky = 27 - g * 3 - i; p.limb([[x + z, 12, 2], [kx, ky, 1.5]], "dry", dim); p.limb([[kx, ky, 1.4], [kx - 9 + g * 20 + i * 2, 41 + i * 2 + g * 3, 0.7]], "dry", dim); for (var j = 1; j < 4; j++) p.dot(mix(kx, kx - 8 + g * 19 + i * 3, j / 4) + 2, mix(ky, 42 + i * 3, j / 4), "dry", 3 - dim); } } }
  var ch = L.chest = part(); ch.body(0, 0, 25, 18, -0.2, "petrol", 0, function (u, v, k) { var q = (u * 1.75 + v * 0.55 + 10) % 1; return q < 0.2 && v > -0.75 ? ["amber", clamp(k + 1, 1, 4)] : q > 0.2 && q < 0.27 ? k - 1 : hash(Math.round(u * 20), Math.round(v * 14)) > 0.9 ? k + 1 : k; }); ch.ink();
  var lg = L.legs = part(); legs(lg, 1); if (o.carry) { var lt = L.light = part(); lt.keep = true; lt.spark(8, 41, 9, 0.85 + 0.15 * wave(w)); for (i = 0; i < 6; i++) lt.dot(8 + Math.cos(i * 1.05 + w * 6) * 13, 41 + Math.sin(i * 1.05 + w * 6) * 11, "glow", 3); } legs(lg, 0); lg.ink();
  var hd = L.head = part(); hd.body(28, -4, 8, 8, 0, "petrol"); hd.body(38, 3, 7, 7, 0, "amber", 0, function (u, v, k) { return k + 1; }); hd.limb([[41, 7, 2.4], [45, 11, 1]], "dry", 0); hd.ink();
  var ey = L.eye = part(); ey.body(41, -7, 14, 13, 0.25, "ruby", 0, function (u, v, k) { var d = u * u + v * v; if (d > 0.88) return 0; if (u < -0.1 && u > -0.5 && v < -0.35 && v > -0.65) return 5; if (Math.pow(u - 0.35, 2) + Math.pow(v - 0.25, 2) < 0.05) return 0; return (Math.round(u * 14) + Math.round(v * 13)) % 3 === 0 && d > 0.15 ? k : k + 1; }); ey.ink();
  var wn = L.wingsNear = part(); wing(wn, -8, bt[1], 88, 14, 0); wing(wn, 7, bt[3], 90, 14, 0); return L;
}
draw(seq(4, function (t, i) { return { beat: i, t: t, y: [0, 1, 0, -1][i] }; }).concat(seq(4, function (t, i) { return { beat: i, t: t, a: 0.5, droop: -0.6, grab: 1 }; }), seq(4, function (t, i) { return { beat: i, t: t, a: -0.08, carry: true, y: [1, 2, 1, 0][i], droop: 1.6 }; }), [{ shell: true }]), pose);

// The crested newt: struts, rears up to show his belly, and leaves poison. Faces right; his feet are on the origin.
R.night = ["#12101f", "#26263a", "#3f4256", "#62687a", "#929aa2", "#cfd6d0"];
R.flame = ["#5a1a1e", "#b0401c", "#ee7a1e", "#ffa62c", "#ffd05c", "#fff2b0"];
R.poison = ["#23401c", "#4c7c1e", "#8cbc2a", "#c4e44c", "#eefa94", "#ffffe6"];
R.silver = ["#4a5468", "#8494a4", "#b4c4c8", "#dce8e0", "#ffffff", "#ffffff"];
// walk 0..1; up 0..1: how far he has reared; sway; puff: poison
function pose(o) {
  var L = {};
  if (o.puddle != null) { var pd = L.poison = new Part(), k = 1 - o.fade; pd.body(0, 1, 44 * (0.6 + 0.4 * k), 4.4 * k + 1, 0, "poison", 0, function (u, v, q, nx) { if (v > 0.3) return 1; var h = wave(u * 3.3 + o.puddle) + wave(u * 5.1 - o.puddle); return h > 0.9 ? 4 : h > 0 ? 3 : 2; }); pd.cut(2); pd.ink(true); for (var b = 0; b < 6; b++) { var q = (o.puddle + b / 6) % 1; pd.body(-34 + b * 13 + wave(q + b) * 2, -4 - q * 22 * k, 2.2 * (1 - q * 0.6), 2.2 * (1 - q * 0.6), 0, "poison", 0, function (u, v, c) { return c + 1; }); } return L; }
  var u = o.up || 0, s = (o.sway || 0) * u, bob = o.walk == null ? 0 : Math.round(wave(o.walk * 2) * 0.8), w = o.walk == null ? 0 : wave(o.walk), tw = o.tail || 0;
  // the back from the tail to the neck, lying and reared
  var A = [[-98, -5, 1.2], [-78, -8, 4], [-56, -12, 7], [-34, -15, 11], [-8, -17 + bob, 13], [18, -17 + bob, 12.5], [36, -19 + bob, 9.5]], B = [[-98, -4, 1.2], [-78, -6, 4], [-56, -9, 7], [-34, -14, 11], [-12, -28, 13], [4 + s * 0.5, -52, 12.5], [12 + s, -72, 9.5]];
  var P = A.map(function (p, i) { return [mix(p[0], B[i][0], u), mix(p[1], B[i][1], u) - (i < 3 ? tw * (3 - i) * 1.5 : 0), p[2]]; }), c = curve(P), n = c.length;
  function along(t) { var i = clamp(Math.round(t * (n - 1)), 1, n - 2), a = c[i - 1], b = c[i + 1], l = Math.sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[1] - a[1]) * (b[1] - a[1])) || 1; return { x: c[i][0], y: c[i][1], r: c[i][2], tx: (b[0] - a[0]) / l, ty: (b[1] - a[1]) / l }; }
  var cr = L.crest = new Part(), i; // ragged flames along the back
  for (i = 0; i < 27; i++) { var t = 0.05 + i / 26 * 0.88, a = along(t), h = (i % 2 ? 20 : 12) * Math.pow(Math.sin(PI * clamp(t * 0.95 + 0.06, 0, 1)), 0.6) * (Math.abs(t - 0.4) < 0.05 ? 0.35 : 1) * (1 + u * 0.12), q = [a.x + a.ty * a.r * 0.8, a.y - a.tx * a.r * 0.8], lean = -5 + wave((o.t || 0) + t * 2) * 1.8, e = [q[0] + a.ty * h + a.tx * lean, q[1] - a.tx * h + a.ty * lean];
    cr.limb([[q[0], q[1], 3.4], [mix(q[0], e[0], 0.6), mix(q[1], e[1], 0.6), 2]], "night", 0); cr.limb([[mix(q[0], e[0], 0.6), mix(q[1], e[1], 0.6), 1.8], [e[0], e[1], 0.6]], "flame", -1); }
  cr.ink();
  function toes(p, f, d, dim) { [-1, 0, 1].forEach(function (z) { p.limb([[f[0], f[1], 1.1], [f[0] + d * (5 - Math.abs(z)), f[1] + (u > 0.5 && p.hand ? z * 3 - 2 : z * 0.5), 0.7]], "flame", dim, true); }); }
  function legs(p, ph, dim) {
    var g = o.walk == null ? [0, 0] : gait(o.walk + ph, 9, 5), H = along(0.47), F = along(0.86), f = [-36 + (dim ? 10 : 0) + g[0], g[1] - 1];
    p.leg([H.x, H.y + 5], f, 10, 10, -1, 4.6, "night", dim); toes(p, f, 1, dim - 1);
    g = o.walk == null ? [0, 0] : gait(o.walk + ph + 0.5, 9, 5); var hf = [mix((dim ? 34 : 24) + g[0], F.x + 26 + (dim ? 3 : -3), u), mix(g[1] - 1, F.y + (dim ? -10 : 8) + s * 0.6 * (dim ? 1 : -1), u)]; p.hand = true;
    p.leg([F.x + a0(u) * 5, F.y + 4], hf, 10, 11, u > 0.5 ? -1 : 1, 3.8, "night", dim); toes(p, hf, 1, dim - 1); }
  function a0(q) { return q; }
  var lf = L.legsFar = new Part(); legs(lf, 0.5, 1); lf.ink();
  var bd = L.body = new Part();
  bd.tube(P, "night", function (t, v, k, sx) { var row = Math.floor((v + 1) * 2.5), sq = (sx + row * 5.5) % 11 - 5.5, spot = sq * sq + Math.pow(((v + 1) * 2.5 % 1 - 0.5) * 9, 2) < 5 + hash(Math.floor((sx + row * 5.5) / 11), row) * 5;
    if (t < 0.4 && Math.abs(v) < 0.34) return ["silver", clamp(k + 1, 1, 4)]; if (v > 0.22 && t > 0.12) return spot ? ["night", 0] : ["flame", clamp(k + 2, 1, 4)];
    if (v > 0.05 && v < 0.22 && sx % 5 < 1.5) return ["silver", 3]; return spot && k > 0 ? k - 1 : k; }); bd.ink();
  var N = along(0.985), ha = mix(0.06, -0.28, u) + s * 0.01, hd = L.head = turned(ha, 0, 0, N.x, N.y - 1);
  hd.body(12, 0, 18, 11, 0, "night", 0.2, function (x, v, k) { if (v > 0.45) return ["flame", clamp(k + 2, 1, 4)]; if (v > 0.32) return 0; return hash(Math.round(x * 9), Math.round(v * 5)) > 0.86 ? k + 1 : k; }); hd.dot(27, -3, "ink", 0); hd.ink();
  var ey = L.eye = turned(ha, 0, 0, N.x, N.y - 1); ey.eye(15, -5, 4, "amber", 0.4, 0, o.lid || 0, 2, "night");
  var ln = L.legsNear = new Part(); legs(ln, 0, 0); ln.ink(); return L;
}
draw(seq(8, function (t) { return { walk: t, t: t, tail: wave(t) * 0.8 }; }).concat([{ up: 0.3, t: 0.1 }, { up: 0.65, t: 0.2 }, { up: 1, t: 0.3 }],
  seq(6, function (t) { return { up: 1, t: t, sway: wave(t) * 7, tail: wave(t + 0.25) * 1.4, lid: 0.3 }; }), seq(4, function (t, i) { return { puddle: t, fade: 0 }; }), [{ puddle: 0.3, fade: 0.4 }, { puddle: 0.6, fade: 0.75 }]), pose);

// Vesper: a gaunt owl who stands like somebody on watch, her head to the right; her feet at the origin. Her face is a dish of pale bark with
// two dark wells in it: the moons in them are drawn by libs/vesper.lua, which counts on where they are (EYES there).
R.dusk = ["#0e0c18", "#1e1b30", "#35304a", "#544c64", "#7d7282", "#b2a6a8"];
R.breast = ["#241e2c", "#463a48", "#6e5e66", "#9a8a88", "#c6b8ac", "#eee4d2"];
R.dish = ["#2c2434", "#5c5060", "#928488", "#c2b4aa", "#e6dccb", "#fffaea"];
R.claw = ["#120e14", "#2a2228", "#4a3e42", "#78686a", "#b0a09a", "#e8dcd0"];
R.well = ["#04030a", "#08070f", "#0e0c18", "#161422", "#1e1b30", "#2a2640"];
var D = PI / 180;
function to(p, a, l) { return [p[0] + Math.cos(a * D) * l, p[1] + Math.sin(a * D) * l]; }
function plumes(p, s, w, dim) { // broad soft feathers with fringed ends, barred
  var k = w.k || 1, e = to(s, w.a + (w.bend || 0), 27 * k), r = to(e, w.a - (w.bend || 0) * 0.7, 28 * k), i, L = [60, 68, 68, 63, 56, 48, 42];
  function feather(b, a, l, wide, n) { var m = to(b, a, l * 0.6), t = to(b, a, l), f = turned(p.a, p.px, p.py, p.dx, p.dy);
    f.tube([[b[0], b[1], wide * 0.6], [m[0], m[1], wide], [t[0], t[1], wide * 0.45]], "dusk", function (u, v, c, d) { if (u > 0.9 && hash(Math.round(v * 6), n) > 0.5) return null; return Math.floor((d + n * 3) / 8) % 2 ? clamp(c + 1, 0, 5) : c; }, dim); f.ink(); p.stamp(f); }
  for (i = 4; i >= 0; i--) { var u = i / 4; feather([e[0] + (r[0] - e[0]) * (1 - u), e[1] + (r[1] - e[1]) * (1 - u)], w.a + w.fan * (0.64 + 0.36 * u), (42 - 3 * i) * k, 6 * k, i + 9); }
  for (i = 6; i >= 0; i--) feather(r, w.a + w.fan * 0.64 * i / 6, L[i] * k, 5.4 * k, i);
  var q = turned(p.a, p.px, p.py, p.dx, p.dy); q.tube([[s[0], s[1], 10 * k], [e[0], e[1], 8 * k], [r[0], r[1], 4.4 * k]], "dusk", function (t, v, c, d) { return hash(Math.floor(d / 5), Math.floor(v * 3)) > 0.6 ? c + 1 : c; }, dim); q.ink(); p.stamp(q);
}
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var rot = o.rot || 0, y = o.y || 0, i, q; function part() { return turned(rot, 0, -40, 0, y); }
  var t = L.tail = part(); [[-30, 2], [-24, 8], [-34, -6]].forEach(function (a, n) { var f = part(); f.tube([[-10, -22, 5], [-20, -10 + a[1] * 0.4, 5.4], [a[0], a[1] - 3, 2.6]], "dusk", function (u, v, c, d) { return Math.floor(d / 7) % 2 ? c + 1 : c; }, 1); f.ink(); t.stamp(f); });
  if (o.far) { L.wingFar = part(); plumes(L.wingFar, [9, -58], o.far, 1); }
  var g = L.legs = new Part(), r = o.reach || 0;
  [[-8, 1], [9, 0]].forEach(function (a) { var h = part().at(a[0], -18), f = r ? [h[0] + 20 * r + a[1] * -4, h[1] + 22 - 5 * r] : [a[0] + (o.wide || 0) * (a[1] ? -6 : 6), 0]; if (o.limp) f = [h[0] + 24, -2]; g.limb([[h[0], h[1], 6.5], [(h[0] + f[0]) / 2, (h[1] + f[1]) / 2, 4.6], [f[0], f[1] - 3, 3]], "breast", 1 + a[1], true);
    [-7, 0, 8].forEach(function (x) { g.limb([[f[0], f[1] - 3, 2], [f[0] + x, f[1] - (r ? -5 : 1), 1.3], [f[0] + x + (r ? 4 : 2), f[1] + (r ? 9 : 1), 0.6]], "claw", a[1] - 1, true); }); }); g.ink();
  var b = L.body = part(), th = o.thin || 0; // long and narrow, like a coat on a nail
  b.body(-1, -40, 34, 21 - th * 4, -PI / 2 + 0.1, "breast", 0.12, function (u, v, k) { var row = Math.floor((u + 1) * 9), col = Math.floor((v + 1) * 6 + (row % 2) * 0.5); if (v < -0.28) return ["dusk", hash(row, col) > 0.6 ? k + 1 : k]; return hash(row, col) > 0.42 ? k : clamp(k - 1, 0, 5); });
  for (i = 0; i < 9; i++) b.line([[-2 + (i % 3) * 7, -58 + i * 5], [-2 + (i % 3) * 7, -53 + i * 5]], "dusk", 1);
  b.ink();
  if (o.near && o.behind) { L.wingBack = part(); plumes(L.wingBack, [-9, -58], o.near, 0); }
  var hd = o.head || [6, -80], c = Math.cos(rot), s = Math.sin(rot), hx = hd[0] * c - (hd[1] + 40) * s, hy = -40 + hd[0] * s + (hd[1] + 40) * c + y, h = L.head;
  function hp() { return turned(rot + (o.tilt || 0), 0, 0, hx, hy); }
  q = hp(); [[-17, -12, -128, 21], [12, -14, -52, 17]].forEach(function (a, n) { var e = to([a[0], a[1]], a[2] + (o.ears || 0) * (n ? 40 : -40), a[3]); q.limb([[a[0], a[1], 5], [e[0], e[1], 0.8]], "dusk", n ? 1 : 0); }); q.ink(); h.stamp(q); // torn tufts
  q = hp(); q.body(-2, 0, 26, 22, 0, "dusk", 0, function (u, v, k) { return hash(Math.floor(u * 8), Math.floor(v * 8)) > 0.7 ? k + 1 : k; }); q.ink(); h.stamp(q);
  q = hp(); [[-6, 15.5, 16], [12, 12.5, 15]].forEach(function (e) { q.body(e[0], 1, e[1], e[2], 0, "dish", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v), a = Math.atan2(v, u); return d > 0.9 ? ["dusk", 1] : Math.abs(Math.sin(a * 8)) < 0.28 && d > 0.6 ? 2 : clamp(k + 1, 2, 5); }); }); q.ink(true); h.stamp(q);
  q = hp(); q.keep = true; q.body(-6, -1, 8, 8, 0, "ink", 0, function () { return 0; }); q.body(12, -1, 6, 7.6, 0, "ink", 0, function () { return 0; }); h.stamp(q);
  q = hp(); q.line([[-15, -10], [-7, -11], [1, -5]], "dusk", 1); q.line([[-15, -9], [-7, -10], [1, -4]], "dusk", 0); q.line([[19, -10], [12, -11], [5, -5]], "dusk", 0); q.tube([[4, -1, 2.6], [6, 6, 2.6], [5, 13, 0.7]], "claw", function (t, v, k) { return k + 1; }); q.ink(); h.stamp(q);
  mark(hp().at(-6, -1)); mark(hp().at(12, -1));
  if (o.jaw) { q = hp(); q.keep = true; q.limb([[4, 12, 1.4], [4, 14 + 4 * o.jaw, 0.7]], "claw", 1); h.stamp(q); }
  if (o.near && !o.behind) { L.wingNear = part(); plumes(L.wingNear, [-9, -58], o.near, 0); }
  if (o.low) for (var n in L) { L[n].cut(2); L[n].out = L[n].out.filter(function (d) { return d[0] < (OY + 2) * W; }); }
  return L;
}
var F = [], shut = { a: 98, fan: 14, bend: 16, k: 0.55 };
seq(2, function (t, i) { F.push({ near: shut, thin: 0.6 + i * 0.2, head: [5, -76 - i], tilt: 0.12, ears: -0.2 }); }); // asleep
seq(2, function (t, i) { F.push({ near: shut, head: [6, -80 - i], thin: i * 0.3 }); }); // stands
seq(2, function (t, i) { F.push({ near: { a: 128, fan: 26, bend: 20, k: 0.8 }, head: [22, -60 + i], tilt: 0.35, rot: 0.14, ears: 0.6, wide: 0.6 }); }); // looks low
seq(2, function (t, i) { F.push({ near: { a: 112, fan: 18, bend: 20, k: 0.8 }, head: [9, -86 - i], tilt: -0.08, thin: 1, ears: 0.3 }); }); // looks high
seq(2, function (t, i) { F.push({ near: { a: 146, fan: 40, bend: 24, k: 0.85 }, far: { a: 34, fan: -40, bend: -24, k: 0.8 }, head: [-2, -82 - i], tilt: -0.9, ears: 0.3 }); }); // to the sky
F.push({ near: { a: 168, fan: -14, bend: 20, k: 0.8 }, far: { a: 0, fan: 20, bend: -20, k: 0.7 }, head: [10, -74], rot: 0.05, y: 2, wide: 0.6, ears: 0.4 }, { near: { a: 206, fan: -30, bend: 24, k: 0.9 }, far: { a: -30, fan: 30, bend: -24, k: 0.85 }, head: [16, -62], rot: 0.2, y: 6, wide: 1, ears: 0.8 }); // crouched
F.push({ near: { a: 236, fan: -58, bend: 18, k: 1 }, far: { a: -58, fan: 56, bend: -18, k: 0.95 }, behind: 1, head: [16, -72], rot: -0.25, reach: 0.4, ears: 0.8, jaw: 1 }, { near: { a: 216, fan: -66, bend: 14, k: 1 }, far: { a: -36, fan: 62, bend: -14, k: 0.95 }, behind: 1, head: [18, -70], rot: -0.4, reach: 1, ears: 1, jaw: 1 }, { near: { a: 190, fan: -62, bend: 4, k: 1 }, far: { a: -8, fan: 58, bend: -4, k: 0.95 }, behind: 1, head: [18, -64], rot: -0.12, reach: 1, ears: 0.9, jaw: 1 }); // pounce
seq(2, function (t, i) { F.push({ near: { a: 164 - i * 14, fan: -34 + i * 40, bend: -14, k: 1 }, far: { a: 16 + i * 14, fan: 34 - i * 40, bend: 14, k: 0.95 }, behind: 1, head: [16, -58 + i * 3], rot: 0.16, y: 5, wide: 1.4, ears: 0.6 }); }); // lands
F.push({ near: { a: 212, fan: -52, bend: 18, k: 1 }, far: { a: -34, fan: 50, bend: -18, k: 0.95 }, behind: 1, head: [8, -80], wide: 1, jaw: 0.6 }, { near: { a: 236, fan: -60, bend: 18, k: 1.05 }, far: { a: -60, fan: 58, bend: -18, k: 1 }, behind: 1, head: [9, -83], rot: -0.12, wide: 1, jaw: 1, ears: 0.7 }); // spread
seq(2, function (t, i) { F.push({ near: { a: 366 + i * 22, fan: 36, bend: -22, k: 1.02 }, far: { a: -20 + i * 22, fan: 36, bend: -20, k: 1 }, head: [16, -70], rot: 0.2, wide: 1.2, jaw: 1, ears: 1 }); }); // cuff
seq(4, function (t, i) { var w = wave(t); F.push({ near: { a: 118 + w * 4, fan: 24, bend: 8, k: 0.84 }, far: { a: 70 - w * 3, fan: -14, bend: -8, k: 0.7 }, head: [17, -64 + w * 2], tilt: 0.3, rot: 0.14, y: 3 + w, jaw: 0.8, ears: -0.4, low: 1, wide: 0.5 }); }); // out of breath
seq(2, function (t, i) { F.push({ near: { a: 112 + i * 2, fan: 22, bend: 6, k: 0.9 }, far: { a: 20, fan: -20, bend: 0, k: 0.8 }, rot: 1.22, y: 21, head: [2, -78], tilt: -0.75 + i * 0.12, limp: 1, low: 1, ears: -0.5 }); }); // limp
TURN = { a: 360 }; SNAP = { behind: 1, low: 1, limp: 1 };
draw(F, pose);

// Briar: a shrike, seen from the side with her head to the right; her feet at the origin, her middle 24 above it. A black mask, a hooked
// beak, a crown of thorns, and briar canes where her tail feathers should be.
R.ash = ["#15161f", "#2b2f3d", "#4a5162", "#727b8a", "#a2aab2", "#d6dbd8"];
R.pale = ["#3a3440", "#6e6670", "#a39a9a", "#cfc6bc", "#ebe4d6", "#fffaf0"];
R.soot = ["#07060c", "#0f0d17", "#1c1925", "#2f2a38", "#4a4452", "#7a7280"];
R.cane = ["#1a0d14", "#3a1a22", "#612a2c", "#8c4238", "#b9684a", "#e29c6c"];
R.spine = ["#3c1420", "#7c2430", "#b83c3c", "#e06a50", "#f8a878", "#ffe0b8"];
R.horn = ["#120e16", "#2c2630", "#4c444c", "#7a7074", "#b0a6a2", "#e4dcd0"];
R.fire = ["#2a0808", "#7a1610", "#d03818", "#ff8030", "#ffc870", "#fffbe0"];
var D = PI / 180;
function to(p, a, l) { return [p[0] + Math.cos(a * D) * l, p[1] + Math.sin(a * D) * l]; }
// a wing of separate feathers. w: a: the way its arm goes (degrees), fan: how far the feathers open from there, bend: at the elbow, k: size
function plumes(p, s, w, dim) {
  var k = w.k || 1, e = to(s, w.a + (w.bend || 0), 20 * k), r = to(e, w.a - (w.bend || 0) * 0.7, 22 * k), i, L = [62, 66, 63, 57, 50, 43, 37], q;
  function feather(b, a, l, wide, dark) { var m = to(b, a, l * 0.55), t = to(b, a + 5 * (w.fan > 0 ? 1 : -1), l);
    var f = turned(p.a, p.px, p.py, p.dx, p.dy); f.tube([[b[0], b[1], wide * 0.6], [m[0], m[1], wide], [t[0], t[1], 0.9]], dark ? "soot" : "ash", function (u, v, c) { return Math.abs(v) < 0.2 ? (dark ? 4 : 1) : u > 0.82 && !dark ? 1 : c; }, dim); f.ink(); p.stamp(f); }
  for (i = 4; i >= 0; i--) { var u = i / 4, b = [e[0] + (r[0] - e[0]) * (1 - u), e[1] + (r[1] - e[1]) * (1 - u)]; feather(b, w.a + w.fan * (0.62 + 0.38 * u), (37 - 5 * i) * k, 4.6 * k, false); }
  for (i = 6; i >= 0; i--) feather(r, w.a + w.fan * 0.62 * i / 6, L[i] * k, 4.1 * k, true);
  q = turned(p.a, p.px, p.py, p.dx, p.dy); q.tube([[s[0], s[1], 7 * k], [e[0], e[1], 6 * k], [r[0], r[1], 3.4 * k]], "ash", function (t, v, c, d) { return Math.floor(d) % 6 < 1.4 && v * (w.fan > 0 ? 1 : -1) > -0.1 ? 1 : c; }, dim);
  q.line([[e[0], e[1]], [(e[0] + r[0]) / 2, (e[1] + r[1]) / 2]], "pale", 4 - dim); q.ink(); p.stamp(q);
}
function thorny(p, pts, r, seed, ramp) { var n = 0; p.tube([[pts[0][0], pts[0][1], r], [pts[1][0], pts[1][1], r * 0.8], [pts[2][0], pts[2][1], 0.8]], ramp || "cane");
  var c = curve([[pts[0][0], pts[0][1], r], [pts[1][0], pts[1][1], r * 0.8], [pts[2][0], pts[2][1], 0.8]]);
  for (var i = 5; i < c.length - 3; i += 7) { var dx = c[i + 1][0] - c[i][0], dy = c[i + 1][1] - c[i][1], l = Math.sqrt(dx * dx + dy * dy) || 1, s = n++ % 2 ? 1 : -1, h = 4 + 3 * hash(i, seed); p.limb([[c[i][0], c[i][1], 1.5], [c[i][0] + (-dy / l * s - dx / l * 0.5) * h, c[i][1] + (dx / l * s - dy / l * 0.5) * h, 0.5]], "spine", 0); } }
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  var rot = o.rot || 0, y = o.y || 0; function part() { return turned(rot, 0, -24, 0, y); }
  var sw = o.sway || 0, i, t = L.tail = part();
  [[-74, -13 + sw, -46, -31], [-86, -27 + sw * 1.4, -52, -23], [-70, 1 + sw * 0.7, -42, -14]].forEach(function (q, n) { thorny(t, [[-21, -23], [q[2], q[3] + (o.lift || 0)], [q[0], q[1] + (o.lift || 0) * 1.6]], 2.7, n + 3); }); t.ink();
  if (o.far) { L.wingFar = part(); plumes(L.wingFar, [6, -34], o.far, 1); }
  var g = L.legs = part();
  if (o.stand) [[-5, 1], [6, 0]].forEach(function (q) { g.limb([[q[0], -10, 2.6], [q[0] + 2, -4, 1.5], [q[0], 0, 1.3]], "horn", q[1]); g.limb([[q[0] - 5, 0, 0.9], [q[0] + 8, 0, 1]], "horn", q[1] - 1); });
  else { var r = o.reach || 0; [[-6, 1], [3, 0]].forEach(function (q) { g.limb([[q[0], -10, 2.4], [q[0] - 7 + r * 16, -6 + r * 3, 1.4], [q[0] - 11 + r * 26, -3 + r * 7, 1]], "horn", q[1]); g.limb([[q[0] - 11 + r * 26, -3 + r * 7, 1], [q[0] - 9 + r * 31, 1 + r * 9, 0.6]], "horn", -1); }); }
  g.ink();
  var b = L.body = part();
  b.body(-2, -23, 27, 15, -0.16, "ash", -0.12, function (u, v, k) { var f = hash(Math.floor(u * 9 + (Math.floor(v * 7) % 2) * 0.5), Math.floor(v * 7)); if (v > 0.12 - u * 0.25) return ["pale", Math.floor(v * 12) % 3 === 0 && f > 0.4 ? k : clamp(k + 1, 0, 5)]; return f > 0.72 ? k + 1 : k; });
  [[-12, -12], [-3, -10], [6, -11], [13, -14]].forEach(function (q, n) { b.line([[q[0], q[1]], [q[0] - 4, q[1] + 6]], "pale", n % 2 ? 2 : 3); }); b.ink();
  // her head
  var hd = o.head || [23, -38], c = Math.cos(rot), s = Math.sin(rot), hx = hd[0] * c - (hd[1] + 24) * s, hy = -24 + hd[0] * s + (hd[1] + 24) * c + y, h = L.head, lit = o.eye == null ? 1 : o.eye, j = o.jaw || 0, q;
  function hp() { return turned(rot + (o.tilt || 0), 0, 0, hx, hy); }
  q = part(); q.limb([[12, -30, 10], [hd[0] - 3, hd[1] + 4, 9.5]], "ash", 0); q.ink(); h.stamp(q);
  q = hp(); [[-9, -9, -150, 13], [-4, -12, -118, 15], [2, -13, -92, 13], [7, -11, -62, 9]].forEach(function (a) { var e = to([a[0], a[1]], a[2], a[3]); q.limb([[a[0], a[1], 2.1], [e[0], e[1], 0.5]], "spine", 0); }); q.ink(); h.stamp(q); // her crown
  if (j > 0) { q = hp(); q.limb([[10, 5, 2.6], [17, 7 + j * 8, 1]], "horn", 1); q.ink(); h.stamp(q); }
  q = hp(); q.body(0, 0, 14, 12.5, 0, "ash", 0.05, function (u, v, k) { if (v > 0.45) return ["pale", clamp(k + 2, 1, 5)]; if (v > -0.28 + (u < -0.2 ? (u + 0.2) * -0.5 : 0) && v < 0.4) return ["soot", clamp(k, 0, 3)]; return v < -0.3 && v > -0.42 ? ["pale", 4] : k; }); q.ink(); h.stamp(q);
  q = hp(); q.tube([[10, 1, 4.2], [17, 1, 3.4], [22, 4, 2], [22, 9, 0.7]], "horn", function (t, v, k) { return v < -0.5 ? k + 1 : k; }); q.ink(); h.stamp(q);
  q = hp(); q.keep = true; q.body(4, -0.5, 3.6, 3.2, 0, "ink", 0, function () { return 0; }); if (lit > 0) q.body(4.4, -0.7, 2.6, 2.1, 0, "fire", 0, function (u, v) { return clamp(Math.round(1.6 + lit * 2.6 - (u * u + v * v) * 1.6), 1, 5); }); else q.line([[1, 0], [7, 1]], "soot", 4); q.line([[-1, -5], [8, -3]], "soot", 0); h.stamp(q);
  if (o.held) { q = hp(); q.keep = true; q.limb([[14, 9, 2.2], [40, 9 + o.held * 2, 0.6]], "spine", 0); h.stamp(q); }
  if (o.near) { L.wingNear = part(); plumes(L.wingNear, [-2, -33], o.near, 0); }
  if (o.low) for (var n in L) { L[n].cut(2); L[n].out = L[n].out.filter(function (d) { return d[0] < (OY + 2) * W; }); }
  return L;
}
var F = [], fold = { a: 168, fan: 16, bend: -30, k: 0.72 };
seq(2, function (t, i) { F.push({ stand: 1, near: fold, eye: i ? 0.2 : 0.8, sway: i * 2, y: 0 }); }); // perch
[-62, -30, 14, 40, 8, -40].forEach(function (a, i) { F.push({ near: { a: 180 - a, fan: [-62, -72, -76, -60, -54, -58][i], bend: [18, 10, -12, -16, 14, 26][i], k: [1, 1, 1, 0.95, 0.8, 0.85][i] }, far: { a: a - 6, fan: [58, 66, 70, 56, 50, 54][i], bend: [-18, -10, 12, 16, -14, -26][i], k: [0.95, 0.95, 0.95, 0.9, 0.75, 0.8][i] }, y: [2, 0, -3, -4, -1, 1][i], sway: wave(i / 6) * 4 }); });
F.push({ near: { a: 196, fan: -58, bend: -6, k: 0.9 }, far: { a: -10, fan: 52, bend: 8, k: 0.85 }, rot: -0.2, tilt: -0.35, head: [18, -41], jaw: 0, eye: 1.1, lift: 8, y: 4 });
seq(2, function (t, i) { F.push({ near: { a: 236 + i * 4, fan: -40, bend: 24, k: 1 }, far: { a: -54 - i * 4, fan: 40, bend: -24, k: 0.95 }, rot: 0.25, tilt: 0.4, jaw: 0.5, eye: 1.4, lift: -14, y: -2 }); }); // about to stoop
seq(2, function (t, i) { F.push({ near: { a: 176 + i * 3, fan: 18, bend: 22, k: 1.05 }, far: { a: -164, fan: 14, bend: -16, k: 0.9 }, rot: 0, head: [27, -31], jaw: 0, eye: 1.5, sway: i * 3 - 1, lift: 4 }); }); // stoop: a spear
seq(2, function (t, i) { F.push({ near: { a: 206 + i * 6, fan: -30, bend: 20, k: 1.05 }, far: { a: -136 + i * 6, fan: -22, bend: 10, k: 0.95 }, head: [27, -29], jaw: 0.8, eye: 1.5, sway: i * 3, y: 3 }); }); // skim
F.push({ near: { a: 176, fan: -60, bend: 0, k: 0.95 }, far: { a: 4, fan: 56, bend: 2, k: 0.9 }, tilt: 0.3, head: [24, -34], held: 1, eye: 1 }, { near: { a: 214, fan: -56, bend: 26, k: 1 }, far: { a: -38, fan: 52, bend: -20, k: 0.95 }, tilt: -0.6, rot: -0.16, head: [19, -41], held: 1, eye: 1.3 }); // draws back
F.push({ near: { a: 212, fan: -56, bend: 26, k: 1 }, far: { a: -36, fan: 52, bend: -20, k: 0.95 }, tilt: -0.5, rot: -0.12, eye: 1.4 }, { near: { a: 150, fan: -40, bend: -18, k: 1 }, far: { a: 22, fan: 40, bend: 16, k: 0.95 }, tilt: 0.55, rot: 0.2, head: [28, -34], jaw: 0.9, eye: 1.5, y: -3 }, { near: { a: 160, fan: -44, bend: -16, k: 1 }, far: { a: 10, fan: 44, bend: 14, k: 0.95 }, tilt: 0.35, jaw: 0.6, eye: 1.5 }); // throws
F.push({ near: { a: 214, fan: -66, bend: 20, k: 1 }, far: { a: -40, fan: 60, bend: -20, k: 0.95 }, tilt: -0.25, jaw: 1.2, eye: 1.5 }, { near: { a: 204, fan: -70, bend: 14, k: 1 }, far: { a: -30, fan: 62, bend: -14, k: 0.95 }, tilt: -0.32, jaw: 0.8, eye: 1.4, y: -2 }); // calls it home
var up = { stand: 1, near: { a: 214, fan: -34, bend: 26, k: 0.95 }, tilt: -0.45, eye: 1.3, rot: -0.15 }, down = { stand: 1, near: { a: 192, fan: -36, bend: 20, k: 0.95 }, tilt: 1.15, head: [27, -24], eye: 1.5, rot: 0.24 };
F.push({ stand: 1, near: { a: 186, fan: -20, bend: 0, k: 0.85 }, eye: 1, rot: 0.05, tilt: 0.2 }, up); // bows back
F.push(down, { stand: 1, near: { a: 200, fan: -40, bend: 20, k: 0.95 }, tilt: 0.95, head: [27, -28], eye: 1.2, rot: 0.15 }, up, down); // knocks on the floor
F.push({ stand: 1, near: { a: 232, fan: -48, bend: 20, k: 1.1 }, far: { a: -52, fan: 48, bend: -20, k: 1.1 }, jaw: 0.6, eye: 1.4, rot: -0.12 }, { stand: 1, near: { a: 246, fan: -56, bend: 20, k: 1.15 }, far: { a: -64, fan: 56, bend: -20, k: 1.15 }, jaw: 1, eye: 1.5, rot: -0.2 }); // spread
seq(2, function (t, i) { F.push({ stand: 1, near: { a: 374 + i * 14, fan: 38, bend: -20, k: 1.15 }, far: { a: -8 + i * 14, fan: 38, bend: -20, k: 1.1 }, jaw: 1.2, eye: 1.5, rot: 0.2 }); }); // buffet
seq(4, function (t, i) { var w = wave(t); F.push({ stand: 1, near: { a: 138 + w * 4, fan: 22, bend: -26, k: 0.95 }, far: { a: 60 - w * 3, fan: 30, bend: 20, k: 0.6 }, jaw: 0.7 + w * 0.3, eye: 0.5, rot: 0.1, y: 1 + w, head: [23, -30 + w], tilt: 0.3, low: 1 }); }); // out of breath
seq(2, function (t, i) { F.push({ near: { a: 186 + i * 3, fan: -20, bend: 8, k: 1 }, far: { a: 4, fan: -18, bend: -8, k: 0.9 }, jaw: 0.6, eye: i ? 0 : 0.3, y: 11, head: [27, -21], tilt: 0.5, reach: -0.4, low: 1 }); }); // limp
TURN = { a: 360 }; SNAP = { stand: 1, low: 1 };
draw(F, pose);

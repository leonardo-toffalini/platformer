// The water shrew: always in a hurry, with a snail shell strapped on as a larder. Faces right; its feet are on the origin.
R.fur = ["#17152a", "#2c2f48", "#474e68", "#6a7488", "#98a4ae", "#ced8d6"];
R.belly = ["#5c5466", "#918a94", "#bdb8b4", "#dedad0", "#f4f2e6", "#ffffff"];
R.pink = ["#5a1e34", "#9a4050", "#d07078", "#eea09a", "#ffcabc", "#ffeade"];
R.snail = ["#3a2028", "#6e4430", "#a4703c", "#d09c54", "#eecb84", "#fff0c4"];
R.venom = ["#28461c", "#4e8020", "#86ba2c", "#bee048", "#e6f890", "#ffffe0"];
function tufts(t, v, k, s) { var q = hash(Math.floor(s / 3), Math.floor((v + 1) * 5 + (s % 3) * 0.3)); return q > 0.8 ? k + 1 : q < 0.2 ? k - 1 : k; }
// run 0..1; stretch: longer in the bound; nose: up or down; bite 0..1; chew
// its shell alone, spun by spin (0..1)
function snail(p, x, y, r, spin, hot) {
  p.keep = true;
  p.body(x, y, r, r * 0.95, 0, "snail", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v), th = Math.atan2(v, u) / (2 * PI) - spin, q = ((d * 2.6 - th) % 1 + 1) % 1; return q < 0.2 ? (hot ? ["whirl", 3] : Math.max(0, k - 2)) : q < 0.42 ? k + 1 : k; }); p.ink();
}
R.whirl = ["#1c3a5a", "#2c6a8a", "#48a0b0", "#86d8d0", "#c8f8e4", "#ffffff"];
// sucked into its shell: in 0..1; or whirling in it: whirl 0..1
function shut(o) {
  var L = {}, i;
  if (o.whirl != null) {
    var w = L.tail = new Part(); w.keep = true;
    for (i = 0; i < 3; i++) { var a = (o.whirl + i / 3) * 2 * PI, pts = []; for (var j = 0; j < 6; j++) { var b = a - j * 0.28, r = 21 + j * 0.8; pts.push([Math.cos(b) * r, -17 + Math.sin(b) * r * 0.95, 1.8 - j * 0.28]); } w.limb(pts, "whirl", -2 + (i % 2)); }
    var c = L.shell = new Part(); snail(c, 0, -17, 17, o.whirl, true); return L;
  }
  // the whole of it runs round the shell and in: tail and nose last
  var n = 1 - o["in"], bd = L.body = new Part(), pt = [];
  for (i = 0; i <= 16; i++) { var t = i / 16, an = -0.6 - t * (1.2 + n * 3.6), rr = 13 + t * (6 + 26 * n); pt.push([Math.cos(an) * rr * 1.25, -18 - Math.sin(an) * rr * 0.62, 2.5 + 9 * n * Math.sin(PI * Math.min(1, t * 1.1)) ]); }
  bd.tube(pt, "fur", function (t, v, k, s) { return v > 0.4 ? ["belly", clamp(k + 1, 1, 4)] : tufts(t, v, k, s); }); bd.ink();
  var e = pt[16], nose = L.face = new Part(); nose.body(e[0], e[1], 3, 2.8, 0, "pink", 0, function (u, v, k) { return k + 1; }); nose.ink();
  var g = L.tail = new Part(); g.keep = true; g.limb([[-26, -34, 0.8], [-10, -40, 1.6], [8, -38, 1.4], [22, -28, 0.7]], "whirl", -2);
  var sh = L.shell = new Part(); snail(sh, 0, -18, 14.5 + 2.5 * o["in"], o["in"] * 0.8, o["in"] > 0.4);
  return L;
}
function pose(o) {
  if (o["in"] != null || o.whirl != null) return shut(o);
  var L = {}, st = o.stretch || 0, y0 = o.y || 0, n = o.nose || 0, bite = o.bite || 0;
  function part() { return turned(o.a || 0, 0, -14, 0, y0); }
  function paw(p, hip, x, ph, dim, back) { var g = o.run == null ? [0, 0] : gait(o.run + ph, 15, 8), f = [x + g[0], g[1] - 1]; p.leg(hip, f, back ? 9 : 8, back ? 9 : 9, -1, back ? 4.4 : 3.2, "fur", dim); p.limb([[f[0] - 1, f[1], 1.5], [f[0] + 5, f[1], 1.3]], "pink", dim, true); }
  var tl = L.tail = part(); tl.tube([[-40 - st, -13, 3], [-54 - st, -12 + (o.wag || 0) * 0.4, 2.2], [-68 - st, -16 + (o.wag || 0), 1.7], [-84 - st, -14 + (o.wag || 0) * 1.6, 0.8]], "fur", function (t, v, k, s) { return s % 4 < 1.2 ? k - 1 : k; }); tl.ink();
  var far = L.legsFar = part(); paw(far, [-26 - st, -12], -26 - st, 0.12, 1, true); paw(far, [18 + st, -11], 22 + st, 0.62, 1); far.ink();
  var bd = L.body = part();
  bd.tube([[-38 - st, -14, 9], [-24 - st, -17, 14], [-4, -18, 14.5 - st * 0.12], [14 + st * 0.6, -17, 12], [28 + st, -17 + n * 0.3, 10], [40 + st, -15 + n * 0.7, 7.5]], "fur", function (t, v, k, s, nx, ny) { if (v > 0.38 + 0.08 * hash(Math.floor(s / 2), 3)) return ["belly", clamp(k + (v > 0.85 ? 0 : 2), 1, 4)]; return tufts(t, v, k, s); }); bd.ink();
  var jaw = L.jaw = part(); jaw.limb([[34 + st, -9 + n * 0.7, 3.4], [48 + st, -7 + n + bite * 9, 2.2]], "belly"); jaw.ink();
  if (bite > 0.2) { jaw.keep = true; jaw.limb([[38 + st, -10 + n, 2], [49 + st, -8 + n + bite * 5, 2.2]], "pink", 1); }
  var hd = L.head = part(); // a long whiskery snout
  hd.tube([[27 + st, -17 + n * 0.4, 9.5], [38 + st, -16 + n * 0.7, 8], [48 + st, -14 + n, 5], [57 + st, -13.5 + n * 1.1, 2.8]], "fur", function (t, v, k, s) { if (v > 0.42) return ["belly", clamp(k + 2, 1, 4)]; return tufts(t, v, k, s); });
  hd.ink();
  var fc = L.face = part(); fc.body(29 + st, -24 + n * 0.4, 4, 4.4, 0.2, "fur"); fc.body(29.5 + st, -23.6 + n * 0.4, 2.2, 2.6, 0.2, "pink", 0, function (u, v, k) { return 1; }); fc.ink();
  fc.body(60 + st, -14.5 + n * 1.1, 3, 2.8, 0, "pink", 0, function (u, v, k) { return k + 1; });
  if (bite > 0.2) { fc.limb([[53 + st, -10.5 + n, 1.5], [54 + st, -5 + n, 0.7]], "belly", -2); fc.limb([[48 + st, -9.5 + n, 1.2], [48 + st, -6 + n, 0.6]], "belly", -2); fc.dot(54 + st, -5 + n, "pink", 1); fc.dot(54 + st, -4 + n, "pink", 1); fc.dot(48 + st, -6 + n, "pink", 1); fc.body(54 + st, -2 + n + (o.drip || 0) * 9, 1.5, 2.1, 0, "venom", 0, function () { return 3; }); }
  var ey = L.eye = part(); ey.keep = true; var ex = 41 + st, eY = -19 + n * 0.75; if (o.happy) ey.line([[ex - 2, eY + 1], [ex, eY - 1], [ex + 2, eY + 1]], "ink", 0);
  else if (o.dizzy != null) { // a little spiral for an eye, and stars of the whirl round its head
    ey.body(ex, eY, 4, 4, 0, "belly", 0, function (u, v) { var q = ((Math.sqrt(u * u + v * v) * 1.6 - Math.atan2(v, u) / (2 * PI) + o.dizzy) % 1 + 1) % 1; return q < 0.45 ? 0 : 5; });
    for (var z = 0; z < 3; z++) { var za = (o.dizzy + z / 3) * 2 * PI; ey.body(36 + Math.cos(za) * 17, -37 + n + Math.sin(za) * 4.5, 2, 2, 0, "whirl", 0, function () { return 4; }); }
  } else { ey.body(ex, eY, 2.6, 2.6, 0, "ink", 0, function () { return 0; }); ey.dot(ex - 1, eY - 1, "belly", 5); }
  var wh = L.whiskers = part(); wh.keep = true; [[-5, 10], [0, 12], [4, 10]].forEach(function (q) { wh.line([[54 + st, -11 + n], [54 + st + q[1], -10 + n + q[0] + (o.wag || 0) * 0.3]], "belly", 4); });
  var near = L.legsNear = part(); paw(near, [-22 - st, -11], -20 - st, 0, 0, true); paw(near, [14 + st, -9], 15 + st, 0.5, 0); near.ink();
  var sh = L.shell = part(); // the larder and its strap
  sh.limb([[-22 - st * 0.4, -30, 1.6], [-18 - st * 0.4, -18, 1.6], [-12 - st * 0.4, -5, 1.4]], "reed", -1); sh.limb([[-8, -34, 1.6], [5, -24, 1.6], [8, -14, 1.5], [7, -5, 1.4]], "reed", -1);
  var sx = -13 - st * 0.4, sy = -37 + (o.bounce || 0); sh.keep = true;
  sh.body(sx, sy, 14.5, 13.5, 0, "snail", 0, function (u, v, k) { var r = Math.sqrt(u * u + v * v), th = Math.atan2(v, u) / (2 * PI), q = ((r * 2.6 - th) % 1 + 1) % 1; return q < 0.2 ? Math.max(0, k - 2) : q < 0.42 ? k + 1 : (th * 22 + r * 6 + 40) % 2 < 0.5 ? k - 1 : k; }); sh.ink();
  if (o.fly) { var fl = L.fly = part(); fl.keep = true; fl.body(67 + st, -9 + n, 4, 3, 0.3, "ink", 0, function () { return 0; }); fl.body(65 + st, -13 + n, 4.6, 1.8, -0.5, "drop", 0, function (u) { return u > 0 ? 3 : 2; }); fl.spark(70 + st, -8 + n, 2.2); }
  return L;
}
var f = seq(8, function (t) { return { run: t, stretch: 3 + wave(t + 0.1) * 5, y: -Math.max(0, wave(t)) * 4, a: Math.cos(t * 2 * PI) * 0.05, wag: wave(t + 0.3) * 4, bounce: wave(t + 0.4) * 1.2 }; })
  .concat(seq(4, function (t, i) { return { nose: [-4, -6, -4, -1][i], wag: [0, 2, -1, 1][i], bounce: 0 }; }))
  .concat([{ a: -0.12, bite: 0.6, nose: -4, stretch: -3 }, { a: -0.16, bite: 1, nose: -5, stretch: 7, y: -3, drip: 0 }, { a: -0.05, bite: 0.7, nose: 0, stretch: 4, drip: 0.7 }])
  .concat(seq(4, function (t, i) { return { happy: true, fly: true, nose: i % 2 ? 3 : 1.5, wag: wave(t) * 2 }; }))
  .concat([{ "in": 0.05 }, { "in": 0.35 }, { "in": 0.7 }, { "in": 1 }])
  .concat(seq(6, function (t) { return { whirl: t }; }))
  .concat(seq(4, function (t) { return { dizzy: t, nose: 3 + wave(t) * 2.5, wag: wave(t + 0.2) * 3, bounce: 3 + wave(t) * 1.5, stretch: 2, a: wave(t) * 0.05, bite: 0.25 }; }));
draw(f, pose);

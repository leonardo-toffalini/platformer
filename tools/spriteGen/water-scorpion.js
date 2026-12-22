// The water scorpion: a dead leaf with a thorn for a sword, and red under its wings. Faces right; its feet are on the origin.
R.husk = ["#1c1624", "#443234", "#705242", "#9c7a54", "#c8a878", "#ecd8a8"];
R.red = ["#4a0c24", "#961e30", "#dc4038", "#ff7a50", "#ffb47c", "#ffe8c0"];
function edge(u, v, z) { return Math.abs(v) > 0.84 + 0.13 * Math.sin(u * 9 + z) + 0.13 * Math.sin(u * 19) && u > -0.9 && u < 0.7; }
// a: turned; y: the height of its middle; arm: angles of upper arm, forearm and thorn; open: wing covers; swim
function pose(o) {
  var L = {}, a = o.a || 0, i, up = o.y, x0 = o.x || 0; function part() { return turned(a, 0, 0, x0, up); }
  function legs(p, dim) { [[-22, -56, 0], [12, 16, 0.4]].forEach(function (q, j) { var h = p.at(q[0], 6), f; if (o.swim) { var w = wave(o.t + j * 0.4 + dim * 0.2) * 5; p.limb([[q[0], dim ? -8 : 8, 3], [q[0] - 16, (dim ? -30 : 28) + w, 2.2]], "husk", dim); p.limb([[q[0] - 16, (dim ? -30 : 28) + w, 2], [q[0] - 40, (dim ? -40 : 38) + w * 1.6, 1]], "husk", dim); return; }
      f = [x0 * 0.6 + q[1] + (dim ? 14 : 0) + (j ? 22 : 0), 0]; var k = knee(h, f, 30, 42, j ? 1 : -1); p.limb([[h[0], h[1], 3.6], [k[0], k[1], 2.6]], "husk", dim, true); p.limb([[k[0], k[1], 2.5], [f[0], f[1] - 1, 1.2]], "husk", dim, true); p.limb([[f[0] - 1, 0, 1], [f[0] + 7, 0, 0.8]], "husk", dim, true); for (i = 1; i < 5; i++) p.limb([[mix(k[0], f[0], i / 5), mix(k[1], f[1], i / 5), 0.7], [mix(k[0], f[0], i / 5) + 3, mix(k[1], f[1], i / 5) + 1.5, 0.5]], "husk", dim, true); }); }
  function arm(p, x, y, q, dim, blade) { // upper arm, forearm, and on the near one the thorn bound on with reed
    var ex = x + Math.cos(q[0]) * 33, ey = y + Math.sin(q[0]) * 33, hx = ex + Math.cos(q[1]) * 36, hy = ey + Math.sin(q[1]) * 36;
    if (blade) { var t = L.thorn = part(), c = q[2], bx = hx - Math.cos(c) * 9, by = hy - Math.sin(c) * 9, s = o.curve || -1, pts = []; for (i = 0; i < 7; i++) { pts.push([bx, by, 5.4 - i * 0.78]); bx += Math.cos(c) * 16; by += Math.sin(c) * 16; c += s * 0.13; } t.tube(pts, "thorn", function (tt, v, k, sx) { return v < -0.45 ? k + 1 : sx % 11 < 1.2 && tt < 0.7 ? k - 1 : k; }); t.ink(); }
    p.limb([[x, y, 9], [ex, ey, 6.4]], "husk", dim); p.limb([[ex, ey, 6.6], [hx, hy, 4]], "husk", dim); p.body(ex, ey, 6.5, 6.5, 0, "husk", 0, function (u, v, k) { return k - dim + (u * u + v * v > 0.7 ? -1 : 1); }); for (i = 1; i < 5; i++) { var m = i / 5; p.limb([[mix(ex, hx, m), mix(ey, hy, m), 1.4], [mix(ex, hx, m) - Math.sin(q[1]) * -7, mix(ey, hy, m) + Math.cos(q[1]) * 7, 0.5]], "thorn", dim + 0.5); }
    if (blade) { for (i = -1; i < 3; i++) p.limb([[hx + Math.cos(q[2]) * i * 3 - Math.sin(q[2]) * 5, hy + Math.sin(q[2]) * i * 3 + Math.cos(q[2]) * 5, 1.2], [hx + Math.cos(q[2]) * i * 3 + Math.sin(q[2]) * 5, hy + Math.sin(q[2]) * i * 3 - Math.cos(q[2]) * 5, 1.2]], "reed", i % 2 ? 0 : -1); } }
  var af = L.armFar = part(); arm(af, 60, 2, [o.arm[0] - 0.25, o.arm[1] - 0.2 + (o.rest || 0)], 1); af.ink();
  var lf = L.legsFar = part(); legs(lf, 1); lf.ink();
  var tl = L.tail = part(); tl.tube([[-66, 2, 3.6], [-100, 0 + (o.tail || 0) * 0.35, 2.6], [-146, (o.tail || 0), 1.7], [-160, (o.tail || 0) * 1.15, 1.3]], "husk", function (t, v, k, s) { return s % 13 < 1.6 ? k - 1 : Math.abs(v) < 0.2 ? k + 1 : k; }); tl.ink();
  var bk = L.back = part(); bk.body(-24, 2, 47, 15, 0, o.open ? "red" : "husk", -0.1, function (u, v, k) { return (u * 5.2 + 20) % 1 < 0.2 ? k - 1 : (u * 5.2 + 20) % 1 < 0.4 ? k + 1 : k; }); bk.ink();
  var cv = L.cover = part(), op = o.open || 0; // the leaf: a midrib, veins, bitten edges, a little moss
  function leaf(rot, dim, z) { var p = part(), cx = 14 - Math.cos(rot) * 40, cy = -6 - Math.sin(rot) * 40; p.body(cx, cy, 48, op ? 11 : 19, rot, "husk", -0.08, function (u, v, k) { if (edge(u, v, z)) return null; if (Math.abs(v) < 0.07) return k + 2; var q = (u * 5 - Math.abs(v) * 1.6 + 20) % 1; if (q < 0.13) return k - 1; if (hash(Math.round(u * 13), Math.round(v * 4) + z) > 0.88) return ["moss", clamp(k, 1, 3)]; return k - dim; }); p.ink(); cv.stamp(p); }
  if (op) { leaf(0.75 * op, 1, 2); leaf(1.05 * op, 0, 5); } else leaf(0, 0, 2);
  var ch = L.chest = part(); ch.body(36, -1, 25, 16, 0.06, "husk", 0, function (u, v, k) { return Math.abs(u - 0.25 - v * v * 0.2) < 0.045 || Math.abs(v + 0.15) < 0.05 && u < 0.2 ? k - 1 : hash(Math.round(u * 24), Math.round(v * 15)) > 0.86 ? k + 1 : k; }); ch.ink();
  var hd = L.head = part(), hn = o.nod || 0; hd.limb([[74, 3 + hn, 3], [84, 8 + hn, 1.9], [90, 14 + hn, 0.8]], "thorn", -1); hd.body(66, -2 + hn, 11.5, 9, 0.12, "husk"); hd.ink();
  var ey = L.eye = part(); if (o.dazed) { ey.body(68, -7 + hn, 6, 5.6, 0, "amber", 0, function (u, v) { return u * u + v * v > 0.7 ? 0 : v < 0.1 ? ["husk", 2] : 2; }); } else ey.eye(68, -7 + hn, 5.8, "amber", 0.4, 0.1);
  var ln = L.legsNear = part(); legs(ln, 0); ln.ink();
  var ar = L.arm = part(); arm(ar, 50, 6, o.arm, 0, true); ar.ink(); return L;
}
draw(seq(4, function (t) { return { swim: true, a: 1.05 + wave(t) * 0.02, y: -70 + wave(t) * 1.5, t: t, tail: wave(t) * 2, arm: [0.1, 2.6, 2.4], curve: -1 }; }).concat(
  seq(4, function (t) { return { a: -0.5, y: -62 + Math.round(wave(t) * 1.4), t: t, tail: -30 + wave(t) * 4, arm: [0.95, -0.55 + wave(t) * 0.05, -0.75 + wave(t) * 0.07], curve: -1, nod: wave(t) * 0.8 }; }),
  [{ a: -0.6, y: -66, tail: -36, arm: [-0.4, -1.35, -1.35], curve: -1, t: 0 }, { a: -0.68, y: -68, x: -6, tail: -40, arm: [-0.9, -1.9, -2.0], curve: -1, t: 0 }], [{ a: -0.2, y: -54, x: 12, tail: -14, arm: [-0.25, 0.2, 0.05], curve: 1, t: 0 }, { a: 0.02, y: -44, x: 20, tail: -4, arm: [0.2, 0.3, 0.3], curve: -1, t: 0 }],
  seq(4, function (t) { return { a: 0.14, y: -40 + Math.round(wave(t)), x: 14, t: t, tail: -12 + wave(t) * 3, arm: [0.6, 0.12, 0.16], curve: -1, open: 0.92 + wave(t) * 0.08, dazed: true, nod: 3 + wave(t) }; })), pose);

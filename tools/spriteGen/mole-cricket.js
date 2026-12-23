// The mole cricket: a ridge of earth, then a burst out of it, hands first. Faces right; the ground is at the origin.
R.velvet = ["#241226", "#4a2832", "#744638", "#9e6c48", "#c89c68", "#eccb98"];
R.wing = ["#3a2430", "#6c4a38", "#a07a4a", "#ccaa68", "#ecd698", "#fff4cc"];
R.acorn = ["#2c1a20", "#54362c", "#80583a", "#a9824e", "#d0ae74", "#f0dca8"];
R.claw = ["#54382e", "#9a7a58", "#d0b88c", "#ecdfb8", "#fbf6dc", "#ffffff"];

// ridge 0..1: how high the earth stands; lit: the lamp through it; a, dx, dy: the whole body turned and moved; walk 0..1;
// squint; hands: how far they reach up; burst 0..1: clods in the air
function pose(o) {
  var L = {}, a = o.a || 0, bob = o.walk == null ? 0 : Math.round(wave(o.walk * 2) * 0.8), hands = o.hands || 0;
  function part() { return turned(a, 0, -16, o.dx, (o.dy || 0) + bob); }
  function done(p) { if (o.ridge != null) p.cut(1); p.ink(); return p; }
  if (o.ridge != null) {
    var e = L.earth = new Part(), h = 8 + 20 * o.ridge, sh = o.shift || 0;
    e.shape(function (x, y) { var w = 46 - 6 * (1 - o.ridge), q = x / w; return Math.max(y - 1, -(y + h * Math.pow(Math.max(0, 1 - q * q), 1.3) + (hash(Math.floor((x + sh) / 5), 4) - 0.5) * 3)); }, 12, [[-46, -30], [46, 2]], 2, "soil", function (x, y, k) {
      var c = hash(Math.floor((x + sh) / 4), Math.floor((y + (hash(Math.floor((x + sh) / 4), 9) * 4)) / 3)); k += c > 0.78 ? 1 : c < 0.22 ? -1 : 0;
      if (o.lit) { var d = Math.sqrt(x * x + (y + h * 0.55) * (y + h * 0.55)) / (15 * o.lit), cr = Math.abs(hash(Math.floor((x + sh) / 3), Math.floor(y / 4)) - 0.5) < 0.2; if (d < 1 && cr) return ["glow", Math.round(3 - d * 3)]; if (d < 1.3 && k < 4) k += 1; }
      return k; });
    e.ink();
  }
  if (o.burst != null) { var d = L.clods = new Part(); d.spray(0, -4, 16, o.burst, 58, 74, "soil", 3, 2.6); d.ink(); }
  if (o.fin != null) { // like a shark's: its cap and its lamp cut through the earth
    var fin = L.cap = new Part(), fy = -14 - o.fin;
    fin.body(4, fy, 17, 12, 0.12, "acorn", 0, function (u, v, k) { if (v > 0.2) return null; var r = Math.floor((v + 1) * 5), q = (u * 6 + r * 0.5 + 20) % 1; return q < 0.2 || (v + 1) * 5 % 1 < 0.2 ? k - 1 : k; });
    fin.limb([[0, fy - 11, 2], [-6, fy - 17, 1.4]], "acorn"); fin.ink();
    var fl = L.lamp = new Part(); fl.keep = true; fl.body(22, fy + 1, 4.2, 3.8, 0.2, "glow", 0, function (u, v) { return clamp(Math.round(4.6 - (u * u + v * v) * 2.6), 0, 5); }); fl.ink();
  }
  if (o.under) return L;
  var g = function (i) { return o.walk == null ? [0, 0] : gait(o.walk + i, 7, 4); };
  function legs(p, dim, s) { // short running legs in the middle, the big jumping leg behind
    [[-2, -10, -8, 0.0], [10, -10, 10, 0.5]].forEach(function (q) { var w = g(q[3] + s); if (a) { var f = p.at(q[2] - 2, 2); p.leg([q[0], q[1]], f, 8, 9, 1, 2.4, "velvet", dim); } else p.leg([q[0], q[1]], [q[2] + w[0] + (o.dx || 0), w[1]], 8, 9, 1, 2.4, "velvet", dim, 3); });
    var w = g(0.25 + s), f = a ? p.at(-44, 0) : [-40 + w[0] + (o.dx || 0), w[1]]; p.leg([-20, -14], f, 20, 23, -1, 4, "velvet", dim, a ? 0 : 4);
  }
  var far = L.legsFar = part(); legs(far, 1, 0.5); done(far);
  var tail = L.tail = part(); [[-1, 0], [1, 5]].forEach(function (q) { tail.tube([[-66, -14, 1.8], [-80, -15 + q[1] - 2, 1.3], [-94, -20 + q[1] * 1.6 + (o.wag || 0), 0.7]], "velvet"); }); done(tail);
  var ab = L.abdomen = part(); // rings, soft and dark
  ab.tube([[-68, -14, 6], [-54, -15, 11], [-34, -16, 14], [-12, -17, 13]], "velvet", function (t, v, k, s) { return s % 8 < 1.6 ? k - 1 : s % 8 < 3.2 && k > 1 ? k + 1 : k; }); done(ab);
  var w = L.wings = part(); // short papery wing covers with veins
  w.body(-24, -24, 25, 8, 0.1, "wing", -0.25, function (u, v, k) { return Math.abs(v - 0.55 * u) < 0.12 || Math.abs(v + 0.35 + 0.3 * u) < 0.12 || Math.abs((u * 6 + v * 2 + 20) % 2 - 1) < 0.14 ? k - 1 : k; }); done(w);
  var ch = L.chest = part(); // a great velvet shoulder plate
  ch.body(14, -20, 25, 17, -0.04, "velvet", -0.05, function (u, v, k, nx, ny) { var f = hash(Math.round(u * 25), Math.round(v * 17)); return f > 0.86 ? k + 1 : f < 0.1 ? k - 1 : k; });
  ch.body(12, -21, 5, 10, 0.3, "velvet", 0, function (u, v, k) { return u > 0.35 ? 3 : null; }); done(ch);
  var hd = L.head = part();
  hd.body(43, -17, 13, 12, 0.15, "velvet"); hd.limb([[52, -9, 2.6], [57, -7, 1.8], [56, -3, 1]], "claw", 0); done(hd);
  var fe = L.feelers = part(); [[-34, 74], [-27, 80]].forEach(function (q, i) { fe.tube([[52, -24, 1.4], [62, q[0] + 2, 1.2], [q[1], q[0] + 1 + (o.wag || 0) * (i ? 1 : -1), 0.8]], "velvet", null, -1); }); done(fe);
  var cap = L.cap = part(); // an acorn cap, scale on scale
  cap.body(41, -25, 15, 11, 0.16, "acorn", 0, function (u, v, k) { if (v > 0.18) return null; var r = Math.floor((v + 1) * 5), q = (u * 6 + r * 0.5 + 20) % 1; return q < 0.2 || (v + 1) * 5 % 1 < 0.2 ? k - 1 : k; });
  cap.limb([[27, -25, 2.2], [55, -20.5, 2.2]], "acorn", -1); cap.limb([[37, -36, 1.8], [33, -41, 1.4]], "acorn"); done(cap);
  var ey = L.eye = part(); if (o.squint) { ey.keep = true; ey.line([[45, -17], [50, -16]], "ink", 0); ey.line([[45, -15], [49, -14.5]], "velvet", 3); } else ey.eye(48, -16, 3, "amber", 0.4, 0);
  var lp = L.lamp = part(); lp.keep = true; lp.body(56, -23, 4.4, 4, 0.2, "glow", 0, function (u, v) { return clamp(Math.round(4.6 - (u * u + v * v) * 2.6 - (o.dimmed || 0)), 0, 5); }); done(lp);
  function hand(p, x, y, dim) { // a digging hand: a thick arm and four claws like a rake
    var ex = x + 13, ey0 = y - 1 - hands * 6, hx = ex + 13 + hands * 2, hy = ey0 + 1 - hands * 16, an = 0.3 - hands * 1.1;
    p.limb([[x, y - 7, 6.5], [ex, ey0, 5.5]], "velvet", dim); p.body(hx - 3, hy, 9, 7, an, "velvet", -0.2, function (u, v, k) { return k - dim + (u > 0.55 ? 1 : 0); });
    for (var i = 0; i < 4; i++) { var b = an + (i - 1.5) * 0.5; p.limb([[hx + Math.cos(b) * 5, hy + Math.sin(b) * 5, 1.5], [hx + Math.cos(b) * 11, hy + Math.sin(b) * 10, 1.1], [hx + Math.cos(b + 0.25) * 15, hy + Math.sin(b + 0.2) * 15, 0.5]], "claw", dim - 0.5); }
  }
  var hf = L.handFar = part(); hand(hf, 33, -13, 1); done(hf);
  var near = L.legsNear = part(); legs(near, 0, 0); done(near);
  var hn = L.hand = part(); hand(hn, 22, -8, 0); done(hn);
  return L;
}
var f = seq(6, function (t, i) { return { under: true, ridge: 0.75 + 0.1 * wave(t), shift: i * 5 }; })
  .concat([{ under: true, ridge: 0.8, lit: 0.6 }, { under: true, ridge: 0.95, lit: 1 }, { under: true, ridge: 1.1, lit: 1.35 }])
  .concat([{ ridge: 0.9, a: -1.05, dx: -4, dy: 40, hands: 1, burst: 0.12 }, { ridge: 0.6, a: -1, dx: 0, dy: 8, hands: 1, burst: 0.4 }, { a: -0.75, dx: 6, dy: -20, ridge: 0.35, hands: 0.9, burst: 0.62 }, { a: -0.3, dx: 6, dy: -8, hands: 0.5, burst: 0.85 }])
  .concat(seq(4, function (t, i) { return { squint: i !== 2, wag: wave(t) * 2, dimmed: i % 2 ? 0.6 : 0 }; }))
  .concat(seq(6, function (t) { return { walk: t, wag: wave(t) * 1.5 }; }))
  .concat([{ a: 0.35, dx: 2, dy: 4, hands: 0, ridge: 0.2, burst: 0.3 }, { a: 0.75, dx: 4, dy: 22, ridge: 0.55, burst: 0.5 }, { a: 0.95, dx: 6, dy: 50, ridge: 0.8, burst: 0.7 }])
  .concat(seq(6, function (t, i) { return { under: true, ridge: 0.5 + 0.1 * wave(t), shift: i * 7, fin: 2 * wave(t) }; }))
  .concat(seq(11, function (t, i) { return { a: (i - 5) * 0.27, dx: 0, dy: 0, hands: 1 - Math.abs(i - 5) * 0.12, wag: wave(i / 4) * 2 }; })) // straight up to straight down
  .concat(seq(4, function (t, i) { return { under: true, ridge: 0.7 - i * 0.2, burst: 0.15 + i * 0.24 }; }));
draw(f, pose);

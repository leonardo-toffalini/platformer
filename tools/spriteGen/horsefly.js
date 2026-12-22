// The horsefly: sees only what moves. Faces right; the origin is its middle.
R.dust = ["#1e1a28", "#403c46", "#68625e", "#968c78", "#c4b898", "#ece4c4"];
R.band = ["#0e2a30", "#1c6a58", "#34a878", "#7cdc98", "#d6ffd0", "#ffffff"];
R.rose = ["#4a1038", "#96285a", "#d84c78", "#ff8a98", "#ffc8c0", "#ffffff"];
R.wing = ["#4a4a5c70", "#8a8a96a0", "#b0b0b0b0", "#d8d4c4c8", "#f0ecdce0", "#fffff0f0"];
// a: nose down; beat 0..3; blur; stuck; look: turning the head
function pose(o) {
  var L = {}, a = o.a || 0, y = o.y || 0, i; function part() { return turned(a, 0, 0, o.x || 0, y); }
  function wings(p, dim) { p.keep = true; var b = [[1.95, 1.2], [2.6, 0.9], [3.15, 0.8], [2.3, 1]][o.beat % 4]; if (o.still) b = [2.85, 0.85]; else p.wing(4 + dim * 3, -13, b[0] - 0.55, 40, 8, "wing", 1); p.wing(2 + dim * 4, -13, b[0] - dim * 0.12, 46, 10 * b[1], "wing", dim); }
  var wf = L.wingFar = part(); wings(wf, 1);
  var ab = L.abdomen = part(); // broad and banded
  ab.body(-28, 3, 25, 13, 0.1, "dust", -0.12, function (u, v, k) { var q = (u * 3.1 + 20 + v * v * 0.25) % 1; return q < 0.3 ? k - 1 : q < 0.45 ? k + 1 : Math.abs(v + 0.35) < 0.14 ? k + 1 : k; }); ab.ink();
  function legs(p, dim) { [[-6, -14], [3, 0], [11, 12]].forEach(function (q, j) { var s = wave((o.t || 0) + j * 0.3) * 1.5; if (o.stuck) p.limb([[q[0], 9, 2], [q[0] + q[1] * 0.5 + s * 2 - 6, 20 - dim * 2, 1.6], [q[0] + q[1] * 0.9 - 12, 26 + s * 2, 0.8]], "dust", dim); else p.limb([[q[0], 9, 2], [q[0] - 5 + dim * 3, 17 + s * 0.4, 1.6], [q[0] - 13 + dim * 3, 21 + s, 0.8]], "dust", dim); }); }
  var lf = L.legsFar = part(); legs(lf, 1); lf.ink();
  var ch = L.chest = part(); ch.body(2, -3, 17, 14.5, 0, "dust", 0, function (u, v, k) { var h = hash(Math.round(u * 16), Math.round(v * 6)); return Math.abs(v + 0.62 - u * 0.1) < 0.09 || Math.abs(v + 0.25) < 0.07 ? k - 1 : h > 0.84 ? k + 1 : k; }); ch.ink();
  for (i = 0; i < 9; i++) ch.dot(-10 + i * 3, -17 + Math.abs(i - 4) * 0.8, "dust", 4); // a bristly back
  var ln = L.legsNear = part(); legs(ln, 0); ln.ink();
  var bk = L.beak = part(), hx = 22 + (o.look || 0); bk.limb([[hx + 3, 7, 3.4], [hx + 9, 20, 2.2], [hx + 14, 36, 0.7]], "thorn", 0); bk.ink();
  var hd = L.head = part(); hd.body(hx - 2, -2, 8, 12, 0, "dust"); hd.limb([[hx + 8, -9, 2], [hx + 15, -13, 1.6], [hx + 21, -12, 0.7]], "dust", -1); hd.ink();
  var ey = L.eye = part(); ey.body(hx + 2, -2.5, 11, 12, 0.12, "band", 0, function (u, v, k) { var q = ((v * 2 + u * u * 0.35 + (o.scan || 0)) * 1.25 + 10) % 1; if (u * u + v * v > 0.86) return 0; if (u < -0.15 && u > -0.5 && v < -0.4 && v > -0.75) return 5; return q < 0.42 ? ["rose", clamp(k, 1, 3)] : clamp(k, 1, 3); }); ey.ink();
  var wn = L.wingNear = part(); wings(wn, 0); return L;
}
draw(seq(4, function (t, i) { return { beat: i, t: t, y: [0, -1, 0, 1][i] }; }).concat(seq(4, function (t, i) { return { beat: i, t: t, look: [0, 2, 1, -1][i], scan: t * 0.5, y: [0, -1, 0, 1][i] }; }),
  [{ beat: 1, a: -0.22, y: -4 }, { beat: 3, a: -0.3, y: -6 }], [{ beat: 2, a: 0.5, y: 2 }, { beat: 0, a: 0.55, y: 3 }], seq(4, function (t, i) { return { still: i % 2 === 0, beat: 1, stuck: true, a: 0.62 + wave(t) * 0.09, t: t, y: 0 }; })), pose);

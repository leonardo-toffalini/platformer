// Molt: a cicada as broad as a barrel, her head to the right; her feet at the origin. Every pose five times over: as she comes, with one
// skin less, two, three (paler each time), and as one of the skins she leaves: hollow, see-through, split down the back.
var SHELL = [["#120c0e", "#2c1c1c", "#4c3028", "#724a34", "#9c6e48", "#cea070"], ["#1c0f0c", "#442016", "#70361e", "#a0562c", "#cc8444", "#f0bc78"], ["#24200e", "#4c4418", "#7c6c26", "#aa983c", "#d0c264", "#f0e8a4"], ["#1c2c28", "#3e5c50", "#6e9480", "#a0c4a8", "#cce4cc", "#f4fff0"], ["#3a1c0cd0", "#6a3614a0", "#96541c98", "#c07a30a0", "#e0a850b8", "#ffe0a0e0"]];
var GLASS = [["#0c0a12a0", "#2c2a3cb0", "#4c4a60b8", "#1c1420", "#8886a0", "#c0b0a0"], ["#140c10a0", "#4c2c28b0", "#7c4a34b8", "#2c1410", "#b87c50", "#e8b070"], ["#18180ca0", "#4c5024b0", "#7c8440b8", "#2c2c10", "#b0b868", "#e8eca0"], ["#142420a0", "#3c6c60a8", "#70a894b0", "#284c44", "#a8dcc4", "#ecfff0"], ["#3a1c0c60", "#8a501c50", "#b8782c58", "#6a3614a0", "#e0a850a0", "#ffe0a0c0"]];
R.ember = ["#3a0c08", "#8a2410", "#d85020", "#ff9040", "#ffd080", "#fffbe0"];
R.light = ["#6a4418", "#b07a28", "#e8b040", "#ffd870", "#fff0b0", "#fffef0"];
function pose(o) {
  var L = {}; LAYERS.forEach(function (n) { L[n] = new Part(); });
  o.skin = KIND; var husk = o.skin === 4, rot = o.rot || 0, y = o.y || 0, i, q, W1 = "glass" + o.skin, S = "shell" + o.skin;
  function part() { return turned(rot, 0, -24, 0, y); }
  // wings: folded like a roof, or open
  if (o.open) { q = L.wingFar = part(); q.wing(2, -36, o.open + 0.45, 74, 15, W1, 1); q.wing(-4, -34, o.open + 0.95, 50, 13, W1, 1); if (!husk) q.ink(true); }
  // legs: [hip x, far?]
  function leg(p, hip, foot, dim) { var h = part().at(hip[0], hip[1]), k = [(h[0] + foot[0]) / 2 + (foot[0] < h[0] ? -5 : 5), Math.min(h[1], foot[1]) - 9 + (o.y || 0) * 0.3]; p.limb([[h[0], h[1], 3.2], [k[0], k[1], 2.6], [foot[0], foot[1] - 1, 1.5]], S, dim, true); p.limb([[foot[0], foot[1] - 1, 1.3], [foot[0] + 5, foot[1], 0.8]], S, dim, true); }
  var st = o.stride || 0, up = o.air || 0, air = -14 * up;
  q = L.legsFar = new Part(); leg(q, [-6, -16], [-20 - st + 6 * up, air], 1); leg(q, [6, -16], [14 + st, air], 1); if (!husk) q.ink();
  function arm(p, a, dim) { // the digging arms she hooks with. a: [elbow, claw]
    p.limb([[22, -20, 4], [a[0][0], a[0][1], 5.4], [a[1][0], a[1][1], 2.2]], S, dim); p.limb([[a[1][0], a[1][1], 2.4], [a[1][0] + a[2][0], a[1][1] + a[2][1], 0.7]], S, dim);
    for (var j = 1; j < 4; j++) { var t = j / 4, x = a[0][0] + (a[1][0] - a[0][0]) * t, yy = a[0][1] + (a[1][1] - a[0][1]) * t; p.limb([[x, yy, 1.5], [x + a[2][0] * 0.6, yy + a[2][1] * 0.6, 0.6]], S, dim - 1); } }
  var A = o.arm || [[34, -14], [38, -3], [5, 3]];
  q = L.armFar = part(); arm(q, A.map(function (v, n) { return n < 2 ? [v[0] + 5, v[1] - 2] : v; }), 1); if (!husk) q.ink();
  q = L.body = part();
  var br = o.breath || 0, g = part();
  g.body(-20, -21, 29, 13 + br, 0.1 + (o.curl || 0), S, -0.25, function (u, v, k) { var b = (u + 1) * 4.2; b -= Math.floor(b); if (husk) return b < 0.16 ? 1 : k; if (b < 0.14) return ["ember", o.lit ? 4 : 2]; return b < 0.3 ? k - 1 : hash(Math.floor(u * 14), Math.floor(v * 9)) > 0.8 ? k + 1 : k; }); if (!husk) g.ink(); q.stamp(g);
  g = part(); g.body(8, -28, 22, 17, -0.12, S, 0.08, function (u, v, k) { // the thorax, with a face nobody asked for on it
    if (husk && Math.abs(v + 0.55 - u * 0.1) < 0.13 && Math.abs(u) < 0.75) return ["ink", 0];
    if (!husk && Math.abs(v + 0.62) < 0.07 && Math.abs(u) < 0.7) return ["light", 3]; // the seam, already glowing
    var e = Math.pow((Math.abs(u + 0.05) - 0.32) / 0.17, 2) + Math.pow((v + 0.12) / 0.2, 2); if (e < 1) return 0; if (e < 1.7) return clamp(k + 2, 0, 5);
    return Math.abs(v - 0.35) < 0.08 && Math.abs(u) < 0.4 && Math.floor(u * 14) % 2 ? 0 : k; }); if (!husk) g.ink(); q.stamp(g);
  g = part(); var hx = 29 + (o.hx || 0), hy = -27 + (o.hy || 0);
  [[0, -7, 14, -21], [3, -7, 24, -15]].forEach(function (a) { g.limb([[hx + a[0], hy + a[1], 1.1], [hx + a[2], hy + a[3], 0.6]], S, 0); });
  g.body(hx, hy, 12, 14, 0, S, 0.1, function (u, v, k) { return u > 0.1 && Math.abs(Math.sin(v * 11)) < 0.35 ? k - 1 : k; }); // a grille of a face
  g.limb([[hx + 6, hy + 10, 2.6], [hx + 2, hy + 21, 1]], S, 1);
  if (!husk) g.ink(); q.stamp(g);
  g = part(); g.keep = true; // eyes set wide, one of them looking past the edge of her head
  [[hx - 1, hy - 12, 6.5, 1], [hx + 11, hy - 9, 5, 0]].forEach(function (e) { if (husk) { g.body(e[0], e[1], e[2], e[2] * 0.85, 0, S, 0, function (u, v) { return u * u + v * v > 0.55 ? 4 : 0; }); return; }
    g.body(e[0], e[1], e[2], e[2] * 0.85, 0, "ember", 0, function (u, v, k) { return o.dim ? clamp(k - 2, 0, 2) : clamp(k + (o.lit ? 1 : 0), 1, 5); }); });
  if (!husk) { g.ink(); g.set(hx + 1, hy + 0, "light", 5); } q.stamp(g);
  q = L.legsNear = new Part(); leg(q, [-10, -14], [-28 + st, air * 0.8], 0); leg(q, [2, -14], [4 - st - 6 * up, air * 0.8], 0); if (!husk) q.ink();
  q = L.wingNear = part();
  if (o.open) { q.wing(-4, -34, o.open + 0.75, 54, 15, W1, 0); q.wing(0, -38, o.open + 0.15, 84, 17, W1, 0); } else q.wing(6, -40, PI + 0.24 + (o.sag || 0), 78, 15, W1, 0, true);
  if (!husk) q.ink(true);
  q = L.armNear = part(); arm(q, A, 0); if (!husk) q.ink();
  if (o.low) for (var n in L) { L[n].cut(2); L[n].out = L[n].out.filter(function (d) { return d[0] < (OY + 2) * W; }); }
  return L;
}
var up = [[36, -34], [44, -50], [9, 4]], under = [[26, -10], [36, -4], [6, 3]], P = [];
SHELL.forEach(function (s, i) { R["shell" + i] = s; R["glass" + i] = GLASS[i]; });
seq(4, function (t, i) { P.push({ stride: [0, 6, 0, -6][i], y: [0, -1, 0, -1][i] }); }); // walk
P.push({ rot: -0.12, y: -2, hy: -2, stride: 3, arm: [[34, -20], [40, -12], [6, 3]], sag: -0.05 }, { rot: 0.1, y: 4, hy: 3, arm: under, lit: 1, stride: 7, sag: 0.08 }, { rot: 0.17, y: 6, hy: 5, hx: -2, arm: under, lit: 1, stride: 10, sag: 0.18 }); // down low: she will run
seq(3, function (t, i) { P.push({ rot: 0.1, y: 3 + i % 2, hx: 3, stride: [12, -2, -13][i], arm: [[38, -16], [50, -8], [8, 4]], lit: 1, sag: -0.12 }); }); // runs
P.push({ rot: 0.08, y: 3, stride: 4, arm: under, sag: 0.05 }, { rot: -0.36, y: 6, lit: 1, stride: 10, arm: under, sag: -0.34 }); // sits back: she will leap
P.push({ rot: -0.38, air: 0.6, open: PI - 0.5, lit: 1, arm: up, curl: 0.05, hy: -2 }, { rot: -0.1, air: 1, open: PI - 1.1, lit: 1, arm: up, curl: 0.24 }, { rot: 0.22, air: 1.1, open: PI - 0.7, lit: 1, arm: [[38, -20], [50, -18], [10, 8]], curl: 0.3 }); // leaps
P.push({ rot: 0.06, y: 2, arm: under, stride: 2 }, { rot: -0.24, y: 1, lit: 1, arm: [[32, -36], [36, -54], [10, 0]], stride: 5, hx: -2 }); // an arm over her head
P.push({ rot: -0.2, y: 1, lit: 1, arm: up, stride: 5 }, { rot: 0.04, y: 1, lit: 1, hx: 2, stride: 8, arm: [[50, -38], [70, -42], [14, 4]] }, { rot: 0.14, y: 2, lit: 1, hx: 3, stride: 10, arm: [[48, -26], [72, -20], [13, 14]] }); // and out
seq(2, function (t, i) { P.push({ air: 1, open: PI - 0.75 - i * 0.8, lit: 1, arm: [[30, -10], [38, -14], [6, 6]], curl: 0.15 }); }); // hovers
seq(2, function (t, i) { P.push({ rot: 0.08, y: 4 + i, hy: 4 + i, breath: i * 1.6, arm: under, dim: 1, sag: 0.12, stride: 4 }); }); // out of breath
seq(2, function (t, i) { P.push({ rot: PI + 0.08, y: -8, dim: 1, arm: [[34, -8 + i * 2], [30, 2], [-5, 3]], air: 0, hy: 2, sag: 0.1, low: 1, stride: i * 3 }); }); // on her back
DEF = { open: PI + 0.2, breath: 0 }; SNAP = { low: 1, lit: 1, dim: 1 };
draw(P, pose, null, 5);

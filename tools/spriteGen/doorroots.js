// The two roots woven across Tock's door (libs/root.lua counts these pictures). The origin is the foot of the opening's left side; it is
// 64 wide and 96 high. The high root comes in at the upper right corner, the low one at the lower right. First both hold; then, once with
// the low and once with the high one as the last: the other has gone limp, the last one strains (3), and comes down (8).
R.dying = ["#1e1822", "#3e2f38", "#63483f", "#90694f", "#bc9268", "#e4c88c"]; // between bark and grey
R.dead = ["#1a151b", "#352c2c", "#574a42", "#7c6c5a", "#a39178", "#cdbf9c"]; // dry, and gone cold
var DOWN = 8;
// each root is five or six strands: r, how thick from where it comes in to its end; held, limp, fell: where it goes. far: it lies behind the
// others. Together they are no wall but a thing that grew: the two thick ones cross like limbs in a wrestle, the others bulge out at the
// sides, stand on feet that spread over the floor, and cling to the wood above. Between the floor and the wood they still leave no gap
// wider than a few pixels at the edges of the opening, which is where the frog stops
var HIGH = [
  { r: [5.5, 9.5, 2.6], held: [[76, -93], [59, -88], [41, -76], [29, -58], [35, -39], [28, -20], [9, -9], [-15, -2]],
    limp: [[76, -93], [64, -92], [55, -85], [49, -74], [52, -61], [46, -49], [50, -38], [42, -29]],
    fell: [[62, -6], [53, -10], [43, -17], [33, -20], [22, -17], [12, -10], [2, -5], [-12, -2]] },
  { r: [4.5, 5.6, 1.2], held: [[67, -92], [70, -74], [59, -58], [60, -40], [69, -25], [74, -10], [91, -1]],
    limp: [[67, -92], [70, -78], [65, -63], [69, -49], [62, -36], [64, -24], [72, -18]],
    fell: [[60, -14], [66, -20], [74, -17], [80, -9], [87, -4], [95, -3], [104, -1]] },
  { r: [3.6, 3.8, 0.8], far: 1, held: [[62, -91], [38, -93], [15, -84], [-3, -66], [4, -46], [-8, -28], [-3, -13], [-19, -1]],
    limp: [[62, -91], [48, -94], [38, -88], [33, -76], [38, -64], [32, -54], [37, -45], [30, -38]],
    fell: [[40, -4], [30, -6], [20, -4], [10, -7], [0, -4], [-10, -5], [-20, -3], [-30, -1]] },
  { r: [2.4, 2.2, 0.7], far: 1, held: [[64, -89], [45, -67], [56, -47], [47, -27], [60, -13], [55, 1]],
    limp: [[64, -89], [58, -72], [62, -57], [55, -44], [59, -30], [53, -20]],
    fell: [[50, -12], [42, -24], [32, -28], [26, -22], [24, -10], [18, -2]] },
  { r: [3.2, 2.4, 0.6], held: [[66, -92], [47, -99], [30, -97], [18, -106], [6, -103], [-2, -110]],
    limp: [[66, -92], [56, -86], [44, -86], [38, -78], [42, -70], [37, -64]],
    fell: [[70, -4], [58, -4], [50, -12], [40, -7], [30, -9], [22, -2]] },
  { r: [4, 4.2, 1], far: 1, held: [[60, -90], [33, -82], [13, -64], [21, -45], [10, -30], [22, -13], [37, 0]],
    limp: [[60, -90], [51, -78], [44, -67], [48, -55], [41, -45], [44, -33], [36, -24]],
    fell: [[56, -8], [46, -15], [35, -13], [25, -18], [13, -14], [3, -9], [-9, -3]] }];
var LOW = [
  { r: [5.5, 9, 2.2], held: [[76, -5], [57, -9], [43, -22], [47, -42], [33, -61], [13, -73], [-1, -90], [-13, -107]],
    limp: [[76, -5], [62, -8], [51, -16], [39, -24], [28, -21], [17, -11], [4, -6], [-10, -3]],
    fell: [[76, -5], [61, -8], [48, -11], [35, -9], [22, -13], [8, -10], [-7, -5], [-24, -2]] },
  { r: [4.5, 5.2, 1], held: [[68, -6], [49, -13], [23, -17], [7, -34], [12, -55], [32, -72], [53, -83], [58, -98], [73, -109]],
    limp: [[68, -6], [57, -13], [49, -27], [38, -36], [27, -31], [20, -18], [22, -6], [12, -3], [2, -2]],
    fell: [[68, -6], [55, -13], [42, -21], [30, -24], [18, -17], [10, -8], [0, -5], [-8, -8], [-15, -2]] },
  { r: [3.6, 3.6, 0.8], far: 1, held: [[62, -5], [35, -6], [15, -13], [21, -34], [47, -52], [66, -68], [58, -85], [44, -101]],
    limp: [[62, -5], [46, -4], [34, -5], [24, -3], [14, -5], [4, -3], [-6, -4], [-16, -1]],
    fell: [[62, -5], [46, -4], [32, -5], [18, -3], [4, -4], [-8, -3], [-19, -4], [-31, -1]] },
  { r: [2.4, 2.2, 0.7], far: 1, held: [[62, -9], [30, -27], [-3, -41], [5, -60], [-8, -75], [1, -91], [-8, -101]],
    limp: [[62, -9], [56, -22], [48, -12], [42, -5], [35, -3], [28, -7], [20, -2]],
    fell: [[62, -9], [60, -24], [52, -31], [44, -22], [41, -9], [33, -4], [25, -2]] },
  { r: [3.6, 3.2, 0.7], held: [[64, -5], [40, -5], [18, -6], [-3, -5], [-17, -2], [-31, -1]],
    limp: [[64, -5], [40, -4], [18, -4], [-3, -5], [-17, -2], [-31, -1]],
    fell: [[64, -5], [40, -4], [18, -4], [-3, -5], [-17, -2], [-31, -1]] }];

function lerp(a, b, k) { return a.map(function (p, i) { return [p[0] + (b[i][0] - p[0]) * k, p[1] + (b[i][1] - p[1]) * k]; }); }
// the points of a strand every pixel or so along a curve through its own, each with how thick it is there
function curve(q, r, seed) {
  var o = [], n = q.length - 1;
  for (var i = 0; i < n; i++) for (var j = 0; j < 14; j++) {
    var a = q[Math.max(0, i - 1)], b = q[i], c = q[i + 1], d = q[Math.min(n, i + 2)], t = j / 14, u = (i + t) / n, p = [];
    for (var k = 0; k < 2; k++) p.push(0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t));
    var w = u < 0.3 ? r[0] + (r[1] - r[0]) * u / 0.3 : r[1] + (r[2] - r[1]) * (u - 0.3) / 0.7;
    p.push(w * (1 + 0.09 * Math.sin(u * 31 + seed) + 0.06 * Math.sin(u * 67 + seed * 3)));
    o.push(p);
  }
  return o;
}
// a strand: rounded like a limb, with furrows that run along it, a few knots, and its bark worn through here and there
function strand(c, ramp, dim, seed) {
  var p = new Part(), best = {}, along = 0; p.keep = true;
  for (var i = 0; i < c.length; i++) {
    var a = c[i], b = c[Math.min(i + 1, c.length - 1)], z = c[Math.max(i - 1, 0)], tx = b[0] - z[0], ty = b[1] - z[1], l = Math.sqrt(tx * tx + ty * ty) || 1;
    if (i) along += Math.sqrt((a[0] - z[0]) * (a[0] - z[0]) + (a[1] - z[1]) * (a[1] - z[1]));
    var m = Math.ceil(a[2]) + 1;
    for (var y = Math.floor(a[1] - m); y <= a[1] + m; y++) for (var x = Math.floor(a[0] - m); x <= a[0] + m; x++) {
      var dx = x - a[0], dy = y - a[1], d = Math.sqrt(dx * dx + dy * dy) / a[2], id = y * 1000 + x;
      if (d > 1 || best[id] !== undefined && best[id] <= d) continue;
      best[id] = d;
      var k = light(dx / a[2], dy / a[2]), v = (-dx * ty + dy * tx) / l / a[2], s = along + (dx * tx + dy * ty) / l;
      if (a[2] > 2.2) {
        var f = Math.sin(v * a[2] * 1.25 + Math.sin(s * 0.11 + seed) * 1.7 + seed), e = hash(Math.floor(s / 7), Math.floor(v * 2.5) + seed);
        if (f > 0.72 && e > 0.25) k -= 1; else if (f < -0.8 && e > 0.45 && k > 1) k += 1;
        var ks = (s + seed * 17) % 46 - 23, kd = Math.sqrt(ks * ks * 0.5 + (v - 0.15) * (v - 0.15) * a[2] * a[2]);
        if (a[2] > 5) { if (kd < 1.4) k = 0; else if (kd < 2.6) k = 3; else if (kd < 3.6) k = 1; }
      }
      p.set(x, y, ramp, clamp(k - dim, 0, 5));
    }
  }
  p.ink(); return p;
}
// what grows on it while it lives, and hangs on it dry afterwards
function leaves(L, c, dry, seed, n) {
  for (var i = 0; i < n; i++) {
    var q = c[Math.floor(c.length * (0.12 + 0.72 * (i + hash(i, seed) * 0.6) / n))], g = new Part(), j;
    if (dry) for (j = 0; j < 1 + i % 2; j++) g.leaf(q[0] + j * 3, q[1] + q[2] * 0.7, PI / 2 + (j ? -0.35 : 0.3) + hash(i, seed + j) * 0.3, 6 + hash(j, i + seed) * 3, 1.1, "rust", j);
    else for (j = 0; j < 3; j++) g.leaf(q[0] + j * 2 - 2, q[1] - q[2] * 0.6, [-2.3, -1.2, -0.4][j] + hash(i, j + seed) * 0.5, 6 + hash(j, i + seed) * 3, 1.6, "oak", j === 1 ? 0 : 1);
    g.ink(true); L.stamp(g);
  }
}
// small roots that fork off it, to the side and on the way it goes
function forks(L, c, ramp, dim, seed, n) {
  for (var i = 0; i < n; i++) {
    var at = Math.floor(c.length * (0.16 + 0.74 * (i + hash(i, seed + 9) * 0.7) / n)), q = c[at], b = c[Math.min(c.length - 1, at + 3)], side = i % 2 ? 1 : -1;
    var a = Math.atan2(b[1] - q[1], b[0] - q[0]) + side * (0.7 + hash(i, seed) * 0.5), len = 11 + 11 * hash(i, seed + 4), l = [];
    for (var j = 0; j <= 6; j++) { var t = j / 6, w = a - side * t * 0.9; l.push([q[0] + Math.cos(w) * len * t, Math.min(-1, q[1] + Math.sin(w) * len * t), Math.max(0.6, q[2] * 0.42 * (1 - t))]); }
    var p = new Part(); p.limb(l, ramp, dim); p.ink(); L.stamp(p);
  }
}
// snapped off: the pale wood inside, in splinters
function broken(L, x, y, dir) { var p = new Part(); [[-3, 5], [0, 8], [3, 4]].forEach(function (q, i) { p.limb([[x + q[0], y, 1.7], [x + q[0] * 0.7 + dir * 2, y + q[1], 0.5]], "reed", i); }); p.ink(true); L.stamp(p); }

// where the long root goes on from here, it is cut off straight
function flat(p) { for (var y = 0; y < H; y++) for (var x = OX + 75; x < W; x++) p.r[y * W + x] = undefined; p.out = p.out.filter(function (o) { return o[0] % W < OX + 75; }); return p; }

function pose(f) {
  if (f.sprig) { var tuft = new Part(); for (var n = 0; n < 4; n++) tuft.leaf(n * 2 - 3, 0, f.sprig > 1 ? PI / 2 + (n - 1.5) * 0.3 : [-2.5, -1.8, -1.1, -0.4][n], [8, 11, 10, 7][n] - (f.sprig > 1 ? 3 : 0), 1.8, f.sprig > 1 ? "rust" : "oak", f.sprig > 1 ? n % 2 : n % 2); tuft.ink(true); return { wood: tuft }; }
  var wood = new Part(), leaf = new Part(), parts = [], roots = [HIGH, LOW];
  roots.forEach(function (root, n) {
    var last = f.last === undefined || f.last === n, ramp = last ? (f.creak !== undefined || f.fall !== undefined ? (f.fall > 0.4 ? "dead" : "dying") : "bark") : "dead";
    root.forEach(function (s, i) {
      var q = last ? s.held : s.limp, k = f.fall === undefined ? 0 : clamp(f.fall * 1.25 - i * 0.07, 0, 1);
      if (f.creak !== undefined && last) q = q.map(function (p, j) { var e = Math.min(j, q.length - 1 - j) * 0.6; return [p[0] + [1.5, -2, 2.5][f.creak] * e * (i % 2 ? -0.5 : 0.6), p[1] + f.creak * e * 0.7]; });
      if (k > 0) { // it folds as it comes down, and the ground stops it
        q = lerp(q, s.fell, k * k);
        if (k < 1) q = q.map(function (p, j) { return [p[0] + Math.sin(j * 1.9 + i) * 7 * Math.sin(k * PI), p[1]]; });
      }
      parts.push({ q: q, s: s, i: i, n: n, ramp: ramp, order: (s.far ? 0 : 10) + (4 - i) * 2 + (n === (i % 2) ? 1 : 0) });
    });
  });
  parts.sort(function (a, b) { return a.order - b.order; });
  parts.forEach(function (o) {
    var c = curve(o.q, o.s.r, o.i * 2 + o.n + 1);
    if (f.fall > 0) c.forEach(function (p) { p[1] = Math.min(p[1], 1 - p[2] * 0.8); });
    if (!o.s.far) forks(wood, c, o.ramp, 1, o.i * 3 + o.n, o.i ? 3 : 5);
    var p = strand(c, o.ramp, o.s.far ? 1 : 0, o.i * 2 + o.n + 1);
    if (!o.i) flat(p);
    wood.stamp(p);
    if (o.i < 2 && !(f.fall > 0.5)) leaves(wood, c, o.ramp !== "bark", o.i + o.n * 5, o.i ? 2 : 4);
  });
  if (f.fall > 0) { // the end of the high root stays up where it came in
    wood.stamp(flat(strand(curve([[76, -93], [69, -92], [63, -89], [60, -83]], [5.5, 5, 4], 3), "dead", 0, 3))); broken(wood, 60, -80, -1);
    var g = new Part(); for (var i = 0; i < 9; i++) if (f.fall < 0.95) { var t = f.fall; g.limb([[34 + (hash(i, 1) - 0.5) * (30 + 70 * t), -60 + hash(i, 2) * 30 - 50 * t * hash(i, 4) + 75 * t * t, 1.5], [36 + (hash(i, 1) - 0.5) * (34 + 74 * t), -56 + hash(i, 2) * 30 - 50 * t * hash(i, 4) + 75 * t * t, 0.6]], i % 2 ? "reed" : "dead", 1); } g.ink(true); wood.stamp(g);
  }
  for (var y = OY + 2; y < H; y++) for (var x = 0; x < W; x++) wood.r[y * W + x] = undefined; // the floor
  wood.out = []; return { wood: wood };
}
var frames = [{}];
[1, 0].forEach(function (last) {
  frames.push({ last: last });
  for (var i = 0; i < 3; i++) frames.push({ last: last, creak: i });
  for (i = 1; i <= DOWN; i++) frames.push({ last: last, fall: i / DOWN });
});
frames.push({ sprig: 1 }, { sprig: 2 }); // for the long roots, in leaf and dry
draw(frames, pose);

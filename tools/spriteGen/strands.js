// Roots and branches that wind, for doorroots.js and windfall.js: how one is shaded, and what grows on it and forks off it.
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
// a strand: rounded like a limb, with furrows that run along it, a few knots (plain: none), and its bark worn through here and there
function strand(c, ramp, dim, seed, plain) {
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
        if (a[2] > 5 && !plain) { if (kd < 1.4) k = 0; else if (kd < 2.6) k = 3; else if (kd < 3.6) k = 1; }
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

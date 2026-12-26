// The obstacles that don't hurt (libs/obstacle.lua), the origin at the middle of the top of the box they collide with: a felled log,
// a felled trunk, stumps one to three cells tall, a log on two vines, a heavy bole on its rope, a log afloat; all of it
// again in the grey wood of the Cradlewood; then a big leaf that folds, in four frames, for each; a ram, rollers in four
// frames, a hub and a log of its wheel, in both woods; a night flower open, closing and shut; a toadstool at rest, pressed and
// sprung. Their tops are pale and flat, so that they read as something to stand on; no hooks, and no red but the toadstool's, so that they
// don't read as something that hurts
function endface(p, cx, cy, rx, ry, wood) { // the sawn end, with its rings
  p.body(cx, cy, rx, ry, 0, "reed", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.86 ? [wood, 1] : d < 0.16 ? 1 : Math.sin(d * ry * 1.25) > 0.35 ? 2 : u < 0 ? 4 : 3; });
}
// a log lying from x0 to x1, its top at 0 and h tall: rounded, with grooves along it. face: its sawn end on the left
function lying(p, x0, x1, h, wood, seed, face) {
  for (var x = x0; x <= x1; x++) {
    var e = clamp((x1 - x + 1) / 5, 0, 1), torn = hash(x >> 1, seed) * 3 * (1 - e), y0 = Math.round((1 - e) * h * 0.12 + torn), y1 = h - 1 - y0;
    for (var y = y0; y <= y1; y++) {
      var v = y / h, g = Math.sin(y * 1.35 + Math.sin(x * 0.045 + seed) * 2.4 + Math.sin(x * 0.13 + y * 0.1) * 0.7);
      var k = v < 0.1 ? 4 : v < 0.4 ? 3 : v < 0.7 ? 2 : 1;
      p.set(x, y, wood, k - (g > 0.62 && v > 0.06 ? 1 : 0) + (g < -0.93 && v > 0.1 && v < 0.6 ? 1 : 0));
    }
  }
  if (face) endface(p, x0 + 1, (h - 1) / 2, Math.max(5, h * 0.17), h / 2, wood);
}
function knot(p, x, y, r, wood) { p.body(x, y, r * 1.3, r, 0, wood, 0, function (u, v) { var d = u * u + v * v; return d < 0.3 ? 0 : d < 0.62 ? 2 : 1; }); }
function lit(p, x0, x1, seed) { for (var x = x0; x <= x1; x++) { p.set(x, 0, "reed", hash(x >> 1, seed) > 0.6 ? 4 : 3); if (hash(x, seed + 1) > 0.35) p.set(x, 1, "reed", hash(x, seed + 2) > 0.5 ? 3 : 2); } }
// moss on its shoulders: hangs down the side and leaves the top flat
function moss(m, x0, x1, len, ramp, seed) {
  for (var x = x0; x <= x1; x++) { m.set(x, 0, ramp, hash(x, seed) > 0.4 ? 4 : 3); m.set(x, 1, ramp, 3); m.set(x, 2, ramp, 2); }
  for (x = x0; x <= x1; x += 4) m.leaf(x, 1, PI / 2 + (hash(x, seed) - 0.5) * 0.9, len * (0.6 + 0.6 * hash(x, seed + 3)), 1.9, ramp, x % 3 === 0 ? 1 : 0);
}
function flat(p) { p.out = p.out.filter(function (o) { return Math.floor(o[0] / W) - OY >= 0; }); } // no dark line over the top
function root(p, pts, wood, dim) { p.limb(pts, wood, dim || 0); }

function log(w, h) { return function (L, wood, green) {
  var b = L.wood = new Part(), m = L.moss = new Part(), s = L.back = new Part(), x = w / 2;
  if (h > 40) { root(s, [[x - 34, 14, 7], [x - 14, -2, 4.5], [x - 6, -13, 2]], wood, 1); s.ink(true); }
  lying(b, -x + 2, x - 1, h + 3, wood, w, true); lit(b, -x + 8, x - 6, w);
  knot(b, x * 0.3, h * 0.45, h > 40 ? 6 : 4, wood);
  if (h > 40) { knot(b, -x * 0.35, h * 0.68, 4, wood); [[-0.1, 0.8], [0.55, 0.3]].forEach(function (q) { b.limb([[x * q[0], h * q[1], 1], [x * q[0] + 26, h * q[1] + 2, 0.8]], wood, 2); }); }
  b.ink(true); flat(b);
  moss(m, -x * 0.42, x * 0.08, h > 40 ? 14 : 8, green, 3); moss(m, x * 0.62, x * 0.84, h > 40 ? 12 : 7, green, 5);
  for (var i = 0; i < 5; i++) m.leaf(-x + 6 + i * w / 4.6, h + 2, -PI / 2 + (hash(i, 8) - 0.5) * 1.6, 9, 1.8, green, 1);
  m.ink(true); flat(m);
}; }
function stump(h) { return function (L, wood, green) {
  var b = L.wood = new Part(), m = L.moss = new Part(), s = L.back = new Part(), y, x;
  [[-1, 17], [1, 21]].forEach(function (q) { root(s, [[q[0] * 8, h - 16, 6], [q[0] * 15, h - 4, 5], [q[0] * q[1] * 1.35, h + 5, 3]], wood, q[0] > 0 ? 1 : 0); }); s.ink(true);
  for (y = 0; y < h + 6; y++) for (x = -16; x < 16; x++) {
    var low = clamp((y - h + 14) / 14, 0, 1), waist = h > 40 ? Math.sin(clamp(y / h, 0, 1) * PI) * 2.2 : 0, r = 15.5 - waist + low * 2 + Math.sin(y * 0.21 + (x > 0 ? 2 : 0)) * 0.6;
    if (Math.abs(x + 0.5) > r) continue;
    var u = (x + 0.5) / r, g = Math.sin(x * 1.25 + Math.sin(y * 0.09 + x * 0.05) * 1.8), k = u < -0.72 ? 2 : u < 0.05 ? 3 : u < 0.6 ? 2 : 1;
    b.set(x, y, wood, k - (g > 0.6 ? 1 : 0));
  }
  b.body(0, 3.5, 15.6, 4.2, 0, "reed", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.9 ? 2 : d < 0.18 ? 1 : Math.sin(d * 15) > 0.45 ? 2 : u < 0.2 ? 4 : 3; });
  for (x = -15; x < 15; x++) { b.set(x, 0, "reed", hash(x, h) > 0.5 ? 4 : 3); }
  if (h > 40) knot(b, 4, h * 0.45, 4.5, wood);
  if (h > 80) b.limb([[-10, 60, 3], [-18, 54, 2], [-22, 46, 1]], wood, 0);
  b.ink(true); flat(b);
  for (x = 0; x < 6; x++) m.leaf(-15 + x * 6, h + 2, -PI / 2 + (hash(x, h) - 0.5) * 1.7, 10, 1.9, green, x % 2);
  for (x = 0; x < 4; x++) m.leaf(-16 + x * 1.5, 6 + x * 5, PI / 2 + 0.2 * (x - 1), 9, 1.8, green, x % 2);
  m.ink(true); flat(m);
}; }
function bands(m, x, y0, y1) { for (var k = -1; k <= 1; k++) m.limb([[x + k * 3 - 1, y0, 1.5], [x + k * 3 + 1, (y0 + y1) / 2, 1.6], [x + k * 3, y1, 1.5]], "reed", k > 0 ? 2 : 1); }
function hung(L, wood, green) { // the log on two vines
  var b = L.wood = new Part(), m = L.moss = new Part(), t = L.back = new Part();
  lying(b, -46, 47, 22, wood, 4, true); lit(b, -40, 42, 4); knot(b, 10, 11, 3.4, wood); b.ink(true); flat(b);
  bands(t, -34, -5, 24); bands(t, 34, -5, 24);
  var f = new Part(); bands(f, -34, 0, 21); bands(f, 34, 0, 21); f.ink(true); m.stamp(f); t.ink(true);
  for (var i = 0; i < 7; i++) m.leaf(-24 + i * 7, 19, PI / 2 + (hash(i, 2) - 0.5) * 0.8, 8 + hash(i, 5) * 9, 1.8, green, i % 2);
}
function bole(L, wood, green) { // heavy, blunt and round-bottomed
  var b = L.wood = new Part(), m = L.moss = new Part(), x, y;
  for (y = 0; y < 64; y++) for (x = -32; x < 32; x++) {
    var r = y < 5 ? 28 + y * 0.8 : y > 50 ? 31.5 - Math.pow((y - 50) / 13, 2) * 6 : 31.5, u = (x + 0.5) / r; if (Math.abs(u) > 1) continue;
    var g = Math.sin(x * 0.95 + Math.sin(y * 0.08 + x * 0.06) * 2.2), k = u < -0.8 ? 2 : u < -0.05 ? 3 : u < 0.55 ? 2 : 1;
    b.set(x, y, wood, k - (g > 0.62 ? 1 : 0) - (y > 56 ? 1 : 0));
  }
  b.body(0, 4, 28, 5, 0, "reed", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.92 ? 2 : d < 0.12 ? 1 : Math.sin(d * 22) > 0.4 ? 2 : u < 0.2 ? 4 : 3; });
  for (x = -28; x < 28; x++) b.set(x, 0, "reed", hash(x, 9) > 0.5 ? 4 : 3);
  knot(b, 12, 42, 6, wood); knot(b, -15, 52, 3.5, wood); b.ink(true); flat(b);
  var f = new Part(), i; for (i = 0; i < 3; i++) { var q = []; for (var j = 0; j <= 12; j++) q.push([-31 + 62 * j / 12, 20 + i * 4 + Math.sin(PI * j / 12) * 5, 1.7]); f.limb(q, "reed", i === 2 ? 2 : 1); }
  [-12, 12].forEach(function (d) { f.limb([[d, 0, 1.6], [d * 1.05, 12, 1.6], [d * 1.2, 26, 1.6]], "reed", 1); }); f.ink(true); m.stamp(f);
  for (i = 0; i < 6; i++) m.leaf(-30 + i * 4, 8 + i, PI / 2 + (hash(i, 6) - 0.5), 9 + hash(i, 1) * 5, 1.9, green, i % 2);
}
function afloat(L, wood, green) {
  var b = L.wood = new Part(), m = L.moss = new Part(), s = L.back = new Part();
  root(s, [[30, 6, 4], [40, -5, 2.6], [43, -13, 1]], wood, 1); s.ink(true);
  lying(b, -46, 47, 22, wood, 7, true); lit(b, -40, 28, 7); knot(b, -8, 10, 3.4, wood); b.ink(true); flat(b);
  moss(m, -30, -12, 7, green, 2); moss(m, 8, 22, 6, green, 6); m.ink(true); flat(m);
}
// the leaf: as wide as two cells, on a stalk from below; k: 0 flat, 1 bent under the weight, 2 hanging, 3 folded
// v at k, which may be anywhere between two of the pictures 0, 1, 2 and so on: the ones in between are drawn, not only jumped over
function amid(v, k) { var i = Math.min(Math.floor(k), v.length - 2); return v[i] + (v[i + 1] - v[i]) * (k - i); }
function bigleaf(L, k, green) {
  var b = L.wood = new Part(), s = L.back = new Part(), n = L.moss = new Part(), x, w = Math.round(amid([32, 31, 21, 9], k)), bend = amid([3, 8, 34, 30], k), j, top = amid([0, 2, 0, 0], k), curl = amid([3, 3, 1.7, 1.7], k), deep = amid([8, 8, 12, 12], k);
  s.limb([[0, 5, 2.2], [3, 26, 2], [-2, 48, 1.6], [2, 70, 1.2]], green, 1); [[2, 24, 0.5], [0, 42, 2.5]].forEach(function (q) { s.leaf(q[0], q[1], q[2], 14, 2.8, green, 1); }); s.ink(true);
  for (x = -w; x <= w; x++) {
    var u = x / w, y0 = top + bend * Math.pow(Math.abs(u), curl), thick = deep * Math.sqrt(1 - u * u) + 1;
    for (j = 0; j < thick; j++) { var rib = Math.abs((Math.abs(x) + j * 1.6) % 9) < 1.2; b.set(x, y0 + j, green, j < 1 ? 5 : j < 2.5 ? 4 : (j > thick - 2 ? 1 : 3) - (rib ? 1 : 0)); }
  }
  b.ink(true); if (k === 0) flat(b);
  if (k < 2) for (x = -20; x <= 20; x += 10) n.line([[x, 3], [x + (x < 0 ? -4 : 4), 7]], green, 1);
}
function ram(L, wood, green) { // blunt at both ends, bound where it hangs, its face worn by what it has hit
  var b = L.wood = new Part(), m = L.moss = new Part(), t = L.back = new Part();
  lying(b, -46, 47, 32, wood, 11, false); lit(b, -38, 38, 11);
  [-1, 1].forEach(function (d) { for (var y = 0; y < 32; y++) { var in_ = Math.round(Math.pow((y - 15.5) / 15.5, 2) * 5); for (var x = 0; x < 11 - in_; x++) b.set(d * (47 - in_ - x) + (d < 0 ? 0 : 0), y, "reed", x === 0 ? 2 : (x + (y >> 2)) % 4 === 0 ? 1 : y < 12 ? 4 : y < 22 ? 3 : 2); } });
  knot(b, 6, 16, 4.5, wood); b.ink(true); flat(b);
  bands(t, -34, -5, 34); bands(t, 34, -5, 34); t.ink(true);
  var f = new Part(); bands(f, -30, 0, 31); bands(f, 30, 0, 31); f.ink(true); m.stamp(f);
  for (var i = 0; i < 5; i++) m.leaf(-16 + i * 8, 29, PI / 2 + (hash(i, 2) - 0.5) * 0.8, 6 + hash(i, 5) * 6, 1.8, green, i % 2);
}
function rollers(n) { return function (L, wood) { // six logs seen from their ends, turning; n: a quarter of a turn in four steps
  var b = L.wood = new Part(), m = L.moss = new Part(), t = L.back = new Part(), i;
  t.limb([[-62, 11, 2.4], [62, 11, 2.4]], wood, 2); t.ink(true);
  for (i = 0; i < 6; i++) { var p = new Part(), a = (n / 4 + (i % 2) * 0.5) * PI / 2; (function (a) {
    p.body(-53 + i * 21.2, 11, 11, 11, 0, "reed", 0, function (u, v) {
      var d = Math.sqrt(u * u + v * v), q = Math.atan2(v, u) - a, spoke = Math.abs(Math.sin(q * 2)) * d;
      if (d > 0.8) return [wood, v < -0.3 ? 4 : v < 0.4 ? 3 : 1]; if (d < 0.2) return [wood, 0]; if (spoke < 0.16) return [wood, 1];
      return (d > 0.45 && d < 0.56 ? 2 : 3) + (v < 0 ? 1 : 0);
    }); })(a); p.ink(true); b.stamp(p); }
  [-60, 60].forEach(function (x) { m.limb([[x, -5, 1.6], [x + 1, 11, 1.8], [x, 25, 1.4]], "reed", 1); }); m.ink(true);
}; }
function hub(L, wood, green) {
  var b = L.wood = new Part(), m = L.moss = new Part(); b.body(0, 0, 15, 15, 0, "reed", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.82 ? [wood, v < 0 ? 3 : 1] : d < 0.22 ? [wood, 0] : Math.sin(d * 19) > 0.4 ? 2 : v < 0 ? 4 : 3; }); b.ink(true);
  for (var i = 0; i < 3; i++) m.limb([[-14, -5 + i * 5, 1.4], [0, -2 + i * 5, 1.5], [14, -6 + i * 5, 1.4]], "reed", i > 1 ? 2 : 1); m.ink(true);
}
function wheellog(L, wood, green) { var b = L.wood = new Part(), m = L.moss = new Part(); lying(b, -30, 31, 22, wood, 13, true); lit(b, -24, 26, 13); b.ink(true); flat(b); m.limb([[-3, 1, 1.5], [-2, 11, 1.6], [-3, 21, 1.5]], "reed", 1); m.limb([[2, 1, 1.5], [3, 11, 1.6], [2, 21, 1.5]], "reed", 2); m.ink(true); flat(m); for (var i = 0; i < 4; i++) m.leaf(8 + i * 5, 19, PI / 2 + (hash(i, 4) - 0.5), 7 + hash(i, 1) * 4, 1.7, green, i % 2); }
function flower(L, k) { // k: 0 open, flat on top; 1 closing; 2 a bud
  var b = L.wood = new Part(), s = L.back = new Part(), n = L.moss = new Part(), i, x;
  s.limb([[0, 6, 2.4], [3, 26, 2], [-2, 48, 1.6], [2, 70, 1.2]], "oak", 1); [[2, 26, 0.4], [0, 44, 2.6]].forEach(function (q) { s.leaf(q[0], q[1], q[2], 15, 2.8, "oak", 1); }); s.ink(true);
  if (k === 0) {
    for (i = 0; i < 6; i++) { var p = new Part(), d = i % 2 ? 1 : -1, r = Math.floor(i / 2); p.leaf(d * 3, 9, d > 0 ? 0.05 + r * 0.36 : PI - 0.05 - r * 0.36, 29 - r * 5, 4.4, (L.petal || "lilac"), r === 0 ? 0 : 1); p.ink(true); b.stamp(p); }
    for (x = -32; x < 32; x++) { var e = 1 - Math.abs(x + 0.5) / 32; for (i = 0; i < 2 + e * 5; i++) b.set(x, i, (L.petal || "lilac"), i === 0 ? 5 : i === 1 ? 4 : (Math.abs(x) + i) % 8 === 0 ? 1 : 3); }
    b.ink(true); flat(b); n.body(0, 5, 9, 3.5, 0, "teal", 0, function (u, v) { return u * u + v * v < 0.4 ? 5 : 3; });
  } else if (k < 1) { // its petals come up from where they lie, the lowest on the outside
    [0, 1, 2].forEach(function (j) { [-1, 1].forEach(function (d) {
      var p = new Part(); p.leaf(d * (3 - 1.5 * k), 9 + 5 * k, -PI / 2 + d * amid([[2.34, 0.95], [1.98, 0.55], [1.62, 0.15]][j], k), amid([[21, 24], [25, 22], [29, 20]][j], k), 4.6, (L.petal || "lilac"), amid([[1, 2], [1, 1], [0, 1]][j], k)); p.ink(true); b.stamp(p); }); });
    n.body(0, 6 + 5 * k, 9 * (1 - k * 0.6), 3.5 * (1 - k * 0.5), 0, "teal", 0, function (u, v) { return u * u + v * v < 0.4 ? 5 : 3; });
  } else {
    var a = [amid([0.95, 0.24], k - 1), amid([0.55, 0.12], k - 1), amid([0.15, 0.02], k - 1)], len = amid([24, 25], k - 1);
    a.forEach(function (q, j) { [-1, 1].forEach(function (d) { var p = new Part(); p.leaf(d * 1.5, 14, -PI / 2 + d * q, len - j * 2, amid([4.6, 4], k - 1), (L.petal || "lilac"), j === 0 ? 2 : 1); p.ink(true); b.stamp(p); }); });
    n.leaf(-1, 16, -PI / 2 - 0.5, 10, 2.4, "oak", 0); n.leaf(1, 16, -PI / 2 + 0.5, 10, 2.4, "oak", 1); n.ink(true);
  }
}
// a toadstool that throws the frog: k: 0 at rest, 1 pressed flat under it, 2 sprung up behind it. Red with cream warts, as nothing that
// hurts is; its dome bulges a little over the top of its box, so that the frog's feet sink in. Under it gold gills shine on a pale stem
function cap(L, k) {
  var b = L.wood = new Part(), s = L.back = new Part(), n = L.moss = new Part(), x, y;
  function of(rest, flat, up) { return rest + (give < 0 ? (rest - flat) * give : (up - rest) * give); }
  var give = k === 1 ? -1 : k === 2 ? 1 : k; // from -1, pressed flat, to 1, sprung up; or anywhere between
  var top = Math.round(of(-7, 5, -13)), rim = Math.round(of(13, 17, 9)), w = Math.round(of(34, 38, 31)), hang = of(4, 3, 5), stem = of(7.5, 9, 6.5), h = rim - top;
  function edge(u) { return rim + hang * (Math.sqrt(1 - u * u) - 0.35); } // the front of the rim, lowest in the middle
  function dome(u) { return rim - h * Math.pow(1 - Math.pow(Math.abs(u), 2.5), 0.56); }
  // the stem: thick at the foot, with a torn skirt under the gills and rings of warts on the bulb
  var f = new Part(); f.limb([[0, rim, stem], [1, 22, stem + 0.5], [0, 28, 10.5], [0, 30, 10]], "pale", 0);
  for (y = 25; y < 35; y += 4) for (x = -8; x <= 8; x += 4) f.set(x + (y % 2), y + Math.round(1.5 - x * x / 50), "pale", x < 0 ? 5 : 3);
  f.ink(true); s.stamp(f);
  var sk = new Part(), sy = rim + Math.round(of(7, 4, 9));
  for (x = -12; x <= 12; x++) { var fall = 4 + 2 * hash(x >> 1, 4) - x * x / 60; for (y = 0; y < fall; y++) sk.set(x, sy + y + x * x / 48, "pale", (y < 1 ? 5 : y < 3 ? 4 : 3) - (x > 5 ? 1 : 0) - (x % 4 === 0 ? 1 : 0)); }
  sk.ink(true); s.stamp(sk);
  // the gills, seen from a little below
  var g = new Part();
  for (x = -w + 3; x < w - 3; x++) { var q = (x + 0.5) / (w - 3), deep = edge(q) + 4.5 * Math.sqrt(1 - q * q); for (y = rim - 2; y < deep; y++) g.set(x, y, "glow", (Math.round(x + (y - rim) * q * -1.4) % 3 === 0 ? 1 : 3) - (Math.abs(q) > 0.75 ? 1 : 0)); }
  g.ink(true); s.stamp(g);
  // the cap
  for (x = -w; x < w; x++) {
    var u = (x + 0.5) / w, y0 = dome(u), y1 = edge(u);
    for (y = Math.round(y0); y < y1; y++) {
      var v = (y - top) / (y1 - top), l = 0.95 - v * 0.75 - Math.abs(u + 0.28) * 0.5, step = l > 0.62 ? 4 : l > 0.3 ? 3 : l > -0.02 ? 2 : 1;
      b.set(x, y, "toadstool", y > y1 - 1.5 ? (u < 0.3 ? 2 : 1) : step);
    }
  }
  // its warts: smaller and narrower toward the sides, each with its own shade under it
  [[-0.14, 0.32, 7, 3.9], [0.42, 0.4, 5.2, 3.3], [-0.62, 0.52, 5.2, 3.4], [0.12, 0.76, 4.4, 2.6], [-0.34, 0.82, 2.8, 1.9], [0.77, 0.74, 4.2, 2.9], [-0.88, 0.84, 3, 2.2]].forEach(function (q) {
    var cx = q[0] * w, c0 = dome(q[0]), cy = c0 + (edge(q[0]) - c0) * q[1], rx = q[2] * Math.sqrt(1 - q[0] * q[0] * 0.7), ry = q[3] * of(1, 0.68, 1.15);
    function on(px, py) { var e = px / w; return Math.abs(e) < 1 && py >= dome(e) && py < edge(e) - 1; }
    for (var py = Math.floor(cy - ry - 1); py <= cy + ry + 2; py++) for (var px = Math.floor(cx - rx - 1); px <= cx + rx + 1; px++) {
      if (!on(px + 0.5, py)) continue;
      var d = Math.pow((px + 0.5 - cx) / rx, 2), e = (py + 0.5 - cy) / ry;
      if (d + e * e <= 1) b.set(px, py, "pale", e + (px - cx) / rx * 0.4 > 0.45 ? 3 : e < -0.1 ? 5 : 4);
      else if (d + Math.pow((py - 0.8 - cy) / ry, 2) <= 1) b.set(px, py, "toadstool", 1);
    }
  });
  b.ink(true);
  // two small ones at its foot, and grass
  [[-22, 32, 5, -3], [19, 33, 3.8, 3]].forEach(function (q) {
    var p = new Part(), cy = q[1] - q[2] * 1.5 + (give < -0.7 ? 1 : 0); p.limb([[q[0], q[1] + 2, 2], [q[0] + q[3], cy, 1.5]], "pale", 0); p.ink(true); n.stamp(p); p = new Part();
    p.body(q[0] + q[3], cy, q[2], q[2] * 0.85, 0, "toadstool", 0, function (u, v, c) { return v > 0.35 ? null : c + 1; });
    p.set(q[0] + q[3] - 2, cy - 2, "pale", 5); p.set(q[0] + q[3] - 1, cy - 2, "pale", 5); p.set(q[0] + q[3] + 2, cy - 1, "pale", 4); if (q[2] > 4.5) p.set(q[0] + q[3] + 1, cy - 4, "pale", 5);
    p.keep = true; p.ink(true); n.stamp(p);
  });
  var t = new Part(); for (x = 0; x < 8; x++) t.leaf(-17 + x * 4.6 + hash(x, 8) * 3, 35, -PI / 2 + (hash(x, 6) - 0.5) * 1.6, 4 + 6 * hash(x, 2), 1.6, "oak", x % 2); t.ink(true); n.stamp(t);
  // the spores it lets go
  if (Math.abs(give) > 0.5) for (x = 0; x < 16; x++) { var a = PI * (x + hash(x, 3)) / 16, r = give < 0 ? 1.12 : 1.35 + 0.3 * hash(x, 9), mx = -Math.cos(a) * w * r, my = rim + (give < 0 ? 3 : -2) - Math.sin(a) * (give < 0 ? 5 : 16) * hash(x, 5); if (Math.abs(mx) < w + 1) continue; n.set(mx, my, "glow", 4); if (x % 3) n.set(mx + 1, my, "glow", 3); if (x % 3 === 1) { n.set(mx, my + 1, "glow", 3); n.set(mx + 1, my + 1, "glow", 2); } }
}
var frames = [];
["bark", "grey"].forEach(function (w) { [log(96, 32), log(128, 64), stump(32), stump(64), stump(96), hung, bole, afloat].forEach(function (f) { frames.push([f, w, w === "bark" ? "oak" : "willow"]); }); });
["oak", "willow"].forEach(function (g) { for (var k = 0; k < 4; k++) frames.push([bigleaf, k, g]); });
["bark", "grey"].forEach(function (w) { [ram, rollers(0), rollers(1), rollers(2), rollers(3), hub, wheellog].forEach(function (f) { frames.push([f, w, w === "bark" ? "oak" : "willow"]); }); });
[0, 1, 2].forEach(function (k) { frames.push([flower, k]); }); [0, 1, 2].forEach(function (k) { frames.push([cap, k]); });
if (NAME === "obstacles") draw(frames, function (f) { var L = {}; f[0](L, f[1], f[2]); return L; });
if (NAME === "obstacles-moves") { // all the pictures of what folds, shuts and springs in the first two levels: libs/obstacle.lua counts them
  frames = [];
  ["oak", "willow"].forEach(function (g) { [0, 0.35, 0.7, 1, 1.2, 1.4, 1.6, 1.8, 2, 2.35, 2.7, 3].forEach(function (k) { frames.push([bigleaf, k, g]); }); });
  [0, 0.25, 0.5, 0.75, 1, 1.35, 1.7, 2].forEach(function (k) { frames.push([flower, k]); });
  [1, -0.67, -0.34, 0, 0.34, 0.67, 2].forEach(function (k) { frames.push([cap, k]); }); // pressed, up to sprung
  draw(frames, function (f) { var L = {}; f[0](L, f[1], f[2]); return L; });
}

// What has fallen across a way and can be broken open (libs/windfall.lua counts these pictures). The origin is the middle of the foot of
// the opening, 96 wide and 96 high. A dead trunk came down in it, torn off at its lower end, with a tangle of branches round it: whole, hit
// once, hit twice, and what is left lying when it is open; then the pieces that fly off, each around the origin. It is grey and dry and shows
// pale splinters, so that it doesn't look like the felled logs of obstacles.js, which stay where they are.
// a strand: p its points, r how thick (start, middle, end), a and b: it is torn off at that end, cut: snapped from that hit on, at and gap: where and
// how much of it is missing then (lost: all before that too), from: lies there only from that hit on, n: how many dry leaves, forks: how many twigs
var TRUNK = [
  { p: [[50,-98],[30,-68],[42,-36],[28,2]], r: [6,6.8,3.6], ramp: "bark", dim: 1, cut: 2, at: 0.5, gap: 0.5 },
  { p: [[-16,-98],[0,-72],[-12,-40],[6,-14],[-2,2]], r: [4.4,6,3.2], ramp: "bark", dim: 1, cut: 1, at: 0.5, gap: 0.5 },
  { p: [[-52,-100],[-34,-68],[-42,-40],[-28,-12]], r: [4,5.6,2.8], ramp: "grey", dim: 1, cut: 1, at: 0.55, gap: 0.5 },
  { p: [[-46,-22],[-16,-34],[16,-56],[54,-94]], r: [20,23,24], ramp: "grey", plain: true, a: true, cut: 2, at: 0.47, gap: 0.3 },
  { p: [[0,-52],[-10,-68],[-26,-78],[-40,-90]], r: [7.6,5.6,2], ramp: "grey", cut: 1, at: 0.72, gap: 0.45 },
  { p: [[18,-40],[30,-24],[24,-8],[36,2]], r: [8.8,6.4,4], ramp: "grey", cut: 2, at: 0.6, gap: 0.45 },
  { p: [[26,-48],[42,-40],[48,-20],[54,0]], r: [4.8,4.8,2.4], ramp: "bark", cut: 1, at: 0.5, gap: 0.45, forks: 1 },
  { p: [[-54,-46],[-30,-70],[2,-78],[34,-96]], r: [2.8,5.6,4], ramp: "bark", cut: 1, at: 0.42, gap: 0.5, forks: 2, lost: true },
  { p: [[-36,-100],[-20,-62],[-26,-34],[-42,-4]], r: [3.2,5,2.6], ramp: "bark", cut: 1, at: 0.45, gap: 0.6, n: 2 },
  { p: [[-52,-4],[-24,-10],[14,-7],[54,-6]], r: [4,6.4,3.6], ramp: "bark", a: true, n: 2, forks: 1 },
  { from: 1, p: [[-56,-3],[-42,-6],[-26,-3]], r: [3,4,2.4], ramp: "grey", a: true, b: true },
  { from: 2, p: [[-12,-6],[10,-12],[30,-6]], r: [5.2,6.8,4.4], ramp: "grey", a: true, b: true }];
var LEFT = [TRUNK[9], TRUNK[10], TRUNK[11], { p: [[-28,-8],[-12,-10],[4,-9]], r: [8.4,9.6,7.2], ramp: "grey", plain: true, a: true, b: true },
  { p: [[48,-98],[40,-90],[34,-80]], r: [6,5.2,4], ramp: "bark", dim: 1, b: true }, { p: [[-18,-98],[-12,-90],[-8,-82]], r: [4.8,4.8,3.6], ramp: "bark", dim: 1, b: true }];

// torn off at c, away from d: the pale wood inside, in splinters
function torn(L, c, d, seed) {
  var l = Math.sqrt((c[0] - d[0]) * (c[0] - d[0]) + (c[1] - d[1]) * (c[1] - d[1])) || 1, x = (c[0] - d[0]) / l, y = (c[1] - d[1]) / l, p = new Part(), n = Math.max(3, Math.round(c[2] * 0.7));
  for (var i = 0; i < n; i++) {
    var o = ((i + 0.5) / n * 2 - 1) * c[2] * 0.8, len = 2 + c[2] * (0.2 + 0.6 * hash(i, seed));
    p.limb([[c[0] - y * o - x, c[1] + x * o - y, Math.min(2.4, c[2] * 0.4)], [c[0] - y * o + x * len, c[1] + x * o + y * len, 0.5]], "reed", i % 2);
  }
  p.ink(); L.stamp(p);
}
function piece(L, c, s, seed, a, b) {
  if (c.length < 4) return;
  L.stamp(strand(c, s.ramp, s.dim || 0, seed, s.plain));
  if (a) torn(L, c[0], c[3], seed);
  if (b) torn(L, c[c.length - 1], c[c.length - 4], seed + 1);
}
function fallen(list, hits) {
  var L = new Part();
  list.forEach(function (s, i) {
    if (hits < (s.from || 0)) return;
    var c = curve(s.p, s.r, i * 3 + 1);
    if (s.cut === undefined || hits < s.cut) {
      if (s.forks) forks(L, c, s.ramp, 1, i, s.forks);
      piece(L, c, s, i + 1, s.a, s.b);
      if (s.n) leaves(L, c, true, i, s.n);
    } else {
      if (!s.lost) piece(L, c.slice(0, Math.max(0, Math.floor(c.length * (s.at - s.gap / 2)))), s, i + 1, s.a, true);
      piece(L, c.slice(Math.floor(c.length * (s.at + s.gap / 2))), s, i + 1, true, s.b);
    }
  });
  for (var y = 0; y < H; y++) if (y > OY + 3 || y < OY - 100) for (var x = 0; x < W; x++) L.r[y * W + x] = undefined; // the ground and the wood above
  L.out = L.out.filter(function (o) { var y = Math.floor(o[0] / W) - OY; return y <= 3 && y >= -100; });
  return L;
}
function lump(p, r) { return function () { var L = new Part(); piece(L, curve(p, r, 4), { ramp: "grey", plain: true }, r[1], true, true); return L; }; }
function twig(p, ramp, n) { return function () { var L = new Part(), c = curve(p, [2.2, 3, 1.2], 2); forks(L, c, ramp, 1, n, 1); piece(L, c, { ramp: ramp }, n, true, false); return L; }; }
function bark(w, h) { return function () { // a slab: rough on one side, pale at its edge
  var p = new Part(); for (var x = -w; x <= w; x++) for (var y = -h; y <= h; y++) if (Math.abs(y) <= h - Math.abs(x) * 0.25 + hash(x >> 1, 3) * 1.2) p.set(x, y, y > h - 2 ? "reed" : "grey", y > h - 2 ? 3 : 2 + (hash(x >> 2, y) > 0.55 ? 1 : 0));
  return p.ink();
}; }
draw([
  function () { return fallen(TRUNK, 0); }, function () { return fallen(TRUNK, 1); }, function () { return fallen(TRUNK, 2); }, function () { return fallen(LEFT, 2); },
  lump([[-22,6],[0,0],[22,-8]], [18,21,20]), lump([[-14,-4],[0,0],[16,2]], [16,17,14]), lump([[-10,2],[0,0],[12,-2]], [10,11,10]),
  bark(13, 5), bark(8, 4), twig([[-22,4],[-6,-4],[22,2]], "bark", 1), twig([[-15,-3],[0,2],[15,-2]], "grey", 2),
  function () { var p = new Part(); p.limb([[-6, 1, 1.8], [6, -1, 0.6]], "reed", 0); return p.ink(); },
  function () { var p = new Part(); p.leaf(-5, 0, 0.1, 10, 2.4, "rust", 0); return p.ink(true); }
], function (f) { return { wood: f() }; });

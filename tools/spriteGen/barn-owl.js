// The barn owl (Tyto alba): on the wing, standing and listening with her head on one side, and coming down feet first. The origin is the
// ground under her feet.
R.gold = ["#3a2224", "#7a4a2c", "#b67a38", "#dca452", "#f4cc82", "#ffeab8"];
R.ash = ["#2a2634", "#4a4656", "#747082", "#a09cac", "#ccc8d2", "#f0eef2"];
R.white = ["#6a5a64", "#a8968e", "#d8c8b4", "#f2e8d6", "#fdf8ee", "#ffffff"];
var WING = smooth([[0, -6, 1], [22, -30], [58, -40], [96, -42], [128, -26, 1], [116, -16, 1], [126, -8, 1], [110, -2, 1], [116, 10, 1], [98, 12, 1], [98, 26, 1], [80, 24], [56, 34], [30, 36], [4, 22, 1]]), FEATHERS = {};
function feather(x, y) {
  var id = Math.round(x) + "," + Math.round(y); if (FEATHERS[id]) return FEATHERS[id];
  var r = hyp(x, y), e = rim(WING, x, y), back = y + 14 - x * 0.05, quill = Math.atan2(y + 60, x - 20), k; // the long feathers fan out behind the arm
  if (e < 2) k = ["gold", 1];
  else if (back > 0) { var bar = ((r * 0.9 + y * 0.35) % 19) < 4, seam = Math.abs((quill * 11 + 20) % 1 - 0.5) < 0.09; k = seam ? ["gold", 1] : bar ? ["ash", 2] : ["gold", e < 6 ? 5 : back > 16 ? 4 : 3]; }
  else { var row = Math.floor(y / 4), h = hash(Math.floor(x / 6 + (row % 2) * 0.5), row); k = back > -3 ? ["gold", 1] : h > 0.74 ? ["ash", 3] : h > 0.68 ? ["white", 4] : ["gold", h > 0.25 ? 3 : 2]; }
  return FEATHERS[id] = k;
}
function heart(x, y) { return Math.min(hyp(x + 7.5, y + 3) - 12, hyp(x - 7.5, y + 3) - 12, Math.max(Math.abs(x) * 0.8 + y * 0.6 - 11.8, -y - 3)); }
function face(L, x, y, a, o) { // a white heart that gathers sound
  var q = turned(a, 0, 0, x, y), i; q.body(0, -3, 23, 21, 0, "gold", 0, function (u, v, k) { return hash(Math.round(u * 9), Math.round(v * 8)) > 0.8 ? ["ash", 3] : k + 1; }); q.ink(); L.head.stamp(q);
  q = turned(a, 0, 0, x, y); q.keep = true;
  for (var Y = -20; Y <= 22; Y += 0.5) for (var X = -23; X <= 23; X += 0.5) { var d = heart(X * 0.95, Y * 0.95); if (d < 0) q.dot(X, Y, d > -1.8 ? "gold" : "white", d > -1.8 ? 1 : d > -4 ? 3 : Math.abs(X) < 2 && Y < 6 ? 2 : 4); }
  [-1, 1].forEach(function (s) { if (o.shut) q.line([[s * 4, 1], [s * 8, 3], [s * 12, 0]], "ink", 0); else { q.body(s * 8, 0, 4.2, 5, s * 0.5, "ink", 0, function () { return 0; }); q.body(s * 8 - 1.5, -2, 1.3, 1.3, 0, "white", 0, function () { return 5; }); } });
  q.limb([[0, 4, 1.6], [0, 10, 2], [0, 14, 0.8]], "cream", 0); q.line([[-2, 8], [-1, 13]], "gold", 1); L.face.stamp(q);
}
function foot(L, h, f, open) { var q = new Part(), k = [(h[0] + f[0]) / 2 + 3, (h[1] + f[1]) / 2]; q.limb([[h[0], h[1], 6], [k[0], k[1], 4], [f[0], f[1], 2.4]], "white", 0, true); (open === "tuck" ? [1.7, 2.2, 2.7] : open ? [-0.5, 0.2, 0.9, 2.6] : [0.1, 0.35, 0.2, PI - 0.2]).forEach(function (a) { var t = [f[0] + Math.cos(a) * 11, f[1] + Math.sin(a) * 11]; q.limb([[f[0], f[1], 2], [t[0], t[1], 1.4]], "bark", 0, true); q.limb([[t[0], t[1], 1.3], [t[0] + Math.cos(a + 0.7) * 5, t[1] + Math.sin(a + 0.7) * 5, 0.6]], "ink", 0, true); }); q.ink(); L.legs.stamp(q); }
function breast(L, x, y, a, rx, ry) { var q = turned(a, 0, 0, x, y), i; q.body(0, 0, rx, ry, 0, "white", 0, function (u, v, k) { return u < -0.62 ? ["gold", clamp(k + 1, 1, 4)] : k + 1; }); tufts(q, 0, ry * 0.45, rx * 0.8, ry * 0.5, 30, 150, 8, 6, "white", -1, 2);
  for (i = 0; i < 13; i++) { var u = hash(i, 1) * 1.3 - 0.6, v = hash(i, 2) * 1.5 - 0.7; q.dot(u * rx, v * ry, "gold", 1); q.dot(u * rx, v * ry + 1, "gold", 1); } q.keep = true; q.ink(); L.body.stamp(q); }
function tail(L, x, y, a, fan) { for (var i = -2; i <= 2; i++) { var q = turned(a + i * fan, 0, 0, x, y); q.tube([[0, 0, 4], [0, 18, 6], [0, 36, 5]], "gold", function (t, v, k, s) { return s % 12 < 3 ? ["ash", 2] : k + 1; }); q.ink(); L.tail.stamp(q); } }
function wing(P, side, a, sx, sy, x, y, dim) { var q = new Part(); sheet(q, WING, put(side, a, sx, sy, x, y), feather, dim); P.stamp(q); }
function pose(o) {
  var L = {}, w; LAYERS.forEach(function (n) { L[n] = new Part(); });
  if (o.what === "fly") { w = o.a; tail(L, -14, -66 + o.y, 0.5, 0.16); wing(L.wingFar, 1, w, o.s, 1, 12, -92 + o.y, 1); wing(L.wingNear, -1, w, o.s, 1, -12, -92 + o.y, 0); foot(L, [-4, -64 + o.y], [-13, -50 + o.y], "tuck"); foot(L, [8, -64 + o.y], [0, -47 + o.y], "tuck"); breast(L, 0, -82 + o.y, 0.35, 19, 27); face(L, 10, -108 + o.y * 0.5, 0.05, o); }
  else if (o.what === "listen") { tail(L, -10, -34, 0.28, 0.05); foot(L, [-6, -28], [-7, -2]); foot(L, [8, -28], [9, -2]); breast(L, 0, -54, 0, 21, 33); wing(L.wingNear, -1, 1.86, 0.66, 0.44, -20, -78, 0); wing(L.wingFar, 1, 1.86, 0.66, 0.4, 20, -78, 1); face(L, o.lean * 14, -96 + Math.abs(o.lean) * 3, o.lean, o); }
  else { tail(L, -18, -58 + o.y, 0.9, 0.2); wing(L.wingFar, 1, -0.75 - o.k * 0.2, 0.9, 0.9, 8, -86 + o.y, 1); wing(L.wingNear, -1, -0.55 - o.k * 0.3, 1, 0.95, -14, -84 + o.y, 0); breast(L, -4, -72 + o.y, -0.45, 19, 27); foot(L, [2, -56 + o.y], [24 + 16 * o.k, -34 + o.y], true); foot(L, [10, -60 + o.y], [36 + 16 * o.k, -44 + o.y], true); face(L, 8, -98 + o.y, 0.25, o); }
  return L;
}
var frames = [];
[-0.5, -0.2, 0.2, 0.5, 0.25, -0.2].forEach(function (a, i) { frames.push({ what: "fly", a: a, s: [0.92, 1, 1, 0.92, 0.8, 0.84][i], y: [3, 0, -4, -5, -1, 3][i] }); });
[0, 0.35, 0.6, 0.6, 0.1, -0.4].forEach(function (l, i) { frames.push({ what: "listen", lean: l, shut: i === 2 || i === 3 }); });
[0, 0.6, 1].forEach(function (k, i) { frames.push({ what: "strike", k: k, y: [-10, 0, 14][i] }); });
draw(frames, pose);

// The same obstacles, box for box, out of what grows past the great tree: red twigs tied up in silk, grass and peat, and
// cattail stems with the wasps' grey paper. After obstacles.js, whose ties, flower, cap and leaf these are. K: a KIT
var K;
function rods(p, x0, x1, y0, h, r, seed) { // a bundle lying from x0 to x1: rods of thickness r, the lowest in the shade
  var n = Math.round(h / r), j, x, y; r = h / n;
  for (j = 0; j < n; j++) { var a = x0 + hash(j, seed) * 5, b = x1 - hash(j, seed + 1) * 5, wood = hash(j, seed + 2) > 0.75 ? "reed" : K.wood;
    for (x = Math.round(a); x <= b; x++) { var yy = y0 + j * r + (j && j < n - 1 ? Math.sin(x * 0.05 + j * 2) * 0.9 : 0), node = K.wood !== "wine" && (x + j * 17 + seed * 9) % 37 < 1.5;
      for (y = 0; y < r + 0.6; y++) { var v = y / r; p.set(x, yy + y, wood, (v < 0.28 ? 4 : v < 0.62 ? 3 : 1) - (j > n * 0.6 ? 1 : 0) - (node ? 2 : 0)); } }
    p.body(a + 1, y0 + (j + 0.5) * r, r * 0.42, r * 0.5, 0, "reed", 0, function (u, v) { return u * u + v * v < 0.18 ? 1 : 4; }); }
}
function tie(m, x, y0, y1, n) { for (var k = 0; k < (n || 3); k++) m.limb([[x + k * 2.6 - 3, y0, 1.3], [x + k * 2.6 - 1.5, (y0 + y1) / 2, 1.5], [x + k * 2.6 - 3, y1, 1.3]], K.bind, k === 2 ? 2 : 1); }
function crest(p, x0, x1, seed) { for (var x = x0; x <= x1; x++) { p.set(x, 0, K.top, hash(x >> 1, seed) > 0.55 ? 5 : 4); p.set(x, 1, K.top, hash(x, seed + 2) > 0.5 ? 4 : 3); } } // pale and flat: a floor
function fringe(L, y, x0, x1, len, seed) { var g = L.back = L.back || new Part(); for (var x = x0; x <= x1; x += 5) { if (K.green === "vine") g.leaf(x, y, PI / 2 + (hash(x, seed) - 0.5) * 1.4, len * (0.6 + 0.6 * hash(x, seed + 1)), 2.2, K.green, x & 1); else g.limb([[x, y, 1.6], [x + (hash(x, seed) - 0.5) * 6, y + len * 0.5, 1.3], [x + (hash(x, seed) - 0.5) * 12, y + len * (0.6 + 0.6 * hash(x, seed + 1)), 0.6]], K.green, 1); } }
function lay(w, h, seed, ties) { return function (L) {
  var b = L.wood = new Part(), m = L.moss = new Part(), x = w / 2; fringe(L, h - 3, -x + 8, x - 10, 9, seed);
  rods(b, -x + 1, x - 2, 1, h + (h > 25 ? 2 : 0), h > 40 ? 8 : 5.6, seed); crest(b, -x + 4, x - 5, seed); b.ink(true); flat(b);
  ties.forEach(function (t) { tie(m, t, 2, h - 1, 3); }); m.ink(true); flat(m); L.back.ink(true);
}; }
function standing(h) { return function (L) { // one cell wide, h tall
  var b = L.wood = new Part(), m = L.moss = new Part(), x, y, i, turf = K.green === "grass"; fringe(L, h - 8, -17, 17, 14, h);
  if (turf) { // a pillar of peat with the turf still on it
    for (y = 0; y < h + 5; y++) for (x = -16; x < 16; x++) { var r = 15.5 - Math.sin(clamp(y / h, 0, 1) * PI) * (h > 40 ? 2.4 : 1) + Math.sin(y * 0.4) * 0.5; if (Math.abs(x + 0.5) > r) continue;
      var n = Math.sin(y * 0.55 + Math.sin(x * 0.3 + y * 0.05) * 1.7); b.set(x, y, "velvet", clamp((x < -9 ? 3 : x < 4 ? 2 : 1) + (n > 0.75 ? 1 : n < -0.8 ? -1 : 0), 0, 3)); }
    for (i = 0; i < 4 * h / 32; i++) b.limb([[-12 + hash(i, 2) * 22, 8 + i * 8, 1.4], [-12 + hash(i, 3) * 22, 18 + i * 8, 0.8]], "root", 1);
    b.ink(true); for (x = -17; x <= 17; x++) for (y = 0; y < 5 + hash(x >> 1, h) * 6; y++) m.set(x, y, "grass", y < 1 ? 5 : y < 3 ? 4 : y < 5 ? 3 : 2); m.ink(true); flat(m);
  } else { // stems on end, cut level
    for (i = 0; i < 5; i++) { var c = -12.6 + i * 6.3, w = i % 2 ? K.wood : i === 2 ? "reed" : K.wood; for (y = 1; y < h + 6; y++) for (x = -3; x <= 3; x++) { var u = (x + 3) / 6; b.set(c + x, y, w, (u < 0.15 ? 2 : u < 0.45 ? 4 : u < 0.75 ? 2 : 1) - (i > 3 ? 1 : 0) - ((y + i * 13) % 41 < 1.5 ? 1 : 0)); } }
    for (i = 0; i < 5; i++) b.body(-12.6 + i * 6.3, 2.4, 3.3, 2.2, 0, "reed", 0, function (u, v) { return u * u + v * v < 0.2 ? 1 : 4; }); crest(b, -15, 14, h); b.ink(true); flat(b);
    for (y = 14; y < h; y += 28) for (i = 0; i < 3; i++) m.limb([[-16, y + i * 2.6 - 1, 1.3], [0, y + i * 2.6 + 1, 1.5], [16, y + i * 2.6 - 1, 1.3]], K.bind, i === 2 ? 2 : 1); m.ink(true);
  } L.back.ink(true);
}; }
function weight(L) { // heavy and blunt: a bale of silk, a clod of peat, a lump of paper
  var b = L.wood = new Part(), m = L.moss = new Part(), x, y, i, kind = K.green; if (kind !== "vine") fringe(L, 54, -24, 24, kind === "grass" ? 18 : 10, 9);
  for (y = 0; y < 64; y++) for (x = -32; x < 32; x++) { var r = y < 7 ? 27 + y * 0.65 : y > 44 ? 31.5 - Math.pow((y - 44) / 19, 2) * 12 : 31.5, u = (x + 0.5) / r; if (Math.abs(u) > 1) continue;
    var k = light(u * 0.9, (y - 34) / 38), s; if (y > 52) k = Math.max(0, k - 1);
    if (kind === "vine") { s = Math.sin((y + u * u * 9) * 0.9 + Math.sin(x * 0.12) * 2) + Math.sin((y - x * 0.8) * 0.55); b.set(x, y, Math.abs(s) > 1.45 ? K.wood : "pale", clamp(k + (s > 0.5 ? 0 : s < -0.6 ? -1 : 0), 0, 4)); }
    else if (kind === "grass") { s = Math.sin(y * 0.5 + Math.sin(x * 0.16) * 2); b.set(x, y, "velvet", clamp(k - (s > 0.7 ? 1 : 0), 0, 3)); }
    else { s = Math.sqrt(Math.pow(((x + 40) % 20) - 10, 2) + Math.pow(y % 15 + 4, 2)); b.set(x, y, Math.sin(s * 0.8 + (y / 15 | 0)) > 0.75 ? "root" : "paper", clamp(k + (Math.sin(s * 1.35) > 0.3 ? 0 : -1), 0, 4)); } }
  if (kind === "grass") { for (i = 0; i < 6; i++) b.limb([[-22 + i * 9, 12, 1.8], [-24 + i * 9 + hash(i, 2) * 8, 34, 1.3], [-22 + i * 9, 50 + hash(i, 1) * 8, 0.7]], "root", i % 2); [[-14, 30, 5], [12, 41, 6], [18, 22, 4]].forEach(function (q) { b.body(q[0], q[1], q[2], q[2] * 0.8, 0, "grey", 0); }); }
  crest(b, -27, 26, 9); b.ink(true); flat(b);
  if (kind === "grass") { for (x = -30; x <= 30; x++) for (y = 0; y < 5 + hash(x >> 1, 7) * 7; y++) if (Math.abs(x) < 27 + y * 0.6) m.set(x, y, "grass", y < 1 ? 5 : y < 3 ? 4 : y < 6 ? 3 : 2); }
  else [-12, 12].forEach(function (d) { m.limb([[d, 0, 1.6], [d * 1.4, 14, 1.6], [d * 2.1, 30, 1.6]], K.bind, 1); }); m.ink(true); flat(m);
}
function hungW(L) { lay(96, 22, 4, [-34, 34])(L); [-34, 34].forEach(function (x) { tie(L.moss, x, -5, 4, 3); }); }
function ramW(L) { lay(96, 32, 11, [-34, -4, 30])(L); [-1, 1].forEach(function (d) { for (var y = 1; y < 32; y++) { var in_ = Math.round(Math.pow((y - 15.5) / 15.5, 2) * 5); for (var x = 0; x < 9 - in_; x++) L.wood.set(d * (47 - in_ - x), y, "reed", x === 0 ? 2 : (x + (y >> 2)) % 3 === 0 ? 2 : y < 12 ? 4 : 3); } }); }
function wheelW(n) { return function (L) { // round things on a pole, turning: balls of twig, rolls of hay, hollow stems
  var b = L.wood = new Part(), m = L.moss = new Part(), t = L.back = new Part(), i; t.limb([[-62, 11, 2.4], [62, 11, 2.4]], K.wood, 2); t.ink(true);
  for (i = 0; i < 6; i++) (function (a, p) { p.body(-53 + i * 21.2, 11, 11, 11, 0, K.green === "vine" ? K.wood : "reed", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v), q = Math.atan2(v, u) - a;
      if (K.green === "vine") return clamp(k + (Math.sin((u * Math.cos(a) + v * Math.sin(a)) * 13) > 0.55 ? 1 : Math.sin((v * Math.cos(a) - u * Math.sin(a)) * 11) > 0.6 ? -1 : 0), 0, 5);
      if (K.green === "grass") return ["straws", d > 0.88 ? (v < 0 ? 4 : 1) : Math.sin(d * 17 - q) > 0.2 ? 3 : v < 0 ? 4 : 2];
      return d > 0.8 ? [K.wood, v < -0.2 ? 4 : v < 0.5 ? 2 : 1] : d < 0.34 ? [K.wood, 0] : Math.sin(q * 6) > 0.85 ? 2 : v < 0 ? 4 : 3; }); p.ink(true); b.stamp(p); })((n / 4 + (i % 2) * 0.5) * PI / 2, new Part());
  [-60, 60].forEach(function (x) { m.limb([[x, -5, 1.6], [x + 1, 11, 1.8], [x, 25, 1.4]], K.bind, 1); }); m.ink(true);
}; }
function hubW(L) { hub(L, K.wood, K.green); L.moss = new Part(); for (var i = 0; i < 3; i++) L.moss.limb([[-14, -5 + i * 5, 1.4], [0, -2 + i * 5, 1.5], [14, -6 + i * 5, 1.4]], K.bind, i > 1 ? 2 : 1); L.moss.ink(true); }
function pad(k) { return function (L) { bigleaf(L, k, K.green); if (K.green === "rush" && k < 2) { L.moss.body(0, 11, 25, 3, 0, "wine", 0, function (u, v) { return v < 0 ? null : 2; }); L.moss.ink(true); } }; } // a lily pad is red below
function bloom(k) { return function (L) { L.petal = K.petal; flower(L, k); }; }
function throwing(k) { return function (L) { cap(L, k); }; } // the same red in every level: whoever knows it from the Hollow knows what it does
KIT[0].petal = "lilac"; KIT[1].petal = "gold"; KIT[2].petal = "pale";
// for each kit in this order: libs/obstacle.lua counts on it
var ALL = [lay(96, 32, 1, [-26, 22]), lay(128, 64, 2, [-40, 0, 38]), standing(32), standing(64), standing(96), hungW, weight, lay(96, 22, 7, [-30, 28]), pad(0), pad(1), pad(2), pad(3), ramW, wheelW(0), wheelW(1), wheelW(2), wheelW(3), hubW,
  lay(64, 22, 13, [0]), bloom(0), bloom(1), bloom(2), throwing(0), throwing(1), throwing(2)], frames = [];
KIT.forEach(function (kit) { ALL.forEach(function (f) { frames.push([f, kit]); }); });
draw(frames, function (f) { var L = {}, out = {}; K = f[1]; f[0](L); LAYERS.forEach(function (l) { out[l] = L[l]; }); return out; });

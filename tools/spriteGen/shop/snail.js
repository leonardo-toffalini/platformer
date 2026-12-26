// The shopkeeper, finished: an old green snail with a big brown shell and a long beard of moss, and the bell tent it sells from. Drawn at the game's own scale (the frog is about 45 high).
// It faces right, its foot on the origin.
R.warm = ["#3c2434", "#74505a", "#ac8478", "#d8b49c", "#f4dcbc", "#fff4dc"];
R.slate = ["#1c2038", "#3c4860", "#647890", "#94a8b4", "#c8d8d4", "#f0fcf0"];
R.ochre = ["#38202c", "#70483c", "#a87850", "#d4a86c", "#f0d498", "#fff4cc"];
R.plum = ["#24182c", "#50384c", "#846470", "#b49490", "#dcc4b0", "#fcecd4"];
R.olive = ["#1c2428", "#404c3c", "#6c7850", "#a0a46c", "#d0cc94", "#f4f0c4"];
R.rose = ["#40202c", "#844844", "#c07c5c", "#e4b080", "#f8dcac", "#fff8e0"];
R.band = ["#3c1828", "#702c2c", "#a84c30", "#d47c40", "#f0ac64", "#ffdc9c"];
R.horn = ["#281824", "#543430", "#885840", "#b88454", "#deb47c", "#f8e0b0"];
R.honey = ["#5c2018", "#a44c14", "#dc841c", "#f8b838", "#ffe078", "#fff8cc"];
R.wine = ["#28142c", "#582c44", "#8c4c54", "#bc7c64", "#e4b088", "#fce0b8"];
R.stone = ["#24242c", "#4c4c4c", "#7c7864", "#aca484", "#d4ccac", "#f4f0d8"];
R.moss = ["#10282c", "#1c4c38", "#38783c", "#60a440", "#98cc50", "#d8f08c"];
R.leaf = ["#122c30", "#1e5838", "#3c8c3c", "#6cbc40", "#ace860", "#ecffa8"];
R.dry = ["#3c1424", "#7c2c28", "#b8502c", "#e48438", "#ffbc60", "#ffeeb0"];
R.wood = ["#241420", "#4c2c28", "#7c4c34", "#a87448", "#d0a068", "#f0d098"];
R.straw = ["#3c2828", "#74502c", "#a87c3c", "#d4ac58", "#f0d488", "#fff4c4"];
R.glow = ["#5c1c1c", "#94381c", "#d0681c", "#f49c30", "#ffcc5c", "#fff0a8"];
R.eye = ["#40242c", "#8c6440", "#c89c54", "#ecc878", "#fce4a4", "#fff4c8"];
R.violet = ["#1c1440", "#44307c", "#7450b0", "#a484dc", "#d8c0ff", "#ffffff"];
R.teal = ["#101c40", "#1c4c78", "#1c8ca0", "#40ccb0", "#a4f8c8", "#ffffff"];
R.red = ["#3c1024", "#841c2c", "#c83830", "#ec6c44", "#fca870", "#ffe4b8"];
function P() { var p = new Part(); p.keep = true; return p; }
function run(pts, n) { // points [x, y, r] along a smooth curve through these
  var o = [], last = pts.length - 1; n = n || 9;
  for (var i = 0; i < last; i++) for (var j = 0; j < n; j++) { var u = j / n, a = pts[Math.max(0, i - 1)], c = pts[i], d = pts[i + 1], e = pts[Math.min(last, i + 2)]; o.push([0, 1, 2].map(function (m) { return 0.5 * (2 * c[m] + (d[m] - a[m]) * u + (2 * a[m] - 5 * c[m] + 4 * d[m] - e[m]) * u * u + (3 * c[m] - a[m] - 3 * d[m] + e[m]) * u * u * u); })); }
  o.push(pts[last]); return o;
}
// flesh: one soft shape round all these circles
function flesh(p, C, ramp, k) {
  k = k || 5;
  function sdf(x, y) { var s = 0, m = 1e9, i, d; for (i = 0; i < C.length; i++) { d = Math.sqrt((x - C[i][0]) * (x - C[i][0]) + (y - C[i][1]) * (y - C[i][1])) - C[i][2]; if (d < m) m = d; } for (i = 0; i < C.length; i++) { d = Math.sqrt((x - C[i][0]) * (x - C[i][0]) + (y - C[i][1]) * (y - C[i][1])) - C[i][2]; if (d < m + 45) s += Math.exp(-(d - m) / k); } return m - (Math.log(s) - 1.1) * k * 0.35; }
  p.shape(sdf, 26, C, 34, ramp, function (x, y, s) {
    if (y > 0) return null; // the ground
    var gx = Math.floor((x + Math.floor(y / 3) % 2 * 2 + 800) / 5), gy = Math.floor(y / 3), h = hash(gx, gy); // old, pebbled skin
    var inx = ((Math.round(x) + Math.floor(y / 3) % 2 * 2 + 800) % 5 + 5) % 5, iny = ((Math.round(y) % 3) + 3) % 3;
    if (h > 0.93 && inx < 2 && iny < 2) return Math.min(4, s + 1);
    if (h > 0.93 && inx > 0 && inx < 3 && iny === 2 && s > 1) return s - 1;
    return s;
  });
}
// an eye on its stalk through pts. look: where its pupil goes [x, y], each -1..1. lid: how far shut, 0..1, tilt: the slope of the lid
function eye(pts, ramp, look, lid, tilt, size) {
  var s = P(), b = P(), q = pts[pts.length - 1], r = size || 9.5;
  s.limb(run(pts.map(function (v, i) { return [v[0], v[1], v[2] || 5.4 - i * 0.75]; }), 7), ramp); s.ink();
  b.body(q[0], q[1], r, r, 0, "eye", 0, function (u, v, k) {
    var e = v - (-1 + 2 * lid) - tilt * u;
    if (e < 0) return [ramp, e > -0.16 ? 4 : e > -0.42 && e < -0.3 ? 1 : clamp(k + 1, 2, 4)]; // a heavy lid, with a fold in it
    if (e < 0.16) return ["ink", 0];
    if (v > 0.78) return [ramp, 2];
    var du = u - look[0] * 0.42, dv = v - look[1] * 0.42; if (du * du + dv * dv * 0.8 < 0.15) return ["ink", 0];
    if (du * du + dv * dv * 0.8 < 0.24) return ["eye", 1];
    return clamp(k + 1, 2, 4); });
  b.ink(); return [s, b];
}
// wrinkles, a mouth: thin strokes on the skin, under no outline
function strokes(ramp, step, list) { var p = P(); list.forEach(function (l) { p.line(run(l.map(function (q) { return [q[0], q[1], 0]; }), 6), ramp, step); }); return p; }
// a coiled shell. It winds out clockwise and ends at the angle end; g: how much wider each turn is
var SH = { a: 0, x: 0, y: 0, px: -30, py: -56 };
function on(q) { var c = Math.cos(SH.a), n = Math.sin(SH.a), X = q[0] - SH.px, Y = q[1] - SH.py, o = q.slice(); o[0] = SH.px + X * c - Y * n + SH.x; o[1] = SH.py + X * n + Y * c + SH.y; return o; }
function off(x, y) { var c = Math.cos(SH.a), n = Math.sin(SH.a), X = x - SH.x - SH.px, Y = y - SH.y - SH.py; return [SH.px + X * c + Y * n, SH.py - X * n + Y * c]; }
function coil(cx, cy, rx, ry, g, end, ramp, mark) {
  var p = P(), m = Math.max(rx, ry) + 8;
  for (var y = Math.floor(cy - m); y <= cy + m; y++) for (var x = Math.floor(cx - m); x <= cx + m; x++) {
    var o = off(x, y), u = (o[0] - cx) / rx, v = (o[1] - cy) / ry, r = Math.sqrt(u * u + v * v) + 1e-6, a = Math.atan2(v, u), t = (a - end) / (2 * PI); t -= Math.ceil(t); // -1..0
    var w = Math.log(r) / Math.log(g) - t; if (w > 0) continue;
    var turn = Math.floor(w), f = w - turn, n = Math.pow(f * 2 - 1, 1), c = Math.cos(a), s = Math.sin(a), wide = r * (1 - 1 / g) * rx;
    var nx = c * n * 0.72 + u * 0.32, ny = s * n * 0.72 + v * 0.38, l = Math.sqrt(nx * nx + ny * ny); if (l > 0.98) { nx *= 0.98 / l; ny *= 0.98 / l; }
    var k = light(nx, ny), along = t + turn, line = (along * 34 / (1 + Math.max(0, -1 - turn) * 0.6) + (f - 0.5) * (f - 0.5) * 2.4); // growth lines, bent back
    var q = ((line % 1) + 1) % 1, h = hash(Math.floor(line), 3);
    if (turn > -4 && q < 0.2 && h > 0.3) k -= 1; else if (q > 0.5 && h > 0.72) k += 1;
    if (f < 1.7 / Math.max(3, wide) && turn > -5) k = 0; else if (f < 4 / Math.max(3, wide)) k = Math.min(k, 1);
    k = clamp(k, 0, 4); var z = mark ? mark(f, along, k, turn) : k; if (z === null) continue;
    if (typeof z === "number") p.set(x, y, ramp, z); else p.set(x, y, z[0], z[1]);
  }
  return p.ink();
}
function leafAt(p, x, y, a, len, w, ramp, dim) {
  var c = Math.cos(a), s = Math.sin(a), m = len + w;
  for (var yy = Math.floor(y - m); yy <= y + m; yy++) for (var xx = Math.floor(x - m); xx <= x + m; xx++) {
    var t = ((xx - x) * c + (yy - y) * s) / len, v = -(xx - x) * s + (yy - y) * c; if (t < 0 || t > 1) continue;
    var r = w * Math.pow(Math.sin(PI * Math.pow(t, 0.75)), 0.8) + 0.3; if (Math.abs(v) > r) continue;
    p.set(xx, yy, ramp, Math.abs(v) < 0.6 ? 1 : Math.abs(((t * 6 - Math.abs(v) / w) % 1 + 1) % 1) < 0.16 ? 2 : (v * (c < 0 ? -1 : 1) < 0 ? 4 : 3) - (dim || 0)); }
}
function whisker(ramp, list) { var p = P(); list.forEach(function (q) { p.limb(run([[q[0], q[1], 2.6], [q[2], q[3], 2.1], [q[4], q[5], 1.6]], 5), ramp); }); return p.ink(); }



R.green = ["#1a2826", "#3a5236", "#64804a", "#98ac64", "#c8cc8c", "#f0f0c0"];
R.brown = ["#2a161c", "#583226", "#8a5232", "#b87c46", "#dcac6c", "#f6dca4"];
R.nut = ["#22141c", "#482a28", "#724634", "#9c6c48", "#c49868", "#ecd09c"];
R.rust = ["#30141c", "#6a2e24", "#a05030", "#cc7c40", "#ecac68", "#ffe0a0"];
R.bell = ["#241c4c", "#4c4498", "#7070d0", "#9ca0f0", "#c8d0ff", "#f0f4ff"];
R.cloth = ["#3c2430", "#7c5448", "#b48c68", "#dcbc8c", "#f4e0b4", "#fff8dc"];
function map2(x, y, f, k) { return function (a) { return a.map(function (p) { return [x + f * p[0] * k, y + p[1] * k]; }); }; }
// the head, with its double chin; k: how large
function skull(x, y, k) { return [[x, y, 22 * k], [x + 10 * k, y + 2 * k, 20 * k], [x + 21 * k, y + 8 * k, 15.5 * k], [x + 26 * k, y + 10 * k, 12 * k], [x + 4 * k, y + 15 * k, 17 * k]]; }
function face(x, y, k) { var q = map2(x, y, 1, k), m = [[36, 12], [29, 17], [20, 16], [13, 12]], up = m.slice(0, 4).map(function (a) { return [a[0], a[1] + 1]; }), lo = m.slice(0, 4).map(function (a) { return [a[0], a[1] + 3]; });
  return [strokes("green", 4, [q(lo)]), strokes("ink", 0, [q(m), q(up)]), strokes("green", 1, [q([[1, 3], [5, 1], [9, 2]]), q([[-3, 6], [-4, 12], [0, 18]]), q([[-9, -9], [-3, -12], [4, -11]])]), whisker("green", [[x + 35 * k, y + 4 * k, x + 43 * k, y + 5 * k, x + 47 * k, y + 14 * k], [x + 27 * k, y + 6 * k, x + 33 * k, y + 10 * k, x + 34 * k, y + 20 * k]])]; }
// a shell as numbers, a place on its edge, and moss that lies on it
function spot(S, a, out) { var q = Math.pow(S.g, (a - S.end) / (2 * PI)); return on([S.x + Math.cos(a) * (S.rx * q + (out || 0)), S.y + Math.sin(a) * (S.ry * q + (out || 0))]); }
function shellOf(S) { return snailshell(S.x, S.y, S.rx, S.ry, S.g, S.end, S.ramp); }
// the moss is one rug: it goes with the middle of the shell's top in whole pixels, so its grain never changes. Only its strands swing
function laid(S, a, out) { var m = SH, q0 = spot(S, -1.9, -4), q; SH = { a: 0, x: 0, y: 0, px: m.px, py: m.py }; var c = spot(S, -1.9, -4); q = spot(S, a, out); SH = m; return [q[0] + Math.round(q0[0] - c[0]), q[1] + Math.round(q0[1] - c[1])]; }
function coat(S, a0, a1, deep) { var p = P(), n = Math.round((a1 - a0) * S.rx / 5.5), i, q, e; for (i = 0; i <= n; i++) { e = Math.sin(PI * i / n); var w = 3.5 + deep * e * (0.7 + 0.5 * hash(i, 1)); q = laid(S, a0 + (a1 - a0) * i / n, -w * 0.45); p.body(q[0], q[1], 5.5 + e * 2.5, w, 0, "moss", 0, function (u, v, k) { return clamp(k + (hash(Math.round(u * 6) + i * 7, Math.round(v * 5)) > 0.62 ? 1 : 0), 1, 4); }); }
  for (i = 1; i < n; i += 2) { e = Math.sin(PI * i / n); q = laid(S, a0 + (a1 - a0) * i / n, -deep * e * 0.9 - 2); p.limb([[q[0], q[1], 2.2], [q[0] + 1 + 1.3 * Math.sin((S.w || 0) * 2 - 2.6 - i * 0.35), q[1] + 5 + hash(i, 9) * deep, 0.9]], "moss", hash(i, 2) > 0.5 ? 1 : 0); } return p.ink(); }
function snailshell(cx, cy, rx, ry, g, end, ramp) { return coil(cx, cy, rx, ry, g, end, ramp, function (f, t, k, turn) { return f > 0.6 && f < 0.74 && turn > -3 ? Math.max(0, k - 1) : k; }); }
// ---- the tents. Each stands with its middle on the origin, open to the front
function cut(p, fn) { for (var y = 0; y < H; y++) for (var x = 0; x < W; x++) if (fn(x - OX, y - OY)) p.r[y * W + x] = undefined; return p; }
function keep(p, fn) { p.out = p.out.filter(function (o) { return fn(o[0] % W - OX, Math.floor(o[0] / W) - OY); }); return cut(p, function (x, y) { return !fn(x, y); }); }


R.canvas = ["#2e1a1c", "#5e3a2a", "#8c5c3a", "#b4804e", "#d8a870", "#f4d8a4"];
R.pink = ["#40143c", "#843064", "#bc5088", "#e47ca8", "#fcb0c8", "#ffe4ec"];
R.lilac = ["#2a1c50", "#54489c", "#7c74cc", "#a8a0ec", "#d0ccff", "#f4f0ff"];
R.sepal = ["#122c30", "#235440", "#3f7c40", "#6aa84c", "#a0d068", "#e0f4a8"];
// hair of moss along a path of [x, y, half its width], in strands; it ends in a point
function hair(path, seed) { var p = P(), C = run(path, 44), n = C.length; C.forEach(function (c, i) { var a = C[Math.max(0, i - 1)], b = C[Math.min(n - 1, i + 1)], l = Math.sqrt((b[0] - a[0]) * (b[0] - a[0]) + (b[1] - a[1]) * (b[1] - a[1])) || 1, nx = -(b[1] - a[1]) / l, ny = (b[0] - a[0]) / l, w = Math.max(0.5, c[2]);
    for (var d = -w; d <= w; d += 0.5) { var k = Math.round(d), h = hash(k + seed, Math.floor((i + hash(k, seed) * 90) / 34)), e = d / w; if (Math.abs(e) > 0.86 && w > 2 && h > 0.55) continue; p.set(c[0] + nx * d, c[1] + ny * d, "moss", clamp(3 + (e > 0.6 ? -1 : 0) + (h > 0.66 ? 1 : h < 0.3 ? -1 : 0) - (hash(k, seed + 7) < 0.3 ? 1 : 0), 1, 4)); } }); return p.ink(); }
// ---- wet skin: hard, bright shines that follow the body, and slime that hangs and pools
R.wet = ["#1c4c44", "#3c8468", "#74b888", "#b4e4a8", "#e4fccc", "#ffffff"];
function shine(list) { var p = P(); list.forEach(function (l) { run(l.p, 16).forEach(function (c) { var w = c[2]; for (var a = -w; a <= w; a += 0.5) for (var b = -w; b <= w; b += 0.5) if (a * a + b * b <= w * w) p.set(c[0] + a, c[1] + b, "wet", l.k); }); }); return p; }
function onto(p, body) { for (var i = 0; i < W * H; i++) if (p.r[i] && (!body.r[i] || body.r[i] === "ink")) p.r[i] = undefined; return p; }
function drip(x, y, l, w) { var p = P(); p.limb(run([[x - 1, y - 2, w * 1.1], [x, y + l * 0.3, w * 0.5], [x, y + l * 0.7, w * 0.45], [x, y + l, w]]), "wet"); p.ink(); p.keep = true; p.set(x - 1, y + l - 1, "wet", 5); p.set(x - 1, y + l, "wet", 5); return p; }
function pool(x0, x1) { var p = P(); for (var x = x0; x <= x1; x++) { var t = (x - x0) / (x1 - x0), h = (3 + 1 * Math.sin(x / 9) + 0.6 * Math.sin(x / 4.1 + 1)) * Math.min(1, t * 9, (1 - t) * 12); for (var y = 0; y < h; y++) p.set(x, -y, "wet", y >= h - 1 ? 4 : hash(Math.floor(x / 9), y) > 0.7 ? 3 : y < 1 ? 1 : 2); } return p.ink(); }
// ---- a shell that has seen its days
function crack(p, pts, w) { pts = pts.map(on); var C = []; for (var i = 0; i < pts.length - 1; i++) { var a = pts[i], b = pts[i + 1], n = Math.ceil(Math.max(Math.abs(b[0] - a[0]), Math.abs(b[1] - a[1]))); for (var j = 0; j <= n; j++) { var x = a[0] + (b[0] - a[0]) * j / n, y = a[1] + (b[1] - a[1]) * j / n, t = (i + j / n) / (pts.length - 1), k = Math.max(1, Math.round(w * (1 - t * 0.75))); C.push([x, y, k]); } } C.forEach(function (c) { p.set(c[0], c[1] + c[2], "brown", 5); p.set(c[0] + 1, c[1] + c[2], "brown", 4); }); C.forEach(function (c) { for (var m = 0; m < c[2]; m++) { p.set(c[0], c[1] + m, "ink", 0); if (c[2] > 1) p.set(c[0] - 1, c[1] + m, "ink", 0); } }); }
function worn(sh) {
  var bite = [[73, -146, 9], [66, -154, 5], [74, -134, 4], [-137, -96, 6], [-132, -88, 4]]; // bits broken off its edge
  function gone(x, y) { var o = off(x, y); x = o[0]; y = o[1]; return bite.some(function (b, i) { var dx = x - b[0], dy = y - b[1]; return Math.abs(dx) + Math.abs(dy) * 0.8 < b[2]; }); }
  sh.out = sh.out.filter(function (o) { return !gone(o[0] % W - OX, Math.floor(o[0] / W) - OY); }); cut(sh, gone); sh.ink();
  var c = P(); crack(c, [[61, -149], [50, -142], [51, -133], [37, -128], [39, -118], [24, -112], [22, -103], [7, -97]], 5); crack(c, [[37, -128], [26, -133], [20, -130], [11, -137]], 3); crack(c, [[39, -118], [46, -109], [43, -99], [49, -92]], 3);
  crack(c, [[-136, -92], [-122, -97], [-117, -87], [-102, -92], [-97, -82], [-82, -87], [-76, -78], [-64, -80]], 5); crack(c, [[-117, -87], [-112, -76], [-103, -72], [-101, -63]], 3); crack(c, [[-102, -92], [-99, -103], [-89, -107]], 3);
  crack(c, [[-34, -21], [-37, -33], [-28, -40], [-32, -50], [-24, -57]], 3);

  return [onto(c, sh)]; }
// ---- its garden
function cap2(x, y, h, r, ramp, lean, spots) { var p = P(), tx = x + (lean || 0); tube(p, ([[x, y, r * 0.24 + 1.4], [x + (lean || 0) * 0.3, y - h * 0.5, r * 0.18 + 1], [tx, y - h, r * 0.2 + 1]]), "straw", 0); p.ink(); p.keep = true; var c = P(); c.body(tx, y - h, r * 0.86, r * 0.26, 0, "straw", 0, function (u, v, k) { return Math.floor(u * r * 0.86 + 60) % 3 === 0 ? 1 : 2; }); c.body(tx, y - h, r, r * 0.95, 0, ramp, 0, function (u, v, k) { if (v > 0.1 - 0.12 * Math.sqrt(Math.max(0, 1 - u * u))) return null; if (spots && [[-0.45, -0.45, 0.17], [0.12, -0.68, 0.19], [0.55, -0.32, 0.15], [-0.05, -0.2, 0.13], [-0.78, -0.12, 0.1]].some(function (q) { return (u - q[0]) * (u - q[0]) + (v - q[1]) * (v - q[1]) < q[2] * q[2]; })) return ["straw", 5]; return clamp(k + 1, 1, 4); }); c.ink(); return [p, c]; }
function bloomlet(x, y, h, lean, ramp, z) { var p = P(); if (h) { p.limb(run([[x, y, 1], [x + lean * 0.3, y - h * 0.5, 1], [x + lean, y - h, 0.9]]), "leaf", 1); leafAt(p, x + lean * 0.3, y - h * 0.4, lean < 0 ? -0.5 : -2.6, 8, 2.2, "leaf", 1); p.ink(); } var f = P(); for (var i = 0; i < 5; i++) { var a = -PI / 2 + i * 2 * PI / 5; f.body(x + lean + Math.cos(a) * z, y - h + Math.sin(a) * z, z * 0.8, z * 0.8, 0, ramp, 0, function (u, v, k) { return clamp(k + 1, 2, 5); }); } f.ink(); f.body(x + lean, y - h, z * 0.6, z * 0.6, 0, "glow", 0, function () { return 4; }); return [p, f]; }
function bells(x, y, h, lean) { var o = [], p = P(); o.push(p); p.limb(run([[x, y, 1.2], [x + lean * 0.2, y - h * 0.6, 1.1], [x + lean, y - h, 1]]), "leaf", 1); p.ink(); [[0.98, 0, 5], [0.72, -6, 4.4], [0.52, 5, 4]].forEach(function (q) { var b = P(), t = q[0], X = x + lean * t * t + q[1], Y = y - h * t + 5, z = q[2]; b.body(X, Y, z, z * 1.25, 0, "bloom", 0, function (u, v, k) { return v > 0.72 - (Math.abs(u) % 0.5 < 0.25 ? 0 : 0.2) ? null : clamp(k + 1 + (v > 0.3 ? 1 : 0), 1, 5); }); b.body(X, Y - z, z * 0.6, z * 0.4, 0, "leaf"); b.ink(); o.push(b); }); return o; }
// a plant's own time, so that no two move together
function sway(w, n, big) { return w === null ? 0 : big * (Math.sin(w * 2 + n * 1.9) + 0.35 * Math.sin(w * 3 + n * 2.7)); }
function bob(w, n) { return w === null ? 0 : Math.sin(w * 2 + n * 2.3) * 0.7 + Math.sin(w * 4 + n * 2.3) * 0.3; }
function openness(w, n) { if (w === null) return 1; var c = 0.5 - 0.5 * Math.cos(w + n * 2.4); return 1 - 0.42 * c * c; } // a flower closes a little, once each time round
function garden(S, w) { if (w === undefined) w = null; function at(a, o) { return spot(S, a, o === undefined ? -6 : o); } var b = [], f = [], q;
  [[-2.12, 25, 19, "red", -7, 1], [-1.86, 38, 13, "dry", 3, 0], [-2.4, 13, 11, "red", -5, 1], [-1.14, 20, 14, "red", 7, 1], [-0.93, 11, 9, "dry", 6, 0]].forEach(function (m, n) { q = at(m[0]); var z = bob(w, n); b.push(cap2(q[0], q[1], m[1] + z * 1.9, m[2] * (1 - z * 0.045), m[3], m[4] + sway(w, n, 1.1), m[5])); });
  q = at(-1.62); b.unshift(bells(q[0], q[1], 42, 9 + sway(w, 1, 2.6))); q = at(-1.36); b.push(bells(q[0], q[1], 28, 8 + sway(w, 2.2, 2.2))); q = at(-2.62); b.push(bells(q[0], q[1], 22, -9 + sway(w, 3.1, 1.8)));
  [[-1.72, 17, -2, "warm", 3.4], [-1.48, 20, -3, "pink", 3.4], [-1.27, 13, 2, "warm", 3], [-2.25, 9, 4, "warm", 2.8], [-0.78, 11, 5, "pink", 3]].forEach(function (m, n) { q = at(m[0]); b.push(bloomlet(q[0], q[1], m[1], m[2] + sway(w, n + 4, 1.9), m[3], m[4] * openness(w, n))); });
  [[-1.98, -13, "pink"], [-1.68, -9, "warm"], [-1.52, -20, "bloom"], [-1.22, -11, "warm"], [-2.35, -10, "bloom"], [-0.98, -9, "bloom"], [-2.68, -8, "warm"]].forEach(function (m, n) { q = at(m[0], m[1]); f.push(bloomlet(Math.round(q[0]), Math.round(q[1]), 0, 0, m[2], 2.6 * openness(w, n + 2.5))); });
  [[-2.86, 9], [-2.98, 6]].forEach(function (m) { q = at(m[0], 1); var p = P(); p.body(q[0], q[1], m[1], m[1] * 0.55, 0, "dry", 0, function (u, v, k) { return v > 0.35 ? null : clamp(k + 1, 1, 4); }); b.push(p.ink()); });
  function flat(l) { return [].concat.apply([], l); } return [flat(b), flat(f)]; }
// ================ the finished pictures: clean lines, no loose pixels
R.bloom = ["#1e1648", "#443894", "#6858c0", "#9080e0", "#bcb0fc", "#ece4ff"];
function dash(p, pts, ramp, step, smooth) { var C = smooth ? run(pts.map(function (q) { return [q[0], q[1], 0]; }), 10) : pts; for (var i = 0; i < C.length - 1; i++) { var x = Math.round(C[i][0]), y = Math.round(C[i][1]), X = Math.round(C[i + 1][0]), Y = Math.round(C[i + 1][1]), dx = Math.abs(X - x), dy = Math.abs(Y - y), a = x < X ? 1 : -1, b = y < Y ? 1 : -1, e = dx - dy; for (;;) { p.set(x, y, ramp, step); if (x === X && y === Y) break; var f = 2 * e; if (f > -dy) { e -= dy; x += a; } if (f < dx) { e += dx; y += b; } } } return p; }
// a smooth round stalk along [x, y, half its width], lit from up left
function tube(p, path, ramp, up, mark) { var C = run(path, 40), n = C.length; var x0 = W, x1 = 0, y0 = H, y1 = 0; // only where it is
  C.forEach(function (c) { x0 = Math.min(x0, c[0] + OX - c[2] - 1); x1 = Math.max(x1, c[0] + OX + c[2] + 1); y0 = Math.min(y0, c[1] + OY - c[2] - 1); y1 = Math.max(y1, c[1] + OY + c[2] + 1); });
  x0 = Math.max(0, Math.floor(x0)); x1 = Math.min(W - 1, Math.ceil(x1)); y0 = Math.max(0, Math.floor(y0)); y1 = Math.min(H - 1, Math.ceil(y1));
  for (var y = y0; y <= y1; y++) for (var x = x0; x <= x1; x++) { var X = x - OX, Y = y - OY, m = 1e9, at = 0; for (var i = 0; i < n; i++) { var dx = X - C[i][0], dy = Y - C[i][1], d = Math.sqrt(dx * dx + dy * dy) - C[i][2]; if (d < m) { m = d; at = i; } } if (m > 0) continue; var c = C[at], l = ((X - c[0]) * -0.55 + (Y - c[1]) * -0.83) / Math.max(1, c[2]), k = l > 0.45 ? 4 : l > -0.1 ? 3 : l > -0.6 ? 2 : 1; if (mark) k = mark(at / n, l, k); p.set(X, Y, ramp, clamp(k + (up || 0), 0, 5)); } return p; }
function egg(p, x, y, rx, ry, ramp, mark) { for (var py = Math.ceil(y - ry); py <= y + ry; py++) for (var px = Math.ceil(x - rx); px <= x + rx; px++) { var X = px - x, Y = py - y, u = X / rx, v = Y / ry; if (u * u + v * v > 1) continue; var l = Math.sqrt((u + 0.35) * (u + 0.35) + (v + 0.42) * (v + 0.42)), k = l < 0.5 ? 4 : l < 0.98 ? 3 : l < 1.32 ? 2 : 1, z = mark ? mark(u, v, k, X, Y) : k; if (z === null) continue; if (typeof z === "number") p.set(px, py, ramp, clamp(z, 0, 5)); else p.set(px, py, z[0], z[1]); } return p; }

// ---- the eyeball: a wet amber ball with an iris, its lids folding round it
R.iris = ["#2c1018", "#7c2c14", "#c0541c", "#ec8c2c", "#fcc458", "#ffe89c"];
function stalk(pts) { var s = P(); s.limb(run(pts.map(function (v, i) { return [v[0], v[1], 5.6 - i * 0.7]; }), 7), "green"); return s.ink(); }
function asleep(x, y) { var b = P(), r = 11.5; egg(b, x, y, r, r, "green", function (u, v, k, X, Y) { var seam = 4.6 + (1 - u * u) * 3, f = 0.8 + (1 - u * u) * 2.6 - 3.4;
    if (Y >= seam - 0.5 && Y < seam + 0.6) return ["ink", 0]; if (Y > seam) return 1; if (Y > seam - 2) return u > 0.5 ? 3 : 5;
    if (Math.abs(X) < 9 && Y >= f + 3 && Y < f + 4) return 2; if (Math.abs(X) < 7 && Y >= f - 0.2 && Y < f + 0.8) return 2; return k; });
  return b.ink(); }

// ---- the body, its shades drawn together into clean shapes
function skin(C, by) { var b = P(), i, x, y, n, q; flesh(b, C, "green", 9); // then blur how light it is, and cut it into steps again
  var v = new Float32Array(W * H), t; for (i = 0; i < W * H; i++) v[i] = b.r[i] ? b.s[i] : -1;
  for (n = 0; n < 5; n++) for (var ax = 0; ax < 2; ax++) { t = v.slice(); for (y = 0; y < H; y++) for (x = 0; x < W; x++) { i = y * W + x; if (v[i] < 0) continue; var s = 0, c = 0; for (q = -4; q <= 4; q++) { var X = ax ? x : x + q, Y = ax ? y + q : y; if (X < 0 || Y < 0 || X >= W || Y >= H || v[Y * W + X] < 0) continue; s += v[Y * W + X]; c++; } t[i] = s / c; } v = t; }
  for (i = 0; i < W * H; i++) if (b.r[i]) b.s[i] = clamp(Math.round(v[i]), 1, 4);
  for (y = 0; y < H; y += 6) for (x = 0; x < W; x += 9) if (hash(x, y + 5) > 0.72) { var gx = x + Math.floor(hash(y, x) * 6), gy = y + Math.floor(hash(x + 1, y) * 4), D = by(gx - OX, gy - OY); gx = Math.round(gx + D[0]); gy = Math.round(gy + D[1]); i = gy * W + gx; if (gy + 2 < H && b.r[i] && b.r[i + 2 * W + 2] && b.r[i - 3 * W] && b.r[i + 5 * W] && b.r[i - 4] && b.r[i + 6]) { var z = b.s[i]; b.s[i] = b.s[i + 1] = Math.min(4, z + 1); b.s[i + W + 1] = b.s[i + W + 2] = Math.max(0, z - 1); b.s[i + W] = Math.min(4, z + 1); } }
  return b.ink(); }
function hair2(paths, seed) { var p = P(); paths.forEach(function (path, m) { var h = hair(path, seed + m * 4); for (var i = 0; i < W * H; i++) if (h.r[i]) { p.r[i] = h.r[i]; p.s[i] = h.s[i]; } p.y0 = Math.min(p.y0, h.y0); p.y1 = Math.max(p.y1, h.y1); }); return p.ink(); }
// the mouth of the shell. It leans forward and down, and the snail can draw itself up inside: NEAR is its edge on our side, FAR the other one, seen past the neck
var NEAR = [[63, -111], [52, -92], [28, -74], [-12, -61], [-48, -55], [-66, -56]], FAR = [[63, -111], [71, -101], [68, -86], [50, -70], [10, -48], [-30, -46], [-66, -56]];
var NEAR0 = NEAR, FAR0 = FAR;
function edge(l) { return run(l.map(function (q) { return [q[0], q[1], 0]; }), 30); }
var LIP = {}, LIPOF = null;
function lipAt(x) { if (LIPOF !== NEAR) { LIPOF = NEAR; LIP = {}; } if (LIP[x] === undefined) LIP[x] = lipOf(x); return LIP[x]; }
function lipOf(x) { var C = edge(NEAR), b = 1e9, y = 1e3; C.forEach(function (c) { var d = Math.abs(c[0] - x); if (d < b) { b = d; y = c[1]; } }); return b < 1.5 ? y : 1e3; }
function trim(sh) { var L = []; for (var x = 0; x < W; x++) L.push(lipAt(x - OX)); function away(x, y) { return (y > L[x + OX] && x > NEAR[NEAR.length - 1][0]) || (x > NEAR[0][0] - 1 && y > NEAR[0][1]); } sh.out = sh.out.filter(function (o) { return !away(o[0] % W - OX, Math.floor(o[0] / W) - OY); }); cut(sh, away); }
function rim(l) { var p = P(); tube(p, l.map(function (q, i) { return [q[0], q[1], [2, 4.2, 4.2, 3.5, 2.2, 0.8, 0.6][i]]; }), "ochre"); return p.ink(); }
function fill() { var p = P(); for (var x = -62; x < 10; x++) { var y = lipAt(x); for (var n = 0; n < 13; n++) p.set(x, y - n, "brown", 1); } return p; } // the shell runs on under its last turn
function mouth() { var p = P(), a = edge(NEAR), b = edge(FAR).reverse(), g = a.concat(b); for (var y = -135; y < -40; y++) for (var x = -70; x < 80; x++) { var c = false; for (var i = 0, j = g.length - 1; i < g.length; j = i++) if (g[i][1] > y !== g[j][1] > y && x < (g[j][0] - g[i][0]) * (y - g[i][1]) / (g[j][1] - g[i][1]) + g[i][0]) c = !c; if (c) p.set(x, y, "brown", lipAt(x) + 9 > y ? 0 : 1); } var f = rim(FAR); p.stamp(f); return p; }
function shaded(b) { for (var x = -70; x < 62; x++) { var y = Math.round(lipAt(x)); if (y > 0) continue; for (var e = Math.min(1, (x + 70) / 26), n = 0; n < 15 * e; n++) { var i = (y + n + OY) * W + x + OX; if (b.r[i]) b.s[i] = Math.max(0, b.s[i] - (n < 9 * e ? 2 : 1)); } } } // the shell's shade on its back
function shade(sh) { for (var x = -70; x < 62; x++) { var y = Math.round(lipAt(x)); if (y > 0) continue; for (var n = 3; n < 3 + 6 * Math.min(1, (x + 70) / 26); n++) { var i = (y - n + OY) * W + x + OX; if (sh.r[i] && sh.r[i] !== "ink") sh.s[i] = Math.max(0, sh.s[i] - 1); } } }
function still(by, hx, hy, w) { var S = { x: -62, y: -118, rx: 145, ry: 148, g: 2.6, end: 1.0, ramp: "brown", w: w }, x = 102, y = -104, k = 1.2, q = map2(x + hx, y + hy, 1, k);
  function moved(c) { var a = by(c[0], c[1] - c[2]), b = by(c[0], c[1] + c[2]); return [c[0] + (a[0] + b[0]) / 2, c[1] + (a[1] + b[1]) / 2, c[2] + (b[1] - a[1]) / 2]; } // a round of flesh, stretched as its top and its foot go
  function carried(l) { l.p = l.p.map(function (c) { var d = by(c[0], c[1]); return [c[0] + d[0], c[1] + d[1], c[2]]; }); return l; }
  NEAR = NEAR0.map(on); FAR = FAR0.map(on);
  var F = P(), m = q([[37, 13], [31, 17.5], [22, 17.5], [13, 12]]);
  dash(F, m.map(function (a) { return [a[0], a[1] + 3]; }), "green", 1, true); dash(F, m.map(function (a) { return [a[0], a[1] + 2]; }), "green", 4, true); dash(F, m, "ink", 0, true); dash(F, m.map(function (a) { return [a[0], a[1] + 1]; }), "ink", 0, true); // the smile
  dash(F, q([[10, 9], [9, 12], [10, 15]]), "green", 1, true); dash(F, q([[-2, 2], [-6, 8], [-5, 15]]), "green", 1, true); 
  var B = skin(run([[-244, -0.5, 0.5], [-214, -4, 3.6], [-182, -8, 8.5], [-150, -14, 14.5], [-116, -21, 21.5], [-80, -28, 27.5], [-44, -31, 29], [-10, -34, 30], [14, -34, 29], [38, -34, 30], [55, -40, 31], [72, -60, 28], [87, -84, 24.5]], 14).concat(skull(x, y, k)).map(moved), by), wet = onto(shine([
    { k: 3, p: [[-186, -12, 0.8], [-160, -20, 2], [-132, -30, 3.2], [-104, -39, 3], [-88, -43, 1]] }, { k: 5, p: [[-162, -20, 0.7], [-136, -29, 1.7], [-112, -37, 1.5]] }, { k: 5, p: [[-101, -40, 1.1], [-98, -41, 1.1]] }, // the tail
    { k: 3, p: [[-60, -36, 0.8], [-36, -39, 2.2], [-10, -38, 2.4], [16, -41, 1]] }, { k: 5, p: [[-34, -39, 0.8], [-20, -39.5, 1.2], [-8, -39, 0.8]] }, { k: 5, p: [[4, -40, 1], [6, -40, 1]] }, // the side
    { k: 3, p: [[48, -58, 1], [58, -72, 3.6], [68, -88, 4], [74, -98, 1.5]] }, { k: 5, p: [[54, -67, 0.9], [62, -79, 2.2], [68, -88, 1.7]] }, { k: 5, p: [[49, -59, 1], [50, -61, 1]] }, // the neck
    { k: 3, p: [[84, -116, 1.5], [91, -123, 3.2], [101, -126, 2.8], [109, -126, 0.8]] }, { k: 5, p: [[88, -121, 1], [94, -124, 1.7], [100, -125.5, 1]] }, { k: 5, p: [[106, -125, 0.9], [107, -125, 0.9]] }, // the head
    { k: 2, p: [[-170, -4.2, 1], [-130, -6.2, 1.4], [-90, -7.2, 1.6], [-40, -7.2, 1.6], [10, -7.2, 1.6], [44, -10, 1.6], [66, -24, 1]] }, { k: 3, p: [[-76, -7.2, 1.1], [-46, -7.2, 1.1], [-24, -7.2, 1.1]] }, // light off the wet ground
    { k: 3, p: [[-60, -18, 0.8], [-56, -14, 1.2]] }, { k: 3, p: [[28, -24, 0.8], [30, -18, 1.4]] }, { k: 3, p: [[88, -62, 0.8], [87, -55, 1.3]] } ].map(carried)), B); // and beads that run down it
  var g = garden(S, w), sh = shellOf(S); trim(sh); var w = worn(sh), M = coat(S, -3.0, -0.6, 15); shaded(B); shade(sh); under(M, g[1], 1, 2); under(sh, [M], 1, 4); under(sh, [M], 2, 9); under(sh, [M], 4, 16); // the moss throws a shade on the shell, darkest right beneath it
  return { back: layer(g[0]), front: layer(g[1]), mouth: layer([mouth()]), body: layer([B, wet]), pool: layer([pool(-269, 100)]), shell: layer([fill(), sh].concat(w, [M], [rim(NEAR)])), face: layer([F]) }; }
// ---- the idle: it breathes, looks about, feels the air and lets its beard hang. t: 0..1, once round
function layer(list) { var l = { r: new Array(W * H), s: new Int8Array(W * H) }; list.forEach(function (p) { put(l, p); }); return l; }
function put(l, p) { var i; for (i = 0; i < W * H; i++) if (p.r[i]) { l.r[i] = p.r[i]; l.s[i] = p.s[i]; } if (p.out) p.out.forEach(function (o) { l.r[o[0]] = o[1]; l.s[o[0]] = 0; }); }
function glide(a, b, v) { v = clamp((v - a) / (b - a), 0, 1); return v * v * (3 - 2 * v); }
// keys [when, values...], held, with a quick move of length go up to each
function keyed(keys, t, go) { var o = keys[0].slice(1); for (var i = 1; i < keys.length; i++) { var e = glide(keys[i][0] - go, keys[i][0], t); o = o.map(function (v, n) { return v + (keys[i][n + 1] - v) * e; }); } return o; }
function blink(t, at, shut) { var d = Math.abs(t - at); return d < shut ? 1 : clamp(1 - (d - shut) / 0.025, 0, 1); }
// an eyeball, its lid c shut, 0..1, looking at [ix, iy]
function ball(x, y, c, ix, iy) { if (c > 0.93) return asleep(x, y); var b = P(), r = 11.5; egg(b, x, y, r, r, "eye", function (u, v, k, X, Y) {
    var lid = (-4 + X * 0.14 - Math.sqrt(Math.max(0, 1 - u * u)) * 0.6) * (1 - c) + (4.6 + (1 - u * u) * 3) * c, low = 9.2 - X * X * 0.028, d = Math.sqrt((X - ix) * (X - ix) + (Y - iy) * (Y - iy));
    if (Y < lid - 1) { var f = lid - Y; return ["green", f < 2.4 ? 5 : f > 4 && f < 5.1 && Math.abs(X) < 8 ? 2 : c > 0.3 && f > 8 && f < 9 && Math.abs(X) < 6 ? 2 : u > 0.45 ? 3 : 4]; }
    if (Y < lid) return ["ink", 0]; if (Y > low) return ["green", u > 0.3 ? 1 : 2]; if (Y > low - 1) return ["green", 0];
    if (d < 3.3) return ["ink", 0]; if (d < 6.3) return ["iris", d > 5.3 ? 1 : Y < lid + 2.6 ? 1 : (Y - iy) + (X - ix) * 0.5 > 2.2 ? 4 : (Y - iy) < -1.5 ? 2 : 3];
    if (Y < lid + 2) return 1; return X < -6 && Y < 4 ? 5 : u > 0.72 || v > 0.62 ? 2 : u * 0.6 + v > 0.3 ? 3 : 4; }); return b.ink(); }
function stalkTo(root, a, b, tip, hx, hy, dx, dy) { return stalk([[root[0] + hx, root[1] + hy], [a[0] + hx + dx * 0.25, a[1] + hy + dy * 0.4], [b[0] + hx + dx * 0.7, b[1] + hy + dy * 0.8], [tip[0] + hx + dx, tip[1] + hy + dy]]); }
function feeler(x, y, long, turn, curl) { var f = P(), a = -1.25 + turn, p = [[x, y, 3.2], [x + Math.cos(a) * 11 * long, y + Math.sin(a) * 11 * long, 2.4]], e; a += 0.75 + curl; e = [p[1][0] + Math.cos(a) * 9.5 * long, p[1][1] + Math.sin(a) * 9.5 * long, 1.8]; p.push(e); tube(f, p, "green", 0); f.ink(); f.out = f.out.filter(function (o) { return Math.floor(o[0] / W) - OY < y + 1; }); var b = P(); egg(b, e[0], e[1], 3.3, 3.3, "green", function (u, v, k) { return k + 1; }); b.ink(); return [f, b]; }
// a lock of hair: its root holds still, and a wave runs down it that is widest at the tip
function lock(path, x, y, w, ph, amp) { var n = path.length - 1; return path.map(function (q, i) { var s = i / n, e = Math.pow(s, 1.4) * amp, d = (Math.sin(w - 2.3 * s + ph) + 0.5 * Math.sin(2 * w - 3.6 * s + ph * 1.7 + 1)) * e; return [x + q[0] + d + LAG[0] * Math.pow(s, 1.4), Math.min(-1, y + q[1] - Math.abs(d) * s * 0.25 + LAG[1] * s), q[2]]; }); }
// slime that runs down the tail: three slow beads, each going a third of the way in one round, so that the next one takes its place
function trickle(body, t) { var p = P(), top = {}, x, y, FROM = -82, TO = -232; for (x = TO - 4; x <= FROM + 24; x++) for (y = 0; y < H; y++) { var i = y * W + x + OX; if (body.r[i] && body.r[i] !== "ink") { top[x] = y - OY; break; } }
  for (var n = 0; n < 3; n++) { var s = (n + t + 0.09 * Math.sin(2 * PI * t + 1) - 0.0757) / 3, size = glide(0, 0.1, s) * (1 - glide(0.88, 1, s)), head = FROM + (TO - FROM) * s; if (size < 0.15) continue;
    for (x = 5; x < 24 * size; x++) { var X = Math.round(head) + x, Y = top[X]; if (Y === undefined) continue; Y += 4 + Math.min(4, -Y * 0.12); p.set(X, Y, "wet", x < 14 ? 3 : 2); if (x < 9) p.set(X, Y + 1, "wet", 2); } // the wet line it leaves
    var hX = Math.round(head) + 2, hY = top[hX]; if (hY === undefined) continue; hY += 4.5 + Math.min(4, -hY * 0.12); egg(p, hX, Math.round(hY), 1.2 + 2.1 * size, 1 + 1.5 * size, "wet", function (u, v, k) { return v > 0.3 ? 2 : u < 0.2 && v < 0 ? 4 : 3; }); for (x = -1; x < 3; x++) p.set(hX + x, Math.round(hY) + Math.ceil(1.5 + 1.2 * size), "green", 1); }
  for (var k = 0; k < W * H; k++) if (p.r[k] && (!body.r[k] || body.r[k] === "ink")) p.r[k] = undefined; return p; }
// ---- the two gestures. Each track is a list of [when it gets there, how long it takes, values...], in seconds
var LAG = [0, 0];
function track(l, t) { var o = l[0].slice(2); for (var i = 1; i < l.length; i++) { var e = glide(l[i][0] - l[i][1], l[i][0], t); if (e > 0) o = o.map(function (v, n) { return v + (l[i][n + 2] - v) * e; }); } return o; }
// a, b: the waking eye and the sleepy one: [x, y, look x, look y]. lidA, lidB: 1 shut, 0 as at rest, under 0 wide. head: x, y. feel: whiskers longer, turned
var A0 = [0, 0, 0, 1.35, 3.6, 2.6], B0 = [0, 0, -2.86, 2.59, 3.4, 3];
var MOVES = {
  open: { long: 5, // it wakes and sees you, leans slowly to its tent and points at it with one eye, twice, then rests there. The other eye looks at the tent, then back at you
    a: [A0, [0.6, 0.35, 6, 9, 2.8, 4.6], [1.4, 0.4, -7, -1, 2.6, 4.6], [2.1, 0.65, 28, 24, 5.2, 1.8], [2.34, 0.22, 20, 15, 5.2, 1.6], [2.58, 0.22, 29, 27, 5.2, 2], [3.85, 0.65, 5, 5, 2.8, 4.6], [5, 0.55, 0, 1.35, 3.6, 2.6]],
    b: [B0, [0.56, 0.28, 16, -26, 4.6, 3.4], [0.86, 0.26, 15, -17, 4.6, 3.4], [1.4, 0.4, 7, -13, 4.4, 3.6], [2.15, 0.6, 33, -13, 5.4, 1.2], [3.05, 0.45, 18, -23, 4, 4.2], [4.1, 0.45, 18, -16, 4.6, 3.6], [5, 0.65, -2.86, 2.59, 3.4, 3]],
    lidA: [[0, 0, 0], [0.24, 0.12, 1], [0.46, 0.17, -0.25], [3.45, 0.14, 1], [3.7, 0.16, -0.25], [4.8, 0.3, 0]],
    lidB: [[0, 0, 1], [0.52, 0.26, -0.45], [2.15, 0.4, -0.1], [2.7, 0.12, 1], [2.92, 0.14, -0.45], [4.5, 0.45, 0.5], [4.9, 0.25, 1]],
    head: [[0, 0, 0, 0], [0.7, 0.4, 3, -6], [1.4, 0.4, -6, -4], [2.1, 0.65, 20, 5], [2.34, 0.22, 17, 2], [2.58, 0.22, 21, 8], [3.8, 0.65, 3, -5], [4.15, 0.28, 5, 5], [4.7, 0.45, 0, 0]],
    feel: [[0, 0, 0, 0], [0.6, 0.3, 0.18, -0.2], [2.1, 0.6, 0.3, 0.45], [3.8, 0.5, 0.15, 0], [4.9, 0.5, 0, 0]] },
  bye: { long: 5.8, // one eye takes a slow look at the tent while the other looks behind for anyone listening. It leans in, winks, and waves an eye after you, twice
    a: [A0, [0.6, 0.35, 6, 7, 2.8, 4.6], [1.55, 0.6, 22, 11, 5.4, 1.6], [2.65, 0.65, 10, 15, 2.6, 4.8], [3.85, 0.6, 13, 6, 2.6, 4.6], [4.1, 0.25, -11, 1, 3.6, 4.3], [4.35, 0.25, 12, 6, 2.6, 4.6], [4.6, 0.25, -10, 1, 3.6, 4.3], [4.95, 0.35, 5, 4, 3, 4.6], [5.8, 0.5, 0, 1.35, 3.6, 2.6]],
    b: [B0, [0.56, 0.28, 16, -24, 4.8, 3.2], [1.6, 0.6, -7, -19, -4.8, 1], [2.65, 0.6, 25, -10, 4.4, 3.6], [3.05, 0.3, 24, -21, 4.2, 4], [3.85, 0.55, 20, -16, 4.6, 3.6], [4.6, 0.7, 13, -17, 4.8, 3.2], [5.8, 0.85, -2.86, 2.59, 3.4, 3]],
    lidA: [[0, 0, 0], [0.24, 0.12, 1], [0.46, 0.17, -0.1], [2.3, 0.14, 1], [2.52, 0.14, -0.15], [3.05, 0.2, 1], [3.55, 0.22, -0.15], [5.6, 0.3, 0]],
    lidB: [[0, 0, 1], [0.52, 0.26, -0.35], [1.6, 0.3, 0.1], [2.33, 0.14, 1], [2.55, 0.14, -0.15], [3.1, 0.22, -0.55], [3.8, 0.3, -0.1], [5.1, 0.6, 0.5], [5.6, 0.35, 1]],
    head: [[0, 0, 0, 0], [0.7, 0.4, 3, -5], [1.6, 0.6, 5, -4], [2.65, 0.65, 19, 8], [3.08, 0.25, 20, 12], [3.4, 0.28, 19, 8], [3.95, 0.6, 3, -4], [4.9, 0.5, 2, 1], [5.5, 0.5, 0, 0]],
    feel: [[0, 0, 0, 0], [0.6, 0.3, 0.15, -0.1], [1.55, 0.5, 0.1, 0.35], [2.65, 0.5, 0.3, 0.1], [3.9, 0.5, 0.1, -0.15], [5.7, 0.6, 0, 0]] } };
function gesture(name, f) { var M = MOVES[name], t = f * M.long, h = track(M.head, t), was = track(M.head, Math.max(0, t - 0.22)); LAG = [(was[0] - h[0]) * 1.3, (was[1] - h[1]) * 0.5];
  var l = idle(0.125 * (1 - Math.cos(2 * PI * f)), { drip: f, a: track(M.a, t), b: track(M.b, t), lidA: track(M.lidA, t)[0], lidB: track(M.lidB, t)[0], head: h, feel: track(M.feel, t) }); LAG = [0, 0]; return l; }
// how the head is held while nothing happens, at t, 0..1: one eye looks about, the other sleeps, and has one look of its own
function resting(t) { var w = t * 2 * PI;
  var a = keyed([[0, 0, 0, 3.6, 2.6], [0.18, -11, -2, -4.2, 1.6], [0.43, 8, -8, 2.6, -0.6], [0.6, 5, -5, -1.6, 0.4], [0.75, 2, 4, 4.4, 3.4], [0.95, 0, 0, 3.6, 2.6]], t, 0.07);
  a[0] += 1.8 * Math.sin(3 * w); a[1] += 1.6 * Math.sin(2 * w + 1);
  var b = [3.4 * Math.sin(w - 1) + 1.2 * Math.sin(3 * w), 3.2 * Math.sin(w + 2.2) + 1 * Math.sin(2 * w), 3.4 - 6 * glide(0.62, 0.66, t), 3], open = glide(0.52, 0.58, t) * (1 - glide(0.7, 0.76, t));
  b[1] -= 6 * open; b[0] -= 1.5 * open;
  return { a: a, b: b, lidA: Math.max(blink(t, 0.41, 0.008), blink(t, 0.8, 0.006), blink(t, 0.88, 0.006)), lidB: 1 - 0.62 * open, head: [0, 0], feel: [0, 0], drip: t }; }
// from how it rests at t0 to how a gesture starts, e of the way, 0..1: nobody waits for it to come round
function settle(t0, e) { var from = resting(t0), to = resting(0), end = t0 < 0.5 ? 0 : 1, k = e * e * (3 - 2 * e);
  function mix(a, b) { return a.length ? a.map(function (v, i) { return v + (b[i] - v) * k; }) : a + (b - a) * k; }
  return idle(t0 + (end - t0) * k, { a: mix(from.a, to.a), b: mix(from.b, to.b), lidA: mix(from.lidA, 0), lidB: mix(from.lidB, 1), head: [0, 0], feel: [0, 0], drip: mix(t0, 1) }); }
// all of it at t, 0..1, of the time it takes to breathe twice. G: how the head is held, if not as it rests
function idle(t, G) { G = G || resting(t); var p, l = { r: new Array(W * H), s: new Int8Array(W * H) }, w = t * 2 * PI, hx0 = 102, hy0 = -104, k = 1.2;
  function breath(late) { return 0.5 - 0.5 * Math.cos(2 * w - late); } // two breaths each time round
  function body(x, y) { var h = clamp(-y / 52, 0, 1), up = h * h * (3 - 2 * h), tail = glide(-190, -90, x), head = glide(48, 100, x) * glide(-40, -100, y) ;
    return [(1.3 * Math.sin(2 * w - 1 - h * 1.4) + 1.2 * Math.sin(w)) * up * tail + (1.8 * Math.sin(w - 0.5) + G.head[0]) * head, -2.7 * breath(0.25) * up * tail + G.head[1] * head - 1.6 * Math.sin(w + 0.9) * head]; }
  SH.x = 1.3 * Math.sin(2 * w - 2.4) + 1.2 * Math.sin(w); SH.y = -2.7 * breath(0.45); SH.a = 0.0125 * Math.sin(2 * w - 1.5); // the shell rides on the back, a little behind it, and rocks
  var hd = body(hx0, hy0), hx = hd[0], hy = hd[1]; p = still(body, hx, hy, w);
  var a = G.a, b = G.b, ac = G.lidA;
  var ex = 152 + hx + a[0], ey = -189 + hy + a[1], sx = 56 + hx + b[0], sy = -157 + hy + b[1];
  put(l, p.back); put(l, p.mouth);
  put(l, stalkTo([93, -121], [86, -152], [72, -166], [58, -159], hx, hy, b[0], b[1])); put(l, stalkTo([116, -120], [130, -152], [137, -173], [150, -186], hx, hy, a[0], a[1]));
  put(l, p.body); put(l, trickle(p.body, G.drip)); put(l, p.pool); put(l, p.shell); put(l, p.front);
  put(l, ball(sx, sy, G.lidB, b[2], b[3]));
  // the whiskers reach, draw back and turn, each in its own time
  function reach(n) { return G.feel[0] + (n ? 1 + 0.12 * Math.sin(2 * w + 2) + 0.05 * Math.sin(5 * w) : 1 + 0.12 * Math.sin(2 * w) + 0.05 * Math.sin(4 * w + 1)); }
  function turn(n) { return G.feel[1] + (n ? 0.2 * Math.sin(2 * w + 0.6) + 0.07 * Math.sin(4 * w) : 0.2 * Math.sin(w + 2.5) + 0.08 * Math.sin(3 * w + 1)); }
  feeler(139 + hx, -100 + hy, reach(1), turn(1), 0.18 * Math.sin(3 * w)).forEach(function (q) { put(l, q); }); feeler(116 + hx, -99 + hy, reach(0), turn(0), 0.18 * Math.sin(3 * w + 2)).forEach(function (q) { put(l, q); });
  function at(o) { return o.map(function (q) { return [hx0 + q[0] * k, hy0 + q[1] * k, q[2]]; }); }
  put(l, hair2([lock(at([[24, 19, 2.5], [25, 23, 7.5], [26, 34, 10.5], [24, 52, 10], [19, 69, 6.5], [20, 86, 0.5]]), hx, hy, w, 0, 5.5), lock(at([[21, 21, 2], [18, 31, 3], [17, 46, 3.4], [15, 62, 2.6], [13, 76, 0.5]]), hx, hy, w, -0.7, 6.5), lock(at([[29, 21, 2], [33, 32, 3], [32, 48, 3.4], [28, 64, 2.4], [26, 75, 0.5]]), hx, hy, w, 0.6, 5)], 1));
  put(l, p.face);
  put(l, hair2([lock(at([[27, 9, 3.4], [36, 9, 3.4], [44, 14, 3.2], [47, 26, 2.8], [46, 44, 2.1], [49, 64, 0.5]]), hx, hy, w, 0.9, 6), lock(at([[29, 9, 3.4], [21, 9, 3.8], [12, 13, 3.6], [8, 25, 3.2], [9, 44, 2.4], [4, 66, 0.5]]), hx, hy, w, -0.4, 6)], 9));
  put(l, ball(ex, ey, ac, a[2], a[3]));
  return l; }
function under(p, over, dx, dy) { for (var i = 0; i < W * H; i++) { var j = i - dy * W - dx; if (p.r[i] && j >= 0 && over.some(function (o) { return o.r[j]; })) p.s[i] = Math.max(0, p.s[i] - 1); } return p; }
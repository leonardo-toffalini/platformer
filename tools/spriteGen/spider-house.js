// The spiders' house, and what they throw about in it. The origin is the middle of a thing's top where the frog stands on it, or
// of its foot where it stands on the net. libs/spiders.lua and libs/obstacle.lua count these frames.
function vine(p, x0, y0, x1, y1, r, seed, dim) { // a bent twig with its bark
  var mx = (x0 + x1) / 2 + (hash(seed, 1) - 0.5) * 5, my = (y0 + y1) / 2 + (hash(seed, 2) - 0.5) * 5;
  p.tube([[x0, y0, r], [mx, my, r * 1.08], [x1, y1, r * 0.9]], "wood", function (t, v, k, d) { return hash(Math.floor(d / 4), Math.floor(v * 2) + seed) > 0.78 ? k - 1 : k; }, dim);
}
function lash(p, x, y, w) { for (var i = -1; i < 2; i++) p.limb([[x - w, y + i * 2.6, 1.3], [x + w, y + i * 2.6 + 1, 1.3]], i ? "reed" : "gold", 0); }
R.wood = ["#24141e", "#4a2c30", "#785040", "#a87c54", "#d4ac74", "#f4dca4"];
function web(p, x0, y0, x1, y1, step) { // a pane of cobweb
  for (var x = x0; x <= x1; x++) for (var y = y0; y <= y1; y++) if (Math.abs((x + y + 900) % step) < 1 || Math.abs((x - y + 900) % step) < 1) p.dot(x, y, "lace", 3);
}
function pose(o) {
  var L = {}, b = L.back = new Part(), f = L.front = new Part(), l = L.light = new Part(), i, t = o.t || 0, s; b.keep = l.keep = f.keep = true;
  if (o.chair) { // bent twigs, a heart of web at its back and a cushion worn hollow. One of a pair: his has a high back, hers is wide
    s = o.chair;
    var hi = s > 0 ? 58 : 48, w = s > 0 ? 19 : 25;
    b.tube([[-w, 6, 3.4], [-w - 3, -hi * 0.62, 3.2], [-w * 0.45, -hi, 3], [0, -hi * 0.8, 3], [w * 0.45, -hi, 3], [w + 3, -hi * 0.62, 3.2], [w, 6, 3.4]], "wood", function (u, v, k, d) { return d % 17 < 1.5 ? k - 1 : k; });
    b.ink();
    var pane = new Part(); pane.keep = true; web(pane, -w - 3, -hi, w + 3, 2, 8);
    for (var y = 0; y < H; y++) { var c0 = -1, c1 = -1, x; for (x = 0; x < W; x++) if (b.r[y * W + x]) { if (c0 < 0) c0 = x; c1 = x; } for (x = 0; x < W; x++) if (x < c0 || x > c1 || y - OY < -hi * 0.8 + 1 - Math.abs(x - OX) * 0.4 || b.r[y * W + x]) pane.r[y * W + x] = undefined; }
    b.stamp(pane); lash(b, -w - 1, -10, 4); lash(b, w + 1, -10, 4);
    [-24, 24].forEach(function (x) { vine(f, x, 7, x + (x > 0 ? 4 : -4), 34, 3, x + 40, 0); }); vine(f, -25, 22, 25, 22, 2, 5, 1);
    f.limb([[-29, 6, 4.4], [29, 6, 4.4]], "wood", 0); f.ink();
    var cu = new Part(); cu.body(0, 3.4, 27, 4.4, 0, s > 0 ? "peacock" : "plum", 0, function (u, v, k) { return Math.abs((u * 27 + v * 5 + 60) % 9) < 1.2 ? k - 1 : k + 1; }); cu.ink(true); f.stamp(cu);
    for (i = -26; i <= 26; i += 4) f.dot(i, 9 + (i + 26) % 8 / 4, "gold", 3);
  } else if (o.lamp) { // a soul that lent itself, in a lantern of ribs, under a roof wide enough to stand on
    s = o.lamp;
    b.body(0, 32, 17, 19, 0, "wood", 0, function (u, v, k) { return v < -0.55 ? null : 0; });
    var beat = 0.5 + 0.5 * wave(t);
    l.body(0, 31, 14.5, 17, 0, "gold", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return clamp(Math.round(4.6 - d * 3.2 + beat * 0.5), 1, 5); });
    l.body(wave(t) * 2, 31 + wave(t + 0.25) * 2, 5, 6.5, 0, "gold", 0, function () { return 5; });
    for (i = -2; i <= 2; i++) f.tube([[i * 5, 12, 1.6], [i * 8.6, 30, 1.7], [i * 4, 50, 1.5]], "wood", null, 0);
    f.limb([[-9, 51, 3], [9, 51, 3]], "wood", 0); f.ink();
    var roof = new Part(); roof.body(0, 12, 31, 12, 0, s > 0 ? "rose" : "plum", 0, function (u, v, k) { return v > 0.15 + 0.12 * Math.abs(Math.sin(u * 9)) ? null : Math.abs(Math.sin(u * 9)) < 0.16 ? k - 1 : k; }); roof.ink(); f.stamp(roof);
    f.limb([[-29, 4, 3.2], [29, 4, 3.2]], "wood", 0);
    for (i = -28; i <= 28; i++) { f.dot(i, 0, "wood", 4); if (i % 7 === 0) f.limb([[i, 14 - Math.abs(i) * 0.12, 1], [i + wave(t + i) * 0.8, 20 - Math.abs(i) * 0.1, 1]], "gold", 0); }
    f.ink(); f.limb([[0, 54, 1.4], [wave(t) * 1.5, 62, 1.6]], s > 0 ? "rose" : "plum", -1); f.body(wave(t) * 1.5, 64, 2.6, 3.4, 0, "gold");
  } else if (o.needle) { // out of the seam: how far, 0..1
    var len = 176 * o.needle, top = -len;
    f.tube([[0, 6, 11], [2, -len * 0.35, 10], [-2, -len * 0.7, 6], [0, top, 1]], "bone", function (u, v, k, d) { return d % 19 < 1.6 && u < 0.85 ? k - 1 : Math.abs(v + 0.15) < 0.09 && u > 0.05 ? k + 1 : k; });
    for (i = 0; i < 4; i++) if (len > 60) f.limb([[-10, -14 - i * 5, 1.5], [10, -11 - i * 5, 1.5]], "gold", i % 2);
    f.cut(5); f.ink();
    if (len > 100) { l.tube([[10, -14, 1.3], [22, -40, 1.2], [6, -78, 1.2], [-13, -100, 1.1], [3, -124, 1]], "gold", null, -1); }
    l.body(0, 2, 27, 7, 0, "gold", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return v < 0 && Math.abs(u) < 0.42 ? null : d > 0.8 ? 2 : d > 0.5 ? 4 : 5; });
  } else if (o.slit) { // the air, coming apart at a seam that wasn't there
    l.body(0, 0, 8 + 20 * o.slit, 1.4 + 4 * o.slit, 0, "gold", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.8 ? 2 : d > 0.5 ? 4 : 5; });
    for (i = -3; i <= 3; i++) if (Math.abs(i) < 1 + 3 * o.slit) l.line([[i * 7, -6 - o.slit * 3], [i * 7 + 2, 6 + o.slit * 3]], "gold", 3);
  } else if (o.stitch != null) { // one stitch: up through the net and back into it
    var hgt = 56 - 6 * (o.stitch % 2);
    f.tube([[-6, 4, 5], [-3, -hgt * 0.5, 4], [5, -hgt, 0.8]], "bone", function (u, v, k, d) { return d % 11 < 1.2 && u < 0.8 ? k - 1 : k; }); f.ink();
    l.tube([[-22, 1, 1.4], [-15, -9 - o.stitch * 2, 1.4], [-6, -3, 1.4]], "gold", null, -1);
  } else if (o.burst != null) { // the present, opened too soon: petals of silk round a light
    var k1 = o.burst, r = 38 + 15 * k1;
    for (i = 0; i < 11; i++) { var a = i / 11 * 2 * PI + 0.3, c = Math.cos(a), z = Math.sin(a) * 1.35, r0 = r * (0.35 + 0.4 * k1);
      f.tube([[c * r0, z * r0, 5 * (1 - k1 * 0.6)], [c * r * 0.8, z * r * 0.8, 7 * (1 - k1 * 0.5)], [c * r + c * 4, z * r + 5 * k1, 1]], i % 3 ? "bone" : "rose", function (u, v, q) { return q + 1; }); }
    f.ink(true);
    l.body(0, 0, r * (0.72 - k1 * 0.12), r * (0.95 - 0.15 * k1), 0, "gold", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); var in0 = k1 > 0.3 ? k1 * 0.86 + 0.05 * Math.sin(Math.atan2(v, u) * 11) : 0; if (d < in0) return null; return clamp(Math.round(6 - (d - in0) / (1 - in0) * 3.4), 2, 5); });
    for (i = 0; i < 16; i++) { var a2 = hash(i, 3) * 2 * PI, q2 = r * (0.7 + 0.55 * hash(i, 5)); l.dot(Math.cos(a2) * q2, Math.sin(a2) * q2 * 1.3, "gold", 4); l.dot(Math.cos(a2) * q2 + 1, Math.sin(a2) * q2 * 1.3, "gold", 5); }
  } else if (o.present) present(f, 0, 0, 17, t, 0.18 * wave(t));
  else if (o.knot) { // what ties them together: a bow as old as they are
    var pull = o.knot - 1;
    [-1, 1].forEach(function (s) { var q = new Part(); q.tube([[s * 3, 0, 3], [s * 20, -13 + pull, 3.6], [s * 29, -1 + pull, 3.8], [s * 19, 9, 3.4], [s * 3, 1, 2.8]], "gold", function (u, v, k, d) { return d % 6 < 1.5 ? k - 1 : k; });
      q.tube([[s * 2, 3, 2.8], [s * 9, 17, 2.8], [s * (15 + pull), 33, 2.2]], "gold", function (u, v, k, d) { return d % 6 < 1.5 ? k - 1 : k; }); q.ink(); f.stamp(q); });
    f.body(0, 1, 6.5, 6.5, 0, "gold", 0, function (u, v, k) { return Math.abs(Math.sin(u * 6 + v * 3)) < 0.3 ? k - 1 : k; }); f.ink();
  } else if (o.net) { // 32 wide, the floor: two threads and what is crocheted between them
    s = o.net - 1; // its seed
    for (var x1 = -16; x1 < 16; x1++) {
      var p1 = ((x1 + 16) % 16) / 16, arc = Math.sin(p1 * PI);
      f.dot(x1, 0, "bone", 4); f.dot(x1, 1, "bone", 3); f.dot(x1, 2, "bone", 1);
      f.dot(x1, 3 + Math.round(9 * arc), "bone", 3); f.dot(x1, 4 + Math.round(9 * arc), "bone", 1);
      if (s) f.dot(x1, 3 + Math.round(4 * arc), "bone", 2); else if (Math.abs(p1 - 0.5) < 0.05) for (i = 3; i < 12; i++) f.dot(x1, i, "bone", 2);
    }
    [-16, 0].forEach(function (x) { f.body(x, 3, 1.8, 1.8, 0, "bone"); }); f.body(-8, 14, 1.6, 1.8, 0, "gold");
  } else if (o.shutter) { // a door 32 by 96, closed by her: hung from its top
    web(f, -15, 0, 14, 95, 11);
    for (i = 0; i < 96; i += 1) { [-14, -5, 5, 13].forEach(function (x, n) { f.dot(x + Math.round(wave(i / 60 + n * 0.3) * 1.4), i, "bone", 3); }); }
    for (i = 10; i < 96; i += 21) f.tube([[-15, i, 1.2], [0, i + 6, 1.3], [14, i, 1.2]], "bone", null, 0);
    f.body(0, 46, 6, 6, 0, "gold", 0, function (u, v, k) { return Math.abs(Math.sin(u * 6 + v * 3)) < 0.3 ? k - 1 : k; });
  }
  return L;
}
var frames = [{ chair: 1 }, { chair: -1 }];
[1, -1].forEach(function (s) { for (var i = 0; i < 4; i++) frames.push({ lamp: s, t: i / 4 }); });
frames = frames.concat([{ needle: 0.35 }, { needle: 0.75 }, { needle: 1 }, { slit: 0.2 }, { slit: 0.6 }, { slit: 1 }, { stitch: 0 }, { stitch: 1 }, { burst: 0 }, { burst: 0.4 }, { burst: 0.75 }, { burst: 1 }]);
for (var i = 0; i < 4; i++) frames.push({ present: 1, t: i / 4 });
frames.push({ knot: 1 }, { knot: 3 }, { net: 1 }, { net: 2 }, { shutter: 1 });
draw(frames, pose);

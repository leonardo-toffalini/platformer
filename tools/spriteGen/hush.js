// Hush, the Keeper: the giant bullfrog of the concepts (bullfrog.js), with joints, for libs/hush.lua. Faces right; he sits on the
// origin, or lies in the floor up to his eyes.
R.hide = ["#141f22", "#2b3f2a", "#4a6432", "#70883c", "#9cae54", "#d2da8c"];
R.throat = ["#4c3a3a", "#8c7a58", "#bcae78", "#dcd29c", "#f4eec4", "#ffffe8"];
R.lily = ["#4c2450", "#9a5a94", "#d894bc", "#f6c8dc", "#ffecf0", "#ffffff"];
R.leaf = ["#10252a", "#1e4436", "#336a40", "#559048", "#86b45a", "#c4dc8a"];
// warts and blotches, and moss where the rain falls
function hide(s, w, v, k, moss) {
  var gx = Math.floor(s / 13), gy = Math.floor(w / 11 + 40), dx = s - gx * 13 - 3 - hash(gx, gy) * 7, dy = w - (gy - 40) * 11 - 3 - hash(gy, gx) * 5, d = dx * dx + dy * dy, r = 2 + hash(gx + 3, gy) * 9;
  if (hash(gx, gy + 7) > 0.35) { if (d < r) return dx + dy < 0 ? k + 2 : k + 1; if (d < r + 7 && dx + dy > 0) return k - 1; }
  var b = Math.sin(s * 0.061 + 1.3) + Math.sin(w * 0.09 + s * 0.03) + Math.sin(s * 0.13 - w * 0.07);
  if (v < moss - 0.12 * b) { var h = hash(Math.floor(s / 2), Math.floor(w / 2)); return ["moss", clamp(k + (h > 0.7 ? 1 : h < 0.25 ? -1 : 0), 1, 4)]; }
  return b > 1.25 ? k - 1 : k;
}
R.red = ["#5a1030", "#a42a48", "#de5264", "#ff8488", "#ffb8ac", "#fff0e8"];
// breath: px; swell: 0..1, his throat; gape: 0..1.6; lid: 0..1; look: -1..1, where his pupil is; low: px his body sinks on its legs;
// pitch: his body tips (radians, nose down); ha, hx, hy: his head on its neck; hand, far: where the near and the far hand are;
// kick: 0 folded, 1 the hind legs stretched out behind him; claw: how the hands hang; dy: all of him is that far down;
// float: nothing under the floor; loll: 0..1, his tongue out on the floor
DEF = { lid: 0.3, hand: [38, -13], far: [84, -12] }; PHASE = { t: 1 };
function pose(o) {
  var L = {}, b = o.breath || 0, sw = o.swell || 0, g = o.gape || 0, low = o.low || 0, dy = o.dy || 0, pitch = o.pitch || 0, kick = o.kick || 0, i;
  var hand = o.hand || DEF.hand, farHand = o.far || DEF.far, lid = o.lid == null ? 0.3 : o.lid;
  function moved(list) { // turned and shifted by each [angle, px, py, dx, dy] in turn
    var p = new Part(); p.a = 0; list.forEach(function (m) { p.a += m[0]; });
    p.at = function (x, y) { list.forEach(function (m) { var c = Math.cos(m[0]), s = Math.sin(m[0]), ex = x - m[1], ey = y - m[2]; x = m[1] + ex * c - ey * s + m[3]; y = m[2] + ex * s + ey * c + m[4]; }); return [x, y]; };
    return p;
  }
  var TORSO = [pitch, -60, -30, 0, low + dy];
  function torso() { return moved([TORSO]); } function world() { return moved([[0, 0, 0, 0, dy]]); }
  function head() { return moved([[o.ha || 0, 14, -118, o.hx || 0, (o.hy || 0) - b * 0.8], TORSO]); }
  function hind() { return moved([[pitch * Math.min(1, kick * 2), -60, -30, 0, low * (0.45 + 0.55 * kick) + dy]]); }
  function done(p, soft) { if (o.float) p.cut(0); p.ink(soft); return p; }
  function toes(p, x, y, l, n, dim, a) { var c = Math.cos(a || 0), s = Math.sin(a || 0);
    function w(dx, dy) { return [x + dx * c - dy * s, y + dx * s + dy * c]; }
    for (var j = 0; j < n; j++) { var q = (j - (n - 1) / 2), wide = 1 + Math.abs(a || 0) * 0.9, m = w(l * 0.6, q * 1.6 * wide - 2), e = w(l + q * 9 / wide, q * 2 * wide - 1); p.limb([[x, y - 2, 5.5], [m[0], m[1], 4], [e[0], e[1], 4.4]], "hide", dim); } }
  function arm(p, sx, sy, h, dim, thick, l, n) {
    var s = torso().at(sx, sy); s = [s[0], s[1] - dy];
    var k = knee(s, h, 60, 36, 1);
    p.tube([[s[0], s[1], 24 * thick], [mix(s[0], k[0], 0.55) + 2, mix(s[1], k[1], 0.55), 21 * thick], [k[0], k[1], 17 * thick], [h[0], h[1], 12 * thick]], "hide", function (t, v, k, s) { if (dim) return k - 1; return Math.floor(s / 15) % 2 && Math.abs(v) < 0.5 ? k - 1 : hide(s, v * 20, v, k, -2); });
    toes(p, h[0] + 2, h[1] + 10, l, n, dim, o.claw || 0);
  }
  var af = L.armFar = world(); arm(af, 66, -88, farHand, 1, 0.76, 34, 3); done(af);
  // a hind leg folds under him, or stretches out behind: hip, knee, heel and toes glide between the two
  function hindLeg(p, dim, dx) {
    function m(a, c) { return a.map(function (v, i) { return v + (c[i] - v) * kick; }); }
    var hip = m([-82, -52, 58, 47], [-104, -44, 64, 35]), rot = mix(-0.25, 0.42 - 0.9, kick);
    if (!dim) p.body(hip[0] + dx, hip[1], hip[2], hip[3], rot, "hide", 0.1, function (u, v, k) { return hide(u * 58 + 200, v * 47, v, k, -0.55); });
    var q = [m([-124, -20, 16], [-148, -26, 22]), m([-100, -12, 14], [-184, -4, 16]), m([-50, -9, 9], [-212, 18, 11]), m([-8, -7, 7], [-236, 34, 8])].map(function (a) { return [a[0] + dx, a[1], a[2]]; });
    p.tube(q, "hide", function (t, v, k, s) { return (Math.floor(s / 13) % 2 && v < 0.2 ? k - 1 : k) - dim; });
    toes(p, q[3][0], q[3][1] + 4, 50, 4, dim, kick * 2.5);
  }
  var ff = L.footFar = hind(); if (kick > 0.05) hindLeg(ff, 1, 22); else toes(ff, -20, -3 - low * 0.45, 62, 3, 1); done(ff);
  var bd = L.body = torso(), q = [[-112, -50 - low * 0.35, 44], [-78, -80 - b * 0.6, 64], [-22, -102 - b, 76], [34, -112 - b, 70], [58, -118 - b, 56]];
  bd.tube(q, "hide", function (t, v, k, s) { if (v > 0.45 && t > 0.62) return ["throat", clamp(k + 1, 0, 3)]; return hide(s, v * 66, v, k, -0.52); }); if (!kick) bd.cut(dy); done(bd);
  var hy = -g * 6;
  if (sw > 0.05) { var sc = L.sac = head(), r = 26 + sw * 44, cx = 84 + sw * 26, cy = -92 + sw * 22 - low * 0.5; // thin skin stretched over many lights
    sc.body(cx, cy, r * 1.1, r, 0, "glow", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v), z = 0; for (i = 0; i < 9; i++) { var x = (hash(i, 1) - 0.5) * 1.25, y = (hash(i, 2) - 0.45) * 1.2 + 0.05 * wave((o.t || 0) + i * 0.3), e = Math.sqrt((u - x) * (u - x) + (v - y) * (v - y)) * r; z = Math.max(z, 1 - e / (7 + hash(i, 3) * 5)); }
      if (d > 0.93) return ["throat", 1]; var vein = Math.abs(Math.sin(u * 5 + Math.sin(v * 6) * 1.2) + Math.sin(v * 4.4 + u * 2)) < 0.09; if (z > 0.55) return 5; if (z > 0.15) return 4; if (vein) return ["throat", 1]; return clamp(Math.round(0.6 + sw * 1.6 + (1 - d) * 1.6 - v * 0.5), 0, 3); }); sc.cut(dy); done(sc); }
  var jw = L.jaw = head(); jw.tube([[22, -112 + hy, 32], [70, -108 + hy + g * 16, 27 + b * 0.5], [112, -113 + hy + g * 26, 22], [140, -119 + hy + g * 31, 16]], "throat", function (t, v, k, s) { return s % 17 < 1.5 && v > 0.1 ? k - 1 : hash(Math.floor(s / 2), Math.floor((v + 1) * 11)) > 0.9 ? k - 1 : k; }); done(jw);
  if (g > 0.12) { // the inside of his mouth, and the tongue lying in it
    var m2 = L.tongue = head(); m2.keep = true;
    m2.tube([[40, -122 + hy, 13], [90, -122 + hy + g * 7, 15 * g + 2], [134, -124 + hy + g * 13, 9 * g + 1]], "red", function (t, v) { return t < 0.45 && g > 0.6 ? ["glow", v > -0.2 ? 1 : 0] : 0; });
    if (g > 0.4) m2.tube([[52, -112 + hy + g * 8, 7], [90, -114 + hy + g * 15, 8], [122, -116 + hy + g * 21, 6]], "red", function (t, v, k) { return Math.abs(v) < 0.12 ? k : k + 1; });
    done(m2);
  }
  if (o.loll > 0.1) { var tl = L.loll = world(), M = head().at(128, -106), y1 = -7; tl.keep = true; M[1] -= dy;
    tl.tube([[M[0] - 30, M[1], 10], [M[0] + 8, M[1] + 2, 10], [M[0] + 22 * o.loll, mix(M[1], y1, 0.55 * o.loll), 9], [M[0] + 34 * o.loll, mix(M[1], y1, o.loll), 8], [M[0] + 66 * o.loll, mix(M[1], y1 + 1, o.loll), 7]], "red", function (t, v, k) { return v < -0.35 && v > -0.6 ? 5 : Math.abs(v - 0.05) < 0.1 ? k - 1 : k; }); done(tl); }
  var hd = L.head = head();
  hd.tube([[4, -136 + hy, 50], [50, -152 + hy, 45], [96, -148 + hy, 36], [128, -142 + hy, 28], [141, -139 + hy, 23]], "hide", function (t, v, k, s) { if (v > 0.6 && t > 0.24) return v > 0.8 ? 0 : k; return hide(s + 40, v * 46, v, k, t < 0.35 ? -0.4 : -2); });
  hd.body(36, -132 + hy, 17, 17, 0, "hide", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v); return d > 0.86 ? 0 : d > 0.68 ? k + 1 : d < 0.3 ? k + 2 : 1; }); // the ear
  hd.limb([[60, -166 + hy, 4], [34, -160 + hy, 5], [17, -142 + hy, 5], [16, -122 + hy, 4]], "hide", -1); hd.limb([[152, -151 + hy, 1.2], [155, -149 + hy, 1]], "ink", 0); done(hd);
  var ey = L.eye = head(); ey.body(80, -186 + hy, 23, 20, -0.1, "hide", 0, function (u, v, k) { return hash(Math.round(u * 9), Math.round(v * 9)) > 0.84 ? k + 1 : k; }); done(ey);
  var look = (o.look || 0) * 0.28;
  if (lid < 0.97) { ey.keep = true; ey.body(84, -184 + hy, 15, 12.5, 0, "amber", 0, function (u, v, k) { var w = u * u + v * v, edge = -1 + lid * 2 + u * 0.3 * (o.mad || 0); if (v < edge) return ["hide", v > edge - 0.17 ? 0 : 3]; if (w > 0.84) return 0; if (u < -0.3 && u > -0.55 && v < -0.18 && v > -0.6) return 5; if (Math.pow((u - look) / 0.62, 2) + Math.pow((v - 0.05) / 0.34, 2) < 1) return 0; return w > 0.55 ? 2 : 3; }); }
  else ey.limb([[70, -181 + hy, 1], [84, -177 + hy, 1], [98, -181 + hy, 1]], "hide", 2);
  if (o.float) ey.cut(0);
  var cr = L.crown = head(), sway = o.sway || 0; // a lily pad, notched and veined, with its flower
  cr.limb([[-14, -176 + hy, 2], [-34 - sway * 4, -160 + hy, 1.8], [-42 - sway * 12, -136 + hy, 1.4]], "leaf"); cr.body(32, -199 + hy, 50, 10.5, -0.12 + sway * 0.05, "leaf", 0, function (u, v, k) { if (u > 0.55 && Math.abs(v + 0.2) < (u - 0.55) * 0.7) return null; if (v > 0.55) return 0; var a = Math.atan2(v * 0.8, u + 0.25) * 2.6; return Math.abs(a - Math.round(a)) < 0.07 ? k + 1 : k; }); done(cr);
  [[-1.45, 14, 1], [1.45, 14, 1], [-1.0, 20, 0], [1.0, 20, 0], [-0.55, 23, 0], [0.55, 23, 0], [0, 24, -1], [-0.28, 18, -1], [0.3, 18, -1]].forEach(function (z) { var pt = head(), a = z[0] - PI / 2 - sway * 0.12, x = 12 - sway * 2 + Math.cos(a) * z[1] * 0.55, y = -206 + hy + Math.sin(a) * z[1] * 0.5; pt.body(x, y, z[1] * 0.52, 4.6, a, "lily", 0, function (u, v, k) { return u > 0.75 ? 2 : k + 1 - Math.max(0, z[2]); }); done(pt, true); cr.stamp(pt); });
  var yk = head(); yk.body(12 - sway * 2, -209 + hy, 4, 3.4, 0, "amber", 0, function (u, v, k) { return k + 1; }); done(yk, true); cr.stamp(yk);
  var hn = L.haunch = hind(); hindLeg(hn, 0, 0); if (!kick) hn.cut(dy); done(hn);
  var ar = L.arm = world(); arm(ar, 14, -92 - b * 0.5, hand, 0, 1, 40, 4); done(ar);
  return L;
}
var F = [], IN = { float: true, lid: 1 };
function put(o) { F.push(o); }
seq(4, function (t, i) { put({ float: true, dy: [150, 150.6, 150, 149][i], lid: [1, 0.6, 0.25, 0.35][i], look: [0, 0, 0.6, -0.4][i], sway: [0, 0.3, 0, -0.3][i] }); }); // afloat
put({ float: true, dy: 149, lid: 0.3, breath: 2 }); put({ float: true, dy: 60, lid: 0.15, breath: 6, sway: 1, ha: -0.05 }); put({ float: true, dy: 0, lid: 0.3, breath: 3, low: 0, sway: -0.4 }); // rises
seq(6, function (t, i) { put({ breath: 2.5 + wave(t) * 3, low: 1.5 - wave(t) * 1.5, ha: 0.012 * wave(t - 0.15), lid: i === 4 ? 1 : 0.3, sway: 0.5 * wave(t - 0.25), look: [0, 0.3, 0.3, 0.2, 0, 0][i] }); }); // sits
seq(4, function (t, i) { put({ swell: [0.2, 0.6, 0.95, 1.08][i], breath: [3, 6, 8, 8][i], lid: [0.4, 0.2, 0.1, 0.05][i], ha: [0.03, -0.05, -0.12, -0.15][i], low: [6, 2, 0, 0][i], t: t, sway: -0.3 * i }); }); // swells
seq(4, function (t, i) { var w = wave(t); put({ breath: 3 + 6 * w, low: 14 - 4 * w, ha: 0.1 - 0.03 * w, hy: 6 - 3 * w, gape: 0.3 + 0.14 * w, lid: 0.55, sway: 0.5 * wave(t - 0.2), look: -0.3 }); }); // out of breath
put({ low: 8, ha: -0.02, lid: 0.4, mad: 1 }); put({ low: 30, pitch: 0.03, ha: 0.06, hx: -20, hy: 4, gape: 0.2, lid: 0.5, look: 0.7, mad: 1, sway: -0.6 }); // draws his head in
put({ low: 26, pitch: 0.08, hx: 20, ha: 0.12, gape: 1, lid: 0.7, mad: 1, sway: 1.6 }); put({ low: 24, pitch: 0.06, hx: 12, ha: 0.1, gape: 0.9, lid: 0.55, mad: 1, sway: 0.8 }); // the lash
put({ low: 0, pitch: -0.08, ha: -0.1, lid: 0.25 }); put({ low: -6, pitch: -0.24, ha: -0.26, hy: -6, gape: 0.35, lid: 0.15, look: 0.4, mad: 1, sway: -1, breath: 6, hand: [48, -22], far: [92, -30] }); // rears
put({ low: 0, pitch: -0.14, ha: -0.4, gape: 1.1, lid: 0.3, mad: 1, sway: -1.6, hand: [50, -20], far: [96, -24] }); put({ low: 12, pitch: 0.02, ha: 0, hx: 16, gape: 1.2, lid: 0.5, mad: 1, sway: 1 }); put({ low: 28, pitch: 0.1, ha: 0.26, hx: 18, hy: 4, gape: 0.8, lid: 0.6, mad: 1, sway: 1.8 }); // the swipe
put({ low: 14, lid: 0.4, mad: 0.5 }); put({ low: 50, pitch: 0.05, ha: -0.12, hy: 10, lid: 0.45, look: 0.6, mad: 1, breath: -3, sway: 1 }); // crouches
put({ pitch: -0.42, ha: 0.1, kick: 1, hand: [66, -30], far: [104, -38], claw: 0.9, lid: 0.35, mad: 1, sway: 1.6 }); put({ pitch: -0.06, ha: 0.02, kick: 0.7, hand: [76, -28], far: [112, -36], claw: 0.7, lid: 0.3, breath: 5, sway: 0 }); put({ pitch: 0.2, ha: -0.12, kick: 0.45, hand: [104, 4], far: [138, 2], claw: 0.4, lid: 0.25, mad: 1, sway: -1.8 }); // leaps
put({ low: 54, pitch: 0.06, ha: 0.06, hy: 12, lid: 0.8, gape: 0.2, breath: 4, hand: [58, -11], far: [104, -10], sway: 2 }); put({ low: 20, ha: 0.05, lid: 0.5, sway: -0.8, hand: [46, -13], far: [92, -12] }); // lands
put({ gape: 0.3, low: 4, ha: -0.04, lid: 0.3 }); put({ gape: 1.5, low: 14, pitch: 0.05, ha: -0.12, hx: 10, breath: 9, lid: 0.05, look: 1, sway: 1.2 }); // opens wide
seq(2, function (t, i) { put({ gape: 1.5 + 0.12 * i, low: 14 - 2 * i, pitch: 0.05, ha: -0.12 - 0.02 * i, hx: 10 + 3 * i, breath: 9 + 3 * i, lid: 0.05, look: 1, sway: 1.2 + i * 0.6 }); }); // and draws it all in
put({ gape: 0.9, low: 18, pitch: 0.08, hx: 24, ha: 0.02, lid: 0.7, breath: 8, mad: 1 }); put({ gape: 0, low: 24, pitch: 0.1, hx: 30, ha: 0.08, lid: 1, breath: 3, swell: 0.12, sway: 1.5 }); // snaps shut
seq(4, function (t, i) { var w = wave(t); put({ low: 42 - 2 * w, pitch: 0.04, ha: 0.24 + 0.015 * w, hx: 8, hy: 14 - w, gape: 0.42 + 0.08 * w, loll: 1, breath: 2 + 4 * w, lid: 0.8 - 0.08 * w, look: wave(t * 1) * 0.8, hand: [86, -9], far: [128, -9], sway: 1.2 + 0.4 * w }); }); // thrown over
put({ swell: 1.05, breath: 8, lid: 0.1, ha: -0.15, t: 0.75 }); put({ gape: 1.5, breath: 5, ha: -0.36, hy: -4, hx: -4, low: 2, pitch: -0.05, lid: 0.55, sway: -1.6 }); put({ gape: 1.2, breath: 2, ha: -0.3, hy: -2, low: 4, pitch: -0.03, lid: 0.85, sway: -0.8 }); // lets go
seq(4, function (t, i) { var w = wave(t); put({ low: 14 - 2 * w, ha: 0.12, hy: 8, breath: 1 + 3 * w, lid: 1, sway: 0.5 * wave(t - 0.2) }); }); // at rest
draw(F, pose);

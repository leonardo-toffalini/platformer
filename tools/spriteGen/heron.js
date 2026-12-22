// The blue heron: still so long that moss grew on her legs, with a light behind her breast plumes. Faces right; the water is
// at the origin, and for "bill stuck", which is only her head and neck from above, the tip of the bill.
R.slate = ["#121830", "#26344e", "#42566e", "#6a8294", "#9cb2b8", "#dce8de"];
R.night = ["#0c1024", "#181e38", "#2a3452", "#46567a", "#7488a4", "#b4c8d0"];
R.white = ["#445068", "#76869a", "#a2b2ba", "#c6d2ce", "#e4e8dc", "#fafaf0"];
R.bill = ["#4e2a1c", "#9a5a20", "#d8922c", "#f6c04a", "#ffe28c", "#fff8d0"];
R.shank = ["#241c26", "#4a3c36", "#766248", "#a28a60", "#ccb688", "#f0e0b8"];
R.plume = ["#6e5a56", "#a08a78", "#c6b094", "#dccaa8", "#ece0c2", "#fbf4dc"];
// one feather in place: a dark rim, a pale shaft
function feather(p, x, y, a, len, w, ramp, dim) { p.body(x + Math.cos(a) * len / 2, y + Math.sin(a) * len / 2, len / 2, w, a, ramp, 0.12, function (u, v, k) { if (u * u + v * v > 0.8 && u > -0.55) return 0; if (Math.abs(v) < 0.09 && u < 0.7) return k + 1 - dim; return ((u * 9 + Math.abs(v) * 3 + 30) % 1 < 0.2 ? k - 1 : k) - dim; }); }
// neck: points [x, y, r]; head: x, y, angle; gape; foot, foot2: where each leg stands [x, up]; breath; wing 0..1 open and beat
function pose(o) {
  var L = {}, b = o.breath || 0, i, j, h = o.head, w = o.wing || 0, dy = o.dy || 0; function part() { return turned(0, 0, 0, 0, dy - b); }
  function leg(p, hip, f, bend, dim) { var hp = [hip[0], hip[1] + dy - b], ft = [f[0], -f[1]], k = knee(hp, ft, 92, 112, bend);
    p.tube([[hp[0], hp[1] - 24, 25], [mix(hp[0], k[0], 0.45), mix(hp[1], k[1], 0.45), 13], [k[0], k[1] - 6, 8]], "shank", function (t, v, q, s) { return t < 0.35 ? ["white", clamp(q - dim, 0, 4)] : s % 8 < 1.5 ? q - 1 - dim : q - dim; }); p.body(k[0], k[1], 11, 12, 0, "shank", 0, function (u, v, q) { return q - dim; });
    p.tube([[k[0], k[1], 8], [mix(k[0], ft[0], 0.5), mix(k[1], ft[1], 0.5), 7], [ft[0], ft[1], 8]], "shank", function (t, v, q, s) { var m = hash(Math.floor(s / 4), Math.floor((v + 1) * 3)); if (t > 0.42 + m * 0.3) return ["moss", clamp(q + (m > 0.6 ? 1 : 0) - dim, 0, 4)]; return s % 9 < 1.5 ? q - 1 - dim : q - dim; });
    for (var j = 0; j < 9; j++) { var t = 0.55 + j * 0.05, sd = j % 2 ? 1 : -1; p.limb([[mix(k[0], ft[0], t) + sd * 7, mix(k[1], ft[1], t), 2.6], [mix(k[0], ft[0], t) + sd * (10 + hash(j, 3) * 4), mix(k[1], ft[1], t) + 7 + hash(j, 5) * 9, 0.9]], "moss", dim); } }
  function openWing(p, x, y, dim, beat) { // spread and lifted: long dark flight feathers, then two rows of coverts over them
    for (i = 0; i < 13; i++) { var a = mix(-3.35, -2.0, i / 12) + beat * (1 - i / 26), r = 186 - Math.abs(i - 7) * 6; feather(p, x + Math.cos(a) * 55, y + Math.sin(a) * 50, a, r * (0.5 + 0.5 * w), 13, "night", dim); }
    for (i = 0; i < 12; i++) { a = mix(-3.4, -1.85, i / 11) + beat * 0.8; feather(p, x + Math.cos(a) * 28, y + Math.sin(a) * 26, a, 112 * (0.6 + 0.4 * w), 13, "slate", dim); }
    for (i = 0; i < 10; i++) { a = mix(-3.5, -1.6, i / 9) + beat * 0.6; feather(p, x, y, a, 76, 13, "slate", dim - 1); } p.body(x + 6, y + 12, 34, 26, -0.6, "slate", 0, function (u, v, k) { return k - dim; }); }
  if (!o.only) {
    if (w) { var wf = L.wingFar = part(); openWing(wf, 118, -380, 1, (o.beat || 0) - 0.12 + 0.5); wf.ink(); }
    var lf = L.legFar = new Part(); leg(lf, [-28, -205], o.foot2 || [-58, 0], -1, 1); if (dy === 0 || true) lf.cut(1); lf.ink();
    var tl = L.tail = part(); for (i = 0; i < 6; i++) feather(tl, -130 + i * 6, -232 + i * 4 - 10, 2.42 - i * 0.07, 118, 12, "night", 0); tl.ink();
    var bd = L.body = part(); bd.tube([[-120, -232, 26], [-60, -262, 52], [20, -285, 72], [100, -306, 74], [160, -322, 54]], "white", function (t, v, k, s) { return v < -0.1 ? ["slate", clamp(k - ((s + Math.abs((v * 30 + 300) % 12 - 6) * 1.3) % 15 < 1.7 ? 1 : 0), 0, 4)] : (s * 0.8 + v * 40 + 400) % 13 < 1.6 ? k - 1 : k; }); bd.ink();
  }
  var nk = L.neck = part(), q = o.neck; // soft white, a double row of dashes down the front
  nk.tube(q, "white", function (t, v, k, s) { var d = Math.abs(v - 0.42), e = Math.abs(v - 0.02); if (s > 45 && d < 0.13 && s % 15 < 9 || s > 45 && e < 0.1 && (s + 7) % 15 < 8) return ["night", 1]; var f = (s + Math.abs(v) * 9 + Math.floor((v + 1) * 6) * 5) % 12; return f < 1.4 ? k - 1 : k; }); nk.ink();
  function hp() { return turned(h[2], 0, 0, h[0], h[1] + dy - b); }
  var bl = L.bill = hp(), g = o.gape || 0; bl.keep = true;
  bl.tube([[24, 9, 11], [80, 10 + g * 9, 7.5], [140, 9 + g * 20, 3.6], [186, 6 + g * 28, 1]], "bill", function (t, v, k) { return k - 1; }); bl.ink(); var up = hp(); up.tube([[24, -2, 14], [80, 1, 10], [140, 4 - g * 2, 5], [192, 6 - g * 4, 1]], "bill", function (t, v, k, s) { if (v > 0.72) return 0; if (Math.abs(v + 0.05) < 0.09 && t > 0.1 && t < 0.42) return 0; return s % 23 < 1.2 && v > 0.1 ? k - 1 : k; }); up.ink(); bl.stamp(up);
  var hd = L.head = hp(); hd.body(2, 0, 46, 27, 0, "white", 0.16, function (u, v, k) { if (v < -0.42 + u * 0.25 && u < 0.86) return ["night", clamp(k, 1, 4)]; return hash(Math.round(u * 22), Math.round(v * 9)) > 0.9 ? k - 1 : k; }); hd.limb([[22, -4, 5], [40, 0, 4]], "bill", 0); hd.ink();
  var ey = L.eye = hp(); ey.eye(18, -4, 9.5, "bill", 0.35, 0, o.lid || 0, 0, "white"); if (!o.lid) ey.limb([[4, -13, 2], [30, -10, 1.6]], "night", 1);
  var cr = L.crest = hp(), t0 = o.t || 0, bk = o.crest || 0; [[-15, 0], [-5, 0.3]].forEach(function (z, n) { cr.tube([[4 - n * 6, -18 + n * 8, 7], [-48, -26 + n * 14 - bk * 16 + wave(t0 + z[1]) * 2, 6], [-104, -20 + n * 24 - bk * 40 + wave(t0 + z[1] + 0.15) * 5, 4], [-150 + n * 20, -4 + n * 34 - bk * 62 + wave(t0 + z[1] + 0.3) * 8, 1]], "night", function (t, v, k, s) { return v < -0.3 ? k + 1 : k; }); }); cr.ink();
  if (o.only) return L;
  var gl = L.glow = part(); gl.keep = true; gl.body(192, -262, 40, 52, 0.1, "glow", 0, function (u, v, k) { return clamp(Math.round(4.8 - Math.sqrt(u * u + v * v) * 4 + 0.4 * wave(t0)), 0, 5); });
  var pl = L.plumes = part(); for (j = 0; j < 2; j++) for (i = 0; i < 15; i++) { var x = 138 + i * 7.6 + j * 3, y = -330 + Math.abs(i - 7) * -1.5 + j * 14 - (i < 4 ? (4 - i) * -6 : 0), l = 128 + hash(i, j + 2) * 52 - Math.abs(i - 8) * 7, s0 = wave(t0 + i * 0.07 + j * 0.3) * 5 + (o.blow || 0) * 40, lit = 1 - Math.abs(i - 7.5) / 5; // long loose plumes with the light coming through
      pl.tube([[x, y, 5.5], [x + s0 * 0.3 + 1, y + l * 0.45, 5.2], [x + s0 * 0.7 - 1, y + l * 0.78, 3.8], [x + s0 - 2, y + l, 0.8]], "plume", (function (lit) { return function (t, v, k, s) { if (Math.abs(v) > 0.8 || t > 0.98) return t < 0.97 ? 0 : k; if (lit > 0.1 && t > 0.3 && t < 0.9 && Math.abs(v) < lit * 0.9) return ["glow", clamp(Math.round(2.2 + lit * 2.6 - Math.abs(t - 0.6) * 3), 2, 5)]; return (s + Math.abs(v) * 5) % 7 < 1.3 ? k - 1 : k + 1; }; })(lit)); }
    pl.ink(true);
  var ln = L.legNear = new Part(); leg(ln, [48, -202], o.foot || [50, 0], -1, 0); ln.cut(1); ln.ink();
  var wg = L.wing = part();
  if (w) openWing(wg, 92, -368, 0, o.beat || 0);
  else { // folded: rows of feathers like shingles, the tail end first, darker and longer toward it
    for (j = 11; j >= 0; j--) { var c = j / 11, n = Math.round(mix(5, 3, c)); for (i = n; i >= 0; i--) { var fx = mix(142, -118, c) + (i % 2) * 5 - i * 4, fy = mix(-388, -286, c * c * 0.4 + c * 0.6) + i * mix(24, 15, c) + wave(t0) * 0.6, a = mix(2.5, 2.62, c) + i * -0.02; feather(wg, fx, fy, a, mix(62, 104, c), mix(14, 11, c), c > 0.62 ? "night" : "slate", i === 0 && c < 0.6 ? -1 : i > 3 ? 1 : 0); } }
    [[150, -290, 1.95], [164, -308, 1.95], [174, -328, 1.98], [180, -350, 2.02], [180, -372, 2.08], [172, -392, 2.16]].forEach(function (f) { feather(wg, f[0] - 12, f[1], f[2], 62, 15, "night", -1); }); } // the dark shoulder
  wg.ink(); return L;
}
function stand(t) { return { t: t, breath: 1.5 + wave(t) * 1.5, neck: [[142, -326, 50], [206, -322, 48], [252, -346, 41], [256, -402, 32], [216, -450, 27], [184, -492, 25], [196, -530, 25], [226, -538, 25]], head: [258, -540, 0.07 + wave(t) * 0.01] }; }
function add(o, m) { for (var k in m) o[k] = m[k]; return o; }
var fold = [[142, -326, 50], [204, -326, 47], [240, -356, 39], [214, -398, 32], [150, -424, 27], [136, -462, 25], [168, -486, 25], [196, -488, 25]];
draw(seq(4, function (t, i) { return add(stand(t), i === 3 ? { lid: 0.5 } : {}); }).concat(
  [{ t: 0.2, neck: [[142, -326, 50], [206, -324, 47], [250, -352, 40], [240, -404, 32], [184, -440, 27], [160, -478, 25], [184, -510, 25], [212, -514, 25]], head: [242, -515, 0.16] }, { t: 0.3, neck: fold, head: [226, -488, 0.26], breath: 2 }],
  [{ t: 0.5, neck: [[142, -326, 50], [214, -338, 44], [284, -330, 35], [330, -288, 28], [346, -246, 26]], head: [354, -222, 1.12], crest: 0.9, gape: 0.35, blow: -0.5, dy: 4 }, { t: 0.6, neck: [[142, -326, 50], [218, -326, 44], [290, -304, 35], [334, -246, 28], [350, -206, 26]], head: [358, -184, 1.2], crest: 1.1, blow: -0.8, dy: 8 }],
  seq(4, function (t, i) { return add(stand(t), { foot: [[54, 0], [66, 34], [100, 46], [112, 0]][i], foot2: [[-58, 0], [-58, 0], [-52, 0], [-46, 0]][i], dy: [0, -3, -2, 4][i], blow: [0, -0.2, -0.3, 0.2][i] }); }),
  seq(4, function (t, i) { return { t: t, neck: fold, head: [226, -488, 0.12], gape: 0.8, wing: 1, beat: [-0.05, 0.12, -0.3, -0.55][i] * 1, breath: [0, 2, 5, 3][i], crest: 0.4, blow: [0.1, 0.3, 0.5, 0.3][i] }; }),
  seq(2, function (t, i) { return { only: true, t: t, neck: [[400 + i * 8, -640, 52], [340 + i * 6, -500, 46], [276 + i * 3, -370, 38], [206, -248, 31], [158, -172, 27]], head: [134, -138, 2.36], crest: i ? 0.25 : 0.1 }; })), pose);

// The blue heron: still so long that moss grew on her legs, with a light behind her breast plumes. Faces right; the water is
// at the origin. Every move is a sprite of its own, NAME, and always draws the whole bird: see MOVES at the end.
R.slate = ["#121830", "#26344e", "#42566e", "#6a8294", "#9cb2b8", "#dce8de"];
R.night = ["#0c1024", "#181e38", "#2a3452", "#46567a", "#7488a4", "#b4c8d0"];
R.white = ["#445068", "#76869a", "#a2b2ba", "#c6d2ce", "#e4e8dc", "#fafaf0"];
R.bill = ["#4e2a1c", "#9a5a20", "#d8922c", "#f6c04a", "#ffe28c", "#fff8d0"];
R.shank = ["#241c26", "#4a3c36", "#766248", "#a28a60", "#ccb688", "#f0e0b8"];
R.plume = ["#6e5a56", "#a08a78", "#c6b094", "#dccaa8", "#ece0c2", "#fbf4dc"];
// Z: how big she is drawn. GRAND: the guardian in the game (heron-boss.js), with the night sky in her wings
var Z = 1, GRAND = false;
R.sky = ["#0a0a24", "#141640", "#20245c", "#343a80", "#5a62ac", "#a4b4ec"];
R.star = ["#5a62ac", "#8c9ce0", "#b8c8f8", "#dce8ff", "#f4faff", "#ffffff"];
// one feather in place: a dark rim, a pale shaft. sky: a number for the stars in it
function feather(p, x, y, a, len, w, ramp, dim, sky) { if (GRAND && sky !== undefined) { p.body(x + Math.cos(a) * len / 2, y + Math.sin(a) * len / 2, len / 2, w, a, "sky", 0.12, function (u, v, k) { if (u * u + v * v > 0.8 && u > -0.55) return 0; var h = hash(Math.round(u * 22) + sky * 31, Math.round(v * 4)); if (h > 0.985) return ["star", 5]; if (h > 0.955) return ["star", 2]; return clamp((u < 0.1 ? 3 : 2) - (Math.abs(v) > 0.5 ? 1 : 0) - dim, 0, 4); }); return; }
  p.body(x + Math.cos(a) * len / 2, y + Math.sin(a) * len / 2, len / 2, w, a, ramp, 0.12, function (u, v, k) { if (u * u + v * v > 0.8 && u > -0.55) return 0; if (Math.abs(v) < 0.09 && u < 0.7) return k + 1 - dim; return ((u * 9 + Math.abs(v) * 3 + 30) % 1 < 0.2 ? k - 1 : k) - dim; }); }
// neck: points [x, y, r]; head: x, y, angle, true if it stays put while the body moves; gape; foot, foot2: where each leg
// stands [x, up, how its lifted toes point]; tilt, dx, dy: the body's lean and shift; fly: the feet are carried along with it;
// wing, wing2: an open wing, near and far: joints s, e, w and the way its feathers point at body, wrist and tip (a), size k
function pose(o) {
  var L = {}, b = o.breath || 0, i, j, h = o.head, w = o.wing, dy = o.dy || 0, tilt = o.tilt || 0; function part() { return turned(tilt, 0, -230, o.dx || 0, dy - b); }
  function own() { return Z === 1 ? part() : big(turned(tilt, 0, -230 * Z, (o.dx || 0) * Z, (dy - b) * Z), Z); }
  function plain() { return Z === 1 ? new Part() : big(new Part(), Z); }
  function leg(p, hip, f, bend, dim) { var hp = part().at(hip[0], hip[1]), ft = o.fly ? part().at(f[0], -f[1]) : [f[0], -f[1]], ta = f[2] === undefined ? null : f[2] + (o.fly ? tilt : 0), k = knee(hp, ft, 92, 112, bend);
    p.tube([o.fly ? [hp[0], hp[1], 24] : [hp[0], hp[1] - 24, 25], [mix(hp[0], k[0], 0.45), mix(hp[1], k[1], 0.45), 13], [k[0], k[1] - 6, 8]], "shank", function (t, v, q, s) { return t < 0.35 ? ["white", clamp(q - dim, 0, 4)] : s % 8 < 1.5 ? q - 1 - dim : q - dim; }); p.body(k[0], k[1], 11, 12, 0, "shank", 0, function (u, v, q) { return q - dim; });
    p.tube([[k[0], k[1], 8], [mix(k[0], ft[0], 0.5), mix(k[1], ft[1], 0.5), 7], [ft[0], ft[1], 8]], "shank", function (t, v, q, s) { var m = hash(Math.floor(s / 4), Math.floor((v + 1) * 3)); if (t > 0.42 + m * 0.3) return ["moss", clamp(q + (m > 0.6 ? 1 : 0) - dim, 0, 4)]; return s % 9 < 1.5 ? q - 1 - dim : q - dim; });
    if (ta !== null) [[2.6, 26], [-0.42, 50], [0.42, 48], [0, 60]].forEach(function (z) { var a = ta + z[0], c = Math.cos(a), n = Math.sin(a), l = z[1] * (f[3] === undefined ? 1 : f[3]); if (l < 8) return; // toes, and a claw on each
      p.limb([[ft[0], ft[1], 6], [ft[0] + c * l * 0.5, ft[1] + n * l * 0.5 - 3, 5], [ft[0] + c * l, ft[1] + n * l, 3.4]], "shank", dim); p.limb([[ft[0] + c * l, ft[1] + n * l, 3], [ft[0] + c * (l + 14), ft[1] + n * (l + 14) + 5, 0.8]], "night", 0); });
    for (var j = 0; j < 9; j++) { var t = 0.55 + j * 0.05, sd = j % 2 ? 1 : -1; p.limb([[mix(k[0], ft[0], t) + sd * 7, mix(k[1], ft[1], t), 2.6], [mix(k[0], ft[0], t) + sd * (10 + hash(j, 3) * 4), mix(k[1], ft[1], t) + 7 + hash(j, 5) * 9, 0.9]], "moss", dim); }
    if (GRAND) [[0.5, 9, 0], [0.68, -9, 2]].forEach(function (z) { var x = mix(k[0], ft[0], z[0]) + z[1], y = mix(k[1], ft[1], z[0]); for (var j = 0; j < 5; j++) p.body(x + Math.cos(j * 1.26 + z[2]) * 4.5, y + Math.sin(j * 1.26 + z[2]) * 4, 3.4, 2.4, j * 1.26 + z[2], "star", 0, function (u, v, k) { return clamp(k + 1 - dim * 2, 0, 5); }); p.dot(x, y, "glow", 4); }); } // it has flowered
  function openWing(p, g, dim) { // flight feathers from the wrist and the forearm, two rows of coverts over them, then the arm
    var S = g.s || [128, -352], E = g.e, F = g.w, a = g.a, z = g.k || 1;
    function row(n, f, len, wid, ramp, up) { for (var i = n; i >= 0; i--) { var t = i / n, u = Math.min(1, t * 1.7), x, y, d; // t: from the body to the tip of the wing
      if (u < 0.5) { x = mix(S[0], E[0], u * 2); y = mix(S[1], E[1], u * 2); } else { x = mix(E[0], F[0], u * 2 - 1); y = mix(E[1], F[1], u * 2 - 1); }
      d = t < 0.59 ? mix(a[0], a[1], t / 0.59) : mix(a[1], a[2], (t - 0.59) / 0.41);
      feather(p, x, y, d, len * z * f(t), wid, ramp, dim - (up && i % 3 === 0 ? 1 : 0), up ? undefined : i + (wid > 12 ? 0 : 40)); } }
    row(20, function (t) { return 0.62 + 0.42 * Math.sin(Math.min(1, t * 1.12) * 1.75); }, 196, 13, "night"); row(18, function (t) { return 0.75 + 0.3 * Math.sin(t * 1.9); }, 112, 12, "slate"); row(15, function (t) { return 0.8 + 0.2 * Math.sin(t * 2); }, 66, 11, "slate", true);
    p.tube([[S[0], S[1], 27], [mix(S[0], E[0], 0.6), mix(S[1], E[1], 0.6), 22], [E[0], E[1], 17], [mix(E[0], F[0], 0.6), mix(E[1], F[1], 0.6), 13], [F[0], F[1], 11], [F[0] + Math.cos(a[2]) * 30 * z, F[1] + Math.sin(a[2]) * 30 * z, 4]], "slate", function (t, v, k, s) { return (s + Math.abs(v) * 7) % 10 < 1.8 ? k - 1 - dim : k - dim + (t < 0.3 ? 0 : 1); }); }
  if (o.wing2) { var wf = L.wingFar = own(); openWing(wf, o.wing2, 1); if (!o.fly) wf.cut(1); wf.ink(); }
    var lf = L.legFar = plain(); leg(lf, [-28, -205], o.foot2 || [-58, 0], -1, 1); if (!o.fly) lf.cut(1); lf.ink();
    var tl = L.tail = own(); for (i = 0; i < 6; i++) feather(tl, -130 + i * 6, -232 + i * 4 - 10, 2.42 - i * 0.07, 118, 12, "night", 0); tl.ink();
    var bd = L.body = own(); bd.tube([[-120, -232, 26], [-60, -262, 52], [20, -285, 72], [100, -306, 74], [160, -322, 54]], "white", function (t, v, k, s) { return v < -0.1 ? ["slate", clamp(k - ((s + Math.abs((v * 30 + 300) % 12 - 6) * 1.3) % 15 < 1.7 ? 1 : 0), 0, 4)] : (s * 0.8 + v * 40 + 400) % 13 < 1.6 ? k - 1 : k; });
  if (w) for (j = 3; j >= 0; j--) for (i = 11; i >= 0; i--) { var c0 = i / 11; feather(bd, mix(120, -92, c0) - j * 7, mix(-366, -262, c0 * c0 * 0.5 + c0 * 0.5) + j * 17, 2.72, mix(48, 66, c0), 11, c0 > 0.75 ? "night" : "slate", j === 0 ? -1 : 0); } // her back, which the folded wing hides
  bd.ink();
  var nk = L.neck = own(), q = o.neck; // soft white, a double row of dashes down the front
  nk.tube(q, "white", function (t, v, k, s) { var d = Math.abs(v - 0.42), e = Math.abs(v - 0.02); if (s > 45 && d < 0.13 && s % 15 < 9 || s > 45 && e < 0.1 && (s + 7) % 15 < 8) return ["night", 1]; var f = (s + Math.abs(v) * 9 + Math.floor((v + 1) * 6) * 5) % 12; return f < 1.4 ? k - 1 : k; }); nk.ink();
  var hc = h[3] ? h : part().at(h[0], h[1]); function hp() { var p = turned(h[2] + (h[3] ? 0 : tilt), 0, 0, hc[0] * Z, hc[1] * Z); return Z === 1 ? p : big(p, Z); }
  var bl = L.bill = hp(), g = o.gape || 0; bl.keep = true;
  bl.tube([[24, 9, 11], [80, 10 + g * 9, 7.5], [140, 9 + g * 20, 3.6], [186, 6 + g * 28, 1]], "bill", function (t, v, k) { return k - 1; }); bl.ink(); var up = hp(); up.tube([[24, -2, 14], [80, 1, 10], [140, 4 - g * 2, 5], [192, 6 - g * 4, 1]], "bill", function (t, v, k, s) { if (v > 0.72) return 0; if (Math.abs(v + 0.05) < 0.09 && t > 0.1 && t < 0.42) return 0; return s % 23 < 1.2 && v > 0.1 ? k - 1 : k; }); up.ink(); bl.stamp(up);
  var hd = L.head = hp(); hd.body(2, 0, 46, 27, 0, "white", 0.16, function (u, v, k) { if (v < -0.42 + u * 0.25 && u < 0.86) return ["night", clamp(k, 1, 4)]; return hash(Math.round(u * 22), Math.round(v * 9)) > 0.9 ? k - 1 : k; }); hd.limb([[22, -4, 5], [40, 0, 4]], "bill", 0); hd.ink();
  if (GRAND) hd.body(-2, -13, 11, 11, 0, "star", 0, function (u, v) { var a = u - 0.45, c = v + 0.3; return a * a + c * c < 0.62 ? null : 4; }); // a thin moon on her brow
  var ey = L.eye = hp(); ey.eye(18 * Z, -4 * Z, (GRAND ? 11 : 9.5) * Z, "bill", 0.35, 0, o.lid || 0, 0, "white"); if (!o.lid) ey.limb([[4, -13, 2], [30, -10, 1.6]], "night", 1);
  var cr = L.crest = hp(), t0 = o.t || 0, bk = o.crest || 0; [[-15, 0], [-5, 0.3]].forEach(function (z, n) { cr.tube([[4 - n * 6, -18 + n * 8, 7], [-48, -26 + n * 14 - bk * 16 + wave(t0 + z[1]) * 2, 6], [-104, -20 + n * 24 - bk * 40 + wave(t0 + z[1] + 0.15) * 5, 4], [-150 + n * 20, -4 + n * 34 - bk * 62 + wave(t0 + z[1] + 0.3) * 8, 1]], "night", function (t, v, k, s) { return v < -0.3 ? k + 1 : k; }); }); cr.ink();
  if (GRAND) [[0, -148, -4], [1, -128, 30]].forEach(function (z) { cr.keep = true; cr.body(z[1], z[2] - bk * 62 + wave(t0 + z[0] * 0.3 + 0.3) * 8, 7, 7, 0, "star", 0, function (u, v) { return clamp(Math.round(5.4 - Math.sqrt(u * u + v * v) * 4), 1, 5); }); });
  var gl = L.glow = own(); gl.keep = true; if (Math.abs(o.blow || 0) < 0.7) gl.body(192, -262, 40, 52, 0.1, "glow", 0, function (u, v, k) { return clamp(Math.round(4.8 - Math.sqrt(u * u + v * v) * 4 + 0.4 * wave(t0)), 0, 5); });
  var pl = L.plumes = own(); for (j = 0; j < 2; j++) for (i = 0; i < 15; i++) { var x = 138 + i * 7.6 + j * 3, y = -330 + Math.abs(i - 7) * -1.5 + j * 14 - (i < 4 ? (4 - i) * -6 : 0), l = 128 + hash(i, j + 2) * 52 - Math.abs(i - 8) * 7, s0 = wave(t0 + i * 0.07 + j * 0.3) * 5 + (o.blow || 0) * 40, lit = 1 - Math.abs(i - 7.5) / 5; // long loose plumes with the light coming through
      pl.tube([[x, y, 5.5], [x + s0 * 0.3 + 1, y + l * 0.45, 5.2], [x + s0 * 0.7 - 1, y + l * 0.78, 3.8], [x + s0 - 2, y + l, 0.8]], "plume", (function (lit) { return function (t, v, k, s) { if (Math.abs(v) > 0.8 || t > 0.98) return t < 0.97 ? 0 : k; if (lit > 0.1 && t > 0.3 && t < 0.9 && Math.abs(v) < lit * 0.9) return ["glow", clamp(Math.round(2.2 + lit * 2.6 - Math.abs(t - 0.6) * 3), 2, 5)]; return (s + Math.abs(v) * 5) % 7 < 1.3 ? k - 1 : k + 1; }; })(lit)); }
    pl.ink(true);
  var ln = L.legNear = plain(); leg(ln, [48, -202], o.foot || [50, 0], -1, 0); if (!o.fly) ln.cut(1); ln.ink();
  var wg = L.wing = own();
  if (w) openWing(wg, w, 0);
  else { // folded: rows of feathers like shingles, the tail end first, darker and longer toward it
    for (j = 11; j >= 0; j--) { var c = j / 11, n = Math.round(mix(5, 3, c)); for (i = n; i >= 0; i--) { var fx = mix(142, -118, c) + (i % 2) * 5 - i * 4, fy = mix(-388, -286, c * c * 0.4 + c * 0.6) + i * mix(24, 15, c) + wave(t0) * 0.6, a = mix(2.5, 2.62, c) + i * -0.02; feather(wg, fx, fy, a, mix(62, 104, c), mix(14, 11, c), c > 0.62 ? "night" : "slate", i === 0 && c < 0.6 ? -1 : i > 3 ? 1 : 0, c > 0.4 - i * 0.03 ? j * 7 + i : undefined); } }
    [[150, -290, 1.95], [164, -308, 1.95], [174, -328, 1.98], [180, -350, 2.02], [180, -372, 2.08], [172, -392, 2.16]].forEach(function (f) { feather(wg, f[0] - 12, f[1], f[2], 62, 15, "night", -1); }); } // the dark shoulder
  if (!o.fly) wg.cut(1); wg.ink();
  if (o.fx) { L.fx = new Part(); L.fx.keep = true; o.fx(L.fx); }
  return L;
}
function stand(t) { return { t: t, breath: 1.5 + wave(t) * 1.5, neck: [[142, -326, 50], [206, -322, 48], [252, -346, 41], [256, -402, 32], [216, -450, 27], [184, -492, 25], [196, -530, 25], [226, -538, 25]], head: [258, -540, 0.07 + wave(t) * 0.01] }; }
function add(o, m) { for (var k in m) o[k] = m[k]; return o; }
var fold = [[142, -326, 50], [204, -326, 47], [240, -356, 39], [214, -398, 32], [150, -424, 27], [136, -462, 25], [168, -486, 25], [196, -488, 25]];
function hold(o, n, f) { return seq(n, function (t, i) { return add(add({}, o), f ? f(t, i) : { t: t }); }); }
// between two poses with the same number of joints
function tween(a, b, t) { if (typeof a === "number") return mix(a, b === undefined ? a : b, t); if (a instanceof Array) return a.map(function (v, i) { return b[i] === undefined || typeof v === "boolean" ? v : tween(v, b[i], t); }); var o = {}, k; for (k in b) if (a[k] === undefined) o[k] = b[k]; for (k in a) o[k] = typeof a[k] === "object" && b[k] ? tween(a[k], b[k], t) : typeof a[k] === "number" ? mix(a[k], b[k] || 0, t) : a[k]; return o; }
var tucked = { neck: fold, head: [226, -488, 0.26], breath: 2 };
var S0 = add(stand(0), { foot: [50, 0], foot2: [-58, 0] });
// water: a crown thrown up at x, and a wave running out on both sides, as far as d
function crown(p, x, t, big) { p.spray(x, 0, 34, t, 120 * big, 190 * big, "drop", 3, 5); p.spray(x, 0, 20, t, 60 * big, 120 * big, "drop", 8, 7); }
function waves(p, x, d, h) { [-1, 1].forEach(function (z) { p.tube([[x + z * (d - 70), 2, 3], [x + z * (d - 30), -h * 0.45, h * 0.3 + 2], [x + z * d, -h, h * 0.24 + 2], [x + z * (d + h * 0.5), -h * 0.72, 2]], "drop", function (t, v, k) { return k - (t < 0.6 ? 1 : 0); }); p.tube([[x + z * (d - 60), -2, 4], [x + z * d, -h * 0.35, h * 0.34], [x + z * (d + 12), -2, 4]], "drop", function (t, v, k) { return k - 1; }); }); p.cut(1); }
function gusts(p, t, n, x0, x1, y0, y1) { for (var i = 0; i < n; i++) { var q = (hash(i, 4) + t) % 1, x = mix(x0, x1, q), y = mix(y0, y1, hash(i, 9)), l = 50 + hash(i, 2) * 70; p.tube([[x, y, 0.6], [x + l * 0.5, y - 6, 2.6], [x + l, y + 3, 0.6]], "drop", function (a, v, k) { return 3; }); } }
// a loose feather
function plume(p, x, y, a, l) { feather(p, x, y, a, l, l * 0.11, "slate", 0); }
var UP = { e: [70, -452], w: [96, -560], a: [3.35, 3.95, 4.8] }, BACK = { e: [44, -424], w: [20, -500], a: [3.1, 3.4, 4.0], k: 0.8 }, SIDE = { e: [72, -384], w: [18, -396], a: [2.9, 2.85, 3.0], k: 0.95 },
  DOWN = { e: [120, -290], w: [150, -214], a: [2.75, 2.2, 1.5] }, FRONT = { e: [196, -404], w: [286, -430], a: [2.3, 1.35, 0.2] };
function far(g, x, y) { return { s: [140, -356], e: [g.e[0] + (x || 34), g.e[1] + (y || -8)], w: [g.w[0] + (x || 34) * 1.5, g.w[1] + (y || -8) * 1.5], a: [g.a[0] + 0.06, g.a[1] + 0.1, g.a[2] + 0.14], k: g.k || 1 }; }
var struck = { neck: [[142, -326, 50], [214, -330, 44], [282, -318, 35], [322, -276, 28], [334, -236, 26]], head: [333, -206, 1.1, true], crest: 1.1, tilt: 0.1, dy: 8, foot: [50, 0], foot2: [-58, 0], blow: -0.6 };
var flying = { neck: [[142, -326, 50], [206, -312, 46], [246, -340, 38], [232, -388, 31], [196, -404, 27], [206, -434, 25], [234, -444, 25]], head: [262, -444, -0.16], tilt: 0.24, fly: true, foot: [-150, 176, 3.0], foot2: [-222, 190, 3.0], blow: -1 };
function flap(t, z) { var g = [UP, BACK, SIDE, DOWN, SIDE, BACK], u = t * 6, i = Math.floor(u), f = tween(g[i % 6], g[(i + 1) % 6], u - i); f.k = (f.k || 1) * (z || 1); return f; }
var MOVES = {
  "heron": function () { return hold(S0, 4, function (t, i) { return add(stand(t), i === 3 ? { lid: 0.5 } : {}); }).concat(seq(4, function (t, i) { return add(stand(t), { foot: [[54, 0], [66, 34, 1.1], [100, 46, 0.7], [112, 0]][i], foot2: [[-58, 0], [-58, 0], [-52, 0], [-46, 0]][i], dy: [0, -3, -2, 4][i], blow: [0, -0.2, -0.3, 0.2][i] }); })); },
  // stillness, the neck folding, the stab; the bill sticks, and she pulls at it with her whole body until it comes out
  "heron-stab": function () { return [S0, tween(add({}, S0), add({ foot: [50, 0], foot2: [-58, 0] }, tucked), 0.55), add({ foot: [50, 0], foot2: [-58, 0] }, tucked),
    add(add({}, tucked), { head: [214, -484, 0.5], tilt: -0.1, dx: -10, crest: 0.5, gape: 0.2, foot: [50, 0], foot2: [-58, 0] }),
    { neck: [[142, -326, 50], [214, -346, 44], [284, -346, 35], [332, -316, 28], [350, -282, 26]], head: [360, -262, 0.95], crest: 1, gape: 0.3, blow: -0.9, tilt: 0.06, dy: 4, foot: [50, 0], foot2: [-58, 0] },
    add({ fx: function (p) { p.spray(420, -30, 22, 0.3, 90, 90, "soil", 5, 4); } }, struck)].concat(
    hold(struck, 4, function (t, i) { return { t: t, dx: [0, -9, -16, -7][i], dy: [8, 4, 10, 6][i], tilt: [0.1, 0.04, -0.02, 0.05][i], lid: [0, 0.4, 0.6, 0.3][i], blow: [-0.2, 0.3, 0.5, 0.1][i], crest: [0.6, 0.8, 1, 0.8][i] }; }),
    [{ neck: [[142, -326, 50], [208, -340, 46], [262, -372, 38], [284, -424, 31], [276, -462, 27]], head: [290, -484, -0.5], gape: 0.5, tilt: -0.14, dx: -14, crest: -0.3, blow: 0.7, foot: [50, 0], foot2: [-58, 0], fx: function (p) { p.spray(420, -30, 16, 0.6, 80, 80, "soil", 7, 3.4); } }, tween(add({}, S0), { neck: S0.neck, head: S0.head, tilt: -0.06, foot: [50, 0], foot2: [-58, 0] }, 0.8)]); },
  // the foot comes up out of the moss, hangs there, and comes down: a wave runs out both ways
  "heron-stomp": function () { var hi = add(add({}, S0), { foot: [128, 172, 0.7], tilt: -0.17, dx: -16, blow: 0.3, crest: 0.3 }), down = add(add({}, S0), { foot: [132, 6, 0.12], tilt: 0.1, dy: 12, dx: 14, crest: 0.9, blow: -0.4, gape: 0.4 });
    return [S0, { foot: [70, 34, 1.5], foot2: [-58, 0], neck: S0.neck, head: S0.head, tilt: -0.05 }].concat([add(add({}, S0), { foot: [104, 100, 1.2], tilt: -0.1, dx: -6, fx: function (p) { p.spray(80, 0, 10, 0.4, 30, 50, "drop", 2, 3); } })], hold(hi, 3, function (t, i) { return { t: t, foot: [128 + i % 2 * 5, 172 + i * 5, 0.7 - i * 0.14], breath: i * 1.5, head: [258, -540, 0.24] }; }),
      [add({ fx: function (p) { crown(p, 150, 0.2, 1.3); waves(p, 150, 80, 78); } }, down)], seq(4, function (t, i) { return add(tween(add({}, down), add(add({}, S0), { foot: [118, 4, 0.12] }), t), { fx: function (p) { crown(p, 150, 0.36 + i * 0.17, 1.4); waves(p, 150, 150 + i * 72, 84 - i * 13); } }); })); },
  // she rears, opens both wings, and beats the air forward
  "heron-gust": function () { var o = add(add({}, tucked), { foot: [50, 0], foot2: [-58, 0], gape: 0.8, crest: 0.6 });
    return [add(add({}, o), { gape: 0, wing: BACK, wing2: far(BACK) }), add(add({}, o), { tilt: -0.16, dx: -14, wing: UP, wing2: far(UP), blow: 0.4 }), add(add({}, o), { tilt: -0.2, dx: -18, breath: 4, wing: UP, wing2: far(UP), blow: 0.5 })].concat(
      seq(8, function (t, i) { var g = [SIDE, FRONT, DOWN, UP][i % 4]; return add(add({}, o), { t: t, tilt: [-0.04, 0.12, 0.05, -0.14][i % 4], dx: [0, 14, 6, -12][i % 4], dy: [2, 8, 3, 0][i % 4], wing: g, wing2: far(g), blow: [0.4, 0.9, 0.7, 0.3][i % 4], crest: [0.2, -0.4, 0, 0.5][i % 4], fx: function (p) { gusts(p, i / 4, 11, 250, 520, -420, -20); } }); })); },
  // one wing reaches out ahead, comes down like a gate and is dragged back past her feet
  "heron-sweep": function () { var o = { neck: S0.neck, head: [258, -540, 0.35], foot: [50, 0], foot2: [-58, 0] }, G = [BACK, UP, { e: [220, -420], w: [330, -440], a: [2.6, 1.5, -0.1], k: 1.05 }, { e: [226, -350], w: [330, -286], a: [2.4, 1.6, 0.9], k: 1.24 }, { e: [180, -300], w: [226, -226], a: [2.6, 2.0, 1.35], k: 1.12 }, { e: [120, -290], w: [96, -216], a: [2.8, 2.45, 1.95], k: 1.1 }, { e: [60, -310], w: [-20, -250], a: [2.95, 2.8, 2.5], k: 1.05 }, BACK];
    return G.map(function (g, i) { return add(add({}, o), { t: i / 8, wing: g, tilt: [0, -0.1, 0, 0.14, 0.12, 0.08, 0.03, 0][i], dy: [0, 0, 6, 26, 26, 20, 8, 0][i], dx: [0, -10, 6, 16, 10, 2, 0, 0][i], blow: [0, 0.3, 0.4, -0.3, -0.9, -1.1, -0.8, -0.3][i], crest: [0, 0.2, 0.5, 0.8, 0.6, 0.4, 0.2, 0][i],
      fx: i > 2 && i < 7 ? function (p) { var x = [420, 230, 20, -150][i - 3]; p.spray(x, 0, 34, 0.42, 80, 170, "drop", i, 6); p.spray(x + 110, 0, 22, 0.7, 90, 110, "drop", i + 9, 4); p.cut(1); } : null }); }); },
  // both wings meet in front of her like a tent, the way black herons make their own night; only the eye and the light are left
  "heron-canopy": function () { var T = { e: [214, -470], w: [336, -436], a: [2.35, 1.65, 0.98], k: 1.72 }, o = { neck: [[142, -326, 50], [206, -340, 46], [262, -362, 38], [316, -352, 31], [344, -318, 27]], head: [352, -296, 1.0], foot: [50, 0], foot2: [-58, 0], tilt: 0.06, dy: 10, crest: 0.2 };
    return [add(add({}, tucked), { foot: [50, 0], foot2: [-58, 0], wing: UP, wing2: far(UP), tilt: -0.12, dx: -10 }), add(add({}, tucked), { foot: [50, 0], foot2: [-58, 0], wing: { e: [200, -480], w: [310, -510], a: [2.8, 1.5, -0.3], k: 1.0 }, wing2: far({ e: [200, -480], w: [310, -510], a: [2.8, 1.5, -0.3], k: 1.0 }) })].concat(
      hold(o, 5, function (t, i) { var g = { e: T.e, w: [T.w[0], T.w[1] + wave(t) * 3], a: [T.a[0], T.a[1], T.a[2] + wave(t) * 0.02], k: T.k }; return { t: t, wing: g, wing2: far(g, 40, 6), lid: i === 3 ? 1 : 0, head: [352 + wave(t) * 5, -296, 1.0 + wave(t + 0.2) * 0.12], breath: wave(t) * 2 }; })); },
  // a false light let fall from the plumes, and she waits over it
  "heron-lure": function () { var o = add(add({}, S0), { head: [252, -530, 0.5] }); return seq(8, function (t, i) { return add(add({}, o), { t: t, blow: i < 3 ? wave(i / 3) * 0.5 : 0, head: [252, -530 + Math.min(i, 4) * 2, 0.3 + Math.min(i, 4) * 0.09], lid: i > 5 ? 0.35 : 0, fx: function (p) { var y = [-170, -150, -110, -62, -26, -22, -26, -30][i], x = 236 + [0, 8, 22, 34, 48, 52, 50, 47][i]; for (var j = 0; j < 6; j++) { var a = j * PI / 3 + t * 2; p.dot(x + Math.cos(a) * 22, y + Math.sin(a) * 18, "glow", 3); } p.body(x - 9, y - 13, 15, 6, i % 2 ? 0.9 : 0.3, "drop"); p.body(x + 9, y - 13, 15, 6, i % 2 ? -0.9 : -0.3, "drop"); p.spark(x, y, 12 + (i % 2), 1); } }); }); },
  // everything on end: whoever climbs her is thrown off in a cloud of powder down
  "heron-shake": function () { var o = add(add({}, S0), {}); return seq(8, function (t, i) { var z = i % 2 ? 1 : -1, g = i < 6; return add(add({}, o), { t: t * 2, tilt: g ? z * 0.05 : 0, dx: g ? z * 9 : 0, breath: g ? 5 : 1, neck: S0.neck.map(function (n, j) { return [n[0] + (g ? z * j * -2.2 : 0), n[1], n[2] + (g ? 6 : 1)]; }), head: [258 - (g ? z * 15 : 0), -540, g ? z * 0.16 : 0.07], lid: g ? 1 : 0.3, crest: g ? -0.9 : -0.2, blow: g ? z * 0.9 : 0.2,
      fx: function (p) { for (var j = 0; j < 46; j++) { var q = hash(j, 1), r = (9 + 22 * hash(j, 2)) * Math.sin(PI * clamp(0.15 + t * 0.95 - q * 0.15, 0, 1)); if (r > 1) p.body(-120 + q * 420 + (hash(j, 5) - 0.5) * t * 160, -400 + hash(j, 3) * 210 + t * 130 * hash(j, 6) - 30 * hash(j, 7), r, r * 0.8, 0, "white", 0, function (u, v, k) { return (Math.round(u * r) + Math.round(v * r)) % 2 && u * u + v * v > 0.35 ? null : k + 1; }); } } }); }); },
  // out of the moss for a while: a crouch, the first beats, and her feet leaving the water
  "heron-take-off": function () { var o = add(add({}, tucked), { foot: [50, 0], foot2: [-58, 0] }); return [add(add({}, o), { dy: 40, tilt: 0.1, wing: BACK, wing2: far(BACK) }), add(add({}, o), { dy: 52, tilt: 0.05, wing: UP, wing2: far(UP) }), add(add({}, o), { dy: -8, dx: 10, tilt: -0.12, wing: DOWN, wing2: far(DOWN), foot: [52, 6, 0.7], foot2: [-54, 6, 0.7], fx: function (p) { p.spray(0, 0, 26, 0.3, 120, 90, "drop", 4, 4); p.cut(1); } }),
      add(add({}, flying), { dy: -34, dx: 20, tilt: -0.02, foot: [30, 20, 1.2], foot2: [-70, 26, 1.2], wing: UP, wing2: far(UP), fx: function (p) { p.spray(10, 0, 26, 0.5, 150, 120, "drop", 4, 4); p.cut(1); } }), add(add({}, flying), { dy: -110, dx: 30, tilt: 0.05, foot: [-40, 40, 2.0], foot2: [-130, 60, 2.0], wing: DOWN, wing2: far(DOWN), fx: function (p) { p.spray(10, 0, 26, 0.75, 170, 130, "drop", 4, 3); p.cut(1); } })]; },
  // across the whole pane with her claws hanging down
  "heron-fly-by": function () { return seq(6, function (t) { var g = flap(t, 1.15); return add(add({}, flying), { t: t, wing: g, wing2: far(g), dy: -60 + 14 * Math.cos(t * 2 * PI), foot: [70, 22, 1.15 + 0.1 * wave(t)], foot2: [-6, 30, 1.25 + 0.1 * wave(t)] }); }); },
  // hanging in the air on short beats while the old feathers come loose and drop point first
  "heron-feathers": function () { return seq(6, function (t, i) { var g = flap(t); return add(add({}, flying), { t: t, tilt: -0.08, dy: -62 + 16 * Math.cos(t * 2 * PI), wing: g, wing2: far(g), foot: [10, 10, 1.4], foot2: [-70, 14, 1.4], head: [262, -444, 0.5], fx: function (p) { for (var j = 0; j < 7; j++) { var q = (t + hash(j, 3)) % 1; plume(p, -230 + j * 96, -330 + q * 330, 1.57 + (j % 2 ? 0.12 : -0.12), 104); } p.cut(1); } }); }); },
  // wings shut, bill first, straight down out of the sky
  "heron-dive": function () { var o = { neck: [[142, -326, 50], [214, -330, 44], [282, -334, 34], [336, -338, 28], [366, -340, 26]], head: [396, -342, 0], tilt: 1.02, fly: true, foot: [-150, 190, 3.0], foot2: [-222, 200, 3.0], blow: -1.5, crest: -0.1, dx: -40, dy: -232 }, g = { e: [40, -400], w: [6, -372], a: [2.9, 2.85, 2.8], k: 1.1 };
    return [add(add({}, flying), { tilt: 0.05, dy: -60, dx: 60, wing: UP, wing2: far(UP), head: [262, -444, 0.9] }), add(add({}, o), { tilt: 0.6, dy: -170, dx: -10, wing: BACK, wing2: far(BACK) })].concat(seq(4, function (t, i) { return add(add({}, o), { t: t, wing: { e: g.e, w: g.w, a: [2.9, 2.85, 2.8 + wave(t) * 0.05], k: g.k }, wing2: far(g, 10), fx: function (p) { for (var j = 0; j < 9; j++) { var x = -330 + hash(j, 2) * 500, y = -640 + ((hash(j, 4) - t + 1) % 1) * 460; p.line([[x, y], [x + 26, y + 44]], "drop", 3); } } }); })); }
};
if (MOVES[NAME]) draw(MOVES[NAME](), pose);

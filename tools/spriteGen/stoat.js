// The stoat: a runner who never stops, with the last light she was given in a wicker cage at her throat. Faces right; the
// ground is at the origin. Every move is a sprite of its own, NAME: see MOVES at the end.
R.fur = ["#2c1420", "#5c2a26", "#96482c", "#c66e38", "#eaa25c", "#ffd69c"];
R.snow = ["#4c5674", "#8290aa", "#b4c2ce", "#dce6e4", "#f6f8ee", "#fffffd"];
R.cream = ["#7a6068", "#ae968c", "#dac8ae", "#f3e8ca", "#fffae8", "#fffffd"];
R.tip = ["#08060e", "#14101c", "#241e2e", "#3a3244", "#5a5062", "#8a8090"];
R.pink = ["#5a1e34", "#9a4050", "#d07078", "#eea09a", "#ffcabc", "#ffeade"];
// spine: rump to neck [x, y, r]; head: x, y, angle; tail: points from the rump; feet: hind far, near, fore far, near [x, y];
// a, px, py, dx, dy: the whole body turned and moved; white 0..1: how far the winter coat has come, from the nose back;
// curl -1: the belly on the other side of the spine; gape, ear (1 flat), lid, wide (startled eye), swing: the cage's lean; bristle: the tail on end; cut: hidden below the ground
function pose(o) {
  var L = {}, sp = o.spine, h = o.head, i, W0 = o.white || 0;
  function part() { return turned(o.a, o.px || 0, o.py === undefined ? -36 : o.py, o.dx, o.dy); }
  function coat(at, s, v) { return at + (hash(Math.floor(s / 3), Math.floor((v + 1) * 5)) - 0.5) * 0.3 > 1.15 - W0 * 1.3 ? "snow" : "fur"; } // at: 0 tail .. 1 nose
  function hair(v, k, s) { var q = hash(Math.floor((s + Math.abs(v) * 5) / 4), Math.floor((v + 1) * 6)); return q > 0.84 ? k + 1 : q < 0.16 ? k - 1 : k; }
  function done(p) { if (o.cut) p.cut(1); p.ink(); return p; }
  function leg(p, hip, f, fore, dim) { var k = knee(hip, f, fore ? 17 : 21, fore ? 17 : 21, fore ? 1 : -1), c = coat(fore ? 0.7 : 0.3, 1, 0), z = Math.atan2(f[1] - k[1], f[0] - k[0]);
    p.limb([[hip[0], hip[1], fore ? 8 : 12], [k[0], k[1], fore ? 5 : 6.5]], c, dim); p.limb([[k[0], k[1], fore ? 4.8 : 5.4], [f[0], f[1] - 2, 3.6]], c, dim);
    var flat = f[1] > -5, cx = flat ? 1 : Math.cos(z), cy = flat ? 0 : Math.sin(z); p.limb([[f[0] - cx, f[1] - cy - 2, 3.4], [f[0] + cx * 8, f[1] + cy * 8 - 1.6, 2.8]], "cream", dim); p.dot(f[0] + cx * 11, f[1] + cy * 11 - 1, "tip", 1); p.dot(f[0] + cx * 11, f[1] + cy * 11 - 3, "tip", 1); }
  var n = sp.length, r0 = sp[0], r1 = sp[n - 2], hipH = o.hip || [r0[0] + 8, r0[1] + 5], hipF = o.shoulder || [r1[0] - 2, r1[1] + 6];
  if (o.back) { L.back = new Part(); L.back.keep = true; o.back(L.back); }
  var tl = L.tail = part(), b = o.bristle || 0;
  tl.tube(o.tail.map(function (p, j) { return [p[0], p[1], [7, 6 + b * 3, 6.5 + b * 5, 7 + b * 5, 3][j]]; }), "fur", function (t, v, k, s) { var e = t + (hash(Math.floor(s / 2), Math.floor((v + 1) * 4)) - 0.5) * 0.12; if (b && Math.abs(v) > 0.7 && s % 5 < 2.4) return null; return e > 0.62 ? ["tip", clamp(k, 0, 4)] : [coat(0.02, s, v), hair(v, k, s)]; }); done(tl);
  if (!o.noLegs) { var fl = L.legsFar = part(); leg(fl, [hipH[0] + 5, hipH[1]], o.feet[0], false, 1); leg(fl, [hipF[0] + 5, hipF[1]], o.feet[2], true, 1); done(fl); }
  var bd = L.body = part(); // chestnut above, cream below, with a clean wavy line between
  bd.tube(sp, "fur", function (t, v, k, s) { var e = 0.4 + 0.09 * wave(s / 23) + 0.05 * (hash(Math.floor(s / 2), 7) - 0.5) - (t > 0.8 ? (t - 0.8) * 1.6 : 0); if (v * (o.curl || 1) > e) return ["cream", clamp(hair(v, k, s) + (v > 0.86 ? 1 : 2), 1, 4)]; return [coat(0.12 + t * 0.7, s, v), hair(v, k, s)]; }); done(bd);
  if (!o.noLegs) { var nl = L.legsNear = part(); leg(nl, hipH, o.feet[1], false, 0); leg(nl, hipF, o.feet[3], true, 0); done(nl); }
  var c = part().at(h[0], h[1]), A = h[2] + (o.a || 0); function hp() { return turned(A, 0, 0, c[0], c[1]); }
  var g = o.gape || 0, jw = L.jaw = hp(); jw.limb([[4, 6, 6], [16, 8 + g * 4, 4], [25, 7.5 + g * 9, 2.4]], "cream", 0); done(jw); if (g > 0.2) { jw.keep = true; jw.limb([[10, 5, 3], [23, 5 + g * 6, 2.2]], "pink", 1); jw.limb([[24, 5 + g * 7, 1.2], [24.5, 1 + g * 6, 0.6]], "cream", -2); }
  var hd = L.head = hp(); hd.tube([[-12, 0, 11], [0, -1, 13], [13, 0, 10.5], [24, 2, 6.5], [31, 3, 4]], "fur", function (t, v, k, s) { if (v > 0.34) return ["cream", clamp(k + 2, 1, 4)]; return [coat(0.86 + t * 0.14, s, v), hair(v, k, s)]; }); done(hd);
  if (g > 0.2) { hd.keep = true; hd.limb([[26, 5, 1.6], [26.5, 11, 0.7]], "cream", -2); hd.limb([[21, 6, 1.2], [21, 10, 0.6]], "cream", -2); }
  var fc = L.face = hp(), e = o.ear || 0; fc.body(-3 - e * 5, -11 + e * 3, 6.5, 6.5 - e * 2.4, -0.4 - e * 0.5, W0 > 0.3 ? "snow" : "fur"); fc.body(-2 - e * 5, -10 + e * 3, 3.6, 3.8 - e * 1.8, -0.4 - e * 0.5, "pink", 0, function (u, v, k) { return k > 2 ? 2 : 1; }); done(fc); fc.keep = true; fc.body(34, 2, 3.4, 3, 0, "pink", 0, function (u, v, k) { return k; });
  [[-7, 0], [-2, 3], [4, 5]].forEach(function (q) { fc.line([[28, 5], [45, 5 + q[0]]], "cream", 3); });
  var ey = L.eye = hp(); ey.keep = true; if ((o.lid || 0) > 0.6) ey.line([[8, -2], [11, -0.5], [15, -2]], "tip", 0); else { var w = o.wide ? 4.6 : 3.8; if (o.wide) ey.body(12, -3, w + 1.2, w + 1.2, 0, "cream", 0, function () { return 3; }); ey.body(12, -3, w, w * (1 - (o.lid || 0) * 0.6), 0, "tip", 0, function () { return 0; }); ey.dot(10.6, -4.6, "cream", 5); ey.dot(11.6, -4.6, "cream", 5); if (o.angry) ey.line([[6, -8], [17, -5]], "tip", 0); }
  // the cage: six withies around a light, hung from a reed collar
  var m = sp[n - 1], q0 = part().at(m[0] - 2, m[1] + m[2] * 0.7), sw = o.swing || 0, cg = L.cage = turned(-sw, 0, 0, q0[0], q0[1]); cg.keep = true;
  if (!o.noCage) { cg.limb([[0, -2, 1.4], [0, 7, 1.4]], "reed"); cg.spark(0, 17, 9, o.dim ? 0.45 : 1); for (i = -2; i <= 2; i++) cg.line([[i * 1.2, 7], [i * 4.6, 12], [i * 5, 19], [i * 3, 26]], "reed", i < 0 ? 4 : 2); cg.line([[-10, 17], [10, 17]], "reed", 3); cg.limb([[-5, 26.5, 1.3], [5, 26.5, 1.3]], "reed"); cg.limb([[-3, 7, 1.4], [3, 7, 1.4]], "reed"); if (o.cut) cg.cut(1); cg.ink(true); }
  if (o.cut) for (i in L) if (i !== "back") L[i].cut(1);
  if (o.fx) { L.fx = new Part(); L.fx.keep = true; o.fx(L.fx); }
  return L;
}
function add(o, m) { var r = {}, k; for (k in o) r[k] = o[k]; for (k in m) r[k] = m[k]; return r; }
function dust(p, x, n, t, wide, high, seed) { p.spray(x, 0, n, t, wide, high, "soil", seed, 3.4); p.cut(1); }
function streaks(p, x0, x1, y0, y1, n, seed, hot) { for (var i = 0; i < n; i++) { var y = mix(y0, y1, (i + 0.5) / n), a = x0 + hash(i, seed) * 60, l = (x1 - a) * (0.6 + 0.4 * hash(i, seed + 1)); p.limb([[a, y, 0.6], [a + l * 0.7, y, 2.2], [a + l, y, 2.6]], i === hot ? "glow" : i % 3 === 2 ? "cream" : o_white ? "snow" : "fur", 0); } }
var o_white = 0;
// the bound of a weasel: folded up like a spring, then all the way out
function run(t, k) { var s = Math.cos(t * 2 * PI), g = (1 - s) / 2, u = wave(t); k = k || 1;
  return { spine: [[-58 - 16 * s * k, -34 - 4 * g, 16], [-34 - 8 * s, -40 - 24 * g, 15], [-4, -40 - 34 * g, 14], [26 + 8 * s, -38 - 18 * g, 14.5], [50 + 14 * s * k, -40 + 2 * g, 12], [66 + 16 * s * k, -46 + 6 * g, 10]], head: [82 + 17 * s * k, -50 + 9 * g, 0.12 + 0.16 * g], ear: 0.7,
    tail: [[-70 - 16 * s * k, -36, 0], [-88 - 18 * s, -40 + u * 5, 0], [-106 - 18 * s, -40 + u * 9, 0], [-124 - 18 * s, -36 + u * 11, 0], [-140 - 18 * s, -34 + u * 10, 0]],
    feet: [[-50 - 46 * s * k, Math.min(0, -15 * s * s + 6 + u * 9)], [-40 - 50 * s * k, Math.min(0, -13 * s * s + 6 + u * 9)], [34 + 50 * s * k, Math.min(0, -17 * s * s + 6 - u * 9)], [46 + 48 * s * k, Math.min(0, -14 * s * s + 6 - u * 9)]], dy: -5 * s * s, swing: 0.5 + u * 0.4 }; }
function up(t) { return { spine: [[-26, -20, 17], [-24, -44, 16], [-16, -72, 14], [-10, -98, 13], [-6, -118, 11], [-3, -130, 10]], head: [6, -142, wave(t) * 0.05], hip: [-22, -18], shoulder: [-8, -98], tail: [[-36, -10, 0], [-54, -6, 0], [-74, -7, 0], [-94, -10 - wave(t) * 3, 0], [-110, -16 - wave(t) * 5, 0]], feet: [[-10, 0], [-20, 0], [14, -84 + wave(t) * 1.5], [8, -78 + wave(t + 0.1) * 1.5]], swing: wave(t) * 0.12 }; }
var low = { spine: [[-62, -34, 17], [-38, -34, 15], [-10, -26, 13], [18, -21, 13], [42, -20, 12], [58, -22, 10]], head: [76, -22, 0.02], ear: 1, angry: true, tail: [[-74, -36, 0], [-92, -44, 0], [-108, -52, 0], [-122, -62, 0], [-132, -72, 0]], feet: [[-44, 0], [-56, 0], [44, 0], [30, 0]], swing: 0.7 };
var arch = { spine: [[-34, -40, 16], [-30, -66, 15], [-6, -86, 14], [20, -74, 14], [36, -56, 12], [48, -48, 10]], head: [62, -42, 0.4], ear: 0.6, bristle: 1, wide: true, tail: [[-42, -46, 0], [-58, -62, 0], [-66, -82, 0], [-64, -102, 0], [-58, -118, 0]], feet: [[-22, 0], [-32, 0], [34, 0], [24, 0]], swing: 0 };
function ring(r, f, sq) { var a = [], i, z = sq || 1; for (i = 0; i < 9; i++) { var th = -2.7 + i * 0.62; a.push([Math.cos(th) * r, Math.sin(th) * r * z - 40, [13, 15, 16, 15, 14, 14, 13, 12, 10][i]]); } return a; }
function white(list, w) { return list.map(function (o) { return add(o, { white: w === undefined ? 1 : w }); }); }
var MOVES = {
  "stoat": function () { return seq(4, function (t, i) { return add(up(t), i === 2 ? { head: [2, -142, -0.12], lid: 1 } : {}); }).concat(seq(8, function (t) { return run(t); })); },
  // flat to the ground with her haunches winding, gone, and a skid at the other end
  "stoat-dash": function () { return [low, add(low, { dx: -5, spine: low.spine.map(function (p, i) { return [p[0], p[1] - (i < 2 ? 5 : 0), p[2]]; }) }), add(low, { dx: -9 }), add(low, { dx: -12, spine: low.spine.map(function (p, i) { return [p[0], p[1] - (i < 2 ? 5 : 0), p[2]]; }) })].concat(
    seq(4, function (t, i) { return add(run(i % 2 * 0.09, 1.7), { angry: true, ear: 1, swing: 1.3, fx: function (p) { streaks(p, -196, -50, -58, -8, 9, i + 2, 4); dust(p, -120, 8, 0.4 + 0.1 * i, 60, 26, i); } }); }),
    [{ spine: [[-46, -58, 16], [-26, -58, 15], [0, -46, 14], [24, -36, 14], [42, -34, 12], [54, -40, 10]], head: [66, -48, -0.2], ear: 0.4, tail: [[-54, -66, 0], [-62, -84, 0], [-60, -102, 0], [-52, -118, 0], [-42, -130, 0]], feet: [[-22, 0], [-32, -2], [70, 0], [60, 0]], swing: -0.9, fx: function (p) { dust(p, 84, 18, 0.35, 40, 40, 3); } },
     { spine: [[-50, -42, 16], [-28, -44, 15], [0, -40, 14], [26, -36, 14], [44, -40, 12], [56, -48, 10]], head: [68, -56, -0.05], ear: 0.1, tail: [[-62, -44, 0], [-80, -52, 0], [-96, -62, 0], [-110, -72, 0], [-122, -82, 0]], feet: [[-34, 0], [-46, 0], [50, 0], [40, 0]], swing: 0.4, fx: function (p) { dust(p, 90, 12, 0.7, 50, 36, 3); } }]); },
  // the dance that real stoats do in front of rabbits: leaps, twists, somersaults, and the rabbit just looks
  "stoat-dance": function () { var j = { feet: [[-20, -8], [-34, -4], [40, -18], [24, -10]] };
    return [arch, add(arch, { dy: -40, a: -0.25, feet: j.feet, swing: -0.4 }), add(arch, { dy: -62, a: -1.1, feet: j.feet, swing: -0.9 }), add(arch, { dy: -66, a: -2.3, feet: j.feet, swing: -1.4 }), add(arch, { dy: -44, a: -3.6, feet: j.feet, swing: 1.6 }), add(arch, { dy: -20, a: -5.2, feet: j.feet, swing: 0.9 }),
      add(arch, { spine: [[-34, -30, 16], [-20, -52, 15], [6, -60, 14], [20, -80, 14], [10, -102, 12], [-4, -110, 10]], head: [-14, -118, 3.5], a: 0, shoulder: [18, -78], feet: [[-20, 0], [-34, 0], [44, -78], [40, -92]], swing: 0.5 }),
      add(arch, { spine: [[-30, -24, 16], [-34, -48, 15], [-20, -72, 14], [4, -82, 14], [24, -92, 12], [36, -104, 10]], head: [46, -114, -0.5], shoulder: [6, -80], feet: [[-14, 0], [-28, 0], [30, -62], [18, -56]], swing: -0.5 }), add(arch, { dy: -30, a: 0.3, feet: j.feet, swing: 0.4 }), add(arch, { dy: -6, a: 0.12, swing: 0.2 })]; },
  // straight up out of the grass, and down with the teeth first
  "stoat-pounce": function () { var fly = add(run(0, 0.9), { ear: 0.8, angry: true }); return [add(low, { dx: -8, dy: 3 }), add(fly, { a: -0.7, dy: -66, dx: -20, fx: function (p) { dust(p, -70, 16, 0.4, 40, 40, 5); } }), add(fly, { a: -0.5, dy: -92, dx: 0 }), add(run(0.3), { a: 0.35, dy: -112, dx: 18, gape: 0.6, angry: true }), add(fly, { a: 0.8, dy: -50, dx: 34, gape: 1, swing: -0.8 }),
      add(run(0.42), { a: 0.35, dy: 0, dx: 24, gape: 0.4, angry: true, swing: -0.5, fx: function (p) { dust(p, 92, 20, 0.35, 56, 46, 8); } }), add(low, { spine: low.spine, angry: false, ear: 0.3, head: [74, -30, -0.2], fx: function (p) { dust(p, 92, 14, 0.75, 70, 40, 8); } })]; },
  // nose to tail, and rolling: she comes back off every wall
  "stoat-wheel": function () { var c = { spine: ring(27), head: [4, -28, 2.7], noLegs: true, py: -40, tail: [[-24, -51, 0], [-39, -38, 0], [-40, -20, 0], [-27, -4, 0], [-8, 4, 0]], ear: 1, lid: 1 };
    return [add(low, { spine: [[-40, -36, 16], [-26, -54, 15], [-2, -62, 14], [20, -52, 14], [32, -36, 12], [30, -24, 10]], head: [20, -16, 2.2], lid: 1, angry: false, shoulder: [18, -50], feet: [[-28, 0], [-38, 0], [26, 0], [16, 0]], tail: [[-50, -34, 0], [-66, -28, 0], [-80, -20, 0], [-92, -12, 0], [-102, -8, 0]] })].concat(seq(8, function (t, i) { return add(c, { a: t * 2 * PI, swing: -t * 2 * PI, dy: -3, fx: function (p) { streaks(p, -150, -48, -70, -12, 6, i, 3); dust(p, -46, 8, 0.4, 40, 34, i); } }); })); },
  // into one hole and out of another; the black tip of her tail stays up where she isn't
  "stoat-burrow": function () { function hole(p) { p.body(0, 0, 40, 9, 0, "soil", 0, function (u, v, k) { return k + (v < 0 ? 1 : 0); }); p.body(0, 0, 31, 5.5, 0, "ink", 0, function () { return 0; }); } function front(p) { p.body(0, 5, 41, 7, 0, "soil", 0, function (u, v, k) { return v < -0.5 && Math.abs(u) < 0.75 ? null : k + 1; }); }
    var dive = add(run(0, 0.9), { cut: true, back: hole }), pop = add(up(0), { cut: true, back: hole, feet: [[-10, 30], [-20, 30], [16, -62], [10, -58]] });
    return [add(dive, { a: 0.8, dx: -38, dy: -34, fx: front }), add(dive, { a: 1.25, dx: -14, dy: 6, fx: front }), add(dive, { a: 1.5, dx: -2, dy: 74, fx: function (p) { p.spray(0, 0, 14, 0.4, 40, 40, "soil", 3, 3); front(p); } })].concat(
      seq(4, function (t, i) { var k = [0, 5, 0, -5][i]; return add(dive, { spine: [[0, 60, 5], [0, 62, 5], [0, 64, 5], [0, 66, 5]], head: [0, 110, 0], noLegs: true, noCage: true, a: 0, tail: [[0, 26, 0], [0, 6, 0], [k * 0.4, -14, 0], [k, -34, 0], [k * 2, -52, 0]], fx: front }); }),
      [add(pop, { dy: 78, dx: 8, wide: true, fx: front }), add(pop, { dy: 44, dx: 8, ear: 0, fx: front }), add(pop, { dy: 44, dx: 8, head: [6, -142, -0.2], fx: front }), add(pop, { dy: -6, dx: 6, gape: 1, angry: true, ear: 1, head: [10, -142, -0.5], fx: function (p) { p.spray(0, 0, 22, 0.35, 60, 60, "soil", 6, 3.6); front(p); } })]); },
  // the summer coat goes in one shake, and what is left is white with a black tip
  "stoat-winter": function () { var o = add(arch, { bristle: 0.8, wide: false }); return seq(8, function (t, i) { var z = i % 2 ? 1 : -1; return add(o, { white: Math.max(0, (i - 0.5) / 6), a: i < 7 ? z * 0.05 : 0, dx: i < 7 ? z * 4 : 0, lid: i < 7 ? 1 : 0, angry: i === 7, swing: z * 0.4, fx: function (p) { for (var j = 0; j < 44; j++) { var q = hash(j, 3), e = clamp(t * 1.5 - (1 - q) * 0.5, 0, 1); if (i < 7 && e > 0 && e < 1) { var x = -50 + q * 120 + (hash(j, 5) - 0.5) * 120 * e, y = -60 - hash(j, 6) * 40 * Math.sin(e * PI) + e * 60 * hash(j, 7); p.limb([[x, y, 1.4], [x + 5, y - 3, 0.7]], "fur", -1); } } } }); }); },
  "stoat-white": function () { o_white = 1; return white(seq(8, function (t) { return run(t); }).concat(MOVES["stoat-dash"]())); },
  // even she runs out of breath
  "stoat-tired": function () { return white(seq(4, function (t, i) { var b = [0, 2, 3, 1][i]; return { spine: [[-56, -26, 17], [-32, -26 - b, 16], [-4, -24 - b, 15 + b * 0.4], [24, -22 - b, 15], [46, -20, 12], [60, -19, 10]], head: [77, -14 - b * 0.5, 0.22], gape: 0.7, lid: 0.55, ear: 0.6, tail: [[-68, -20, 0], [-86, -10, 0], [-104, -7, 0], [-122, -7, 0], [-138, -8, 0]], feet: [[-34, 0], [-50, 0], [62, 0], [40, 0]], swing: 0.3, dim: i % 2 }; }), 1); },
  // the end: she puts it down, and sleeps around it
  "stoat-asleep": function () { return seq(4, function (t, i) { var b = [0, 1, 2, 1][i], a = [], j; for (j = 0; j < 9; j++) { var th = -3.5 + j * 0.62; a.push([-Math.cos(th) * 42, Math.sin(th) * 20 - 26 - (j > 1 && j < 6 ? b : 0), [14, 16, 17 + b * 0.4, 17 + b * 0.4, 16, 15, 13, 12, 10][j]]); }
      return { spine: a, curl: -1, head: [-4, -15, 0.12], noLegs: true, noCage: true, lid: 1, ear: 0.3, white: 0.62, tail: [[40, -24, 0], [50, -12, 0], [38, -5, 0], [18, -4, 0], [-2, -4, 0]], fx: function (p) { p.spark(21, -31, 8 + b * 0.5, 1); for (var k = -2; k <= 2; k++) p.line([[21 + k * 1.2, -41], [21 + k * 4.6, -36], [21 + k * 5, -29], [21 + k * 3, -22]], "reed", k < 0 ? 4 : 2); } }; }); }
};
draw(MOVES[NAME](), pose);

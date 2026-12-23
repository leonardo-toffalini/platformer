// The Weaver, seen from in front: an old orb spider, dark and bristled, with a pale death's-head marking on her brow and a mantle
// of dusty cobweb. Her body has split down the back, and what shows is what she is wound with: light. The origin is the middle of
// the box she is hit in (90x120); when she stands on the net it is 60 under it.
// legs: for the right side, from the top one: [knee, ankle, foot]; the left is its mirror image, moved by left. arms: right, left:
// [elbow, hand, the way its needle points, how long the needle is]. lid 0..1; look: [x, y]; glow: how bright the spool is; head: [x, y];
// knit: a piece of work under her needles; slit: [x, y] where a needle goes into the air
DEF = { amp: 3, lid: 0.45 };
function pose(o) {
  var L = {}, i, br = o.breath || 0, lean = o.lean || 0, hx = o.head[0], hy = o.head[1], glow = o.glow || 0;
  function part() { return turned(lean, 0, 20, 0, o.y || 0); }
  var sway = o.sway || 0, amp = o.amp == null ? 3 : o.amp;
  var far = L.legsFar = part(), near = L.legsNear = part();
  [1, -1].forEach(function (s) { o.legs.forEach(function (g, n) {
    g = g.map(function (z) { return [z[0] * 1.12, z[1]]; }); var q = part(), w = wave(sway + n * 0.27 + (s > 0 ? 0 : 0.4)) * amp, m = o.left && s < 0 ? o.left[n].map(function (z) { return [z[0] * 1.12, z[1]]; }) : g;
    q.jointed([[s * 13, 12 + n * 5], [s * m[0][0], m[0][1] + w * 0.3], [s * (m[1][0] + w * 0.4), m[1][1] + w * 0.5], [s * (m[2][0] + w * (o.stand ? 0 : 1)), m[2][1] + (o.stand ? 0 : w * 0.7)]], 5.6, "plum", "bone", "bone", n === 0 ? 1 : 0);
    q.ink(); (n === 0 ? far : near).stamp(q);
  }); });
  // old needles, broken off in her
  var pins = L.pins = part();
  [[-2.4, 15], [-1.95, 25], [-1.05, 19]].forEach(function (p, n) {
    var c = Math.cos(p[0]), s = Math.sin(p[0]), x = c * 44, y = -36 + s * 54, r = p[1];
    pins.limb([[x, y, 1.8], [x + c * r + n - 1, y + s * r, 0.8]], "bone", 1);
  }); pins.ink();
  // the abdomen: heavier at its lower end, furred, and split
  var ab = L.abdomen = part(), rx = 46 + br, ry = 59 + br * 1.2; ab.keep = true;
  ab.body(0, -36, ry, rx, PI / 2, "plum", -0.13, function (a, b, k) {
    var v = a, u = -b, au = Math.abs(u), rag = 0.035 * Math.sin(v * 31) + 0.03 * Math.sin(v * 17 + (u > 0 ? 2 : 0)), gap = (0.3 + glow * 0.1) * Math.pow(Math.max(0, 1 - v * v), 0.6) * (0.8 + 0.3 * Math.cos(v * 7)) + rag * (1 - v * v), rib = (v * ry + 200 + u * 16) % 4;
    if (au < gap - 0.03) return ["gold", clamp((rib < 1.3 ? 0 : 2) + Math.round(glow * 2.2 - au * 4), 0, 5)];
    if (au < gap + 0.05) return ["bone", clamp(k - 1, 0, 3)];
    var z = 0.5 + 0.1 * Math.sin(v * 12), h = hash(Math.round(u * rx), Math.round(v * ry / 2));
    if (Math.abs(au - z) < 0.045 && v > -0.75 && v < 0.8) return ["bone", clamp(k - 1, 0, 3)]; // the pale folds of an orb spider
    if (au > z && Math.abs((v * 6 + au * 3 + 20) % 1 - 0.5) < 0.07) return Math.max(0, k - 1);
    return h > 0.86 ? k + 1 : h < 0.2 ? k - 1 : k;
  });
  for (i = -3; i < 4; i++) { var ly = -36 + i * 14, lw = 12 + glow * 4 - Math.abs(i) * 1.6; ab.line([[-lw, ly - 3], [lw, ly + 3]], "bone", 2); if (i % 2) ab.line([[-lw, ly + 4], [lw, ly - 2]], "bone", 1); } // sewn up again, badly
  ab.ink();
  for (i = 0; i < 34; i++) { var ha = -PI + i / 33 * PI + 0.05, hc = Math.cos(ha), hs = Math.sin(ha), hl = 3 + hash(i, 8) * 5; ab.line([[hc * rx, -36 + hs * ry], [hc * (rx + hl), -36 + hs * (ry + hl)]], "plum", 2 - (hc > 0 ? 1 : 0)); }
  // the mantle: cobweb and dust, hung from her shoulders and torn
  var rf = L.ruff = part(), droop = o.droop || 0; rf.keep = true;
  rf.body(hx * 0.4, 22 + hy * 0.3 + droop, 60, 34 - droop * 0.4, 0, "lace", 0, function (u, v) {
    var a = Math.atan2(v, u), d = Math.sqrt(u * u + v * v), n = 15, f = (a / (2 * PI) * n + 50) % 1, tooth = Math.floor((a / (2 * PI) * n + 50) % n), e = 0.62 + 0.34 * hash(tooth, 5) - 0.16 * Math.sin(f * PI);
    if (d > e || hash(Math.round(u * 9), Math.round(v * 6)) > 0.9) return null;
    if (f < 0.07 || f > 0.93) return 4;
    return (d + 0.07 * Math.sin(f * PI)) * 5.5 % 1 < 0.16 ? 3 : v > 0 ? 0 : 1;
  }); rf.ink(true);
  // her head: no face, but eight eyes, and jaws
  var fc = L.face = part(), ey = L.eyes = part(), fx = hx, fy = o.stand ? 20 + hy * 0.25 : 27 + hy, m = o.mouth || 0, j = o.stand ? 0.74 : 1; // on the net she tucks her jaws up ey.keep = true;
  [-1, 1].forEach(function (s) { var q = part(); // feelers, then the jaws with their fangs
    q.limb([[fx + s * 13, fy + 10, 3.4], [fx + s * 21, fy + 24 * j, 2.8], [fx + s * (15 + m * 3), fy + 36 * j, 1.4]], "plum", 0); q.ink(); fc.stamp(q); q = part();
    q.body(fx + s * (8 + m * 4), fy + 22 * j, 15 * j, 8, PI / 2 - s * 0.1, "plum", 0.1, function (u, v, k) { return hash(Math.round(u * 15), Math.round(v * 8)) > 0.8 ? k + 1 : k; });
    q.tube([[fx + s * (10 + m * 6), fy + 34 * j, 3.4], [fx + s * (9 + m * 8), fy + 43 * j, 2.6], [fx + s * (2 + m * 6), fy + 50 * j, 0.8]], "bone", function (t, v, k) { return t > 0.7 ? 0 : k; }); q.ink(); fc.stamp(q); });
  var hd = part(); hd.body(fx, fy, 28, 24, 0, "plum", 0, function (u, v, k) {
    var au = Math.abs(u), h = hash(Math.round(u * 22), Math.round(v * 20));
    if (v < 0.62 && au < 0.66 - Math.pow(Math.max(0, v + 0.35), 2) * 0.55 - Math.pow(Math.max(0, -0.35 - v), 2) * 1.6) return Math.abs(au - 0.08 - (v + 0.95) * 0.12) < 0.035 && v < -0.35 ? ["bone", 1] : ["bone", clamp(k, 1, 4)]; // the marking
    return h > 0.82 ? k + 1 : k;
  }); hd.ink(); fc.stamp(hd);
  for (i = -5; i <= 5; i++) fc.line([[fx + i * 4.2, fy - 23 + Math.abs(i) * 1.1], [fx + i * 5.2, fy - 29 + Math.abs(i) * 1.7 - hash(i + 9, 2) * 3]], "plum", 2);
  var lid = o.lid == null ? 0.45 : o.lid, wake = lid > 0.95 ? 0 : 1.05 - lid * 0.8; // they don't close, they go out
  [[7, 2, 6], [18, -2, 4.2], [6, -10, 2.4], [23, 6, 2.6]].forEach(function (e, n) { [-1, 1].forEach(function (s) { bead(ey, fx + s * e[0], fy + 3 + e[1], e[2], "amber", wake); }); });
  // her two front arms, and what is in their hands
  var ar = L.arms = part(), th = L.needles = part();
  [1, -1].forEach(function (s, n) {
    var a = o.arms[n] || o.arms[0], e = a[0], h = a[1], ang = s > 0 ? a[2] : PI - a[2], len = a[3], q = part(), z = part();
    if (len) { needle(z, s * h[0], h[1], ang, len); z.ink(); th.stamp(z); }
    q.jointed([[s * 26, 36], [s * e[0], e[1]], [s * h[0], h[1]]], 6.4, "plum", "bone", "bone", 0);
    if (len) for (i = -1; i < 2; i++) q.limb([[s * h[0] - 4, h[1] + i * 3.4, 1.1], [s * h[0] + 4, h[1] + i * 3.4 + 1, 1.1]], "reed", 1);
    q.ink(); ar.stamp(q);
  });
  if (o.knit) { // lace, with the row she is on in gold
    var kn = L.knit = part(), kx = 0, ky = o.knit[0], long = o.knit[1], sw = wave(sway) * 3; kn.keep = true;
    for (var y = 0; y < long; y++) for (var x = -13; x <= 13; x++) {
      var end = long - 16 * hash(Math.floor((x + 13) / 4), 3); if (y > end || hash(Math.floor(x / 3), Math.floor(y / 4)) > 0.9) continue; // unravelling
      var on = Math.abs((x + y + 60) % 8) < 1 || Math.abs((x - y + 180) % 8) < 1 || Math.abs(x) > 12 || y > end - 1.5;
      if (y < 3) kn.dot(kx + x, ky + y, "gold", 3 + (x + 20) % 2); else if (on) kn.dot(kx + x + sw * y / long, ky + y, "lace", 4 - (x > 4 ? 1 : 0));
    }
  }
  if (o.slit) { var sl = L.slit = part(); sl.keep = true; // the air, opened like a seam
    sl.body(o.slit[0], o.slit[1], 19, 6, 0.25, "gold", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return d > 0.82 ? 2 : d > 0.55 ? 4 : 5; });
    for (i = -2; i < 3; i++) sl.line([[o.slit[0] + i * 7, o.slit[1] - 7 + i * 2], [o.slit[0] + i * 7 + 2, o.slit[1] + 7 + i * 2]], "gold", 3); }
  return L;
}
var FLOAT = [[[46, -66], [82, -104], [74, -146]], [[72, -28], [122, -30], [146, 12]], [[62, 10], [100, 40], [96, 88]]];
var GROUND = [[[56, -58], [104, -42], [128, 58]], [[50, -26], [84, -24], [92, 58]], [[38, 2], [56, 10], [56, 58]]];
var WORK = [[44, 42], [33, 66], 2.35, 62], REST = { legs: FLOAT, arms: [WORK, WORK], head: [0, 0], lid: 0.45, look: [0, 0.7], knit: [92, 40] };
var STAND = { stand: true, legs: GROUND, arms: [[[58, 14], [66, -18], -0.75, 84]], head: [0, 0], lid: 0.3, look: [0, 0.4], amp: 1 };
var RAISE = copy(REST, { knit: null, arms: [[[58, 4], [62, -52], -1.95, 92], [[54, 40], [80, 62], 0.5, 84]], head: [3, 5], lid: 0.05, look: [0.2, 0.8], glow: 0.3 });
var PIERCE = copy(RAISE, { arms: [[[52, 50], [62, 78], 1.35, 26], [[54, 36], [84, 46], 0.2, 84]], slit: [68, 108], head: [6, 9], look: [0.5, 0.9], mouth: 0.6, glow: 0.6 });
var HEMUP = copy(REST, { knit: null, arms: [[[60, 6], [44, -16], 1.35, 88], [[60, 6], [44, -16], 1.35, 88]], head: [0, 6], lid: 0.2, look: [0, 1] });
var HEM = copy(HEMUP, { arms: [[[48, 46], [30, 88], 1.6, 80], [[62, 16], [44, 24], 1.45, 80]], head: [0, 9] });
var WIDE = copy(REST, { knit: null, legs: [[[62, -62], [112, -100], [138, -136]], [[84, -22], [140, -40], [176, -24]], [[72, 14], [124, 34], [160, 66]]], arms: [[[64, 22], [112, -4], -0.7, 84]], head: [0, -4], lid: 0, look: [0, 0.5], mouth: 1, glow: 0.7, amp: 2 });
var HUG = copy(WIDE, { legs: [[[70, -52], [96, 0], [34, 66]], [[84, -14], [94, 46], [20, 98]], [[66, 24], [70, 76], [6, 112]]], arms: [[[62, 40], [50, 72], 2.5, 80]], head: [0, 8], lid: 0.9, mouth: 0.2, amp: 1 });
var ROPE = copy(REST, { knit: null, arms: [[[52, 36], [44, 62], 1.9, 78], [[56, 16], [88, -4], 0, 0]], head: [-5, 0], look: [-0.9, 0.1], lid: 0.35 });
var YANK = copy(REST, { knit: null, arms: [[[50, 0], [58, -66], 0, 0], [[52, 44], [46, 70], 1.9, 76]], head: [-3, -4], look: [-0.6, -0.6], lid: 0.1, mouth: 0.4 });
var FLUNG = copy(YANK, { arms: [[[62, 30], [98, 54], 0, 0], [[54, 40], [70, 62], 1.2, 76]], head: [6, 8], look: [0.8, 0.8] });
var TEAR = copy(STAND, { legs: [[[66, -44], [118, -28], [150, 58]], [[58, -14], [100, -12], [112, 58]], [[42, 12], [66, 18], [72, 58]]], arms: [[[62, 30], [82, 20], 0.55, 88]], head: [0, 9], lid: 0.05, look: [0, 0.6], mouth: 1, glow: 0.5 });
var DAZED = copy(REST, { knit: null, legs: [[[44, -44], [86, -58], [112, -14]], [[64, -8], [104, 14], [100, 62]], [[48, 26], [70, 60], [52, 98]]], arms: [[[46, 56], [56, 88], 1.35, 74]], head: [4, 10], lid: 0.8, look: [0.3, 0.8], droop: 7, mouth: 0.5, glow: 0.8 });
var LIMP = copy(REST, { knit: null, legs: [[[44, -34], [58, 10], [22, 40]], [[56, -4], [58, 46], [16, 66]], [[40, 26], [40, 66], [8, 84]]], arms: [[[38, 54], [22, 78], 0, 0]], head: [0, 8], lid: 1, droop: 9, glow: -0.8, amp: 1 });
var HOLD = copy(REST, { knit: null, arms: [[[56, 26], [92, 22], 0, 0], [[44, 48], [16, 70], 0, 0]], head: [6, 6], lid: 1, glow: 0.2 });
[STAND, HUG, WIDE, HEMUP, HEM, TEAR, DAZED, LIMP].forEach(function (o) { if (o.arms.length < 2) o.arms = [o.arms[0], o.arms[0]]; });
var frames = [];
function add(n, f) { for (var i = 0; i < n; i++) frames.push(f(i / n, i / Math.max(1, n - 1), i)); } // u: through a loop, k: from first to last
add(8, function (u, k, n) { var w = wave(u) * 0.16; return copy(REST, { sway: u, breath: 1.2 * wave(u), y: Math.round(1.6 * wave(u)), lid: n === 6 ? 0.8 : 0.45, look: [0.25 * wave(u), 0.75], arms: [[[44, 42 + 3 * wave(u)], [33 + 2 * wave(u * 2), 66 + 4 * wave(u)], 2.35 + w, 62], [[44, 42 - 3 * wave(u)], [33 - 2 * wave(u * 2), 66 - 4 * wave(u)], 2.35 - w, 62]] }); }); // knit
add(4, function (u) { return copy(STAND, { sway: u, breath: 1.4 * wave(u), arms: [[[58, 14 + wave(u)], [66, -18 + 2 * wave(u)], -0.75 + 0.05 * wave(u), 84]] }); }); // stand
add(8, function (u) { // walk
  function side(at) { return GROUND.map(function (g, n) { var s = gait(u + at + n * 0.38, 13, 15); return [[g[0][0] + s[0] * 0.3, g[0][1] + s[1] * 0.4], [g[1][0] + s[0] * 0.7, g[1][1] + s[1] * 0.7], [g[2][0] + s[0], g[2][1] + s[1]]]; }); }
  return copy(STAND, { legs: side(0), left: side(0.5), sway: u, y: Math.round(1.4 * wave(u * 2)), arms: [[[58, 14 + 2 * wave(u)], [66, -18 + 3 * wave(u)], -0.75, 84], [[58, 14 - 2 * wave(u)], [66, -18 - 3 * wave(u)], -0.75, 84]] }); });
add(4, function (u, k) { return copy(blend(REST, RAISE, [0, 0.8, 1.06, 1][Math.round(k * 3)]), { knit: null, sway: k * 0.3, y: k > 0.9 ? -2 : 0 }); }); // raise
add(2, function (u, k) { return copy(PIERCE, { y: 5 - 3 * k }); }); // pierce
add(4, function (u) { var w = wave(u) * 5; return copy(PIERCE, { sway: u, glow: 1 + 0.25 * wave(u), lid: 0.15, lean: 0.05 * wave(u), mouth: 0.8, arms: [[[52, 50 - w], [62, 78 - w], 1.35, 26], [[54, 36 + w], [80, 40 + w], 0.1, 84]] }); }); // stuck
add(3, function (u, k) { return copy(blend(REST, HEMUP, [0, 1, 1.12][Math.round(k * 2)]), { knit: null }); }); // hem: both needles up...
add(4, function (u, k, n) { var o = copy(HEM, { sway: u }); if (n > 1) o.arms = [HEM.arms[1], HEM.arms[0]]; if (n % 2) o.arms = [blend(HEM.arms[0], HEM.arms[1], 0.5), blend(HEM.arms[0], HEM.arms[1], 0.5)]; return o; }); // ...and stitching
add(4, function (u, k) { return copy(blend(REST, WIDE, [0, 0.85, 1.04, 1][Math.round(k * 3)]), { knit: null, breath: 3 * k }); }); // wide
add(2, function (u, k) { return copy(blend(WIDE, HUG, k ? 1 : 0.75), {}); }); // hug
add(6, function (u) { return copy(ROPE, { sway: u, lean: 0.03 * wave(u), arms: [ROPE.arms[0], [[56 + 6 * wave(u + 0.25), 14 + 8 * wave(u)], [88 + 14 * wave(u + 0.25), -4 + 20 * wave(u)], 0, 0]] }); }); // rope
add(4, function (u, k) { return k < 0.5 ? copy(blend(REST, YANK, k * 3), { knit: null }) : blend(YANK, FLUNG, 1.5 * k - 0.5); }); // yank
add(6, function (u) { // tear
  function side(at) { return TEAR.legs.map(function (g, n) { var s = gait(u + at + n * 0.38, 18, 20); return [[g[0][0] + s[0] * 0.3, g[0][1] + s[1] * 0.4], [g[1][0] + s[0] * 0.7, g[1][1] + s[1] * 0.7], [g[2][0] + s[0], g[2][1] + s[1]]]; }); }
  var w = wave(u); return copy(TEAR, { legs: side(0), left: side(0.5), arms: [[[62, 30 - 6 * w], [82, 20 - 14 * w], 0.55 - 0.35 * w, 88], [[62, 30 + 6 * w], [82, 20 + 14 * w], 0.55 + 0.35 * w, 88]] }); });
add(4, function (u) { return copy(DAZED, { sway: u, lean: 0.06 * wave(u), head: [5 * wave(u), 10 + 2 * wave(u * 2)], lid: 0.75 + 0.15 * wave(u) }); }); // dazed
add(2, function (u, k) { return copy(LIMP, { sway: u, lean: 0.03 * (k * 2 - 1) }); }); // limp
add(4, function (u) { return copy(HOLD, { sway: u, breath: 1.4 * wave(u) }); }); // hold
// and once more with her feet on the net, for when she is alone
function low(o, more) { var q = copy(o, { stand: true, legs: GROUND, y: 0, amp: 1 }), k; for (k in more) q[k] = more[k]; return q; }
var LRAISE = low(RAISE, { arms: [RAISE.arms[0], [[62, 26], [88, 14], -0.25, 84]] }), LPIERCE = low(PIERCE, { arms: [[[62, 18], [84, 24], 0.95, 26], [[62, 26], [88, 14], -0.25, 84]], slit: [103, 50], head: [6, 6] });
var LUP = low(HEMUP), LHEM = low(HEM, { arms: [[[58, 14], [44, 18], 1.5, 52], [[62, 4], [50, -10], 1.45, 60]] });
var LWIDE = low(WIDE, { legs: [[[66, -62], [126, -62], [166, 58]], [[70, -30], [118, -26], [132, 58]], [[50, 4], [78, 14], [84, 58]]] }), LHUG = low(LWIDE, { legs: [[[70, -50], [104, -4], [58, 56]], [[80, -14], [92, 26], [34, 58]], [[56, 14], [62, 40], [18, 58]]], arms: [[[58, 26], [58, 34], 2.8, 74], [[58, 26], [58, 34], 2.8, 74]], head: [0, 4], lid: 0.9, mouth: 0.2 });
var SLUMP = low(DAZED, { legs: [[[66, -22], [120, 2], [150, 58]], [[58, 2], [98, 18], [110, 58]], [[42, 20], [62, 30], [70, 58]]], arms: [[[56, 40], [76, 48], 0.1, 74], [[56, 40], [76, 48], 0.1, 74]], y: 5 });
add(4, function (u, k) { return copy(blend(STAND, LRAISE, [0, 0.8, 1.06, 1][Math.round(k * 3)]), { sway: k * 0.3 }); }); // low raise
add(2, function () { return LPIERCE; }); // low pierce
add(4, function (u) { var w = wave(u) * 4; return copy(LPIERCE, { sway: u, glow: 1 + 0.25 * wave(u), lid: 0.15, mouth: 0.8, lean: 0.03 * wave(u), arms: [[[62, 18 - w], [84, 24 - w], 0.95, 26], LPIERCE.arms[1]] }); }); // low stuck
add(3, function (u, k) { return blend(STAND, LUP, [0, 1, 1.12][Math.round(k * 2)]); }); // low hem
add(4, function (u, k, n) { var o = copy(LHEM, { sway: u }), a = LHEM.arms, m = blend(a[0], a[1], 0.5); o.arms = n % 2 ? [m, m] : n ? [a[1], a[0]] : a; return o; }); // low stitch
add(4, function (u, k) { return copy(blend(STAND, LWIDE, [0, 0.85, 1.04, 1][Math.round(k * 3)]), { breath: 3 * k }); }); // low wide
add(2, function (u, k) { return blend(LWIDE, LHUG, k ? 1 : 0.75); }); // low hug
add(4, function (u) { return copy(SLUMP, { sway: u, breath: 2 * wave(u), head: [4 * wave(u), 9 + 2 * wave(u * 2)], lid: 0.75 + 0.15 * wave(u) }); }); // slump
draw(frames, pose);

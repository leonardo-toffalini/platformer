// The Weaver, seen from in front: an old seamstress in a ruff of cobweb, with a pale mask of a face and eyes that have
// stayed up too late. Her body is a spool, wound with the light she spins, and a pincushion too. The origin is the middle of the box
// she is hit in (90x120); when she stands on the net it is 60 under it.
// legs: for the right side, from the top one: [knee, ankle, foot]; the left is its mirror image, moved by left. arms: right, left:
// [elbow, hand, the way its needle points, how long the needle is]. lid 0..1; look: [x, y]; glow: how bright the spool is; head: [x, y];
// knit: a piece of work under her needles; slit: [x, y] where a needle goes into the air
function pose(o) {
  var L = {}, i, br = o.breath || 0, lean = o.lean || 0, hx = o.head[0], hy = o.head[1], glow = o.glow || 0;
  function part() { return turned(lean, 0, 20, 0, o.y || 0); }
  var sway = o.sway || 0, amp = o.amp == null ? 3 : o.amp;
  var far = L.legsFar = part(), near = L.legsNear = part();
  [1, -1].forEach(function (s) { o.legs.forEach(function (g, n) {
    var q = part(), w = wave(sway + n * 0.27 + (s > 0 ? 0 : 0.4)) * amp, m = o.left && s < 0 ? o.left[n] : g;
    q.jointed([[s * 13, 12 + n * 5], [s * m[0][0], m[0][1] + w * 0.3], [s * (m[1][0] + w * 0.4), m[1][1] + w * 0.5], [s * (m[2][0] + w * (o.stand ? 0 : 1)), m[2][1] + (o.stand ? 0 : w * 0.7)]], 5.4, "plum", "bone", "gold", n === 0 ? 1 : 0);
    q.ink(); (n === 0 ? far : near).stamp(q);
  }); });
  // the pins, stuck in from behind
  var pins = L.pins = part();
  [[-2.55, 20], [-2.1, 28], [-1.72, 22], [-1.2, 30], [-0.75, 21]].forEach(function (p, n) {
    var c = Math.cos(p[0]), s = Math.sin(p[0]), x = c * 50, y = -34 + s * 52, r = p[1];
    pins.limb([[x, y, 1.2], [x + c * r, y + s * r, 0.8]], "bone", 0); pins.body(x + c * r, y + s * r, 4, 4, 0, n % 2 ? "gold" : "rose");
  }); pins.ink();
  // the spool: dark wing-like halves, laced together over what is wound inside
  var ab = L.abdomen = part(), rx = 53 + br, ry = 56 + br * 1.2; ab.keep = true;
  ab.body(0, -34, rx, ry, 0, "plum", 0, function (u, v, k) {
    var au = Math.abs(u), gap = 0.44 * Math.pow(Math.max(0, 1 - v * v), 0.7) * (0.78 + 0.22 * Math.cos(v * 9)) + glow * 0.05, rib = (v * ry + 200 + u * u * 12) % 5;
    if (au < gap - 0.05) return ["gold", clamp((rib < 1.4 ? 0 : rib < 3 ? 2 : 1) + (u < 0.12 ? 1 : 0) + Math.round(glow * 2 - au * 2), 0, 5)];
    if (au < gap) return ["bone", clamp(k + 1, 1, 4)];
    var d = au - gap, scal = 0.1 + 0.045 * Math.abs(Math.sin(v * 13));
    if (Math.abs(d - scal) < 0.022) return ["bone", clamp(k, 0, 4)];
    if (d > scal + 0.1 && Math.abs((d * 9 + v * 6 + 20) % 2 - 1) < 0.13 || d > scal + 0.1 && Math.abs((d * 9 - v * 6 + 20) % 2 - 1) < 0.13) return ["plum", k + 1];
    return k;
  });
  for (i = -3; i < 4; i++) { var ly = -34 + i * 13, lw = 0.44 * Math.pow(1 - Math.pow(i * 13 / ry, 2), 0.7) * rx * 0.9; ab.line([[-lw, ly - 4], [lw, ly + 4]], "bone", 3); ab.line([[-lw, ly + 4], [lw, ly - 4]], "bone", 2); }
  ab.ink();
  // the ruff: a wheel of web, scalloped at its edge
  var rf = L.ruff = part(), droop = o.droop || 0; rf.keep = true;
  rf.body(hx * 0.5, 22 + hy * 0.4 + droop, 66, 33 - droop * 0.5, 0, "lace", 0, function (u, v) {
    var a = Math.atan2(v, u), d = Math.sqrt(u * u + v * v), n = 22, f = (a / (2 * PI) * n + 50) % 1, e = 0.86 + 0.13 * Math.sin(f * PI), fold = Math.abs(f - 0.5);
    if (d > e) return null;
    if (d > e - 0.07) return 4;
    if (f < 0.09 || f > 0.91) return 4;
    var ring = (d - 0.07 * Math.sin(f * PI)) * 6 % 1;
    return ring < 0.2 ? 3 : v > 0.2 ? (fold < 0.25 ? 1 : 0) : fold < 0.25 ? 2 : 1;
  }); rf.ink(true);
  // her face
  var fc = L.face = part(), ey = L.eyes = part(), fx = hx, fy = 25 + hy, m = o.mouth || 0;
  [-1, 1].forEach(function (s) { var q = part(); q.limb([[fx + s * 8, fy + 19, 7], [fx + s * (10 + m * 5), fy + 31, 5.6]], "plum", 0); q.limb([[fx + s * (10 + m * 5), fy + 35, 3], [fx + s * (4 + m * 6), fy + 46 - m * 2, 0.9]], "bone", 0); q.ink(); fc.stamp(q); });
  var mask = part(); mask.body(fx, fy, 28, 30, 0, "bone", 0, function (u, v, k) {
    if (v > 0.2 && Math.abs(u) > 1.04 - (v - 0.2) * 0.62) return null; // down to a chin
    if (v < -0.62 + 0.25 * u * u) return ["plum", Math.max(1, k)]; // her hair, parted
    if (Math.abs(u) < 0.03 && v < -0.2) return k - 1;
    if (v > 0.32 && v < 0.62 && Math.abs(Math.abs(u) - 0.42 - (v - 0.32) * 0.3) < 0.04) return k - 1; // old lines
    if (Math.abs(v - 0.66) < 0.035 && Math.abs(u) < 0.2) return 0;
    return clamp(k + 1, 1, 4);
  }); mask.ink(); fc.stamp(mask);
  var lk = o.look || [0, 0.3], lid = o.lid == null ? 0.45 : o.lid;
  [[10, 2, 7.4], [6, -11, 3.3], [19, -8, 3.6], [22, 4, 2.3]].forEach(function (e, n) { [-1, 1].forEach(function (s) {
    var x = fx + s * e[0], y = fy + e[1];
    if (n === 0) ey.body(x, y + 2, 9.2, 8.8, 0, "bone", 0, function (u, v) { return v > 0.35 ? 1 : null; }); // bags under them
    if (lid > 0.95) { ey.body(x, y, e[2], e[2] * 0.9, 0, "plum", 0, function (u, v, k) { return n ? 2 : Math.abs(v - 0.55 + u * u * 0.5) < 0.16 ? 0 : k; }); return; }
    var c = part(); c.body(x, y, e[2] + 1, e[2] + 1, 0, "ink", 0, function () { return 0; }); ey.stamp(c);
    if (n === 0) ey.eye(x, y, e[2], "amber", lk[0], lk[1], lid, 0, "plum"); else ey.body(x, y, e[2], e[2], 0, "amber", 0, function (u, v) { return v < -1 + 2 * lid ? ["plum", 2] : u < -0.1 && v < 0.2 ? 4 : 2; });
  }); });
  // her two front arms, and what is in their hands
  var ar = L.arms = part(), th = L.needles = part();
  [1, -1].forEach(function (s, n) {
    var a = o.arms[n] || o.arms[0], e = a[0], h = a[1], ang = s > 0 ? a[2] : PI - a[2], len = a[3], q = part(), z = part();
    if (len) { needle(z, s * h[0], h[1], ang, len); z.ink(); th.stamp(z); }
    q.jointed([[s * 26, 36], [s * e[0], e[1]], [s * h[0], h[1]]], 7, "plum", "bone", "gold", 0);
    for (i = -1; i < 2; i++) q.limb([[s * h[0] - 4, h[1] + i * 3.4, 1.7], [s * h[0] + 4, h[1] + i * 3.4 + 0.8, 1.5]], "bone", 1);
    q.ink(); ar.stamp(q);
  });
  if (o.knit) { // lace, with the row she is on in gold
    var kn = L.knit = part(), kx = 0, ky = o.knit[0], long = o.knit[1], sw = wave(sway) * 3; kn.keep = true;
    for (var y = 0; y < long; y++) for (var x = -13; x <= 13; x++) {
      var end = long - 5 * Math.abs(Math.sin((x + 13) / 26 * PI * 3)); if (y > end) continue;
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
add(4, function (u, k) { return copy(blend(REST, RAISE, [0.35, 0.8, 1, 1][Math.round(k * 3)]), { knit: null, sway: k * 0.3, y: k > 0.9 ? -2 : 0 }); }); // raise
add(2, function (u, k) { return copy(PIERCE, { y: 5 - 3 * k }); }); // pierce
add(4, function (u) { var w = wave(u) * 5; return copy(PIERCE, { sway: u, glow: 1 + 0.25 * wave(u), lid: 0.15, lean: 0.05 * wave(u), mouth: 0.8, arms: [[[52, 50 - w], [62, 78 - w], 1.35, 26], [[54, 36 + w], [80, 40 + w], 0.1, 84]] }); }); // stuck
add(3, function (u, k) { return copy(blend(REST, HEMUP, [0.5, 1, 1.12][Math.round(k * 2)]), { knit: null }); }); // hem: both needles up...
add(4, function (u, k, n) { var o = copy(HEM, { sway: u }); if (n > 1) o.arms = [HEM.arms[1], HEM.arms[0]]; if (n % 2) o.arms = [blend(HEM.arms[0], HEM.arms[1], 0.5), blend(HEM.arms[0], HEM.arms[1], 0.5)]; return o; }); // ...and stitching
add(4, function (u, k) { return copy(blend(REST, WIDE, [0.4, 0.85, 1.04, 1][Math.round(k * 3)]), { knit: null, breath: 3 * k }); }); // wide
add(2, function (u, k) { return copy(blend(WIDE, HUG, k ? 1 : 0.75), {}); }); // hug
add(6, function (u) { return copy(ROPE, { sway: u, lean: 0.03 * wave(u), arms: [ROPE.arms[0], [[56 + 6 * wave(u + 0.25), 14 + 8 * wave(u)], [88 + 14 * wave(u + 0.25), -4 + 20 * wave(u)], 0, 0]] }); }); // rope
add(4, function (u, k) { return k < 0.5 ? copy(blend(REST, YANK, 0.6 + 1.2 * k), { knit: null }) : blend(YANK, FLUNG, 1.5 * k - 0.5); }); // yank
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
add(4, function (u, k) { return copy(blend(STAND, LRAISE, [0.35, 0.8, 1, 1][Math.round(k * 3)]), { sway: k * 0.3 }); }); // low raise
add(2, function () { return LPIERCE; }); // low pierce
add(4, function (u) { var w = wave(u) * 4; return copy(LPIERCE, { sway: u, glow: 1 + 0.25 * wave(u), lid: 0.15, mouth: 0.8, lean: 0.03 * wave(u), arms: [[[62, 18 - w], [84, 24 - w], 0.95, 26], LPIERCE.arms[1]] }); }); // low stuck
add(3, function (u, k) { return blend(STAND, LUP, [0.5, 1, 1.12][Math.round(k * 2)]); }); // low hem
add(4, function (u, k, n) { var o = copy(LHEM, { sway: u }), a = LHEM.arms, m = blend(a[0], a[1], 0.5); o.arms = n % 2 ? [m, m] : n ? [a[1], a[0]] : a; return o; }); // low stitch
add(4, function (u, k) { return copy(blend(STAND, LWIDE, [0.4, 0.85, 1.04, 1][Math.round(k * 3)]), { breath: 3 * k }); }); // low wide
add(2, function (u, k) { return blend(LWIDE, LHUG, k ? 1 : 0.75); }); // low hug
add(4, function (u) { return copy(SLUMP, { sway: u, breath: 2 * wave(u), head: [4 * wave(u), 9 + 2 * wave(u * 2)], lid: 0.75 + 0.15 * wave(u) }); }); // slump
draw(frames, pose);

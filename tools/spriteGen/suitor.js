// The Suitor, seen from in front: a small lean spider with a fan of torn feathers at his back, each with an eye on it that isn't
// one, and a bundle he hangs from as from a balloon. The origin is the middle of the box he is hit in (70x40). His second set of
// rows has the bundle, the first hasn't, for while it is on its way to you.
// fan: 0..1 how far it is open, fanA: the way it points (radians), fanR: how long; gift: [x, y, how turned]; hands: right, left
// [elbow, hand]; legs: for the right side [knee, foot], the left mirrored, moved by left; look: [x, y]; lid; mood: joy, dizzy, sad, ouch
DEF = { amp: 4, handAmp: 1.5, fan: 0.15, fanA: -PI / 2, fanR: 74, look: [0.5, 0] };
function pose(o) {
  var L = {}, i, rot = o.rot || 0, sq = o.squash || 0, by = o.y || 0, look = o.look || [0.5, 0], sway = o.sway || 0;
  function part() { return turned(rot, 0, 0, o.x || 0, by); }
  // the fan: feathers of light, an eye on each
  var fan = L.fan = part(), open = o.fan == null ? 0.15 : o.fan, A = o.fanA == null ? -PI / 2 : o.fanA, R1 = o.fanR || 74, half = 0.16 + open * 1.32, n = 7; fan.keep = true;
  for (var y = -110; y <= 110; y++) for (var x = -120; x <= 120; x++) {
    var dx = x, dy = y - 2, d = Math.sqrt(dx * dx + dy * dy); if (d < 8 || d > R1 + 4) continue;
    var a = Math.atan2(dy, dx) - A; while (a > PI) a -= 2 * PI; while (a < -PI) a += 2 * PI;
    if (Math.abs(a) > half) continue;
    var f = (a / half + 1) / 2 * n, g = f - Math.floor(f), m = Math.abs(g - 0.5) * 2, long = 0.8 + 0.2 * hash(Math.floor(f), 4), end = R1 * long * (1 - 0.16 * m * m), r = d / end;
    if (r > 1 || r > 0.62 && hash(Math.floor(f), Math.floor(d / 5) + (g > 0.5 ? 9 : 0)) > 0.8 && m > 0.45 || r > 0.4 && m > 0.93) continue; // torn
    var ex = (g - 0.5) * 2 * half / n * d, ey = d - end * 0.74, e = Math.sqrt(ex * ex * (open > 0.5 ? 1 : 4) + ey * ey * 0.7), barb = Math.floor(d - m * 5) % 4 === 0, c;
    if (e < 3) c = ["ink", 0]; else if (e < 5) c = ["gold", 3]; else if (e < 7) c = ["rose", 2]; else if (r > 0.94) c = ["gold", 1];
    else if (m < 0.1) c = ["bone", 2]; // the quill
    else if (r > 0.55) c = ["peacock", (r > 0.88 ? 1 : 2) + (barb ? 1 : 0)]; else if (r > 0.3) c = ["rose", 2 + (barb ? 1 : 0)]; else c = ["fur", 1];
    fan.dot(x, y, c[0], c[1]);
  }
  fan.ink();
  // six thin legs, much too long for him
  var far = L.legsFar = part(), near = L.legsNear = part();
  [1, -1].forEach(function (s) { o.legs.forEach(function (g0, k) {
    var g = o.left && s < 0 ? o.left[k] : g0, w = wave(sway + k * 0.3 + (s > 0 ? 0 : 0.45)) * (o.amp == null ? 4 : o.amp), q = part(), big = o.tight ? 1 : 1.28, kn = [g[0][0] * big, g[0][1] * big - (o.tight ? 0 : 7)], ft = [g[1][0] * big, g[1][1] * big];
    q.jointed([[s * (11 - k * 2), 1 + k * 3], [s * kn[0], kn[1] + w * 0.4], [s * (kn[0] * 0.35 + ft[0] * 0.65 + 3), kn[1] * 0.45 + ft[1] * 0.55 + w * 0.7], [s * (ft[0] + w * 0.6), ft[1] + w]], 3.9, "fur", "cream", "cream", k === 0 ? 1 : 0);
    q.ink(); (k === 0 ? far : near).stamp(q);
  }); });
  // the abdomen, over and behind his head
  var be = L.belly = part(); be.body(0, -12 + sq * 3, 18 - sq * 3, 16 + sq * 4, PI / 2, "fur", 0.1, function (a, b, k) { var au = Math.abs(b), z = (a * 4.5 + au * 2.4 + 20) % 1; return z < 0.26 && au < 0.8 ? ["cream", clamp(k - 1, 0, 3)] : hash(Math.round(a * 20), Math.round(b * 17)) > 0.82 ? k + 1 : k; });
  for (i = 0; i < 17; i++) { var ha = -PI + i / 16 * PI, hc = Math.cos(ha), hs = Math.sin(ha), hl = 3 + hash(i, 6) * 4; be.line([[hc * (15 + sq * 4), -12 + hs * 17], [hc * (15 + sq * 4 + hl), -12 + hs * (17 + hl)]], "fur", 2); } be.ink();
  var hd = L.head = part(), hx = o.head ? o.head[0] : 0, hy = 7 + (o.head ? o.head[1] : 0), ajar = o.wide || o.mood === "joy" ? 3 : 0;
  [1, -1].forEach(function (s) { var q = part(), w = wave(sway * 2 + s * 0.2) * 1.5; // feelers, never still, and his jaws
    q.limb([[hx + s * 9, hy + 6, 2.6], [hx + s * 15, hy + 13 + w, 2.4], [hx + s * 10, hy + 21 + w, 1.7]], "cream", 1); q.ink(); hd.stamp(q); q = part();
    q.body(hx + s * (4.5 + ajar * 0.5), hy + 13, 7.5, 4.6, PI / 2, "fur", 0); q.tube([[hx + s * (5 + ajar), hy + 19, 2], [hx + s * (4.5 + ajar), hy + 24, 1.5], [hx + s * (1 + ajar), hy + 28, 0.6]], "bone", function (t, v, k) { return t > 0.7 ? 0 : k; }); q.ink(); hd.stamp(q); });
  var sk = part(); sk.body(hx, hy, 21 + sq * 3, 16 - sq * 2, 0, "fur", 0, function (u, v, k) { return v < 0.1 && Math.abs(Math.abs(u) - 0.34 + v * 0.2) < 0.09 ? ["cream", clamp(k, 0, 3)] : hash(Math.round(u * 16), Math.round(v * 12)) > 0.82 ? k + 1 : k; }); sk.ink(); hd.stamp(sk);
  for (i = -4; i <= 4; i++) hd.line([[hx + i * 3.8, hy - 15 + Math.abs(i)], [hx + i * 5, hy - 22 + Math.abs(i) * 1.6 - hash(i + 7, 1) * 3]], i % 2 ? "cream" : "fur", 3);
  // eight eyes; how bright they are is all his face says
  var ey = L.eyes = part(), mood = o.mood, lit = o.lid > 0.95 ? 0 : mood === "dizzy" ? (wave(sway) > 0 ? 0.45 : 0.2) : mood === "sad" ? 0.35 : mood === "ouch" ? 0.6 : mood === "joy" || o.wide ? 1.25 : 0.95; ey.keep = true;
  [[6.4, 2, 5.6], [16, -1, 3.2], [5, -8, 1.9], [11.5, -8, 1.7]].forEach(function (e) { [1, -1].forEach(function (s) { bead(ey, hx + s * e[0], hy + e[1], e[2], "sky", lit); }); });
  if (o.gift) { var gf = L.gift = part(); present(gf, o.gift[0], o.gift[1], 17, sway, o.gift[2]); }
  var hn = L.hands = part();
  [1, -1].forEach(function (s, k) { var h = o.hands[k] || o.hands[0], q = part(), w = wave(sway + k * 0.4) * (o.handAmp == null ? 1.5 : o.handAmp);
    q.jointed([[s * 21, 11], [s * Math.max(h[0][0], 25), h[0][1] + w * 0.5], [s * h[1][0], h[1][1] + w]], 4, "fur", "cream", "cream", 0); q.ink(); hn.stamp(q); });
  return L;
}
var HANG = [[[42, -8], [60, 10]], [[40, 14], [52, 38]], [[25, 27], [30, 52]]], UP = [[[46, -30], [16, -58]], [[46, -30], [16, -58]]];
var HOVER = { legs: HANG, hands: UP, gift: [0, -66, 0], fan: 0.12, fanA: PI / 2, fanR: 58, look: [0.8, 0.1] };
var SHOW = { legs: [[[46, -14], [70, -4]], [[44, 14], [62, 34]], [[24, 30], [36, 50]]], hands: [[[36, -38], [15, -64]], [[36, -38], [15, -64]]], gift: [0, -76, 0], fan: 1, fanR: 84, mood: "joy" };
var AIM = { legs: [[[42, -20], [50, -42]], [[44, 0], [58, -18]], [[34, 22], [48, 10]]], hands: [[[32, 26], [16, 40]], [[32, 26], [16, 40]]], gift: [0, 42, 0], fan: 1, fanR: 84, look: [0, 1], head: [0, -2] };
var DIVE = { legs: [[[34, -26], [30, -66]], [[42, -16], [46, -56]], [[36, 4], [56, -36]]], hands: [[[24, 34], [14, 46]], [[24, 34], [14, 46]]], gift: [0, 54, 0], fan: 0.1, fanR: 100, look: [0, 1], wide: true, amp: 2, y: -4 };
var OFFER = { legs: HANG, hands: [[[42, 12], [44, 40]], [[36, -28], [30, -46]]], gift: [40, 50, 0.3], fan: 0.75, fanR: 80, look: [0.2, 1], head: [2, 2] };
var REEL = { legs: [[[34, -26], [58, -44]], [[46, 8], [68, -8]], [[34, 26], [54, 44]]], hands: [[[38, 18], [15, 24]], [[38, 18], [15, 24]]], gift: [0, 30, 0], fan: 0.25, fanA: PI, fanR: 74, wide: true, look: [0, 0], amp: 7 };
var SKID = { rot: -0.22, legs: [[[44, -26], [72, -34]], [[48, 2], [78, -2]], [[38, 20], [64, 22]]], hands: [[[44, 8], [36, -14]], [[36, 22], [16, 26]]], gift: [38, 20, 0.4], fan: 0.3, fanA: PI + 0.2, fanR: 96, mood: "ouch", amp: 3 };
var CLING = { legs: [[[44, -26], [50, -56]], [[52, -8], [72, -40]], [[36, 14], [60, 4]]], hands: [[[30, 26], [15, 36]], [[30, 26], [15, 36]]], gift: [0, 38, 0], fan: 0.5, fanA: PI / 2, fanR: 70, look: [0, 1], squash: 0.6 };
var BALL = { tight: true, legs: [[[34, -18], [20, -32]], [[38, 4], [30, 24]], [[24, 24], [6, 32]]], hands: [[[30, 14], [13, 22]], [[30, 14], [13, 22]]], gift: [0, 26, 0], fan: 1, fanR: 50, mood: "ouch", amp: 1 };
var STUCK = { legs: [[[50, 2], [74, 16]], [[42, 18], [58, 18]], [[26, 24], [34, 18]]], hands: [[[36, 4], [50, -12]], [[40, 22], [32, 18]]], gift: [42, 14, 0.7], fan: 0.4, fanA: -PI / 2 + 0.7, fanR: 60, mood: "dizzy", squash: 0.6, y: 3, amp: 2 };
var GRIEF = { tight: true, legs: [[[34, 6], [44, 30]], [[30, 20], [34, 42]], [[18, 28], [16, 46]]], hands: [[[32, 20], [14, 26]], [[32, 20], [14, 26]]], gift: [0, 30, 0], fan: 0.02, fanA: PI / 2, fanR: 52, mood: "sad", look: [0.3, -0.5], amp: 1.5 };
var LIMP = { tight: true, legs: [[[30, 12], [16, 34]], [[26, 22], [12, 42]], [[18, 28], [5, 46]]], hands: [[[28, 18], [12, 28]], [[28, 18], [12, 28]]], gift: null, fan: 0.02, fanA: PI / 2, fanR: 50, lid: 1, amp: 1 };
var HOLD = { legs: HANG, hands: [[[34, 24], [16, 32]], [[44, 2], [58, -14]]], gift: [6, 36, 0.1], fan: 0.5, fanA: -PI / 2 + 0.4, fanR: 74, mood: "joy", amp: 2 };
var frames = [];
function add(n, f) { for (var i = 0; i < n; i++) frames.push(f(i / n, i / Math.max(1, n - 1), i)); } // u: through a loop, k: from first to last
add(8, function (u, k, n) { return copy(HOVER, { sway: u, y: Math.round(2.5 * wave(u)), rot: 0.07 * wave(u + 0.25), gift: [5 * wave(u + 0.1), -66 - 2 * wave(u), 0.12 * wave(u)], fan: 0.12 + 0.1 * Math.max(0, wave(u)) }); }); // hover
add(4, function (u, k, n) { return copy(SHOW, { sway: u, y: n % 2 ? -4 : 0, rot: 0.08 * wave(u), fan: 0.94 + 0.06 * wave(u) }); }); // show
add(4, function (u, k, n) { return copy(blend(HOVER, AIM, [0, 1.05, 1, 1][n]), { fan: [0.12, 1.08, 0.97, 1][n], fanA: n ? -PI / 2 : PI / 2, // it sweeps up as it opens
    y: [0, -7, -6, -6][n], sway: u, rot: n === 3 ? 0.03 : n === 2 ? -0.03 : 0 }); }); // aim
add(2, function (u, k) { return copy(DIVE, { sway: u, fan: 0.1 + 0.07 * k, fanR: 100 + 4 * k }); }); // dive
add(4, function (u, k, n) { return copy(blend(HOVER, OFFER, [0, 0.9, 1, 1][n]), { fanA: n ? -PI / 2 : PI / 2, fan: [0.12, 0.8, 0.75, 0.75][n], sway: u }); }); // offer
add(4, function (u) { return copy(REEL, { sway: u, rot: 0.3 * wave(u) }); }); // reel
add(2, function (u, k) { return copy(SKID, { sway: u, rot: -0.22 + 0.08 * k, fan: 0.3 + 0.08 * k }); }); // skid
add(2, function (u, k) { return copy(CLING, { sway: u, y: -2 * k }); }); // cling
add(2, function (u) { return copy(BALL, { sway: u }); }); // ball
add(4, function (u) { return copy(STUCK, { sway: u, rot: 0.08 * wave(u), fanA: STUCK.fanA + 0.12 * wave(u) }); }); // stuck
add(4, function (u) { return copy(GRIEF, { sway: u, y: Math.round(1.5 * wave(u)) }); }); // grief
add(2, function (u, k) { return copy(LIMP, { sway: u, rot: 0.05 * (k * 2 - 1) }); }); // limp
add(4, function (u) { return copy(HOLD, { sway: u, y: Math.round(wave(u)), rot: -0.08 + 0.03 * wave(u) }); }); // hold
draw(frames, pose, ["gift"]);

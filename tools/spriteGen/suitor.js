// The Suitor, seen from in front: small, all eyes, dressed up, with a peacock's fan at his back and a present he hangs from
// as from a balloon. The origin is the middle of the box he is hit in (70x40). His second set of rows has the present, the
// first hasn't, for while it is on its way to you.
// fan: 0..1 how far it is open, fanA: the way it points (radians), fanR: how long; gift: [x, y, how turned]; hands: right, left
// [elbow, hand]; legs: for the right side [knee, foot], the left mirrored, moved by left; look: [x, y]; lid; mood: joy, dizzy, sad, ouch
function pose(o) {
  var L = {}, i, rot = o.rot || 0, sq = o.squash || 0, by = o.y || 0, look = o.look || [0.5, 0], sway = o.sway || 0;
  function part() { return turned(rot, 0, 0, o.x || 0, by); }
  // the fan: feathers of light, an eye on each
  var fan = L.fan = part(), open = o.fan == null ? 0.15 : o.fan, A = o.fanA == null ? -PI / 2 : o.fanA, R1 = o.fanR || 74, half = 0.16 + open * 1.32, n = 9; fan.keep = true;
  for (var y = -110; y <= 110; y++) for (var x = -120; x <= 120; x++) {
    var dx = x, dy = y - 2, d = Math.sqrt(dx * dx + dy * dy); if (d < 8 || d > R1 + 4) continue;
    var a = Math.atan2(dy, dx) - A; while (a > PI) a -= 2 * PI; while (a < -PI) a += 2 * PI;
    if (Math.abs(a) > half) continue;
    var f = (a / half + 1) / 2 * n, g = f - Math.floor(f), m = Math.abs(g - 0.5) * 2, end = R1 * (0.9 + 0.1 * Math.cos(a)) + 4 * Math.sqrt(1 - m * m) - 4, r = d / end;
    if (r > 1) continue;
    var ex = (g - 0.5) * 2 * half / n * d, ey = d - end * 0.8, e = Math.sqrt(ex * ex * (open > 0.5 ? 1 : 4) + ey * ey * 0.8), bright = Math.floor(f) % 2, c;
    if (e < 3) c = ["gold", 4]; else if (e < 5) c = ["rose", 1]; else if (e < 7.4) c = ["gold", 3];
    else if (m > 0.88 && r > 0.25) c = ["peacock", 0];
    else if (r > 0.94) c = ["gold", 2]; else if (r > 0.6) c = ["peacock", 2 + bright + (Math.floor(d) % 4 === 0 ? 1 : 0)]; else if (r > 0.52) c = ["gold", 2]; else if (r > 0.3) c = ["rose", 2 + (Math.floor(d) % 4 === 0 ? 1 : 0) - bright]; else c = ["rose", 1];
    fan.dot(x, y, c[0], c[1]);
  }
  fan.ink();
  // six furry legs in striped stockings
  var far = L.legsFar = part(), near = L.legsNear = part();
  [1, -1].forEach(function (s) { o.legs.forEach(function (g0, k) {
    var g = o.left && s < 0 ? o.left[k] : g0, w = wave(sway + k * 0.3 + (s > 0 ? 0 : 0.45)) * (o.amp == null ? 4 : o.amp), q = part(), h = [s * (15 - k), 5 + k * 3], kn = [s * g[0][0], g[0][1] + w * 0.5], ft = [s * (g[1][0] + w * 0.6), g[1][1] + w];
    q.tube([[h[0], h[1], 5], [(h[0] + kn[0]) / 2, (h[1] + kn[1]) / 2 - 1, 5.2], [kn[0], kn[1], 4.2], [(kn[0] + ft[0]) / 2 + s * 2, (kn[1] + ft[1]) / 2, 3.4], [ft[0], ft[1], 1.9]], "fur", function (t, v, c, d) { return t > 0.5 && d % 9 < 4 ? ["cream", clamp(c, 0, 4)] : t > 0.95 ? 0 : c; }, k === 0 ? 1 : 0);
    q.ink(); (k === 0 ? far : near).stamp(q);
  }); });
  var be = L.belly = part(); be.body(0, 9, 19 + sq * 6, 15 - sq * 4, 0, "fur", 0, function (u, v, k) { return Math.abs(Math.sin(v * 7 + u * u * 3)) < 0.3 ? ["cream", clamp(k, 0, 3)] : k; }); be.ink();
  // his head is most of him
  var hd = L.head = part(), hx = o.head ? o.head[0] : 0, hy = -5 + (o.head ? o.head[1] : 0), rx = 29 + sq * 5, ry = 21 - sq * 4;
  hd.body(hx, hy, rx, ry, 0, "fur", 0, function (u, v, k, nx, ny) {
    if (v < -0.45 && Math.abs(u) < 0.2 + (v + 1) * 0.12) return ["cream", clamp(k, 1, 4)]; // a parting, combed
    if (v > 0.5) return ["cream", clamp(k + 1, 1, 4)]; // his moustache
    return hash(Math.round(u * 14), Math.round(v * 9)) > 0.82 ? k + 1 : k;
  });
  for (i = -4; i <= 4; i++) hd.limb([[hx + i * 5, hy - ry + Math.abs(i) * 1.3 + 1, 1.8], [hx + i * 6.4, hy - ry - 6 + Math.abs(i) * 2.2, 0.8]], i === 0 ? "cream" : "fur", 0);
  [1, -1].forEach(function (s) { var w = wave(sway * 2 + s * 0.2) * 1.5; hd.limb([[hx + s * 6, hy + ry - 4, 4.4], [hx + s * (8 + w * 0.3), hy + ry + 5 + w, 3.6]], "cream", 0); }); // feelers, never still
  hd.ink();
  var ey = L.eyes = part(), mood = o.mood; ey.keep = true;
  [1, -1].forEach(function (s) {
    var big = hx + s * 11, yy = hy + 0.5;
    ey.body(hx + s * 24.5, hy - 5, 4.4, 4.4, 0, "ink", 0, function () { return 0; }); ey.body(hx + s * 24.5, hy - 5, 3.3, 3.3, 0, "sky", 0, function (u, v) { return u < 0 && v < 0 ? 4 : 2; });
    ey.body(big, yy, 10.6, 10.6, 0, "ink", 0, function () { return 0; });
    if (mood === "joy" || mood === "ouch") { ey.body(big, yy, 9.6, 9.6, 0, "fur", 0, function (u, v, k) { return k; });
      if (mood === "joy") ey.limb([[big - 6, yy + 2, 1.2], [big, yy - 4, 1.4], [big + 6, yy + 2, 1.2]], "ink", 0); else ey.limb([[big + s * 5, yy - 4, 1.2], [big - s * 5, yy, 1.4], [big + s * 5, yy + 4, 1.2]], "ink", 0); return; }
    if (mood === "dizzy") { ey.body(big, yy, 9.6, 9.6, 0, "sky", 0, function (u, v) { var t = Math.atan2(v, u) / (2 * PI) + sway, d = Math.sqrt(u * u + v * v) * 2; return (d - t * s + 4) % 1 < 0.4 ? 0 : 4; }); return; }
    var px = clamp(look[0], -1, 1) * 3, py = clamp(look[1], -1, 1) * 3, pr = o.wide ? 3.4 : 5.4;
    ey.body(big, yy, 9.6, 9.6, 0, "sky", 0, function (u, v) { var X = u * 9.6 - px, Y = v * 9.6 - py, d = X * X + Y * Y; return d < pr * pr ? 0 : d < (pr + 2) * (pr + 2) ? 1 : v > 0.45 ? 4 : v > 0 ? 3 : 2; });
    ey.body(big + px * 0.4 - 3.4, yy + py * 0.4 - 3.6, 2.5, 2.5, 0, "sky", 0, function () { return 5; }); ey.dot(big + px + 3, yy + py + 3, "sky", 5); ey.dot(big + px + 2, yy + py + 3, "sky", 5);
    if (mood === "sad") { ey.body(big, yy, 9.8, 9.8, 0, "fur", 0, function (u, v, k) { return v < -0.3 + u * s * 0.5 ? (v > -0.48 + u * s * 0.5 ? 0 : k) : null; }); ey.body(big + s * 5, yy + 8 + (sway * 10) % 8, 1.7, 2.4, 0, "sky", 0, function () { return 4; }); }
    if (o.lid) ey.body(big, yy, 9.8, 9.8, 0, "fur", 0, function (u, v, k) { return v < -1 + 2 * o.lid ? (v > -1.2 + 2 * o.lid ? 0 : k) : null; });
  });
  if (o.lid > 0.95) [1, -1].forEach(function (s) { ey.limb([[hx + s * 11 - 6, hy + 2, 1], [hx + s * 11, hy + 5, 1.2], [hx + s * 11 + 6, hy + 2, 1]], "ink", 0); });
  // a bow tie of her lace, his best
  var sc = L.scarf = part(), bx = hx, bb = hy + ry + 7;
  [1, -1].forEach(function (s) { sc.limb([[bx + s * 2, bb, 2], [bx + s * 11, bb - 4, 4], [bx + s * 11, bb + 4, 4], [bx + s * 2, bb, 2]], "bone", 0); }); sc.body(bx, bb, 3.6, 3.6, 0, "gold"); sc.ink();
  if (o.gift) { var gf = L.gift = part(); present(gf, o.gift[0], o.gift[1], 17, sway, o.gift[2]); }
  var hn = L.hands = part();
  [1, -1].forEach(function (s, k) { var h = o.hands[k] || o.hands[0], q = part(), w = wave(sway + k * 0.4) * (o.handAmp == null ? 1.5 : o.handAmp);
    q.tube([[s * 20, 6, 4.8], [s * h[0][0], h[0][1] + w * 0.5, 4.4], [s * h[1][0], h[1][1] + w, 2.8]], "fur", function (t, v, c, d) { return d % 10 < 4 ? ["cream", clamp(c, 0, 4)] : c; });
    q.body(s * h[1][0], h[1][1] + w, 3.4, 3.4, 0, "bone"); q.ink(); hn.stamp(q); });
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
var BALL = { legs: [[[34, -18], [20, -32]], [[38, 4], [30, 24]], [[24, 24], [6, 32]]], hands: [[[30, 14], [13, 22]], [[30, 14], [13, 22]]], gift: [0, 26, 0], fan: 1, fanR: 50, mood: "ouch", amp: 1 };
var STUCK = { legs: [[[50, 2], [74, 16]], [[42, 18], [58, 18]], [[26, 24], [34, 18]]], hands: [[[36, 4], [50, -12]], [[40, 22], [32, 18]]], gift: [42, 14, 0.7], fan: 0.4, fanA: -PI / 2 + 0.7, fanR: 60, mood: "dizzy", squash: 0.6, y: 3, amp: 2 };
var GRIEF = { legs: [[[34, 6], [44, 30]], [[30, 20], [34, 42]], [[18, 28], [16, 46]]], hands: [[[32, 20], [14, 26]], [[32, 20], [14, 26]]], gift: [0, 30, 0], fan: 0.02, fanA: PI / 2, fanR: 52, mood: "sad", look: [0.3, -0.5], amp: 1.5 };
var LIMP = { legs: [[[30, 12], [16, 34]], [[26, 22], [12, 42]], [[18, 28], [5, 46]]], hands: [[[28, 18], [12, 28]], [[28, 18], [12, 28]]], gift: null, fan: 0.02, fanA: PI / 2, fanR: 50, lid: 1, amp: 1 };
var HOLD = { legs: HANG, hands: [[[34, 24], [16, 32]], [[44, 2], [58, -14]]], gift: [6, 36, 0.1], fan: 0.5, fanA: -PI / 2 + 0.4, fanR: 74, mood: "joy", amp: 2 };
var frames = [];
function add(n, f) { for (var i = 0; i < n; i++) frames.push(f(i / n, i / Math.max(1, n - 1), i)); } // u: through a loop, k: from first to last
add(8, function (u, k, n) { return copy(HOVER, { sway: u, y: Math.round(2.5 * wave(u)), rot: 0.07 * wave(u + 0.25), gift: [5 * wave(u + 0.1), -66 - 2 * wave(u), 0.12 * wave(u)], fan: 0.12 + 0.1 * Math.max(0, wave(u)), lid: n === 5 ? 1 : 0 }); }); // hover
add(4, function (u, k, n) { return copy(SHOW, { sway: u, y: n % 2 ? -4 : 0, rot: 0.08 * wave(u), fan: 0.94 + 0.06 * wave(u) }); }); // show
add(4, function (u, k, n) { return copy(blend(HOVER, AIM, [0.55, 1.05, 1, 1][n]), { fan: [0.5, 1.08, 0.97, 1][n], fanA: -PI / 2, y: [-4, -7, -6, -6][n], sway: u, rot: n === 3 ? 0.03 : n === 2 ? -0.03 : 0 }); }); // aim
add(2, function (u, k) { return copy(DIVE, { sway: u, fan: 0.1 + 0.07 * k, fanR: 100 + 4 * k }); }); // dive
add(4, function (u, k, n) { return copy(blend(HOVER, OFFER, [0.5, 0.9, 1, 1][n]), { fanA: -PI / 2, fan: [0.4, 0.8, 0.75, 0.75][n], sway: u }); }); // offer
add(4, function (u) { return copy(REEL, { sway: u, rot: 0.3 * wave(u) }); }); // reel
add(2, function (u, k) { return copy(SKID, { sway: u, rot: -0.22 + 0.08 * k, fan: 0.3 + 0.08 * k }); }); // skid
add(2, function (u, k) { return copy(CLING, { sway: u, y: -2 * k }); }); // cling
add(2, function (u) { return copy(BALL, { sway: u }); }); // ball
add(4, function (u) { return copy(STUCK, { sway: u, rot: 0.08 * wave(u), fanA: STUCK.fanA + 0.12 * wave(u) }); }); // stuck
add(4, function (u) { return copy(GRIEF, { sway: u, y: Math.round(1.5 * wave(u)) }); }); // grief
add(2, function (u, k) { return copy(LIMP, { sway: u, rot: 0.05 * (k * 2 - 1) }); }); // limp
add(4, function (u) { return copy(HOLD, { sway: u, y: Math.round(wave(u)), rot: -0.08 + 0.03 * wave(u) }); }); // hold
draw(frames, pose, ["gift"]);

// The frog: a lanky red-eyed tree frog. Faces right, its feet on the origin; the game draws it 3 px higher than here.
// Hands and feet are placed, and knees and elbows worked out from bones of fixed length. Its poses, and where the tongue
// goes, are part of how the game plays: sprites/player/frog.lua has the tongue's boxes, so keep the tongue inside them.
// The game turns blues grey while the dash is spent (flankShader in libs/player.lua): only the flanks may be this blue.
R.green = ["#10343a", "#1c6a40", "#38a436", "#6cd034", "#aef04c", "#f0ffa8"];
R.cream = ["#54465c", "#988678", "#d2c49e", "#f4eac4", "#fffce6", "#ffffff"];
R.blue = ["#1a1650", "#2a3288", "#3a58c8", "#5a86f0", "#8cb0ff", "#8cb0ff"];
R.gold = ["#6a3c24", "#a87428", "#e0b43c", "#f8dc64", "#fff4a8", "#ffffff"];
R.orange = ["#561828", "#ac421c", "#ea741e", "#ffa238", "#ffce70", "#fff0ba"];
R.red = ["#480a26", "#901630", "#d42c1e", "#fc5830", "#ff9c68", "#ffffff"];
R.reed = ["#4e3630", "#8a6c42", "#c4a464", "#e6cc92", "#fbf0c4", "#ffffff"];
R.tongue = ["#5c163c", "#a62a54", "#e25478", "#ff88a0", "#ffc6d0", "#fff4f4"];
R.smear = ["#f0708c88", "#f47c96b0", "#f88ca4d0", "#ff9cb0e8", "#ffb4c4", "#fff0f0"];

var LIFT = 3, THIGH = 13.5, SHIN = 14, UPPER = 8.5, FORE = 9.5;
function rot(x, y, a) { return [x * Math.cos(a) - y * Math.sin(a), x * Math.sin(a) + y * Math.cos(a)]; }

// ---- posing. fans: the toes' angles around the foot's direction (degrees), and their lengths
function toes(a, b, c, l) { return { a: [a, b, c], l: l || [6.5, 8, 6.5] }; }
var FLAT = toes(-24, 6, 2, [5, 6.5, 11]), SPREAD = toes(-38, 0, 36), TRAIL = toes(-15, 0, 15), HAND = toes(-22, 0, 20);
// the joint between a and c for bones l1 and l2; bend picks the side. Pulls c in if it is out of reach
function joint(a, c, l1, l2, bend) {
  var dx = c[0] - a[0], dy = c[1] - a[1], d = Math.sqrt(dx * dx + dy * dy), ux = dx / d, uy = dy / d;
  var reach = clamp(d, Math.abs(l1 - l2) + 0.5, l1 + l2 - 0.05), along = (l1 * l1 - l2 * l2 + reach * reach) / (2 * reach), off = Math.sqrt(Math.max(0, l1 * l1 - along * along)) * bend;
  return [[a[0] + ux * along - uy * off, a[1] + uy * along + ux * off], [a[0] + ux * reach, a[1] + uy * reach]];
}
function leg(hip, heel, bend, toe, fan, len) {
  var j = joint(hip, heel, THIGH, SHIN, bend), l = Math.sqrt(toe[0] * toe[0] + toe[1] * toe[1]); len = len || 8.5;
  return [hip, j[0], j[1], [j[1][0] + toe[0] / l * len, j[1][1] + toe[1] / l * len], toe, fan];
}
function arm(shoulder, hand, bend, toe, fan) { var j = joint(shoulder, hand, UPPER, FORE, bend); return [shoulder, j[0], j[1], toe, fan]; }
// the trunk from the hips at an angle (negative = chest up), then the neck and head
function trunk(pelvis, angle, neck, headRot, o) {
  var p = { pelvis: pelvis, headRot: headRot, rp: 3.8, rc: 5.4, throat: 0, blink: 0, wind: 0, flap: 0 };
  p.chest = [pelvis[0] + Math.cos(angle) * 18, pelvis[1] + Math.sin(angle) * 18]; p.head = [p.chest[0] + Math.cos(neck) * 9, p.chest[1] + Math.sin(neck) * 9];
  for (var k in o || {}) p[k] = o[k];
  p.sf = [p.chest[0] + 4, p.chest[1] + 2]; p.sb = [p.chest[0] + 7, p.chest[1] + 2]; // the shoulders
  return p;
}
function copy(p) { return JSON.parse(JSON.stringify(p)); }
// a whole pose turned about a point, then moved
function turned(p, a, cx, cy, dx, dy) {
  p = copy(p); function at(v) { var r = rot(v[0] - cx, v[1] - cy, a); v[0] = cx + r[0] + (dx || 0); v[1] = cy + r[1] + (dy || 0); }
  at(p.pelvis); at(p.chest); at(p.head); p.headRot += a;
  [["legF", 4], ["legB", 4], ["armF", 3], ["armB", 3]].forEach(function (q) { for (var i = 0; i < q[1]; i++) at(p[q[0]][i]); p[q[0]][q[1]] = rot(p[q[0]][q[1]][0], p[q[0]][q[1]][1], a); });
  return p;
}
function mix(a, b, k) { // a pose between two
  if (typeof a === "number") return a + ((b || 0) - a) * k;
  if (typeof a !== "object") return a;
  var r = a instanceof Array ? [] : {}; for (var i in a) r[i] = mix(a[i], b[i], k); return r;
}
function doubled(list, loop) { // with a pose in between each two
  var r = []; list.forEach(function (p, i) { r.push(p); var q = list[i + 1] || loop && list[0]; if (q) r.push(mix(p, q, 0.5)); }); return r;
}

// ---- on the ground. sit: bob lowers the chest
function sit(throat, bob, blink) {
  var p = trunk([-15, -8], -0.56 + bob * 0.05, -0.8 + bob * 0.04, -0.2, { throat: throat, blink: blink || 0 });
  p.legF = [[-15, -9], [-3, -7], [-13, -3], [-6, -2], [1, 0], FLAT]; p.legB = [[-12, -9], [1, -8], [-9, -4], [0, -3], [1, 0], FLAT];
  p.armF = arm(p.sf, [7, -3], 1, [1, 0.1], FLAT); p.armB = arm(p.sb, [14, -4], 1, [1, 0.1], FLAT); return p;
}
function crouch(d, blink) { // knees up beside the back. d: 1 deepest .. 0 nearly sitting
  var p = trunk([-14, -8 + d], -0.5 + 0.38 * d, -0.6 + 0.2 * d, -0.12 * (1 - d), { blink: blink || 0, wind: 0.2 }), up = 12 + 6 * Math.min(d, 1), sf = p.sf, sb = p.sb;
  p.legF = [[-14, -7], [-5, -up], [-15, -4], [-7, -2], [1, 0], FLAT]; p.legB = [[-10, -8], [0, -up - 1], [-10, -5], [-1, -3], [1, 0], FLAT];
  p.armF = [sf, [sf[0] - 5, -6], [sf[0] + 3, -2], [1, 0], FLAT]; p.armB = [sb, [sb[0] + 1, -7], [sb[0] + 7, -3], [1, 0], FLAT]; return p;
}
function bound(pel, angle, neck, hr, heelF, toeF, heelB, handF, handB, toeH, fan) {
  var p = trunk(pel, angle, neck, hr, { rp: 3.5, wind: 1 });
  p.legF = leg([pel[0] - 1, pel[1] + 1], heelF, -1, toeF, fan || TRAIL); p.legB = leg([pel[0] + 1, pel[1]], heelB, -1, toeF, fan || TRAIL);
  p.armF = arm(p.sf, handF, 1, toeH, HAND); p.armB = arm(p.sb, handB, 1, toeH, HAND); return p;
}
var run = [crouch(0.8),
  bound([-9, -13], -0.42, -0.5, -0.2, [-33, -5], [-1, 0.35], [-29, -6], [18, -10], [23, -15], [1, 0.2]), // the legs fire while the toes still grip
  bound([-8, -18], -0.26, -0.4, -0.12, [-34, -11], [-1, 0.15], [-32, -15], [26, -17], [31, -23], [1, 0]),
  bound([-8, -20], -0.08, -0.2, 0, [-31, -20], [-1, -0.1], [-28, -24], [28, -16], [32, -20], [1, 0.15]),
  bound([-8, -19], 0.06, -0.1, 0.1, [-17, -12], [0.4, 1], [-12, -13], [26, -11], [30, -14], [1, 0.3], SPREAD),
  bound([-9, -16], 0.12, -0.05, 0.1, [-14, -8], [1, 0.4], [-8, -9], [22, -4], [27, -6], [1, 0.1], FLAT), // hands first
  crouch(1.1), crouch(1)];

// ---- in the air. rise: fold 0 straight .. 1 gathered under the body
function rise(fold, pitch) {
  var p = trunk([-7, -10], pitch, pitch - 0.1, pitch + 0.45, { rp: 3.4, rc: 5, wind: 1 }), fan = toes(-24, 0, 24);
  function foot(hx, sx, sy, fx, fy) { return leg([hx, -9], [sx + (fx - sx) * fold, sy + (fy - sy) * fold], -1, [-0.35 + 0.8 * fold, 1], fan, 10); }
  p.legF = foot(-7, -19, 16, -12, -1); p.legB = foot(-5, -11, 17.5, -5, 1);
  p.armF = arm(p.sf, [p.sf[0] + 1, p.sf[1] + 15], -1, [-0.4, 1], fan); p.armB = arm(p.sb, [p.sb[0] + 7, p.sb[1] + 13], -1, [0, 1], fan); return p;
}
function tuck(k) {
  var p = trunk([-11, -15], -0.3 + 0.2 * k, -0.45 + 0.2 * k, -0.1 + 0.1 * k, { wind: 0.6 }), fan = toes(-26, 0, 24);
  p.legF = leg([-11, -14], [-12, -8 + k], -1, [1, 0.35], fan); p.legB = leg([-8, -15], [-7, -9 + k], -1, [1, 0.35], fan);
  p.armF = arm(p.sf, [13, -8], 1, [1, 0.5], fan); p.armB = arm(p.sb, [18, -10], 1, [1, 0.4], fan); return p;
}
function fall(k, w) { // k: 0 opening .. 1 spread; w: a little flutter
  var p = trunk([-12, -19 - 3 * k], 0.02 + 0.1 * k, 0, 0.12 + 0.1 * k, { wind: 1.4 });
  p.legF = leg([-12, -18 - 3 * k], [-10 - k, -7 + 4 * k + w], -1, [0.45, 1], SPREAD, 9); p.legB = leg([-13, -19 - 3 * k], [-17 - 8 * k, -8 + 5 * k - w], 1, [-0.2, 1], SPREAD, 9);
  p.armF = arm(p.sf, [17 + 2 * k, -7 + 3 * k + w], 1, [0.7, 1], SPREAD); p.armB = arm(p.sb, [22 + 5 * k, -14 - 7 * k - w], 1, [1, -0.5], SPREAD); return p;
}
function wall(w) { // clinging to a wall on the right: belly to it, toe pads flat on it
  var p = trunk([-3, -9], -1.46, -1.15, -0.95, { rp: 3.6, rc: 5, wind: 0.3 }), pads = toes(-14, 2, 22, [10, 7, 4]), h = toes(-20, 5, 40);
  p.legF = leg([-3, -9], [5, -6 + w], -1, [0.75, -0.6], pads, 5); p.legB = leg([-2, -8], [4, 14 - w], -1, [0.8, -0.5], pads, 5);
  p.armF = arm([1, -26], [8, -23 - w], 1, [0.5, -1], h); p.armB = arm([3, -28], [9, -37 + w], 1, [0.5, -1], h); return p;
}
function dash(reach, a, w) { // along +x, then turned. reach: 0 coiled .. 1 an arrow
  var p = trunk([-10 - reach, -14], -0.05, 0, 0, { rp: 3.2, rc: 4.8, wind: 0.6 });
  if (reach < 0.5) { p.legF = leg([-11, -13], [-17, -9], -1, [-1, 0.4], TRAIL); p.legB = leg([-11, -15], [-16, -15], -1, [-1, 0], TRAIL); }
  else { p.legF = leg([-12, -13], [-12 - 30 * reach, -12 + w], -1, [-1, 0.05], TRAIL, 9.5); p.legB = leg([-12, -15], [-12 - 30 * reach, -18 - w], -1, [-1, -0.1], TRAIL, 9.5); }
  p.armF = arm(p.sf, [p.sf[0] - 16, p.sf[1] + 4], -1, [-1, 0.05], TRAIL); p.armB = arm(p.sb, [p.sb[0] - 13, p.sb[1] + 7], -1, [-1, 0.05], TRAIL);
  return turned(p, a, 0, -14);
}
function squashed(p, wide, tall) { // pressed onto its feet, or stretched off them: its joints move, and all is drawn on them as thick as ever
  p = copy(p); [p.pelvis, p.chest, p.head].concat(p.legF.slice(0, 4), p.legB.slice(0, 4), p.armF.slice(0, 3), p.armB.slice(0, 3)).forEach(function (v) { v[0] *= wide; v[1] *= tall; });
  p.rp /= Math.sqrt(tall); p.rc /= Math.sqrt(tall); return p;
}
function dead() { // limp
  var p = trunk([-13, -9], -0.05, 0.05, 0.1, { blink: 1 });
  p.legF = leg([-13, -8], [-16, 8], -1, [0.5, 1], SPREAD, 6); p.legB = leg([-11, -9], [-24, 4], 1, [-0.4, 1], SPREAD, 6);
  p.armF = arm(p.sf, [5, 6], 1, [-0.2, 1], SPREAD); p.armB = arm(p.sb, [18, 4], -1, [0.5, 1], SPREAD); return p;
}

// ---- the tongue. lunge: low on planted feet; dive: in the air, nose down by a
function lunge(lean, look) { return function (open) {
  var p = trunk([-14, -8], lean, lean - 0.1, look, { throat: open ? 0 : 1, mouth: open, wind: 0.4 });
  p.legF = [[-14, -9], [-2, -7], [-12, -3], [-5, -2], [1, 0], FLAT]; p.legB = [[-11, -9], [2, -8], [-8, -4], [1, -3], [1, 0], FLAT];
  p.armF = arm(p.sf, [6, -3], 1, [1, 0.1], FLAT); p.armB = arm(p.sb, [14, -4], 1, [1, 0.1], FLAT); return p; }; }
function dive(a) { return function (open) {
  var p = trunk([-11, -16], 0, 0, 0, { throat: open ? 0 : 1, mouth: open, rp: 3.5, wind: 1 });
  p.legF = leg([-12, -15], [-27, -8], 1, [-1, 0.3], SPREAD); p.legB = leg([-12, -17], [-34, -22], 1, [-1, -0.2], SPREAD);
  p.armF = arm(p.sf, [p.sf[0] + 6, p.sf[1] + 12], 1, [1, 0.6], SPREAD); p.armB = arm(p.sb, [p.sb[0] + 10, p.sb[1] + 10], 1, [1, 0.4], SPREAD);
  return turned(p, a, 0, -16, -4, -10); }; }
// the diagonal poke: a dart, the frog behind its tongue in one line and its legs straight out. i: the picture of the poke
function plunge(open, i) {
  var p = trunk([-11, -14], -0.04, 0, 0.02, { mouth: open, rp: 3.2, rc: 4.9, wind: 1.6 }), far = [34, 41, 41, 32][i || 0], w = [2, 0, 1, 3][i || 0];
  p.legF = leg([-12, -13], [-12 - far, -11 + w], -1, [-1, 0.12], TRAIL, 9.5); p.legB = leg([-12, -15], [-12 - far + 3, -19 - w], -1, [-1, -0.14], TRAIL, 9.5);
  p.armF = arm(p.sf, [p.sf[0] - 15, p.sf[1] + 6], -1, [-1, 0.25], TRAIL); p.armB = arm(p.sb, [p.sb[0] - 12, p.sb[1] + 9], -1, [-1, 0.3], TRAIL);
  return turned(p, PI / 4, 0, -14, -2, -12);
}
// the front flip off what it hit: rolled up over its knees and turned by a. k: 0 rolled up .. 1 stretched out
function flip(a, k) {
  var p = trunk([-10, -13], -0.35 + 0.3 * k, 0.45 - 0.45 * k, 0.6 - 0.55 * k, { rp: 3.8, rc: 5.2, wind: 1.6 }), fan = toes(-22, 0, 22);
  p.legF = leg([-10, -12], [-7 - 14 * k, -4 + 5 * k], -1, [1 - 1.4 * k, 0.3 + 0.7 * k], fan, 7); p.legB = leg([-8, -13], [-2 - 10 * k, -4 + 7 * k], -1, [1 - 1.2 * k, 0.2 + 0.8 * k], fan, 7);
  p.armF = arm(p.sf, [7 + 5 * k, -5], 1, [-0.4 + k, 1], HAND); p.armB = arm(p.sb, [12 + 7 * k, -6 - 2 * k], 1, [-0.2 + k, 1], HAND);
  return turned(p, a * PI / 180, -1, -14, 0, -3);
}
// a swollen tongue from the mouth m: thin at the lips, q.fat thick near its end
function fatTongue(m, q) {
  var p = new Part(), l = q.l + 8, A = q.a * PI / 180, c = Math.cos(A), s = Math.sin(A); p.keep = true;
  for (var y = Math.floor(m[1] - l - 20); y < m[1] + l + 20; y++) for (var x = Math.floor(m[0] - 20); x < m[0] + l + 20; x++) {
    var u = (x - m[0]) * c + (y - m[1]) * s, v = -(x - m[0]) * s + (y - m[1]) * c; if (u < -1 || u > l) continue;
    var h = 2.4 + (q.fat - 2.4) * Math.pow(Math.sin(PI / 2 * clamp(u / (l - q.fat), 0, 1)), 1.5), d = v - 2.2 * Math.sin(u * 0.075 + q.bend) * Math.sin(PI * clamp(u / l, 0, 1));
    if (u > l - q.fat) h *= Math.sqrt(Math.max(0, 1 - Math.pow((u - l + q.fat) / q.fat, 2)));
    var z = d / h, k = z < -0.62 ? 4 : z < -0.1 ? 3 : z < 0.5 ? 2 : 1, row = Math.floor(d + 40); if (Math.abs(d) >= h) continue;
    if (u > 8 && u < l - q.fat && hash(row, 3) > 0.62 && z > -0.5 && Math.floor(u / 11 + hash(row, 5) * 9) % 2) k--; // wet streaks along it
    p.set(x, y, "tongue", z < -0.45 && z > -0.72 && u > l * 0.5 && u < l - 4 ? 5 : k);
  }
  return p.ink();
}
function mouthOf(p) { var r = rot(5, 3.4, p.headRot); return [p.head[0] + r[0], p.head[1] + r[1]]; }
// a tongue at an angle (degrees, 90 = down), bent back by lag; from: the angle it has just swept from
function lick(p, angle, length, lag, from) { p.lick = { a: angle, l: length, lag: lag, from: from }; return p; }
function swipe(q, a, s) { // wind-up, lash out, three sweeping, recoil, snap back
  return [q[0](false), lick(q[1](true), a[0], 36 - s, -6), lick(q[2](true), a[1], 54 - s, 10, a[0]), lick(q[3](true), a[2], 62 - s, 10, a[1]),
    lick(q[4](true), a[3], 54 - s, 6, a[2]), lick(q[4](true), a[3] - 4, 26, -8), lick(q[4](true), a[3], 8, 0)];
}
function poke(pose, angle) { // a straight jab with a swollen tongue, stopping 64 px from the body's middle whatever the direction
  var m = mouthOf(pose(true)), a = angle * PI / 180, dx = Math.cos(a) * 64 - m[0], dy = -14 + LIFT + Math.sin(a) * 64 - m[1], d = Math.atan2(dy, dx) * 180 / PI, l = Math.sqrt(dx * dx + dy * dy) - 4;
  var list = [lick(pose(true, 0), d, l * 0.75, 0), lick(pose(true, 1), d, l, 0), lick(pose(true, 2), d, l * 0.6, 3), lick(pose(true, 3), d, 6, 0)];
  [6, 8.4, 5].forEach(function (w, i) { list[i].lick.fat = w; list[i].lick.bend = [0, 0.9, 2.7][i]; }); return list;
}

// ---- drawing
function smin(a, b, k) { var h = clamp(0.5 + 0.5 * (b - a) / k, 0, 1); return b + (a - b) * h - k * h * (1 - h); }
function cone(x, y, a, b, ra, rb) { // the distance to a limb tapering from ra to rb
  var dx = b[0] - a[0], dy = b[1] - a[1], l = dx * dx + dy * dy, t = l > 0 ? clamp(((x - a[0]) * dx + (y - a[1]) * dy) / l, 0, 1) : 0, qx = x - a[0] - dx * t, qy = y - a[1] - dy * t;
  return Math.sqrt(qx * qx + qy * qy) - (ra + (rb - ra) * t);
}
function polygon(x, y, v) {
  var d = 1e9, s = 1, j = v.length - 1;
  for (var i = 0; i < v.length; i++) {
    var a = v[i], b = v[j], ex = b[0] - a[0], ey = b[1] - a[1], wx = x - a[0], wy = y - a[1], t = clamp((wx * ex + wy * ey) / (ex * ex + ey * ey), 0, 1), px = wx - ex * t, py = wy - ey * t;
    d = Math.min(d, px * px + py * py);
    if ((a[1] > y) !== (b[1] > y) && x < ex * (y - a[1]) / ey + a[0]) s = -s;
    j = i;
  }
  return s * Math.sqrt(d);
}
// the head in side view: a flat crown, a pointed snout, a long jaw that hangs open for the tongue
var HEAD = [[-8, -2.5], [-2, -4.6], [5, -3.6], [12, -1.6], [13, 0], [10.5, 1.6], [2, 4], [-6, 4]], JAW = [[-5, 3], [2, 5.5], [9, 8.5], [9.5, 7.5], [2, 2]];
function lips(hx) { return 1.1 + (13 - hx) * 0.1 - Math.max(0, -1 - hx) * 0.5; } // the mouth: a long line, turning up at the back

function foot(p, heel, ball, dir, dim, size, fan) { // long, with three toes ending in round pads
  var a0 = Math.atan2(dir[1], dir[0]), q = new Part(), i, tips = [];
  q.limb([[heel[0], heel[1], 1.7 * size], [ball[0], ball[1], 1.5 * size]], "orange", dim);
  for (i = 0; i < 3; i++) { var a = a0 + fan.a[i] * PI / 180, l = fan.l[i] * size, t = [ball[0] + Math.cos(a) * l, ball[1] + Math.sin(a) * l]; tips.push(t); q.limb([[ball[0], ball[1], 0.8], [t[0], t[1], 0.6]], "orange", dim); }
  tips.forEach(function (t) { var x = Math.round(t[0]), y = Math.round(t[1]); // a pad: lit on top, a glint, dark below
    for (var v = -2; v < 3; v++) for (var u = -2; u < 3; u++) if (u * u + v * v <= 2) q.set(x + u, y + v, "orange", (v < 1 ? 3 : 2) - dim);
    q.set(x, y - 1, "orange", 4 - dim); });
  p.stamp(q.ink());
}
function limbs(p, list, ramps, dim) { list.forEach(function (l, i) { var q = new Part(); q.limb(l, ramps[i], dim); p.stamp(q.ink()); }); }

function pose(p) {
  var L = {}, ha = p.headRot, hd = p.head, pel = p.pelvis, ch = p.chest, i;
  function H(x, y) { var r = rot(x, y, ha); return [hd[0] + r[0], hd[1] + r[1]]; }
  function legs(l, dim) {
    var q = new Part(), k = l[1], h = l[2];
    limbs(q, [[[h[0], h[1], 1.7], [k[0], k[1], 2.3]]], ["green"], dim); foot(q, h, l[3], l[4], dim, 1, l[5]);
    var th = new Part(), hip = l[0], dx = k[0] - hip[0], dy = k[1] - hip[1], len = Math.sqrt(dx * dx + dy * dy); // the thigh, with a gold line where it folds
    th.shape(function (x, y) { return cone(x, y, hip, k, 4, 2.5); }, 3.6, [hip, k], 6, "green", function (x, y, s) { return dim ? s - 1 : s + (s > 0 && s < 3 ? 1 : 0); });
    q.stamp(th.ink()); if (!dim) { q.set(k[0] - dx / len, k[1] - dy / len - 1, "green", 5); q.set(k[0] - 2 * dx / len, k[1] - 2 * dy / len - 1, "green", 4); }
    return q;
  }
  function arms(a, dim) { var q = new Part(); limbs(q, [[[a[0][0], a[0][1], 2.4], [a[1][0], a[1][1], 1.9]], [[a[1][0], a[1][1], 1.9], [a[2][0], a[2][1], 1.4]]], ["blue", "green"], dim); foot(q, a[2], a[2], a[3], dim, 0.85, a[4]); return q; }
  L.armBack = arms(p.armB, 1); L.legBack = legs(p.legB, 1);

  // the body: trunk, neck and head as one smooth shape, its markings following the spine
  var body = L.body = new Part(), th = H(0, 4), ux = ch[0] - pel[0], uy = ch[1] - pel[1], len = Math.sqrt(ux * ux + uy * uy); ux /= len; uy /= len;
  function local(x, y) { return rot(x - hd[0], y - hd[1], -ha); }
  function whole(x, y) {
    var t = smin(cone(x, y, pel, ch, p.rp, p.rc), cone(x, y, ch, hd, p.rc, 4.4), 2), q = local(x, y), d = polygon(q[0], q[1], HEAD) - 1.4;
    if (p.mouth) d = Math.min(d, polygon(q[0], q[1], JAW) - 0.8);
    if (p.throat) d = smin(d, cone(x, y, th, th, 1.5 + 2.4 * p.throat, 2), 1.5);
    return smin(t, d, 3);
  }
  body.keep = true;
  body.shape(whole, 5.2, [pel, ch, hd], 18, "green", function (x, y, k) {
    var q = local(x, y), hx = q[0], hy = q[1], m = lips(hx);
    if (hx > -5 && hy > -8) {
      if (p.mouth) { if (hx > 1 && hy > m - 0.6 && hy < 2.4 + (hx - 1) * 0.6) return ["red", hy < m + 0.6 ? 0 : 1]; }
      else if (Math.abs(hy - m) < 0.55) return hx < -2.5 ? 1 : 0;
      if (hy > m) return ["cream", k + 1];
      if (Math.abs(hx - 11) < 0.6 && Math.abs(hy + 0.9) < 0.6) return 0; // nostril
      if (hy > m - 1.6 && hx > 3) return 4; // the pale lip
      return k;
    }
    var s = (x - pel[0]) * ux + (y - pel[1]) * uy, v = -(x - pel[0]) * uy + (y - pel[1]) * ux, w = p.rp + (p.rc - p.rp) * clamp(s / len, 0, 1);
    if (v > 0.62 * w) return ["cream", k + 1];
    if (v > 0 && s > -2) return (s + 40) % 5 < 1.3 ? ["gold", 3] : ["blue", clamp(k + 1, 1, 3)];
    if (v > -0.24 * w && s > -2) return ["gold", k > 1 ? 3 : 2]; // the line between back and flank
    return k;
  });
  body.ink();
  [[4, 0.62], [9.5, 0.7], [14, 0.6]].forEach(function (f) { body.set(pel[0] + ux * f[0] + uy * p.rp * f[1], pel[1] + uy * f[0] - ux * p.rp * f[1], "green", 5); }); // pale specks along the back
  var g = H(7, -2.6); body.set(g[0], g[1], "green", 5); body.set(g[0] + Math.cos(ha), g[1] + Math.sin(ha), "green", 5);

  if (!p.lick && p.mouth === undefined) { // the throat puffed up: a swipe is ready. The sheet has every frame without this, then with it
    var puff = L.puff = new Part(), pc = H(1.6, 5.2);
    puff.shape(function (x, y) { return cone(x, y, pc, pc, 9, 9); }, 9, [pc], 10, "cream", function (x, y, k) { var q = local(x, y); return q[1] < lips(q[0]) + 0.5 ? null : k + 1; });
    puff.ink();
    var hi = H(-1.4, 6.4); puff.set(hi[0], hi[1], "cream", 5); puff.set(hi[0] + 1, hi[1], "cream", 5); puff.set(hi[0], hi[1] + 1, "cream", 5);
  }
  L.legFront = legs(p.legF, 0);

  var eye = L.eye = new Part(), e = H(0.5, -3.6), ex = Math.round(e[0]), ey = Math.round(e[1]); eye.keep = true; // big and red, with a slit
  for (var y = -6; y < 7; y++) for (var x = -6; x < 7; x++) {
    var d = Math.sqrt(x * x + y * y), lid = p.blink >= 1 ? 9 : p.blink > 0.3 ? 0 : -9;
    if (d >= 5.9) continue;
    if (p.lidTurn) { var up = rot(x, y, -p.lidTurn); if (d >= 4.8) eye.set(ex + x, ey + y, "green", up[1] < -1 ? 3 : 1); else eye.set(ex + x, ey + y, "green", Math.abs(up[1] - 2) < 0.6 ? 0 : up[1] < -2 ? 4 : up[1] > 2 ? 2 : 3); continue; }
    if (d >= 4.8) { if (y < -1) eye.set(ex + x, ey + y, "green", x < 2 ? 4 : 3); else if (x + y < 1) eye.set(ex + x, ey + y, "green", 1); continue; } // the lid's fold
    if (y < lid) eye.set(ex + x, ey + y, "green", y === (lid > 5 ? 2 : lid - 1) ? 0 : y < -2 ? 4 : y > 2 ? 2 : 3);
    else if (d >= 3.9) eye.set(ex + x, ey + y, "ink", 0);
    else { var r = -y * 0.8 - x * 0.5; eye.set(ex + x, ey + y, "red", r > 1.8 ? 4 : r > -0.6 ? 3 : 2); }
  }
  if (p.blink < 1) {
    for (i = -2; i < 3; i++) if (!(p.blink > 0.3 && i < 0)) { eye.set(ex + 1, ey + i, "ink", 0); if (Math.abs(i) < 2) eye.set(ex, ey + i, "ink", 0); }
    if (p.blink <= 0.3) { eye.set(ex - 2, ey - 2, "red", 5); eye.set(ex - 1, ey - 2, "red", 5); eye.set(ex - 1, ey - 3, "red", 5); eye.set(ex - 2, ey - 1, "red", 5); eye.set(ex + 2, ey + 2, "red", 4); }
  }
  L.armFront = arms(p.armF, 0);

  // a strip of reed wound around the wrist and hand, its loose end streaming behind as it moves
  var wrap = L.wrap = new Part(), el = p.armF[1], h = p.armF[2], dr = p.armF[3], a = [el[0] + (h[0] - el[0]) * 0.45, el[1] + (h[1] - el[1]) * 0.45], l = Math.sqrt(dr[0] * dr[0] + dr[1] * dr[1]);
  var b = [h[0] + dr[0] / l * 2.2, h[1] + dr[1] / l * 2.2], vx = b[0] - a[0], vy = b[1] - a[1], vl = Math.sqrt(vx * vx + vy * vy); vx /= vl; vy /= vl;
  var end = new Part(), n = 6 + Math.round(p.wind * 4), last = [a[0], a[1] + 1];
  for (i = 1; i <= n; i++) { var t = i / n, now = [a[0] - i * 0.95, a[1] + 1 + i * (0.75 - p.wind * 0.6) + Math.sin(p.flap * 2 * PI + t * 5) * p.wind * 1.6 * t]; end.limb([[last[0], last[1], 0.8], [now[0], now[1], 0.7]], "reed", i % 3 === 0 ? 0 : -1); last = now; }
  wrap.stamp(end.ink());
  var band = new Part(); band.keep = true;
  band.shape(function (x, y) { return cone(x, y, a, b, 2.4, 3); }, 2.6, [a, b], 5, "reed", function (x, y, k) { var up = -(x - a[0]) * vy + (y - a[1]) * vx, s = (x - a[0]) * vx + (y - a[1]) * vy + up * 0.5; return (s + 30) % 3 < 1 ? 1 : k + 1; });
  wrap.stamp(band.ink());

  if (p.lick && p.lick.fat) L.tongue = fatTongue(mouthOf(p), p.lick);
  else if (p.lick) {
    var q = p.lick, m = mouthOf(p), A = q.a * PI / 180, tip = [m[0] + Math.cos(A) * q.l, m[1] + Math.sin(A) * q.l], reach = Math.min(14, q.l * 0.45), pts = [];
    if (q.from !== undefined) { // a crescent along the path the tip just swept, brightest at the leading edge
      var sm = L.smear = new Part(), steps = Math.max(2, Math.floor(Math.abs(q.a - q.from) * 2.5)); sm.keep = true;
      for (i = 0; i <= steps; i++) { var k = i / steps, B = (q.from + (q.a - q.from) * k) * PI / 180, thick = 2 + 7 * k;
        for (var D = q.l - thick; D <= q.l + 3; D += 0.5) sm.set(m[0] + Math.cos(B) * D, m[1] + Math.sin(B) * D, "smear", D > q.l + 1.4 && k > 0.35 ? 5 : k * 4.4 - (Math.floor(q.l - D) % 4 === 2 && k < 0.8 ? 1 : 0)); }
    }
    var c = [m[0] + Math.cos(ha) * reach - Math.sin(A) * q.lag, m[1] + Math.sin(ha) * reach + Math.cos(A) * q.lag], tg = L.tongue = new Part();
    for (i = 0; i <= 16; i++) { var t = i / 16, u = 1 - t; pts.push([u * u * m[0] + 2 * u * t * c[0] + t * t * tip[0], u * u * m[1] + 2 * u * t * c[1] + t * t * tip[1], 2 - 0.5 * Math.sin(t * PI)]); }
    tg.limb(pts, "tongue", -1); tg.body(tip[0], tip[1], 3.9, 3.9, 0, "tongue", 0, function (u, v, k) { return k + (k < 3 ? 1 : 0); }); tg.ink();
    tg.set(tip[0] - 1, tip[1] - 2, "tongue", 5); tg.set(tip[0], tip[1] - 2, "tongue", 5);
  }
  return L;
}

var frames = [], S = [[0.1, 0], [0.5, -0.3], [0.9, -0.5], [0.6, 0.2], [0.3, 0.8], [0.1, 0.6], [0.1, 0.4, 0.5], [0.1, 0.4, 1], [0.1, 0.4, 0.5], [0.5, 0], [0.3, 0]];
function add(list) { list.forEach(function (p, i) { p.flap = i / list.length; frames.push(p); }); }
add(S.map(function (s) { return sit(s[0], s[1], s[2]); }));
add(doubled(run, true));
function given(list, much) { return list.map(function (p, i) { var k = much[i] || 0; return k ? squashed(p, 1 + k, 1 - k) : p; }); }
add(given(doubled([rise(0, -1.2), rise(0.12, -1.15), rise(0.5, -0.95)]), [-0.12, -0.06, -0.02])); // shot off the ground
add(doubled([tuck(0), tuck(1)]));
var down = doubled([fall(0.3, 0), fall(0.8, 0), fall(1, 0), fall(1, 1.6)]); add(down.concat([mix(fall(1, 1.6), fall(1, 0), 0.5)])); // opens once, then flutters from the fifth on
add(given(doubled([crouch(1.2, 1), crouch(0.8, 0), crouch(0.3, 0)]), [0.1, 0.07, 0.04, 0.02]));
add(doubled([wall(0), wall(1.2)], true));
[0, -PI / 4, -PI / 2, PI / 4, PI / 2].forEach(function (a) { add([dash(0, a, 0), dash(0.8, a, 0), dash(1, a, 0), dash(1, a, 1)]); });
add([dead()]);
add(swipe([lunge(-0.6, -0.35), lunge(-0.55, -0.4), lunge(-0.35, -0.2), lunge(-0.15, 0), lunge(-0.08, 0.15)], [-100, -55, -12, 10], 5));
add(swipe([lunge(-0.6, -0.5), lunge(-0.55, -0.65), lunge(-0.42, -0.55), lunge(-0.3, -0.45), lunge(-0.2, -0.35)], [-125, -88, -48, -26], 5));
add(swipe([lunge(-0.75, -0.7), lunge(-0.8, -1), lunge(-0.75, -0.95), lunge(-0.68, -0.85), lunge(-0.6, -0.75)], [-160, -125, -88, -62], 5));
add(swipe([dive(0.35), dive(0.55), dive(0.65), dive(0.7), dive(0.75)], [-15, 22, 52, 72], 3));
add(swipe([dive(0.9), dive(1.1), dive(1.2), dive(1.25), dive(1.3)], [25, 62, 98, 122], 0));
add(poke(lunge(-0.3, -0.1), 2)); add(poke(lunge(-0.5, -0.6), -45)); add(poke(lunge(-0.75, -1), -68)); add(poke(plunge, 45)); add(poke(dive(1.15), 90));
add([flip(80, 0.45), flip(130, 0.1), flip(180, 0), flip(228, 0), flip(272, 0), flip(312, 0.1), flip(342, 0.45), flip(360, 0.85)]);
for (var turn = 1; turn <= 12; turn++) { var limp = turned(dead(), turn * PI / 12, 0, -8.5); limp.lidTurn = turn * PI / 12; add([limp]); } // dead: turning belly up, to lie on its back on the feet line

// each attack frame's tongue, to compare with the boxes in sprites/player/frog.lua: SHOW=1 python3 tools/spriteGen/build.py frog
var boxes = [];
draw(frames, function (p) {
  var L = pose(p), x0 = 999, y0 = 999, x1 = -999, y1 = -999;
  [L.tongue, L.smear].forEach(function (t) { if (t) for (var i = 0; i < W * H; i++) if (t.r[i]) { x0 = Math.min(x0, i % W - OX); x1 = Math.max(x1, i % W - OX); y0 = Math.min(y0, Math.floor(i / W) - OY - LIFT); y1 = Math.max(y1, Math.floor(i / W) - OY - LIFT); } });
  if (L.tongue) boxes.push([x0, y0, x1 - x0 + 1, y1 - y0 + 1].join(" "));
  return L;
}, ["puff"]);
console.log("boxes " + boxes.join(","));

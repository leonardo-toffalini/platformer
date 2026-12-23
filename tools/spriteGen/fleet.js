// Fleet, the stoat as the game has her (libs/fleet.lua): the concept's runner (stoat.js) after far too long on the road. Her tail burns, the
// marks on her flanks are lit, her feet are wrapped. Row 0 is her summer, row 1 her winter. The light she throws ahead is the tag "lamp".
K = 1.12; GRAND = true;
R.fur = ["#1c1020", "#421c26", "#74302a", "#a84c2c", "#d67c3c", "#f2b872"];
R.frost = ["#2a3c78", "#4a70b8", "#78a8e0", "#a8d4f4", "#dcf2ff", "#ffffff"];
R.cream = ["#4e4450", "#8a7c7e", "#beb0a0", "#e0d6bc", "#f4eed8", "#fffdf0"];
TURN = { a: 2 * PI }; SNAP = { noLegs: 1, noCage: 1, flip: 1, only: 1, ball: 1 };
function even(q) { var out = [], i, k; for (i = 0; i < 9; i++) { var x = i / 8 * (q.length - 1), n = Math.min(q.length - 2, Math.floor(x)), p = []; for (k = 0; k < 3; k++) p.push(mix(q[n][k], q[n + 1][k], x - n)); out.push(p); } return out; }
function key(o) {
  var n = add({ a: 0, dx: 0, dy: 0, px: 0, py: -36, curl: 1, reach: 17, gape: 0, ear: 0.4, lid: 0, swing: 0, sway: 0, t: 0, feet: [[-34, 0], [-46, 0], [50, 0], [40, 0]] }, o), s = o.spine, r = s[s.length - 2];
  n.hip = o.hip || [s[0][0] + 8, s[0][1] + 5]; n.shoulder = o.shoulder || [r[0] - 2, r[1] + 6]; n.spine = even(s); return n;
}
function sways(list, k) { return list.map(function (o, i) { return add(o, { sway: i * (k || 1) / list.length }); }); }
var stand = { spine: [[-50, -42, 16], [-28, -44, 15], [0, -40, 14], [26, -38, 14], [44, -44, 12], [56, -54, 10]], head: [68, -62, 0.02], ear: 0.15, angry: true, tail: [[-62, -44, 0], [-80, -50, 0], [-96, -58, 0], [-110, -68, 0], [-122, -78, 0]], feet: [[-34, 0], [-46, 0], [50, 0], [40, 0]], swing: 0.1 };
var OUT = { noCage: true, angry: true, ear: 1 }, hi = MOVES["stoat-slash"](), wall = MOVES["stoat-wall"](), pant = MOVES["stoat-tired"](), skid = MOVES["stoat-dash"](), bow = MOVES["stoat-bow"](), curled = MOVES["stoat-asleep"]();
var flat = { spine: [[-58, -17, 16], [-34, -17, 15], [-6, -16, 14], [22, -15, 14], [44, -13, 11], [58, -12, 10]], head: [74, -10, 0.12], ear: 0.9, lid: 0.6, gape: 0.35, tail: [[-70, -14, 0], [-88, -9, 0], [-106, -8, 0], [-124, -8, 0], [-140, -9, 0]], feet: [[-86, -2], [-70, 0], [76, 0], [56, 0]], swing: 0.5 };
draw([].concat(
  sways([stand, add(stand, { spine: stand.spine.map(function (p, i) { return [p[0], p[1] - (i > 1 && i < 5 ? 2.5 : 1), p[2] + 0.4]; }), head: [68, -64, -0.02] })]),
  sways(seq(8, function (t) { return add(run(t), { angry: true }); })),
  sways(seq(8, function (t) { return add(run(t, 1.55), OUT); })),
  [add(low, { sway: 0 }), add(low, { dx: -12, spine: low.spine.map(function (p, i) { return [p[0] + i * -2, p[1] - (i < 2 ? 8 : 0), p[2]]; }), head: [58, -36, -0.55], swing: -0.9, sway: 0.4 })],
  [add(low, add(OUT, { head: [82, -34, 0.3], gape: 0.6, dx: 8 })), add(low, add(OUT, { head: [84, -26, 0.1], gape: 0.3, dx: 14 }))],
  sways(seq(4, function (t) { return add(run(t), add(OUT, { a: -PI / 2, px: 0, py: 0, dy: -70 })); })),
  sways([add(wall[4], { noCage: true }), add(wall[5], { noCage: true })]),
  [add(stand, { ear: 0.8 }), add(hi[0], { sway: 0.3 })],
  [hi[0], hi[1]], [hi[2], hi[3]], [add(low, { dx: 6, gape: 0.4 }), hi[5]],
  sways(seq(4, function (t) { return { ball: true, t: t, spine: ring(27), head: [4, -28, 2.7], noLegs: true, noCage: true, py: -40, tail: [[-24, -51, 0], [-39, -38, 0], [-40, -20, 0], [-27, -4, 0], [-8, 4, 0]], ear: 1, lid: 1 }; })),
  [skid[6], add(skid[7], { angry: true })],
  sways(pant.map(function (o) { return add(o, { white: 0, spine: o.spine.map(function (p) { return [p[0], p[1] - 6, p[2]]; }) }); })),
  sways([flat, add(flat, { head: [75, -12, 0.02], lid: 0.9, spine: flat.spine.map(function (p, i) { return [p[0], p[1] - (i === 2 || i === 3 ? 3 : 0), p[2]]; }) })]),
  [bow[0], add(bow[2], { sway: 0.4 }), add(bow[3], { sway: 0.8 })],
  sways([curled[0], curled[2]].map(function (o) { return add(o, { white: 0, fx: undefined }); })),
  sways([add(stand, { only: true }), add(stand, { only: true, swing: 0.3 })])
).map(key), function (o) {
  if (o.only) { mark([0, 0]); var g = add(o, { spine: o.spine.map(function () { return [0, 0, 1]; }), swing: o.swing - 0.15 }), P = pose(g); return { cage: P.cage }; }
  if (o.ball) o = add(o, { a: o.t * 2 * PI });
  var c = turned(o.a, o.px, o.py, o.dx, o.dy).at(o.spine[8][0], o.spine[8][1] + 24); mark(o.flip ? [-c[0], c[1]] : c);
  return pose(o);
}, null, 2);

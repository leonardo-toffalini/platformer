// The teasel of the first level (libs/blade.lua): a head of spines to bounce on, on a stem as thick as an arm that is seen to stand in the
// ground. Nine heads, from sprung up to pressed down, each on its own neck; four stretches of stem, each with a knot at its foot that covers
// where the next begins; two feet with roots. The game puts as many stretches together as it is high.
R.hook = ["#4a3438", "#a88c74", "#e4d2ac", "#f8ecc8", "#fffae8", "#ffffff"];
R.stalk = ["#16241e", "#2f4a30", "#557040", "#83994e", "#b4c268", "#e4e8a0"];
var JOIN = 44; // so far under the middle of the head the stem begins
function thorn(p, x, y, side, len) { p.limb([[x, y, 2.2], [x + side * len * 0.55, y + 0.5, 1.4], [x + side * len, y - len * 0.45, 0.4]], "hook", 1); }
function head(d) { return function (L) { // d: how far down it is pressed
  var g = L.stem = new Part(), b = L.head = new Part(), e = L.spines = new Part(), c = L.collar = new Part(), i, j, sq = d * 0.018; // sq: flatter when pressed, longer when sprung
  var y, x, top = d + 8; // it gives to one side, and is shaded as one piece
  for (y = Math.round(top); y <= JOIN + 5; y++) { var mid = Math.sin(PI * clamp((y - top) / (JOIN + 5 - top), 0, 1)) * d * 0.6;
    for (x = -5; x <= 5; x++) g.set(mid + x, y, "stalk", light(x / 5.6, 0) - (y < top + 12 ? 1 : 0)); }
  g.limb([[-2.4, JOIN + 4, 3.6], [2.4, JOIN + 4, 3.6]], "stalk", 0); g.ink();
  var rx = 12.5 * (1 + sq), ry = 14 * (1 - sq);
  // what holds the head: broad leaves that stand up around it, and hang when it is pressed
  [[-1, 17, 6], [1, 17, 6], [-1, 12, 14], [1, 12, 14]].forEach(function (q) { var far = q[0] * (q[1] + d * 0.25), drop = q[2] + d * 0.7;
    c.limb([[q[0] * 2, d + 13, 3.6], [far * 0.75, d + 13 + drop * 0.35, 3.4], [far * 1.1, d + 9 + drop * 0.7, 0.8]], "stalk", q[2] > 10 ? 1 : 0); }); c.ink();
  // the crown: long spines all round its upper half, evenly, so that it is hit from any side
  for (i = 0; i < 9; i++) { var a = (-172 + i * 20.5) * PI / 180, x = Math.cos(a) * rx * 0.8, y = d + Math.sin(a) * ry * 0.8, n = 11 + (i % 2) * 2;
    e.limb([[x, y, 2.6], [x + Math.cos(a) * n * 0.6, y + Math.sin(a) * n * 0.6, 1.7], [x + Math.cos(a) * n, y + Math.sin(a) * n, 0.5]], "hook", 0); }
  e.ink();
  b.body(0, d, rx, ry, 0, "rust", 0, function (u, v, k) { return (Math.floor((u + v) * 4 + 20) + Math.floor((u - v) * 4 + 20)) % 2 ? Math.max(1, k - 1) : k; });
  b.ink(); var over = new Part();
  for (j = 0; j < 3; j++) for (i = -1; i <= 1; i++) { var y2 = d + (5 - j * 6) * (1 - sq), x2 = (i * 6.5 + (j % 2) * 3 - 1) * (1 + sq); over.line([[x2, y2], [x2 + i, y2 - 2]], "hook", 2); }
  b.stamp(over);
}; }
function stretch(v) { return function (L) { // from y 0, where its knot is, up to 46 above
  var g = L.stem = new Part(), h = L.spines = new Part(), c = L.collar = new Part(), s = v % 2 ? 1 : -1, m = (hash(v, 2) - 0.5) * 3;
  g.limb([[0, 0, 5.4], [m, -22, 4.8], [0, -48, 5]], "stalk", 0);
  g.limb([[-2.4, 1, 3.6], [2.4, 1, 3.6]], "stalk", 0); g.ink();
  thorn(h, m + s * 4, -17 - v * 2, s, 8); thorn(h, -s * 4, -30 + v * 2, -s, 7); h.ink();
  if (v < 3) { c.limb([[s * 3, 0, 2], [s * 11, -7, 3.6], [s * 19, -5, 0.7]], "stalk", 0); if (v !== 1) c.limb([[-s * 3, 0, 2], [-s * 9, -2, 3], [-s * 15, 4, 0.7]], "stalk", 1); c.ink(); }
}; }
function foot(v) { return function (L) { // the ground is at y 0
  var g = L.stem = new Part(), h = L.spines = new Part(), b = L.head = new Part(), f = v ? -1 : 1;
  [[-22, 4, 2], [24, 4, 2], [-11, 5, 3], [12, 5, 3], [1, 5, 4]].forEach(function (q) { b.limb([[q[0] * f * 0.15, -9, 4.6], [q[0] * f * 0.55, -3, 3.8], [q[0] * f, q[1] - 2, q[2] * 0.6]], "bark", 0); }); b.ink();
  g.limb([[0, -5, 6.6], [0, -10, 6], [0, -24, 5]], "stalk", 0); g.ink(); thorn(h, 5 * f, -13, f, 8); h.ink();
}; }
var frames = [], k;
for (k = -4; k <= 4; k++) frames.push(head(k * 2.5));
for (k = 0; k < 4; k++) frames.push(stretch(k));
frames.push(foot(0), foot(1));
draw(frames, function (f) { var L = {}; f(L); return L; });

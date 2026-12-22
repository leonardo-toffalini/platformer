// The stickleback, and the nest he guards. Faces right; the origin is his middle, and under the nest.
R.scale = ["#142036", "#264a62", "#3c7a88", "#66acaa", "#a8dcc8", "#f0fff0"];
R.red = ["#5a1030", "#a42438", "#e2503e", "#ff8a58", "#ffc08a", "#fff0d0"];
R.weed = ["#1c2a22", "#38502c", "#5e7a38", "#8ca44c", "#bccc78", "#ecf0b8"];
// a: turned; bend: the tail to one side, seen as a shorter body; t; flash
function pose(o) {
  var L = {};
  if (o.nest != null) { var n = L.nest = new Part(), i; n.body(0, -2, 33, 20, 0, "weed", 0, function (u, v, k) { return v > 0.05 ? null : clamp(k - 1, 0, 2); }); for (i = 0; i < 46; i++) { var an = PI + (i % 23) / 22 * PI, r = 0.8 + hash(i, 2) * 0.32, x = Math.cos(an) * 34 * r, y = Math.sin(an) * 21 * r, d = 7 + hash(i, 4) * 9, q = an + PI / 2 + (hash(i, 6) - 0.5) * 1.3; n.tube([[x - Math.cos(q) * d, Math.min(-1, y - Math.sin(q) * d), 1.6], [x, Math.min(-1, y), 2], [x + Math.cos(q) * d, Math.min(-1, y + Math.sin(q) * d), 0.9]], hash(i, 8) > 0.7 ? "reed" : "weed", null, hash(i, 9) > 0.5 ? 0 : 1); if (i % 12 === 11) { n.ink(); } }
    n.body(2, -9, 14, 9, 0, "ink", 0, function () { return 0; }); n.ink(); var g = L.lights = new Part(); [[-4, -6], [2, -10], [7, -6], [1, -4]].forEach(function (p, j) { g.spark(p[0], p[1], 3, 0.75 + 0.25 * wave(o.nest + j * 0.27)); }); return L; }
  var a = o.a || 0, b = o.bend || 0; function part() { return turned(a, 0, 0, 0, o.y || 0); }
  var tl = L.tail = part(); tl.limb([[-34, 0, 3], [-44, b * 2, 2.4]], "scale"); [-1, 1].forEach(function (z) { tl.tube([[-42, b * 2, 2.6], [-52 + Math.abs(b), b * 4 + z * 7, 2.6], [-61 + Math.abs(b) * 2, b * 5 + z * 13, 1]], "scale", function (t, v, k, s) { return s % 4 < 1.3 ? k : k + 1; }); }); tl.ink();
  var sp = L.spines = part(); [[-16, -11, -25, -28], [-4, -13, -11, -34], [8, -13, 4, -32]].forEach(function (s, i) { var u = o.up || 0; sp.limb([[s[0], s[1], 3], [mix(s[0] - 12, s[2], u), mix(s[1] - 9, s[3], u), 0.7]], "thorn", -1); }); sp.ink();
  var bd = L.body = part(); // plates along the flank, a red throat
  bd.tube([[-37, 0, 3], [-24, 0, 7], [-6, -0.5, 13], [12, -1, 13.5], [27, 0, 10], [38, 2, 5.5], [43, 2.5, 3.6]], "scale", function (t, v, k, s) { if (v > 0.32 + (t < 0.35 ? (0.35 - t) * 3 : 0) && t < 0.97) return ["red", clamp(k + 2 - (o.pale ? 0 : 0), 1, 4)]; if (v > -0.5 && t < 0.68 && t > 0.1) return s % 6.5 < 1.8 ? 1 : k + (s % 6.5 < 3.6 ? 1 : 0); return k; }); bd.ink();
  var f = L.fins = part(); f.tube([[12, 3, 2], [3, 8 + (o.fin || 0), 3.6], [-6, 12 + (o.fin || 0) * 2, 1]], "scale", function (t, v, k, s) { return s % 4 < 1.4 ? k : k + 1; }); f.tube([[-22, -7, 1], [-28, -11, 2.6], [-33, -6, 1]], "scale"); f.ink();
  var h = L.face = part(); h.keep = true; h.line([[20, -9], [17, -2], [19, 6]], "scale", 0); h.line([[43, 4], [36, 6 + (o.gape || 0)]], "ink", 0); if (o.gape) h.limb([[42, 5, 1.5], [36, 7 + o.gape, 2]], "red", 0);
  var e = L.eye = part(); e.eye(29, -4, 5, "amber", 0.45, 0.1); e.line([[26, -9.4], [33, -8]], "scale", 0);
  if (o.wet != null) { var d = L.drops = new Part(); d.spray(o.wx || 0, 42, 10, o.wet, 30, 30, "drop", 7, 1.5); }
  return L;
}
draw(seq(6, function (t) { return { bend: wave(t) * 1.6, up: 0.75, fin: wave(t * 2) * 1.5, y: Math.round(wave(t) * 0.7) }; }).concat(
  [{ bend: -2, a: -0.5, up: 0.2 }, { bend: 1, a: -0.95, up: 1, wet: 0.35, wx: -16, gape: 2 }, { bend: -1, a: -0.35, up: 1, gape: 3 }, { bend: 1.5, a: 0.3, up: 1, gape: 3 }, { bend: -1, a: 0.85, up: 1, gape: 1 }, { bend: 1.5, a: 0.6, up: 0.6, wet: 0.7 }],
  seq(4, function (t) { return { nest: t }; })), pose);

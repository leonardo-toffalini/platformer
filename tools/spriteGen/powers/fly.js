// A fly sees everything many times over. Frightened, it makes you see that too: three of it, and one light between them.
R.false = ["#2c306c70", "#4c549880", "#7480bc90", "#a0b0dca0", "#ccdcf4b0", "#f4f8ffc8"];
var FLY = "wingFar legsFar legsNear abdomen thorax head eye wingNear";
function many(o) {
  var L = { fly: new Part(), others: new Part(), light: new Part() }, n = o.apart, f = frames[o.beat % 4], me = whole(pose(f), FLY), k;
  L.fly.keep = L.others.keep = L.light.keep = true;
  var at = [[0, -26], [-46, 14], [46, 14]].map(function (p, i) { var a = o.turn * 2 * PI, c = Math.cos(a), s = Math.sin(a); return [(p[0] * c - p[1] * 1.6 * s) * n, (p[0] / 1.6 * s + p[1] * c) * n]; });
  for (k = 1; k < 3; k++) if (n) { for (var j = 2; j >= 0; j--) if (j === 0 || n < 1) place(L.others, me, at[k][0] * (1 - j * 0.25) + at[0][0] * j * 0.25, at[k][1] * (1 - j * 0.25) + at[0][1] * j * 0.25, k === 2, function (r, s, x, y) { return hash(x, y) < (o.gone || 0) + j * 0.35 || r === "wing" && s < 2 ? null : ["false", s]; }); }
  place(L.fly, me, at[0][0], at[0][1]);
  if (o.gone) for (k = 1; k < 3; k++) for (j = 0; j < 8; j++) star(L.others, at[k][0] + Math.cos(j * 0.785) * (8 + o.gone * 18), at[k][1] + Math.sin(j * 0.785) * (8 + o.gone * 18), "false", false);
  L.light.spark(at[0][0] - 8, at[0][1] + 3, 3.4 + wave(o.beat / 4) * 0.5, 1); // only one of them has it
  return L;
}
paint(seq(3, function (t, i) { return { beat: i, turn: 0, apart: i * 0.4 }; }).concat(seq(16, function (t, i) { return { beat: i, turn: t, apart: 1 }; }), seq(4, function (t, i) { return { beat: i, turn: 0, apart: 1 + i * 0.05, gone: 0.35 + i * 0.2 }; })), many);

// Stilt's legs, lying to the right from the joint they turn on (the origin); libs/stilt.lua puts them between hip, knee and foot (LONG there).
// The thigh, the shin, and the shin with its knee still lit, for a leg that walks alone.
R.husk = ["#120e12", "#2a2224", "#483a36", "#6c5a4c", "#988068", "#cbb48e"];
R.lampy = ["#2a1408", "#7a3c14", "#d07a20", "#ffb440", "#ffe08c", "#fffbe4"];
function bands(t, v, k, d) { var b = Math.floor(d / 17) % 2; return b ? clamp(k + 1, 0, 5) : k; }
function pose(o) {
  var p = new Part(), i;
  if (o.thigh) { p.tube([[0, 0, 5], [60, -3, 4.4], [150, 0, 4]], "husk", bands); for (i = 1; i < 9; i++) p.limb([[i * 16, -3, 1.6], [i * 16 + 5, -8, 0.6]], "husk", 0); }
  else { p.tube([[0, 0, 4.4], [90, -4, 3], [185, -1, 2.2], [230, 0, 1]], "husk", bands); for (i = 1; i < 10; i++) p.limb([[i * 20, 1, 1.4], [i * 20 + 5, 5, 0.6]], "husk", 0); p.body(0, 0, 7, 6.5, 0, "husk", 0); p.body(0, 0, 4, 3.6, 0, "lampy", 0, function (u, v, k) { return o.lit ? clamp(k + 1, 2, 5) : clamp(k - 1, 0, 2); }); }
  p.ink(); return { leg: p };
}
draw([{ thigh: 1 }, {}, { lit: 1 }], pose);

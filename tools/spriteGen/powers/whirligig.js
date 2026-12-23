// The ring at full speed: the water inside it opens on the sky below, and whoever drops in comes up out of another ring.
R.well = ["#0a0a20", "#16184a", "#2c3484", "#5470bc", "#a4d0ec", "#ffffff"];
var BUG = "wake legs under shell head eye", bugs = {};
function bug(i, fast) { var k = i % 4 + (fast ? 4 : 0); return bugs[k] || (bugs[k] = whole(pose({ t: (i % 4) / 4, fast: fast, a: fast ? -0.07 : 0 }), BUG)); }
function ring(o) {
  var L = { behind: new Part(), well: new Part(), front: new Part() }, i, n = o.open || 0; L.behind.keep = L.front.keep = L.well.keep = true;
  for (i = 0; i < 6; i++) { var a = (o.turn + i / 6) * 2 * PI, s = Math.sin(a), at = [Math.cos(a) * 96, s * 13]; place(s < 0 ? L.behind : L.front, bug(i + o.i, n > 0.2), at[0], at[1], s > 0); }
  if (n) { var w = L.well;
    w.body(0, 1, 84 * n, 13 * n, 0, "well", 0, function (u, v) { var d = Math.sqrt(u * u + v * v), q = ((Math.atan2(v, u) / (2 * PI) * 3 + d * 2.2 - o.turn * 6) % 1 + 1) % 1; if (d > 0.93) return 5; if (d > 0.8) return q < 0.5 ? 4 : 3; if (hash(Math.round(u * 40), Math.round(v * 9)) > 0.955) return 5; return q < 0.22 ? 3 : q < 0.45 ? 2 : d < 0.4 ? 0 : 1; });
    for (i = 0; i < 16 * n; i++) { var t = (hash(i, 3) + o.turn * 3) % 1, x = (hash(i, 1) * 2 - 1) * 62 * n * (1 - t * 0.4); star(w, x, -2 - t * 74 * n, "well", t < 0.45 && i % 3 === 0); } }
  return L;
}
paint(seq(6, function (t, i) { return { turn: t / 6, i: i }; }).concat(seq(4, function (t, i) { return { turn: i / 18, i: i, open: 0.3 + i * 0.23 }; }), seq(6, function (t, i) { return { turn: t / 3, i: i, open: 1 }; }), seq(3, function (t, i) { return { turn: i / 24, i: i, open: 0.75 - i * 0.3 }; })), ring);

// The mayfly carries its one day in its wings: dawn, noon, dusk. Stepped on, it spends what is left of it all at once.
R.dawn = ["#7a508860", "#c8688898", "#f09c8cb0", "#ffd09ccc", "#fff0c8f0", "#ffffff"];
R.noon = ["#5c9cc060", "#8cc8e098", "#b8e8f0b0", "#e4faf4cc", "#ffffe8f0", "#ffffff"];
R.dusk = ["#4a2c6c78", "#8c3c70a8", "#d85c54c0", "#ff9848d8", "#ffd484f0", "#ffffff"];
R.dark = ["#14122cb0", "#222250b8", "#34387cc0", "#5c68b0d8", "#a8b8ecf0", "#ffffff"];
function day(o) {
  var L = pose(o), k, gone = o.gone || 0;
  function sky(r, s, x, y) { if (hash(x, y) < gone) return null; if (r !== "leafw") return [r, s]; if (o.sky === "dark" && s < 4 && hash(x + 3, y * 7) > 0.93) return ["dark", 5]; var hor = o.next && y > -34 + o.pass * 40 ? o.next : o.sky; return [hor, s]; }
  for (k in L) { var p = new Part(); p.keep = true; for (var i = 0; i < L[k].out.length; i++) { var q = L[k].out[i]; if (hash(q[0] % W, q[0]) >= gone) p.set(q[0] % W - OX, Math.floor(q[0] / W) - OY, q[1], 0); } place(p, L[k], 0, 0, false, sky); L[k] = p; }
  var b = L.sun = new Part(); b.keep = true;
  if (o.sun != null) { var a = PI * (1 - o.sun), x = Math.cos(a) * 46, y = 4 - Math.sin(a) * 58, moon = o.sky === "dark", r = moon ? 6 : 7.5;
    for (i = 0; i < 9; i++) { var c = PI * (0.06 + i * 0.11); if (hash(i, 2) > 0.2) b.dot(-Math.cos(c) * 46, 4 - Math.sin(c) * 58, moon ? "dark" : "glow", 3); } // the way it goes
    b.body(x, y, r, r, 0, moon ? "dark" : "glow", 0, function (u, v) { if (moon) return (u - 0.45) * (u - 0.45) + (v + 0.2) * (v + 0.2) < 0.7 ? null : 5; return u * u + v * v < 0.4 ? 5 : 4; });
    if (!moon) for (i = 0; i < 8; i++) { var e = i * PI / 4 + o.t; b.line([[x + Math.cos(e) * 10, y + Math.sin(e) * 10], [x + Math.cos(e) * 13, y + Math.sin(e) * 13]], "glow", 4); } }
  if (gone) for (i = 0; i < 14; i++) star(b, -40 + hash(i, 5) * 84, -52 + hash(i, 6) * 70 - gone * 14, "dark", hash(i, 7) > 0.5);
  return L;
}
function fly(sky) { return seq(4, function (t) { return { t: t, flap: 0.35 + wave(t) * 0.55, y: Math.round(-wave(t) * 2), a: -0.18, sky: sky }; }); }
paint(fly("dawn").concat(fly("noon"), fly("dusk"),
  [["dawn", "noon", 0.12], ["noon", null, 0.32], ["noon", null, 0.5], ["noon", "dusk", 0.7], ["dusk", null, 0.88], ["dusk", "dark", 0.98]].map(function (q, i) { return { t: i / 6, flap: 1.5 - i * 0.2, y: [6, 10, 8, 5, 3, 2][i], a: 0.05 * i, sky: q[0], next: q[1], pass: 0.5, sun: q[2] }; }),
  seq(6, function (t, i) { return { t: t, flap: -0.1, fold: 1, old: true, a: 0.5 + i * 0.12, y: 2 + i, sky: "dark", sun: i < 4 ? 0.2 + i * 0.12 : null, gone: [0, 0, 0.25, 0.5, 0.75, 0.92][i] }; })), day);

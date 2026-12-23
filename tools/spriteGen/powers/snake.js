// The snake that plays dead is only her skin. She slides out of it, and it gets up and fights without her.
R.husk = ["#5c546880", "#8c848c98", "#b8b0a4b0", "#dcd4b8c8", "#f4ecccdc", "#fffff0f0"];
R.dry = ["#3a2430", "#643c34", "#8c5c40", "#b08458", "#ccac7c", "#e4d0a8"];
var SNAKE = "body tongue jaw head", AWAY = 215, SEEN = {};
function husk(o, gone) { return function (r, s, x, y) { if (y > 0 || hash(x, y) < gone) return null; if (r === "ink" && s === 0) return ["husk", 0]; var cx = Math.round(x / 8), cy = Math.round(y / 7), ex = x - cx * 8, ey = y - cy * 7; if (hash(cx, cy) > 0.88 && ex * ex + ey * ey * 1.6 < 4 + hash(cy, cx) * 9) return null; return ["husk", clamp(s + 1, 0, 5)]; }; }
function shed(o) {
  var L = {}, s = pose(o.skin), g = o.gone || 0, b = L.skin = new Part(); b.keep = true;
  if (o.alive) { place(b, whole(s, SNAKE + " eye flowers"), 0, 0); }
  else { place(b, whole(s, SNAKE), 0, o.fall || 0, false, husk(o, g));
    if (g < 0.9) { place(b, s.eye, 0, o.fall || 0, false, function (r, k, x, y) { return y > 0 || r === "snake" ? null : ["ink", 0]; }); place(b, s.flowers, 0, o.fall || 0, false, function (r, k, x, y) { return y > 0 || hash(x, y) < g ? null : [r === "gold" ? "dry" : r, k]; }); } }
  if (g) for (var i = 0; i < 18; i++) { var t = (hash(i, 2) + g) % 1; b.body(-50 + hash(i, 3) * 130 + wave(t + i * 0.2) * 7, -8 - (1 - t) * 116 * (1 - g * 0.6), 3, 1.8, t * 5 + i, "dry", 0, function (u, v, k) { return k + 1; }); }
  if (o.out != null) { var r = L.snake = new Part(), from = 96, x0 = mix(-108, AWAY, o.out); r.keep = true;
    place(r, whole(pose({ slide: o.slide }), SNAKE + " eye flowers"), x0, 0, false, function (q, k, x) { return x < from && o.out < 0.97 ? null : [q, k]; }); }
  return L;
}
var dead = function (t) { return { flat: wave(t) * 0.8, back: true, gape: 0.9, tongue: 1, loll: true, look: 0.5 }; };
paint(seq(2, function (t) { return { skin: dead(t), alive: true }; })
  .concat(seq(5, function (t, i) { return { skin: dead(0), out: 0.18 + i * 0.2, slide: i / 5 }; }))
  .concat([-26, -10].map(function (x, i) { return { skin: rear(x, 40 - i * 26, 0.2), out: 1, slide: i / 6 }; }))
  .concat(seq(6, function (t, i) { return { skin: rear(wave(t) * 8, Math.cos(t * 2 * PI) * 2, 0.05 + wave(t) * 0.07), out: 1, slide: (i + 2) % 6 / 6 }; }))
  .concat([{ lean: [40, 0], neck: [[46, -66, 11], [84, -62, 9]], head: [142, -46, 0.2], gape: 1 }].map(function (q) { return { skin: q, out: 1, slide: 0.3 }; }))
  .concat(seq(4, function (t, i) { return { skin: rear(6, 4, 0.2), out: 1, slide: i / 6, gone: 0.25 + i * 0.22, fall: 8 + i * 20 }; })), shed);

// What the Weaver, the Suitor and their house share: their colors, legs with beads at the joints, her needle, his present, and
// poses that blend into each other. The Weaver is plum and bone, he is russet and peacock, and what glows gold is a soul's light.
R.plum = ["#130c1a", "#2b1d33", "#49304c", "#6d4a66", "#9c7888", "#d2b8b8"];
R.bone = ["#2e2630", "#64565a", "#978676", "#c4b498", "#e6dabc", "#fbf6e2"];
R.lace = ["#4c4258c0", "#7c7080c8", "#a89ca4d0", "#d6ccc4e8", "#f0e8dcf0", "#ffffff"];
R.gold = ["#4e2414", "#94501c", "#cf862c", "#f0b850", "#fce296", "#fffbe0"];
R.fur = ["#1a0e14", "#3a2028", "#633830", "#8c5a3c", "#b88a5c", "#e4c898"];
R.cream = ["#43303a", "#7a6052", "#a88c6c", "#cdb48c", "#e8dab4", "#fff8e0"];
R.peacock = ["#0a1420", "#14303e", "#1d5558", "#328274", "#74b294", "#cfeccc"];
R.rose = ["#220c18", "#451626", "#742a30", "#a04a3a", "#c88458", "#ecc8a0"];
R.sky = ["#0c1418", "#24484c", "#4c8c80", "#8ccca8", "#d4f6d0", "#ffffff"];

// two poses blended, number by number; what isn't a number is the second's from halfway on
function blend(a, b, t) {
  if (typeof a === "number" && typeof b === "number") return a + (b - a) * t;
  if (!a || !b || typeof a !== "object" || typeof b !== "object") return t < 0.5 ? a : b;
  var out = a instanceof Array ? [] : {}, k;
  for (k in a) out[k] = blend(a[k], k in b ? b[k] : a[k], t);
  for (k in b) if (!(k in a)) out[k] = b[k];
  return out;
}
function copy(a, more) { var o = blend(a, a, 0), k; for (k in more || {}) o[k] = more[k]; return o; }
// a leg through its joints [x, y], r thick at the hip: a heavy thigh, then thin and bristled, darker bands and a pale scar at each joint
Part.prototype.jointed = function (j, r, ramp, band, bead, dim) {
  var n = j.length - 1, i, k, me = this;
  for (i = 0; i < n; i++) {
    var a = j[i], b = j[i + 1], ra = r * (1 - i / n * 0.66), rb = r * (1 - (i + 1) / n * 0.78), dx = b[0] - a[0], dy = b[1] - a[1], l = Math.sqrt(dx * dx + dy * dy) || 1, side = dx > 0 ? -1 : 1, sag = i === 0 ? 2 : 4;
    me.tube([[a[0], a[1], ra], [(a[0] + b[0]) / 2 - dy / l * sag * side, (a[1] + b[1]) / 2 + dx / l * sag * side, (ra + rb) / 2 + (i === 0 ? 1.2 : 0)], [b[0], b[1], rb]], ramp,
      function (t, v, q, d) { return t > 0.68 && t < 0.84 ? [band, clamp(q - 1, 0, 3)] : hash(Math.floor(d / 2), Math.floor((v + 1) * 3)) > 0.82 ? q + 1 : q; }, dim);
    for (k = 1; k < l / 6; k++) { var t = k * 6 / l, h = 3 + hash(k, i) * 3, o = (k % 2 ? 1 : -1) * (ra + (rb - ra) * t), x = a[0] + dx * t - dy / l * sag * side * 4 * t * (1 - t), y = a[1] + dy * t + dx / l * sag * side * 4 * t * (1 - t);
      me.line([[x - dy / l * o, y + dx / l * o], [x - dy / l * (o + (o > 0 ? h : -h)) + dx / l * 2, y + dx / l * (o + (o > 0 ? h : -h)) + dy / l * 2]], ramp, 2 - (dim || 0)); }
  }
  for (i = 1; i < n; i++) me.body(j[i][0], j[i][1], r * (1 - i / n * 0.6) * 0.72, r * (1 - i / n * 0.6) * 0.72, 0, bead, 0, function (u, v, q) { return q - 1 - (dim || 0); });
};
// an eye with nothing in it but what it reflects. bright: 0 (dead) .. 1
function bead(p, x, y, r, ramp, bright) {
  p.body(x, y, r + 1, r + 1, 0, "ink", 0, function () { return 0; });
  p.body(x, y, r, r, 0, ramp, 0, function (u, v) { return bright <= 0 ? 0 : clamp(Math.round(bright * 3.2 + v * 1.1 - Math.sqrt(u * u + v * v) * 0.8), 1, 4); });
  if (bright > 0) p.dot(x - r * 0.35, y - r * 0.4, ramp, 5);
}
// her needle: a blackthorn, long and a little bent, with a golden thread through its eye. from x, y, the way a (radians)
function needle(p, x, y, a, len, plain) {
  var c = Math.cos(a), s = Math.sin(a), n = 1.6;
  function on(d, off) { return [x + c * d - s * off, y + s * d + c * off]; }
  var q = [on(-15, 0), on(len * 0.3, 1.5), on(len * 0.7, 1), on(len, -2)];
  p.tube([[q[0][0], q[0][1], 3.4], [q[1][0], q[1][1], 3.6], [q[2][0], q[2][1], 2.3], [q[3][0], q[3][1], 0.7]], "bone", function (t, v, k, d) { return d % 13 < 1.2 && t < 0.8 ? k - 1 : v < -0.35 ? k + 1 : k; });
  if (plain) return;
  for (var i = 0; i < 4; i++) { var m = on(7 + i * 3, 0); p.line([[m[0] - s * 4, m[1] + c * 4], [m[0] + s * 4, m[1] - c * 4]], "gold", 2 + i % 2); }
}
// his present: a soul, wound up in silk and tied with twine. t: 0..1 through its beating
function present(p, x, y, r, t, rot) {
  var g = turned(rot || 0, 0, 0, x, y), b = 0.5 + 0.5 * wave(t), i; g.keep = true;
  g.body(0, 0, r * 0.88, r, 0.12, "gold", 0.08, function (u, v, k) {
    var d = Math.sqrt(u * u + v * v), wrap = (v * 2.6 + u * 1.1 + 40) % 1, over = (v * 1.7 - u * 2 + 40.3) % 1;
    if (d > 0.86 || over < 0.16 || wrap < 0.24) return ["bone", clamp(k + (wrap < 0.24 ? 1 : 0), 1, 4)];
    return clamp(Math.round(4.6 + b * 0.8 - d * 3.6), 1, 5); // what is in it, between the threads
  });
  g.ink();
  g.line([[-r * 0.85, -2], [0, 3], [r * 0.85, -3]], "reed", 1); g.line([[-r * 0.85, -1], [0, 4], [r * 0.85, -2]], "reed", 3);
  g.limb([[0, -r + 1, 2.6], [1, -r - 4, 1.6], [-3, -r - 8, 0.8]], "bone", 1); g.limb([[1, -r - 2, 1.2], [6, -r - 6, 0.7]], "bone", 1); // where it is twisted shut
  g.line([[3, r - 2], [5, r + 4 + wave(t)], [3, r + 9 + wave(t + 0.2)]], "bone", 2);
  p.stamp(g); p.keep = true;
}

// What the Weaver, the Suitor and their house share: their colors, legs with beads at the joints, her needle, his present, and
// poses that blend into each other. The Weaver is plum and bone, he is russet and peacock, and what glows gold is a soul's light.
R.plum = ["#170d24", "#352047", "#5c3569", "#8f5488", "#c98cab", "#f6d0d6"];
R.bone = ["#3e3044", "#85727c", "#bfaea6", "#e8dcc8", "#fcf6e2", "#ffffff"];
R.lace = ["#5a4c6cb0", "#9c90a8b0", "#cfc6d0c0", "#eee6e4d8", "#fffaf0f0", "#ffffff"];
R.gold = ["#6a3018", "#b8661e", "#eca032", "#ffd05c", "#fff0a8", "#fffff0"];
R.fur = ["#24101c", "#542430", "#8c4034", "#c06a3e", "#e8a25c", "#ffdca0"];
R.cream = ["#5c3a3c", "#a8806a", "#dcb88e", "#f6e2b8", "#fffae0", "#ffffff"];
R.peacock = ["#0c1c34", "#12465e", "#1a8288", "#3cc0a4", "#9cf0c4", "#f0fff0"];
R.rose = ["#3a0e28", "#7c1c3c", "#c43a4a", "#f07458", "#ffb47c", "#ffecc4"];
R.sky = ["#101226", "#1e4a66", "#3292a0", "#6cd8c4", "#ccfae0", "#ffffff"];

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
// a leg through its joints [x, y], r thick at the hip: banded, tapering, a bead at each joint
Part.prototype.jointed = function (j, r, ramp, band, bead, dim) {
  var n = j.length - 1, i, me = this;
  for (i = 0; i < n; i++) {
    var a = j[i], b = j[i + 1], ra = r * (1 - i / n * 0.62), rb = r * (1 - (i + 1) / n * 0.72), dx = b[0] - a[0], dy = b[1] - a[1], l = Math.sqrt(dx * dx + dy * dy) || 1, sag = i === 0 ? 0 : 3;
    me.tube([[a[0], a[1], ra], [(a[0] + b[0]) / 2 - dy / l * sag * (dx > 0 ? -1 : 1), (a[1] + b[1]) / 2 + dx / l * sag * (dx > 0 ? -1 : 1), (ra + rb) / 2 + (i === 0 ? 0.8 : 0.2)], [b[0], b[1], rb]], ramp,
      function (t, v, k) { return t > 0.62 && t < 0.8 ? [band, clamp(k, 0, 4)] : t > 0.8 && t < 0.86 ? 0 : k; }, dim);
  }
  for (i = 1; i < n; i++) me.body(j[i][0], j[i][1], r * (1 - i / n * 0.6) * 0.95, r * (1 - i / n * 0.6) * 0.95, 0, bead, 0, function (u, v, k) { return k - (dim || 0); });
};
// her needle: a blackthorn, long and a little bent, with a golden thread through its eye. from x, y, the way a (radians)
function needle(p, x, y, a, len, plain) {
  var c = Math.cos(a), s = Math.sin(a), n = 1.6;
  function on(d, off) { return [x + c * d - s * off, y + s * d + c * off]; }
  var q = [on(-15, 0), on(len * 0.3, 1.5), on(len * 0.7, 1), on(len, -2)];
  p.tube([[q[0][0], q[0][1], 3.4], [q[1][0], q[1][1], 3.6], [q[2][0], q[2][1], 2.3], [q[3][0], q[3][1], 0.7]], "bone", function (t, v, k, d) { return d % 13 < 1.2 && t < 0.8 ? k - 1 : v < -0.35 ? k + 1 : k; });
  if (plain) return;
  for (var i = 0; i < 4; i++) { var m = on(7 + i * 3, 0); p.line([[m[0] - s * 4, m[1] + c * 4], [m[0] + s * 4, m[1] - c * 4]], "gold", 2 + i % 2); }
}
// his present: a soul in silk, tied up in gold. t: 0..1 through its beating
function present(p, x, y, r, t, rot) {
  var g = turned(rot || 0, 0, 0, x, y), b = 0.5 + 0.5 * wave(t); g.keep = true;
  g.body(0, 0, r, r * 0.94, 0, "gold", 0, function (u, v, k) {
    var d = Math.sqrt(u * u + v * v), w = Math.abs(Math.sin(u * 5 + v * 7)) < 0.2 || Math.abs(Math.sin(u * 6 - v * 5 + 1)) < 0.16;
    if (Math.abs(u + v * v * 0.25) < 0.09) return ["rose", clamp(k + 1, 1, 4)];
    if (d > 0.84 || w && d > 0.42) return ["bone", clamp(k + 1, 1, 4)];
    return clamp(Math.round(6 + b * 0.8 - d * 4.2), 2, 5); // the soul in it, through the silk
  });
  g.ink(true);
  [-1, 1].forEach(function (s) { // the bow
    var q = turned(rot || 0, 0, 0, x, y);
    q.limb([[s, -r + 1, 2], [s * r * 0.55, -r - 6, 2.6], [s * r * 0.8, -r - 1, 2.2], [s, -r + 1, 1.6]], "rose", 0);
    q.limb([[s, -r + 1, 1.4], [s * r * 0.5, -r + 7 + wave(t + s * 0.2), 1.3], [s * r * 0.75, -r + 11, 1]], "rose", 1); q.ink(); g.stamp(q);
  });
  g.body(0, -r, 2.4, 2.4, 0, "rose", 0, function () { return 4; });
  p.stamp(g); p.keep = true;
}

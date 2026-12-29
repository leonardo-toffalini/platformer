// The money: dew pearls, and the leaf cups they gather in. build.py puts kit.js before this and the sizes, and calls it with node.
// Every pose is drawn anew: a cup that tips is a cup drawn tipped.
R.dew = ["#0a2444", "#175078", "#2f86ac", "#66c6d8", "#b0f4ee", "#ffffff"];
R.leaf = ["#0a2426", "#17483a", "#2c7446", "#54a64c", "#98d85e", "#e2fba4"];
R.back = ["#08181c", "#0e2c2c", "#164438", "#205c42", "#3c8850", "#8cc860"];
R.stem = ["#0a2426", "#143c34", "#24603e", "#418a48", "#74b858", "#b8e07c"];

function part() { var p = new Part(); p.keep = true; return p; }
// a pearl of dew: dark where the light comes in, bright where it gathers and leaves again. glint 0..1: how far the shine has come round it
function pearl(x, y, rx, ry, glint) {
  var p = part(); x = Math.round(x); y = Math.round(y); ry = ry || rx;
  for (var Y = -10; Y <= 10; Y++) for (var X = -10; X <= 10; X++) {
    var u = X / rx, v = Y / ry, d = Math.sqrt(u * u + v * v); if (d > 1) continue;
    var g = u * 0.55 + v * 0.83, k = g > 0.66 ? 5 : g > 0.42 ? 4 : g > 0.05 ? 3 : 2;
    if (d > 0.8 && g < 0.42) k = g < 0 ? 1 : 2;
    var hx = u + 0.36, hy = v + 0.42; // the window of light on it
    if (Math.abs(hx) < 0.21 && Math.abs(hy) < 0.21) k = 5; else if (Math.abs(hx) < 0.42 && Math.abs(hy) < 0.4 && d < 0.8) k = Math.max(k, 3);
    if (glint && Math.abs(u + v * 0.6 - (glint * 3 - 1.5)) < 0.26 && d < 0.86) k = Math.min(5, k + 2);
    p.set(x + X, y + Y, "dew", k);
  }
  p.ink(true); return p;
}
var POSES = [[4.5, 6.6], [5.5, 6.4], [5.6, 5.6], [6.4, 5.5], [6.6, 4.4]]; // from stretched to squashed

// what is left of it for a moment where it was picked up: drops that fly apart, f 0..1
function drops(f) {
  var p = part(), i;
  for (i = 0; i < 8; i++) {
    var a = i * PI / 4 + 0.3, r = 3 + 10 * (1 - (1 - f) * (1 - f)), s = f < 0.35 ? 1.5 : f < 0.7 ? 1.2 : 0.6;
    var x = Math.cos(a) * r, y = Math.sin(a) * r + 5 * f * f;
    if (f > 0.7 && i % 2) continue;
    for (var Y = -1; Y <= 1; Y++) for (var X = -1; X <= 1; X++) if (X * X + Y * Y <= s * s) p.set(x + X, y + Y, "dew", f < 0.35 ? 5 : 4);
  }
  return p;
}

// c: { a half as wide as the bowl, h how deep, stem how long, pearls [x, up, size] }. lean: how far the stem is over, tip: how far the bowl (radians)
function cup(c, lean, tip, full, sway) {
  var out = [], n = 10, i, x = 0, y = 0, path = [[0, 0, 2.6]];
  for (i = 1; i <= n; i++) { var a = lean * i / n + 0.22 * Math.sin(i / n * PI) * (c.a > 40 ? 1 : 0.7); x += Math.sin(a) * c.stem / n; y -= Math.cos(a) * c.stem / n; path.push([x, y, 2.6 - 0.7 * i / n]); }
  var s = part(); s.limb(path, "stem"); s.ink(true);
  var C = Math.cos(tip), S = Math.sin(tip), A = c.a, Hh = c.h;
  function at(u, v) { return [x + u * C - v * S, y + u * S + v * C]; }
  function each(p, fn) { var m = A + 14; for (var Y = -m; Y <= m; Y++) for (var X = -m; X <= m; X++) { var q = fn(X * C + Y * S, -X * S + Y * C); if (q) p.set(Math.round(x) + X, Math.round(y) + Y, q[0], q[1]); } }
  var gap = A > 30 ? A * 0.21 : A * 0.32; // between two veins
  function low(t) { return -Hh * Math.pow(Math.abs(t), 2.1); }                                   // the belly
  function lip(t) { return -Hh * (0.60 + 0.40 * t * t) + Hh * 0.035 * Math.sin(t * 9 + 1); }      // the rim before us
  function rear(t) { return -Hh * (0.86 + 0.14 * t * t) - Hh * 0.03 * Math.sin(t * 7); }          // and behind the pearls
  var b = part(), f = part();
  each(b, function (u, v) { var t = u / A; if (Math.abs(t) > 1) return null; var r = rear(t), l = lip(t); if (v < r || v > l + 1) return null;
    return ["back", v < r + 1.3 ? 5 : v < r + 2.4 ? 4 : v - r > (l - r) * 0.6 ? 1 : 2]; });
  b.ink();
  each(f, function (u, v) { var t = u / A; if (Math.abs(t) > 1) return null; var l = lip(t), m = low(t); if (v < l || v > m) return null;
    var q = (v - l) / Math.max(1, m - l), up = m - v;
    if (v < l + 1.2) return ["leaf", 5]; if (v < l + 2.4) return ["leaf", 4];
    var k = q < 0.34 ? 3 : q < 0.74 ? 2 : 1; if (t < -0.5 && k < 3) k++; if (t > 0.62 && k > 1) k--;
    var w = (u - Math.abs(up) * 0.5 * (u < 0 ? -1 : 1)) / gap, z = Math.abs(w - Math.round(w)) * gap; // its veins fan out from the stem
    if (z < 0.62 && q > 0.06) k = Math.min(4, k + 1); else if (z < 1.6 && z >= 0.62 && w > Math.round(w) && k > 1) k--;
    return ["leaf", k]; });
  // the two ends of the leaf, drawn out and curling
  var e = at(A - 1, -Hh + 1), g = at(A + 5, -Hh - 2), h = at(A + 7, -Hh + 2 + (sway || 0)); f.limb([[e[0], e[1], 1.5], [g[0], g[1], 1], [h[0], h[1], 0.6]], "leaf", 0);
  e = at(-A + 1, -Hh + 1); g = at(-A - 4, -Hh - 3); f.limb([[e[0], e[1], 1.5], [g[0], g[1], 0.7]], "leaf", 0);
  f.ink();
  out.push(s, b);
  if (full) c.pearls.forEach(function (q, i) { var p = at(q[0], -Hh * 0.6 - q[1]); out.push(pearl(p[0], p[1], q[2])); });
  out.push(f);
  // wet: two drops that hang on the leaf
  var d = part(), w1 = at(-A * 0.42, -Hh * 0.36), w2 = at(A * 0.36, -Hh * 0.28);
  [w1, w2].forEach(function (q) { d.set(q[0], q[1], "dew", 5); d.set(q[0] + 1, q[1], "dew", 4); d.set(q[0], q[1] + 1, "dew", 4); d.set(q[0] + 1, q[1] + 1, "dew", 3); });
  out.push(d);
  // small leaves at its foot
  c.foot.forEach(function (q, i) {
    var p = part(), a = q[1] + (sway || 0) * 0.02, l = q[2], X = q[0], ca = Math.cos(a), sa = Math.sin(a);
    for (var yy = -l - 2; yy <= 1; yy++) for (var xx = -l - 2; xx <= l + 2; xx++) { var t = (xx * ca + yy * sa) / l, v = -xx * sa + yy * ca; if (t < 0 || t > 1) continue; var r = 2.9 * Math.pow(Math.sin(PI * Math.pow(t, 0.7)), 0.8) + 0.3; if (Math.abs(v) <= r) p.set(X + xx, yy, "stem", Math.abs(v) < 0.6 ? 2 : v * (ca < 0 ? -1 : 1) < 0 ? 4 : 3); }
    out.push(p.ink(true));
  });
  return out;
}
var SMALL = { a: 25, h: 23, stem: 13, foot: [[-3, -2.5, 12], [3, -0.65, 13], [0, -1.75, 8]],
  pearls: [[-9, 10, 4.6], [3, 12, 5.6], [12, 8, 4.6], [-15, 4, 4.6], [-4, 4, 5.6], [8, 3, 5.6], [17, 4, 4], [-10, -1, 5], [1, -2, 5], [12, -2, 5]] };
var LARGE = { a: 42, h: 36, stem: 20, foot: [[-5, -2.6, 17], [5, -0.55, 18], [-2, -2, 12], [2, -1.15, 12]],
  pearls: [[-8, 25, 5.6], [5, 26, 5.6], [-17, 18, 5.6], [-2, 18, 7], [12, 18, 5.6], [22, 14, 4.8], [-27, 10, 4.8], [-15, 9, 5.6], [-4, 9, 5.6], [8, 9, 6.6], [20, 7, 5.6], [30, 7, 4.6],
    [-24, 2, 5.6], [-12, 1, 6.4], [1, 0, 5.6], [13, 0, 5.6], [25, 0, 5.4], [-18, -5, 5], [-5, -6, 5], [7, -6, 5], [19, -5, 5]] };

// the rows of a cup's sheet: what it does, and how far over it is in each picture
var TIPS = [0.10, 0.42, 0.80, 1.04, 1.0, 0.78, 0.42, 0.04, -0.20, -0.16, -0.02, 0.09];
function rows(c) {
  var r = [[], [], [], []], i, w;
  for (i = 0; i < 12; i++) { w = wave(i / 12); r[0].push(cup(c, 0.05 * w, 0.045 * wave(i / 12 - 0.08), true, 1.2 * w)); r[3].push(cup(c, -0.03 + 0.05 * w, 0.05 * wave(i / 12 - 0.08), false, 1.2 * w)); }
  for (i = 0; i < 12; i++) { w = Math.sin(i / 12 * 4 * PI) * (1 - i / 12); r[1].push(cup(c, 0.14 * w, 0.16 * w, true, 2 * w)); }
  for (i = 0; i < 12; i++) r[2].push(cup(c, TIPS[i] * 0.45, TIPS[i], i < 1, 3 * TIPS[i]));
  return r;
}
var DRAWN = {
  pearl: function () { return [POSES.map(function (q) { return [pearl(0, 0, q[0], q[1])]; }).concat([0.2, 0.4, 0.6, 0.8].map(function (g) { return [pearl(0, 0, 5.6, 5.6, g)]; })), [0, 0.2, 0.4, 0.6, 0.85].map(function (f) { return [drops(f)]; }), [[pearl(0, 0, 8.6)]]]; },
  small: function () { return rows(SMALL); },
  large: function () { return rows(LARGE); }
};

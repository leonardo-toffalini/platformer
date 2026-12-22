// The water tiger: hangs from the surface by its tail, jaws open, the lights it ate still shining in it. The origin is the
// tip of its tail; its head is below, turned to the right.
R.glass = ["#3a1c20", "#7a4424", "#b87a30", "#e2b04c", "#f8dc88", "#fffad0"];
R.fang = ["#3c1220", "#84282a", "#c85430", "#f09048", "#ffc888", "#fff0d0"];
// jaw 0..1 open; swing: how far the head has gone to the right; dim: its lights; sway
function pose(o) {
  var L = {}, s = o.sway || 0, w = o.swing || 0, d = o.dim || 0;
  var q = [[0, 2, 2.4], [3 + s * 0.3, 18, 5], [9 + s * 0.6 - w * 3, 42, 8.5], [12 + s - w * 7, 66, 11], [6 + s + w * 4, 90, 10.5], [2 + s * 0.6 + w * 22, 108 - Math.abs(w) * 5, 6.5]], c = curve(q), n = c[c.length - 1], m = c[c.length - 8], an = Math.atan2(n[1] - m[1], n[0] - m[0]) - w * 0.25 + (o.look || 0);
  var f = L.fan = new Part(); [[-10, -3], [10, -3], [-6, -6], [6, -6]].forEach(function (p) { f.limb([[0, 3, 1.6], [p[0] * 0.6, 0, 1.3], [p[0], p[1] + (o.t || 0) % 2, 0.7]], "glass", 0); }); f.ink();
  function legs(p, side, dim) { for (var i = 0; i < 3; i++) { var a = c[Math.round(c.length * (0.7 + i * 0.09))], k = Math.sin((o.t || 0) * 1.05 + i * 1.4 + side) * 3, x = a[0] + side * 7, y = a[1]; p.limb([[x, y, 2.4], [x + side * 13, y - 9 + i * 3 + k * 0.5, 1.8], [x + side * 24, y + 3 + i * 3 + k, 0.8]], "glass", dim); } }
  var lf = L.legsFar = new Part(); legs(lf, -1, 1); lf.ink();
  var b = L.body = new Part();
  b.tube(q, "glass", function (t, v, k, sx) { var g = 0; [[0.42, 0.1, 9], [0.58, -0.25, 7], [0.66, 0.3, 6]].forEach(function (z) { var e = Math.sqrt(Math.pow((t - z[0]) * 118, 2) + Math.pow((v - z[1]) * 10, 2)) / z[2]; g = Math.max(g, 1.15 - e); });
    if (g > 0.1 && d < 0.9) return ["glow", clamp(Math.round(1 + g * 4.6 - d * 3), 0, 5)];
    if (Math.abs(v - 0.05) < 0.1 && t > 0.1) return k - 1; return sx % 14 < 1.6 ? k - 1 : sx % 14 < 3.4 ? k + 1 : k; }); b.ink();
  var ln = L.legsNear = new Part(); legs(ln, 1, 0); ln.ink();
  function part() { return turned(an, 0, 0, n[0], n[1]); }
  var h = L.head = part(); h.body(11, 0, 14, 11.5, 0, "glass", -0.1, function (u, v, k) { return Math.abs(v) < 0.07 && u < 0.4 || Math.abs(u + 0.45 + v * v * 0.3) < 0.07 ? k - 1 : k; }); h.ink();
  var e = L.eye = part(); [[15, -7.5], [15, 7.5]].forEach(function (p) { e.eye(p[0], p[1], 3, "amber", 0, 0.5); });
  var j = L.jaws = part(), g = 0.12 + o.jaw * 0.95;
  [-1, 1].forEach(function (z) { var x = 22, y = z * 6, p = [[x, y, 3.6]], a = z * g; for (var i = 1; i < 7; i++) { a -= z * (0.1 + o.jaw * 0.21); x += Math.cos(a) * 5; y += Math.sin(a) * 5; p.push([x, y, 3.6 - i * 0.48]); } j.tube(p, "fang", function (t, v, k) { return t > 0.8 ? k + 1 : k; }); });
  j.ink(); return L;
}
draw(seq(6, function (t, i) { return { t: i, sway: wave(t) * 3, jaw: 0.75 + 0.06 * wave(t) }; }).concat(
  [{ t: 0, sway: -2, jaw: 0.95, dim: 0.5 }, { t: 1, sway: -5, jaw: 1.12, dim: 0.95, swing: -0.35 }], [{ t: 2, jaw: 1, swing: 0.6, dim: 0.5 }, { t: 3, jaw: 0.15, swing: 1.3, dim: 0.2 }, { t: 4, jaw: 0, swing: 0.8 }],
  seq(4, function (t, i) { return { t: i, sway: wave(t) * 2, jaw: 0, look: wave(t) * 0.22 }; })), pose);

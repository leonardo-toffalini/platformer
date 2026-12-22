// The crayfish: walks behind its claws, and shoots backward with its tail. Faces right; its feet are on the origin.
R.bark = ["#1e1826", "#44323a", "#70544a", "#9c7c60", "#c8aa80", "#eed8ac"];
R.feel = ["#4c1a20", "#8c3a24", "#cc682c", "#f0984a", "#ffc880", "#fff0c8"];
function plate(u, v, k, nx, ny) { var h = hash(Math.round(u * 22), Math.round(v * 7)); if (ny < -0.2 && hash(Math.round(u * 8), Math.round(v * 4) + 3) > 0.62) return ["moss", clamp(k, 1, 4)]; return h > 0.86 ? k + 1 : h < 0.16 ? k - 1 : k; }
// walk 0..1; gape 0..1; reach: claws thrust forward; curl 0..1: the tail under it; back: over on its shell
function pose(o) {
  var L = {}, a = o.a || 0, dx = o.dx || 0, dy = o.dy || 0, g = o.gape || 0, r = o.reach || 0, c = o.curl || 0, bob = o.walk == null ? 0 : Math.round(wave(o.walk * 2) * 0.7);
  function part() { return turned(a, 0, -18, dx, dy + bob); }
  function claw(p, x, y, up, dim) { // an arm of three joints, then the pincer
    var ex = x + 15 + r * 8, ey = y + 3 - up * 6, hx = ex + 13 + r * 8, hy = ey - 8 - up * 7, an = -0.22 - up * 0.25 + (o.back ? 0.5 : 0), ca = Math.cos(an), sa = Math.sin(an), i;
    p.limb([[x, y, 3.4], [ex, ey, 4]], "bark", dim); p.limb([[ex, ey, 4], [hx, hy, 5]], "bark", dim);
    function at(u, v) { return [hx + u * ca - v * sa, hy + u * sa + v * ca]; }
    var q = at(9, 0); p.body(q[0], q[1], 14, 9.5, an, "bark", 0.1, function (u, v, k) { return hash(Math.round(u * 12), Math.round(v * 8)) > 0.88 ? k + 1 - dim : k - dim; });
    [[-1, 1], [1, 0.8]].forEach(function (s) { var z = s[0], b = z * (0.16 + g * 0.6), pts = [], x0 = 18, y0 = z * 5; for (i = 0; i < 6; i++) { var w = at(x0, y0); pts.push([w[0], w[1], (5.6 - i * 0.85) * s[1]]); b -= z * 0.16 * (0.5 + g); x0 += Math.cos(b) * 4.6; y0 += Math.sin(b) * 4.6; }
      p.tube(pts, "bark", function (t, v, k) { return (t > 0.85 ? k + 1 : k) - dim; }); for (i = 1; i < 5; i++) { var m = pts[i]; if (g > 0.15) p.limb([[m[0] - sa * -z * -1 * 2, m[1] + ca * -z * 2, 1.1], [m[0] + sa * z * 5, m[1] - ca * z * 5, 0.5]], "thorn", dim - 1); } });
  }
  function legs(p, s, dim) { for (var i = 0; i < 4; i++) { var hip = [-22 + i * 11, -13], w = o.walk == null ? [0, 0] : gait(o.walk + i * 0.25 + s, 5, 4), f = o.back ? p.at(-26 + i * 13 + wave(o.t + i * 0.3 + s) * 5, 12) : [dx - 30 + i * 13 + w[0] + s * 6 - (c ? 4 + dx * 0.1 : 0), o.air ? 2 + dy : w[1]]; p.leg(hip, f, 9, 13, o.back ? -1 : 1, 2.5, "bark", dim); } }
  var cf = L.clawFar = part(); claw(cf, 30, -18, 0.9, 1); cf.ink();
  var lf = L.legsFar = part(); legs(lf, 0.5, 1); lf.ink();
  var t = L.tail = part(), x = -28, y = -19, b = PI + 0.2, seg = [], i; // rings, each hung from the last; the fan at the end
  for (i = 0; i < 6; i++) { b -= c * 0.52 - 0.03 * (1 - c) * i * -1; x += Math.cos(b) * 10.4; y += Math.sin(b) * 10.4; seg.push([x, y, b, 12 - i * 1.15]); }
  var e = seg[5]; [-0.85, -0.42, 0, 0.42, 0.85].forEach(function (z) { var n = e[2] + z * (0.75 + c * 0.25), px = e[0] + Math.cos(e[2]) * 2, py = e[1] + Math.sin(e[2]) * 2; t.body(px + Math.cos(n) * 11, py + Math.sin(n) * 11, 11, 4.4, n, "bark", -0.2, function (u, v, k) { return Math.abs(v) < 0.14 ? k - 1 : u > 0.72 ? ["feel", k + 1] : k; }); });
  for (i = 5; i >= 0; i--) { var q = seg[i], tp = part(); tp.body(q[0], q[1], 7.6, q[3], q[2], "bark", 0, function (u, v, k, nx, ny) { return u > 0.5 ? k - 1 : u < -0.1 && u > -0.45 ? k + 1 : plate(u, v, k, nx, ny); }); tp.ink(); t.stamp(tp); }
  t.ink();
  var h = L.shell = part();
  h.body(2, -20, 33, 14.5, 0, "bark", 0.16, function (u, v, k, nx, ny) { if (Math.abs(u - 0.18 - v * v * 0.22) < 0.035) return 0; return v > 0.62 && (u * 8 + 20) % 1 < 0.3 ? k - 1 : plate(u, v, k, nx, ny); });
  h.limb([[30, -24, 3], [40, -27, 1.8], [46, -29, 0.7]], "bark", -1); h.ink();
  var fl = L.feelers = part(), sw = o.wag || 0; [[-46, 84, 1], [-34, 90, -1]].forEach(function (z) { fl.tube([[34, -21, 1.8], [54 - c * 6, z[0] * 0.75 - 4, 1.4], [z[1] - c * 14, z[0] + sw * z[2], 0.7]], "feel", function (tt, v, k, s) { return s % 5 < 1.2 ? k - 1 : k + 1; }); }); fl.ink();
  var ey = L.eye = part(); ey.limb([[30, -25, 2.2], [34, -30, 2.4]], "bark"); ey.ink(); if (o.back) { ey.keep = true; ey.line([[32, -33], [37, -28]], "feel", 4); ey.line([[37, -33], [32, -28]], "feel", 4); } else ey.eye(35, -31, 3.4, "amber", 0.4, 0);
  var ln = L.legsNear = part(); legs(ln, 0, 0); ln.ink();
  var cn = L.clawNear = part(); claw(cn, 24, -12, o.up == null ? 0.1 : o.up, 0); cn.ink();
  return L;
}
draw(seq(6, function (t) { return { walk: t, gape: 0.15, wag: wave(t) * 2 }; }).concat(
  [{ gape: 0.6, a: -0.03, dx: -2, up: 0.3 }, { gape: 1, a: -0.05, dx: -4, up: 0.5 }], [{ gape: 0.05, reach: 1, dx: 4 }, { gape: 0, reach: 0.5, dx: 2 }],
  [{ curl: 0.6, gape: 0.6, dx: -4, dy: -12, air: true }, { curl: 1, gape: 1, reach: 0.9, a: 0.1, dx: -16, dy: -14, air: true }, { curl: 0.35, gape: 0.7, reach: 0.9, a: 0.05, dx: -8, dy: -10, air: true }],
  seq(4, function (t) { return { back: true, t: t, a: PI + wave(t) * 0.05, dy: 2, gape: 0.4 + 0.4 * wave(t), wag: wave(t) * 4, curl: 0.25 }; })), pose);

// The giant bullfrog: an island until he blinks, with the lights he swallowed in his throat. Faces right; he sits on the
// origin, or floats with the waterline there.
R.hide = ["#141f22", "#2b3f2a", "#4a6432", "#70883c", "#9cae54", "#d2da8c"];
R.throat = ["#4c3a3a", "#8c7a58", "#bcae78", "#dcd29c", "#f4eec4", "#ffffe8"];
R.lily = ["#4c2450", "#9a5a94", "#d894bc", "#f6c8dc", "#ffecf0", "#ffffff"];
R.leaf = ["#10252a", "#1e4436", "#336a40", "#559048", "#86b45a", "#c4dc8a"];
// warts and blotches, and moss where the rain falls
function hide(s, w, v, k, moss) {
  var gx = Math.floor(s / 13), gy = Math.floor(w / 11 + 40), dx = s - gx * 13 - 3 - hash(gx, gy) * 7, dy = w - (gy - 40) * 11 - 3 - hash(gy, gx) * 5, d = dx * dx + dy * dy, r = 2 + hash(gx + 3, gy) * 9;
  if (hash(gx, gy + 7) > 0.35) { if (d < r) return dx + dy < 0 ? k + 2 : k + 1; if (d < r + 7 && dx + dy > 0) return k - 1; }
  var b = Math.sin(s * 0.061 + 1.3) + Math.sin(w * 0.09 + s * 0.03) + Math.sin(s * 0.13 - w * 0.07);
  if (v < moss - 0.12 * b) { var h = hash(Math.floor(s / 2), Math.floor(w / 2)); return ["moss", clamp(k + (h > 0.7 ? 1 : h < 0.25 ? -1 : 0), 1, 4)]; }
  return b > 1.25 ? k - 1 : k;
}
// swell 0..1; tongue 0..1; lid 0..1; breath in px; gape 0..1; float: only his back above the water
function pose(o) {
  var L = {}, b = o.breath || 0, sw = o.swell || 0, g = o.gape || 0, dy = (o.dy || 0), i; function part() { return turned(o.a || 0, -60, 0, 0, dy); }
  function done(p, soft) { if (o.float) p.cut(0); p.ink(soft); return p; }
  function toes(p, x, y, l, n, dim) { for (var j = 0; j < n; j++) { var q = (j - (n - 1) / 2); p.limb([[x, y - 2, 5.5], [x + l * 0.6 + q * 5, y + q * 1.6 - 2, 4], [x + l + q * 9, y + q * 2 - 1, 4.4]], "hide", dim); } }
  var af = L.armFar = part(); af.limb([[70, -88, 18], [92, -44, 13], [84, -12, 9]], "hide", 1); toes(af, 86, -4, 34, 3, 1); done(af);
  var ff = L.footFar = part(); toes(ff, -20, -3, 62, 3, 1); done(ff);
  var bd = L.body = part(), q = [[-112, -50, 44], [-78, -80 - b * 0.6, 64], [-22, -102 - b, 76], [34, -112 - b, 70], [58, -118 - b, 56]];
  bd.tube(q, "hide", function (t, v, k, s) { if (v > 0.45 && t > 0.62) return ["throat", clamp(k + 1, 0, 3)]; return hide(s, v * 66, v, k, -0.52); }); done(bd);
  var hb = part(), hy = -b * 0.8 - g * 6;
  if (sw > 0.05) { var sc = L.sac = part(), r = 26 + sw * 44, cx = 84 + sw * 26, cy = -92 + sw * 22 - b; // thin skin stretched over many lights
    sc.body(cx, cy, r * 1.1, r, 0, "glow", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v), z = 0; for (i = 0; i < 9; i++) { var x = (hash(i, 1) - 0.5) * 1.25, y = (hash(i, 2) - 0.45) * 1.2 + 0.05 * wave((o.t || 0) + i * 0.3), e = Math.sqrt((u - x) * (u - x) + (v - y) * (v - y)) * r; z = Math.max(z, 1 - e / (7 + hash(i, 3) * 5)); }
      if (d > 0.93) return ["throat", 1]; var vein = Math.abs(Math.sin(u * 5 + Math.sin(v * 6) * 1.2) + Math.sin(v * 4.4 + u * 2)) < 0.09; if (z > 0.55) return 5; if (z > 0.15) return 4; if (vein) return ["throat", 1]; return clamp(Math.round(0.6 + sw * 1.6 + (1 - d) * 1.6 - v * 0.5), 0, 3); }); done(sc); }
  var jw = L.jaw = part(); jw.tube([[22, -112 + hy, 32], [70, -108 + hy + g * 16, 27 + b * 0.5], [112, -113 + hy + g * 26, 22], [140, -119 + hy + g * 31, 16]], "throat", function (t, v, k, s) { return s % 17 < 1.5 && v > 0.1 ? k - 1 : hash(Math.floor(s / 2), Math.floor((v + 1) * 11)) > 0.9 ? k - 1 : k; }); done(jw);
  if (o.tongue) { var tg = L.tongue = part(), n = 175 * o.tongue, y0 = -118 + g * 14; tg.keep = true; tg.tube([[86, y0, 13], [120 + n * 0.3, y0 - 6, 10], [130 + n * 0.75, y0 + 12 * o.tongue, 9], [130 + n, y0 + 30 * o.tongue, 15], [142 + n, y0 + 36 * o.tongue, 12]], "red", function (t, v, k, s) { return v < -0.35 && v > -0.6 ? 5 : Math.abs(v - 0.05) < 0.1 ? k - 1 : k; }); done(tg); }
  if (g > 0.2) { var mo = L.tongue = L.tongue || part(), m2 = part(); m2.keep = true; m2.tube([[40, -122 + hy, 13], [90, -122 + hy + g * 7, 15 * g + 2], [134, -124 + hy + g * 13, 9 * g + 1]], "red", function () { return 0; }); m2.stamp(mo); L.tongue = m2; }
  var hd = L.head = part();
  hd.tube([[4, -136 + hy, 50], [50, -152 + hy, 45], [96, -148 + hy, 36], [128, -142 + hy, 28], [141, -139 + hy, 23]], "hide", function (t, v, k, s) { if (v > 0.6 && t > 0.24) return v > 0.8 ? 0 : k; return hide(s + 40, v * 46, v, k, t < 0.35 ? -0.4 : -2); });
  hd.body(36, -132 + hy, 17, 17, 0, "hide", 0, function (u, v, k) { var d = Math.sqrt(u * u + v * v); return d > 0.86 ? 0 : d > 0.68 ? k + 1 : d < 0.3 ? k + 2 : 1; }); // the ear
  hd.limb([[60, -166 + hy, 4], [34, -160 + hy, 5], [17, -142 + hy, 5], [16, -122 + hy, 4]], "hide", -1); hd.limb([[152, -151 + hy, 1.2], [155, -149 + hy, 1]], "ink", 0); done(hd);
  var ey = L.eye = part(); ey.body(80, -186 + hy, 23, 20, -0.1, "hide", 0, function (u, v, k) { return hash(Math.round(u * 9), Math.round(v * 9)) > 0.84 ? k + 1 : k; }); done(ey);
  if (!(o.lid >= 1)) { ey.keep = true; ey.body(84, -184 + hy, 15, 12.5, 0, "amber", 0, function (u, v, k) { var w = u * u + v * v; if (v < -1 + (o.lid || 0) * 2) return ["hide", v > -1 + (o.lid || 0) * 2 - 0.17 ? 0 : 3]; if (w > 0.84) return 0; if (u < -0.3 && u > -0.55 && v < -0.18 && v > -0.6) return 5; if (Math.pow(u / 0.62, 2) + Math.pow((v - 0.05) / 0.34, 2) < 1) return 0; return w > 0.55 ? 2 : 3; }); }
  else ey.limb([[70, -181 + hy, 1], [84, -177 + hy, 1], [98, -181 + hy, 1]], "hide", 2); if (o.float) ey.cut(0);
  var cr = L.crown = part(); // a lily pad, notched and veined, with its flower
  cr.limb([[-14, -176 + hy, 2], [-34, -160 + hy, 1.8], [-42, -136 + hy, 1.4]], "leaf"); cr.body(32, -199 + hy, 50, 10.5, -0.12, "leaf", 0, function (u, v, k) { if (u > 0.55 && Math.abs(v + 0.2) < (u - 0.55) * 0.7) return null; if (v > 0.55) return 0; var a = Math.atan2(v * 0.8, u + 0.25) * 2.6; return Math.abs(a - Math.round(a)) < 0.07 ? k + 1 : k; }); done(cr);
  [[-1.45, 14, 1], [1.45, 14, 1], [-1.0, 20, 0], [1.0, 20, 0], [-0.55, 23, 0], [0.55, 23, 0], [0, 24, -1], [-0.28, 18, -1], [0.3, 18, -1]].forEach(function (z) { var pt = part(), a = z[0] - PI / 2, x = 12 + Math.cos(a) * z[1] * 0.55, y = -206 + hy + Math.sin(a) * z[1] * 0.5; pt.body(x, y, z[1] * 0.52, 4.6, a, "lily", 0, function (u, v, k) { return u > 0.75 ? 2 : k + 1 - Math.max(0, z[2]); }); done(pt, true); cr.stamp(pt); });
  var yk = part(); yk.body(12, -209 + hy, 4, 3.4, 0, "amber", 0, function (u, v, k) { return k + 1; }); done(yk, true); cr.stamp(yk);
  var hn = L.haunch = part(); hn.body(-82, -52, 58, 47, -0.25, "hide", 0.1, function (u, v, k) { return hide(u * 58 + 200, v * 47, v, k, -0.55); });
  hn.tube([[-124, -20, 16], [-100, -12, 14], [-50, -9, 9], [-8, -7, 7]], "hide", function (t, v, k, s) { return Math.floor(s / 13) % 2 && v < 0.2 ? k - 1 : k; }); toes(hn, -8, -3, 50, 4, 0); done(hn);
  var ar = L.arm = part(); ar.tube([[14, -92 - b * 0.5, 24], [30, -62, 21], [46, -38, 17], [38, -14, 12]], "hide", function (t, v, k, s) { return Math.floor(s / 15) % 2 && Math.abs(v) < 0.5 ? k - 1 : hide(s, v * 20, v, k, -2); }); toes(ar, 40, -3, 40, 4, 0); done(ar);
  return L;
}
R.red = ["#5a1030", "#a42a48", "#de5264", "#ff8488", "#ffb8ac", "#fff0e8"];
draw([{ float: true, dy: 150, lid: 1 }, { float: true, dy: 151, lid: 0.6 }, { float: true, dy: 150, lid: 0.25 }, { float: true, dy: 149, lid: 0.35 }].concat(
  seq(4, function (t, i) { return { breath: 1.5 + wave(t) * 2, lid: i === 3 ? 0.7 : 0.3, t: t }; }), [{ swell: 0.3, breath: 2, lid: 0.3, t: 0 }, { swell: 0.65, breath: 3, lid: 0.2, t: 0.25 }, { swell: 0.95, breath: 4, lid: 0.1, t: 0.5 }, { swell: 1.05, breath: 4, lid: 0.1, t: 0.75 }],
  [{ gape: 0.7, tongue: 0.35, lid: 0.5, a: 0.02 }, { gape: 1, tongue: 1, lid: 0.6, a: 0.04 }, { gape: 0.5, tongue: 0.2, lid: 0.4, a: 0.02 }]), pose);

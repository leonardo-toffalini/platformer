// The whirligig: a polished shell that skates on the water. Faces right; the waterline is at the origin.
R.shine = ["#10142c", "#1e3150", "#34587c", "#5a8cac", "#9accd6", "#eefcf4"];
R.lime = ["#1c3a24", "#3c7a34", "#78b83c", "#b4e25c", "#e8faa0", "#ffffff"];
function pose(o) {
  var L = {}, a = o.a || 0, y = o.y || 0; function part() { return turned(a, 0, -4, 0, y); }
  var w = L.wake = new Part(); w.keep = true; if (!o.up) for (var i = 0; i < (o.fast ? 4 : 2); i++) { var q = (o.t * (o.fast ? 2 : 1) + i / 4) % 1; w.line([[-28 - q * 16 - (o.fast ? 4 : 0), 1 + i % 2 * 2], [-22 - q * 12, 1 + i % 2 * 2]], "drop", 3 - Math.round(q * 2)); w.line([[27 + q * 3, 2], [30 + q * 4, 1]], "drop", 3); }
  var l = L.legs = part(); if (!o.up) [-10, 2].forEach(function (x, i) { var r = Math.cos((o.t + i * 0.5) * 2 * PI); l.limb([[x, 1, 2], [x - 5 + r * 6, 7, 2.2]], "amber", 0); }); else [-12, -2, 9].forEach(function (x, i) { l.limb([[x, -1, 1.8], [x + wave(o.t + i / 3) * 5, 8, 1.4]], "amber", 0); }); l.ink();
  var u = L.under = part(); u.body(2, -1, 24, 6, 0, "amber", 0, function (s, v, k) { return v < -0.2 ? 0 : k; }); u.ink();
  var sh = L.shell = part(); // the sky in it: a pale band and a dark horizon
  sh.body(-3, -4, 25, 12, 0.03, "shine", 0.12, function (s, v, k, nx, ny) { if (v > 0.32) return null; if (v > 0.05) return s * 9 % 2 < 0.4 ? 0 : 1; var hz = Math.abs(v + 0.34 + 0.12 * s * s); if (hz < 0.08) return 1; if (v < -0.42) return (s + 1) * 6 % 1 < 0.16 ? k - 1 : clamp(k + 1, 2, 4); return k; });
  sh.body(-10, -12.5, 7, 1.5, -0.12, "shine", 0, function () { return 5; }); sh.ink();
  var h = L.head = part(); h.body(20, -5, 8, 7.5, 0, "shine", 0.1); h.limb([[26, -4, 1.4], [29, -2, 0.8]], "shine", 1); h.ink();
  var e = L.eye = part(); e.eye(23, -7, 2.7, "amber", 0.3, 0); e.body(23.5, 0, 2.6, 2.3, 0, "lime", 0, function (s, v) { return s < 0 && v < 0 ? 5 : 3; });
  return L;
}
draw(seq(4, function (t) { return { t: t, y: Math.round(wave(t) * 0.6) }; }).concat(seq(4, function (t, i) { return { t: t, fast: true, a: -0.07, y: i % 2 ? -1 : 0 }; }), [{ up: true, t: 0, a: -0.7, y: -8 }, { up: true, t: 0.3, a: -2.2, y: -14 }, { up: true, t: 0.6, a: -4.2, y: -12 }, { up: true, t: 0.9, a: -5.8, y: -5 }]), pose);

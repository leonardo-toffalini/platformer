// A cradle: a woven willow pod with a soul tied into it, then the same pod open and empty. The origin is its top, where the
// thread holds it. The tied one is 59 px tall; the open one's rim, which the frog stands on, is 25 px down, 64 px wide.
function weave(p, half, y0, y1, dark) { // strips of willow, over and under
  for (var y = y0; y <= y1; y++) { var h = half(y); if (h < 0.5) continue;
    for (var x = -h; x <= h; x++) {
      var a = Math.asin(clamp(x / h, -1, 1)) * 3.2, i = Math.floor(a + 20), j = Math.floor((y - y0) / 8), fa = a + 20 - i, fb = (y - y0) / 8 - j, u = x / h;
      if (fa > 0.27 && fb > 0.27) { if (dark) p.set(x, y, "bark", 1); continue; } // a gap: what is inside shows
      var over = fa <= 0.27 && (fb > 0.27 || (i + j) % 2), k = over ? (fa < 0.12 ? 4 : 3) : (fb < 0.14 ? 4 : 2);
      p.set(x, y, dark ? (over ? "reed" : "rust") : over ? "rust" : "bark", k - (u > 0.45 ? 1 : 0) - (Math.abs(u) > 0.85 ? 1 : 0) - (dark && u < -0.6 ? 1 : 0));
    }
  }
}
function knot(p, y) { // the frog's clumsy reed knot: wound round the neck, one loop left standing, the ends any way
  for (var i = 0; i < 3; i++) p.limb([[-10 - i * 0.6, y + i * 3.2 + (i % 2), 1.7], [0, y + 1.6 + i * 3, 1.7], [10 + i * 0.6, y + i * 3.2 - (i % 2), 1.7]], "reed", i % 2);
  p.limb([[2, y + 3, 1.7], [7, y - 6, 1.6], [12, y - 5, 1.5], [9, y + 1, 1.5], [3, y + 4, 1.6]], "reed", 0);
  p.limb([[1, y + 4, 1.8], [-6, y + 13, 1.4], [-4, y + 21, 0.7]], "reed", 0); p.limb([[3, y + 4, 1.8], [7, y + 11, 1.3], [13, y + 13, 0.7]], "reed", 1); p.body(2, y + 4, 3.4, 3, 0.3, "reed", 0);
}
function leaves(p, y, half, up) { for (var i = 0; i < 12; i++) { var x = -half + 2 * half * i / 11; p.leaf(x, y, PI / 2 - x / half * (up ? 1.5 : 1.0), 9 + hash(i, 2) * 5, 1.9, "willow", i % 2 + (x > 0 ? 1 : 0)); } }
draw([0, 1], function (open) {
  var L = {}, b = L.inside = new Part(), w = L.weave = new Part(), r = L.rim = new Part(), k = L.knot = new Part(); w.keep = b.keep = true;
  if (!open) {
    var half = function (y) { return 23 * Math.sin(PI * Math.pow(clamp((y - 2) / 57, 0, 1), 0.72)) + (y < 57 ? 0.6 : 0); };
    for (var y = 5; y < 57; y++) for (var h = half(y), x = -h; x <= h; x++) { var d = Math.sqrt(x * x / 480 + Math.pow((y - 31) / 24, 2)); b.set(x, y, "glow", d < 0.4 ? 5 : d < 0.65 ? 4 : d < 0.9 ? 3 : 2); }
    weave(w, half, 4, 58); w.ink(true); leaves(r, 6, 13); r.ink(true); knot(k, 4); k.ink(true);
    b.limb([[0, 57, 2.4], [0, 63, 1]], "rust", 1);
  } else {
    var cup = function (y) { return y < 27 ? 31 : 31 * Math.pow(Math.cos(clamp((y - 27) / 36, 0, 1) * PI / 2), 0.6); };
    weave(w, cup, 28, 61, true); w.ink(true);
    r.limb([[-31, 27, 2.6], [-10, 28, 2.6], [12, 28, 2.6], [31, 27, 2.6]], "reed", 0); for (x = -30; x < 31; x += 6) r.limb([[x, 25.5, 1.1], [x + 3, 30, 1.1]], "rust", 0); r.ink(true);
    b.limb([[0, 0, 1.2], [-14, 12, 1.2], [-30, 26, 1.4]], "reed", 1); b.limb([[0, 0, 1.2], [14, 12, 1.2], [30, 26, 1.4]], "reed", 1); b.ink(true); // slings
    k.limb([[0, 0, 2.6], [0.1, 1, 2.6]], "reed", 0); k.limb([[-26, 28, 1.7], [-30, 38, 1.3], [-28, 45, 0.7]], "reed", 0); k.ink(true); // the undone reed
  }
  return L;
});

// What the frog bounces on in the first level (E, libs/blade.lua): spikes that grow out of the wall behind it, toward us, and hang on nothing else.
// A dark boss of roots lies flat on that wall, and the spikes stand out from it: the outer ones seen from the side, the inner ones shorter, as
// they point at us, and one straight out of the middle. Nine pictures, from sprung up to pressed down: the foot stays, the points give.
R.hook = ["#4a3438", "#a88c74", "#e4d2ac", "#f8ecc8", "#fffae8", "#ffffff"];
R.wood = ["#17121c", "#2a2029", "#403038", "#58424a", "#74585a", "#90706a"];
R.shade = ["#08081070", "#08081070", "#08081070", "#08081070", "#08081070", "#08081070"];
function ring(p, n, turn, from, to, r, d, dim) { // n spikes around the middle; d: how far their points are pushed down
  for (var i = 0; i < n; i++) { var a = turn + i * 2 * PI / n, c = Math.cos(a), s = Math.sin(a), far = to * (1 + (hash(i, n) - 0.5) * 0.12);
    p.limb([[c * from, s * from, r], [c * (from + far) / 2, s * (from + far) / 2 + d * 0.35, r * 0.68], [c * far, s * far + d, 0.5]], "hook", dim(s)); }
}
function burst(d) { return function (L) {
  var w = L.shadow = new Part(), b = L.wood = new Part(), o = L.outer = new Part(), m = L.inner = new Part(), i;
  w.body(4, 6 + d * 0.3, 19, 18, 0, "shade", 0); // what it throws on the wall
  for (i = 0; i < 7; i++) { var a = 0.3 + i * 2 * PI / 7 + (hash(i, 1) - 0.5) * 0.3, n = 21 + hash(i, 2) * 5, k = a + (hash(i, 3) - 0.5) * 0.9;
    b.limb([[Math.cos(a) * 6, Math.sin(a) * 6, 4.6], [Math.cos(a) * 14, Math.sin(a) * 14, 3], [Math.cos(k) * n, Math.sin(k) * n, 0.7]], "wood", 0); }
  b.body(0, 0, 12, 12, 0, "wood", 0); b.ink();
  ring(o, 9, -PI / 2, 5, 20, 3.1, d * 0.7, function (s) { return s > 0.3 ? 1 : 0; }); o.ink();
  ring(m, 6, -PI / 2 + 0.5, 2, 11, 2.9, d * 0.9, function (s) { return s > 0.3 ? 1 : 0; }); m.ink();
  var c = new Part(); c.body(0, d * 0.5, 4.6, 4.6, 0, "rust", 0); c.ink(); // the one that points straight at us
  c.limb([[0, d * 0.5, 3], [-0.5, d * 0.8 - 1.5, 1.8], [-1, d - 3, 0.6]], "hook", 0); c.dot(-1, d - 3, "hook", 5); m.stamp(c);
}; }
var frames = [], k;
for (k = -4; k <= 4; k++) frames.push(burst(k * 1.8));
draw(frames, function (f) { var L = {}; f(L); return L; });

// For drawing a mob's power around the mob itself: its own script comes after this one, and its draw does nothing.
var paint = draw; draw = function () {};
// all of a pose's parts as one, in this order
function whole(L, order) { var p = new Part(); order.split(" ").forEach(function (l) { if (L[l]) p.stamp(L[l]); }); return p; }
// puts one part on another, moved and mirrored. as(ramp, step, x, y): another [ramp, step], or null for no pixel
function place(to, p, dx, dy, flip, as) {
  for (var y = Math.max(0, p.y0 - 1); y <= Math.min(H - 1, p.y1 + 1); y++) for (var x = 0; x < W; x++) { var i = y * W + x; if (!p.r[i]) continue;
    var X = (x - OX) * (flip ? -1 : 1) + dx, Y = y - OY + dy, c = as ? as(p.r[i], p.s[i], X, Y) : [p.r[i], p.s[i]]; if (c) to.set(X, Y, c[0], c[1]); }
  return to;
}
// a ghost of it in one ramp, gone 0..1 of the way to nothing, and nothing below the ground
function ghost(ramp, gone, brighter) { return function (r, s, x, y) { return y > 0 || hash(x, y) < (gone || 0) ? null : [ramp, clamp((r === "ink" ? 0 : s) + (brighter || 0), 0, 5)]; }; }
function star(p, x, y, ramp, big) { p.keep = true; p.dot(x, y, ramp, 5); if (big) [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) { p.dot(x + d[0], y + d[1], ramp, 3); }); }

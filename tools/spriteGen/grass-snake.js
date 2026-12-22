// The grass snake, with marsh marigolds for a collar. Faces right; it lies on the origin.
R.snake = ["#16202e", "#2a4046", "#46665c", "#6c8e72", "#9cb88e", "#d4e2b4"];
R.pale = ["#4a4450", "#8a8678", "#bcb898", "#dedcb8", "#f4f2d4", "#ffffff"];
R.gold = ["#7a3a1c", "#c8781c", "#f0a824", "#ffd23c", "#fff07c", "#fffbd0"];
R.tongue = ["#4a1430", "#8a2440", "#c8405a", "#ee6a78", "#ffa0a0", "#ffd8d0"];
function scales(t, v, k, s, nx, ny, belly) {
  if (belly) return ["pale", clamp(k + (s % 6 < 1.2 ? -1 : 1), 0, 5)];
  var row = Math.floor((v + 1) * 5), q = (s / 5 + (row % 2) * 0.5) % 1; if (q < 0.25 && k > 0) k -= 1; else if (q > 0.55 && q < 0.8 && k > 1) k += 1;
  if (Math.abs(v - 0.1) < 0.22 && s % 19 < 3) return 0; // dark bars along the flank
  return k;
}
// x, y, a: the head; gape 0..1; tongue 0..1; look; back: upside down
function head(L, o) {
  var h = o.head, a = h[2], g = o.gape || 0, f = o.back ? -1 : 1;
  function part() { return turned(a, 0, 0, h[0], h[1]); }
  function Y(v) { return v * f; }
  var tg = L.tongue = part();
  if (o.tongue) { tg.tube([[16, Y(2 + g * 3), 1.2], [26, Y(3 + g * 3 + (o.loll ? 5 : 0)), 1.2], [34, Y(3 + (o.loll ? 17 : o.flick || 0)), 1]], "tongue"); var tx = 34, ty = 3 + (o.loll ? 17 : o.flick || 0); if (!o.loll) { tg.line([[tx, Y(ty)], [tx + 6, Y(ty - 4)]], "tongue", 3); tg.line([[tx, Y(ty)], [tx + 6, Y(ty + 3)]], "tongue", 3); } tg.ink(); }
  var jaw = L.jaw = part(); jaw.turn(a, 0, 0);
  jaw.limb([[-6, Y(4), 6], [8, Y(6 + g * 8), 4.6], [20, Y(6 + g * 15), 3]], "pale"); if (g > 0.3) jaw.limb([[-2, Y(4), 3], [14, Y(5 + g * 9), 2.4]], "tongue", 1); jaw.ink();
  var sk = L.head = part();
  sk.body(5, Y(-1), 20, 10.5, -0.05 * f, "snake", 0.24, function (u, v, k) { v *= f; if (v > 0.42 && g < 0.3) return ["pale", clamp(k + 2, 0, 4)]; if (v > 0.42) return 0; if (v > 0.3 && (u * 7 + 20) % 1 < 0.3) return 0; return Math.abs(u + 0.1) < 0.05 || Math.abs(u - 0.35) < 0.04 && v < 0 ? k - 1 : k; });
  sk.dot(20, Y(-3), "ink", 0); sk.ink();
  var ey = L.eye = part(); ey.eye(8, Y(-4), 4, "gold", o.look == null ? 0.4 : o.look, 0, 0, 1, "snake");
  var fl = L.flowers = part(); // a ring of marigolds behind the head
  [[-13, -10, 1], [-17, -3, 0.9], [-16, 5, 1], [-12, 11, 0.85]].forEach(function (q, i) { for (var j = 0; j < 5; j++) { var b = j * 1.257 + i; fl.body(q[0] + Math.cos(b) * 3.2 * q[2], Y(q[1]) + Math.sin(b) * 3.2 * q[2], 2.6 * q[2], 2.6 * q[2], 0, "gold", 0, function (u, v, k) { return k + 1; }); } fl.dot(q[0], Y(q[1]), "gold", 0); fl.dot(q[0] + 1, Y(q[1]), "gold", 0); });
  fl.ink();
}
function pose(o) {
  var L = {}, b = L.body = new Part(), pts, h = o.head;
  if (o.slide != null) { pts = []; for (var i = 0; i <= 12; i++) { var x = -118 + i * 17; pts.push([x, -9 + Math.sin(i * 1.05 - o.slide * 2 * PI) * 4 * (i < 11 ? 1 : 0.4), Math.min(10.5, 2 + i * 1.6, i > 10 ? 9 : 99)]); }
    b.tube(pts, "snake", function (t, v, k, s, nx, ny) { return scales(t, v, k, s, nx, ny, ny > 0.62); }); h = o.head = [92, -13 + Math.sin(12.5 - o.slide * 2 * PI) * 1.5, 0]; }
  else if (o.flat != null) { // on its back: all belly
    b.tube([[-118, -4, 2], [-88, -7, 5], [-62, -13 - o.flat, 8], [-34, -18 - o.flat * 2, 10], [-4, -11, 11], [30, -11, 11.5], [62, -11, 10.5], [84, -10, 8.5]], "pale", function (t, v, k, s, nx, ny) { if (ny > 0.66) return ["snake", 1]; return s % 9 < 1.3 ? k - 1 : k + (k < 4 ? 1 : 0); }); h = o.head = [97, -11, 0.05]; }
  else {
    var ex = h[0] - Math.cos(h[2]) * 12, ey = h[1] - Math.sin(h[2]) * 12;
    b.tube([[-120, -3, 1.6], [-84, -5, 4.5], [-40, -9, 8.5], [10, -10, 11], [46, -15, 12], [44, -33, 12], [8, -34, 12.5], [-36, -36, 12.5], [-54, -50, 12.5], [-30, -62, 12.5], [8 + o.lean[0] * 0.3, -66, 12]].concat(o.neck, [[ex, ey, 8.5]]), "snake",
      function (t, v, k, s, nx, ny) { return scales(t, v, k, s, nx, ny, t > 0.68 ? v > 1 - clamp((t - 0.68) * 5, 0, 0.55) : ny > 0.7 && t < 0.4); });
  }
  b.ink(); head(L, o); return L;
}
function rear(x, y, a, more) { var o = { lean: [x, y], neck: [[36 + x * 0.35, -78, 11], [40 + x * 0.1, -98 + y * 0.3, 10.5], [24 + x * 0.3, -116 + y * 0.6, 10]], head: [44 + x, -132 + y, a] }; for (var k in more) o[k] = more[k]; return o; }
var f = seq(6, function (t, i) { return rear(wave(t) * 5, Math.cos(t * 2 * PI) * 1.5, 0.05 + wave(t) * 0.05, i === 1 || i === 2 ? { tongue: 1, flick: i === 1 ? -2 : 3 } : {}); })
  .concat([rear(-14, 4, 0.12), { lean: [-30, 0], neck: [[34, -76, 11], [30, -92, 10.5], [-6, -104, 10]], head: [10, -116, 0.25], gape: 0.25 }])
  .concat([{ lean: [30, 0], neck: [[44, -72, 11], [72, -76, 9.5]], head: [112, -66, 0.18], gape: 1 }, { lean: [40, 0], neck: [[46, -66, 11], [84, -62, 9]], head: [142, -46, 0.2], gape: 1 }, { lean: [30, 0], neck: [[44, -72, 11], [66, -80, 10]], head: [98, -74, 0.2], gape: 0.2 }])
  .concat(seq(4, function (t, i) { return { flat: wave(t) * 0.8, back: true, gape: 0.9, tongue: 1, loll: true, look: i === 2 ? -0.6 : 0.5 }; }))
  .concat(seq(6, function (t) { return { slide: t }; }));
draw(f, pose);

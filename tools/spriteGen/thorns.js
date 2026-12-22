// Emberthorn: a dark bramble with pale hooks. A piece is one cell (32 px) of ground wide and leans over into the next; the
// origin is the middle of the ground it grows from, and its roots go on into the wood, which is drawn over them. It grows
// up from a floor, down from a ceiling or, for a wall, to the right of one. n: how many cells tall; it hurts as far out as
// Thorns.box in libs/thorns.lua says (18, 50, 82 px), so the hooks reach that far and little further
R.cane = ["#1a0e16", "#3a1c22", "#5e3028", "#844a34", "#b07048", "#e0a870"];
R.ember = ["#3a1020", "#6a1a28", "#a42c30", "#d85038", "#f88850", "#ffc880"]; // the red it never let go of
R.hook = ["#4a3438", "#a88c74", "#e4d2ac", "#f8ecc8", "#fffae8", "#ffffff"];
function pose(f) {
  var L = {}, A = { floor: 0, ceiling: PI, wall: PI / 2 }[f.dir], reach = 18 + (f.n - 1) * 32, v = f.v;
  function part() { return new Part().turn(A, 0, 0); }
  function hook(p, x, y, a, len) { // curved, broad at its foot
    var b = a + (hash(x, y) > 0.5 ? 0.5 : -0.5), m = [x + Math.cos(a) * len * 0.55, y + Math.sin(a) * len * 0.55];
    p.limb([[x, y, 1.7], [m[0], m[1], 1.1], [m[0] + Math.cos(b) * len * 0.5, m[1] + Math.sin(b) * len * 0.5, 0.4]], "hook", 0);
    var e = p.at(x, y); p.set(e[0], e[1], "ember", 3); p.set(e[0] + 1, e[1], "ember", 2);
  }
  function cane(p, h, x0, x1, high, r, dim, s) { // an arch from x0 to x1, both feet in the wood
    var q = [], n = 16, i;
    for (i = 0; i <= n; i++) { var t = i / n; q.push([x0 + (x1 - x0) * t + Math.sin(t * 9 + s) * 1.5, 13 - (high + 13) * Math.pow(Math.sin(PI * t), 0.75) + Math.sin(t * 13 + s) * 1.2, r * (0.75 + 0.35 * Math.abs(t - 0.5) * 2)]); }
    p.limb(q, "cane", dim);
    for (i = 2; i < n - 1; i++) if ((i + s) % 3 === 0) {
      var a = Math.atan2(q[i + 1][1] - q[i - 1][1], q[i + 1][0] - q[i - 1][0]) - PI / 2, up = -Math.sin(a), k = clamp(reach + 2 + q[i][1], 4, 9 + f.n * 1.5);
      if (up > -0.2) hook(h, q[i][0], q[i][1] - r * 0.4, a, k * (0.7 + 0.3 * up));
    }
  }
  var far = L.far = part(), c = L.cane = part(), h = L.hook = part(), hf = part();
  for (var k = 0; k < f.n; k++) { var up = 6 + k * 28;
    cane(far, hf, -27 + v * 5 + k * 9, 13 + v * 2 - k * 4, up + 5, 1.8, 1, v + k);
    cane(c, h, -12 - v * 3 + k * 5, 27 - v * 3 - k * 9, up + (v === 1 ? 4 : 0), 2.3, 0, v + k * 3 + 1);
  }
  if (f.n > 1) [-8, 9].forEach(function (x, i) { // the tall ones send canes straight up, winding
    var top = reach - 9 - hash(i, v + f.n) * 11, q = [], j;
    for (j = 0; j <= 14; j++) q.push([x + Math.sin(j * 0.5 + i * 3 + v * 2) * 6, 12 - (top + 12) * j / 14, 2.3 - j * 0.09]);
    var p = i ? c : far; p.limb(q, "cane", i ? 0 : 1);
    for (j = 4; j < 14; j += 2) hook(i ? h : hf, q[j][0], q[j][1], j % 4 ? -0.45 : PI + 0.45, 8);
    hook(i ? h : hf, q[14][0], q[14][1], -PI / 2, 11);
  });
  far.ink(); hf.ink(); far.stamp(hf); c.ink(); h.ink();
  return L;
}
var frames = [];
["floor", "ceiling", "wall"].forEach(function (d) { for (var n = 1; n < 4; n++) for (var v = 0; v < 3; v++) frames.push({ dir: d, n: n, v: v }); });
draw(frames, pose);

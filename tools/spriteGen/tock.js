// Tock, the Doorkeeper: an old click beetle in bark plates. Faces right, his feet on the ground at the origin; on his
// back his head is on the left. The sheet has a row for each number of plates left, 0 to 3.
// The days he waited are scratched into his wing cases, and glow: each plate that comes off shows more of them. The lamp on his
// neck is a real one: some click beetles have it.
R.shell = ["#24121e", "#452428", "#74402e", "#a2683c", "#d09a58", "#f4d490"];
R.neck = ["#2a141e", "#562c2a", "#8c5030", "#bc7e42", "#e4b064", "#fce4a8"];
R.bark = ["#221c2a", "#43383c", "#6c5e50", "#988868", "#c2b48a", "#e8dfb4"];
R.moss = ["#173438", "#2a5a48", "#468456", "#74b064", "#b4dc84", "#ecfab8"];
R.leg = ["#1c101a", "#382026", "#5e3a2e", "#8c5e40", "#bc8a5a", "#e8c48c"];
R.belly = ["#2c1626", "#4e2e34", "#785048", "#a47a60", "#d0a880", "#f0d4ac"];
R.rope = ["#4a342c", "#7c6040", "#b09258", "#dcc484", "#f6e8b4", "#ffffff"];
R.pod = ["#5a1c24", "#a4461e", "#e48428", "#ffbc48", "#ffe68c", "#fffbd8"];
R.wing = ["#4a2420", "#84492e", "#b87840", "#e0ac5c", "#f8d88c", "#fff4cc"]; // lamplight through old membrane
R.gone = ["#4a2c2040", "#a8683c48", "#d89c5458", "#f4cc7c70", "#ffe8a888", "#fff8d8a0"]; // where a wing has just been
R.smear = ["#74402e60", "#a2683c90", "#d09a58b0", "#f4d490d0", "#fce4a8e8", "#ffffff"];
R.eye = ["#2a1c30", "#8a4a2c", "#c88a48", "#f0c870", "#fff2c0", "#ffffff"]; // lamplight behind a cloud
R.tally = ["#8a3a24", "#d8782c", "#ffb040", "#ffd868", "#fff0b0", "#fffbe0"];
R.cap = ["#3a1a24", "#7a3428", "#b85c34", "#e08e4c", "#f6c680", "#fff0c8"];
R.gill = ["#5a4038", "#9a7a5c", "#ccae84", "#eed8ac", "#fff4d4", "#ffffff"];

// He is one drawing, not pieces laid on each other: every part is drawn through the same curve (SPINE), so that when his head sinks his
// neck, shield and wing cases give with it, and no edge slides over another. yaw: 1 from the side .. 0 from in front, as he turns round
var SPINE = null, YAW = 1;
function curved(x) {
  if (!SPINE) return 0;
  var q = SPINE.at, i = 0; while (i < q.length - 2 && x > q[i + 1][0]) i++;
  function g(j) { j = clamp(j, 0, q.length - 1); return q[j]; }
  var a = g(i - 1), b = g(i), c = g(i + 1), d = g(i + 2), w = c[0] - b[0], t = clamp((x - b[0]) / w, 0, 1), m = i ? (c[1] - a[1]) / (c[0] - a[0]) * w : 0, n = i < q.length - 2 ? (d[1] - b[1]) / (d[0] - b[0]) * w : 0;
  return (2 * t * t * t - 3 * t * t + 1) * b[1] + (t * t * t - 2 * t * t + t) * m + (3 * t * t - 2 * t * t * t) * c[1] + (t * t * t - t * t) * n + SPINE.wave * Math.sin(x / 26 + SPINE.phase) - SPINE.breath * Math.exp(-(x + 25) * (x + 25) / 1500);
}
(function (P) {
  var at = P.at, body = P.body;
  P.at = function (x, y) { return this.spine ? at.call(this, x * YAW + (this.z || 0) * Math.sqrt(1 - YAW * YAW), y + curved(x)) : at.call(this, x, y); };
  P.body = function (cx, cy, rx, ry, rot, ramp, egg, mark) {
    if (!this.spine) return body.call(this, cx, cy, rx, ry, rot, ramp, egg, mark);
    var o = this.at(cx, cy), a = this.a || 0, ca = Math.cos(a), sa = Math.sin(a), side = Math.sqrt(1 - YAW * YAW), RX = Math.sqrt(rx * rx * YAW * YAW + ry * ry * side * side * 0.8), z = (rot || 0) * YAW, c = Math.cos(z), s = Math.sin(z), here = curved(cx), m = Math.ceil(Math.max(RX, ry)) + 14;
    for (var y = Math.floor(o[1] - m); y <= o[1] + m; y++) for (var x = Math.floor(o[0] - m); x <= o[0] + m; x++) {
      var X = (x - o[0]) * ca + (y - o[1]) * sa, Y = -(x - o[0]) * sa + (y - o[1]) * ca; // in his own frame, from its middle
      if (Math.abs(X) > m) continue;
      Y -= curved(cx + X / Math.max(YAW, RX / rx)) - here;
      var u = (X * c + Y * s) / RX, v = (-X * s + Y * c) / (ry * (1 - (egg || 0) * u)); if (u * u + v * v > 1) continue;
      var lx = u * c - v * s, ly = u * s + v * c, nx = lx * ca - ly * sa, ny = lx * sa + ly * ca, k = light(nx, ny);
      if (mark) k = mark(u, v, k, nx, ny);
      if (k === null) continue;
      if (typeof k === "number") this.set(x, y, ramp, k); else this.set(x, y, k[0], k[1]);
    }
  };
})(Part.prototype);

// cy: how high he rides; rot; back: on his back; claw: 0..1, a front foot raised; arch: -1..1, his snap; bow and droop: his
// head and his feelers sinking; run: 0..1 through a stride; kick: 0..1, flailing on his back; tuck: legs folded in the
// air; shut: his eye closed; sway: 0..1, the keys; open: 0..1, his wing cases up; wing: how his wings stand (radians, see kit.js),
// was: where they just were, for the smear; sweep: 0..1, the arc his head (or down: his claw) has just gone through
function pose(o) {
  var kept = KEPT[HERE]; if (kept) return whole(kept);
  var L = {}, gone, back = o.back, R0 = back ? PI : o.rot || 0, cy = o.cy || -34, arch = o.arch || 0, i;
  var a0 = arch, b0 = o.bow || 0, step = o.stride || 0, SW = wave(o.sway || 0);
  YAW = o.yaw == null ? 1 : o.yaw;
  SPINE = { at: [[-75, a0 * 4 - b0 * 0.12], [-22, a0 - b0 * 0.05], [18, b0 * 0.08 - a0 * 2.5], [42, b0 * 0.42 - a0 * 8.5], [62, b0 * 0.92 - a0 * 16], [92, b0 * 1.15 - a0 * 20]], wave: 3 * step, phase: -(o.run || 0) * 4 * PI, breath: (o.breath || 0) + 1.3 * SW * (1 - step) };
  function part(z) { var p = new Part().turn(R0, 0, cy); p.spine = true; p.z = z || 0; return p; }
  function T(p, x, y) { return p.at(x, cy + y); }
  function leg(p, hx, kx, ky, fx, n, dim, big) {
    var h = T(p, hx, 8), k, f, up = back || o.tuck, r = big || 1;
    if (o.tuck) { k = T(p, hx + (hx > 0 ? 9 : -9), 20); f = T(p, hx - 4 + (hx > 0 ? 2 : 0), 19); }
    else if (back) { var j = o.kick == null ? 0 : wave(o.kick + n * 0.37); k = T(p, kx + 4 + j * 4, 25); f = T(p, kx + 12 + j * 11 - (o.shut ? 10 : 0), 38 - Math.abs(j) * 4 - (o.shut ? 6 : 0)); }
    else { var g = o.run == null ? [0, 0] : gait(o.run + n * 0.5 + (kx > 20 ? 0.08 : kx < -20 ? -0.08 : 0), 15, 10); g = [g[0] * step, g[1] * step]; f = [(fx + g[0]) * YAW + p.z * Math.sqrt(1 - YAW * YAW), g[1]]; k = T(p, kx, ky); k = [k[0] + g[0] * 0.45, k[1] + g[1] * 0.5]; }
    var vx = f[0] - k[0], vy = f[1] - k[1], l = Math.sqrt(vx * vx + vy * vy) || 1, sx = -vy / l, sy = vx / l, q, mid = [(h[0] + k[0]) / 2, (h[1] + k[1]) / 2];
    for (q = 1; q < 5; q++) { var z = q / 5, side = q % 2 ? 1 : -1, x = k[0] + vx * z, y = k[1] + vy * z; p.limb([[x, y, 1.3], [x + sx * side * 5 + vx / l * 3, y + sy * side * 5 + vy / l * 3, 0.5]], "leg", dim - 1, true); } // spines
    p.limb([[h[0], h[1], 3.6 * r], [mid[0], mid[1], 5 * r], [k[0], k[1], 2.9 * r]], "leg", dim, true);
    p.limb([[k[0], k[1], 2.5 * r], [k[0] + vx * 0.35, k[1] + vy * 0.35, 2.9 * r], [f[0], f[1] - (up ? 0 : 1.5), 1.6]], "leg", dim, true);
    p.limb([[k[0], k[1], 2.4], [k[0], k[1], 2.4]], "neck", dim, true); // the joint shines
    if (!up) { p.limb([[f[0], f[1] - 0.6, 1.5], [f[0] + 7, f[1] - 0.6, 1]], "leg", dim - 1, true); p.limb([[f[0] + 7, f[1] - 1, 0.8], [f[0] + 10, f[1] - 3, 0.5]], "leg", dim - 2, true); }
  }
  gone = part(); // what is no part of him: the air his wings and his blows went through
  var far = L.legsFar = part(-17); leg(far, -34, -42, 0, -50, 0, 1); leg(far, -4, -2, -2, 4, 1, 1); 
  var claw = o.claw || 0;
  if (claw) { // the far front leg, so that his face stays clear
    var h = T(far, 42, 8), kn = T(far, 78, 10 - 16 * claw), f = T(far, 90, 2 - 46 * claw);
    far.limb([[h[0], h[1], 4.8], [kn[0], kn[1], 3.4]], "leg", 0, true); far.limb([[kn[0], kn[1], 3.2], [f[0], f[1], 2.2]], "leg", 0, true);
    [-2.3, -1.6, -0.9].forEach(function (a) { far.limb([[f[0], f[1], 2], [f[0] + Math.cos(a) * 9, f[1] + Math.sin(a) * 9, 0.9]], "leg", -1, true); });
  } else leg(far, 38, 50, 2, 56, 0, 1);
  far.ink();
  var belly = L.belly = part();
  var open = o.open || 0, jx = 21, jy = cy - 13; // the joint of the wing cases
  function hinged(lift) { // in his frame first, then with him
    var p = new Part(), own = part(); p.spine = true; p.a = R0 + lift; var j = own.at(jx, jy), c = Math.cos(p.a), s = Math.sin(p.a), dy = curved(jx);
    p.px = p.py = 0; p.dx = j[0] - (jx * c - (jy + dy) * s); p.dy = j[1] - (jx * s + (jy + dy) * c); return p; }
  if (open) belly.body(-24, cy + 1, 47, 15, 0, "belly", 0, function (u, v, k) { return (u * 47 + 90) % 11 < 2 ? 0 : Math.max(0, k - 1); });
  belly.body(-22, cy + 6, 45, 13.5, 0, "belly", 0, function (u, v, k) { return (u * 45 + 90) % 9 < 1.5 ? Math.max(0, k - 2) : k; }); belly.ink();
  // the wing cases: long, tapering to the tail, grooved from end to end
  var shell = L.shell = open ? hinged(open * 0.72) : part();
  function wingCase(u, v, k) {
    if (v > 0.44) return null;
    if (v > 0.35) return back ? 1 : 3;
    if (v > 0.29) return 0;
    var lat = Math.asin(clamp(v / Math.sqrt(Math.max(0.02, 1 - u * u * 0.95)), -1, 1)) / PI * 2, g = (-lat * 5.6 + 5.1) % 1;
    if (Math.abs(u) < 0.95 && g < 0.2) return k - 1;
    return g > 0.75 && k >= 2 && k < 4 && hash(Math.floor(u * 9), Math.floor(lat * 5.6)) > 0.45 ? k + 1 : k; // worn light along the ridges
  }
  shell.body(-24, cy - 2, 51, open ? 17 : 21.5, 0, "shell", -0.05, wingCase);
  shell.limb([[-74, cy + 5, 1], [-40, cy + 7.5, 1.2], [18, cy + 5, 1]], "neck", -1); // a worn rim
  shell.ink(); shell.keep = true;
  for (i = 0; i < 6; i++) { // four strokes and one across, over and over
    var gx = -63 + i * 14.5, gy = cy - 9.5 - 3.5 * Math.sin((i + 0.6) / 6.4 * PI), d, c0 = o.shut ? 1 : 2;
    for (d = 0; d < 4; d++) { var j = hash(i, d) * 2 - 1; shell.line([[gx + d * 2.6, gy - 4 + j], [gx + d * 2.6 - 0.8, gy + 5 + j]], "tally", c0 + (d + i) % 2); }
    shell.line([[gx - 2, gy + 3], [gx + 9, gy - 2.5]], "tally", c0 + 1);
  }
  if (open) {
    var other = L.shellFar = hinged(open * 1.12);
    other.body(-22, cy - 3, 48, 15, 0, "shell", -0.05, function (u, v, k) { k = wingCase(u, v, k); return k === null ? k : Math.max(0, k - 1); }); other.ink();
    if (o.wing) [["wingFar", 7, -0.28, 1], ["wingNear", 0, 0, 0]].forEach(function (w) { // a wing, over the way it has just come
      var q = L[w[0]] = part(); q.keep = true;
      if (o.was) for (var g = 0; g < 4; g++) gone.wing(jx + w[1], jy + 3, o.was + (o.wing - o.was) * g / 4 + w[2], 84 + g, 9, "gone", 2 + w[3] - (g > 2 ? 1 : 0));
      q.wing(jx + w[1], jy + 3, o.wing + w[2], 90, 13, "wing", w[3]);
    });
  }
  // the neck shield, with the spine behind it that click beetles snap with
  var neck = L.neck = part();
  neck.limb([[20, cy + 9, 4.4], [5, cy + 13, 1.2]], "neck", 0);
  neck.body(38, cy, 23.5, 20.5, arch * 0.1, "neck", 0.04, function (u, v, k) {
    if (v > 0.66) return null;
    if (v > 0.55) return 0;
    if (Math.abs(u + 0.86 - v * v * 0.3) < 0.05) return k - 1;
    return hash(Math.floor(u * 11), Math.floor(v * 10)) > 0.86 && k > 0 ? k - 1 : k; // old scars
  });
  neck.limb([[24, cy + 11, 1.2], [38, cy + 12, 1.4], [55, cy + 8, 1]], "neck", -1);
  if (!back) neck.body(41, cy - 15, 7, 1.5, 0.12, "neck", 0, function () { return 4; });
  neck.ink();
  var collar = part(); collar.body(54, cy + 2, 10, 13.5, 0.1, "belly", 0, function (u, v, k) { return ((u * 10 + v * v * 3 + 40) % 4 < 1.3) ? 0 : Math.max(0, k - 1); }); collar.ink(); lay(collar, neck, 1); neck = L.neck = collar; neck.keep = true;
  neck.body(45, cy - 4, 6.6, 5.6, 0.2, "neck", 0, function () { return 0; });
  neck.body(45, cy - 4, 5.4, 4.4, 0.2, "tally", 0, function (u, v) { return clamp(Math.round((o.shut ? 2 : 4.6) - (u * u + v * v) * 2.6), 0, 5); });
  var hx = 61, hy = cy + 4, feel = L.feelers = part(), dr = o.droop || 0; // combed feelers
  [[12, -20, 32, -20, 1], [16, -14, 38, -8, 0]].forEach(function (a) {
    var d = a[4], lag = wave((o.sway || 0) - 0.2 - d * 0.12) * (step ? 3 : 1.6), q = curve([[hx + 4, hy - 8, 2.1], [hx + a[0], hy + a[1] + dr * 0.15, 1.7], [hx + (a[0] + a[2]) / 2 + 2, hy + (a[1] + a[3]) / 2 - 2 + dr * 0.55 + lag * 0.4, 1.4], [hx + a[2], hy + a[3] + dr + lag, 0.8]]), i;
    for (i = Math.floor(q.length * 0.36); i < q.length; i += 4) feel.limb([[q[i][0], q[i][1], 1], [q[i][0] - 0.6 - lag * 0.3, q[i][1] + 8 - 4 * i / q.length, 0.5]], "leg", d - 1);
    feel.limb(q.filter(function (x, i) { return i % 4 === 0 || i === q.length - 1; }), "leg", d);
  }); feel.ink(true);
  var head = L.head = part();
  [[-1, 0], [-0.5, 1]].forEach(function (m) { var n = m[1] * 5, gape = (o.jaws || 0) * (m[1] ? 5 : -4); // jaws that meet in front, notched
    head.limb([[hx + 5 - n, hy + 6 + n * 0.4, 4], [hx + 15 - n, hy + 8 + n * 0.5, 3.4], [hx + 22 - n, hy + 5 + n * 0.8 + gape * 0.7, 2], [hx + 23 - n, hy + 1 + n * 0.9 + gape, 0.7]], "leg", m[0]); head.limb([[hx + 16 - n, hy + 5 + n * 0.5, 1.4], [hx + 15 - n, hy + 2 + n * 0.5, 0.6]], "gill", 1); });
  head.body(hx, hy, 13, 11.5, 0.15, "neck", 0.05, function (u, v, k) { return Math.abs(u + 0.5) < 0.06 || Math.abs(v - 0.42 + u * 0.2) < 0.06 && u > -0.4 ? Math.max(0, k - 2) : hash(Math.floor(u * 7), Math.floor(v * 6) + 5) > 0.86 ? Math.max(0, k - 1) : k; });
  head.ink();
  var eye = L.eye = part(10), ex = hx + 3.5, ey = hy - 2; eye.keep = true; // clouded with age, under a mossy brow
  eye.body(ex, ey, 7, 6.6, 0, "neck", 0, function (u, v) { return 0; });
  if (o.shut) eye.body(ex, ey, 6, 5.6, 0, "neck", 0, function (u, v, k) { return Math.abs(v - 0.35 + u * u * 0.3) < 0.13 ? 0 : v < 0.3 ? 2 : 1; });
  else { eye.body(ex, ey, 6, 5.6, 0, "eye", 0, function (u, v) { // many small panes, a warm light low in it, a cloud over the top
      if (o.half && v < 0.05 - u * 0.25) return ["neck", v > -0.2 - u * 0.25 ? 0 : 2];
      var far = Math.sqrt((u - 0.25) * (u - 0.25) + (v - 0.2) * (v - 0.2)); return clamp(Math.round(4.6 - far * 3.1 - ((Math.floor(u * 5.2 + 20) + Math.floor(v * 4.8 + 20)) % 2) * 0.7), 1, 5); });
    if (!o.half) { eye.dot(ex - 2, ey - 3, "eye", 5); eye.dot(ex - 1, ey - 3, "eye", 5); } }
  for (i = 0; i < 13; i++) { var bx = hx - 7 + i * 1.1, by = hy - 10 + i * i / 40, long = Math.round(1 + hash(i, 4) * 3); eye.line([[bx, by - 2], [bx + 0.6, by + long - 1]], "moss", 2 + (i % 3 === 0 ? 1 : 0)); eye.dot(bx, by - 2, "moss", 4); }
  // his beard, that hangs down whichever way he holds his head
  if (!back) for (i = 0; i < 7; i++) { var b0 = eye.at(hx - 6 + i * 1.7, hy + 10 - Math.abs(i - 3) * 0.3), hang = Math.min(4 + 12 * Math.pow(Math.sin((i + 0.6) / 7 * PI), 2) + 5 * hash(i, 9), -1 - b0[1]), blow = step ? -5 * step + 1.5 * wave((o.run || 0) * 2 + i * 0.1) : o.tuck ? -7 : wave((o.sway || 0) + i * 0.05);
    if (hang > 1) eye.limb([[b0[0], b0[1], 1.6], [b0[0] + blow * 0.4, b0[1] + hang * 0.6, 1.1], [b0[0] + blow, b0[1] + hang, 0.4]], "moss", i % 2 ? 1 : 0, true); }
  // bark tied over the shell, moss on its weather side
  [[-50, -9, 23, 14, -0.34], [-20, -18, 24, 13, -0.05], [12, -15, 21, 14, 0.2]].forEach(function (p, n) {
    var q = L["plate" + (n + 1)] = open ? hinged(open * 0.72) : part();
    function top(t) { return [p[0] + p[2] * t * Math.cos(p[4]) + p[3] * 0.9 * Math.sqrt(1 - t * t) * Math.sin(p[4]), cy + p[1] + p[2] * t * Math.sin(p[4]) - p[3] * 0.9 * Math.sqrt(1 - t * t) * Math.cos(p[4])]; } // on its upper edge
    [-0.78, -0.35, 0.2, 0.62].forEach(function (t, m) { var e = top(t), far = 4 + 5 * hash(m, n); q.limb([[e[0] + 4, e[1] + 4, 4], [e[0] - far, e[1] - far * 0.35, 0.9]], "bark", m % 2); }); // splinters
    q.body(p[0], cy + p[1], p[2], p[3], p[4], "bark", 0, function (u, v, k, nx, ny) {
      if (v > 0.5 + Math.sin(u * 14 + n) * 0.09 + (hash(Math.floor(u * 8), n) > 0.6 ? 0.16 : 0)) return null;
      var knot = Math.sqrt((u + 0.1) * (u + 0.1) * 5 + (v + 0.05) * (v + 0.05) * 3), c = (v * p[3] + Math.sin(u * 6 + n * 2) * 2.4 + 60 + 6 * Math.exp(-knot * 2.2)) % 5.4, clump = hash(Math.floor(u * p[2] / 2), Math.floor(v * p[3] / 2));
      if (!back && ny < -0.45 - 0.35 * hash(Math.floor(u * p[2] / 3), n + 3)) return ["moss", k - (clump > 0.62 ? 1 : 0) + (clump < 0.12 ? 1 : 0)];
      if (Math.abs((u * p[2] + 90 + 2 * Math.sin(v * 7)) % 12) < 1 && c > 1.2) return Math.max(0, k - 2); // cracked across
      return c < 1.2 ? Math.max(0, k - 2) : c < 2.4 && k < 4 ? k + 1 : k;
    });
    if (n === 0) [[-0.62, 9, 3], [-0.25, 12, 3.6], [0.05, 8, 2.8]].forEach(function (g, m) { // shelf fungus
      var e = top(g[0]), y = e[1] + 4 - m; q.body(e[0], y + 1.2, g[1] * 0.85, 2.4, p[4] * 0.4, "gill", 0, function (u, v, k) { return v < 0 ? null : 1 + Math.round(u * 9 + 40) % 2; }); q.body(e[0], y, g[1], g[2] + 1, p[4] * 0.4, "cap", 0, function (u, v, k) { return v > 0.25 ? null : v > 0 ? ["gill", 3] : u * u > 0.5 ? k + 1 : k; }); });
    if (n === 1) [[-0.3, -2.2, 17], [-0.27, -1.75, 21], [-0.22, -1.25, 16]].forEach(function (g, m) { // a fern, that took root on him
      var e = top(g[0]), w = g[1] + 0.06 * wave((o.sway || 0) + m * 0.2) + (o.tuck ? -0.35 : -0.35 * step + 0.1 * step * wave((o.run || 0) * 2)), x = e[0], y = e[1] + 2, z; for (z = 0; z < g[2]; z++) { var turn = w + (m - 1) * 0.02 * z - 0.012 * z * (w < -PI / 2 ? 1 : -1); x += Math.cos(turn); y += Math.sin(turn); q.dot(x, y, "moss", 2); if (z > 3 && z % 3 === 0) { var fr = (g[2] - z) * 0.3 + 1.2; q.line([[x, y], [x + Math.cos(turn + 1.1) * fr, y + Math.sin(turn + 1.1) * fr]], "moss", 3); q.line([[x, y], [x + Math.cos(turn - 1.1) * fr, y + Math.sin(turn - 1.1) * fr]], "moss", 4 - m % 2); } } });
    if (n === 2) [[-0.05, 9, 5], [0.2, 13, 6.5], [0.42, 7, 4]].forEach(function (g) { // toadstools
      var e = top(g[0]), y = e[1] - g[1]; q.limb([[e[0], e[1] + 2, 1.5], [e[0] + 1, y, 1.2]], "gill", 0); q.body(e[0] + 1, y, g[2], g[2] * 0.8, 0.1, "cap", 0, function (u, v, k) { return v > 0.3 ? null : v > 0.12 ? ["gill", 2] : hash(Math.floor(u * 3), Math.floor(v * 3) + n) > 0.72 ? ["gill", 4] : k; }); });
    if (back) q.cut(1); // what grows on him is pressed flat under him
    q.ink();
    [-0.55, 0.55].forEach(function (s) { var x = p[0] + p[2] * s, y = cy + p[1] - p[3] * 0.62; // reed, twice round and knotted
      [0, 3].forEach(function (g) { q.limb([[x + g, y, 1.1], [x + g + 1.5, y + 9, 1.2], [x + g - 1, cy + p[1] + 15, 1.1]], "rope", g ? 1 : 0); });
      q.limb([[x - 1, y + 9, 1.8], [x + 5, y + 9.5, 1.8]], "rope", -1); q.limb([[x + 1, y + 11, 0.9], [x - 3, y + 16, 0.6]], "rope", 0); });
  });
  var near = L.legsNear = part(17);
  leg(near, -28, -36, 0, -42, 1, 0); leg(near, 4, 8, 0, 14, 0, 0);
  leg(near, 35, 44, 1, 50, 1, 0);
  near.ink();
  if (!back && !o.tuck) { // the ring of seed-pod keys, swinging
    var keys = L.keys = new Part(), k0 = T(part(), 22, 16), s = wave(o.sway || 0) * (1.2 + 2.8 * step);
    [-9, 0, 9].forEach(function (d, n) { d *= Math.max(0.4, YAW);
      var x = k0[0] + d + s * (1 + n * 0.15), y = Math.min(k0[1] + 13 + (n % 2) * 2, -10), pod = new Part();
      pod.limb([[x, y + 5, 0.9], [x, y + 9, 0.9]], "rope", 1); pod.line([[x, y + 7], [x + 3, y + 7]], "rope", 3); pod.line([[x, y + 9], [x + 2, y + 9]], "rope", 2); // a key's teeth
      pod.body(x, y, 4.2, 5.6, -s * 0.05, "pod", 0, function (u, v, k) { return Math.abs(Math.abs(u) - 0.45) < 0.13 ? 1 : clamp(Math.round(4.4 - (u * u * 2 + (v - 0.2) * (v - 0.2) * 1.6)), 1, 5); });
      pod.ink(); keys.line([[k0[0] + d * 0.4, k0[1] + 4], [x, y - 5]], "rope", 2); lay(keys, pod, 2);
    });
    for (i = 0; i < 26; i++) { var a = i / 26 * 2 * PI; keys.set(k0[0] + Math.cos(a) * 5, k0[1] + Math.sin(a) * 5, "rope", Math.sin(a) < 0 ? 4 : 2); keys.set(k0[0] + Math.cos(a) * 4.2, k0[1] + Math.sin(a) * 4.2, "rope", 2); }
  }
  var under = ["legsFar", "wingFar", "shellFar", "belly", "wingNear", "shell"], face = ["neck", "feelers", "head", "eye"], over = ["legsNear", "keys"];
  if (YAW < 0.3) { var twin = new Part(); twin.stamp(eye); twin.mirror(); eye.stamp(twin); }
  if (YAW < 0.75) over = ["neck", "legsNear", "feelers", "head", "eye", "keys"]; else under = under.concat(face); // his face is in front now
  if (o.sweep) { // drawn motion: a crescent that thins out toward where it began
    var fx = gone, down = o.down, mx = down ? 40 : 34, my = down ? -8 : cy + 4, far1 = down ? 58 : 66;
    for (i = 0; i <= 90; i++) {
      var t1 = i / 90, a1 = down ? -1.5 + 1.55 * t1 : 0.75 - 1.75 * t1, thick = 13 * o.sweep * Math.sin(PI * Math.pow(t1, 1.6));
      for (var r1 = -thick; r1 <= thick * 0.5; r1 += 0.5) if (hash(Math.round(r1 / 2), 7) > 0.55 - t1) fx.set(mx + Math.cos(a1) * (far1 + r1), my + Math.sin(a1) * (far1 + r1), "smear", 1 + t1 * 3 + (r1 > 0 ? 1 : 0));
    }
  }
  function put(names) { var m = new Part(); names.forEach(function (n) { if (L[n]) lay(m, L[n], 1); }); return m; }
  return whole(KEPT[HERE] = { under: put(under), plates: [L.plate1, L.plate2, L.plate3], over: put(over), gone: gone });
}
// all of him on one canvas, with the plates he has left, and one line round it
var KEPT = [];
function whole(k) {
  var M = new Part(), i; lay(M, k.under, 0);
  for (i = 0; i < KIND; i++) lay(M, k.plates[i], 1);
  lay(M, k.over, 1); M.keep = true; M.ink();
  M.out.forEach(function (d) { k.gone.r[d[0]] = undefined; });
  for (i = k.gone.y0 * W; i < (k.gone.y1 + 1) * W; i++) if (k.gone.r[i] && !M.r[i]) { M.r[i] = k.gone.r[i]; M.s[i] = k.gone.s[i]; }
  M.y0 = Math.min(M.y0, k.gone.y0); M.y1 = Math.max(M.y1, k.gone.y1);
  return { tock: M };
}
// the keys, in the order libs/tock.lua counts in; tools/spriteGen/build.py has the same tags, and how many pictures they become
DEF = { cy: -34, yaw: 1 }; SNAP = { wing: 1, was: 1, claw: 0 };
var frames = [], i, BEAT = [1.75, 2.15, 2.75, 3.4, 3.05, 2.3];
function add(n, f) { for (i = 0; i < n; i++) frames.push(f(i / n, i / Math.max(1, n - 1), i)); } // u: through a loop, k: from first to last
add(8, function (u) { return { droop: 3 - 2 * Math.cos(u * 2 * PI), cy: -33 - Math.round(1.2 * Math.cos(u * 2 * PI)), bow: 0.8 - 0.8 * Math.cos(u * 2 * PI), sway: u, half: u === 0.75, shut: u === 0.875 }; }); // stand
add(2, function (u, k) { return { droop: 10 + k, bow: 6 + k * 1.5, cy: -32 + k, shut: true }; }); // sleep
add(4, function (u, k, n) { return { claw: [0.35, 0.75, 1, 0.86][n], droop: [2, -1, -4, -2][n], arch: 0.15 * n, sway: u }; }); // claw
add(3, function (u, k) { return { bow: 3 + 3 * k, droop: 3 - 4 * k, cy: -33 + 2 * k, arch: -0.15 - 0.4 * k, half: true, sway: 0.5 + k * 0.2, rot: 0.07 * k, jaws: k }; }); // brace
add(8, function (u, k, n) { return { run: u, stride: 1, rot: 0.04, bow: 6 + 2.4 * wave(n / 4 + 0.2), droop: 7 - 3 * wave(n / 4), cy: -32 + 2 * wave(n / 4), arch: 0.2 * wave(n / 4 + 0.1), sway: u, half: true, jaws: 0.4 }; }); // run
add(4, function (u) { return { bow: 9 + wave(u), droop: 12 + 2 * wave(u), cy: -31, rot: 0.05 * wave(u), sway: u, shut: true }; }); // dazed
add(4, function (u) { return { back: true, cy: -22, kick: u, droop: 2 * wave(u) }; }); // back
add(2, function (u, k) { return { back: true, cy: -23.5 - 1.5 * k, arch: 0.5 + 0.6 * k }; }); // bent
add(6, function (u, k, n) { return { tuck: true, open: 0.94 + 0.06 * wave(u), wing: BEAT[n], was: BEAT[(n + 5) % 6], arch: 0.12 + 0.1 * wave(u), droop: 4 + 4 * wave(u + 0.2), cy: -34 }; }); // fly
add(2, function (u, k) { return { tuck: true, open: 0.35 + 0.35 * k, wing: 3.0 - 0.3 * k, arch: 0.25, droop: 6, cy: -34 }; }); // unfold
add(3, function (u, k) { return { tuck: true, open: 0.42 + 0.08 * k, wing: 2.95 - 0.08 * k, was: 2.7, arch: -0.1 - 0.3 * k, bow: 1 + 4 * k, droop: 8 + 8 * k, cy: -34, half: true, rot: 0.75 * k, jaws: 1 }; }); // swoop: from level to steep
add(3, function (u, k) { return { bow: 4 + 4 * k, droop: 4 + 8 * k, cy: -33 + 2 * k, arch: -0.15 - 0.3 * k, jaws: k, half: true, sway: 0.4 * k }; }); // toss: wind up...
add(3, function (u, k, n) { return { bow: [0, -9, -4][n], droop: [14, 12, 4][n], cy: [-33, -37, -35][n], arch: [0.7, 1.2, 0.8][n], rot: [-0.12, -0.24, -0.14][n], jaws: 1 - k, sweep: [1, 0.8, 0][n], sway: 0.25 * n }; }); // ...and up
add(3, function (u, k) { return { cy: -31 + 4 * k, bow: 2 + 3 * k, arch: 0.4 + 0.7 * k, rot: -0.12 * k, breath: -1.5 * k, droop: 2 + 4 * k, half: true }; }); // crouch
add(2, function (u, k) { return { cy: -23 - 6 * k, breath: -3 + 3 * k, bow: 11 - 6 * k, droop: 15 - 6 * k, half: true }; }); // land
add(3, function (u, k) { return { rot: -0.12 - 0.2 * k, cy: -35 - 4 * k, claw: 0.4 + 0.6 * k, arch: 0.3 + 0.3 * k, droop: -2 - 5 * k, sway: k * 0.5 }; }); // rear
add(2, function (u, k) { return { rot: 0.09 - 0.05 * k, cy: -29, bow: 7 - 2 * k, droop: 14 - 6 * k, half: true, sweep: 1 - k, down: true }; }); // toll
add(2, function (u, k) { return { claw: 0.3 + 0.12 * k, bow: 5 + k, droop: 11 + k, cy: -32, half: true, sway: k / 2 }; }); // sorry
add(4, function (u, k) { return { tuck: true, cy: -34, arch: -0.3 + 0.5 * k, rot: -PI * k, droop: 6 * k, jaws: 1 }; }); // air: over onto his back
frames.push({ back: true, cy: -22, shut: true, droop: 8 }); // dead
add(3, function (u, k) { return { yaw: [1, 0.55, 0.14][Math.round(k * 2)], bow: 3 * k, cy: -34 + k, arch: 0.1 * k, sway: k * 0.4, half: false }; }); // turn: round to face us, and on
[-0.6, -0.3, 0.3, 0.6].forEach(function (z) { add(6, function (u, k, n) { return { tuck: true, open: 0.94 + 0.06 * wave(u), wing: BEAT[n], was: BEAT[(n + 5) % 6], arch: 0.12 + 0.1 * wave(u) - z * 0.3, bow: 2 * wave(u + 0.4), droop: 4 + 4 * wave(u + 0.2) + z * 6, rot: z, cy: -34 }; }); }); // flying steeper up, up, down, steeper down
draw(frames, pose, null, 4);

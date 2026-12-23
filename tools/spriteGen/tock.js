// Tock, the Doorkeeper: an old click beetle in bark plates. Faces right, his feet on the ground at the origin; on his
// back his head is on the left. The sheet has a row for each number of plates left, 0 to 3.
R.shell = ["#24121e", "#452428", "#74402e", "#a2683c", "#d09a58", "#f4d490"];
R.neck = ["#2a141e", "#562c2a", "#8c5030", "#bc7e42", "#e4b064", "#fce4a8"];
R.bark = ["#221c2a", "#43383c", "#6c5e50", "#988868", "#c2b48a", "#e8dfb4"];
R.moss = ["#173438", "#2a5a48", "#468456", "#74b064", "#b4dc84", "#ecfab8"];
R.leg = ["#1c101a", "#382026", "#5e3a2e", "#8c5e40", "#bc8a5a", "#e8c48c"];
R.belly = ["#2c1626", "#4e2e34", "#785048", "#a47a60", "#d0a880", "#f0d4ac"];
R.rope = ["#4a342c", "#7c6040", "#b09258", "#dcc484", "#f6e8b4", "#ffffff"];
R.pod = ["#5a1c24", "#a4461e", "#e48428", "#ffbc48", "#ffe68c", "#fffbd8"];
R.wing = ["#4a2c2068", "#a8683c70", "#d89c5488", "#f4cc7cb0", "#ffe8a8d0", "#fff8d8f0"]; // lamplight through old membrane
R.smear = ["#74402e60", "#a2683c90", "#d09a58b0", "#f4d490d0", "#fce4a8e8", "#ffffff"];
R.eye = ["#3a4a5c", "#74909a", "#b0ccc8", "#dcf0e4", "#f8fff6", "#ffffff"];

// cy: how high he rides; rot; back: on his back; claw: 0..1, a front foot raised; arch: -1..1, his snap; bow and droop: his
// head and his feelers sinking; run: 0..1 through a stride; kick: 0..1, flailing on his back; tuck: legs folded in the
// air; shut: his eye closed; sway: 0..1, the keys; open: 0..1, his wing cases up; wing: how his wings stand (radians, see kit.js),
// was: where they just were, for the smear; sweep: 0..1, the arc his head (or down: his claw) has just gone through
function pose(o) {
  var L = {}, back = o.back, R0 = back ? PI : o.rot || 0, cy = o.cy || -34, arch = o.arch || 0, i;
  function part() { return new Part().turn(R0, 0, cy); }
  function T(p, x, y) { return p.at(x, cy + y); }
  function leg(p, hx, kx, ky, fx, n, dim, big) {
    var h = T(p, hx, 8), k, f, up = back || o.tuck, r = big || 1;
    if (o.tuck) { k = T(p, hx + (hx > 0 ? 9 : -9), 20); f = T(p, hx - 4 + (hx > 0 ? 2 : 0), 19); }
    else if (back) { var j = o.kick == null ? 0 : wave(o.kick + n * 0.37); k = T(p, kx + 4 + j * 4, 25); f = T(p, kx + 12 + j * 11 - (o.shut ? 10 : 0), 38 - Math.abs(j) * 4 - (o.shut ? 6 : 0)); }
    else { var g = o.run == null ? [0, 0] : gait(o.run + n * 0.5, 14, 9); f = [fx + g[0], g[1]]; k = T(p, kx, ky); k = [k[0] + g[0] * 0.45, k[1] + g[1] * 0.4]; }
    p.limb([[h[0], h[1], 4.6 * r], [k[0], k[1], 3.3 * r]], "leg", dim, true);
    p.limb([[k[0], k[1], 3.1 * r], [f[0], f[1] - (up ? 0 : 1.5), 1.7]], "leg", dim, true);
    if (!up) { p.limb([[f[0], f[1] - 0.6, 1.5], [f[0] + 6, f[1] - 0.3, 0.9]], "leg", dim - 1, true); }
    for (var q = 1; q < 4; q++) p.set(k[0] + (f[0] - k[0]) * q / 4 - 3 * (back ? -1 : 1), k[1] + (f[1] - k[1]) * q / 4, "leg", 3 - dim); // bristles
  }
  var far = L.legsFar = part(); leg(far, -34, -42, 0, -50, 0, 1); leg(far, -4, -2, -2, 4, 1, 1); 
  var claw = o.claw || 0;
  if (claw) { // the far front leg, so that his face stays clear
    var h = T(far, 42, 8), kn = T(far, 78, 10 - 16 * claw), f = T(far, 90, 2 - 46 * claw);
    far.limb([[h[0], h[1], 4.8], [kn[0], kn[1], 3.4]], "leg", 0, true); far.limb([[kn[0], kn[1], 3.2], [f[0], f[1], 2.2]], "leg", 0, true);
    [-2.3, -1.6, -0.9].forEach(function (a) { far.limb([[f[0], f[1], 2], [f[0] + Math.cos(a) * 9, f[1] + Math.sin(a) * 9, 0.9]], "leg", -1, true); });
  } else leg(far, 38, 50, 2, 56, 0, 1);
  far.ink();
  var belly = L.belly = part();
  var open = o.open || 0, jx = 21, jy = cy - 13; // the joint of the wing cases
  function hinged(lift) { return new Part().turn(lift, jx, jy); }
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
  shell.body(-24, cy - 2 + arch * 2, 51, open ? 17 : 21.5, arch * 0.12, "shell", -0.05, wingCase);
  shell.ink();
  if (open) {
    var other = L.shellFar = hinged(open * 1.12);
    other.body(-22, cy - 3, 48, 15, 0, "shell", -0.05, function (u, v, k) { k = wingCase(u, v, k); return k === null ? k : Math.max(0, k - 1); }); other.ink();
    if (o.wing) [["wingFar", 7, -0.28, 1], ["wingNear", 0, 0, 0]].forEach(function (w) { // a wing, over the way it has just come
      var q = L[w[0]] = new Part(); q.keep = true;
      if (o.was) for (var g = 0; g < 4; g++) q.wing(jx + w[1], jy + 3, o.was + (o.wing - o.was) * g / 4 + w[2], 84 + g, 9, "wing", 3 + w[3] - (g > 2 ? 1 : 0));
      q.wing(jx + w[1], jy + 3, o.wing + w[2], 90, 13, "wing", w[3]);
    });
  }
  // the neck shield, with the spine behind it that click beetles snap with
  var neck = L.neck = part();
  neck.limb([[20, cy + 9 - arch * 4, 4.4], [5, cy + 13, 1.2]], "neck", 0);
  neck.body(38, cy - arch * 8, 23.5, 20.5, arch * 0.35, "neck", 0.04, function (u, v, k) {
    if (v > 0.66) return null;
    if (v > 0.55) return 0;
    if (Math.abs(u + 0.86 - v * v * 0.3) < 0.05) return k - 1;
    return hash(Math.floor(u * 11), Math.floor(v * 10)) > 0.86 && k > 0 ? k - 1 : k; // old scars
  });
  if (!back) neck.body(31, cy - 13 - arch * 8, 6, 1.6, -0.3, "neck", 0, function () { return 5; });
  neck.ink();
  var hx = 61, hy = cy + 4 - arch * 16 + (o.bow || 0), feel = L.feelers = part(), dr = o.droop || 0; // combed feelers
  [[12, -20, 30, -20, 1], [16, -14, 37, -8, 0]].forEach(function (a) {
    var m = [hx + a[0], hy + a[1]], e = [hx + a[2], hy + a[3] + dr], d = a[4];
    for (var q = 1; q <= 7; q++) { var t = q / 7, x = m[0] + (e[0] - m[0]) * t, y = m[1] + (e[1] - m[1]) * t; feel.line([[x, y], [x - 1.5, y + 5.5 - t * 1.5]], "leg", 3 - d); }
    feel.limb([[hx + 4, hy - 8, 1.9], [m[0], m[1], 1.6], [e[0], e[1], 1]], "leg", d);
  }); feel.ink(true);
  var head = L.head = part();
  head.limb([[hx + 8, hy + 5, 3.2], [hx + 16, hy + 7, 2.2], [hx + 17, hy + 12, 1.1]], "leg", -1); head.limb([[hx + 5, hy + 8, 2.6], [hx + 11, hy + 11, 1.8], [hx + 11, hy + 14, 1]], "leg", 0);
  head.body(hx, hy, 12.5, 11.5, 0.15, "neck", 0, function (u, v, k) { return Math.abs(u + 0.55) < 0.07 ? k - 1 : k; });
  head.ink();
  var eye = L.eye = part(), ex = hx + 3.5, ey = hy - 2; eye.keep = true; // clouded with age, under a mossy brow
  eye.body(ex, ey, 5.8, 5.8, 0, "neck", 0, function (u, v) { return 0; });
  if (o.shut) { eye.body(ex, ey, 4.8, 4.8, 0, "neck", 0, function (u, v, k) { return Math.abs(v - 0.35 + u * u * 0.3) < 0.13 ? 0 : 2; }); }
  else { eye.body(ex, ey, 4.8, 4.8, 0, "eye", 0, function (u, v, k) { return o.half && v < 0 ? ["neck", v > -0.2 ? 0 : 2] : k + (k < 3 ? 1 : 0); }); if (!o.half) eye.body(ex + 1.4, ey + 0.4, 1.7, 2, 0, "eye", 0, function () { return 1; }); eye.dot(ex - 1.6, ey - 2, "eye", 5); eye.dot(ex - 0.6, ey - 2, "eye", 5); }
  for (i = 0; i < 11; i++) { var bx = hx - 4 + i, by = hy - 9 + i * i / 26, long = Math.round(1 + hash(i, 4) * 3); eye.line([[bx, by - 1], [bx, by + long - 1]], "moss", 2 + (i % 3 === 0 ? 1 : 0)); eye.dot(bx, by - 1, "moss", 4); }
  // bark tied over the shell, moss on its weather side
  [[-50, -9, 23, 14, -0.34], [-20, -18, 24, 13, -0.05], [12, -15, 21, 14, 0.2]].forEach(function (p, n) {
    var q = L["plate" + (n + 1)] = open ? hinged(open * 0.72) : part();
    q.body(p[0], cy + p[1], p[2], p[3], p[4], "bark", 0, function (u, v, k, nx, ny) {
      if (v > 0.5 + Math.sin(u * 14 + n) * 0.09 + (hash(Math.floor(u * 8), n) > 0.7 ? 0.1 : 0)) return null;
      var c = (v * p[3] + Math.sin(u * 6 + n * 2) * 2.4 + 60) % 5.4;
      if (!back && ny < -0.5 && hash(Math.floor(u * p[2] / 3), n + 3) * 0.55 > ny + 0.98) return ["moss", k - (hash(Math.floor(u * p[2] / 2), Math.floor(v * p[3] / 2)) > 0.62 ? 1 : 0)];
      if (!back && ny < -0.8) return ["moss", k - (hash(Math.floor(u * p[2] / 2), Math.floor(v * p[3] / 2)) > 0.62 ? 1 : 0)];
      return c < 1.2 ? Math.max(0, k - 2) : c < 2.4 && k < 4 ? k + 1 : k;
    });
    q.ink();
    [-0.55, 0.55].forEach(function (s) { var x = p[0] + p[2] * s, y = cy + p[1] - p[3] * 0.62; q.limb([[x, y, 1.3], [x + 1, y + 9, 1.3], [x - 1, cy + p[1] + 15, 1.3]], "rope", 0); q.limb([[x - 2, y + 9, 1.4], [x + 3, y + 10, 1.4]], "rope", -1); });
    q.out = q.out.filter(function (a) { return !q.r[a[0]]; });
  });
  var near = L.legsNear = part();
  leg(near, -28, -36, 0, -42, 1, 0); leg(near, 4, 8, 0, 14, 0, 0);
  leg(near, 35, 44, 1, 50, 1, 0);
  near.ink();
  if (!back && !o.tuck) { // the ring of seed-pod keys, swinging
    var keys = L.keys = new Part(), k0 = T(keys, 22, 16), s = o.sway == null ? 0 : wave(o.sway) * (o.run == null ? 1.2 : 4);
    [-8, 0, 8].forEach(function (d, n) {
      var x = k0[0] + d + s * (1 + n * 0.15), y = Math.min(k0[1] + 14 + (n % 2) * 2, -6), pod = new Part();
      pod.body(x, y, 3.4, 5.4, -s * 0.05, "pod", 0, function (u, v, k) { return Math.abs(u - 0.1) < 0.16 && v > -0.6 ? k - 1 : k; });
      pod.ink(); keys.line([[k0[0] + d * 0.4, k0[1] + 4], [x, y - 5]], "rope", 2); keys.stamp(pod);
    });
    for (i = 0; i < 26; i++) { var a = i / 26 * 2 * PI; keys.set(k0[0] + Math.cos(a) * 5, k0[1] + Math.sin(a) * 5, "rope", Math.sin(a) < 0 ? 4 : 2); keys.set(k0[0] + Math.cos(a) * 4.2, k0[1] + Math.sin(a) * 4.2, "rope", 2); }
  }
  if (o.sweep) { // drawn motion: a crescent that thins out toward where it began
    var fx = L.smear = new Part(), down = o.down, mx = down ? 40 : 34, my = down ? -8 : cy + 4, far1 = down ? 58 : 66; fx.keep = true;
    for (i = 0; i <= 90; i++) {
      var t1 = i / 90, a1 = down ? -1.5 + 1.55 * t1 : 0.75 - 1.75 * t1, thick = 13 * o.sweep * Math.sin(PI * Math.pow(t1, 1.6));
      for (var r1 = -thick; r1 <= thick * 0.5; r1 += 0.5) if (hash(Math.round(r1 / 2), 7) > 0.55 - t1) fx.set(mx + Math.cos(a1) * (far1 + r1), my + Math.sin(a1) * (far1 + r1), "smear", 1 + t1 * 3 + (r1 > 0 ? 1 : 0));
    }
  }
  return L;
}
// the keys, in the order libs/tock.lua counts in; tools/spriteGen/build.py has the same tags, and how many pictures they become
DEF = { cy: -34 }; SNAP = { run: 1, wing: 1, was: 1, claw: 0 };
var frames = [], i, BEAT = [1.75, 2.15, 2.75, 3.4, 3.05, 2.3];
function add(n, f) { for (i = 0; i < n; i++) frames.push(f(i / n, i / Math.max(1, n - 1), i)); } // u: through a loop, k: from first to last
add(8, function (u) { return { droop: 3 - 2 * Math.cos(u * 2 * PI), cy: -33 - Math.round(1.2 * Math.cos(u * 2 * PI)), bow: 0.8 - 0.8 * Math.cos(u * 2 * PI), sway: u, half: u === 0.75, shut: u === 0.875 }; }); // stand
add(2, function (u, k) { return { droop: 10 + k, bow: 6 + k * 1.5, cy: -32 + k, shut: true }; }); // sleep
add(4, function (u, k, n) { return { claw: [0.35, 0.75, 1, 0.86][n], droop: [2, -1, -4, -2][n], arch: 0.15 * n, sway: u }; }); // claw
add(3, function (u, k) { return { bow: 4 + 5 * k, droop: 3 - 4 * k, cy: -32 + 4 * k, arch: -0.15 - 0.4 * k, half: true, sway: 0.5 + k * 0.2 }; }); // brace
add(8, function (u, k, n) { return { run: u, bow: 5 + (n % 4 === 1 ? 1 : 0), droop: 6 - 2 * wave(n / 4), cy: -32 + Math.round(1.8 * wave(n / 4)), arch: 0.16 * wave(n / 4), sway: u, half: true }; }); // run
add(4, function (u) { return { bow: 9 + wave(u), droop: 12 + 2 * wave(u), cy: -31, rot: 0.05 * wave(u), sway: u, shut: true }; }); // dazed
add(4, function (u) { return { back: true, cy: -22, kick: u, droop: 2 * wave(u) }; }); // back
add(2, function (u, k) { return { back: true, cy: -23.5 - 1.5 * k, arch: 0.5 + 0.6 * k }; }); // bent
add(6, function (u, k, n) { return { tuck: true, open: 0.94 + 0.06 * wave(u), wing: BEAT[n], was: BEAT[(n + 5) % 6], arch: 0.12 + 0.1 * wave(u), droop: 4 + 4 * wave(u + 0.2), cy: -34 }; }); // fly
add(2, function (u, k) { return { tuck: true, open: 0.35 + 0.35 * k, wing: 3.0 - 0.3 * k, arch: 0.25, droop: 6, cy: -34 }; }); // unfold
add(2, function (u, k) { return { tuck: true, open: 0.42 + 0.08 * k, wing: 2.95 - 0.08 * k, was: 2.7, arch: -0.2, bow: 3, droop: 14, cy: -34, half: true }; }); // swoop
add(3, function (u, k) { return { bow: 5 + 9 * k, droop: 4 + 8 * k, cy: -32 + 4 * k, arch: -0.2 - 0.4 * k, half: true, sway: 0.4 * k }; }); // toss: wind up...
add(3, function (u, k, n) { return { bow: [0, -9, -4][n], droop: [14, 12, 4][n], cy: [-33, -37, -35][n], arch: [0.7, 1.2, 0.8][n], sweep: [1, 0.8, 0][n], sway: 0.25 * n }; }); // ...and up
add(3, function (u, k) { return { cy: -31 + 4 * k, bow: 2 + 3 * k, arch: 0.4 + 0.7 * k, droop: 2 + 4 * k, half: true }; }); // crouch
add(2, function (u, k) { return { cy: -25 - 4 * k, bow: 8 - 3 * k, droop: 15 - 6 * k, half: true }; }); // land
add(3, function (u, k) { return { rot: -0.12 - 0.2 * k, cy: -35 - 4 * k, claw: 0.4 + 0.6 * k, arch: 0.3 + 0.3 * k, droop: -2 - 5 * k, sway: k * 0.5 }; }); // rear
add(2, function (u, k) { return { rot: 0.09 - 0.05 * k, cy: -29, bow: 7 - 2 * k, droop: 14 - 6 * k, half: true, sweep: 1 - k, down: true }; }); // toll
add(2, function (u, k) { return { claw: 0.3 + 0.12 * k, bow: 5 + k, droop: 11 + k, cy: -32, half: true, sway: k / 2 }; }); // sorry
frames.push({ tuck: true, arch: -0.2 }, { back: true, cy: -22, shut: true, droop: 8 }); // air, dead
draw(frames, pose, ["plate3", "plate2", "plate1"]);

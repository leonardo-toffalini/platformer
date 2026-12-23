// The bombardier beetle, one layer per part. Faces right; it fires to the left, behind it. Its feet are on the origin.
// Drawn twice: the concept, and "bombardier" for the game, whose jet is longer and level, so that it hits a standing frog.
var GAME = NAME === "bombardier", REACH = GAME ? 165 : 84, PUFFS = GAME ? 60 : 34;
// dark to light, drifting from violet shadows to warm lights
R.blue = ["#141430", "#1f2a52", "#2f4a78", "#4a789a", "#7fb3b8", "#d3f0dc"];
R.rust = ["#3a1230", "#742430", "#b0402a", "#de7030", "#f6a850", "#ffe09a"];
R.wood = ["#2e1c2c", "#5a3a34", "#8a6040", "#ba9058", "#e2c48a", "#f8ecc0"];
R.glow = ["#b0402a", "#f08030", "#ffb040", "#ffd868", "#fff4c0", "#ffffff"];
R.steam = ["#5a5a70", "#80808e", "#a8a6a8", "#cccac0", "#e8e6d8", "#ffffff"];

// aim: the way the cannon points, in radians over level, on top of what the lifted tail gives; rise: on stretched legs
// walk: 0..1 or null; lift: how far its tail is up; heat 0..1; jet 0..1; kick: pushed forward by the shot
function pose(o) {
  var lift = o.lift || 0, heat = o.heat || 0, kick = o.kick || 0, bob = o.walk == null ? 0 : Math.round(Math.sin(o.walk * 4 * PI) * 0.8) - (o.rise || 0);
  var a = lift * 0.42, px = 18 + kick, py = -16, L = {};
  function part() { return new Part().turn(a, px, py); }
  function leg(p, hip, knee, foot, phase, dim) {
    var fx = foot, fy = 0;
    if (o.walk != null) { var t = (o.walk + phase) % 1; if (t < 0.5) fx += 8 - 32 * t; else { fx += -8 + 32 * (t - 0.5); fy = -Math.sin((t - 0.5) * 2 * PI) * 5; } }
    var h = p.at(hip[0] + kick, hip[1] + bob), k = [knee[0] + kick + (fx - foot) * 0.5, knee[1] + bob + fy * 0.6 - lift * (hip[0] < 0 ? 5 : 0)];
    p.limb([[h[0], h[1], 3], [k[0], k[1], 2.4]], "rust", dim, true); p.limb([[k[0], k[1], 2], [fx, fy - 1, 1]], "rust", dim, true); p.limb([[fx, fy, 0.8], [fx + 4, fy, 0.8]], "rust", dim, true);
  }
  var far = L.legsFar = part(); leg(far, [-14, -14], [-24, -21], -30, 0.5, 1); leg(far, [6, -14], [10, -22], 8, 0, 1); leg(far, [18, -14], [30, -22], 33, 0.5, 1); far.ink();
  // the pod on its tail: ribs, a flared lip, a hot mouth
  var swivel = (o.aim || 0) - (o.aim == null ? 0 : a), jx = -40 + kick, jy = -19 + bob, j = part().at(jx, jy);
  function podPart() { return swivel ? turned(a + swivel, jx, jy, j[0] - jx, j[1] - jy) : part(); }
  var pod = L.pod = podPart();
  pod.body(-49 + kick, -19 + bob, 13, 7.5, 0.05, "wood", 0.25, function (u, v, k) { return Math.abs((v + 1.05) % 0.55 - 0.27) < 0.09 ? k - 1 : k; });
  pod.body(-60 + kick, -19.5 + bob, 3.6, 8, 0.05, "wood", 0, function (u, v, k) { return k + 1; });
  pod.ink();
  var mouth = L.mouth = podPart(); mouth.keep = true; mouth.body(-61 + kick, -19.5 + bob, 1.9, 4.6, 0.05, heat > 0.3 ? "glow" : "wood", 0, function (u, v) { return heat > 0.3 ? Math.round(2 + heat * 2 - Math.abs(v)) : 0; });
  // belly below the wing covers: two chambers that light up
  var belly = L.belly = part();
  belly.body(-18 + kick, -15 + bob, 27, 11, 0.04, "rust", 0, function (u, v, k) { return Math.abs((u * 5 + 20) % 1.6 - 0.8) < 0.16 ? 0 : k - 1; });
  if (heat > 0) [[-28, 7], [-12, 6]].forEach(function (g, i) { var r = g[1] * (0.55 + 0.45 * heat); belly.body(g[0] + kick, -11 + bob, r, r * 0.85, 0, "glow", 0, function (u, v) { var d = Math.sqrt(u * u + v * v); return Math.round(1 + heat * 3.4 - d * 2); }); });
  belly.ink();
  var shell = L.shell = part(); // domed, grooved, with one clean highlight
  shell.body(-18 + kick, -21 + bob, 32, 16, 0.02, "blue", 0.1, function (u, v, k, nx, ny) {
    if (v > 0.3 + 0.06 * Math.cos(u * 3)) return null;
    var lat = Math.asin(clamp(v / Math.sqrt(Math.max(0.02, 1 - u * u * 0.92)), -1, 1)) / PI * 2; // grooves run along the dome and meet at its ends
    var g = (lat * 4.4 + 10) % 1;
    if (Math.abs(u) < 0.9) { if (g < 0.2) k -= 1; else if (g > 0.2 && g < 0.42 && k >= 2) k += (k > 3 ? 0 : 1); }
    if (v > 0.2) k = Math.min(k, 1);
    return Math.max(k, 0);
  });
  shell.body(-27 + kick, -31 + bob, 5.5, 1.5, -0.1, "blue", 0, function () { return 5; }); shell.ink();
  var chest = L.chest = part(); chest.body(17 + kick, -19 + bob, 10.5, 10, 0.05, "rust", -0.12, function (u, v, k) { return Math.abs(u + 0.12 - v * v * 0.25) < 0.08 ? k - 1 : k; }); chest.ink();
  var head = L.head = part();
  head.limb([[36 + kick, -13 + bob, 2.4], [43 + kick, -10 + bob, 1.6], [42 + kick, -7 + bob, 0.8]], "wood", -1);
  head.body(31 + kick, -18.5 + bob, 9, 8.4, 0.12, "rust"); head.ink();
  var eye = L.eye = part(); eye.keep = true; eye.body(33 + kick, -20 + bob, 3.8, 4, 0, "blue", 0, function (u, v) { return u < -0.1 && v < -0.2 ? 5 : v > 0.45 ? 2 : 0; });
  if (heat > 0.8 || o.spent) { eye = L.eye = part(); eye.keep = true; eye.limb([[31.4 + kick, -20 + bob, 0.8], [37 + kick, -19 + bob, 0.8]], "blue", 2); } // it squints as it fires
  var feel = L.feelers = part(), sw = o.walk == null ? -lift * 3 : Math.sin(o.walk * 2 * PI) * 1.6;
  [[-37, 66, 0], [-27, 70, 1]].forEach(function (f) { feel.limb([[37 + kick, -25 + bob, 1.4], [48 + kick, f[0] + 1 + bob + sw * 0.5, 1.2], [f[1] - 8 + kick, f[0] - 3 + bob + sw, 1.1], [f[1] + kick, f[0] + bob + sw * 1.6, 0.9]], "rust", f[2] ? 0 : -1); }); feel.ink();
  var near = L.legsNear = part(); leg(near, [-20, -13], [-34, -20], -41, 0, 0); leg(near, [0, -13], [3, -21], -2, 0.5, 0); leg(near, [13, -12], [20, -17], 21, 0, 0); near.ink();
  var jet = L.jet = podPart(); jet.keep = true; // boiling core, orange puffs, then steam
  if (o.jet != null) {
    var m = jet.at(-63 + kick, -19.5 + bob), n = o.fade ? 0.35 : 0; jet.a = 0; // from here on in place, not turned with the body
    var slope = Math.tan(a) * 0.55, puffs = [];
    for (var i = 0; i < PUFFS; i++) { var q = (i + hash(i, 3) * 0.6) / PUFFS; if (q <= o.jet && q >= n) puffs.push([q, i]); }
    var cx = -Math.cos(o.aim || 0), cy = -Math.sin(o.aim || 0), sag = o.aim ? 5 : 14; if (GAME) slope = Math.tan(o.aim || 0);
    puffs.reverse().forEach(function (p) { // the far, cool end first
      var q = p[0], i = p[1], hot = q < 0.6 && !o.fade, r = 2.6 + q * 8 * (0.7 + 0.4 * hash(i, 8)) - (o.fade ? q * 3.4 : 0);
      var off = (hash(i, o.seed) - 0.5) * (1 + q * 17), along = 4 + q * REACH;
      jet.body(Math.round(GAME ? m[0] + cx * along - cy * off : m[0] - along), Math.round(m[1] + (GAME ? cy * along + cx * off + q * sag : -q * 84 * slope - q * q * 8 + off)), r, r * 0.82, 0, hot ? "glow" : "steam", 0,
        function (u, v, k) { return hot ? clamp(k + (q < 0.22 ? 2 : q < 0.42 ? 1 : 0), 0, 5) : k + (q > 0.8 ? 0 : 1); });
    });
    if (!o.fade) jet.limb([[m[0], m[1], 3.4], [m[0] - (GAME ? -22 * cx : 22), m[1] - (GAME ? -22 * cy : 22 * slope), 2.2], [m[0] - (GAME ? -40 * cx : 40), m[1] - (GAME ? -40 * cy : 40 * slope), 0.8]], "glow", -3);
  }
  if (o.spent) { // the last of the steam curls up out of the pod
    jet = L.jet = part(); jet.keep = true; var s = jet.at(-66 + kick, -22 + bob); jet.a = 0;
    for (var n2 = 0; n2 < 3; n2++) { var up = (o.spent + n2 / 3) % 1, r2 = 1.6 + Math.sin(up * PI) * 2.6; jet.body(s[0] - up * 6 + wave(up) * 2, s[1] - up * 26, r2, r2 * 0.85, 0, "steam", 0); }
  }
  return L;
}
var frames = [], i;
for (i = 0; i < 6; i++) frames.push({ walk: i / 6 });
frames.push({ lift: 0.25, heat: 0.2 }, { lift: 0.7, heat: 0.5 }, { lift: 1, heat: 0.8 }, { lift: 1, heat: 0.6, kick: -1 }, { lift: 1.05, heat: 1, kick: -2 });
frames.push({ lift: 0.8, heat: 1, kick: 5, jet: 0.45, seed: 1 }, { lift: 0.75, heat: 1, kick: 7, jet: 1, seed: 2 }, { lift: 0.75, heat: 0.9, kick: 7, jet: 1, seed: 5 }, { lift: 0.7, heat: 0.4, kick: 5, jet: 1, fade: true, seed: 5 }, { lift: 0.3, heat: 0.1, kick: 2 });
if (GAME) { // five ways to aim (libs/bombardier.lua has the same angles); then it hangs its head, out of breath
  var shots = frames.splice(6, 10);
  [[0, 0.25, 0], [22.5, 0.55, 0], [45, 1, 0], [-22.5, 0, 4], [-45, -0.12, 8]].forEach(function (w) {
    shots.forEach(function (f, i) { var g = {}, k, on = i < 5 ? Math.min(1, (i + 1) / 3) : 1; for (k in f) g[k] = f[k]; g.aim = w[0] * PI / 180 * on; g.lift = w[1] * on; g.rise = w[2] * on; if (i === 9) g.jet = null; frames.push(g); });
  });
  for (i = 0; i < 4; i++) frames.push({ lift: 0.05 + 0.05 * wave(i / 4), spent: i / 4 + 0.01 });
}
draw(frames, pose);

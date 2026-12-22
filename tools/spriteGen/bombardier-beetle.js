// The bombardier beetle, drawn and animated inside LibreSprite: one layer per part, one small palette.
// A blank 240x100 .ase with these layers is open when this runs. Faces right; it fires to the left, behind it. Origin: OX, OY at its feet.
var W = 240, H = 100, OX = 160, OY = 88, PI = Math.PI;
var R = { // dark to light, drifting from violet shadows to warm lights
  blue: ["#141430", "#1f2a52", "#2f4a78", "#4a789a", "#7fb3b8", "#d3f0dc"],
  rust: ["#3a1230", "#742430", "#b0402a", "#de7030", "#f6a850", "#ffe09a"],
  wood: ["#2e1c2c", "#5a3a34", "#8a6040", "#ba9058", "#e2c48a", "#f8ecc0"],
  glow: ["#b0402a", "#f08030", "#ffb040", "#ffd868", "#fff4c0", "#ffffff"],
  steam: ["#5a5a70", "#80808e", "#a8a6a8", "#cccac0", "#e8e6d8", "#ffffff"]
};
var INK = "#0c0a18";
function rgb(h) { return [parseInt(h.substr(1, 2), 16), parseInt(h.substr(3, 2), 16), parseInt(h.substr(5, 2), 16)]; }
function hash(a, b) { var v = Math.sin(a * 127.1 + b * 311.7) * 43758.5453; return v - Math.floor(v); }
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }

// a part: colors by ramp and step, so it can be outlined in its own darkest color
function Part() { this.r = new Array(W * H); this.s = new Int8Array(W * H); this.T = [1, 0, 0, 1, 0, 0]; }
Part.prototype.turn = function (a, px, py) { this.a = a; this.px = px; this.py = py; return this; };
Part.prototype.at = function (x, y) { if (!this.a) return [x, y]; var c = Math.cos(this.a), s = Math.sin(this.a), dx = x - this.px, dy = y - this.py; return [this.px + dx * c - dy * s, this.py + dx * s + dy * c]; };
Part.prototype.set = function (x, y, ramp, step) { x += OX; y += OY; if (x < 0 || y < 0 || x >= W || y >= H) return; this.r[y * W + x] = ramp; this.s[y * W + x] = clamp(step, 0, 5); };
Part.prototype.has = function (x, y) { x += OX; y += OY; return x >= 0 && y >= 0 && x < W && y < H && !!this.r[y * W + x]; };
function light(nx, ny) { // the step a round surface gets: key light from up and left, a little bounce from below
  var nz = Math.sqrt(Math.max(0, 1 - nx * nx - ny * ny)), v = -0.38 * nx - 0.72 * ny + 0.58 * nz;
  var k = v > 0.93 ? 4 : v > 0.66 ? 3 : v > 0.28 ? 2 : v > -0.25 ? 1 : 0;
  return (k === 0 && ny > 0.8 && nz < 0.5) ? 1 : k;
}
// a rounded body. egg: > 0 makes the right end narrower. mark(u, v, step, nx, ny) may change the step
Part.prototype.body = function (cx, cy, rx, ry, rot, ramp, egg, mark) {
  var c0 = this.at(cx, cy), a = (rot || 0) + (this.a || 0), c = Math.cos(a), s = Math.sin(a), m = Math.ceil(Math.max(rx, ry)) + 2;
  for (var y = Math.floor(c0[1] - m); y <= c0[1] + m; y++) for (var x = Math.floor(c0[0] - m); x <= c0[0] + m; x++) {
    var dx = x - c0[0], dy = y - c0[1], u = (dx * c + dy * s) / rx, v = (-dx * s + dy * c) / (ry * (1 - (egg || 0) * u));
    if (u * u + v * v > 1) continue;
    var nx = u * c - v * s, ny = u * s + v * c, k = light(nx, ny);
    if (mark) k = mark(u, v, k, nx, ny);
    if (k !== null) this.set(x, y, ramp, k);
  }
};
// a limb through points [x, y, r]; fixed: the points are already in place, not turned with the body
Part.prototype.limb = function (p, ramp, dim, fixed) {
  for (var i = 0; i < p.length - 1; i++) {
    var a = fixed ? p[i] : this.at(p[i][0], p[i][1]), b = fixed ? p[i + 1] : this.at(p[i + 1][0], p[i + 1][1]), ra = p[i][2], rb = p[i + 1][2];
    var vx = b[0] - a[0], vy = b[1] - a[1], l = vx * vx + vy * vy || 1e-6, m = Math.max(ra, rb) + 1;
    for (var y = Math.floor(Math.min(a[1], b[1]) - m); y <= Math.max(a[1], b[1]) + m; y++) for (var x = Math.floor(Math.min(a[0], b[0]) - m); x <= Math.max(a[0], b[0]) + m; x++) {
      var t = clamp(((x - a[0]) * vx + (y - a[1]) * vy) / l, 0, 1), qx = x - a[0] - vx * t, qy = y - a[1] - vy * t, r = ra + (rb - ra) * t;
      if (qx * qx + qy * qy > r * r + 0.15) continue;
      this.set(x, y, ramp, r < 1.2 ? 2 - (dim || 0) : light(qx / r, qy / r) - (dim || 0));
    }
  }
};
// clean-up, then the outline: the part's own dark where the light falls, ink underneath
Part.prototype.ink = function () {
  var x, y, i, add = [];
  for (y = 1; y < H - 1; y++) for (x = 1; x < W - 1; x++) { i = y * W + x; // a pixel unlike all its neighbors is noise
    if (!this.r[i] || this.keep) continue; var n = [i - 1, i + 1, i - W, i + W], same = 0, k = -1; for (var q = 0; q < 4; q++) if (this.r[n[q]]) { if (this.s[n[q]] === this.s[i]) same++; else k = this.s[n[q]]; } if (!same && k >= 0) this.s[i] = k; }
  for (y = 0; y < H; y++) for (x = 0; x < W; x++) { i = y * W + x; if (this.r[i]) continue;
    var up = y > 0 && this.r[i - W], dn = y < H - 1 && this.r[i + W], lf = x > 0 && this.r[i - 1], rt = x < W - 1 && this.r[i + 1];
    if (up || dn || lf || rt) add.push([i, (dn || rt) && !up ? R[dn || rt][0] : INK]); }
  this.out = add; return this;
};
Part.prototype.data = function () {
  var d = new Uint8Array(W * H * 4), i, c;
  function put(i, c) { d[i * 4] = c[0]; d[i * 4 + 1] = c[1]; d[i * 4 + 2] = c[2]; d[i * 4 + 3] = 255; }
  for (i = 0; i < W * H; i++) if (this.r[i]) put(i, rgb(R[this.r[i]][this.s[i]]));
  for (i = 0; this.out && i < this.out.length; i++) put(this.out[i][0], rgb(this.out[i][1]));
  return d;
};

// walk: 0..1 or null; lift: how far its tail is up; heat 0..1; jet 0..1; kick: pushed forward by the shot
function pose(o) {
  var lift = o.lift || 0, heat = o.heat || 0, kick = o.kick || 0, bob = o.walk == null ? 0 : Math.round(Math.sin(o.walk * 4 * PI) * 0.8);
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
  var pod = L.pod = part();
  pod.body(-49 + kick, -19 + bob, 13, 7.5, 0.05, "wood", 0.25, function (u, v, k) { return Math.abs((v + 1.05) % 0.55 - 0.27) < 0.09 ? k - 1 : k; });
  pod.body(-60 + kick, -19.5 + bob, 3.6, 8, 0.05, "wood", 0, function (u, v, k) { return k + 1; });
  pod.ink();
  var mouth = L.mouth = part(); mouth.keep = true; mouth.body(-61 + kick, -19.5 + bob, 1.9, 4.6, 0.05, heat > 0.3 ? "glow" : "wood", 0, function (u, v) { return heat > 0.3 ? Math.round(2 + heat * 2 - Math.abs(v)) : 0; });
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
  if (heat > 0.8) { eye = L.eye = part(); eye.keep = true; eye.limb([[31.4 + kick, -20 + bob, 0.8], [37 + kick, -19 + bob, 0.8]], "blue", 2); } // it squints as it fires
  var feel = L.feelers = part(), sw = o.walk == null ? -lift * 3 : Math.sin(o.walk * 2 * PI) * 1.6;
  [[-37, 66, 0], [-27, 70, 1]].forEach(function (f) { feel.limb([[37 + kick, -25 + bob, 1.4], [48 + kick, f[0] + 1 + bob + sw * 0.5, 1.2], [f[1] - 8 + kick, f[0] - 3 + bob + sw, 1.1], [f[1] + kick, f[0] + bob + sw * 1.6, 0.9]], "rust", f[2] ? 0 : -1); }); feel.ink();
  var near = L.legsNear = part(); leg(near, [-20, -13], [-34, -20], -41, 0, 0); leg(near, [0, -13], [3, -21], -2, 0.5, 0); leg(near, [13, -12], [20, -17], 21, 0, 0); near.ink();
  var jet = L.jet = part(); jet.keep = true; // boiling core, orange puffs, then steam
  if (o.jet != null) {
    var m = jet.at(-63 + kick, -19.5 + bob), n = o.fade ? 0.35 : 0; jet.a = 0; // from here on in place, not turned with the body
    var slope = Math.tan(a) * 0.55, puffs = [];
    for (var i = 0; i < 34; i++) { var q = (i + hash(i, 3) * 0.6) / 34; if (q <= o.jet && q >= n) puffs.push([q, i]); }
    puffs.reverse().forEach(function (p) { // the far, cool end first
      var q = p[0], i = p[1], hot = q < 0.6 && !o.fade, r = 2.6 + q * 8 * (0.7 + 0.4 * hash(i, 8)) - (o.fade ? q * 3.4 : 0);
      jet.body(Math.round(m[0] - 4 - q * 84), Math.round(m[1] - q * 84 * slope - q * q * 8 + (hash(i, o.seed) - 0.5) * (1 + q * 17)), r, r * 0.82, 0, hot ? "glow" : "steam", 0,
        function (u, v, k) { return hot ? clamp(k + (q < 0.22 ? 2 : q < 0.42 ? 1 : 0), 0, 5) : k + (q > 0.8 ? 0 : 1); });
    });
    if (!o.fade) jet.limb([[m[0], m[1], 3.4], [m[0] - 22, m[1] - 22 * slope, 2.2], [m[0] - 40, m[1] - 40 * slope, 0.8]], "glow", -3);
  }
  return L;
}
var frames = [], i;
for (i = 0; i < 6; i++) frames.push({ walk: i / 6 });
frames.push({ lift: 0.25, heat: 0.2 }, { lift: 0.7, heat: 0.5 }, { lift: 1, heat: 0.8 }, { lift: 1, heat: 0.6, kick: -1 }, { lift: 1.05, heat: 1, kick: -2 });
frames.push({ lift: 0.8, heat: 1, kick: 5, jet: 0.45, seed: 1 }, { lift: 0.75, heat: 1, kick: 7, jet: 1, seed: 2 }, { lift: 0.75, heat: 0.9, kick: 7, jet: 1, seed: 5 }, { lift: 0.7, heat: 0.4, kick: 5, jet: 1, fade: true, seed: 5 }, { lift: 0.3, heat: 0.1, kick: 2 });
var order = ["jet", "legsFar", "pod", "mouth", "belly", "chest", "shell", "head", "feelers", "legsNear", "eye"];
var spr = app.activeSprite;
for (i = 0; i < frames.length; i++) {
  var parts = pose(frames[i]);
  for (var l = 0; l < order.length; l++) spr.layer(l).cel(i).image.putImageData(parts[order[l]].data());
}
spr.saveAs("sprite.ase", true);
console.log("layers " + spr.layerCount + " frames " + spr.layer(0).celCount);

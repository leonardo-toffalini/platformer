// What every script here draws with; build.py puts it in front of them, with W, H, OX, OY (the cell and its origin) and
// LAYERS (bottom first). A script fills R with its ramps, dark to light, and calls draw(frames, pose).
// LibreSprite's JavaScript is old: no let, arrows or classes.
var PI = Math.PI, INK = "#0c0a18", R = { ink: [INK, INK, INK, INK, INK, INK] };
function hash(a, b) { var v = Math.sin(a * 127.1 + b * 311.7) * 43758.5453; return v - Math.floor(v); }
function clamp(v, a, b) { return Math.max(a, Math.min(b, v)); }
function wave(t) { return Math.sin(t * 2 * PI); }

// a part: a ramp and a step for each pixel, so that it can be outlined in its own darkest color
function Part() { this.r = new Array(W * H); this.s = new Int8Array(W * H); this.out = []; this.y0 = H; this.y1 = -1; if (SPUN) this.turn(SPUN, 0, 0); } // y0, y1: the rows it has pixels in
var SPUN = 0; // while this is set every new part is turned by so much around the origin: a whole picture for what swings or tumbles
// everything drawn after this is turned by a around px, py
Part.prototype.turn = function (a, px, py) { this.a = a; this.px = px; this.py = py; return this; };
Part.prototype.at = function (x, y) {
  if (this.a) { var c = Math.cos(this.a), s = Math.sin(this.a), dx = x - this.px, dy = y - this.py; x = this.px + dx * c - dy * s; y = this.py + dx * s + dy * c; }
  return BEND ? bent(x, y) : [x, y];
};
// What gives way: while BEND is set, all that is drawn is bent over to the side, more and more from FOOT on, by that angle (radians, to the
// right) TALL pixels further. HANG: it hangs down from there. Every leaf and every stretch of a stalk is moved and turned as a whole
// and then drawn, so that nothing is sheared: that is how anything here should move, never by pushing about pixels that are drawn already
var BEND = 0, FOOT = 0, TALL = 48, HANG = false;
function bend(by, tall, hang, foot) { BEND = by; TALL = tall || 48; HANG = !!hang; FOOT = foot || 0; }
function bent(x, y) {
  var h = HANG ? y - FOOT : FOOT - y; if (h <= 0) return [x, y];
  var a = leaning(y), r = TALL / BEND, top = 0, b = a; // an arc of a circle, and straight on past 1.4 times TALL
  if (h > 1.4 * TALL) top = h - 1.4 * TALL;
  return [x + r * (1 - Math.cos(b)) + top * Math.sin(b), FOOT + (HANG ? 1 : -1) * (r * Math.sin(b) + top * Math.cos(b))];
}
function leaning(y) { return BEND * clamp((HANG ? y - FOOT : FOOT - y) / TALL, 0, 1.4); } // how far over it is at that height
function turning(y) { return BEND ? (HANG ? -1 : 1) * leaning(y) : 0; } // and what that turns a thing by
// The poses of a plant (libs/decor.lua picks one, POSES there): how far it leans, 0 upright, 1 in a gust, more when something runs into it
var LEANS = [-3, -2.2, -1.5, -1, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 1, 1.5, 2.2, 3];
function gives(lean, tall, hang) { bend((lean - clamp(lean, -1, 1)) * 0.3, tall, hang); return clamp(lean, -1, 1); } // sets BEND for what the breeze alone doesn't do
Part.prototype.set = function (x, y, ramp, step) { x = Math.round(x) + OX; y = Math.round(y) + OY; if (x < 0 || y < 0 || x >= W || y >= H) return; if (y < this.y0) this.y0 = y; if (y > this.y1) this.y1 = y; this.r[y * W + x] = ramp; this.s[y * W + x] = clamp(Math.round(step), 0, 5); };
Part.prototype.dot = function (x, y, ramp, step) { var p = this.at(x, y); this.set(p[0], p[1], ramp, step); };
function light(nx, ny) { // the step a round surface gets: key light from up and left, a little bounce from below
  var nz = Math.sqrt(Math.max(0, 1 - nx * nx - ny * ny)), v = -0.38 * nx - 0.72 * ny + 0.58 * nz;
  var k = v > 0.93 ? 4 : v > 0.66 ? 3 : v > 0.28 ? 2 : v > -0.25 ? 1 : 0;
  return (k === 0 && ny > 0.8 && nz < 0.5) ? 1 : k;
}
// a rounded body. egg: > 0 makes the right end narrower. mark(u, v, step, nx, ny): another step, [ramp, step], or null for
// no pixel; u and v run from -1 to 1 along the body and across it
Part.prototype.body = function (cx, cy, rx, ry, rot, ramp, egg, mark) {
  var c0 = this.at(cx, cy), a = (rot || 0) + (this.a || 0) + turning(cy), c = Math.cos(a), s = Math.sin(a), m = Math.ceil(Math.max(rx, ry)) + 2;
  for (var y = Math.floor(c0[1] - m); y <= c0[1] + m; y++) for (var x = Math.floor(c0[0] - m); x <= c0[0] + m; x++) {
    var dx = x - c0[0], dy = y - c0[1], u = (dx * c + dy * s) / rx, v = (-dx * s + dy * c) / (ry * (1 - (egg || 0) * u));
    if (u * u + v * v > 1) continue;
    var nx = u * c - v * s, ny = u * s + v * c, k = light(nx, ny);
    if (mark) k = mark(u, v, k, nx, ny);
    if (k === null) continue;
    if (typeof k === "number") this.set(x, y, ramp, k); else this.set(x, y, k[0], k[1]);
  }
};
// any shape: sdf(x, y) is the distance to its edge, negative inside; round: how far in from the edge it curves.
// color(x, y, step) gives a step of the ramp or [ramp, step]; at: points it is built on, reach: how far it goes past them
Part.prototype.shape = function (sdf, round, at, reach, ramp, color) {
  var xs = at.map(function (p) { return p[0]; }), ys = at.map(function (p) { return p[1]; });
  for (var y = Math.floor(Math.min.apply(null, ys) - reach); y <= Math.max.apply(null, ys) + reach; y++) for (var x = Math.floor(Math.min.apply(null, xs) - reach); x <= Math.max.apply(null, xs) + reach; x++) {
    var d = sdf(x, y); if (d >= 0) continue;
    var e = clamp(1 + d / round, 0, 1), k = light((sdf(x + 0.5, y) - sdf(x - 0.5, y)) * e, (sdf(x, y + 0.5) - sdf(x, y - 0.5)) * e);
    if (color) k = color(x, y, k);
    if (k === null) continue;
    if (typeof k === "number") this.set(x, y, ramp, k); else this.set(x, y, k[0], k[1]);
  }
};
// a limb through points [x, y, r]; fixed: the points are already in place, not turned with the part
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
// a line one pixel thick through points [x, y]
Part.prototype.line = function (p, ramp, step, fixed) {
  for (var i = 0; i < p.length - 1; i++) {
    var a = fixed ? p[i] : this.at(p[i][0], p[i][1]), b = fixed ? p[i + 1] : this.at(p[i + 1][0], p[i + 1][1]);
    var n = Math.max(1, Math.round(Math.max(Math.abs(b[0] - a[0]), Math.abs(b[1] - a[1]))));
    for (var j = 0; j <= n; j++) this.set(a[0] + (b[0] - a[0]) * j / n, a[1] + (b[1] - a[1]) * j / n, ramp, step);
  }
};
// an insect's wing from its root: a (radians, 0 = right, counterclockwise), its length and half its width. Its steps: 1
// membrane, 2 lit membrane, 3 veins, 5 the leading edge. flip: the leading edge on the other side
Part.prototype.wing = function (x, y, a, len, wide, ramp, dim, flip) {
  var p = this.at(x, y), A = -a + (this.a || 0) + turning(y), c = Math.cos(A), s = Math.sin(A), f = flip ? -1 : 1;
  for (var yy = Math.floor(p[1] - len - 2); yy <= p[1] + len + 2; yy++) for (var xx = Math.floor(p[0] - len - 2); xx <= p[0] + len + 2; xx++) {
    var dx = xx - p[0], dy = yy - p[1], t = (dx * c + dy * s) / len, v = (-dx * s + dy * c) * f;
    if (t < 0 || t > 1) continue;
    var up = wide * 0.55 * Math.pow(Math.sin(PI * Math.pow(t, 0.8)), 0.7), down = wide * 1.35 * Math.pow(Math.sin(PI * Math.pow(t, 1.35)), 0.8);
    if (v < -up - 0.5 || v > down + 0.5) continue;
    var edge = v < -up + 0.6, vein = Math.abs(v - down * 0.35 * t) < 0.45 || Math.abs(v - down * 0.8 * t) < 0.35 && t > 0.35 || Math.abs(t - 0.62) < 0.5 / len && v > 0;
    this.set(xx, yy, ramp, (edge ? 5 : vein ? 3 : v < down * 0.35 ? 2 : 1) - (dim || 0));
  }
};
// clean-up, then the outline: the part's own dark where the light falls, ink underneath. soft: its own dark all round
Part.prototype.ink = function (soft) {
  var x, y, i, add = [], r = this.r, s = this.s;
  for (y = Math.max(0, this.y0 - 1); y <= Math.min(H - 1, this.y1 + 1); y++) for (x = 0; x < W; x++) { i = y * W + x;
    var up = y > 0 && r[i - W], dn = y < H - 1 && r[i + W], lf = x > 0 && r[i - 1], rt = x < W - 1 && r[i + 1];
    if (r[i]) { // a pixel unlike all its neighbors is noise
      if (this.keep) continue;
      var k = -1, same = false;
      if (up) { if (s[i - W] === s[i]) same = true; else k = s[i - W]; } if (dn) { if (s[i + W] === s[i]) same = true; else k = s[i + W]; }
      if (lf) { if (s[i - 1] === s[i]) same = true; else k = s[i - 1]; } if (rt) { if (s[i + 1] === s[i]) same = true; else k = s[i + 1]; }
      if (!same && k >= 0) s[i] = k;
    } else if (up || dn || lf || rt) add.push([i, soft || (dn || rt) && !up ? dn || rt || up || lf : "ink"]);
  }
  this.out = add; return this;
};
// left and right swapped, around the origin
Part.prototype.mirror = function () {
  var r = new Array(W * H), s = new Int8Array(W * H), i;
  function to(i) { var x = 2 * OX - i % W; return x < 0 || x >= W ? -1 : i - i % W + x; }
  for (i = 0; i < W * H; i++) if (this.r[i] && to(i) >= 0) { r[to(i)] = this.r[i]; s[to(i)] = this.s[i]; }
  this.out = this.out.map(function (o) { return [to(o[0]), o[1]]; }).filter(function (o) { return o[0] >= 0; });
  this.r = r; this.s = s;
};
// puts another part, outline and all, on top of this one
Part.prototype.stamp = function (p) {
  var i; this.y0 = Math.max(0, Math.min(this.y0, p.y0 - 1)); this.y1 = Math.min(H - 1, Math.max(this.y1, p.y1 + 1)); // with its outline
  for (i = this.y0 * W; i < (this.y1 + 1) * W; i++) if (p.r[i]) { this.r[i] = p.r[i]; this.s[i] = p.s[i]; }
  for (i = 0; i < p.out.length; i++) { this.r[p.out[i][0]] = p.out[i][1]; this.s[p.out[i][0]] = 0; }
};
var RGB = {};
function rgb(ramp, step) { var h = R[ramp][step], c = RGB[h]; if (!c) c = RGB[h] = [parseInt(h.substr(1, 2), 16), parseInt(h.substr(3, 2), 16), parseInt(h.substr(5, 2), 16), h.length > 7 ? parseInt(h.substr(7, 2), 16) : 255]; return c; }
Part.prototype.data = function () {
  var d = new Uint8Array(W * H * 4), i;
  function put(i, c) { d[i * 4] = c[0]; d[i * 4 + 1] = c[1]; d[i * 4 + 2] = c[2]; d[i * 4 + 3] = c[3]; }
  for (i = this.y0 * W; i < (this.y1 + 1) * W; i++) if (this.r[i]) put(i, rgb(this.r[i], this.s[i]));
  for (i = 0; i < this.out.length; i++) put(this.out[i][0], rgb(this.out[i][1], 0));
  return d;
};
// where a walking foot is, 0..1 through its step: [forward, up], on the ground and moving back for the first half
function gait(t, far, high) { t = ((t % 1) + 1) % 1; return t < 0.5 ? [far - 4 * far * t, 0] : [-far + 4 * far * (t - 0.5), -Math.sin((t - 0.5) * 2 * PI) * high]; }

// In-betweens, for whoever's tags in build.py say how many pictures they want: a script's frames are then only the keys.
// Numbers glide from key to key along a curve; DEF: what one is where a key leaves it out (else 0). PHASE: those that go
// round, 0..1. SNAP: those that must not be mixed. Everything else changes halfway
// TURN: angles, with how much is once round: a join takes the short way
var DEF = {}, PHASE = { run: 1, kick: 1, sway: 1, t: 1 }, SNAP = {}, TURN = {}, JOINING = false;
function mixed(k, v, w, near) {
  var some = v.filter(function (x) { return x !== undefined; })[0], i;
  if (some === undefined || SNAP[k]) return v[near];
  if (typeof some === "number" && v.every(function (x) { return x === undefined || typeof x === "number"; })) {
    v = v.map(function (x) { return x === undefined ? DEF[k] || 0 : x; });
    var round = PHASE[k] || JOINING && TURN[k];
    if (round) v = v.map(function (x) { return x - round * Math.round((x - v[1]) / round); });
    return v[0] * w[0] + v[1] * w[1] + v[2] * w[2] + v[3] * w[3];
  }
  if (typeof some !== "object") return v[near];
  v = v.map(function (x) { return x === undefined ? DEF[k] : x; });
  if (!v[near] || v.some(function (x) { return !x || typeof x !== "object" || x.length !== v[near].length; })) return v[near];
  var out = some.length === undefined ? {} : [];
  v.forEach(function (x) { for (var j in x) if (!(j in out)) out[j] = mixed(j, v.map(function (y) { return y[j]; }), w, near); });
  return out;
}
function between(a, b, c, d, t) { // t from b to c; a and d: the keys before and after them
  var u = t * t, q = u * t;
  return t === 0 ? b : mixed("", [a, b, c, d], [(-q + 2 * u - t) / 2, (3 * q - 5 * u + 2) / 2, (-3 * q + 4 * u + t) / 2, (q - u) / 2], t < 0.5 ? 1 : 2);
}
// TAGS: { at, keys, n, once }, JOINS: { from, to, n }, both counting keys from 0
function moving(keys) {
  var out = [], i;
  TAGS.forEach(function (g) {
    function key(i) { return keys[g.at + (g.once ? clamp(i, 0, g.keys - 1) : (i + g.keys) % g.keys)]; }
    for (i = 0; i < g.n; i++) { var x = g.once ? (g.n > 1 ? i / (g.n - 1) * (g.keys - 1) : 0) : i / g.n * g.keys, k = Math.floor(x); out.push(between(key(k - 1), key(k), key(k + 1), key(k + 2), x - k)); }
  });
  JOINING = true;
  JOINS.forEach(function (j) { var a = keys[j.from], b = keys[j.to]; for (i = 1; i <= j.n; i++) out.push(between(a, a, b, b, i / (j.n + 1))); });
  return out;
}

// a script may note points of the picture it is drawing, from the origin: an eye, a hand. They end up beside the sheet, as `marks`
var MARKS = [], HERE = 0;
function mark(p) { (MARKS[HERE] = MARKS[HERE] || []).push(Math.round(p[0]), Math.round(p[1])); }
// pose(frame) gives the parts by layer. less: names of layers to empty one after another, saving a copy each time.
// kinds: instead of that, so many rows of the same frames, for a pose that looks at KIND (0 first)
var KIND = 0;
function draw(frames, pose, less, kinds) {
  var spr = app.activeSprite, i, l;
  if (TAGS) frames = moving(frames).slice(PART[0], PART[1]); // several of these run side by side
  for (KIND = 0; KIND < (kinds || 1); KIND++) {
    for (i = 0; i < frames.length; i++) {
      HERE = i; var parts = pose(frames[i]);
      for (l = 0; l < LAYERS.length; l++) if (parts[LAYERS[l]] || KIND) spr.layer(l).cel(i).image.putImageData(parts[LAYERS[l]] ? parts[LAYERS[l]].data() : new Uint8Array(W * H * 4));
    }
    if (KIND < kinds - 1) spr.saveAs("less" + (kinds - 1 - KIND) + ".ase", true);
  }
  spr.saveAs("sprite.ase", true);
  for (var n = 0; less && n < less.length; n++) {
    for (i = 0; i < frames.length; i++) spr.layer(LAYERS.indexOf(less[n])).cel(i).image.putImageData(new Uint8Array(W * H * 4));
    spr.saveAs("less" + (n + 1) + ".ase", true);
  }
  if (MARKS.length) console.log("marks " + JSON.stringify(MARKS));
  console.log("drew " + frames.length);
}

// What Tock, Latch and Rime fight with, drawn pixel by pixel: one script for the three sheets (NAME), each with its own light. The game
// adds them over the lit room, so dark steps are faint light. Whatever points somewhere is drawn in WAYS directions and never turned there.
var OF = NAME.split("-")[0], WAYS = 24, frames = [];
R.mag = { tock: ["#3c1a08", "#84400f", "#d0781e", "#ffb43c", "#ffe08a", "#fffbe0"], latch: ["#38200a", "#7a4a14", "#c48428", "#f8c450", "#ffe8a0", "#fffdf0"], rime: ["#06302e", "#0f6660", "#22a892", "#62e0c0", "#c4ffe8", "#ffffff"] }[OF];
R.dust = { tock: ["#3a3028", "#54483a", "#766650", "#988468", "#b8a484", "#d4c4a4"], latch: ["#2e2620", "#4c4032", "#6c5a46", "#8c785c", "#aa9676", "#c8b698"], rime: ["#6a3c1c", "#96602c", "#c48c40", "#e6b45c", "#f8d88c", "#fff4cc"] }[OF];
R.shade = ["#05040c8c", "#05040c8c", "#05040c8c", "#05040c8c", "#05040c8c", "#05040c8c"];
function all(n, kind, more) { for (var i = 0; i < n; i++) { var o = { kind: kind, k: n > 1 ? i / (n - 1) : 0, i: i }; for (var j in more) o[j] = more[j]; frames.push(o); } }
function odd(x, y) { return (Math.round(x) + Math.round(y)) % 2 !== 0; }
// every pixel of the cell, for those shapes that a formula gives
function each(p, x0, y0, x1, y1, f) { for (var y = y0; y <= y1; y++) for (var x = x0; x <= x1; x++) { var k = f(x, y); if (k !== null && k !== undefined && k >= 0) p.set(x, y, "mag", k); } }

// the days he waited, in a ring: four strokes and one across, over and over
function seal(p, r, flat, turn, lit) {
  var n = Math.max(4, Math.floor(r / 10)), g, i, m = Math.ceil(r) + 2;
  each(p, -m, -Math.ceil(m * flat) - 1, m, Math.ceil(m * flat) + 1, function (x, y) {
    var a = Math.atan2(y / flat, x), slim = Math.sqrt(Math.cos(a) * Math.cos(a) + Math.sin(a) * Math.sin(a) * flat * flat), d = (Math.sqrt(x * x + y * y / flat / flat) - r) * (flat < 1 ? slim : 1), e = (Math.sqrt(x * x + y * y / flat / flat) - r * 0.7) * (flat < 1 ? slim : 1);
    if (Math.abs(d) < 1.1) return lit; if (d > 0 && d < 2.2 && odd(x, y)) return lit - 2;
    return Math.abs(e) < 0.6 && ((a - turn) * n / PI / 2 + 20) % 1 < 0.86 ? lit - 1 : null; });
  function to(a, k) { return [Math.cos(a) * r * k, Math.sin(a) * r * k * flat]; }
  for (g = 0; g < n; g++) { var from = turn + g * 2 * PI / n, w = PI / n * 1.15;
    for (i = 0; i < 4; i++) p.line([to(from + w * i / 3, 0.76), to(from + w * i / 3 + 0.02, 0.93)], "mag", lit - (i + g) % 2);
    p.line([to(from - w * 0.2, 0.8), to(from + w * 1.2, 0.9)], "mag", lit); }
}
// a stroke through the air: whole and bright at first, then it breaks up from its beginning. u: 0..1 through it
function stroke(p, r, wide, from, to, u) {
  var head = Math.min(1, u * 2.6 + 0.25), tail = Math.max(0, u - 0.3) * 1.35;
  each(p, -r - 2, -r - 2, r + 2, r + 2, function (x, y) {
    var q = Math.sqrt(x * x + y * y), v = (Math.atan2(y, x) - from) / (to - from); if (q > r || q < r - wide || v < 0 || v > head || v < tail * 0.8) return null;
    var fat = wide * Math.pow(Math.sin(PI * clamp(v / head, 0, 1)), 0.6), in_ = r - q; if (in_ > fat) return null;
    var band = Math.floor(in_ / 3), torn = hash(band, 7) * 0.45; if (v < tail + torn * (0.35 + u)) return null; // it was drawn with bristles
    var k = in_ < 2 ? 5 : in_ < fat * 0.3 ? 4 : in_ < fat * 0.6 ? 2 : 1; if (in_ > fat * 0.8 && odd(x, y)) return null;
    if (OF === "rime" && in_ > 5 && ((v * 26 + in_ * 0.13) % 1) < 0.18) k += 2; // the veins of her wing in it
    return k - Math.floor(u * 2.2); });
}
function keyShape(p, step) { // it points along x
  p.keep = true;
  p.body(-10, 0, 6, 5.4, 0, "mag", 0, function (u, v) { var d = u * u + v * v; return d < 0.22 ? null : d > 0.6 && u + v > 0.3 ? step - 2 : step; });
  p.limb([[-5, 0, 1.3], [12, 0, 1.3]], "mag", 0); p.line([[-4, -1], [12, -1]], "mag", step); p.line([[-4, 0], [13, 0]], "mag", step - 1);
  [[6, 5], [9, 4], [12, 5]].forEach(function (t) { p.line([[t[0], 0], [t[0], t[1]]], "mag", step); p.line([[t[0] + 1, 0], [t[0] + 1, t[1]]], "mag", step - 2); });
  p.dot(-13, -2, "mag", 5); p.dot(-4, 0, "mag", 5);
}
var DRAW = {
  // one piece of a ring of light on its way out; o.s: how far it has faded
  wave: function (p, o) {
    var a = Math.floor(o.i / 3) / WAYS * 2 * PI, s = o.i % 3, q = turned(a, 0, 0, 0, 0), i, w = 13 - s * 2.5;
    if (OF === "rime") { // scalloped like the hem of her wing, with every other an eye
      q.keep = true; for (i = -w; i <= w; i += 0.5) { var bend = 3 * Math.abs(Math.cos(i / 13 * PI)) - i * i * 0.012; q.dot(bend, i, "mag", 5 - s); q.dot(bend - 1, i, "mag", 4 - s); if (Math.round(i) % 2) q.dot(bend - 3, i, "mag", 2 - s); } if (!(Math.floor(o.i / 3) % 2)) q.body(-9, 0, 4.6 - s, 4.6 - s, 0, "mag", 0, function (u, v) { var d = u * u + v * v; return d > 0.55 ? 4 - s : d < 0.12 ? 5 - s : 1; });
      p.stamp(q); return; }
    for (i = -w; i <= w; i += 0.5) { var bow = -i * i * 0.022, e = Math.abs(i) / w; q.dot(bow, i, "mag", 5 - s - (e > 0.6 ? 2 : 0)); q.dot(bow - 1, i, "mag", 4 - s - (e > 0.6 ? 2 : 0)); if (e < 0.75) { q.dot(bow - 2, i, "mag", 3 - s); q.dot(bow - 3, i, "mag", 1 - s); } }
    if (OF === "tock") [-6, -2, 2, 6].forEach(function (y) { q.line([[-4, y], [-9 + s * 2, y + 1]], "mag", 3 - s); });
    else { q.body(-6, 0, 2.6, 2.6, 0, "mag", 0, function () { return 3 - s; }); q.line([[-8, 0], [-13 + s * 2, 0]], "mag", 2 - s); }
    p.stamp(q); },
  spark: function (p, o) { var a = Math.floor(o.i / 3) / WAYS * 2 * PI, s = o.i % 3, l = [15, 10, 5][s], c = Math.cos(a), n = Math.sin(a);
    p.line([[-c * l, -n * l], [-c * l * 0.5, -n * l * 0.5]], "mag", 2 - s); p.line([[-c * l * 0.5, -n * l * 0.5], [0, 0]], "mag", 4 - s); if (s < 2) { p.dot(0, 0, "mag", 5); p.dot(1, 0, "mag", 4 - s); p.dot(0, 1, "mag", 4 - s); } else p.dot(0, 0, "mag", 4); },
  star: function (p, o) { var s = [8, 19, 26, 21, 12, 5][o.i];
    each(p, -s, -s, s, s, function (x, y) { var X = Math.abs(x), Y = Math.abs(y), d = X * Y, far = Math.max(X, Y); return d <= 0 && far <= s ? (far > s * 0.75 ? 3 : 5) : d < s * 0.35 && far < s * 0.55 ? 4 : d < s * 0.9 && far < s * 0.4 ? 2 : null; });
    if (o.i < 4) [[1, 1], [-1, 1], [1, -1], [-1, -1]].forEach(function (d) { p.line([[d[0] * s * 0.3, d[1] * s * 0.3], [d[0] * s * 0.48, d[1] * s * 0.48]], "mag", 3); }); },
  mote: function (p, o) { p.dot(0, 0, "mag", [5, 5, 4, 3][o.i]); if (o.i < 3) [[1, 0], [-1, 0], [0, 1], [0, -1]].forEach(function (d) { p.dot(d[0], d[1], "mag", 3 - o.i); if (o.i === 0) p.dot(d[0] * 2, d[1] * 2, "mag", 1); }); },
  // a cloud along the floor, lit by the room: it swells, opens and falls apart
  puff: function (p, o) { var r = 4 + 9 * Math.pow(o.k, 0.6), i;
    for (i = 0; i < 6; i++) { var a = i / 6 * 2 * PI + 0.4, far = r * 0.55; p.body(Math.cos(a) * far * 1.25, -r * 0.55 + Math.sin(a) * far * 0.7, r * (0.62 - 0.25 * o.k * hash(i, 3)), r * (0.5 - 0.22 * o.k * hash(i, 4)), 0, "dust", 0, function (u, v, k) { return k + 1; }); }
    if (o.k > 0.3) for (i = 0; i < p.r.length; i++) if (p.r[i]) { var x = i % W, y = Math.floor(i / W); if (o.k > 0.75 ? (x + y) % 2 || y % 2 : (x + y * 2) % 5 === 0 || o.k > 0.5 && (x + y) % 2) p.r[i] = undefined; } },
  shadow: function (p, o) { var w = 62 - 34 * o.k, h = 5; for (var y = -h; y <= h; y++) for (var x = -Math.ceil(w); x <= w; x++) { var d = x * x / (w * w) + y * y / (h * h); if (d < 0.6 || d < 1 && odd(x, y)) p.set(x, y, "shade", 0); } },
  arc: function (p, o) { if (OF === "latch") stroke(p, 103, 26, -1.5, 0.55, o.k); else stroke(p, 112, 36, -1.8, 0.7, o.k); },

  // Tock's
  target: function (p, o) { if (OF === "tock") seal(p, 92 - 34 * o.k, 0.2, o.k * 2.2, 2 + Math.round(o.k * 1.5));
    else { var r = 86 - 38 * o.k, i; seal2(p, r, o); } },
  locked: function (p, o) { seal(p, 58, 0.2, 2.2, 5 - o.i); if (o.i < 2) for (var i = 0; i < 12; i++) { var x = -52 + i * 9.5; p.line([[x, -2], [x, -8 - 14 * hash(i, 4) * (2 - o.i)]], "mag", 3 - o.i); } },
  toll: function (p, o) { seal(p, 50 + 75 * o.k, 0.2, o.k * 0.5, 5 - Math.round(o.k * 3)); },
  circle: function (p, o) { seal(p, 40 + 50 * Math.pow(o.k, 0.5), 1, o.k * 1.9, 2 + Math.round(o.k * 1.6)); },
  lock: function (p, o) { seal(p, 34 - 12 * o.k, 1, o.k * 3, 2 + Math.round(o.k * 2)); },
  key: function (p, o) { var q = turned(o.i / WAYS * 2 * PI, 0, 0, 0, 0); keyShape(q, 5); p.stamp(q); },
  flying: function (p, o) { var a = o.i / WAYS * 2 * PI, q = turned(a, 0, 0, 0, 0), i; // with the light it leaves behind, in strokes
    for (i = 0; i < 7; i++) { var y = (i - 3) * 2, l = 88 - Math.abs(i - 3) * 19 - 16 * hash(i, 2); q.line([[-14, y], [-14 - l * 0.35, y * 0.9]], "mag", 4 - Math.abs(i - 3) * 0.7); q.line([[-14 - l * 0.35, y * 0.9], [-14 - l * 0.7, y * 0.7]], "mag", 2); q.line([[-14 - l * 0.76, y * 0.7], [-14 - l, y * 0.5]], "mag", 1); }
    var k = turned(a, 0, 0, 0, 0); keyShape(k, 5); q.stamp(k); p.stamp(q); },
  tally: function (p, o) { // the days, scratched up out of the floor one after another; it runs to the right
    for (var i = 8; i > -2; i--) { var k = i < 1 ? 1 : Math.pow(1 - i / 9, 1.4), h = Math.round((35 + 9 * Math.sin(i * 2.1 + o.k * 5 * PI / 3 * 1.2)) * k), x = 4 - i * 9, lean = hash(i, 2) * 4 - 1; if (h < 3) continue;
      p.limb([[x, 0, 2.4], [x + lean * 0.5, -h * 0.5, 1.8], [x + lean, -h, 0.5]], "mag", 1);
      p.line([[x, 0], [x + lean, -h]], "mag", i < 2 ? 5 : i < 5 ? 4 : 3); p.line([[x + 1, 0], [x + 1 + lean * 0.6, -h * 0.6]], "mag", i < 3 ? 5 : 3);
      p.dot(x + lean + 2, -h - 3 - (o.i + i) % 4, "mag", 3); p.dot(x - 3, -h * 0.6 - (o.i * 2 + i) % 5, "mag", 2); }
    p.line([[-38, -5], [9, -25]], "mag", 4); p.line([[-38, -4], [9, -24]], "mag", 3);
    p.limb([[-70, 0, 0.8], [0, -1, 2], [14, 0, 0.8]], "mag", -1); },
  aim: function (p, o) { p.limb([[0, -2, 0.6], [0, 2, 0.6]], "mag", -2); p.limb([[-2, 0, 0.6], [2, 0, 0.6]], "mag", -2); if (o.i) p.dot(0, 0, "mag", 5); },
  wisp: function (p, o) { var r = [6, 5, 3.4, 2][o.i]; p.body(0, 0, r * 1.3, r, 0, "mag", 0, function (u, v) { var d = u * u + v * v; return d > 0.6 && odd(u * r * 1.3, v * r) ? null : d < 0.25 ? 3 - o.i : 1; }); },

  // Latch's: light round the edges of a door that is about to open, and what falls out of it (both for a door in the floor)
  crack: function (p, o) { var l = 20 + 28 * Math.floor(o.i / 2) / 4, f = o.i % 2; each(p, -Math.ceil(l), -2, Math.ceil(l), 1, function (x, y) { var e = Math.abs(x) / l; return (y === 0 || y === -1 ? 5 : 3) - (e > 0.8 ? 2 : 0) - f; });
    for (var x = -l + 3; x < l - 2; x += 5) { var h = (4 + 16 * hash(Math.round(x), 3 + f)) * (0.4 + 0.15 * Math.floor(o.i / 2)) * (1 - 0.5 * Math.abs(x) / l); p.line([[x, -3], [x * 1.08, -3 - h]], "mag", 3); p.line([[x * 1.08, -3 - h], [x * 1.14, -5 - h * 1.6]], "mag", 1); } },
  beam: function (p, o) { var long = 230 * (1 - 0.35 * o.k);
    each(p, -84, -Math.ceil(long), 84, -1, function (x, y) { var t = -y / long, w = 44 + 36 * t, u = x / w; if (Math.abs(u) > 1) return null;
      var ray = hash(Math.floor((u + 1) * 7), 5 + Math.floor(o.i / 2)), reach = 0.45 + 0.55 * ray; if (t > reach) return null;
      var k = 2.1 - 1.7 * t / reach - o.k * 2.4 - Math.abs(u) * 0.8 + (ray > 0.6 ? 0.8 : 0), low = Math.floor(k); if (k - low > 0.5 && odd(x, y)) low++; // one step into the next, chequered
      return low < 0 ? null : low === 0 && !odd(x, y) ? null : low; });
    for (var i = 0; i < 14; i++) { var t = (hash(i, 1) * 0.7 + o.k * 0.4) % 1, x = (hash(i, 2) * 2 - 1) * (40 + 30 * t); p.dot(x, -t * long, "mag", 4 - Math.round(o.k * 3)); p.dot(x, -t * long - 1, "mag", 2); } }
};
// where Rime comes down: an eye opening on the floor
function seal2(p, r, o) {
  var lit = 2 + Math.round(o.k * 2), i, n = 18;
  each(p, -Math.ceil(r) - 1, -10, Math.ceil(r) + 1, 10, function (x, y) { var d = Math.sqrt(x * x / r / r + y * y / 64); return Math.abs(d - 1) < 0.022 + 0.1 * Math.abs(y) / 8 ? lit : d < 1 && d > 0.8 && odd(x, y) && y % 2 === 0 ? lit - 2 : null; });
  each(p, -30, -6, 30, 6, function (x, y) { var d = x * x / 780 / (0.3 + o.k * 0.7) + y * y / 24; return d > 1 ? null : d > 0.62 ? lit + 1 : d < 0.12 ? 5 : d > 0.5 ? null : lit - 1; });
  for (i = 0; i < n; i++) { var a = i / n * 2 * PI + 0.1, c = Math.cos(a), s = Math.sin(a), h = 3 + 9 * o.k * (0.5 + hash(i, 4)); p.line([[c * r, s * 8], [c * r * 0.86, s * 6.6]], "mag", lit); if (s > -0.5) p.line([[c * r, s * 8], [c * r - c * 2, s * 8 - h]], "mag", lit + (i % 2)); }
}
function pose(o) { var p = new Part(); p.keep = true; DRAW[o.kind](p, o); if (!p.r.some(Boolean)) p.dot(0, 0, "mag", 0); return { light: p }; } // LibreSprite packs no empty picture
all(WAYS * 3, "wave"); all(WAYS * 3, "spark"); all(6, "star"); all(4, "mote"); all(6, "puff"); all(5, "shadow");
if (OF !== "tock") all(8, "arc");
if (OF === "tock") { all(14, "target"); all(3, "locked"); all(9, "toll"); all(20, "circle"); all(12, "lock"); all(WAYS, "key"); all(WAYS, "flying"); all(6, "tally"); all(2, "aim"); all(4, "wisp"); }
if (OF === "latch") { all(10, "crack"); all(7, "beam"); }
if (OF === "rime") all(10, "target");
draw(frames, pose);

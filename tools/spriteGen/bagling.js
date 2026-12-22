// The bagling. Hangs by its neck, which is on the origin; faces right.
R.twig = ["#1c1220", "#40282c", "#6e4838", "#9c7048", "#c89c64", "#f0d098"];
R.gray = ["#1a1a2a", "#343848", "#585e68", "#848a88", "#b2b6a4", "#dedcc0"];
R.leaf = ["#1c2c2c", "#37522e", "#5e8034", "#92b044", "#c8d870", "#f4f6b0"];
R.silk = ["#3c4058", "#646c80", "#949ca4", "#c0c4bc", "#e6e6d4", "#ffffff"];
R.skin = ["#4c2438", "#844c50", "#bc7e6c", "#e4b090", "#f8d8b4", "#fff4dc"];
R.mask = ["#583040", "#946058", "#cc9c7c", "#ecc8a0", "#fbe8c8", "#fffaec"];
R.mark = ["#28121c", "#421e28", "#643234", "#844a40", "#a46a50", "#c89070"];
R.eye = ["#0c0818", "#1a1230", "#30244e", "#504078", "#8478b0", "#ffffff"];

function width(t) { return 7 + 11 * Math.sin(Math.min(1, t * 1.9) * PI / 2) - Math.max(0, t - 0.75) * 34; }
var bags = {};
function bag(swell) { // twigs, bark and leaves laid like roof tiles, the lowest first
  if (bags[swell]) return bags[swell];
  var all = new Part(), rows = 7;
  for (var row = rows; row >= 0; row--) {
    var t0 = row / rows * 0.76, n = row === 0 ? 5 : 6, ids = [];
    for (var j = 0; j <= n; j++) ids.push(j);
    ids.sort(function (a, b) { return Math.abs(b - n / 2) - Math.abs(a - n / 2); }); // the sides first, the middle on top
    ids.forEach(function (j) {
      var id = row * 17 + j, u = clamp((j + (row % 2) * 0.5 - 0.25 + (hash(id, 1) - 0.5) * 0.5) / n * 2 - 1, -1, 1), p = new Part();
      var w0 = width(t0) + swell, t1 = Math.min(1, t0 + 0.24 + 0.08 * hash(id, 2)), w1 = width(t1) + swell * 1.6;
      var a = [u * w0 * 0.86, t0 * 56 - u * u * 2], z = [u * w1 * 1.05 + u * 4, t1 * 56 + (hash(id, 4) - 0.4) * 5], kind = hash(id, 5);
      var dim = (u > 0.35 ? 1 : 0) + (row > 5 ? 1 : 0) - (hash(id, 6) > 0.75 ? 1 : 0), m = [(a[0] + z[0]) / 2, (a[1] + z[1]) / 2], rot = Math.atan2(z[1] - a[1], z[0] - a[0]);
      if (kind < 0.17) p.body(m[0], m[1], 10, 4.4, rot, "gray", 0.15, function (u, v, k) { return Math.abs((v + 1.2) % 0.62 - 0.3) < 0.1 ? k - 1 - dim : k - dim; });
      else if (kind < 0.36) p.body(m[0] + u, m[1] + 1, 10, 3.8, rot + 0.1, "leaf", 0.35, function (u, v, k) { return Math.abs(v) < 0.14 ? 4 - dim : k - dim; });
      else { var r = 1.7 + 1.1 * hash(id, 7), ramp = hash(id, 8) > 0.4 ? "twig" : "gray"; p.limb([[a[0], a[1], r], [z[0], z[1], r * 0.85]], ramp, dim); p.body(z[0], z[1], r * 0.8, r * 0.7, 0, "twig", 0, function () { return 4 - dim; }); }
      all.stamp(p.ink());
    });
  }
  return bags[swell] = all;
}
// swell: the bag breathing; out: its head is out; roll: the head tilted; look: "wide" or "dazed"; fling: 0..1, feelers
// and arm thrown up as it falls; t: 0..1 through its swaying
function pose(o) {
  var L = { bag: bag(o.swell || 0) }, silk = L.silk = new Part(), i;
  if (!o.out) { // drawn shut with silk, gathered where the thread holds it
    silk.body(0, 3, 9 + (o.swell || 0) * 0.5, 8.4, 0, "silk", 0, function (u, v, k) { if (v < -0.2 && Math.abs(u) > 0.5 - v * 0.25) return null; return Math.abs((u * (3.2 + v) + 9.25) % 1 - 0.5) < 0.17 ? k - 1 : k; });
    silk.limb([[0, -7, 1.2], [0, -3, 2.6]], "silk", 0); silk.ink(); silk.line([[-3, -3], [3, -3]], "twig", 3); silk.line([[-3, -2], [3, -2]], "twig", 2);
    return L;
  }
  silk.body(0, 2, 10.5, 5, 0, "silk", 0, function (u, v, k) { return Math.abs((u * 3.2 + 9.25) % 1 - 0.5) < 0.17 ? k - 1 : k; }); silk.ink();
  var roll = o.roll || 0, body = L.body = new Part(), f = o.fling || 0, s = o.t == null ? 0 : wave(o.t);
  body.body(1, -2, 8.4, 5.6, 0, "skin", 0, function (u, v, k) { return Math.abs(v - 0.2) < 0.12 ? k - 1 : k; }); body.ink();
  function part() { return new Part().turn(roll, 1, -5); }
  var feel = L.feelers = part(); // like a moth's, combed
  [[-1, -26, -1, 12, 0], [8, -26, 1, 8, 1]].forEach(function (a) {
    var last = null;
    for (var q = 0; q <= 8; q++) {
      var t = q / 8, x = a[0] + a[2] * t * a[3], y = a[1] - Math.sin(t * (2.5 - f)) * (7 + f * 3) + s * t * 2;
      if (last) feel.limb([[last[0], last[1], 1.1], [x, y, 0.9]], "mark", a[4] - 2);
      if (q > 1) feel.line([[x, y + 1], [x + a[2], y + 1 + 3.4 * Math.sin(t * PI)]], "silk", 3 - a[4]);
      last = [x, y];
    }
  }); feel.ink(true);
  var head = L.head = part(); // a pale mask, broad over the brow, with a small chin
  head.body(3.4, -16, 13, 10.8, PI / 2, "mask", 0.24, function (u, v, k) {
    var side = -v + 0.22, fork = Math.abs(side - 0.3) - (u + 0.5) * 0.75; // the seam every caterpillar has, splitting over the brow
    if (u < -0.44 && Math.abs(side - 0.3) < 0.07 || u >= -0.5 && u < -0.02 && Math.abs(fork) < 0.08) return ["mark", 2];
    if (side < -0.52 && u > -0.75 && u < 0.35) return ["mark", 2 + (u < -0.3 ? 1 : 0)];
    return u > 0.55 ? Math.min(k, 2) : k;
  }); head.ink();
  [[-4.5, -7.4], [-2.6, -5.6], [11, -6.4]].forEach(function (q) { head.dot(q[0], q[1], "mark", 2); });
  head.line([[5, -5.6], [7, -5.6]], "mark", 1);
  if (o.look === "wide") head.body(6, -5.6, 1.6, 1.8, 0, "mark", 0, function () { return 0; });
  var eyes = L.eyes = part(); eyes.keep = true;
  [[0.4, -13, 3.6, 4.3], [9.4, -13, 2.6, 4]].forEach(function (e, n) {
    eyes.body(e[0], e[1], e[2] + 0.9, e[3] + 0.9, 0, "mask", 0, function (u, v) { return v > 0 ? 1 : 2; });
    eyes.body(e[0], e[1], e[2], e[3], 0, "eye", 0, function (u, v) { if (o.look === "dazed" && v < -0.25 + (n ? 0.45 : -0.45) * u) return ["mask", v > -0.5 ? 0 : 2]; return v > 0.45 ? 3 : v > 0 ? 1 : 0; });
    if (o.look === "dazed") { var c = o.t * 2 * PI + n * 2; eyes.dot(e[0] + Math.cos(c) * 1.4, e[1] + 1.3 + Math.sin(c) * 1.3, "eye", 5); }
    else { eyes.dot(e[0] - 1, e[1] - 2, "eye", 5); eyes.dot(e[0], e[1] - 2, "eye", 5); eyes.dot(e[0] - 1, e[1] - 1, "eye", 5); eyes.dot(e[0] + 1, e[1] + 1, "eye", 4); }
  });
  var arm = L.arm = new Part(), ax = 25 - f * 3, ay = 1 - f * 15 + s * 1.5; // brown, with one pale hook
  arm.limb([[6, -1, 2.9], [17, 6 - f * 8 + s, 2.3]], "mark", -2); arm.limb([[17, 6 - f * 8 + s, 2.2], [ax, ay, 1.5]], "mark", -2); arm.limb([[ax, ay, 1.5], [ax + 4, ay - 0.5, 1.1], [ax + 5, ay + 3.5, 0.7]], "mask", -1); arm.ink();
  return L;
}
var frames = [{}, { swell: 0.5 }, { swell: 1 }, { swell: 0.5 }, { out: true, fling: 1, look: "wide", roll: -0.12 }];
for (var i = 0; i < 6; i++) frames.push({ out: true, look: "dazed", t: i / 6, roll: 0.16 + 0.22 * wave(i / 6) });
draw(frames, pose);

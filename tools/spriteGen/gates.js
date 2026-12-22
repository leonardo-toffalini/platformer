// The things that stand in one place: the way down (grown shut, then open), the tied door, Tock's broom and stool, a plain
// board, and two pieces of a curtain of threads. The ground is at the origin.
function hole(p, r, high, steps) { // a hollow with a pointed arch
  for (var y = -high; y <= 2; y++) for (var x = -r; x <= r; x++) {
    var u = x / r; if (y < -high + r * (1 - Math.sqrt(Math.max(0, 1 - u * u)))) continue;
    var s = steps && y > -34 && Math.abs(x) < r - 4 + y * 0.35;
    p.set(x, y, "bark", s && (y + 60) % 9 < 2 ? 2 : s && (y + 60) % 9 < 6 ? 1 : 0);
  }
}
function arch(p, r, high, thick, ramp) {
  for (var k = 0; k < 3; k++) { var q = [];
    for (var i = 0; i <= 26; i++) { var a = PI * i / 26, w = r + 3 + k * thick * 0.8 + Math.sin(i * 0.9 + k * 2) * 1.6; q.push([-Math.cos(a) * w, 5 - (high + 4 + k * thick * 0.8) * Math.min(1, Math.sin(a) * 1.22), thick * (0.75 + 0.3 * Math.abs(Math.cos(a)))]); }
    p.limb(q, ramp, k === 2 ? 1 : 0);
  }
  [-1, 1].forEach(function (d) { p.limb([[d * (r + 5), -12, thick], [d * (r + 14), -3, thick * 0.7], [d * (r + 24), 5, 2]], ramp, d > 0 ? 1 : 0); });
}
function moss(p, r, high) { for (var i = 0; i < 26; i++) { var a = PI * (0.18 + 0.5 * i / 26), w = r + 9; p.leaf(-Math.cos(a) * w, 1 - (high + 12) * Math.min(1, Math.sin(a) * 1.22), PI / 2 + (hash(i, 3) - 0.5), 6 + hash(i, 1) * 5, 1.5, "oak", i % 2); } }
var THINGS = [
  function (L) { // sealed
    var h = L.hole = new Part(), w = L.wood = new Part(), i; hole(h, 44, 112); arch(w, 44, 112, 6, "bark"); w.ink(true);
    for (i = 0; i < 9; i++) { var p = new Part(), y0 = -12 - hash(i, 1) * 90, y1 = -8 - hash(i, 2) * 92, q = []; for (var j = 0; j <= 14; j++) { var t = j / 14; q.push([-46 + 92 * t, y0 + (y1 - y0) * t + Math.sin(t * 6 + i) * 8, 4 - hash(i, 5) * 1.6]); } p.limb(q, i % 3 ? "bark" : "grey", i < 4 ? 2 : i < 7 ? 1 : 0); p.ink(); w.stamp(p); }
    var m = L.reed = new Part(); moss(m, 44, 112); m.ink(true);
  },
  function (L) { var h = L.hole = new Part(), w = L.wood = new Part(), m = L.reed = new Part(); hole(h, 30, 86, true); arch(w, 30, 86, 5, "bark"); w.ink(true); moss(m, 30, 86); m.ink(true); },
  function (L) { // a round planked door, wound shut with reeds
    var h = L.hole = new Part(), w = L.wood = new Part(), r = L.reed = new Part(), i, j, k; h.keep = true;
    h.body(0, -57, 57, 57, 0, "bark", 0, function (u, v) {
      var x = u * 57, y = v * 57, n = Math.floor((x + 80) / 15), e = (x + 80) % 15, g = Math.sin(e * 1.3 + Math.sin(y * 0.06 + n * 2) * 2.2 + n);
      return e < 1.2 ? 0 : clamp((e < 2.6 ? 3 : 2) + (g > 0.7 ? -1 : g < -0.85 ? 1 : 0) - (u * u + v * v > 0.8 ? 1 : 0) + (v < -0.5 && u < 0.2 ? 1 : 0), 0, 5);
    });
    var ring = []; for (i = 0; i <= 40; i++) { var a = PI * (-0.1 + 1.2 * i / 40); ring.push([-Math.cos(a) * 60, Math.min(4, -57 - Math.sin(a) * 60), 5.5 + Math.sin(i * 1.3)]); } w.limb(ring, "grey", 0); w.ink(true);
    [[28, -24], [-33, 26], [-6, 2], [12, -10]].forEach(function (q, n) { for (k = 0; k < 2; k++) { var p = new Part(), l = []; for (j = 0; j <= 12; j++) l.push([-59 + 118 * j / 12, -57 + q[0] + (q[1] - q[0]) * j / 12 + Math.sin(j / 12 * PI) * 4 + k * 5, 2.3]); p.limb(l, "reed", k); p.ink(true); r.stamp(p); } });
    [[-7, -5, 0.5], [7, -5, -0.5], [-4, 7, 1.9], [6, 7, 1.2]].forEach(function (q, n) { var p = new Part(), l = []; for (j = 0; j <= 12; j++) { a = j / 12 * 2 * PI; l.push([q[0] + Math.cos(a) * 9, -57 + q[1] + Math.sin(a) * 6, 2.2]); } p.limb(l, "reed", n > 1 ? 1 : 0); p.ink(true); r.stamp(p); }); // the clumsy knot
    var e = new Part(); e.limb([[4, -48, 2], [10, -34, 1.6], [7, -22, 0.7]], "reed", 0); e.limb([[-3, -48, 2], [-9, -36, 1.4], [-14, -30, 0.7]], "reed", 1); e.ink(true); r.stamp(e);
  },
  function (L) { // Tock's broom against the wall, and a stool far too small for him
    var w = L.wood = new Part(), r = L.reed = new Part(), i;
    w.limb([[-26, -12, 1.7], [-46, -96, 1.5]], "grey", 0); w.limb([[18, 2, 1.8], [20, -15, 1.6]], "bark", 1); w.limb([[33, 2, 1.8], [31, -15, 1.6]], "bark", 1); w.limb([[25, 2, 1.7], [25, -15, 1.6]], "bark", 0);
    w.body(25.5, -17, 13, 3.6, 0, "bark", 0, function (u, v, k) { return v < 0 ? (Math.abs(Math.sqrt(u * u + v * v * 3) - 0.55) < 0.1 ? 3 : 4) : 2; }); w.ink(true);
    for (i = -7; i <= 7; i++) r.limb([[-25 + i * 0.35, -20, 1.2], [-24 + i * 1.7, 2 - Math.abs(i) * 0.4 - hash(i, 2) * 3, 0.6]], "reed", i % 3 === 0 ? 1 : i % 3 === 1 ? 0 : 2);
    r.limb([[-29, -17, 1.5], [-21, -18.5, 1.5]], "bark", 0); r.limb([[-29, -13, 1.2], [-20, -14.5, 1.2]], "bark", 0); r.ink(true);
  },
  function (L) { // a plain board on a stake
    var w = L.wood = new Part(), r = L.reed = new Part(), k; w.limb([[0, 6, 3.4], [0.5, -26, 3]], "grey", 0); w.ink(true);
    for (k = 0; k < 2; k++) { var p = new Part(); for (var y = 0; y < 14; y++) for (var x = -24 + k * 2; x < 25 - k * 3; x++) p.set(x + Math.floor(hash(y >> 2, k) * 2), -48 + k * 15 + y, "bark", y === 0 ? 4 : y === 13 ? 1 : Math.sin(y * 1.1 + Math.sin(x * 0.12 + k) * 1.5) > 0.6 ? 2 : 3); p.ink(true); w.stamp(p); }
    for (k = 0; k < 7; k++) if (k !== 4) { w.set(-17 + k * 5, -43, "bark", 0); w.set(-16 + k * 5, -41, "bark", 0); w.set(-15 + k * 5, -40, "bark", 0); } for (k = 0; k < 5; k++) { w.set(-15 + k * 5, -26, "bark", 0); w.set(-14 + k * 5, -25, "bark", 0); }
    for (k = 0; k < 9; k++) r.leaf(-22 + k * 3, -48, PI / 2 + (hash(k, 2) - 0.5), 4 + hash(k, 4) * 4, 1.2, "oak", k % 2); r.ink(true);
  }, threads(0), threads(1)
];
function threads(n) { return function (L) { // one cell of it, each strand the same all the way down, so that cells join
  var r = L.reed = new Part(); for (var x = -16; x < 16; x++) { var h = hash(x, 3 + n * 7); if (h < 0.35) continue; for (var y = -32; y < 0; y++) r.set(x, y, "pale", (h > 0.85 ? 4 : h > 0.6 ? 3 : 1) + (Math.sin(y / 32 * 2 * PI + x * 1.7) > 0.6 ? 1 : 0)); }
}; }
draw(THINGS, function (f) { var L = {}; f(L); return L; });

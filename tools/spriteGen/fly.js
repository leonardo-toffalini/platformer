// The bog fly. Faces right, its body's middle on the origin; settled, its feet are 12 px below that.
R.chitin = ["#17122c", "#2b2650", "#484676", "#6e72a4", "#a6b0d4", "#eef0ff"];
R.jade = ["#0f3040", "#1c5a5c", "#2f8c76", "#5cc494", "#aeeeb8", "#f4ffe2"];
R.amber = ["#4e142c", "#9c301e", "#e06a1e", "#ffa636", "#ffd87a", "#fffbe0"];
R.leg = ["#17122c", "#352c50", "#5c5078", "#8c7e9c", "#b8a8b8", "#e0d4d4"];
R.wing = ["#6a78b440", "#8ca0dc5c", "#b4c8f47c", "#8c9cdcb0", "#c8d8ffc0", "#f0f6ffe0"];

// wing: its angle in radians; ghost: where it was just before; tilt: the body turned, nose down; sag: its tail hanging;
// legs: dangle (with swing), curl, back, stand or rub (t: 0..1), and by, 0..1, how far they are on their way to other ones (to); breath: settled, its tail pulsing
function pose(o) {
  var L = {}, sag = o.sag || 0, sw = o.swing || 0;
  function part() { return new Part().turn(o.tilt || 0, 0, 0); }
  function leg(p, hip, knee, foot, step) { p.line([hip, knee], "leg", step + 1); p.line([knee, foot], "leg", step); if (o.legs !== "curl") p.line([foot, [foot[0] + 1, foot[1]]], "leg", step); }
  var far = L.legsFar = part(), near = L.legsNear = part();
  if (o.legs === "curl") { leg(near, [-1, 5], [-4, 8], [1, 9], 2); leg(near, [2, 5], [1, 9], [5, 9], 2); leg(near, [5, 5], [8, 8], [5, 10], 2); }
  else {
    var d = sag * 1.5, k = o.t == null ? 0 : wave(o.t) * 2, LEGS = { // hip, knee and foot of each, the far ones first
      dangle: [[[0, 4], [-3, 7], [-5 - sw, 11 + d]], [[3, 4], [2, 8], [2 - sw, 12 + d]], [[6, 4], [10, 7], [10 - sw, 11 + d]], [[-1, 4], [-6, 7], [-9 + sw, 11 + d]], [[2, 4], [-1, 9], [-2 + sw, 13 + d]], [[5, 5], [7, 9], [7 + sw, 13 + d]]],
      back: [[[0, 5], [-5, 8], [-11, 10]], [[4, 5], [0, 9], [-6, 12]], [[5, 6], [5, 9], [0, 12]], [[-2, 5], [-7, 7], [-14, 8]], [[2, 5], [-2, 9], [-9, 11]], [[5, 6], [5, 9], [0, 12]]],
      stand: [[[0, 4], [-4, 5], [-7, 12]], [[3, 4], [4, 7], [2, 12]], [[6, 4], [11, 6], [12, 12]], [[-1, 4], [-8, 4], [-11, 12]], [[2, 5], [-1, 6], [-3, 12]], [[5, 5], [8, 6], [8, 12]]],
      rub: [[[0, 4], [-4, 5], [-7, 12]], [[3, 4], [4, 7], [2, 12]], [[6, 5], [12, 11], [17, 9 - k]], [[-1, 4], [-8, 4], [-11, 12]], [[2, 5], [-1, 6], [-3, 12]], [[5, 5], [11, 12], [17, 9 + k]]] };
    var a = LEGS[o.legs || "dangle"], b = LEGS[o.to || o.legs || "dangle"], w = o.by || 0; // by: how far they have come from there to there
    a.forEach(function (q, i) {
      var p = q.map(function (v, m) { return [v[0] + (b[i][m][0] - v[0]) * w, v[1] + (b[i][m][1] - v[1]) * w]; });
      leg(i < 3 ? far : near, p[0], p[1], p[2], i < 3 ? 1 : i === 5 && o.legs === "rub" ? 3 : 2);
    });
  }
  var tail = L.abdomen = part(), br = o.breath || 0; // jade bands, thinning toward the tail, with a gloss along the top
  tail.body(-7.5, 2.6 + sag * 1.4, 9, 5.4 + br * 0.5, -0.2 - sag * 0.12, "chitin", -0.28, function (u, v, k) { return (u * 9 + v * v * 1.6 + 20.4) % 4 < 2.5 && u > -0.93 ? ["jade", k + (v < -0.2 ? 1 : 0)] : k; });
  tail.ink();
  tail.line([[-15, 1 + sag * 2], [-17, 0 + sag * 2]], "leg", 2); tail.line([[-14, 6 + sag * 2], [-16, 7 + sag * 2]], "leg", 1);
  var hump = L.thorax = part();
  hump.body(1.4, -1, 6.9, 6.3, 0, "chitin", 0, function (u, v, k, nx, ny) { return Math.abs(v + 0.34 - u * u * 0.3) < 0.09 && Math.abs(u) < 0.7 ? k + 1 : k; });
  hump.ink(); [[-3, -7], [0, -8], [3, -8]].forEach(function (h) { hump.line([[h[0], h[1]], [h[0] - 1, h[1] - 1]], "leg", 3); });
  var head = L.head = part(), nod = o.nod || 0;
  head.limb([[9.5, 6 + nod, 1.2], [10.5, 8.6 + nod, 0.8]], "chitin", 0); head.body(8.6, 2.2 + nod, 4.6, 4.8, 0, "chitin"); head.ink();
  head.line([[10, 10 + nod], [12, 10 + nod]], "leg", 3); head.line([[11, -4 + nod], [14, -6 + nod]], "leg", 3);
  var eye = L.eye = part(); eye.keep = true; // facets in rows, and a glint
  eye.body(10.4, 1.4 + nod, 4, 4.6, -0.15, "amber", 0, function (u, v, k, nx, ny) { if (o.shut) return Math.abs(v) < 0.14 ? 0 : k - 1; return u * u + v * v > 0.86 && ny > -0.6 ? 0 : k + ((Math.round(u * 4) + Math.round(v * 4.6)) % 2 === 0 && k < 4 && k > 0 ? -1 : 0) + (o.glare ? 1 : 0); });
  if (!o.shut) { eye.dot(9, -1 + nod, "amber", 5); eye.dot(10, -1 + nod, "amber", 5); eye.dot(9, 0 + nod, "amber", 5); }
  var wf = L.wingFar = part(), wn = L.wingNear = part(), len = o.len || 20;
  if (o.ghost) { wf.wing(3, -5, o.ghost - 0.35, len - 2, 4, "wing", 3, true); }
  wf.wing(3, -5, o.wing - (o.wide == null ? 0.35 : o.wide), len - 1, 4, "wing", 1, true);
  if (o.ghost) wn.wing(0, -4, o.ghost, len - 1, 4, "wing", 3, true);
  wn.wing(0, -4, o.wing, len, 4.6, "wing", 0, true);
  return L;
}
// libs/fly.lua counts these
var frames = [], up = 1.85, beat = [0, 0.75, 1.35, 0.6], i;
function flap(o) { for (var i = 0; i < 4; i++) { var f = { wing: up + beat[i], ghost: up + beat[(i + 3) % 4], swing: wave(i / 4) }; for (var k in o) f[k] = o[k]; frames.push(f); } }
flap({});
[0.25, 0.5, 0.75, 1].forEach(function (k) { flap({ tilt: 0.22 * k, legs: "dangle", to: "back", by: k, glare: k > 0.4 }); }); // getting ready to dart: nose down, legs back
[0.25, 0.5, 0.75, 1].forEach(function (k) { flap({ sag: k, tilt: -0.12 * k, nod: Math.round(k), shut: k > 0.6 }); }); // tired
frames.push({ wing: 3.0, len: 15, wide: 0.5, legs: "curl", shut: true, sag: 1 });
[2.95, 3.04, 3.12, 3.04].forEach(function (w) { frames.push({ wing: w, legs: "back", tilt: 0.12, glare: true, wide: 0.27 }); });
var rest = { wing: 3.05, len: 19, wide: 0.24, legs: "stand" };
function sit(o) { for (var k in rest) if (!(k in o)) o[k] = rest[k]; frames.push(o); }
for (i = 0; i < 8; i++) sit({ breath: 1 - Math.cos(i * PI / 4) });
for (i = 0; i < 8; i++) sit({ legs: "rub", t: i / 8, nod: wave(i / 8 + 0.1) > 0 ? 1 : 0 });
[0.25, 0.5, 0.75].forEach(function (k) { sit({ to: "rub", by: k }); }); // its front legs come up for that
[2.8, 2.55, 2.3, 2.15].forEach(function (w, i) { sit({ wing: w, wide: [0.3, 0.4, 0.5, 0.5][i], glare: i > 0, nod: i ? -1 : 0 }); }); // its wings go up, and tremble between the last two
[0.25, 0.5, 0.75].forEach(function (k) { sit({ legs: "dangle", to: "stand", by: k, wing: 2.5 + 0.55 * k, wide: 0.35 - 0.11 * k, len: 20 - k }); }); // it folds them as it sits down
draw(frames, pose);

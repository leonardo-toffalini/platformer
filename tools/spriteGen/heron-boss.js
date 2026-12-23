// The heron as the game has her (libs/heron.lua): the concept's bird (heron.js), smaller, with the night sky in her wings, a thin moon on
// her brow and flowers in the moss of her legs. Faces right; the water is at the origin. Only keys: build.py draws what is between them.
Z = 0.68; GRAND = true;
DEF = { lid: 0, crest: 0, blow: 0, gape: 0, dy: 0, dx: 0, tilt: 0, breath: 0 };
SNAP = { fly: 1, spear: 1 };
// every neck has eight joints and every head a place of its own, so that any pose can glide into any other
function even(q) { var out = [], i; for (i = 0; i < 8; i++) { var x = i / 7 * (q.length - 1), k = Math.min(q.length - 2, Math.floor(x)), t = x - k; out.push([mix(q[k][0], q[k + 1][0], t), mix(q[k][1], q[k + 1][1], t), mix(q[k][2], q[k + 1][2], t)]); } return out; }
function key(o) {
  var n = add({}, o), p = turned(o.tilt || 0, 0, -230, o.dx || 0, (o.dy || 0) - (o.breath || 0)), h = o.head, c = h[3] ? h : p.at(h[0], h[1]);
  n.neck = even(o.neck); n.head = [c[0], c[1], h[2] + (h[3] ? 0 : o.tilt || 0), 1];
  function foot(f, x) { f = f || [x, 0]; return [f[0], f[1], f[2] === undefined ? 0.7 : f[2], f[2] === undefined ? 0 : f[3] === undefined ? 1 : f[3]]; }
  n.foot = foot(o.foot, 50); n.foot2 = foot(o.foot2, -58);
  ["wing", "wing2"].forEach(function (w) { if (o[w]) { n[w] = add({ k: 1, s: [128, -352] }, o[w]); } });
  return n;
}
function both(o, g, x, y) { return add(add({}, o), { wing: g, wing2: far(g, x, y) }); }
var S = add({}, S0), T0 = add({ lid: 0 }, tucked);
var spearing = { spear: true, neck: [[0, 0, 26], [-10, -50, 25], [8, -100, 25], [0, -140, 25]], head: [0, -160, -PI / 2, 1] };
var near = { neck: [[142, -326, 50], [214, -366, 44], [262, -330, 35], [240, -262, 28], [196, -216, 26]], head: [160, -192, 1.5, 1], crest: 0.8, tilt: 0.08, dy: 6, blow: -0.4 },
  middle = { neck: [[142, -326, 50], [212, -350, 44], [274, -332, 35], [286, -274, 28], [262, -226, 26]], head: [240, -200, 1.26, 1], crest: 1, tilt: 0.09, dy: 7, blow: -0.5 };
var pierced = { neck: [[142, -326, 50], [214, -330, 44], [282, -334, 34], [336, -338, 28], [366, -340, 26]], head: [396, -342, 0], tilt: 1.3, fly: true, foot: [-150, 190, 3.0], foot2: [-222, 200, 3.0], blow: -1.5, dx: -250, dy: -290 };
var falling = add(add({}, pierced), { crest: -0.1 });
var shut = { e: [40, -400], w: [6, -372], a: [2.9, 2.85, 2.8], k: 1.1 };
var limp = { neck: [[142, -326, 50], [206, -300, 47], [246, -262, 39], [262, -212, 32], [268, -164, 27]], head: [276, -118, 0.95, 1], lid: 0.6, crest: -0.5, tilt: 0.1, dy: 34, blow: 0.1 };
var wide = both({ neck: S0.neck, head: [258, -545, -0.35], tilt: -0.12, dx: -8, crest: 0.6, blow: 0.4 }, UP, 60, -4);
var air = add(add({}, flying), { foot: [70, 22, 1.15], foot2: [-6, 30, 1.25], dy: -30 });
var GATE = { e: [220, -420], w: [330, -440], a: [2.6, 1.5, -0.1], k: 1.05 };
var keys = [
  // calm (2), step (4), still (2): stock-still, the eye shut, the neck drawn long
  stand(0.25), add(stand(0.75), { lid: 0.12 }),
  add(stand(0), { foot: [58, 0], foot2: [-66, 0], dy: 2 }), add(stand(0.25), { foot: [22, 0], foot2: [-20, 40, 1.1], dy: -4, blow: -0.2 }), add(stand(0.5), { foot: [-14, 0], foot2: [44, 0], dy: 2 }), add(stand(0.75), { foot: [40, 44, 1.1], foot2: [0, 0], dy: -4, blow: -0.2 }),
  { neck: [[142, -326, 50], [204, -330, 46], [240, -366, 38], [240, -424, 30], [222, -478, 26], [214, -540, 25]], head: [240, -566, -0.12], lid: 1, crest: -0.2 }, { neck: [[142, -326, 50], [204, -330, 46], [240, -366, 38], [240, -424, 30], [222, -478, 26], [214, -542, 25]], head: [240, -568, -0.14], lid: 1, crest: -0.1 },
  // fold (3), struck (3): near, further, far; tug (2)
  S, T0, add(add({}, tucked), { head: [214, -484, 0.5], tilt: -0.1, dx: -10, crest: 0.6, gape: 0.25 }),
  near, middle, struck,
  // lift (3), slam (2)
  S, add(add({}, S0), { foot: [104, 100, 1.2], tilt: -0.1, dx: -6, blow: 0.2 }), add(add({}, S0), { foot: [132, 182, 0.6], tilt: -0.18, dx: -18, blow: 0.35, crest: 0.4, head: [258, -540, 0.3] }),
  add(add({}, S0), { foot: [138, 0, 0.12], tilt: 0.12, dy: 14, dx: 16, crest: 0.9, blow: -0.5, gape: 0.5 }), add(add({}, S0), { foot: [128, 0, 0.12, 0.6], tilt: 0.03, dy: 4, dx: 6 }),
  // raise (3), sweep (4)
  add(add({}, S0), { wing: BACK }), add(add({}, S0), { wing: UP, tilt: -0.1, dx: -10, blow: 0.3, crest: 0.2 }), add(add({}, S0), { wing: GATE, tilt: -0.08, dx: -8, blow: 0.4, crest: 0.6, head: [258, -540, 0.35] }),
  add(add({}, S0), { wing: { e: [226, -350], w: [330, -286], a: [2.4, 1.6, 0.9], k: 1.24 }, tilt: 0.14, dy: 26, dx: 16, blow: -0.3, crest: 0.8 }), add(add({}, S0), { wing: { e: [180, -300], w: [226, -226], a: [2.6, 2.0, 1.35], k: 1.12 }, tilt: 0.12, dy: 26, dx: 10, blow: -0.9, crest: 0.6 }),
  add(add({}, S0), { wing: { e: [120, -290], w: [96, -216], a: [2.8, 2.45, 1.95], k: 1.1 }, tilt: 0.08, dy: 20, dx: 2, blow: -1.1, crest: 0.4 }), add(add({}, S0), { wing: { e: [60, -310], w: [-20, -250], a: [2.95, 2.8, 2.5], k: 1.05 }, tilt: 0.03, dy: 8, blow: -0.6, crest: 0.2 }),
  // draw up (2), kick (3): one leg folded under her, then out and back
  add(add({}, S0), { foot: [54, 40, 1.2], tilt: 0.04 }), add(add({}, S0), { foot: [-6, 96, 2.0], tilt: 0.12, dx: 10, crest: 0.6, head: [270, -520, 0.7] }),
  add(add({}, S0), { foot: [190, 64, 0.1], tilt: -0.16, dx: -12, crest: 0.9, gape: 0.4, blow: -0.6 }), add(add({}, S0), { foot: [150, 70, 0.5], tilt: -0.08, dx: -6 }), add(add({}, S0), { foot: [70, 20, 1.0], tilt: 0 }),
  // crouch (2), fly (6), fall (2), pierced (2)
  both(add(add({}, tucked), { dy: 30, tilt: 0.08 }), BACK), both(add(add({}, tucked), { dy: 52, tilt: 0.05 }), UP)
].concat(seq(6, function (t) { var g = flap(t, 1.1); return both(add(add({}, air), { dy: -30 + 14 * Math.cos(t * 2 * PI), foot: [70, 22, 1.15 + 0.1 * wave(t)], foot2: [-6, 30, 1.25 + 0.1 * wave(t)] }), g); }), [
  both(falling, shut, 10), both(add(add({}, falling), { crest: -0.3 }), { e: [40, -404], w: [6, -380], a: [2.9, 2.85, 2.7], k: 1.1 }, 10),
  both(pierced, SIDE), both(add(add({}, pierced), { dx: -262, tilt: 1.25, dy: -280, lid: 0.5, blow: -1.2 }), { e: [60, -410], w: [20, -440], a: [2.9, 3.0, 3.3], k: 0.95 }),
  // limp (2), wide (2), bow (2), asleep (2), spear (2)
  limp, add(add({}, limp), { head: [270, -112, 1.0, 1], lid: 0.8, dy: 38 }),
  wide, both(add(add({}, wide), { tilt: -0.14, crest: 0.8 }), { e: [66, -456], w: [88, -570], a: [3.3, 3.9, 4.9], k: 1.06 }, 60, -4),
  add(add({}, S0), { neck: [[142, -326, 50], [206, -334, 46], [250, -358, 38], [264, -404, 31], [240, -440, 27]], head: [258, -448, 0.7], lid: 0.2 }), { neck: [[142, -326, 50], [206, -330, 46], [250, -340, 38], [268, -376, 31], [246, -406, 27]], head: [254, -404, 1.2], lid: 0.45, blow: -0.2, tilt: 0.04 },
  add(add({}, tucked), { lid: 1, breath: 1 }), add(add({}, tucked), { lid: 1, breath: 6 }),
  spearing, add(add({}, spearing), { gape: 0.7, crest: 0.4 })
]).map(key);
draw(keys, function (o) {
  if (!o.spear) { var c = turned(o.head[2], 0, 0, o.head[0] * Z, o.head[1] * Z).at(18 * Z, -4 * Z); mark(c); return pose(o); }
  mark([0, -160 * Z]);
  var L = pose(o), only = {}; ["neck", "crest", "bill", "head", "eye"].forEach(function (k) { only[k] = L[k]; }); return only;
});

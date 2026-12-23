// The newt's partner: she rises out of his poison, in green flame, and dances his dance back at him.
R.her = ["#1c4a2ca0", "#3c8c34b0", "#7ccc3cc8", "#c0f060dc", "#f0ffa8f0", "#ffffff"];
var NEWT = "crest legsFar body head eye legsNear", FAR = 150;
function dance(o) {
  var L = pose({ up: o.up == null ? 1 : o.up, t: o.t, sway: o.sway || 0, tail: o.tail || 0, lid: o.lid == null ? 0.3 : o.lid }), b = L.back = new Part(); b.keep = true;
  if (o.pool) { b.body(FAR - 6, 1, 74 * o.pool, 5 * o.pool, 0, "poison", 0, function (u, v) { return v > 0.3 ? 1 : wave(u * 4 + o.t) > 0.3 ? 4 : 2; }); b.cut(2); }
  if (o.her) { var h = whole(pose({ up: 1, t: o.t + 0.4, sway: o.sway || 0, tail: o.tail || 0, lid: 0.6 }), NEWT); place(b, h, FAR, (1 - o.her) * 118, true, ghost("her", o.gone, 1)); }
  if (o.her) for (var i = 0; i < 12; i++) { var q = (o.t + i / 12) % 1, x = FAR - 60 + hash(i, 4) * 110; b.body(x + wave(q + i * 0.3) * 4, -8 - q * 112 * o.her, 2.4 * (1 - q), 3.4 * (1 - q), 0, "poison", 0, function () { return 4; }); }
  if (o.join) { var f = L.fire = new Part(); f.keep = true; // their crests' flames lean over and meet above the one in between
    for (var z = 0; z < 2; z++) for (i = 0; i < 30; i++) { var t = i / 29, X = mix(30, FAR - 30, t), Y = -90 - Math.sin(t * PI) * 22 * o.join, hh = (z ? 5 : 9) + (z ? 5 : 12) * hash(i, Math.round(o.t * 8)), le = (t < 0.5 ? 1 : -1) * 5; if (Math.abs(t - 0.5) < 0.5 - o.join * 0.5) continue; f.limb([[X, Y + 3 + hash(i, 9) * 3, z ? 2 : 3.6], [X + le * 0.6, Y - hh * 0.5, z ? 1.4 : 2.4], [X + le + wave(o.t + t * 3) * 3, Y - hh, 0.6]], t < 0.46 + 0.08 * hash(i, 5) ? "flame" : "poison", z ? -2 : 0); } }
  return L;
}
paint([{ up: 0.3, t: 0.1, pool: 0.3 }, { up: 0.7, t: 0.2, pool: 0.7 }, { up: 1, t: 0.3, pool: 1 }]
  .concat(seq(4, function (t, i) { return { t: t, pool: 1, her: 0.2 + i * 0.25, sway: i * 1.5 }; }))
  .concat(seq(8, function (t) { return { t: t, pool: 1, her: 1, sway: wave(t) * 9, tail: wave(t + 0.25) * 1.4 }; }))
  .concat(seq(4, function (t, i) { return { t: t, pool: 1, her: 1, sway: 11, join: [0.5, 1, 1, 1][i], lid: 1 }; }))
  .concat(seq(4, function (t, i) { return { t: t, pool: 1 - i * 0.25, her: 1 - i * 0.06, gone: 0.3 + i * 0.22, sway: 4 - i * 3, lid: 0 }; })), dance);

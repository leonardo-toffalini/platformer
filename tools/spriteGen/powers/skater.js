// To the skater the water's skin is a cloth. It picks it up by the edge and rides the fold.
R.sea = ["#0c1830", "#16304c", "#245a70", "#3c8c94", "#84ccc0", "#e8fff0"];
var SK = "legsFar abdomen chest cape feelers head eye lance arm legsNear";
function ride(o) {
  var L = { water: new Part(), skater: new Part(), foam: new Part() }, h = o.h, w = L.water, x, y, lean = 14 * h / 70; w.keep = L.skater.keep = L.foam.keep = true;
  function top(x) { var q = (x + 6) / (x > -6 ? 100 : 116); return -h * Math.exp(-q * q * q * q * 1.5) * (1 - (o.fall || 0) * hash(Math.round(x / 6), 2)); }
  for (x = -125; x <= 145; x++) { var t = top(x); for (y = Math.round(t); y <= 6; y++) { var d = y - t, X = x + lean * Math.pow(Math.max(0, -y) / 70, 1.5), q = ((d * 0.085 + x * 0.018 - o.t + wave(x * 0.013) * 0.2) % 1 + 1) % 1; w.set(X, y, "sea", d < 1.5 ? 5 : d < 3.5 ? 4 : q < 0.12 ? 4 : q < 0.3 ? 3 : d < 26 ? 2 : 1); w.set(X + 0.6, y, "sea", d < 1.5 ? 5 : d < 3.5 ? 4 : q < 0.12 ? 4 : q < 0.3 ? 3 : d < 26 ? 2 : 1); } }
  // stitched along the fold with the reed thread it holds the water by
  if (h > 14) for (x = -78; x < 66; x += 9) { var sy = top(x) + 8, sx = x + lean * Math.pow(Math.max(0, -sy) / 70, 1.5); L.foam.limb([[sx, sy, 1], [sx + 4, sy - 3, 0.8]], "reed", -1); }
  if (h > 30) { for (x = 0; x < 5; x++) L.foam.body(96 + lean + hash(x, 1) * 10 - 3, -h * 0.42 + ((o.t + x / 5) % 1) * 24, 1.8, 1.8, 0, "sea", 0, function () { return 5; }); } // it drips
  if (o.fall) L.foam.spray(10, -6, 22, 0.2 + o.fall * 0.7, 90, 60, "sea", 5, 3);
  var s = frames[o.f]; place(L.skater, whole(pose(s), SK), 0, -h + 1 - (o.up || 0), false, null);
  return L;
}
paint([{ h: 3, f: 8, t: 0 }, { h: 12, f: 9, t: 0.2 }, { h: 28, f: 0, t: 0.4 }, { h: 50, f: 1, t: 0.6 }].concat(seq(8, function (t, i) { return { h: 66 + wave(t) * 4, f: 0 + i % 2, t: t }; }), [{ h: 54, f: 2, t: 0, fall: 0.25, up: 10 }, { h: 34, f: 3, t: 0.2, fall: 0.5, up: 16 }, { h: 16, f: 4, t: 0.4, fall: 0.75, up: 12 }, { h: 4, f: 10, t: 0.6, fall: 1 }]), ride);

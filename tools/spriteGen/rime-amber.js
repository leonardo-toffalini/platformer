// What Rime shakes out of the tree and sends along the floor: a spike of amber, growing (it hangs from the origin) round something that
// got stuck in it long ago, and the dust off her wings rolling right along the floor, 72 below the origin.
R.resin = ["#6e2a08", "#b85a0c", "#ef9a18", "#ffcb3c", "#fff09a", "#ffffff"];
R.teal = ["#0a2a30", "#14585a", "#1f918a", "#48cfb4", "#a4f6da", "#f2fffa"];
function pose(o) {
  var p = new Part(), i;
  if (o.grow) {
    var l = 46 * o.grow, w = 4 + 6.5 * o.grow;
    p.body(0, 1, w + 5, 4, 0, "resin", 0); if (o.grow > 0.6) { p.tube([[-9, 0, 3.4], [-9, 10, 2.6], [-9, 15, 0.8]], "resin"); p.tube([[9, 0, 3], [9, 6, 2.4], [9, 10, 0.8]], "resin"); }
    p.tube([[0, 0, w], [0, l * 0.35, w * 0.85], [0, l * 0.7, w * 0.5], [0, l, 0.7]], "resin", function (t, v, k) { return v > 0.42 && v < 0.72 ? 5 : v < -0.6 ? 1 : t > 0.8 ? 4 : k + 1; });
    if (o.grow > 0.6) { p.keep = true; p.limb([[0, 13, 2], [0, 18, 1.6]], "ink", 0); p.line([[-4, 11], [0, 14], [4, 11]], "ink", 0); p.line([[-4, 19], [0, 16], [4, 19]], "ink", 0); } // a gnat
    p.ink();
  } else {
    for (i = 0; i < 6; i++) { // plumes of dust curl up one after another, the tallest in front, each with a mote of her light over it
      var t = i / 5, h = (9 + 25 * Math.pow(t, 1.3)) * (0.92 + 0.16 * wave(o.t + hash(i, 5))), x = -25 + i * 8.6, b = 7 + 3 * wave(o.t + hash(i, 7)), q = new Part();
      q.tube([[x, 72, 5], [x - 3, 72 - h * 0.5, 3.6], [x + 1, 72 - h * 0.86, 2.2], [x + b, 72 - h, 0.8]], "resin", function (k, v) { return k > 0.8 ? 5 : k > 0.55 ? 4 : v > 0.35 ? 1 : k > 0.25 ? 3 : 2; }); q.ink(); p.stamp(q);
      if (i % 2) { p.keep = true; p.dot(x + b - 3, 68 - h - 3 * ((o.t + i * 0.3) % 1), "teal", 4); p.dot(x + b - 3, 67 - h - 3 * ((o.t + i * 0.3) % 1), "teal", 5); }
    }
  }
  return { amber: p.cut(73) };
}
draw([{ grow: 0.08 }, { grow: 0.7 }, { grow: 1 }, { t: 0 }, { t: 0.25 }, { t: 0.5 }, { t: 0.75 }], pose);

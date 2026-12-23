// What Rime brings down and sends along the floor: an icicle, growing (it hangs from the origin), and frost running right along
// the floor, 72 below the origin.
R.ice = ["#3a6a9c", "#6ca4cc", "#9ccce4", "#c8ecf8", "#ecfbff", "#ffffff"];
function pose(o) {
  var p = new Part(), i;
  if (o.grow) {
    var l = 44 * o.grow, w = 4 + 6 * o.grow;
    p.tube([[0, 0, w], [-1, l * 0.35, w * 0.75], [1, l * 0.7, w * 0.42], [0, l, 0.7]], "ice", function (t, v, k, s) { return v > 0.45 ? 4 : Math.abs(v + 0.1) < 0.16 ? 5 : s % 9 < 1.4 ? k + 1 : k; });
    if (o.grow > 0.6) p.tube([[7, 0, 3.4], [8, 9, 2], [8, 16, 0.6]], "ice"); p.body(0, 0, w + 4, 3.4, 0, "ice", 0, function (u, v, k) { return clamp(k + 1, 2, 5); });
  } else for (i = 0; i < 8; i++) { // blades of it stand up one after another, the tallest in front
    var t = i / 7, h = (10 + 26 * Math.pow(t, 1.4)) * (0.95 + 0.2 * wave(o.t + hash(i, 5))), x = -25 + i * 6.6; p.limb([[x, 72, 3.6], [x + 6 + 2 * wave(o.t + hash(i, 7)), 72 - h, 0.7]], "ice", i % 2 ? 0 : -1);
  }
  p.ink(true); return { ice: p.cut(73) };
}
draw([{ grow: 0.08 }, { grow: 0.7 }, { grow: 1 }, { t: 0 }, { t: 0.25 }, { t: 0.5 }, { t: 0.75 }], pose);

// The horsefly drinks movement. What it stings stops dead, and the going of it turns round and round in the fly's belly.
R.going = ["#123c5c", "#1c6c94", "#30acc4", "#74e4dc", "#c8fff0", "#ffffff"];
function thief(o) {
  var L = pose(o), a = o.a || 0, y = o.y || 0, n = o.got || 0, g = L.going = turned(a, 0, 0, o.x || 0, y), i; g.keep = true;
  if (n) g.body(-28, 3, 22 * n, 11 * n, 0.1, "going", 0, function (u, v) { var d = Math.sqrt(u * u + v * v), q = ((Math.atan2(v, u) / (2 * PI) * 2 + d * 1.7 - o.turn) % 1 + 1) % 1; if (d > 0.9) return 1; return q < 0.3 ? 5 : q < 0.5 ? 4 : q < 0.75 ? 2 : 1; });
  if (o.sip != null) for (i = 0; i < 4; i++) { var q = (o.sip + i / 4) % 1; g.body(mix(37, 24, q), mix(38, 4, q), 2.4, 2.4, 0, "going", 0, function () { return 4; }); }
  if (o.sip != null) { var gr = L.ring = new Part(); gr.keep = true; for (i = 0; i < 3; i++) { var r = 34 - ((o.sip + i / 3) % 1) * 28, c = turned(a, 0, 0, 0, y).at(36, 38); for (var j = 0; j < 26; j++) { var b = j / 26 * 2 * PI + i; if (j % 5 < 3) gr.dot(c[0] + Math.cos(b) * r, c[1] + Math.sin(b) * r * 0.35, "going", 2 + Math.round((1 - r / 34) * 3)); } } }
  if (o.free != null) { var f = L.ring = new Part(); f.keep = true; for (i = 0; i < 3; i++) for (j = 0; j < 34; j++) { var t = j / 34, R0 = 8 + t * 46 * o.free, e = t * 5 + i * 2.1 + o.free * 3; if (hash(j, i) > 1.15 - o.free * 0.5) continue; f.body(-26 + Math.cos(e) * R0, 2 + Math.sin(e) * R0 * 0.8, 2.6 - t * 1.8, 2.6 - t * 1.8, 0, "going", 0, function () { return t < 0.4 ? 5 : 3; }); } }
  return L;
}
paint(seq(6, function (t, i) { return { still: i % 2 === 0, beat: 1, stuck: true, a: 0.62 + wave(t) * 0.05, t: t, sip: t * 1.0, got: 0.3 + i * 0.14, turn: t }; })
  .concat(seq(6, function (t, i) { return { beat: i % 4, t: t, got: 1, turn: t, y: [4, 5, 6, 6, 5, 4][i], a: -0.16 }; }))
  .concat(seq(4, function (t, i) { return { beat: i, t: t, got: [0.7, 0.35, 0, 0][i], turn: t * 2, free: 0.25 + i * 0.25, a: -0.3 + i * 0.1, y: -i }; })), thief);

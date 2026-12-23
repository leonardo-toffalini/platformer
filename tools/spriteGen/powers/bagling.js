// Asleep, the bagling dreams of the moth it will never be, and the dream comes out of the bag and flies.
R.dream = ["#3c307880", "#6454a898", "#9484ccb0", "#c4b8e8c8", "#ece4fcdc", "#ffffff"];
function moth(p, x, y, f, k, gone) { // f: -1..1, its wings; k: how much of it there is
  var q = new Part(), s = [1, -1]; q.keep = true;
  s.forEach(function (d) { var up = 0.55 + f * 0.75, lit = d > 0 ? 0 : 1;
    q.body(x + d * 14 * k * Math.cos(up * 0.8), y - 9 * k * Math.sin(up) + 9 * k, 11 * k, 7.5 * k, d * 0.7, "dream", 0, function (u, v) { return u * u + v * v > 0.78 ? 4 : (u * 4 + 8) % 1 < 0.2 ? 1 : 2; });
    q.body(x + d * 20 * k * Math.cos(up * 0.8), y - 18 * k * Math.sin(up), 20 * k, 12 * k, -d * up, "dream", 0, function (u, v) { var e = (u - 0.25 * d) * (u - 0.25 * d) * 3 + v * v * 1.6; if (u * u + v * v > 0.84) return 5; if (e < 0.1) return ["mark", 0]; if (e < 0.24) return ["glow", 4]; if (e < 0.34) return 5; return Math.abs(v * 3 + 9 + u * u) % 1 < 0.16 ? 1 + lit : 3 - lit; }); });
  q.body(x, y + 3 * k, 5 * k, 11 * k, 0, "dream", 0, function (u, v, z) { return (v * 4 + 8) % 1 < 0.25 ? 2 : 4; }); q.body(x, y - 9 * k, 5.4 * k, 5 * k, 0, "dream", 0, function () { return 5; });
  if (k > 0.7) { q.dot(x - 2, y - 9, "mark", 0); q.dot(x + 2, y - 9, "mark", 0); q.dot(x - 2, y - 10, "mark", 0); q.dot(x + 2, y - 10, "mark", 0); s.forEach(function (d) { q.line([[x + d * 2, y - 13], [x + d * 6, y - 19], [x + d * 12, y - 22]], "dream", 5); for (var i = 0; i < 4; i++) q.line([[x + d * (5 + i * 2), y - 18 - i], [x + d * (6 + i * 2), y - 15 - i]], "dream", 4); }); }
  place(p, q, 0, 0, false, function (r, z, X, Y) { return hash(X, Y) < (gone || 0) ? null : [r, z]; });
}
function dream(o) {
  var L = pose(o.bag), d = L.dream = new Part(), i; d.keep = true;
  L.thread = new Part(); L.thread.line([[0, -70], [0, -7]], "silk", 3);
  if (o.mist) for (i = 0; i < 9; i++) { var t = (o.t + i / 9) % 1, x = mix(0, o.at[0], t) + wave(t + i / 9) * 7, y = mix(52, o.at[1], t); d.body(x, y, 1.5 + t * 4, 1.4 + t * 3.4, 0, "dream", 0, function (u, v) { return u * u + v * v > 0.6 ? 2 : 4; }); }
  if (o.k) moth(d, o.at[0], o.at[1], o.f || 0, o.k, o.gone);
  if (o.gone) for (i = 0; i < 9; i++) star(d, o.at[0] + (hash(i, 1) - 0.5) * 80, o.at[1] + (hash(i, 2) - 0.5) * 56, "dream", i % 2);
  return L;
}
var B = [{}, { swell: 0.5 }, { swell: 1 }, { swell: 0.5 }];
paint(seq(4, function (t, i) { return { bag: B[i] }; })
  .concat(seq(4, function (t, i) { return { bag: B[i], mist: true, t: t, at: [8 + i * 13, 62 - i * 6], k: 0.2 + i * 0.22, f: i % 2 ? 0.6 : -0.3 }; }))
  .concat(seq(8, function (t, i) { var a = t * 2 * PI; return { bag: B[i >> 1], at: [62 + Math.sin(a) * 10, 34 + Math.sin(2 * a) * 7], k: 1, f: wave(i / 4) }; }))
  .concat([{ out: true, fling: 1, look: "wide", roll: -0.12 }, { out: true, look: "dazed", t: 0.2, roll: 0.1 }, { out: true, look: "dazed", t: 0.5, roll: 0.2 }].map(function (b, i) { return { bag: b, at: [62, 34 - i * 5], k: 1, f: 0.5, gone: 0.45 + i * 0.22 }; })), dream);

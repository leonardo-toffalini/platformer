// The Swallower's skin, to be wrapped round whatever shape she lies in (libs/swallower.lua): it goes on from its right end to its left. Her back is
// on top and her belly below. Two pictures: alive, and shed.
R.scale = ["#0e151b", "#1c2c31", "#304a46", "#4d6a5a", "#788f70", "#b3bf92"];
R.lip = ["#2c2a2c", "#5e5648", "#8f866a", "#bcb48c", "#dcd8b0", "#f4f2d4"];
R.husk = ["#24262a", "#464844", "#6a6a5c", "#928e78", "#b8b298", "#dcd6bc"];
draw([0, 1], function (shed) {
  var p = new Part(); p.keep = true;
  for (var y = -31; y < 31; y++) for (var x = 0; x < W; x++) {
    var v = (y + 0.5) / 30, k = light(0, clamp(v, -0.99, 0.99)), row = Math.floor((y + 32) / 8), u = (x + (row % 2) * 8) % 16, w = (y + 32) % 8;
    var edge = Math.abs(u - 8) * 0.62 + (7 - w) * 0.9 < 3.1 || w === 7 && Math.abs(u - 8) < 2, n = hash(Math.floor((x + (row % 2) * 8) % W / 16), row), ramp = shed ? "husk" : "scale";
    if (v > 0.56) { ramp = shed ? "husk" : "lip"; k = v > 0.86 ? 1 : 3 - (x % 16 < 2 ? 2 : 0); }
    else { if (edge) k -= 1; else if (n > 0.72 || w < 2 && Math.abs(u - 8) < 3) k += 1; if (Math.abs(v - 0.2) < 0.27 && (x + 6 * v) % 32 < 9) k -= 1.5; if (Math.abs(v + 0.62) < 0.12 && x % 32 > 20) k += 1; }
    if (shed && n > 0.9 && !edge) k = 0;
    if (Math.abs(v) > 0.97) { ramp = "ink"; k = 0; }
    p.set(x, y, ramp, k);
  }
  return { skin: p };
});

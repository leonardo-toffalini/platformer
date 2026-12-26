// Draws the pictures of one thing of the shop, for build.py here:   node draw.js <thing> <which part of them> <of how many> <folder>
// Each picture is written as raw pixels, <folder>/<thing><n>.rgba, and what glows in it (x, y, how big) as <thing><n>.json.
const fs = require("fs"), path = require("path"), [, , name, part, of, out] = process.argv;
const read = (file) => fs.readFileSync(path.join(__dirname, file), "utf8");
// what it is drawn on: width, height, and where its origin is
const SNAIL = [540, 310, 270, 290], ON = { idle: SNAIL, open: SNAIL, bye: SNAIL, settle: SNAIL, tent: [400, 310, 200, 290], tall: [232, 250, 70, 244], mid: [170, 170, 115, 164],
  small: [86, 102, 42, 96], rootsA: [170, 210, 85, 250], rootsB: [210, 130, 105, 250], rootsC: [120, 250, 60, 250], pond: [184, 96, 92, 8], bub: [184, 96, 92, 8], veil: [184, 96, 92, 8],
  face: [144, 16, 72, 7], pads: [130, 14, 62, 7], rim: [210, 44, 105, 14], ribs: [960, 640, 0, 449], bundles: [104, 64, 52, 58] };
const [W, H, OX, OY] = ON[name];
const code = `var W = ${W}, H = ${H}, OX = ${OX}, OY = ${OY}, LAYERS = [];\n` + read("../kit.js") + read("snail.js") + (ON[name] === SNAIL ? "" : read("glade.js")) + `
var gesturing = function (n) { return function (f) { return gesture(n, f / Math.round(MOVES[n].long * 10)); }; };
var SHOW = { idle: [64, function (f) { return idle(f / 64); }], open: [51, gesturing("open")], bye: [59, gesturing("bye")],
  settle: [28, function (f) { return settle((Math.floor(f / 4) + 1) / 8, (f % 4 + 1) / 5); }] }; // from each eighth of the round but the first, in four pictures
var show = SHOW[NAME] || [{ veil: 1, ribs: 1, bundles: 1 }[NAME] || 64, function (f) { TT = f / 64; GL = []; return layer(THINGS[NAME]()); }];
for (var f = PART; f < show[0]; f += OF) { var l = show[1](f), d = Buffer.alloc(W * H * 4); for (var i = 0; i < W * H; i++) if (l.r[i]) d.set(rgb(l.r[i], l.s[i]), i * 4); save(f, d, typeof GL === "undefined" ? [] : GL); }`;
new Function("NAME", "PART", "OF", "save", code)(name, +part, +of, (f, d, glows) => {
  fs.writeFileSync(path.join(out, name + f + ".rgba"), d);
  fs.writeFileSync(path.join(out, name + f + ".json"), JSON.stringify(glows));
});

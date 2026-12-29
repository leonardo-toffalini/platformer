# Drawing sprites with LibreSprite

How the frog and the mobs were drawn, step by step, so that the next one matches them.

LibreSprite doesn't draw anything by itself. A script says what goes where, and LibreSprite puts it into layers and
frames, makes the sheet the game loads, and leaves a file you can open and touch up by hand.

```
<name>.js  the creature: its colors, its parts, its poses   (you write this)
kit.js     shared drawing: shading, outlines, limbs, wings
build.py   lists every creature, runs LibreSprite
   |
   v
<name>.ase  layers and tagged animations, to open in LibreSprite
<name>.png  the sheet the game loads
```

The snail's shop is the exception: `shop/build.py` draws it without LibreSprite, straight from `shop/snail.js` and `shop/glade.js`.
So is the money: `pearls/build.py`, from `pearls/draw.js`.

You need Python 3 and [LibreSprite](https://libresprite.github.io) in `/Applications`. If it is somewhere else, change
`APP` at the top of `build.py`.

## 1. Decide before drawing

- **The real animal.** Find a photo and pick the two or three things that make it recognizable (the frog: red eyes, blue
  flanks, orange feet). Then add one thing that belongs to the swamp (its hand wrapped in reed).
- **The silhouette.** It should be recognizable filled in with a single color. Exaggerate the head, eyes and feet.
- **The poses.** List the animations, and for each enemy the warning before it attacks. The warning must be a different
  shape, not just a different color.
- **The cell.** One art pixel is one screen pixel. The cell has to fit the widest pose, with a pixel to spare for the
  outline. The origin is a point in it that never moves: the feet on the ground, or the middle of a flier's body.

When redrawing something that is already in the game, keep its cell, its origin and its attack timing. Those are part of
how the game plays.

## 2. Pick the colors

Each material gets a ramp of six colors, dark to light:

| Step | Used for |
|---|---|
| 0 | the outline and the deepest shadow |
| 1 | shadow |
| 2 | the main color, in half light |
| 3 | the main color, lit |
| 4 | the brightest part of the surface |
| 5 | the glint, a few pixels at most |

- **Shift the hue, not just the brightness.** Shadows lean to violet or blue, lights to yellow. The frog's green goes from
  a dark teal to a pale yellow-green. This does more for the look than anything else here.
- **Use few ramps:** three to six for a creature. Two neighboring parts should differ in brightness, not only in hue.
- **See-through colors** have two more digits: `"#8ca0dc5c"`. The fly's wings and the tongue's trail use them.
- **Check them in the game.** Its lighting multiplies every color. Pale art washes out under a lamp, and dark art
  disappears. The first frog was too dark, and the first beetle too pale.

## 3. Draw it in parts

A part is one piece of the body on its own layer: shell, head, near legs, far legs. Coordinates are pixels from the
origin, x to the right and **y down**, so anything above the ground has a negative y. Everything faces right; the game
mirrors it.

| Call | Draws |
|---|---|
| `p.body(cx, cy, rx, ry, rot, ramp, egg, mark)` | a round, shaded shape; `egg` above 0 narrows its right end |
| `p.limb([[x, y, r], ...], ramp, dim)` | a leg, neck or tail through points, `r` thick at each |
| `p.line([[x, y], ...], ramp, step)` | a line one pixel wide: feelers, thin legs |
| `p.wing(x, y, angle, length, halfWidth, ramp, dim, flip)` | an insect's wing with veins |
| `p.shape(distance, round, points, reach, ramp, color)` | any shape, from the distance to its edge; the frog's body |
| `p.dot(x, y, ramp, step)` | one pixel: glints, nostrils |
| `p.stamp(other)` | puts another part on top, outline included |
| `p.ink()` | cleans up stray pixels, then draws the outline |

- **Light** comes from up and left, and the shapes shade themselves. `mark` paints over that:
  `function (u, v, k) { ... }` gets a place on the body (`u` along it, `v` across it, both -1 to 1) and the step `k` the
  light gives. Return another step, `["otherRamp", step]` for a pattern, or `null` for a hole.
- **Outline** with `ink()`: one pixel, in the part's own darkest color where light falls and near-black underneath.
  Outlining each part separately is what keeps a leg readable in front of a belly.
- **After `ink()`** add what shouldn't have an outline: glints, hairs, feelers.
- **Far legs** use `dim` 1, one step darker, so they stay behind.
- **`p.keep = true`** turns the clean-up off. Eyes and fine patterns need that, or their single pixels are removed.

## 4. Make it move

`pose(o)` takes a few numbers and returns the parts by layer name. A frame is only a set of those numbers, so an animation
is a list of them. That keeps the size and colors the same in every frame.

- **Loops:** `wave(t)` swings once while `t` goes from 0 to 1, and `gait(t, reach, height)` gives a walking foot. Shift
  `t` from leg to leg so they don't move together.
- **Legs with knees:** place the foot and work out the knee from two bones of fixed length (`joint` in `frog.js`), so that
  legs never stretch.
- **In-between frames:** `mix` in `frog.js` blends two poses. Twice the frames at half the time each looks smoother and
  plays the same.
- **Weight:** gather before a jump, stretch in the air, squash on landing. Loose things like the reed on the frog's wrist
  drag behind.
- **Never push finished pixels about.** A sprite that is sheared, turned or scaled in the game, or shifted in strips, breaks into steps
  and hard edges. Move the numbers instead and draw it again in every position, one picture each; the game then only picks the picture
  that comes closest. `kit.js` helps: `bend(by, tall, hang)` bends all that is drawn after it, `gives(lean, tall)` does it for each of
  the 15 `LEANS` of a plant (`Decor.pose` in `libs/decor.lua` picks one), and `SPUN` turns a whole picture, for what swings or tumbles.
  Only a boss that is hit or lands is squashed for a moment by the game, smoothly (`libs/smooth.lua`).
- **Eyes** show the mood: a glare before an attack, heavy lids when tired.

## 5. An example: a pond snail

![The four frames of the snail](example.png)

Save this as `tools/spriteGen/snail.js`:

```js
// A pond snail. Faces right, the middle of its foot on the origin.
R.shell = ["#2a1636", "#5a2e4a", "#96543e", "#cc8a44", "#f0c46c", "#fff4c4"];
R.skin = ["#1c2440", "#36506a", "#5a8a86", "#90bc9c", "#cce4b8", "#f8ffe4"];

function pose(o) {
  var L = {}, s = wave(o.t); // s: -1 bunched up .. 1 stretched out
  var foot = L.foot = new Part();
  foot.limb([[-15 - s, -1, 1], [-4, -3, 3], [8 + s, -3, 3], [14 + s * 2, -8, 3.2]], "skin");
  foot.ink();
  var shell = L.shell = new Part(); shell.keep = true; // or the clean-up breaks the spiral
  shell.body(-3, -13 - s * 0.6, 10.3, 9.7, 0, "shell", 0, function (u, v, k) { // a spiral, darker along its line
    var turn = Math.atan2(v, u) / (2 * PI), far = Math.sqrt(u * u + v * v) * 2.3;
    return (far - turn + 3) % 1 < 0.3 ? Math.max(0, k - 2) : k;
  });
  shell.ink();
  shell.dot(-7, -19, "shell", 5); shell.dot(-6, -20, "shell", 5); // the glint, after the outline
  var eyes = L.eyes = new Part(), x = 15 + s * 2;
  eyes.line([[x, -11], [x + 3, -17 - s]], "skin", 3);
  eyes.line([[x - 3, -11], [x - 3, -17 - s]], "skin", 2);
  eyes.body(x + 3, -18 - s, 1.6, 1.6, 0, "skin"); eyes.body(x - 3, -18 - s, 1.6, 1.6, 0, "skin");
  eyes.ink();
  return L;
}
var frames = [];
for (var i = 0; i < 4; i++) frames.push({ t: i / 4 });
draw(frames, pose);
```

Add it to `MOBS` in `build.py`. The layers are listed bottom first, and each tag is a name, a number of frames and the
milliseconds each one lasts:

```python
    "snail": dict(
        out="concept/mobs/sprites/snail", size=(56, 36), origin=(26, 31), gif=True,
        layers="foot shell eyes",
        tags=[("crawl", 4, 160)]),
```

Build it from the root of the repository:

```bash
python3 tools/spriteGen/build.py snail
```

The concept mobs are in `CONCEPTS` instead, a shorter form of the same list. Their scripts share `critters.js`: legs, eyes, tubes
that follow a curve, lights and thrown-up mud.

It says `snail 4 frames, sheet 224x36` and writes `snail.ase`, `snail.png` and, because of `gif=True`, a moving
`snail.gif` at four times the size.

## 6. Look, fix, repeat

This is most of the work. Every creature here took several rounds. Enlarge the sheet to see the pixels:

```bash
/Applications/libresprite.app/Contents/MacOS/libresprite -b concept/mobs/sprites/snail.png --scale 4 --save-as /tmp/snail.png
```

Look for these, all of which happened:

| What you see | What to do |
|---|---|
| Toes or legs melt into one lump | make them thinner and leave a pixel between them |
| An eye covered by a leg | move the leg, or put the eye's layer higher |
| A dazed face that looks angry | raise the inner end of the brow, or droop the lid |
| Single stray pixels | call `ink()`, and check that `keep` isn't on |
| Flat, plastic shading | shift the ramp's hue more and add a pattern with `mark` |
| A pose that is hard to read | exaggerate it: at this size a small change can't be seen |

Then look at it at its real size, moving, next to the frog.

## 7. Put it in the game

1. Set `out` to a path in `sprites/` and build again.
2. Cut the sheet up in the creature's own file (`libs/fly.lua` is a short one). Frames count from 1, in the order of the
   tags. Draw them with the same origin as in `build.py`.
3. If you added frames, shorten each one so that attacks and warnings last as long as before.
4. Run `just test`, then look at it in the game, in a dark room and under a lamp.

The frog is special. `sprites/player/frog.lua` holds its tongue's reach and mouth position for each attack frame, and the
drawing follows those numbers. This prints the reach as drawn, to compare:

```bash
SHOW=1 python3 tools/spriteGen/build.py frog
```

The game also turns blue pixels on the frog grey while its dash is spent, so only its flanks and upper arms may be blue.

**Plants and things** go another way: `libs/decor.lua` draws them. Their scripts get `swamp.js` too (`with="swamp"`), which has
the wood, leaf and reed colors and `p.leaf(x, y, angle, length, halfWidth, ramp, dim)`. Keep them quieter than the mobs, outline
them with `ink(true)`, and let them start a few pixels under the origin, since the ground is drawn over their roots. The order
of the frames is written at the top of `decor.lua`, so a new kind goes at the end of its sheet.

`toys` is what the frog can play with; `libs/toy.lua` counts its frames. What stands has 15 pictures for each of its states, one for each
way it leans. The game cuts the reeds itself, so a reed's stem has to stand on the origin; the pieces that fall are in `cutreeds`.
`brush-sway`, `pods`, `cagehalves`, `stakes`, `obstacles-moves` and `beetle-turns` hold every position of what sways, swings, opens, rises,
folds or tumbles. They are drawn by the scripts of `brush`, `hanging`, `blades`, `obstacles` and `beetle`.
`veil` is what passes close before the eye (`libs/veil.lua`). The game draws it nearly black and twice as large: only its shape counts.
`front` is the same for the great black shapes of the first level, as tall as the view.

The levels past the great tree have sheets of their own, `<name>-wilds` (`WILDS` in `build.py`), with `wilds.js` for their
colors. Most hold the same things three times, for the Tangle, the Flagmead and the Rushes, so a new kind goes at the end of
each of the three, and the counts in `decor.lua`, `obstacle.lua` and `blade.lua` go up. `blades`, `bough` and `hanging` are one
script for both sheets: what differs is in a table at its top.

## 8. Bosses: pictures between the poses

A boss is on screen for a minute and fills a quarter of it, so its poses are only **keys**, and the pictures between them are drawn
too: its numbers glide from key to key along a curve. A tag with a fourth number asks for that.

```python
    "stilt": dict(..., base="calm", apart="asleep", joins=["drop>pant", "strain>pant"],
        tags=[("calm", 2, 400, 12), ("drop", 2, 90, -6), ...]),
```

- `12`: twelve pictures round and round its keys. `-6`: six from the first key to the last, once.
- `joins`: three pictures from one tag into another, played the other way too. `base` joins one tag to all but those in `apart`.
- `rows=3`: more sets of the same pictures below each other, for something it loses (`less` in `draw`) or for others of its kind (`KIND`).
- In the script, `DEF` holds what a number is where a key leaves it out, `TURN` the angles that go the short way round in a join, and `SNAP`
  what must not be mixed. Lists only mix with lists of the same length: give every key the same number of feet, in the same order.
- `mark([x, y])` notes a point of the picture, such as an eye, for the light the game puts there.
- `KEYS=1 python3 tools/spriteGen/build.py stilt` writes a sheet of only the keys, to look at.

It also writes `<name>.lua`, which says where each picture is; build again after every change. `libs/figure.lua` plays it: a boss says
which key it is at and may be between two (`K.drop + 0.4`), and gets the joins by itself. What bosses throw up and trail behind them (dust,
sparks, rings, arcs) is in `libs/flourish.lua`, and what they all do alike, such as gathering before a move and giving way when they
land, in `Boss:live` (`libs/boss.lua`).

## 9. Touching it up by hand

Open the `.ase` in LibreSprite, change it, save it, and export the sheet over the `.png` with the same layout: by rows, no
padding, as wide as it was. Most sheets are a single row. The frog's and Tock's hold several versions of every frame, so
for those it is much easier to change the script. A sheet with a `.lua` beside it (the bosses') is packed tight, so exporting by hand
doesn't fit it: change the script.

**Building again replaces the `.ase` and the `.png`.** Once you have edited one by hand, stop building that one, and don't
run `build.py` without a name: that rebuilds all of them.

## When something goes wrong

- **"the script did not draw its N frames":** the script stopped, or the tags don't add up to the number of frames it
  drew. LibreSprite's own message is printed below that.
- **A syntax error in good-looking code:** LibreSprite's JavaScript is old. Use `var` and `function`, not `let`, `const`,
  `=>` or classes.
- **A part is missing:** its name in `pose` has to match one in `layers` exactly. Nothing warns you.
- **A part is cut off:** it reaches past the cell. Make `size` bigger and move `origin` to match.
- **To see your own `console.log` lines,** put `SHOW=1` in front of the command.
- **Why `build.py` writes an empty `.ase` first:** without its window, LibreSprite can't add layers or frames. It can only
  fill in ones that are already there.

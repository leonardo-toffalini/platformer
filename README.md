### TODO
- [x] Add sprites
- [x] Add level creator utility -- Tiled
- [x] Kill the player if he falls out of bounds on the bottom
- [x] Go to the next level on the right/left/up if the player goes off the scren
- [x] Add a dash to the player
- [x] Add a double jump to the player
- [x] Add wall slides and wall jumps
- [x] Remove bug of collisions not picking up on the correct side
- [x] Remove bug of holding jump

The story and world are in [LORE.md](LORE.md). The second area, the Cradlewood, is described in [maps/cradlewood/DESIGN.md](maps/cradlewood/DESIGN.md),
and the third, the Tangle, in [maps/tangle/DESIGN.md](maps/tangle/DESIGN.md).
How the bosses fight, required and optional, is designed in [concept/bosses](concept/bosses/README.md); those of the Hollow, the Cradlewood and the Tangle are built.

### Running
Needs [LÖVE](https://love2d.org) 11.5 (`/Applications/love.app` on macOS, or `love` on PATH) and [just](https://github.com/casey/just); `just run` says how to install LÖVE if it is missing.
The game is called `froggy` for now. On macOS `just` opens it with `tools/froggy.sh`, which keeps a copy of LÖVE with that name
and the icon in `~/Library/Caches/froggy`. The name is set there and at the top of `main.lua`.
- `just run` (or `just run demo`) plays from the start.
- `just run thorns` starts in a pane, named by its letter or a word of its title. The frog appears at the
  pane's `P` marker, or else on the leftmost ground; R restarts there. `just panes` lists them.
- `just run level 2` plays the second level from its start, `just run level 2 mirror` from a pane. There are five: the Hollow,
  the Cradlewood, the Tangle, the Flagmead and the Rushes.
- `just run intro` (or `just run intro chimney`) is the old training room, with every move unlocked.
- `just platformtest` is a test room with every obstacle that doesn't hurt (`libs/obstacle.lua`, `maps/platformtest/layout.lua`):
  felled logs and stumps to get over; and moving ones that carry the frog: a log swinging on vines, a log drifting on
  water, a bole that sinks across the way and is pulled up again (and waits if the frog is under it), and a leaf that
  folds half a second after it is stepped on and opens again. The third
  pane has the harder ones: rollers that drag the frog one way and then the other, a ram that shoves it off a ledge,
  night flowers that open and close on two beats, a red toadstool that throws it six cells up, and a wheel of three logs. The
  letters are in the Hollow's legend. How far and how
  fast they go is in `T` at the top of the file. A frog that falls never comes back on one that moves.
- `just thorntest` is a test room with every kind of thorn (`maps/thorntest/layout.lua`): thorns on both walls of a
  shaft to kick off, floor thorns one, two and three cells tall, and ceiling thorns. Every move is unlocked.
- `just tangle` (or `just tangle fork`) plays the third level, whose guardians are two spiders (`just web` goes straight to them) ([map](concept/tangle/1-map.png)). Wind blows in its open air
  (`wind` in a pane, `libs/wind.lua`), and golden threads lead to its three knots (`threads` in the layout, `libs/thread.lua`).
- `just meadow` plays the fourth level, the Flagmead, with its guardian, a giant grass snake (`just swallower` goes straight to her) ([DESIGN.md](maps/meadow/DESIGN.md), [map](concept/meadow/1-map.png)).
- `just reeds` plays the fifth level, the Rushes, up to its guardian, who isn't built yet ([DESIGN.md](maps/reeds/DESIGN.md), [map](concept/reeds/1-map.png)).
- `just sparse` plays the start of the sixth level, the sparse reeds: only its guardian so far, the heron.
- `just sketch cave` makes a level of plain gray shapes, or opens it again (see the level editor below).
- `just quiet` takes the same names as `just run` but opens the game without focus or sound, for testing while you do
  something else (`tools/quiet.sh`). It leaves your saved settings alone.
- `just test` runs the tests in `tests/` (each `*_test.lua` is a script of asserts) with [LuaJIT](https://luajit.org),
  without opening the game.

### Controls
| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move | A / D or arrow keys | left stick / d-pad |
| Aim dash | W / S or arrow keys (combine with left/right for diagonals) | left stick / d-pad |
| Jump, double jump, wall jump (down + jump drops through a log) | Space, Z, K or C | A |
| Dash | Shift, X or J | X, B or right bumper |
| Spit: let a light go (with up: higher) | F or U | left trigger |
| Tongue: tap to poke, hold and let go to swipe (aim with the direction keys, 8 ways) | Enter, L or V | Y or left bumper |
| Read a sign close up (the game waits) | E | d-pad up |
| Map (the game waits) | M or Tab | Back |
| Restart the room (full health) | R | |
| Settings: full screen, main / music / effects volume, quit (the game waits; up / down to choose, jump or tongue to use, left / right for the volumes) | Esc | Start |
| Show hitboxes | F1 | |
| Debug panel | F2 | |
| Pause everything / one frame on | F3 / F4 | |
| Level editor | F5 | |

The window can be resized or made full screen with its own buttons too; the picture keeps its shape, with black bars
where the window's is different.

### Debug panel
F2 opens a panel beside the picture (`libs/debugpanel.lua`), used with the mouse while the game goes on: sliders for the attacks, movement,
camera, hit impact, depth and mood, bosses and enemies, and switches for cheats, going to any screen, slow motion and hiding layers.
Changed numbers are gold and are kept between runs until they are reset; the small line on each slider is the number in the code.
"Copy changes" puts them on the clipboard with the file each is in, to be written into the code; a number that is changed there
drops the panel's. A slider is one line in `Panel:build`.

### Level editor
F5 opens it on the screen the frog is in (`libs/editor.lua`), and F5 again plays the level as it is now, from where the frog stands; Space plays from
the mouse. The list beside the picture has everything that can be put in; the right button takes things away. Wood and thorns go on squares of 32
pixels. Platforms, flies, hanging things and so on go anywhere, by quarter, half or whole squares or a pixel of the art at a time (Q, or Alt while
dragging); what stands on something goes down to it, anywhere sideways, and a ledge takes along what is on it. J shows how far a running jump goes from
what the mouse is over. Undo is Cmd or Ctrl + Z.
- With nothing chosen in the list (E), walls and floors are dragged like things, a piece at a time by whole squares; the outline shows which piece. What stands
  on it comes along, plants in the way are covered, and dragging an edge of the picked piece makes it longer or thicker. Shift and drag draws a box, over
  several screens too, and all that is in it moves together (`Edit:piece` and `Edit:reshape` in `libs/leveledit.lua`).
- The wheel, - and + zoom out as far as the whole level (0 goes there and back), and everything can be edited from there. From far away each screen is a picture
  made of it once and again when it changes (`Editor:drawFar`), without its lights and moving air.
- Save (Cmd or Ctrl + S) writes the changed screens into `maps/<level>/layout.lua` and nothing else in it, and keeps the file as it was in `level-backups`
  in the game's save folder. Until then the changes are only in the running game.
- In the file, what stands off its square is in the `nudges` of its screen: `{ column, row, right, down }` in pixels, where its letter is in the nearest
  cell (`libs/nudge.lua`). The level tests count in cells and don't see nudges, so a jump that was made longer needs trying.
- Not in the editor: new screens (but for sketches, below), the words of signs, the long roots, golden threads and boughs, and what a story place is built around (its boss, doors, caged lights).

#### Sketches: levels of plain shapes
`just sketch cave` starts a level called `cave` from nothing, in the editor, or opens it again: gray walls, platforms, red spikes, enemies and lanterns, to try
how it plays before it has any art (`libs/sketch.lua`). Only the frog, the enemies and the money have their pictures. There are also
spikes out of the wall behind to bounce on, false walls that hide a room, and cups of money (below).
- A click on "add a screen" beside a screen adds an empty one, and the cross in a screen's corner takes it away; both are there while zoomed out. Undo
  works for them too. Screens are numbered by row and column: 2,3 is in the second row and the third column.
- With the wall, a drag draws a whole box, over several screens too; the right button drags a box of nothing. The rest is as above.
- `R` while playing goes back to the start. F2 has switches for the frog's moves; those it always has in the level are in `abilities` in the file.
- A boss is not in a sketch: a screen with a `K` and a `boss` only says who will be there, and gives the frog what beating it gives as soon as it comes in. `boss = "standin"` is one that isn't designed yet.
- `words = { { "text", column, row } }` in a screen of the file writes on its wall, for the controls.
- What each screen is for can be written in `maps/cave/goals.lua`, as in `maps/first-level/goals.lua`: a sentence by the screen's number. The editor shows it under
  the screen's name, and from so far away that it has no room there, for the screen under the mouse.
- It is saved as `maps/cave/layout.lua`, a level like the others with `sketch = true` in it. Without that line it is painted like them.
- When it is played, a sketch of more than two screens has scenery: moss and leaves for ground, a whole stretch of one kind with a few stones, logs and roots in it, the same behind and in front of the frog, each layer dimmer and more out of focus the further it is from the frog (`libs/underwood.lua`). Nothing of it is placed by hand. It follows from the rows of the level, so every change in the editor or in the file changes it too. The editor itself shows the plain shapes. `scene = "plain"` beside `sketch = true` turns it off. The pieces are 3D models in text, drawn by [Platelet](https://github.com/corasan/platelet): `python3 tools/plateletGen/build.py`.

### Money
Dew pearls (`libs/pearls.lua`, its numbers in `T`; art in `tools/spriteGen/pearls`). They are spent at the snail's shop.
- The shop (`libs/stall.lua`): by the tent, interact (`E`, or up on the gamepad) opens a carved board like the map, and closes it; the snail then says goodbye.
  `GOODS` lists what it sells. A first version: the map of the level costs 30 and is kept until a new game, but buying it doesn't change anything yet.
- A creature the frog has beaten leaves some: a caterpillar 1, a fly 2, an acorn weevil 2, a beetle 3, a bombardier 6, a nuthatch 15. One that comes back while the frog stays about has nothing more on it, so that
  waiting for it earns nothing.
- A leaf cup (`?` in a layout, in painted levels too) holds 10 and spills once, when the tongue hits it. Some `?` side by side make one large cup, with 10 for each.
- They roll and lie where they fall until the frog comes near. What falls into thorns or water comes to it by itself. What is left two screens behind is gone.
- The number is under the lights in the corner. The frog keeps its money when it dies, and in the next level; a new game (`R`) starts at 0.

### Movement
All movement tuning lives in the `T` table at the top of `libs/player.lua`.
- Acceleration-based running with a snappy turnaround.
- Variable jump height (release jump early for a short hop), lighter gravity at the apex, heavier when falling.
- Coyote time (jump just after leaving a ledge) and jump buffering (jump pressed just before landing).
- Double jump, which also lets you change direction mid-air.
- 8-way dash. It refills on the ground or a wall; the player turns blue while it is used up.
  Jumping out of a dash along the ground keeps its speed.
- Wall slide (hold toward the wall) and wall jump. Holding toward the wall while wall jumping makes a
  shorter hop, so you can climb a single wall; the edges of the world count as walls.
- Corner correction: head bumps on ledge corners and runs into knee-high steps slide you past them.
- Tongue poke: pressing attack jabs at once. Short reach (64 px from the frog's middle, with 8 px of leeway all
  round), over in 0.12 s. Downward pokes stay out a little longer. The next poke waits 0.2 s (`pokeCooldown`), so mashing attack
  doesn't pay; after one that finishes off a mob the frog swallows it, and the next waits 0.3 s (`swallowCooldown`).
  Attack pressed meanwhile is remembered (`attackBuffer`), and the poke comes as soon as the tongue is free. A direction pressed up to
  0.05 s after attack still turns a poke that went forward (`aimLate`).
- On the ground, a hit straight ahead pushes the frog back about 8 px (`recoilSpeed`, `recoilTime`), never off a ledge or into
  thorns, and it runs on at the speed it had.
- Tongue swipe: keep holding attack for 0.2 s until the throat puffs up, then let go. Longer reach (about
  75 px) in a wide arc, and 0.35 s before the next one can be ready; pokes still work meanwhile.
- Both aim 8 ways with the direction keys (forward, up, diagonally up, and in the air down and diagonally
  down; on the ground a downward attack goes forward); a swipe aims when you let go. Clinging to a wall, the
  frog attacks away from it. A hit freezes the game for a moment (hitstop) and refills the dash and double
  jump; in the air it also gives a little lift, so hits chain into movement. A creature
  that is hit flashes white, a cut of light goes through it and drops of its light burst out, fall and are drunk
  (`libs/impact.lua`); more of it all for the hit that finishes it off. The final blow to an elite or a boss
  (`elite = true` on its class) darkens the world instead, and the frog swallows its light in its own shape. What isn't
  alive or can't be hurt gives a small white star (`Atmosphere:hitMark`).
- Pogo: a downward poke or swipe that hits an enemy or thorns in the air bounces the frog up off it, so you
  can hop from fly to fly (and off beetles) without touching the ground. Thorns on a wall bounce the frog too, off a
  poke or swipe aimed down and toward them, and push it away from the wall like a wall jump (`Player:kickOff`).
  Ceiling thorns can't be bounced off.
- Dive: a poke aimed diagonally down in the air also throws the frog that way, legs straight out behind it, about 55 px
  each way (`diveSpeed`, `diveTime`), and leaves it a little speed. It ends a rise but never slows a fall. Off what it
  hits the frog turns a front flip, which lasts exactly until it can poke again (the cooldown and `flipRest`, 0.3 s in
  all), so bouncing over and over on one thing has a rhythm to see. A swipe aimed that way doesn't dive.

### The Hollow
The first level, in the crown of a great hollow tree: 53 panes (screens) in `maps/hollow/layout.lua`. The old loop runs from the
dead lantern at the top, down to Tock's room and back up beside it. Over it is the open crown and under it a hall two panes high,
both without walls inside. Seven shrines.

```
                                             [V5 Bough End ] [V6 Two Leaves] [V7 Moths     ] [V8 High Light*]
                                             [V4 No Way On ] [V1 Out of It ] [V2 Boughs    ] [V3 Lantern    ]
[Q Way Down ] [A Dead Lantern] [B Swept Path] [C Thorns     ] [D Small Lights] [V9 Over Wall ] [V10 Next Tree ]
[Y1 Bark    ] [P Hollow Trunk] [G 1st Lantern] [F Two Knocks ] [E Under Leaves] [X Nobody Swept] [V11 Inside It ]
[Y2 Dug Up  ] [O Hollow Trunk] [H Bough Stair] [I Still Air  ] [J Deep Step   ] [R Above Thorns] [S 2nd Lantern ]
[Y3 Summers!] [N Doorkeeper  ] [M Doorstep   ] [L Long Hold  ] [K Leaves Keep ] [U Old Climb   ] [T Dark Fork   ]
              [W1 His Floor  ] [W2 Ticking   ] [W3 Under L   ] [W4 Lantern    ] [W5 Ledges     ] [W6 Hollow     ] [W14 Rollers   ]
              [W7 Low Light* ] [W8 Walks Here] [W9 Way Up    ] [W10 Dry Pool  ] [W11 Thorns    ] [W12 Ground    ] [W13 Doorkeeper] [W17 Doors!]
                                              [W15 Swept Away] [W16 Under Thorns]
```
`*` is a light to set free, `!` a place for an optional boss. A shaft joins M and W2. What each pane is for is in
[maps/hollow/DESIGN.md](maps/hollow/DESIGN.md).

**The open crown is one great tree** (`tree` in the layout, `libs/bigtree.lua`). Its trunk rises out of the wall between D and V9, in the
middle of the V panes, and its boughs reach out to both sides. The trunk and the big boughs are listed in the layout; every leafy
shelf then gets its own branch from the nearest of them, so a shelf can be moved or added without touching the tree. All of it is
painted behind the shelves and none of it is solid: the crown stays open, and the frog jumps past the trunk.
The shelves up there are mostly two cells wide and up to four apart, many of them a leaf that folds under the frog. Where a gap is wider,
a steady fly hangs over it (`steady` in the pane, `libs/fly.lua`): it leaves the frog alone and glows brighter, and a diagonal poke down
on it carries the frog across. The long shelves on the boughs below catch a miss, so that a fall costs a pane and not the climb.
`tests/crown_test.lua` gets the real frog over each of these gaps.

**Two lights hold Tock's door shut** (`knots` in the layout). They hang in root cages in two far corners, and a poke opens a cage for
good (`libs/knot.lua`). Nothing is said about it, it is shown (`roots` in the layout):
- **The roots** (`libs/root.lua`): each cage hangs from a long root that runs through the level to the door, with lights going along it. Opened,
  it goes dark and slack toward the door. There the first hangs limp, and the last stands until the frog walks up to it, and falls.
  The door is a sprite (`tools/spriteGen/doorroots.js`), and the long roots are shaded in the same colors so that the two join.
- **The two places** (`libs/kept.lua`): the high one is looked after, the low one hasn't been for long. The strokes on the wall are `tally` in the layout.
- **The freed lights** (`libs/freed.lua`): they go ahead of the frog, wait for it at resting places, and end at the lantern beside the door, which burns
  brighter for each cage until Tock is beaten.

Either can be first:
- **The high light** (V8): from D up into the open crown and east over V1, V2 and V3. V6 and V7 are the harder, higher way. Behind V8 the
  next tree goes down to S, and back up again.
- **The low light** (W7): from T down into the hall. Along the ground is the safe way, the ledges over it (W5, W4, W3) the quick one.
  From W9 shelves lead up to L, just before the door.

A fall in either place costs time, not health: it ends in the pane below. The older hard shortcuts still go only down: C to F, F to I and
J to K between thorns, and X, moving obstacles over thorns, from E to R.

**Two optional bosses,** the first behind false walls (cells that look like wood and let the frog through):
- **The other doorkeeper** (W13), past the east end of the hall. Latch, a house centipede with a door that leads nowhere: he comes out of all the others.
- **Four summers down** (Y3), at the end of the warm rooms (Z), so only with the double jump from Tock: gold light spills from their way in, five cells over the
  ground under the low light (W7), where everybody passes before Tock (`spill` in the layout). From her a wall lets the frog out into the trunk, which can't be opened from there
  (`shutFrom`). `tests/warm_test.lua` gets the real frog over each of their gaps. Rime, a moth who hung herself up
  to sleep for one winter and is still waiting to be woken, under the amber of four summers.

![The Hollow, with the ways to both lights, the shortcuts, the false walls and the way back](concept/hollow/1-map.png)

The times on the map are estimates, not measured: 8 seconds a pane for someone who knows the way and 20 for a first visit, 1.5 to 5
minutes for Tock, and as much again for each optional boss in the 100%.

The frog starts with only the single jump and the poke (`Player:setAbilities`); `abilities` in the layout lists what else
it has. Tock's light gives the double jump, the only way up the trunk and onto the ledge by the dead
lantern, where a tunnel goes down to the Cradlewood.

The level has no tiles. `libs/terrain.lua` paints each pane from its ASCII: it wears the corners of the ground round, then
fills it as a tree, in one of three styles (`place`: canopy, boughs, trunk): bark on the outside, heartwood with its growth
rings sinking into dusk inside, no soil. It runs on four threads while the game starts. Collision stays on the 32 px grid.
Painting is slow, so `libs/scenery.lua` keeps each painted pane in LÖVE's save folder (`scenery/`) and the next start only loads it.
A pane whose layout or painters' code has changed is painted again by itself, so there is nothing to clear by hand.

**The distance is six depths deep**, in every level, and moves in parallax. `DEPTHS` in `libs/terrain.lua` says how far each lags
behind the camera, from the sky (half) to what stands right behind the ground (not at all). Most panes fill the view and hold
the camera still, so the depths also shift a little with the frog (`LEAN` in `main.lua`). Every painter of a distance (`BACKS`)
is called once for each depth and paints what belongs in `job.depth`. A depth is a world of its own, smaller by its lag: place
things in it by `job.wx` and `job.wy`, and use `job.at(y)` for a height in the real world, such as the water's.
In front of it all, `libs/veil.lua` lets dark leaves, roots and grass pass by faster than the world (sprites from
`tools/spriteGen/veil.js`). They keep to thick wood at the top and foot of a pane, and stay out of
boss rooms. Nothing in front ever fades, and none of it may hide what hurts, moves, walks, carries the frog or is to be used: `KEEP`
in `libs/veil.lua` says how much room each letter of a layout needs, and `build.py` writes down how far each shape reaches
(`sprites/places/*-spans.lua`). A new letter for something important has to go into `KEEP`.
The Hollow goes further, as the standard for the rest: its three styles paint five more depths between the others (the halves in
`DEPTHS`: clouds, more crowns, mist, moonlight, creepers), and it has three rows of leaves in front instead of one. Nearest of all
stand low black hills of fern, roots and mushrooms, and a few hanging boughs (`FRONTS` in `libs/veil.lua`, `tools/spriteGen/front.js`), few
of them, at three distances (`LAYERS`). They keep off all ground the frog can stand on, and hold still while the camera only glances past
the pane (`GLANCE`). They are drawn over the light, so that no lamp flickers on them.

The Hollow looks as if seen by a camera focused on the frog. Its ground, walls and ceilings are no dark wood with plants on it: they are
themselves a heap of moss cushions, oak leaves, logs, roots, mushrooms and stones, down to the edge of the view (`libs/heap.lua`; the pieces
are painted by `tools/spriteGen/heap.py`, some 170 of them, and of each kind the one is taken whose twins are furthest off). What lies there goes by the area (`OF`): green in the canopy and the boughs, bark, dry leaves and
mushrooms in the hollow trunk. The same heaps stand behind, larger and paler in the fog, and two darker ones slide before the wood. In front are
a few black limbs and leaves, never over ground the frog stands on, thorns or anything to read or use. All of it follows from the rows of the
layout. Around thorns the wood stays bare, and that is the sign for danger.
How blurred a layer is grows with how much faster or slower than the ground it goes by, before and behind alike (`LENS`). Each layer keeps one
speed all over the level, as before a real camera (`lag`, `up` in `LAYERS`; `Air.depth` in `libs/air.lua`).
Further off, `libs/moss.lua` (`tools/spriteGen/moss.js`) lays pale masses of leaves, great trunks, mist and twisted branches. `libs/air.lua` puts
the fog between the layers and the dark deep inside the wood (`SHADE`). Ferns, foxgloves, saplings and tall mushrooms stand right behind the
frog and give way to it (`libs/grove.lua`). A pane is one draw for each layer, laid a little every step before it comes into view. The heap over
a false wall goes away with the wall. A faint vignette darkens the edges of the view in every level (`VIGNETTE` in `libs/lighting.lua`).

`just grotto` opens a study of those layers, not part of the game: three screens after a screenshot of Silksong's Moss Grotto
(`maps/grotto`, `libs/grotto.lua`). There every distance is one whole picture, painted from the layout by `tools/spriteGen/grotto.py`: the
ground itself is a heap of moss cushions and stones, the same cushions stand pale in the fog behind, and in front are black branches
and leaves, the nearer the more blurred.

What grows, hangs and stands there is `libs/decor.lua`: sprites from `sprites/places`, at the mobs' pixel density. It puts
them where the layout has them, and adds moss, shoots, leaves over the corners and lichen (in the Cradlewood willow twigs)
hanging from the undersides where the layout has nothing. Most are drawn before the ground, which hides their roots, so they
grow out of it. Plants have four frames, from still to bent, and lean with the breeze. The floating shelves (`=`) are boughs
grown over with leaves; inside the hollow trunk they are bare. The thorns are still, dark brambles with pale hooks. They
grow out of the ground beside them:
`^` from the floor, `v` from a ceiling, `>` from a wall on their left and `<` from one on their right. Thorn cells
stacked away from their ground make one taller bramble (`libs/thorns.lua`, shared by the drawing and the hit areas).
A pane can have other spikes than emberthorn (`spikes` in the layout): `splinters`, heartwood broken along the grain, or
`cutgrass`, sedge with a toothed edge, for the low rooms of the Cradlewood. They hurt and bounce the frog just the same.

**Each level past the great tree is made of something else.** `libs/looks.lua` says of what: a pane's `place` still says what
it is (open sky, tree, water), its look only how it is dressed. A layout gives its looks by place, or by the letters of a
pane's id (`looks = { willows = "stand", N = "nest" }`). `libs/wilds.lua` paints their walls and backgrounds, and the sheets
named `-wilds` in `sprites/places` hold the plants, ledges, spikes, obstacles, hazards, gates and lights of all three:
- The Tangle: woven red twigs and silk, blackthorn for spikes. Its ledges hang on threads.
- The Flagmead: soil under turf, yellow flags and thistles. Its ledges stand on stalks.
- The Rushes: cattail stems, straw, and the grey paper of the nest. Stems broken along the grain are its spikes.

What hurts and moves is in `libs/blade.lua` (sprites from `tools/spriteGen/blades.js`), every timing in its `T` table. All
of it shows what it is about to do first, costs what thorns cost, and ends in the pale points nothing harmless has:
- `H` a lash, a cane on a floor or under a ceiling that draws back and whips over to its other side.
- `j` a reaper, a broken bough that swings from the ceiling. A poke from above bounces off it.
- `V` stakes that come up half a second after the frog steps on them: running across works, stopping doesn't.
- `I` a horned chestnut that drops when the frog passes below, and grows again.
- `E` a teasel, which only stands there, to be bounced on. In the first level it is spikes growing out of the wall behind (`tools/spriteGen/teasel.js`).

A fallen trunk (`$`, `libs/windfall.lua`, sprites from `tools/spriteGen/windfall.js`) shuts an opening three cells high until the tongue has hit
it three times, from either side; a swipe counts as two. Every hit breaks pieces off, the last one bursts it, and the way stays open until the
game is started again. It is dry and splintered and fills its whole opening; felled logs (`l`) can't be broken. So far there is one, in the
Hollow, between E and X.

The snail's shop (`shop` in a pane of the layout, `libs/shop.lua`) is a room to rest in, so far in the Hollow, beside T. The snail shows the
frog its tent when the frog stops there, and says goodbye when it goes. It sells nothing yet. In its pond (`_`) the frog swims: it sinks slowly,
and every jump is a stroke up (`swimGravity` and what follows it in `libs/player.lua`). Unlike the water at the foot of a level, this does no harm.
All of it is drawn by `python3 tools/spriteGen/shop/build.py`, about 750 pictures with one byte to a pixel, which `libs/pictures.lua` reads
on a thread when the frog comes within a pane of them.

What there is to play with in the Hollow is in `libs/toy.lua` (sprites from `tools/spriteGen/toys.js`). It gives nothing, hurts nothing and
blocks nothing, and is as it was when the frog comes back to the pane:
- `0` reeds. The tongue cuts each stalk where it hits, and running through bends them.
- `1` a seed clock: its seeds fly off on the breeze when it is struck or run into.
- `2` a puffball that blows its spores when it is struck or landed on, and fills again.
- `3` swept leaves, scattered in two kicks or one landing.
- `4` a shy fern that rolls up at a touch.
- `;` bells of light. Those in the same pane answer the one that is struck, the nearest first.
- `!` a chime, whose husks swing and knock together.

In every level the plants of `libs/decor.lua` give way to the frog and its tongue, and hanging lanterns swing when they are hit.

Thorns and enemies get a faint steady light, dimmer than the frog's (`draw` in `main.lua`).

### The signs
Eight in the whole level, on purpose: they should feel found, not handed out.
Small boards in the level; a key floats over one the frog stands by. Interact opens a close-up of its planks, and
interact, jump, attack or Esc closes it. `libs/carving.lua` draws both, with the words scratched in from its own little
alphabet (small letters, `.` `,` `'`). A sign in the layout is `{ "words", life = 1, picture = "jump" }`: `life` is how old
the wood is (1 the oldest) and `picture` the carved hint (`walk`, `jump`, `poke`, `bounce`, `over`, `twice`), which shows gamepad buttons if
one was used last. With `firefly = true`, as on the sign before the first lantern, that life's health firefly comes to look
at the mark after a second.

### The map
One big board for the whole level (`libs/map.lua`), opened with M, Tab or the gamepad's Back button. It opens around the frog.
`just map tangle` opens a level on its map with all of it explored, what false walls hide too (`just map` for the Hollow).

| Action | Mouse | Keyboard | Gamepad |
| --- | --- | --- | --- |
| Move | drag | direction keys | left stick / d-pad |
| Zoom | wheel, towards the pointer | E / Q (or + / -) | right / left bumper |
| Back to the frog | | jump | A |
| Choose a lantern the frog has lit, or the dead one | point at it | F, one after another | X |
| Go there | click | tongue | Y |

The furthest zoom shows the whole level. Small red dots are the enemies: where they are now near the frog, where they live
further off. The game waits, so from there each only plays at moving like its mob (`WALKS` and
`MOVES`): a beetle paces its ledge, a fly buzzes, a ring of whirligigs turns. That a level is made of panes is not for the player to know, so the map
shows neither their edges nor their names. The map is drawn from the layout, so it never needs updating by hand. It is carved into planks
with the same tools as the signs (`libs/carving.lua`), again each time there is more to show: bluish under the open sky, dark inside
a trunk. It shows the panes the frog has been in, with shrines (the lit one glows), the dead lantern, the sealed door and
the frog. A dotted trail marks a way out that hasn't been taken yet. Restarting clears it.

Every lantern the frog has lit before glows a little, and the frog can go to it from anywhere (`goToLantern` in `main.lua`). It arrives as if it had walked
there: full health, and that lantern is where it comes back to. The dead lantern at the start can be gone to as well, though it never lights: it gives no health, and the frog still comes back to the last one lit.
Only from a guardian's room with its door shut there is no way out.

### Tock
The boss of the Hollow (`libs/tock.lua`; every number is in its `T` table). `just tock` starts at his door, skipping the level.
Roots shut the door when the frog walks in, and he starts over if it dies.
He greets you only the first time.
- He can be hurt at any time, and his health is never shown. Every 8 hits turn him over: a bark plate comes off and he lies there, harmless,
  for 2.2 s. Nothing in a fight gives a light back. Then he clicks, takes wing and dives.
- Six moves, each with one answer: he **charges** (jump over him; with a wall close behind you he crashes and is dazed), **tosses** his head
  (step back), **hops** over you (don't jump) and **dives** in one curve at the seal on the floor, which runs ahead of you (turn back when it stops).
  Two are magic: the **toll**, his tally marks running out along the floor (jump), and his three **keys**, let go of as he flies over you, each
  shooting to where you were, but the last to where you are going (run, then turn back).
- Every plate gone makes him a little faster, and after the first he joins two moves together. After all three he clicks again at the top of a dive, and crashes and
  dives shake a cage loose above the frog (all but two).
- `Tock:animate` eases how he turns, tilts and springs back into shape, and `Tock:drawSmeared` is the shader that drags him out behind himself when he is fast.
- After hurting the frog he waits a moment, one claw held out to it, before the next attack. At the end he doesn't get up. Touching his light gives the double jump
  and opens the door and the cages.

The music is written as notes in `libs/score.lua`. `luajit tools/soundGen/score.lua hollow game` plays it into `music/` for the game (after every
change to the notes; on macOS) and into `concept/music/` to listen to. So far the Hollow, the Cradlewood, Tock, Latch and Rime have any.
Rime's violins are recordings (`tools/soundGen/violin`, from VSCO 2 Community Edition, CC0); every other instrument is made in code.
A level's dies away while a guardian is awake and starts anew after the fight; a guardian with a `theme` has its own until it falls.

Every sound is made in
code, without any sound files: the frog's moves in `libs/frogsound.lua`, everything else in `libs/forestsound.lua`. `libs/voices.lua` says which
sound goes with what a mob, hazard or obstacle does, `libs/ambience.lua` what each place sounds like, and `libs/sound.lua` plays them, quieter
and to the side the further off they are. `luajit tools/soundGen/forest.lua` (and `frog.lua`) writes them to `concept/sound/` to listen to.

### The Cradlewood
The second area, willows standing in still water: 98 panes in four regions of the map, in
`maps/cradlewood/layout.lua`. West over the crowns, by the boughs or by the open high crown above them, and back along the water to
Hush's door, which opens when three of four lights are free. Three hard rooms cut it short (3Q, 3R and 4R, in its DESIGN.md). `just cradlewood` starts
there with the double jump, `just cradlewood 3B` in a pane. What isn't built yet (what lies behind Hush) is listed at the top of its
[DESIGN.md](maps/cradlewood/DESIGN.md).
- Cradles (`libs/cradle.lua`): poke the knot and the light goes free for good; the empty cradle drops and can be stood
  on, sinking slowly under the frog.
- Reed skaters (`libs/skater.lua`) guard their stretch of water. When the frog comes over it, low enough to reach, a
  skater turns to face it and crouches with its thorn drawn back and aimed up at the frog (the warning, its eye
  flaring; it backs off a little if the frog is too close). Then it dashes in and stabs up, thorn pushed out, and rests
  a moment. So lingering on a log just above the water is dangerous. They hurt to touch, and in a lunge so does the
  thorn along its length. The thorn is drawn on its own, aimed (the last cell of `sprites/cradlewood/skater.png`). A downward poke bounces off them and pushes them
  under; two hits kill one, it sinks, and a new one glides out where it lived 6 seconds later.
- Every other time, with open water before it, a skater rides a wave instead: the water draws up under it (the warning) and
  carries it at the frog, high enough for a log. Poke the stitches in the water to bring it down, or land on the wave's
  back to be thrown up.
- Baglings (`libs/bagling.lua`) drop when the frog walks under them. They can only be poked while they sit dazed. Asleep near
  the frog they dream: a pale moth flies slowly to it. The dream never hurts, but touching or poking it wakes her and she drops.
- The water mirrors the pane above it (the shader in `libs/lighting.lua`). Falling in costs a health.
- Four optional bosses lie off the main way (2Q, 4Q, 5P and T). See [below](#the-four-off-the-path).
- `hum` in the layout sets how loud Hush's humming is in a pane (`Sound.hum`). It is music too, so the
  music volume turns it; every other sound follows the effects volume.

### Hush
The boss of the Cradlewood, a giant bullfrog (`libs/hush.lua`; every number is in its `T` table). `just hush` starts at him, skipping the level.
What he shares with Tock (hidden health, breaks, chains, the door) is in `libs/boss.lua`; a pane names its
guardian with `boss` in the layout.
- An empty room, and he fills a quarter of it. Every 10 hits throw him over for 2.2 s.
- He **lashes** along the floor (jump), **swipes** over his head and down (step back), **leaps** onto you (go toward him, under
  him) and **bellows**: four lights go up and come down where you are, one after another (keep walking, one way).
- His throat counts twice while it swells. Stay inside him after an opening and he leaps.
- From the second break on he is faster, joins his moves in twos, sends waves along the floor when he lands (jump), and
  **swallows**: he draws the air in, and you with it (run).
- Beaten, he opens his mouth and the lights go up. His own is left, and gives the cling.
- He is drawn by `tools/spriteGen/hush.js`.

### The four off the path
Each has its own file and its own `T` table; what they do alike is in `libs/boss.lua`. Beaten, each gives a small gift (`Player.GIFTS`).
- **Briar** (2Q, `just briar`), a shrike in a crown of thorns. What she throws comes back, and the floor flowers under you. Every fifth poke counts twice.
- **Vesper** (4Q, `just vesper`), an owl with a moon in each eye. She shuts them and is gone, and burns whatever she looks at. The frog's light reaches further.
- **Molt** (5P, `just molt`), a cicada. The skin she climbs out of does what she has just done. You are on your feet sooner after a hurt.
- **Stilt** (T, `just stilt`, after Hush), a harvestman as tall as his room. The legs he lets go of fight on. You slide down walls more slowly.

### The five off the thread
In the Tangle, made like those four.
- **Withy** (P, `just withy`), a stick bug you take for a branch. She is her own bow and arrow, and whatever she lies on grows. Your tongue reaches a little further.
- **Snarl** (L, `just snarl`), three rats tied by their tails: a wheel, a flail and a rope. Every tenth mob you finish off gives a firefly back.
- **Eddy** (U10, `just eddy`), a drowned otter under moss. He throws his pool at the roof, and one dry place walks through the rain. You swallow faster.
- **Dirge** (G13, `just dirge`), a blind mole. The floor is his organ, and you can see what he sings coming. After a hurt your pokes count twice for a while.
- **Cleave** (M, `just cleave`, after the spiders), a mantis whose cuts hang in the air and open a moment later. Your dash is back sooner.

### The heron
The guardian of the sixth level, the sparse reeds, which for now is only her water and the ways to and from it (`maps/sparse/layout.lua`). `just heron` starts at her, `just sparse` at the shrine before.
- You fight on a mirror (`glass` in a layout: water that holds). Where her bill comes out of it, it cracks, and then hurts for four seconds.
- She **stabs** (step aside; her brow counts twice while the bill is stuck), **stomps** (jump the wave), drags a **wing** back to her feet (jump), and **kicks** whoever stays at her legs.
- When she stands stock-still, her **reflection** strikes from below: keep walking.
- From the second break on she flies: over you, then her reflection back under the water, and then the **dive**.
- Her light gives the swipe. She is drawn by `tools/spriteGen/heron-boss.js`, on the concept's bird in `heron.js`.

### The Swallower
The guardian of the wet meadow (`libs/swallower.lua`, `just swallower`), a grass snake longer than her room. What looks like islands in her pool is her.
- You stand on her coils (`+` in the layout). Before one goes under, its lights go out. In between her head hangs over the pool, in reach of a jump.
- She waits to be fed first. Then she **strikes** along the ground (jump), drops her **weight** on you (aside), comes up under a coil (off it), sends a **lump** of light through herself (hop over it) and sweeps with her **tail** (don't jump).
- At the second break she swallows the light in the room, and pulls a **noose** tight round you (double jump). Her own lights show what is coming.
- Her light gives the **spit** (`libs/spit.lua`): one light at a time, in an arc. It shines where it lies, opens shut buds (`|` in a level with `buds`), and comes back. It costs nothing and hurts nobody.
- Her head is drawn by `tools/spriteGen/swallower.js`; the rest is one strip of skin (`swallower-skin.js`) laid along a line every frame.

### The runner
**Fleet** (`libs/fleet.lua`, `just fleet`), a stoat, is the optional boss of the wet meadow (N, the Warren).
- She throws the light she carries, and a moment later she is where it is: watch the light. Poke it out of the air while it has a ring round it, and she trips.
- She **flings** it past you (jump), kicks off the **walls** (don't jump) and **dives** (toward her), **claws** twice and bites (back, back, jump), and **pounces** (toward her).
- From the second break on it is winter: she runs a **ring** round the whole room (jump twice) and comes down in a **flurry** of three (aside each time).
- Your first poke right after a dash counts twice. She is drawn by `tools/spriteGen/fleet.js`, on the concept's stoat in `stoat.js`.

While a boss's door is shut the camera holds on its room, so that no warning is out of sight.

### The intro room
The old training room is six panes on a 2D grid. The panes join up with no edges between them: the
camera follows the frog (`libs/camera.lua`), and the panes around the frog's own are drawn and
running too, each in its own coordinates. Sides with no pane beyond are invisible walls. A false wall (`7`) and the
places that only false walls lead to are covered with wood, on the map too, and the camera doesn't look there, until the
frog goes in: then the cover fades and the camera may pan over (`Room:findAreas` in `libs/room.lua`; nothing to mark in the layout). The camera only
looks into a neighbour through an opening in the edge between them, never through solid wood. Where two kinds of
place meet at an opening (the canopy down into the boughs), both panes are painted fading into each other's style
(`blendStyles` in `libs/terrain.lua`), so there is no line. The camera holds still while the frog
fights, hops about or drops a shelf, and glides after it once it runs on, falls further or stands clearly higher or lower (`T` in
`libs/camera.lua`). It looks down a hole once the frog is right beside it. A corner it can see with no pane there is painted as solid wood (`fills` in
`libs/room.lua`).
Panes marked `openTop` in the layout (The Canopy and Thorn Chasm, which have nothing above them) have no
ceiling: the frog can jump off the top of the screen and drops back in. Meanwhile a marker with its portrait
slides along the top edge right under it (`libs/marker.lua`). Walls above the screen can't be clung to.

```
            [D The Canopy ] [E Thorn Chasm]
[A Hollow] [B Beetle Bluff] [C The Chimney] [F The Shrine ]
```
A teaches running and jumping, B the double jump, C thorns and wall jumps (climb the chimney up into D),
D the tongue (flies and branch logs), E the dash (then drop down the shaft into F), and F the pogo over a
thorn pit to reach the shrine. Signs explain each move when you stand next to them.

Thorns and water cost one health and send the frog back to the last solid ground it stood on that is
at least 48 px from any ledge (which may be in another pane), after a short fade. A pane's enemies start fresh when it comes
into reach (it or a pane next to it is the frog's), and keep going until it is out of reach again.

The room is drawn as ASCII in `maps/intro/layout.lua` (legend at the top of the file), and looks like the Hollow: each pane
has a grid position (`gx`, `gy`), a title, a `place` and its sign texts, and editing the file is all it takes. The old single
test level (`maps/gameMap.lua`, `maps/testMap.tmx`) is no longer loaded.

### Health and dying
Health is the row of fireflies in the top-left corner (`libs/hud.lua`). The frog starts with 3; touching an
enemy or falling into thorns or water costs one, and the rightmost lit firefly flickers out but stays in the
row, dark. `Player:addMaxHealth()` adds a slot, up to 5, for future pickups (none are placed yet).

Shrines (`S` in the layout, `libs/shrine.lua`) are checkpoints: a wicker lantern hanging from a carved post.
Touching one refills health and makes it the place the frog comes back to after dying. A shrine starts empty
and dark; the first touch sends fireflies spiralling up out of the reeds into the lantern until it glows and
lights the area, with fireflies circling it. Only the current checkpoint stays lit: one visited before keeps a
dim glow. Coming back to the lit lantern hurt gives a pulse of light. The only shrine so far is at the end of
The Shrine pane.

Losing the last health plays the death sequence (`libs/death.lua`): the game freezes for a beat, the frog
flips belly up (floating on the water if it fell in), and the dark closes in on a shrinking pool of light
around it while three fireflies drift up and away. Then the death screen shows the death count (the only
place it appears) and waits for jump to try again at the last shrine, or the start, with full health.
R restarts from the start with full health.

### Enemies
From the Cradlewood on, beetles and flies have a power each (in the Hollow they are `plain`). A beetle's shield keeps the
blows it turns away: with three of its spots lit it lifts the shield high (the warning) and gives them back in a wave of
light, which also takes other mobs, and is then dark and open. A bog fly that was missed, startled or has darted past looks
like three for a while: only the real one glows.

Spiky caterpillars (`libs/caterpillar.lua`, `z` in the layouts) are the first mob anybody meets, on the Swept Path, and turn up here and there all over the Hollow. One inches back and
forth around its spot, three slow steps to each side, and pays no attention to the frog: it has no attacks and only hurts to
touch. It takes 1 poke, which presses it flat where it is until it fades, and it stays away until its pane comes to life again. While its front holds on it pulls its tail up and its
back arches, then the tail holds on and the front reaches out; what holds on never slides on the ground.

Swamp beetles (`libs/beetle.lua`) crawl back and forth on their ledge, turning at walls and edges.
When one sees the frog on its ledge, in front of it or close behind (then it stops and turns round first), it swings its wing cases up as a shield, scrapes the ground for a
moment (the warning), then charges in a straight line. The shield turns away pokes and swipes from the front and pushes
the frog back; its back and top are soft, so jump over it and hit it from behind, or pogo off it. It skids to a stop at
an edge or once it hits the frog, but running into a wall stuns it for 2 seconds.
Touching one knocks the frog back with a moment of no control, then a second of invulnerability (blinking).
Mobs have health, never shown (`hp`, from `health` in each enemy's tuning table). A poke takes `player.damage` (1 to
start; upgrades raise it) and a swipe twice that (`Player:attackDamage`). Beetles have 2, flies and baglings 1, so a
swipe flips a beetle off the level and so do two pokes. A hit that leaves some health shoves the beetle back (never off its
ledge, and less from far away, so a held swipe still reaches it) and dazes it for 1.5 seconds. Health stays down until
it crawls back, after 4 seconds, blinking and harmless while it fades in.

Bombardier beetles (`libs/bombardier.lua`) are an elite: three in the Tangle (`Q` in the layouts), big, with 6 health. One that
sees the frog, on its ledge or over or under it, turns its back on it, and two lights brighten in its belly (the warning) while the
cannon on its tail follows the frog. It has five ways to aim: level, and two slants up and two down. The cannon stops 0.2 seconds
before the shot, so move then. It can't aim straight up, so from under a frog right over it, it scurries off to where it can.
Its shell turns away pokes from behind and downward ones only bounce off it, so hit its face, or any of it in the 1.4 seconds
it is out of breath after a shot. Hits don't stop or shove it. A beaten one stays away until its pane comes to life again.

The mobs below share a base, `libs/mob.lua`: health, being flung, coming back, and a table that says what to do in each mode.

| Mob | Where (letter in the layouts) | What it does | When to hit it |
|---|---|---|---|
| Acorn weevil (`weevil.lua`) | First level (`:`, under a ceiling) | Walks upside down on the ceiling. With the frog near below it stops and wiggles (the warning), then drops straight down. Missed, it stays on the ground, a slow walker | While its snout is stuck in the ground. Or poke it off the ceiling: it lies on its back, harmless; 2 health |
| Nuthatch (`nuthatch.lua`) | First level (`/`, beside a wall), an elite, only two | Climbs a wall to a little above the frog, taps twice (the warning; its aim is fixed at the second) and lunges in a straight line. From half its health on it also raps a seed loose from the ceiling over the frog | While its beak is stuck. On the wall one hit counts, then it hops up out of reach; 6 health. Stays away until its pane comes to life again |
| Mole cricket (`cricket.lua`) | Tangle, Flagmead (`G`) | Swims after the frog's steps with its cap and lamp out of the soil like a fin, stops as its lamp shines up (the warning), leaps in an arc to where the frog is heading and dives back in, mostly twice | In the air; run under it or jump aside. Roots are safe; 3 health |
| Water shrew (`shrew.lua`) | Tangle, Rushes (`R`) | Never stops: sniffs and rushes past, biting; next it is sucked into its snail shell, which whirls off in hops and turns back for the frog. Hit while it runs, it hides in there at once | Dizzy, when it falls out of the shell, or while it eats a fly it was led to: harmless both times. A poke sends the shell the other way; 3 health |
| Horsefly (`horsefly.lua`) | Flagmead (`U`) | Sees only what moves: whines, then dives at where the frog is heading. What it stings stops: the frog loses its dash, a swinging log or leaf hangs still to stand on, and the fly dives faster | Stand still until it is close, or once its thorn is stuck. A poke gives back all it took; so does waiting 9 seconds |
| Mayfly (`mayfly.lua`) | Flagmead (`*`) | Harmless. A swarm rises for a few seconds; each throws the frog up once, and then everything but the frog is slow: longest from a rose one (dawn), less from a blue one, hardly from an orange one | Never |
| Crested newt (`newt.lua`) | Flagmead (`%`) | Rears up and poisons the ground where the frog stood. Where there is ground for her, his partner rises in green flame beyond it; they dance, shut their eyes (the warning), and an arch of fire joins them: stay low | From the front, while he is up, which also ends the dance; 3 health |
| Leech (`leech.lua`) | Rushes (`~`) | Loops closer, stands up (the warning), reaches, and drinks a light. Then it takes the frog's shape and hops off with its double jump, up onto ledges | Any time. A poke gives back the light and the jump; so does waiting about 9 seconds |
| Whirligig beetles (`whirligig.lua`) | Rushes (`@`: a ring of six) | Turn faster the nearer the frog is. Two rings in a pane are a pair: hang about over one and a well of stars opens in both; drop into it and the other throws you high | From the side, which also shuts the well; from above the frog bounces off and it ducks under |
| Grass snake (`snake.lua`) | Rushes (`&`), an elite, only one | Plays dead, rears up, draws back (the warning), strikes in a line. Hurt, it plays dead again, twice in the fight, slips out of its skin and hides at the other end of the mat, while the pale skin fights on | Its head, right after a strike. The skin falls to one such hit but that doesn't hurt the snake: poke where its yellow flowers glow low in the reeds; 5 health |

Bog flies (`libs/fly.lua`) buzz around their home spot. When the frog comes within reach one hovers just out of the
tongue's range, pulls back buzzing hard (the warning), then darts at where the frog was and a little past it, and hangs
tired for a second: the time to catch it. A tongue attack that hits nothing close by makes it dart aside, at most once
every 1.5 seconds, but a downward one doesn't, so flies can still be bounced on. Now and then, left alone, a fly
with a dead bough near its home (`i` in the painted layouts: not solid, growing up from the ground or out of a wall)
sits on it for a few seconds and rubs its legs, harmless. Moving near it wears its nerve down (its wings lift) and standing
still calms it, so creep up a few steps at a time; hurrying or missing startles it into a swoop. After a sting the fly backs off for a moment. The tongue catches a fly and reels it into the frog's mouth; it comes back
home after 5 seconds. Flies in mid-air make good targets: each catch refills the dash and double jump.

Enemies never leave their pane: beetles turn around before its edge, and flies stop there and lose interest in a
frog that has jumped above it. (A knocked-out beetle still tumbles off.)

F1 shows the walls, logs, thorns, enemy, frog and tongue hitboxes (and each fly's chase range).

### Art
Everything is pixel art drawn by scripts; run them from the repo root.
- `python3 tools/platelet/build.py` draws the acorn weevil and the nuthatch with [Platelet](https://github.com/corasan/platelet), from a small 3D model of
  each: every picture of every pose is drawn anew. The poses are listed in that script.
- `python3 tools/spriteGen/build.py` draws the frog and the mobs with [LibreSprite](https://libresprite.github.io): the frog in
  `sprites/player`, Tock and the mobs in `sprites/enemies`, the reed skater and bagling in `sprites/cradlewood`.
  Name one to draw only that one. They have twice the map's pixel density: 1 art pixel is 1 screen pixel.
  - Each gets the sheet the game loads and an `.ase` beside it, with a layer per body part and the animations tagged, to
    open and edit in LibreSprite. Drawing it again replaces hand edits.
  - `tools/spriteGen/build.py` lists each one's cell, layers and frames; `kit.js` has the shared drawing, `<name>.js` the poses.
    [How to draw a new one](tools/spriteGen/README.md), step by step.
  - The frog's sheet has every frame twice, the second time with its throat puffed up. `sprites/player/frog.lua` says which
    frames each animation has, and holds each attack's mouth position and tongue hitbox per frame: the art follows those.
  - Tock's sheet has a row for each number of bark plates left. His layers `plate1` to `plate3` are the plates.
  - The bosses move with pictures drawn between their poses, and a `.lua` beside each sheet says where they are (`libs/figure.lua` plays
    them). The dust, sparks and light they throw up are in `libs/flourish.lua`. Tock, Latch and Rime have theirs drawn too, with their
    attacks: `tools/spriteGen/magic.js`.
- `love tools/conceptGen` writes `concept/cradlewood`, pictures of the second area (not used by the game).
- The same script draws the places: `flora`, `shelf`, `trail`, `thorns`, `hanging`, `bough` and `gates` in `sprites/places`, the
  `shrine` (its post, and its lantern empty, dim and lit; the game sways it and adds its light and fireflies) and the
  `cradle`. `swamp.js` has the materials they share. [Before and after](concept/places/before-after.png).
- `love tools/fireflyGen` writes `sprites/hud/firefly.png`, the health fireflies: 4 wing positions, with the lit
  lantern as a separate layer, in two sizes (the small ones leave a dead frog).
- `love tools/iconGen` writes `sprites/icon.png`, the game's icon in the Dock or taskbar, from the frog's sheet. Run it again when
  the frog is redrawn.
- Mobs and health fireflies have the frog's pixel density; `tools/bugKit.lua` holds the drawing helpers the LÖVE
  scripts share. `tools/frogGen`, `flyGen`, `beetleGen` and `tockGen` drew the old look and are no longer used.
- `tools/shrineGen`, `cradlewoodGen` and `tilesetGen` drew the old look of the places. Don't run the first two: they would
  replace the new shrine and cradles. The tileset is only used by the old Tiled maps.

### Lighting
`libs/lighting.lua` multiplies the scene by a light map: a dim blue ambient plus coloured lights. Lampworts,
lanterns, glowing mushrooms and cages in a layout light up automatically (`placeLights` at the top of that file). `libs/atmosphere.lua` adds fireflies, mist and the
water at the bottom of panes with nothing below them.

The light and fog of the Hollow are in `libs/haze.lua`. Its shaders work on a picture of half the size, a dot to each pixel of the art, that
stays put on the world. `AREAS` gives each part of the tree its color, makes its background darker (`dim`), so that lamps and the frog are the
brightest there, and lets two banks of fog drift behind the ground. On top of that each part has **one** thing of its own, as all of it at once
is too much and looks overexposed: beams of moonlight under the crown, halos around the lanterns in the boughs, mist on the floors of the hall (`W`),
which opens before the frog and heaps up beside it. A few spores rise from the blue mushrooms. The light is laid on with "screen", not added, so
nothing is burnt out. The fog is thick and cold around a lantern that was never lit, and clears for good once it is. No mist lies by thorns or
in a hidden place. How strong each one is stands in `K`, with a slider in the debug panel ("Light and fog"); the moving patches of light and the rims
toward the moon are off there. Beside a moon the furthest moss and trunks are left out (`moonlit`), so that it can be seen. Later levels have
none of it yet.

A slow, gusting breeze (`libs/breeze.lua`) moves everything loose together. Hanging lanterns (`libs/lantern.lua`)
swing on their vines and carry their light with them. Bits of leaf and
seed fluff drift across the view, and fireflies and the mist are nudged along by the same gusts.

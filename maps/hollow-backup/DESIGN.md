# The Hollow (first area)

What the level is and why, for whoever changes it next. The layout with its legend is `layout.lua`, the story is in [LORE.md](../../LORE.md), and how
everything works is in [README.md](../../README.md). `just run weights` starts in a pane by a word of its title, `just panes` lists them.

## In short

| | |
|---|---|
| Place | The crown of a great hollow tree on dry ground, the last place to go dark |
| Theme | **Waiting.** Someone kept it swept, and someone counts the days |
| You arrive with | A single jump and the poke |
| You leave with | **The double jump**, from Tock |
| Guardian | **Tock, the Doorkeeper** (N) |
| Optional bosses | Two, both built: Latch (W17, behind W13) before Tock, Rime (Y3) only after him |
| Size | 63 panes on 2 pages of the map, 9 shrines, 9 signs |

## The shape of it

- **The swept way** (A to M) is a loop: down through the crown, round, and back to a door almost under the place you woke. The door is shut.
- **Two lights hold it**, one far above the level (V8) and one far below (W7), in any order.
  A root leads from each to the door. Follow it out to find the light, and back to find what it did. The freed lights fly the way back
  ahead of the frog. If panes on that way change, the points in `roots` have to change too: `tests/roots_test.lua` says when lights fly through wood.
- **The travelling trader** (SN) is a place to rest just before the hard part: no thorns, no creatures, nothing to jump. Everybody lands before the
  felled trunk in T, sees the shell behind it, and only has to climb over. An old snail stands there with its bell tent, and a pond to swim in.
  It will sell things; for now it only greets the frog and says goodbye. There is one in a level, and it is the same snail in every level.
- **The open crown** (V) is one great tree. It teaches the thin landing and the bounce off a fly, one idea to a pane.
- **The hall** (W) is what lies under a tree that is kept swept. Everything the broom pushed off the path has fallen here, and it is dark.
  Its middle is the great root (W9): a hill with a light on top. From anywhere in the hall it is the way back up.
- **The trunk** (O, P) is the reward. The new move, room to use it, and nothing that hurts.
- **The warm rooms** (Z) are the payoff. Everybody sees gold light spill out of the wall under the low light, five cells up, before they can jump that high.
  With Tock's light the way back there is easy, and seven rooms made for the double jump lead up to Rime. She lets the frog out into the trunk, by the way out.

A fall in the crown or in the hall costs time, not health: the pane below catches you. Over the crown's wide gaps that is a promise: long boughs lie under them. Only thorns, stakes, lashes and creatures hurt.

## The map

```
gx   -1    0     1     2     3     4     5     6
gy-2                   [V5 ][V6 ][V7 ][V8*]
gy-1                   [V4 ][V1 ][V2 ][V3 ]
gy 0 [Q  ][A  ][B  ][C  ][D  ][V9 ][V10]
gy 1 [Y1 ][P  ][G  ][F  ][E  ][X  ][V11]
gy 2 [Y2 ][O  ][H  ][I  ][J  ][R  ][S  ]
gy 3 [Y3!][N  ][M  ][L  ][K  ][U  ][T  ][SN ] Y4, the other half of Y3's hall, is to its left (gx -2)
gy 4      [W1 ][W2 ][W3 ][W4 ][W5 ][W6 ][W14]     page 2 from here down
gy 5      [W7*][W8 ][W9 ][W10][W11][W12][W13][W17!][W18]
gy 6                     [W15][W16]
```

West of Y and W, the warm rooms:

```
gx   -3    -2    -1     0
gy 2 [Z6 ][Z7 ][Y2 ][O  ]
gy 3 [Z5 ][Y4 ][Y3!][N  ]
gy 4 [Z4 ][Z3 ]      [W1 ]
gy 5       [Z2 ][Z1 ][W7*]
```

`*` is a light, `!` a tied door. The V panes stand over C, D, V9 and V10 (gx 2 to 5). M and W2 are joined by a shaft, and so are L and W3, T and W6.

## The ways

| To | Way | How hard |
|---|---|---|
| **The door** | The swept way: A B C D E F G H I J R S T U K L M | Gentle at first, then middling. Four shrines |
| **The high light** | The open crown: D V1 V2 V3 V8 | Hard, shrine in V3 |
| | Thin leaves: D V1 V6 V7 V8 | Harder, no shrine |
| **The low light** | The ground: T W6 W12 W11 W10 W9 W8 W7 | Middling. Every danger can be seen from firm ground |
| | The ledges: T W6 W5 W4 W3 W2 W1 W7 | Hard and quick, as nothing has to be climbed. Shrine in W4. Things that swing, fold and tick |
| | The shaft: M W2 W1 W7 | Hard and by far the shortest, but only from the doorstep |
| **Back to the door** | From the low light: W7 W1 W2 M, or W7 W8 W9 W3 L M | Hard, or middling |
| | From the high light: V8 V3 V10 V11 S, or V11 V10 V9 D from S | Middling |
| **Round the thorns** | W11 W16 W15 W10, and back | Middling, hidden at one end |
| **From the ground to the ledges** | The three caps, W11 to W5 | Easy to start, tricky to steer |
| **To Rime** | After Tock: N M W2 W1 W7, then Z1 to Z7 and Y2 | Middling, hardest at its two flies. Shrines in Z4 and Z7 |
| **Out from Rime** | Y3 Y2 Y1 P | Easy. The wall into P only opens from Y1 |
| **Out** | N O P A Q | A joy |

`tests/hollow_test.lua` walks all of them.

## Pane by pane

| Pane | Its one idea |
|---|---|
| A, B, C, D | Wake; jump; jump over thorns; poke. The tutorial, nothing to add |
| E, F | Down over thorns, and a leap onto stakes that wait for a foot; a leap up to a beetle that takes two knocks |
| G, H | Rest, and a stair where a miss costs nothing; the first folding leaves, two in a row over plain ground |
| I, J, R | A bough that swings through the last leap: go when it has just passed; rollers over the deep step; a flower as the quick way over thorns, a low pillar as the slow one, and a ram at the end |
| S, T | Rest; the way forks in the dark, on to U or down into the hall |
| SN | Behind the trunk in T, a dead end on purpose: the travelling trader |
| U, K, L, M | Thrown up by a cap; one leaf in the middle of ten cells of thorns, under a chestnut; a log that alone gets one over the long drop; the shut door |
| X | The shortcut nobody swept: a fallen trunk to break open right where one lands in E, then flowers, a log and a wheel, thorns all the way |
| V1 | **Thin landings:** two cells and folding leaves, and no fly to mind |
| V2 | **The first gap too wide to jump,** six cells, with a fly to bounce off, a sign before it and a bough under it |
| V3 | **Rest.** The lantern, and nothing that bites |
| V4, V5 | The quiet end, and the lookout behind it |
| V6 | The hard way: thin leaves, and one bounce to the lookout |
| V7 | **Bounces in a row:** two flies, a shelf, two flies. A miss lands on the boughs at the top of V2, and shelves by the trunk lead back |
| V8 | **The test:** thin shelves, a fold, and a fly over the last seven cells before the light. Somebody still looks after it: a leaf over the cage, swept leaves, a full tally |
| V9, V10, V11 | A meadow over the wall; the next tree; its inside, which nobody tends |
| W6 | **A broken bough to stand on and look.** Left the ledges, right the stair down. A light in the wood beside the stair |
| W5 | **Two swinging logs,** a leaf between them |
| W4 | **Rest.** The only open spot in the hall that is fenced and swept |
| W3 | **The crossroads** under the long hold: stair up to L, ledges both ways |
| W2 | **The clock.** Flowers on two beats, right under his door: tick, tock |
| W1 | **The weights.** Two boles that take turns. Ride one up to a ledge someone kept |
| W12 | **The first sweepings:** a trunk, broken wood, a beetle |
| W11 | **Stepping stones** over thorns, and the ladder of caps |
| W10 | **Over or through** the dry pool |
| W9 | **The great root.** Climb it, or walk through it if you know how |
| W8 | **Beetles in a hollow.** Fight, or go over them on leaves |
| W7 | **The light nobody comes to any more, and the lash.** The tally stops halfway. Leap its bed once it has struck. Rest between its two humps |
| W13 | **Do not stand still:** stakes, a lash, stakes, then the door |
| W14 | **Rollers over splinters,** and a drop behind the traps of W13 |
| W15 | **Everything that was swept away,** and a sign |
| W16 | **Short hops:** thorns above and below |
| Z1 | **Two gaps too wide for one jump,** over splinters |
| Z2 | **A hit gives the double jump back:** thirteen cells, a fly in the middle. A miss lands in the soft pit |
| Z3 | **No waiting:** two folding leaves, a shelf, one more |
| Z4 | **Rest.** A lantern and a mended fence |
| Z5 | **Swinging logs,** each most of a double jump from the last |
| Z6 | **Thin shelves,** as far apart as it can jump |
| Z7 | **The test:** a leaf, then a fly, over splinters. The lantern before Rime |
| Y1 | A log to a hidden ledge, or down |
| Y2 | **Four floors, four lights,** like four summers. The first is safe, then splinters, more splinters, a lash |
| W17, W18 | Latch, in a hall full of doors, a little wider than the screen, with tally marks, broom and stool |
| Y3, Y4 | Rime, asleep under the ceiling of a hall a little wider than the screen |
| O | **The first big leaps:** four ledges, each one double jump from the last |
| P | **Play:** left the plain ledges, in the middle the wheel, right two caps and a log |

The caterpillar (`z`) is the easy mob of the level: often in the first part (B, C, E, H), then now and then as a breather (U, V10, W10). It
always has flat ground to itself, away from flies, beetles and the spots where the frog lands.

## Hidden places

A false wall (`7`) looks like wood and lets the frog through. The tell is always **light that comes out of the wood**.

| Where | How | What is there |
|---|---|---|
| W13 | East end of the ground, glowing mushrooms at the wall | The other doorkeeper's door |
| W14 | Beside the first stair in W6, mushrooms on the shelf | A second way to the same door |
| W9 | Both sides of the great root. The lit room inside can be seen | A mended fence, flowers, and the way straight through |
| W15, W16 | The right side of the dry pool, behind you as you go west; or under the leaves by the caps in W11 | The sweepings, the sign, the way under the thorns |
| Y1 | Right end of the ledge | The way out into the trunk (P). From P it is hard until then |
| W1, left | On the weights | A fence and flowers under his floor |
| Y1, left | On the log | The same fence and flowers |
| V5 | The far end of the bough | The widest view, and a sign |

The mended fence with flowers is always the same trace: whoever swept the path above also came to these places. Nothing says who.

## The signs

Eight are in LORE.md. The ninth is in W15, at the far end of the sweepings:

| The sign | First reading | Second reading |
|---|---|---|
| *What is swept away / has to be somewhere.* | So this is where it all fell | The bog keeps what dies in it, and you among them |

## Optional bosses

How they fight is in [concept/bosses](../../concept/bosses/hollow.md). A shrine stands within two panes of each door (W12, Z7). **W17:** Latch, a house centipede whose door leads nowhere, so that he comes out of all the others: two in each side wall, two in the ceiling, two in the floor. The room before his (W13) has tally marks, broom and stool as in Tock's.
**Y3:** Rime, a moth who hung herself up to sleep for one winter, and wears the amber of the four summers since.

## Numbers to build by

- **Before Tock:** 3 up, a gap of 4 comfortable and 5 the most. **After him:** 5 up and 7 across.
- **A leap is as hard as the time there is to press jump in,** counted in frames, 60 to a second: on the level 4 cells leave 16, 4½ leave 12, 5 leave 9, 5½ leave 5.
  A cell up costs about 4, a cell down gives about 3. The swept way asks for 10 to 13 where it matters, and its first screens leave more.
  Half cells make the difference, so ledges are nudged, and a one-cell ledge at the edge of wood makes a gap in the wood finer. `tests/path_test.lua` measures them.
- **No flies over a leap across thorns,** unless they are there to be bounced off. They are met on firm ground.
- **A steady fly** (`steady`) carries the frog over about eight cells, two over ten or eleven. The first hangs three to five cells out and two rows up,
  the next four further.
- **Landings are two cells wide** off the swept way. Wider only where one rests, fights or arrives.
- **Never more than two folding leaves in a row.** They carry 0.55 s.
- **Night flowers:** open 1.4 s, shut 1.2 s. An `n` and an `N` three cells apart leave about half a second or more to jump.
- **Boles need a solid ledge under them** that is wider than they are, or there is nowhere to wait.
- **Caps, one over the other:** five rows up and three columns to the side. Four to five to the side is too far.
- **A lash needs safe ground at both ends:** humps one cell high, three apart, with the lash between them.
- **A low ceiling cuts a jump short.** Under two free rows above the frog, keep gaps to two or three.

## What has to be made

1. A playtest by hand. The jumps were tried by a script, the fights and the dark were not.
2. The two optional bosses.
3. A sound for the clock: his ticking, heard in W1 and W2. Now the flowers only keep the beat.
4. The dead lantern in A could be seen from V5.

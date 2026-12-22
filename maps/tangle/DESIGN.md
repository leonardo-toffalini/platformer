# The Tangle (third area)

**First draft.** The ground, the ways through, the shrines and the signs of all 40 panes are in `layout.lua` and can be walked with
`just tangle` (`just tangle fork` for a pane). Mobs, obstacles, hidden things and bosses are only marked. Nothing leads here from
the Cradlewood yet. The story of the world is in [LORE.md](../../LORE.md), the creatures in [concept/mobs](../../concept/mobs/README.md).

![The whole level with its four ways](../../concept/tangle/1-map.png)

## In short

| | |
|---|---|
| Place | The shrubs: low thickets, red twigs, the last dry footing |
| Theme | **Being tied.** Someone waited, someone held on; here two are bound together and call it love |
| You arrive with | Jump, poke, double jump, the cling |
| You leave with | **The dash**, the move that tears you free (suggested in concept/mobs, still to be settled) |
| Guardians | **The Weaver and the Suitor**, the spider pair |
| Optional bosses | The stick bug (P), the old shrew (L) |
| Size | 40 panes on 4 pages of the map, two above and two below. 6 shrines, 4 signs |

## How it differs from the first two

The Hollow and the Cradlewood are each one loop. This one is a thicket around a hole. The guardians sit in the middle, almost
straight below where you come in, and you spend the level finding a way round to them.

- **The guardians have two doors**, his on the left (D1) and hers on the right (D2). Whichever side you take, you end at one.
- **One thread runs through it.** The Suitor strings a golden thread behind him wherever he walks. Follow it and you arrive: it
  takes the long way, over safe ground. Leave it and you may get lost.
- **Red means short.** Where emberthorn lines a hole, that hole is a shortcut. It is the only signpost, and it is always true.
- **The maze** (W6, W7) is built to be doubted: two panes that look alike, light in the wrong places, and a way back into
  where you came from. Every wrong turn still ends at something: a shortcut, a hidden place, or a boss.

## The map

```
      gx 0             1                 2                  3                4                5                6                 7                8
gy 0                                    [T5 Close to Sky ][T4 Nobody's   ][A  Red Bank   ][T1 Open Sky    ][T2 The Wind    ][T3 Tops End    ]
gy 1                  [W3 Lantern     ] [W2 Red Twigs    ][W1 The Fork   ][H  Lantern    ][X  Wet Edge    ][E2 Bundle      ][E1 Lee Side    ]
gy 2 [W5 The Pedlar ] [W4 The Low Way ] [W6 Which Way    ][C1 Red Throat ][S2 Loose      ][E4 Two Thorns  ][E3 Lantern     ][E6 Sticky      ][E10 Two Seats]
gy 3 [P  Dead End   ] [W8 Round Again ] [W7 Same Twice   ][C2 Too Narrow ][S1 Unwound    ][E5 Last Drop   ][L  The Larder  ][E7 Steaming    ]
gy 4                  [R1 Lantern     ] [R2 Soft Ground  ][D1 His Door   ][B  THE WEB    ][D2 Her Door    ][E9 Slack       ][E8 Last Dry    ]
gy 5                  [R3 Long Burrow ] [R4 Singing      ][R5 Up Roots   ]
```

Letters: **T** the tops, **W** the thicket on the west, **E** the east side, **C** the Red Throat, **R** the burrows, **D** the doorsteps,
**S** the shaft that opens after the fight. The pages split between gx 4 and 5 and between gy 2 and 3.

## The four ways

Counted from A to the web, both included.

| Way | Panes | How hard | Skill it asks for |
|---|---|---|---|
| **The thread** | 13: A H W1 W2 W3 W4 W8 R1 R3 R4 R5 D1 B | Safe, winding, with shrines in H, W3, R1 and D1 | Fighting on the ground, and listening |
| **The lee side** | 11: A T1 T2 T3 E1 E6 E7 E8 E9 D2 B | Hard start, easy end | Landing on small places, tearing loose |
| **Over the tops** | 9: A T1 T2 E2 E3 E4 E5 D2 B | Hard | Air control over thorns |
| **The Red Throat** | 7: A H W1 C1 C2 D1 B | Hardest, and no shrine between H and D1 | Sliding and kicking off between thorns |

**Where they cross**, so that changing your mind is always possible:

| From | To | What it does |
|---|---|---|
| W2, thorny hole | W6 | Off the thread into the maze, past the lantern |
| W4, straight on | W6 | The usual way to get lost: it looks better than the hole the thread takes |
| W6, right | C1 | A window into the Red Throat, halfway down |
| W7, left | W8 | Back to the thread |
| W7, thorny hole | R2, D1 | From the maze to his doorstep, past all the burrows |
| R4, hole in the roof | R2 | Out of the burrows early |
| T5, hole | W2 | From the quiet end of the tops down to the thread |
| E1, ledge | E2 | The end of the tops back to the short way |
| E3, right | E6 | The short way back to the long one, by the shrine |

Nothing is one-way: the frog can climb any bare wall, so it can always go back. To get lost here is to lose time, never the game.

## Going through

**The middle.** A is the promise. You land in H on a floor of silk with gold light under it, and beside it the right wall is silk too.
Both need the dash. The first is the way you will come back, the second the way on.

**West: the thread.** W1 is the first choice, and the sign in H has told you the rule. Water shrews and flies first (W2, W4, W8), then the burrows, where mole
crickets hunt from below (R1 to R5) and roots are the only safe floor. In R4 they can be heard a pane away.

**East: the wind.** Narrow twigs over thorns (T1, T2), then out of the wind. Down the short way, two bombardier beetles cover a pit of
thorns from both ends (E4). Down the long way sundews teach sticking and tearing loose over safe ground (E1, E6), then with a bombardier at the
end of the corridor (E7). E9 has her first loose threads, over water: the web in small.

**The doorsteps.** Both have a shrine and no enemies. His is lined with gifts nobody took. Hers is swept and empty.

**B, the web.** The fight is in [concept/mobs](../../concept/mobs/README.md#4-the-spider-pair): bare walls to cling to, dry threads to stand on, black water below.
It must be winnable without the dash.

**The way back.** The dash tears open the ceiling of the web. S1 and S2 are the reward: a long climb with room to use it, the freed lights
beside you, no danger. You break up through the floor of H, where you stood at the start, and go right to X: open sky, wet
grass, the meadow.

## Optional bosses

| Where | Who | How you find them |
|---|---|---|
| **P, The Dead End** | **The stick bug** wanted in LORE.md | You don't. You get lost and end up in an empty thicket with one light at the far end. Then one of the branches you stand on moves. No door and no warning; you can leave the way you came |
| **L, The Larder** | **The old shrew**, a proposal: she hoards food she never gets round to eating | Under the shrine in E3 there is a lid in the floor. In E2, right above, a bundle of stolen things hangs on one thread. Cut it and it falls through the hole and breaks the lid. Behind the tied door she is waiting |

The bundle is the "do something elsewhere" obstacle asked for in REVIEW.md, and the only one: it opens something extra, never the way on.

## Hidden places

| Where | How it is hidden | What is there |
|---|---|---|
| W5 The Pedlar | High on the left of W4, behind leaves. A bell can be heard | The caddisfly larva of this area |
| T5, top of the stem | The tall stem at the quiet end of the tops, up at the edge of the screen | A sign, and the widest view |
| C2, left | Under the last thorns of the Throat, off the line you fall along | A sign. Someone gave up here |
| R2, left | Across the hole, in the dark | Open |
| R3, far left | A pocket under the roof, away from the thread | Open |
| P, far left | Past the stick bug | Open |
| E10 Two Seats | Behind silk in E6, so only with the dash | A bench for two, dusty |

## The signs

| Where | The sign | First reading | Second reading |
|---|---|---|---|
| H | *Follow the thread if you are afraid, / it never let anyone go.* | The safe way | What binds you doesn't release you |
| T5 | *You can see the sky from here, / if you can bear to look up.* | A view | You were afraid to rise |
| C2 | *I came this way to be quick, / and still I was too late.* | A shortcut | An earlier life, and what it didn't prevent |
| E6, by the silk | *What holds you will tear, / if you want it to.* | Come back with the dash | The ending |

## Numbers to build by

Tiles of 32 px, worked out from `libs/player.lua`.

- **For the path:** 5 up and 7 across, as in the Cradlewood.
- **Height gates nothing any more.** With the cling a single bare wall can be climbed, and a gap can be crossed by catching the far wall.
  Thorny walls don't gate either, since they can be kicked off. So **only silk (`|`) keeps something for the dash.**
- **Keep the landings narrow**, two or three cells, on the hard ways (REVIEW.md: the platforms so far are too wide to miss).
- `just test` walks the draft with those numbers and fails when a pane can't be reached or left, one of the four ways is broken, or
  something behind silk can be got to early. It counts cells and doesn't play, so how hard a way feels needs playtesting.

## What has to be made

1. A playtest of the empty level: does the maze confuse without boring, and is the Throat worth its risk?
2. The golden thread, drawn along the first way. Without it the west has no signpost, so it comes before any mob.
3. The mobs and obstacles at the marks (`1` and `2` in the layout; the line over each pane says which).
4. A painted style for the shrubs. The Hollow's three stand in.
5. The spider pair, the dash as their light, and silk that tears. The boss room code (`Room:arenaAround`) knows one door, on the right; this one has two.
6. The bundle and the lid (the lid is open in the draft), then the two optional bosses.
7. The way in from the Cradlewood, once Hush is there.
8. Pages of the map above and below each other (planned in README.md). Until then the four are leafed through in a row.

## To decide

- **The dash** as the spider pair's light.
- **What the optional bosses and hidden places give.** No extra hearts until the question in the Cradlewood's DESIGN.md is settled.
- **Your fault here.** With Tock you left, and you taught Hush to tie. A suggestion: the golden thread between these two has your clumsy
  reed knot in it, because you tied them together so neither would get lost in the dark.
- **The names**: the Tangle, the Weaver, the Suitor.

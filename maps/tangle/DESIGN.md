# The Tangle (third area)

**A draft.** The ground, the ways through, the shrines and the signs of all 96 panes are in `layout.lua` and can be walked with
`just tangle` (`just tangle fork` for a pane). Mobs, obstacles, hidden things and bosses are only marked. Nothing leads here from
the Cradlewood yet. The story of the world is in [LORE.md](../../LORE.md), the creatures in [concept/mobs](../../concept/mobs/README.md).

![The whole level: the ways to the three knots, to the web, and out](../../concept/tangle/1-map.png)

## In short

| | |
|---|---|
| Place | The shrubs: low thickets, red twigs, the last dry footing |
| Theme | **Being tied.** Someone waited, someone held on; here two are bound together and call it love |
| You arrive with | Jump, poke, double jump, the cling |
| You leave with | **The dash**, the move that tears you free (suggested in concept/mobs, still to be settled) |
| Guardians | **The Weaver and the Suitor**, the spider pair |
| Optional bosses | Five: two to stumble on, two behind false walls, one only after the guardians |
| Size | 96 panes on 4 pages of the map, two above and two below. 10 shrines, 6 signs |
| Time | Roughly 10 to 30 minutes to finish, 30 to 80 for everything ([how that is counted](#how-long-it-takes)) |

## The shape of it

The web hangs in the middle, almost straight below where you come in, and it is easy to find. **Its doors are shut.** Three knots hold
them, one in each far corner of the level, and you cut them in any order:

| Knot | Where | What the place is |
|---|---|---|
| **The highest** (K14) | Top right | The open air: 14 panes of sky, small landings and wind |
| **The drowned** (U15) | Bottom right | The drowned roots: one flooded hall, twelve panes, black water under it |
| **The deepest** (G7) | Bottom left | The burrows: the low ways of the mole crickets, and the Great Hollow over them |

So the way is never from A to B. You go out from the middle and come back, three times, and each time you know the thicket between better.

- **The threads show the way.** From each knot a golden thread runs through the level to the web. Follow it outwards to the knot, inwards to
  the web. It always takes the long, safe way.
- **Red means short.** Where emberthorn lines a hole, that hole is a shortcut. This is always true.
- **Cutting a knot is an event.** It takes about half a minute, and it is the test of the place:
  the wind rises in the air and you hold on to the stem; the water rises under the roots and you climb; the singing stops in the burrow and
  the crickets come.
- **The web answers.** With each knot one side of it sags, and it can be seen through the silk in H.

## Rooms without walls

More than a third of the panes have no walls. They run into each other as halls, and the camera follows:

| Hall | Panes | What is in it |
|---|---|---|
| **The open air** (K1 to K14) | 14 | Nothing but boughs, two ways through. The lower is wide and slow, the upper (K9 to K13) small and quick |
| **The Long Fall** (F1 to F4, from K8 to U3) | 6 high | One wall, the great stem. Down it is a flight, up it a climb |
| **The drowned roots** (U1 to U15) | 12 in one hall | No wall in sight in the middle of it. Two landings over the water, and an island with a shrine |
| **The Great Hollow** (G1 to G6) | 6 | A hall under the roots, first seen from a balcony. Thorns for a floor in the middle |
| **The hollow bush** (N2 to N7) | 6 | Open from top to bottom, off the thread behind the second lantern |

**A fall there costs time, not a light.** The pane below catches you: from the air you land on the tops, from E9 in the flooded hall. Only its water and the thorns hurt.

## The map

```
      0     1     2     3     4     5     6     7     8     9     10    11    12
gy 0                                              [K9 ][K10][K11][K12][K13][K14*]
gy 1                                  [K2 ][K1 ][K3 ][K4 ][K5 ][K6 ][K7 ][K8 ]
gy 2                            [T5 ][T4 ][A  ][T1 ][T2 ][T3 ][T6 ][T7 ][F1 ]
gy 3  [N3 ][N2 ][N1 ][W3 ][W2 ][W1 ][H  ][X  ][E2 ][E1 ]            [F2 ]
gy 4  [N4 ][N5 ][W5 ][W4 ][W6 ][C1 ][S2 ][E4 ][E3 ][E6 ][E10][M  ][F3 ]
gy 5  [N6 ][N7 ][P  ][W8 ][W7 ][C2 ][S1 ][E5 ][L  ][E7 ]            [F4 ]
gy 6  [G1 ][G2 ][G3 ][R1 ][R2 ][D1 ][B  ][D2 ][E9 ][E8 ][U1 ][U2 ][U3 ]
gy 7  [G4 ][G5 ][G6 ][R3 ][R4 ][R5 ]      [U4 ][U5 ][U6 ][U7 ][U8 ][U9 ]
gy 8  [G7*][G8 ][G9 ][G10][G11][G12]      [U10][U11][U12][U13][U14][U15*]
gy 9                          [G13]
```

Letters: **K** the open air, **T** the tops, **F** the Long Fall, **W** the thicket, **N** the wild thicket, **C** the Red Throat, **E** the lee
side, **R** and **G** the burrows, **U** the drowned roots, **D** the doorsteps, **S** the shaft that opens after the fight. `*` is a knot. The pages
split between gx 6 and 7 and between gy 4 and 5.

## The ways

| To | Way | Panes | How hard |
|---|---|---|---|
| **The highest knot** | The open air: A K1 K3 K4 K5 K6 K7 K8 K14 | 9 | Middling, shrine in K8 |
| | The thin air: A K1 K3 K9 K10 K11 K12 K13 K14 | 9, in a straighter line | Hard, small landings that move |
| **The drowned knot** | The lee side: A T1 T2 T3 E1 E6 E7 E8 U1 U2 U3 U9 U15 | 13 | Hard start, easy middle |
| | The Long Fall: from K8, F1 F2 F3 F4 U3 U9 U15 | 7 more from K8 | Hard. The first knot leads to the second |
| | The slip: A T1 T2 E2 E3 E4 E5 D2 E9, let go, U5 U11 U12 U13 U14 U15 | 15 | Hard, past her doorstep |
| **The deepest knot** | The thread: A H W1 W2 W3 W4 W8 R1 R3 R4 R5 G12 G11 G10 G9 G8 G7 | 17 | Safe and long, four shrines |
| | The Great Hollow: from R3, G6 G5 G4 G7 | 13 in all | Hard, over thorns |
| | The hollow bush: from W3, N1 N2 N3 N4 N6 G1 G4 G7 | 13 in all | Middling, and easy to get lost in |
| **The web** | The Red Throat: A H W1 C1 C2 D1 | 6 to his doorstep | Hardest |
| | Over the tops: A T1 T2 E2 E3 E4 E5 D2 | 8 to hers | Hard |
| | The maze: A H W1 W2 W6 W7 R2 D1 | 8 to his | Middling, if you know it |

From the drowned knot the short way home is west through the hall and up through E9 to her doorstep; from the deepest it is G12, R5 and his.

**Getting lost:** W6 and W7 look alike on purpose, the bush has four ways out, and the flooded hall has no landmark but its island. There
are no dead ends without something in them. Nothing is one-way either: the frog can climb any bare wall and can always go back.

**The doorsteps** (D1, D2) have a shrine and no enemies. His is lined with gifts nobody took, hers is swept and empty.

**B, the web.** The fight is in [concept/mobs](../../concept/mobs/README.md#4-the-spider-pair). It must be winnable without the dash.

**The way out.** The dash tears open the ceiling of the web. S1 and S2 are the reward: a long climb with room to use it, the freed lights
beside you, no danger. You break up through the floor of H, where you stood at the start, and go right to X and the meadow.

## Optional bosses

How all of them fight, and the guardians, is in [concept/bosses](../../concept/bosses/tangle.md).

| Where | Who | How you find them |
|---|---|---|
| **P, The Dead End** | **The stick bug** wanted in LORE.md | You get lost, and end up in an empty thicket with one light at the far end. Then one of the branches you stand on moves. No door, no warning |
| **L, The Larder** | **The old shrew** who hoards food she never gets round to eating (a proposal) | A bundle of stolen things hangs on one thread in E2. Cut it: it falls into E3 and breaks the lid in the floor. The "do something elsewhere" obstacle of REVIEW.md |
| **U10, A Mossy Island** | **The giant bullfrog** of concept/mobs | Behind a **false wall** at the dead west end of the flooded hall (U11), where water runs out of the wood. You stand on the island in the pool. It blinks |
| **G13, The Choir** | **The old mole cricket** who leads the singing (a proposal) | Under a **false floor** in G11, the one burrow where nobody sings |
| **M, A Table for One** | **The mantis** with split-reed blades from LORE.md's loose ideas | **Only after the guardians:** the silk in E6 needs the dash. Past the bench for two in E10 is a table for one. She ate hers. The hardest fight of the level, and its theme turned round: someone who is tied to nobody |

## Hidden places

A **false wall** looks like wood and lets the frog through. Each has a tell, and it is the same kind every time: something comes through it that shouldn't
(water, a sound, a light, or a silence).

| Where | How it is hidden | What is there |
|---|---|---|
| W5 The Pedlar | High on the left of W4, behind leaves; or from the bush through a false wall (N5). A bell can be heard | The caddisfly larva of this area. Also a short way between thicket and bush |
| N7 to P | A false wall into the back of the dead end | You come up behind the stick bug |
| T5, top of the stem | At the quiet end of the tops, up at the edge of the screen | A sign and the widest view |
| K2, top of the stem | The quiet end of the air | Open |
| C2, left | Under the last thorns of the Throat, off the line you fall along | A sign. Someone gave up here |
| N3, G3 | High in a corner of the bush, and of the Great Hollow | Open |
| R2, left | Across the hole, in the dark | Open |
| U10, G13, P, M | Behind each of these bosses | Open: what they guard |
| E10 Two Seats | Behind silk, with the dash | A bench for two, dusty |

## The signs

| Where | The sign | First reading | Second reading |
|---|---|---|---|
| H | *Follow the thread if you are afraid, / it never let anyone go.* | The safe way | What binds you doesn't release you |
| D1 | *Three knots hold this door, / and all of them are yours.* | You have to cut three | You tied them |
| K8 | *It is not the height you fear, / it is the letting go.* | Jump, down the Long Fall | The story |
| T5 | *You can see the sky from here, / if you can bear to look up.* | A view | You were afraid to rise |
| C2 | *I came this way to be quick, / and still I was too late.* | A shortcut | An earlier life, and what it didn't prevent |
| E6, by the silk | *What holds you will tear, / if you want it to.* | Come back with the dash | The ending |

## How long it takes

Estimated, not timed, with the same yardstick as the other two levels: 8 seconds a pane for a fast player who knows the level, 20 the first time.

| | Fast | First time |
|---|---|---|
| **To finish** | 53 panes, the shortest run there is, secrets included: 7 min. Knots 1.5, guardians 1.5. **About 10** | 60 to 75 panes: 20 to 25 min. Knots 3, guardians with retries 5. **About 30** |
| **Everything** | All 96 panes and about 40 again: 18 min. Knots and guardians 3, five more bosses 7.5. **About 30** | The same at 20 s: 45 min. Knots and guardians 8, five more bosses 25. **About 80** |

## Numbers to build by

Tiles of 32 px, worked out from `libs/player.lua`.

- **For the path:** 5 up and 7 across, as in the Cradlewood.
- **Height gates nothing any more.** With the cling a single bare wall can be climbed, and a gap can be crossed by catching the far wall.
  Thorny walls don't gate either, since they can be kicked off. So **only silk (`|`) keeps something for the dash,** and only the knots keep the web.
- **Keep the landings narrow**, two or three cells (REVIEW.md: the platforms so far are too wide to miss).
- `just test` walks the draft with those numbers. It fails when a pane can't be reached or left, a way in the table is broken, a knot can't be
  got to, or the web or anything behind silk is open too early. It counts cells and doesn't play, so how hard a way feels needs playtesting.

## What has to be made

1. A playtest of the empty level: is the air fun without anything in it, does the maze confuse without boring, are the ways back short enough?
2. (partly done) The knots and the web's doors work (`6` and `5` in the layout), but look like the Hollow's root cages. The challenge each knot starts is still to be made.
3. The golden threads. Without them the thicket has no signpost, so they come before any mob.
4. (done) False walls (`7`): drawn as wood, not solid.
5. The mobs and obstacles at the marks (`1` and `2`; the line over each pane says which). The wind is new.
6. A painted style for the shrubs. The Hollow's stand in.
7. The spider pair, the dash as their light, and silk that tears. The boss room code (`Room:arenaAround`) knows one door, on the right; this one has two.
8. The bundle and the lid (open in the draft), then the optional bosses.
9. The way in from the Cradlewood, once Hush is there.
10. Pages of the map above and below each other (planned in README.md). Until then the four are leafed through in a row.

## To decide

- **The dash** as the spider pair's light.
- **The bullfrog as an optional boss.** concept/mobs has him as a guardian who gives the tongue swipe. If the swipe is needed later on, he can't be optional.
- **What the optional bosses and hidden places give.** No extra hearts until the question in the Cradlewood's DESIGN.md is settled.
- **Your fault here.** With Tock you left, and you taught Hush to tie. A suggestion, which the sign in D1 already leans on: you tied these two together, so
  neither would get lost in the dark.
- **The names**: the Tangle, the Weaver, the Suitor.

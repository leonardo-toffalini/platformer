# The Tangle (third area)

**Built, and playable from the first pane to the last knot.** All 96 panes are in `layout.lua`, with mobs, obstacles, wind, lights and
hidden places: `just tangle`, or `just tangle K9` to start in a pane. What isn't there yet: the guardians and the optional bosses, the dash, the creatures
made for this area (others stand in for them, [listed below](#creatures-still-to-come)), and a way in from the Cradlewood.
The story of the world is in [LORE.md](../../LORE.md), the creatures in [concept/mobs](../../concept/mobs/README.md).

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
| Size | 96 panes on 4 pages of the map, two above and two below. 13 shrines, 6 signs |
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
- **Red means short.** Where emberthorn lines a hole, that hole is a shortcut. The thorns that only stand about are cutgrass in wild places and splinters underground.
- **A knot is earned.** The panes before each are the test of its place, built from what the place has taught
  ([the three tests](#the-three-tests)). Later, cutting one can be an event too: the wind rises in the air and you hold on to the stem; the water
  rises under the roots and you climb; the singing stops in the burrow and the crickets come.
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
| **The deepest knot** | The thread: A H W1 W2 W3 W4 W8 R1 R3 R4 R5 G12 G11 G10 G9 G8 G7 | 17 | Safe and long, five shrines |
| | The Great Hollow: from R3, G6 G5 G4 G7 | 13 in all | Hard, over thorns |
| | The hollow bush: from W3, N1 N2 N3 N4 N6 G1 G4 G7 | 13 in all | Middling, and easy to get lost in |
| **The web** | The Red Throat: A H W1 C1 C2 D1 | 6 to his doorstep | Hardest |
| | Over the tops: A T1 T2 E2 E3 E4 E5 D2 | 8 to hers | Hard |
| | The maze: A H W1 W2 W6 W7 R2 D1 | 8 to his | Middling, if you know it |

From the drowned knot the short way home is west through the hall and up through E9 to her doorstep; from the deepest it is G12, R5 and his.

**Getting lost:** W6 and W7 look alike on purpose, the bush has four ways out, and the flooded hall has no landmark but its island. There
are no dead ends without something in them. Nothing is one-way either: the frog can climb any bare wall and can always go back.

**The doorsteps** (D1, D2) have a shrine and no enemies. His is lined with gifts nobody took, hers is swept and empty.

**B, the web.** The fight and the room are in [concept/bosses](../../concept/bosses/tangle.md#the-weaver-and-the-suitor): two trunks, a net for a floor, and chairs and lamps that hang in tied pairs. The pane in
`layout.lua` is still the older room. It must be winnable without the dash.

**The way out.** The dash tears open the ceiling of the web. S1 and S2 are the reward: a long climb with room to use it, the freed lights
beside you, no danger. You break up through the floor of H, where you stood at the start, and go right to X and the meadow.

## Optional bosses

How all of them fight, and the guardians, is in [concept/bosses](../../concept/bosses/tangle.md). Each has a shrine at most two panes from its door.

| Where | Who | How you find them |
|---|---|---|
| **P, The Dead End** | **The stick bug** wanted in LORE.md | You get lost, and end up in an empty thicket with one light at the far end. Then one of the branches you stand on moves. No door, no warning |
| **L, The Larder** | **The old shrew** who hoards food she never gets round to eating (a proposal) | A bundle of stolen things hangs on one thread in E2. Cut it: it falls into E3 and breaks the lid in the floor. The "do something elsewhere" obstacle of REVIEW.md |
| **U10, A Mossy Island** | **Open.** It was the giant bullfrog, who is Hush in the Cradlewood now | Behind a **false wall** at the dead west end of the flooded hall (U11), where water runs out of the wood. You stand on the island in the pool. It blinks. So it wants somebody who can pass for an island |
| **G13, The Choir** | **The old mole cricket** who leads the singing (a proposal) | Under a **false floor** in G11, the one burrow where nobody sings |
| **M, A Table for One** | **The mantis** with split-reed blades from LORE.md's loose ideas | **Only after the guardians:** the silk in E6 needs the dash. Past the bench for two in E10 is a table for one. She ate hers. The hardest fight of the level, and its theme turned round: someone who is tied to nobody |

## Hidden places

A **false wall** looks like wood and lets the frog through. Each has a tell, and it is the same kind every time: something comes through it that shouldn't
(water, a sound, a light, or a silence). There is nothing to pick up in any of them: what is hidden is a trace of someone, a light, a view, or a short way.

| Where | How it is hidden | What is there |
|---|---|---|
| W5 The Pedlar | High on the left of W4, behind leaves; or from the bush through a false wall (N5) | His camp: a lamp, a mended fence, mushrooms. He isn't in (the caddisfly larva, later). Also a short way between thicket and bush |
| N7 to P | A false wall into the back of the dead end; mushrooms glow beside it | You come up behind the stick bug, beside the lamp and the fence that made this look like a safe place |
| K2, top of the stem | The quiet end of the air, out of the wind. Climb between the stem and the wall | A lamp, and flowers planted round it |
| T5, top of the stem | At the quiet end of the tops, up at the edge of the screen | A lamp, a sign and the widest view |
| T3, the pocket | Behind the last block, right beside the way down | A fence and a lamp in the lee: someone sat out the wind |
| N3, the corner | High up in the bush, over three small landings and a fly | A bed for one: fence, lamp, flowers |
| C2, left | Under the last thorns of the Throat, off the line you fall along | A lamp, a sign, a fence. Someone gave up here |
| R2, left | Across the hole, in the dark | A lamp and a fence, facing the doorstep they never reached |
| G3, the corner | High over the Great Hollow | A lamp, a fence, and the whole hall to look at |
| U10, G13, P, M | Behind each of these bosses | Open: what they guard |
| E10 Two Seats | Behind silk, with the dash | A bench for two, dusty |

Those who sat up here all chose places for one. Only E10 has room for two.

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
- `just test` walks the level with those numbers (`tests/tangle_test.lua`). It fails when a pane can't be reached or left, a way in the table is broken, a knot
  can't be got to, or the web or anything behind silk is open too early. It counts cells and doesn't play, so how hard a way feels needs playtesting.
- **Wind** (`wind` in a pane) is a lull, a warning of pale streaks, and a blow. At 0.9, the strongest here, it takes about a third off a jump against it, so no
  gap in a windy pane needs the jump to be at its longest in the blow: wait for the lull.

## The places and what is new in each

| Place | Its own idea | How it grows |
|---|---|---|
| **The open air** | Wind | Gusts over the tops, a leaf, the big gust, a swinging bough, still air with flies, a wheel. The thin air above it: leaves, flowers on two beats, a cap, four leaves in a row, then nothing but wind |
| **The tops** | Narrow stems over thorns | A log on the road, narrow tops, a leaf that is the lid of a shortcut. Then calm. T6 and T7 catch whoever fell: stakes, a beetle |
| **The Long Fall** | Choosing where to land | A cap, flies, leaves, and flowers as the only light |
| **The thicket** | Doubt | Two rooms alike, told apart by the colour of their mushrooms: orange in W6, blue in W7. A lamp always stands on the thread |
| **The hollow bush** | Nothing is tidy | Landings in the air, rollers, a bough, cutgrass. The hidden bed and the bell |
| **The Red Throat** | Down, and quickly | A cane across the only way, a chestnut behind you, stakes under you |
| **The lee side** | Plants that hold (teasels, until the sundews are here) | One row to learn on, one with a fly, one with a beetle |
| **The burrows** | What comes up from below (stakes, until the crickets are here) | Wood and root are safe, soft ground is not. Then one burrow where nothing moves |
| **The Great Hollow** | A hall in the dark | From a balcony first; roots that swing, leaves over splinters |
| **The drowned roots** | Long views, black water | A swinging root, a wheel, sinking boles, drifting logs, then skaters |

## The three tests

| Knot | What stands before it |
|---|---|
| **The highest** (K14) | From either way: a leaf in the wind, a fly beside it, and a cane that whips over the only landing. The thin air has the strongest wind of the level just before (K13) |
| **The drowned** (U15) | Five landings of two cells, two of them leaves, a skater under each leaf (U14); then a skater under the way in and a cane before the knot |
| **The deepest** (G7) | Stakes, a beetle between two roots, stakes (G8); then a beetle, a root and four cells of stakes, which are also what you land on if you come down from the Great Hollow. Run, don't stop |

## Pane by pane

The one idea of each pane, as it is written over it in `layout.lua`.

**The open air**

| | | |
|---|---|---|
| K1 | Up Into the Air | Open air, no walls: the way up from A. The first gusts, over ground that costs only time. The leaf cuts a corner and folds when it is stood on |
| K2 | Nothing But a Stem | Open air. The quiet end, out of the wind: one bare stem to climb between it and the wall. Hidden: a light and flowers somebody planted on the top of it |
| K3 | The First Step Out | Open air. The lower way is wide and slow; the shelf at the top leads to the upper one. The first leaf over nothing, with the tops to catch you |
| K4 | Between Two Gusts | Open air. The big gust that comes and goes: wait, and jump between two. One fly where the jump is longest |
| K5 | The Swaying Stem | Open air. A bough on two vines swings with the wind; half of the landing after it is thorns |
| K6 | Wide and Blue | Open air, and still: the wind stops. Two flies in the middle of the two long jumps, and a dead bough where one of them sits down |
| K7 | Nearly There | Open air. The great stem comes into sight, and a wheel of logs turns in the wind before it. Under the wheel is a slower way |
| K8 | The Lantern on the Bough | Shrine, on the great stem. Up is the first knot, down the Long Fall |
| K9 | Thin Air | Hard. The upper way: two leaves that fold, one after the other, then a shelf to breathe on |
| K10 | No Hands | Hard. The upper way, and no wind, to let you count: night flowers on two beats, there only while they are open |
| K11 | The Moon's Side | Hard. The upper way, the moon behind it: a cap throws the frog up before it, past a fly |
| K12 | Don't Look Down | Hard. The upper way: four leaves and no rest between them, and a fly over the third |
| K13 | The Last Gust | Hard. The upper way, straight to the knot: nothing moves here but the wind, and it is the strongest of all |
| K14 | The Highest Knot | The first knot, tied round the highest bough, and the test of the air: a leaf in the wind, a fly, and a cane over the only landing |

**The tops**

| | | |
|---|---|---|
| A | The Red Bank | The way in. Nothing dangerous, only a felled log on the road. Down is the thicket, up is the open air, right the tops, left it is quiet |
| T1 | Open Sky | Hard. Narrow tops over thorns, in the wind, and a fly that comes at the longest jump |
| T2 | The Wind Over the Twigs | Hard. One leaf between two stems, and it is the lid of the thorny way down (E2): jump on at once, or stand still and let it drop you |
| T3 | Where the Tops End | The end of the wind. A calm way down, and in the lee of the last block a place where somebody sat |
| T4 | Nobody's Path | Quiet, a view: from here the whole Tangle can be seen, and the hollow in its middle. A fly that sits down on a dead bough can be crept up on |
| T5 | Close to the Sky | A dead end with a drop into Red Twigs. Hidden on top of the tall stem, up at the edge of the screen: a lamp, a sign and the widest view there is |
| T6 | Where the Twigs Thin | Ground again under the open air, for whoever fell: stakes between two beds of cutgrass. Run and don't stop, or go over |
| T7 | The Edge | The ground ends, and the Long Fall begins. A beetle that charges into the last stem stuns itself |

**The Long Fall**

| | | |
|---|---|---|
| F1 | The Long Fall | The Long Fall. From the air to the water with one wall, the great stem. Down it is a flight; up it, a climb between thorns, and a cap that throws you a good part of it |
| F2 | Still Falling | The Long Fall. Flies to break it, and small landings from side to side |
| F3 | Leaves Going By | The Long Fall. Leaves going by: three of the four landings fold, and the wall you would catch is thorns |
| F4 | The Light Goes | The Long Fall. Green turns to black, and the only light is night flowers, opening in turn. There is water below |

**The thicket and the Red Throat**

| | | |
|---|---|---|
| H | The Lantern With Two Doors | Crossroads and shrine, no mobs. Both ways out for the dash are here and shut: the floor (gold light under it) and the right wall |
| W1 | The Fork | The first fork. Left the thread, down the Red Throat, the short way to his doorstep. The first bagling, over safe ground |
| W2 | Red Twigs | The thread, first mobs: a water shrew on the ground and a fly over it, which it would rather eat. The thorny hole drops into the maze (W6), past the lantern |
| W3 | The Lantern in the Twigs | The thread. Shrine, then a gentle way down |
| W4 | The Low Way | The thread goes down the hole. Straight on, wider and lighter, is the maze, and the first stakes in the ground before it. High on the left, behind the leaves, a light and a bell |
| W5 | The Pedlar | Hidden: the pedlar's camp. The caddisfly larva of this area belongs here, in a case of red twigs. For now only its lamp, its fence and its mushrooms |
| W6 | Which Way | The maze. Four ways that look alike: back to the thread, down, up through thorns, and right to a window in the Red Throat. A beetle below, a bagling under the bough. This one has the orange mushrooms |
| W7 | The Same Twig Twice | The maze. Built like W6 so the frog doubts itself, with the same beetle and the same bagling; but the glow here is blue. Left leads back to the thread; the thorny hole is a short way to the burrows' end |
| W8 | Round Again | The thread comes down from W4 onto a felled trunk and goes on down on the left. Over the ledge, left, past a fly, is what looks like a dead end |
| P | The Dead End | Optional boss: the stick bug. An empty thicket and one light far left, until one of the branches moves. No door, no warning |
| C1 | The Red Throat | Hard. Down between thorns, sliding and kicking off. In the middle a cane whips under the bough just where the thorns make you jump. The window on the left lets in whoever got lost in the maze |
| C2 | Too Narrow | Hard. Tighter still: a chestnut lets go behind you, and stakes wait on the last ledge. Behind the last thorns, left, someone sat down: a hidden place and a sign |
| D1 | His Doorstep | Shrine, quiet. The door is shut until all three knots are cut, and three threads run off from it. Most players see it long before they can open it |

**The hollow bush**

| | | |
|---|---|---|
| N1 | The Way Nobody Took | Off the thread behind the second lantern. Wild, and it looks it: a log nobody cleared away, a water shrew nobody chased off, and a fly to lead it to |
| N2 | Inside the Bush | A hollow bush, six panes big, open from top to bottom. A bagling hangs over the shelf everybody takes |
| N3 | The Bush's Roof | The hollow bush. Small landings up into the corner, the last one a leaf, and a fly over it. Hidden up there: a fence, a lamp and flowers, for one |
| N4 | Twigs and Air | The hollow bush. A bough on vines swings in the middle of the way up, and a fly knows it |
| N5 | A Bell, Close By | The hollow bush. Rollers that carry you off, a bagling over the way to the wall. The pedlar's bell, through that wall: a false one |
| N6 | The Bush's Floor | The hollow bush. A bombardier beetle guards its floor. The hole goes down into the Great Hollow, the glow beside it shows where |
| N7 | Dead Leaves | The hollow bush. Dead leaves over cutgrass: three that fold, one after another. Another false wall, into the back of the dead end, where light comes through |

**The lee side**

| | | |
|---|---|---|
| E1 | The Lee Side | Out of the wind. Teasels over safe ground, to learn the bounce on (the sundews' place). Left, a ledge into E2 |
| E2 | The Hanging Bundle | A cage hangs on one thread, right over the hole (the bundle's place: cut, it should fall through two panes and break open the Larder). A water shrew runs under it, and sees to it that nobody comes near her stores |
| E3 | The Lantern in the Lee | Shrine. Left is short and hard, right long and easier. The lid in the floor is the Larder's: it should be shut until the bundle falls on it (open for now) |
| E4 | Between Two Thorns | Hard. A cane on the stem in the middle guards both sides of it, over thorns. Over it are two small landings, behind it a bombardier beetle |
| E5 | The Last Drop | Hard. A hooked bough swings over the thorny bend: walk under it, don't jump early. Then down to her doorstep |
| E6 | Sticky Leaves | A row of teasels and a fly over them: cross without touching the ground (sundews and their flies, later). The right wall is silk, with a warm light behind it |
| E7 | The Steaming Corridor | A corridor of teasels, and a bombardier beetle that has all of it to fire down |
| E8 | The Last Dry Twigs | The ground is getting wet. Horned chestnuts hang under the last dry bough, and drop on whoever hurries through |
| E9 | The Slack Threads | Her first threads, over a drop: a leaf that folds, and a bagling over each safe landing. Slip, and you are in the flooded hall |
| E10 | Two Seats | Hidden, after the dash. A bench for two, dusty, and a shrine. The way on, right, is for whoever wants one more fight |
| L | The Larder | Optional boss: the old shrew who hoards, behind the door. Full of food nobody ate |
| M | A Table for One | Optional boss, only after the guardians: the mantis, with her split-reed blades. She ate hers. One cup, one plate, very clean |
| D2 | Her Doorstep | Shrine, quiet. The same door from her side |

**The burrows and the Great Hollow**

| | | |
|---|---|---|
| R1 | The Lantern in the Roots | The thread. Shrine; the ground turns soft |
| R2 | Soft Ground | Where the short way out of the maze lands, next to the doorstep. A beetle. The hole on the left goes down to the thread; hidden across it, in the dark: a lamp and a fence, for one |
| R3 | The Long Burrow | The thread, underground. The first stakes in soft earth, then what digs in it: the first mole cricket. Up at the far left a gap opens on the Great Hollow |
| R4 | Somebody Singing | The thread. Somebody singing: a mole cricket on each side of the root, so only the root is safe to stand on. A hole in the roof leads up to R2 |
| R5 | Up Through the Roots | The thread. A last beetle, and light. Up is his doorstep, down the low burrow and the third knot |
| G1 | The Great Hollow | Six panes and no wall between them: a hall under the roots. One cage of light far off, one fly, no floor to be seen |
| G2 | Where the Roots Let Go | The Great Hollow. Roots that let go: a hooked one swings across the way, a smooth one carries you |
| G3 | High in the Dark | The Great Hollow. A bagling over the only big root. Hidden high in the corner: a lamp, a fence, and the whole hall to look at |
| G4 | The Far Bank | The Great Hollow. The far bank, a beetle on it. The hole goes down to the knot |
| G5 | No Floor to Speak Of | Hard. The Great Hollow, over a floor of splinters: two leaves that fold, two small roots, and a bagling over the one in the middle |
| G6 | The Balcony | The Great Hollow, seen first from a fenced balcony at its edge. Down here a cap throws you back up to it |
| G7 | The Deepest Knot | The third knot, round a root in the lowest corner, and the test of the burrows: a mole cricket, a root to hop, and a field of stakes before it |
| G8 | Soft Again | The low burrow. Stakes, a mole cricket in the middle hollow, stakes again, and two roots to stand on between |
| G9 | The Lantern Nobody Dug For | Shrine. A hole in the roof goes up into the Great Hollow |
| G10 | Something Dug Here | The low burrow. Fresh earth, and claw marks bigger than they should be. A beetle under a horned chestnut: let it fall on him |
| G11 | The Song Stops | The low burrow. Everywhere else something moves. Here nothing does, and the ground sounds hollow: a false floor, with a glow coming through |
| G12 | The Lower Door | Shrine, at the way down from the thread. The low burrow begins: one root to hop, and it is quiet |
| G13 | The Choir | Optional boss, under a false floor: the old mole cricket who leads the singing. Two rows of mushrooms, like seats |

**The drowned roots**

| | | |
|---|---|---|
| U1 | Where the Ground Gives Up | The ground stops. The last beetle on the last of it (a newt's place). Below and ahead is one flooded hall, twelve panes without a wall between them |
| U2 | One Root to the Next | The flooded hall, up under its roof. A swinging root in the middle, a fly over the landing after it |
| U3 | The Lantern at the Water's Edge | Shrine. Where the Long Fall comes down and the way over the roots arrives |
| U4 | The Quiet Pool | The roof of the pool in U10. Nothing here but the dripping, and a light where nobody should be |
| U5 | Under the Slack Threads | The flooded hall. Right under E9: whoever slips off her threads comes down here, on leaves, with a fly to see it |
| U6 | Hanging Roots | The flooded hall. Roots that swing: one has hooks, one carries you |
| U7 | The Middle of Nothing | The flooded hall. No wall in sight on any side, and a wheel of logs turning for nobody |
| U8 | Slow Drops | The flooded hall. Boles that sink onto their roots and are pulled up again: ride one up |
| U9 | The Foot of the Stem | The flooded hall. The great stem goes down into the water. Flowers in turn along it, the only light, and a fly that likes them |
| U10 | A Mossy Island | Optional boss, behind a false wall, open who. An island in a black pool, moss, soft underfoot. Then it blinks |
| U11 | The Wall That Drips | The flooded hall's west end, with a shrine nobody seems to need: it looks like the end. Water runs out of the wood, though, and the moss glows. The first skater, and two landings to watch it from |
| U12 | Black Water | The flooded hall, low over the black water: logs that drift, between landings that don't |
| U13 | The Lantern on the Island | Shrine, on the only dry ground in the hall |
| U14 | Five Small Threads | Hard, the test before the knot. Five times two cells to land on, two of them leaves, and a skater under each |
| U15 | The Drowned Knot | The second knot, round the foot of the great stem: a skater under the way in, a cane across the last steps |

**The web and the way out**

| | | |
|---|---|---|
| B | The Weaver and the Suitor | The guardians. Their house in the air between two bare trunks, a net and black water under it. Both doors are held by the three knots; the ceiling opens with the dash |
| S1 | The Unwound Thread | After the dash. The reward: a long climb with room to dash, the freed lights beside you, no danger |
| S2 | Threads Coming Loose | After the dash. The same shaft goes on up, and tears open the floor of H |
| X | The Wet Edge | After the dash. The way on, to the wet meadow |

## Creatures still to come

What stands in for them now is in the pane; each wants its own creature once that is in the game ([concept/mobs](../../concept/mobs/regular-mobs.md)).

| Creature | Panes | Until then |
|---|---|---|
| **Mole cricket**, more of them | R5, G4, G10 | Beetles. It is in R3, R4, G7 and G8 already |
| **Sundew** | E1, E6, E7, U5 | Teasels (E); a fly in U5 |
| **Crested newt**, met in the Flagmead now | E8, U1 | Chestnuts (E8), a beetle (U1) |
| **Caddisfly larva** (friendly) | W5 | Its camp, empty |

## What has to be made

1. A playtest: is the air fair in the wind, does the maze confuse without boring, are the ways back short enough?
2. The knots and the web's doors work, but look like the Hollow's root cages.
3. A painted style for the shrubs. The Hollow's stand in.
4. The creatures above.
5. The spider pair, the dash as their light, silk that tears, and footing that hangs in twos (one sinks under the frog, its twin rises). The boss room code (`Room:arenaAround`) knows one door, on the right; this one has two.
6. The bundle and the lid (a cage of light hangs in the bundle's place in E2, and the lid is open), then the optional bosses.
7. What a cut knot sets off (wind, water, crickets).
8. The way in from the Cradlewood, once Hush is there.
9. Pages of the map above and below each other (planned in README.md). Until then the four are leafed through in a row.

## To decide

- **The dash** as the spider pair's light.
- **What the optional bosses and hidden places give.** No extra hearts until the question in the Cradlewood's DESIGN.md is settled.
- **Your fault here.** With Tock you left, and you taught Hush to hold on. A suggestion, which the sign in D1 already leans on: you tied these two together, so
  neither would get lost in the dark.
- **The names**: the Tangle, the Weaver, the Suitor.

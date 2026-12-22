# The Rushes (fifth area)

**A first draft.** The ground, the ways, the shrines and the signs of all 87 panes are in `layout.lua` and can be walked. Skaters, flies,
baglings, logs, leaves, flowers and thorns are real; every other creature, hazard and boss is only marked. Nothing leads here from the
meadow yet. The story of the world is in [LORE.md](../../LORE.md), the creatures in [concept/mobs](../../concept/mobs/README.md).

Everything here is a **proposal**: the names, the theme, the guardian, the bosses and the move she gives.

## In short

| | |
|---|---|
| Place | The dense reeds: cattails taller than anyone, dark water between them |
| Theme | **Hiding.** The creatures hid themselves and the souls, from the dark and from you |
| You arrive with | Double jump, cling, dash, and whatever the meadow gives (the spit, a proposal). The swipe only if you beat the bullfrog in the Tangle, so nothing here needs it |
| You leave with | **The breath**: black water no longer hurts, you can go under |
| Guardian | **The Papermaker**, queen of the paper wasps |
| Optional bosses | Five: four behind false stems, one only after the guardian |
| Goals | Six lights wrapped in paper, in any order. Five of them open her door |
| Size | 87 panes on 6 pages of the map. 11 shrines, 6 signs |
| Time | Roughly 9 to 40 minutes to finish, 30 to 80 for everything ([how that is counted](#how-long-it-takes)) |

## The idea no other level has: a forest of stems

**The walls are stems.** They are one or two cells thin and run through up to five panes, from the heads in the moonlight down into the
black water, with gaps in them. There is hardly any ground. Between two stems is a shaft five to seven cells wide, and the level is read in shafts:

- **Up is easy, across is a question.** The cling and the wall jump take you up any shaft. To get into the next one you need its gap, and
  the gaps are never at the same height.
- **Up to look, down to go.** Only the seven panes over the heads are bright. From there you see the nest, the leaning stem and the lantern.
  Then you dive back in, and see one shaft at a time.
- **A fall costs height first.** Most of the level lies over other panes. Only the bottom row is water, and that costs a light.
- **Some stems let you through.** A false stem (`7`) is not a rare secret here but part of the language. K1 stands one across the first
  path, with a sign. After that the shortcuts and hidden places rely on it. Nobody *has* to find one: the test checks that the level can be finished without.

**The tell of a false stem:** the wind goes through it. Every stem sways, a false one also trembles for a moment when a gust comes, and whatever is
behind it leaks out: a light, a sound, or a silence. Until the wind is made, it can only be found by leaning on things.

**The level is about hiding, so hiding turns round three times:**
1. First it hides things from you: lights in paper, scorpions among stems.
2. Then you hide: from the wasps, by standing still or behind a stem.
3. At the end the water you were afraid of all level is the best hiding place of all, and somebody has used it before you.

## The map

```
      0     1     2     3     4     5     6     7     8     9     10    11    12    13
gy 0              [H1 ][H2 ][H3*]                        [H4 ][H5 ][H6 ][H7*]
gy 1  [A  ][K1 ][T1 ][T2 ][T3 ][C1 ][C2 ][C3 ][C4 ][L1 ][L2 ][L3 ][O1 ][O2 ]
gy 2  [K2 ][K3 ][T4 ][T5 ][T6 ][C5 ][N1 ][N2 ][C6 ][L4 ][L5 ][L6 ][O3 ][O4 ]
gy 3  [K4 ][K5 ][T7 ][T8 ][T9 ][C7 ][B  ][N3 ][C8 ][L7 ][L8 ][L9 ][O5 ][O6 ]
gy 4  [K6 ][K7 ][T10][T11][T12][C9 ][N5 ][N4*][C10][L10][L11][L12][O7 ][O8*]
gy 5  [W1*][W2 ][W3 ][W4 ][W5 ][W6 ][W7 ][W8 ][W9 ][W10][W11*][W12][W13][W14]
gy 6        [R  ]                        [U1 ]
gy 7                               [V  ][U2 ][U3 ][U4 ][U5 ][U6 ][U7 ][X  ]
```

`*` is a wrapped light. The pages of the map: The Stand (gx 0 to 4), The Nest (5 to 8), The Old Reeds (9 to 13), and below them The Near Water, The Far
Water and Under the Water.

| Letters | Place | What it is like |
|---|---|---|
| **K** | The bank | The last ground, and what is stored under it |
| **T** | The stand | The maze: four stems a pane. T4 and T6 are nearly the same on purpose |
| **H** | Over the heads | Bright, open, windy: single cattail heads to land on. A fall leads back into the dark |
| **C** | The clearing | No walls. The wasps have chewed everything down round the nest |
| **N, B** | The nest | Two panes by three of grey paper, hanging from two stalks |
| **L** | The bent reeds | A storm went through. Fallen stems make the only level walks |
| **O** | The old reeds | Dead stalks, hollow, wide enough to climb inside |
| **W** | The black water | One row, fourteen panes wide |
| **R, U, V, X** | Under the water | Pockets of air among the roots. Shut until you have the breath |

**Landmarks,** because you are meant to get lost but not to give up: **the leaning stem**, one line across nine panes from L3 down to L10 with a stair on
its back; **the lantern in the stand** (T5), whose light shows in the panes around; and **the nest's hum**, louder the nearer you are (`hum`; it borrows Hush's
tune for now and needs its own low drone).

## The six wrapped lights

| Light | Where | How it is hidden | How hard |
|---|---|---|---|
| **The winter store** (W1) | Under the bank | In a cellar, behind a false floor or a false stem. The only one that needs one | Easy to reach, hard to find |
| **The last head** (H3) | Over the west heads | In the open, turning in the wind | Middling |
| **The highest wrapping** (H7) | Over the east heads | On the tallest head. Nobody looks where it is bright | Hardest |
| **The hollow stalk** (O8) | Far east | At the bottom of a dead stalk | Hard inside, middling round it |
| **In plain sight** (W11) | On the water | Among lily buds just as grey and round | Easy, if you look |
| **The pulp room** (N4) | In the nest | Among a hundred empty wrappings | Middling, and guarded |

One may be left out, so a player who can't find the cellar or can't manage the heads can still go on.

**Why they open the door:** the wasps hold it shut with their folded wings. For every light torn open one of them has to fly off and mend it. When five
are gone, nobody is left to hold it.

**Tearing one open** should be an event of about half a minute, the test of its place: the cellar goes dark, the wind rises on the heads, the stalk fills
with water, the lily buds all open at once and only one has a light in it, the wasps come through the paper.

## The ways

`just test` walks each of them on its own.

| To | Way | Panes | How hard |
|---|---|---|---|
| **Winter store** | Cellar floor: A K2 K3 K5 K7 K6 W1 | 7 | Easy |
| | The bank's foot: A K2 K3 K5 K7 W2 W1 | 7 | Easy, and the back way out |
| **The last head** | Over the stand: A K1 T1 T2 H2 H3, and on by T3 to C1 | 6 | Middling |
| **The pulp room** | The roof: A K1 T1 T2 T3 C1 C2 N1 N2 N3 N4 | 11 | Safe and long, past her door |
| | The side door: from C4, C6 C8 C10 N4 | 13 in all | Middling, in the open |
| | The neck: from the water, W6 W7 N5 N4 | 4 from W6 | Hard and short |
| **The highest wrapping** | The heads: C4 L1 H4 H5 H6 H7 | 6 from C4 | Hard. The gap in H6 is for the dash |
| | The grey stalk: C4 L1 L2 L3 O1 H7 | 6 from C4 | Hardest: up inside a stalk between splinters |
| **The hollow stalk** | Inside: O1 O2 O4 O6 O8 | 5 from O1 | Hard: down past splinters |
| | Outside: O1 O3 O5 O7 O8 | 5 from O1 | Middling, with a shrine, if you find the false stem |
| **In plain sight** | Straight down: C4 L1 L4 L7 L10 W10 W11 | 7 from C4 | Middling |
| | The leaning stem: L3 L6 L5 L8 L7 L10 W10 W11 | 8 from L3 | Easy |
| **Across the level** | High: K1 T1 T2 T3 C1 C2 C3 C4 L1 L2 L3 O1 | 12 | Middling |
| | The lantern: A K2 K3 T4 T5 T6 C5 | 7 | The maze. The false stem in T6 cuts it short |
| | The dive: K7 T10 T11 T12 W5 | 5 | Middling |
| | The black water: W2 to W13 | 12 | Hardest and fastest, on the backs of skaters |
| **Out, with the breath** | N3 B N5 W7 U1 U2 U3 U4 U5 U6 U7 X | 12 | No danger |

## The guardian: the Papermaker

- **In nature:** paper wasps scrape dead stems, chew the fibre with spit and build a nest of grey paper under one stalk. Some know each other by the marks on
  their faces. When rain gets into the nest they drink the water and spit it over the edge. Before they attack they raise their wings and front legs.
- **Look:** as tall as three frogs, thin, rust and black under a cloak of grey paper. She has a stinger spear, a thorn bound to a reed. Everyone in
  her nest wears a mask of chewed paper with no marks on it, so that nobody can be told apart. Hers is the only one with a face drawn on, and it isn't hers.
- **The arena (B):** a round paper room. Sheets hang across it. A few wrapped lights stand behind them.
- **The idea of the fight:** you can't see her, only her shadow, and only if there is an open light behind her. **Tear lights open to see. She wraps them again.**
- **Her tell:** the shadow raises its wings and front legs, and the paper hums. Then the spear comes through the sheet.
- **Your opening:** the spear sticks in the paper. While she pulls, tear the sheet down: she stands in the light, holds her arms before her face, and can be hit.
- **Second half:** she cuts all the sheets down and there is nothing left to hide behind. She puts masked wasps between you and her, all in her pose. Only one of
  them drips: she has been drinking the water out of the floor.
- **The end:** her mask comes off. She doesn't fight on, she looks for something to cover her face with. She backs away on the wet floor, and it tears. You both
  fall: down the neck of the nest, past every pane of it, into the black water under it. It takes you in, and doesn't hurt. Her light comes to you down there.

**The breath** fits her because she lives between paper and water, and because a frog hides by going under. It fits what comes next too: the heron
of the sparse reeds strikes from above, and under the lily pads nothing works without it. It turns this level round: what was the danger is now the way, and the
shut places (`|`) are all under water. *It needs swimming in the engine, which isn't there.* Until then `|` stands for it.

**Your fault here (never told).** With Tock you left; you taught Hush to tie; **her you asked to hide you.** When your own soul came to your lantern and
you turned back, you came here, and she wrapped you up so nobody would find you. She was good at it, and never stopped.

**How the game shows it:** an old wrapping hangs in the middle of her room, empty, exactly the size of a frog. In R, under the bank, is the first thing she ever
wrapped, so badly that it is mostly knot, and the knot is the one on your wrist. No sign or creature mentions either.

## What lives here

| | What | Where | Notes |
|---|---|---|---|
| **Elite** | Water scorpion (concept/mobs) | T7 alone; two in T9; three in O6; T4, T6 maybe | "First count the reeds that don't sway." In O6 all reeds are dead and none sway: look for the one that breathes |
| Mob | Masked wasp (new) | H6, C2, C7, C10, N1, N2, N4 | Patrols, sees only what moves. Stand still and it flies on. A spear thrust sticks if it meets wood |
| Mob | Leech | K3, L12 | Under shelves and on the ground. Takes a light and rolls off full |
| Mob | Water shrew | L7 | Runs the length of a fallen stem |
| Elite | Grass snake | L9, its skin in L8 | Plays dead |
| Mob | Whirligigs | W8, W12 | Turn where you want to land |
| Real already | Skaters, flies, baglings, a beetle | W3 to W12, everywhere, C3 L6 N2 T1, L2 | |

**The obstacle that is missing: the wind** (`2` in H3, C2, C9). A gust bends the heads, shows false stems, and makes every reed sway except the
scorpion's. It is announced by a rustle from one side.

## Optional bosses

All four in the level are behind false stems.

| Where | Who | How you find them |
|---|---|---|
| **K4, Between the Stems** | **The water rail.** A true habit: so thin from the front that it slips between stems, and heard far more than seen. Turned toward you she is a line and can't be hit; turned sideways she is a bird | She squeals behind the wall in K5, and stops when you land |
| **T8, Bill Up** | **The bittern**, who stands bill up and sways with the reeds. The scorpion turned round: when the wind stops, one stem goes on swaying | False stems from both sides, T7 and T9. The lantern pane stands on his roof |
| **H1, A Cup Too Small** | **The guest**, a cuckoo chick in a reed warbler's nest, far too big for it, calling like a whole brood. It pushes you out with its back. Hiding by being loud | A call behind the thick stem in H2 |
| **W14, The Quiet Pool** | **The old pike**, who has stood still so long that weed grows on him. You see two eyes and a line on the water | W13 is the one stretch of water where no skater goes |
| **V, The Old Nest** | **The usurper**, only after the guardian. Real cuckoo wasps take over a nest, take on its smell and let the workers feed them. She wears the Papermaker's face, and fights as she did, faster | Under the water, behind a false wall in U2. Last year's nest, fallen in |

What they give is open, as in the other levels.

## Hidden places

| Where | What is there |
|---|---|
| T4 | A strip of reed tied round one stem. The only way to tell T4 from T6. Someone else got lost here |
| K2, K6 | A bed the size of a small body; seeds in rows, put away |
| T11 | A little boat of woven reed, tied up and dry |
| O5 | Twenty bundles, tied to go. Nobody came for them |
| L5 | The bark of the leaning stem has split (false): through it instead of over it |
| N2 | The last cell of the nursery is a way out to C6 |
| R | The first wrapping, after the breath. You see it shine under W2 from the start |
| U7 | A shrine that is burning already, and wet tracks leading on |

## The signs

| Where | The sign | First reading | Second reading |
|---|---|---|---|
| K1 | *Lean on whatever looks shut, / it may have been waiting for you.* | False stems | The lantern, and the last door |
| H2 | *From up here there is a way through, / and down there you will forget it.* | Look before you dive | Each life forgets |
| N3 | *She will hide whatever you ask her to, / and she never asks for how long.* | Who lives here | You asked |
| O5 | *Stand still for long enough in the dark / and it will take you for its own.* | Scorpions and wasps | What the dark did to everyone, you too |
| W7 | *It is not as deep as it looks, / you have been to the bottom.* | Later you will go in | You have died at the bottom |
| U2 | *Nobody ever looked for me down here, / that is why I stayed so long.* | A hiding place | An earlier life hid here instead of going up |

## How it looks and sounds

- **Dark green to black**, with one warm color: the straw of dead stems. Grey only for paper. Moonlight only over the heads, and it hurts the eye a little.
- **Three layers of stems**, near ones out of focus in front of the frog. They all sway, each layer a little later.
- **The nest** glows from inside like a lantern with too many covers. Shadows move behind its walls.
- **Sound:** rustling that never quite stops, and when it stops, that means something. The rail's squeal. The hum of the nest, low and even. A drip.
  Under the water all of that is gone, and you hear your own heart.

## How long it takes

Estimated, not timed, with the yardstick of the other levels: 8 seconds a pane for a fast player who knows the level, 20 the first time.

| | Fast | First time |
|---|---|---|
| **To finish** | 36 panes, the shortest run there is (24 to the door with five lights, leaving out the winter store, and 12 out): 5 min. Lights 2.5, guardian 1.5. **About 9** | 75 to 90 panes: 25 to 30 min. Lights 5, guardian with retries 5. **35 to 40** |
| **Everything** | All 87 panes and about 40 again: 17 min. Lights and guardian 4.5, five more bosses 7.5. **About 30** | The same at 20 s: 42 min. Lights and guardian 11, five more bosses 25. **About 80** |

## Numbers to build by

- **Assumed by the test:** 5 cells up, 7 across with the double jump, 10 across where the dash is meant (only the gap in H6), and any stem can be clung to.
- **Nothing is gated by height or distance.** Only the door (`5`) and the water (`|`) keep something shut.
- **Landings are two cells**, except at shrines and where a mob has to walk.
- **A stem keeps its columns** from pane to pane. Cut its gaps in the middle of a pane, never at the edge.
- The test also checks that all six lights can be reached before the door, that nothing under the water is open too early, that the bosses are really hidden, and that
  the frog can get back to the start from everywhere, before and after. It counts cells and doesn't play.

## What has to be made

1. A playtest of the empty level: is a shaft fun, does the stand confuse without boring, is falling back down annoying?
2. The wind, and swaying stems. The false stems and the scorpions both depend on it.
3. Paper: a look for the wrapped lights and the door (the Hollow's root cages stand in).
4. The masked wasp and the water scorpion. Then leech, shrew, snake.
5. A painted style for the reeds, and one for the nest. Willow bark is too heavy for stems one cell wide.
6. The Papermaker, with shadows on paper.
7. The breath: going under water, and a pane with water in it that has another pane below. The engine has water only in the lowest panes.
8. The six events, then the optional bosses.
9. The way in from the meadow and on to the sparse reeds.

## To decide

- **The breath.** The other candidate is *stillness*: stand still and nothing sees you. It fits the theme and the heron even better, but opens no doors.
- **Five of six lights, or all six.** All six make the shortest run 42 panes and about 10 minutes, but take away the choice to leave one out.
- **Three birds** among the optional bosses (rail, bittern, cuckoo) just before a level whose guardian is a heron. If that is too many, the rail goes first.
- **How early the frog-sized wrapping may be understood.** It is the strongest hint so far that the frog has been here before.
- **The names**: the Rushes, the Papermaker, the guest, the usurper.

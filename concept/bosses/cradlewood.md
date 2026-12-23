# The Cradlewood: five fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
The frog has the double jump, and only against Stilt the cling as well.

## Hush

**The Keeper.** Required. A bullfrog as big as a room, with a throat full of stray lights and his mouth shut on them. The question is where to stand: he has your own moves,
each ten times as large, and every one of them leaves some place free. Who he is and what he looks like is in [concept/mobs](../mobs/README.md#1-giant-bullfrog); his story here is in
[the Cradlewood's DESIGN.md](../../maps/cradlewood/DESIGN.md#hush-the-keeper).

**Built,** in `libs/hush.lua`. `tests/hush_test.lua` plays whole fights with the real frog: the answers below win without losing a light, and
standing still, only jumping, only backing off or only chasing him all lose.

**He is the third Hush.** The first was a bagworm: a small mob made big. The second was [the stoat](later.md#the-stoats-duel-as-built), who is an optional boss again.

**The room:** 26 cells of flat floor and two bare walls. He takes up seven of them, and never walks: he sits, and turns, and leaps. So he is easy to reach, and hard to get past.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Lash** | mid, far | 0.70 | 0.34 | 0.90 | 2 | He sinks onto his elbows. The tongue, along the floor, 480 px out and back | Jump over |
| **Swipe** | near, with room behind you | 0.90 | 0.22 | 0.85 | 2 | He rears up. The tongue, over his head and down in front of him, 80 px out and higher than you jump | Step back |
| **Leap** | any | 0.70 | 0.95 | 1.10 | 2 | He flattens. Up, and down on where you were. Always, if you are still inside him when his opening ends | Toward him, under him, and on |
| **Bellow** | any | 1.00 | 2.62 | 0.10 | 0 | His throat swells, and four lights go up. They come down again 0.6 apart, each where you were when it began to glimmer. He sits there spent all the while | Walk, one way, and don't stop. Under him too: he is harmless |
| **Swallow** (second phase) | mid, far | 0.70 | 1.32 | 1.30 | 2 | Mouth open, he draws the air in, and you with it at 190 px/s. Then it shuts | Run. You are faster than the pull, not by much |

- **First phase:** single moves, slow and heavy.
- **Second phase, at the second break:** it opens with the swallow. Lash → leap, leap → swipe, swipe → lash. When he lands the floor runs away from him both ways, 26 px high: jump that.
  **In a chain** his body does no harm while he winds up the second move: there is no opening to get clear of him in.
- **Greed:** the throat. It counts twice while it swells, and whoever stands there has the lights coming down on them next.
- **The end:** he swells, and doesn't stop, and opens his mouth. All of them go up. His own is left, and it gives the cling.

The other four are optional. They took the places of a shrike who was only a bird, a musk beetle, an ant queen and a moth: two animals as they are, and two that
already crawl about here in small. Each of these has something no animal can do, and it is what the fight is about. All four are built.

## Briar

**Everything she kept,** 2Q. Optional. Built: `libs/briar.lua`, `just briar`.

A shrike with a black mask, a crown of thorns, and canes where her tail feathers should be. She hangs up what she catches so as not to lose it: her room is full
of small things on thorns, a shoe, a lantern, a rag. **What she throws takes root.** The question is the line: over it, under it, or just off it.

**The room:** 27 cells wide, 13 high, three shelves on the left. She comes to the height you stand at, so no shelf is safe. Roots shut both ways out.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Stoop** | any | 0.65 | 0.46 | 0.90 | 2 | From high up, straight down a line you can see, at 760 px/s | Go toward her: the line passes over you |
| **Skim** | any | 0.65 | 0.88 | 0.95 | 2 | Along the floor, at 560 | Jump over |
| **Cast** | any | 0.65 | 1.75 | 1.00 | 2 | Three thorns over your head. They stop behind you, turn round, and come home low | Stay down, then jump |
| **Bloom** | any | 0.80 | 1.13 | 0.95 | 2 | Knocks on the floor, and it flowers with thorns from wall to wall, twice | Jump, and jump again |
| **Wing** | near | 0.60 | 0.15 | 0.75 | 1 | Both wings, forward | Step back |

- **From the air:** between moves she hovers in reach of a double jump.
- **After a break** she always stoops.
- **Second phase, from the second break:** faster, and joined up: stoop → skim, skim → cast, bloom → stoop, wing → skim.
- **Greed:** poking her while the thorns are still behind you.
- **The end:** she lies down among them, and the lights go up out of the room.
- **Her light:** every fifth poke counts twice.

## Vesper

**Two moons,** 4Q. Optional. Built: `libs/vesper.lua`, `just vesper`.

An owl as thin as somebody on watch, with a moon in each eye. **When she shuts them she is gone, and she is wherever they open.** Where she looks, it burns. Each
break takes a piece off her moons. The question is where she is looking.

**The room:** 21 cells of flat floor, 12 high. The way in is a step up on the left, and roots shut it.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Low** | any | 0.75 | 0.28 | 0.95 | 2 | Bends down. Her look goes along the floor, all the way to the wall | Jump |
| **High** | any | 0.75 | 0.50 | 0.95 | 2 | Stands up tall. Her look goes by at the height of a jump | **Don't jump** |
| **Moon** | any | 0.95 | 0.30 | 0.95 | 2 | Turns her face to the roof. A round patch of moonlight follows you, stops, and burns | Step off it when it stops |
| **Pounce** | any | 0.65 | 0.76 | 0.80 | 2 | A leap onto you, claws first. Her wings throw up the dust on both sides as she lands | Go toward her, under her, and on |
| **Cuff** | near | 0.60 | 0.15 | 0.80 | 1 | Opens her eyes right behind you, and both wings come round | Step back |

- **Crowding her:** stay inside her when an opening is over, and she cuffs at once.
- **After a break** she always pounces.
- **Second phase, from the second break:** faster, and joined up: low → high, high → low, moon → pounce, pounce → low.
- **Greed:** jumping before you have seen which way she bends.
- **The end:** her eyes close, and this time she stays.
- **Her light:** the frog's own light reaches further, 170 and not 100.

## Molt

**Too thick for a willow,** 5P. Optional. Built: `libs/molt.lua`, `just molt`.

A cicada who has kept every skin she ever grew out of. They hang on her walls. **She climbs out of the one she has on, and it does what she has just done,** from the
same place, 0.95 later. So every answer has to be given twice, and where you stand after the first one matters. Each break takes a skin off her for good, and what
is under it is paler: brown, chestnut, yellow, and at last a green that is almost white.

**The room:** 21 cells of flat floor, 9 high, inside the head of the willow. In and out through the bark on the left.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Rush** | any | 0.70 | 0.79 | 1.25 | 2 | Low, at 520 | Jump over. Then over the skin |
| **Leap** | any | 0.70 | 0.62 | 1.25 | 2 | An arc onto you | Go toward her. Don't stand there after: the skin comes down on the same spot |
| **Hook** | near | 0.70 | 0.14 | 1.15 | 1 | Both digging arms, out and down | Step back, and wait for the skin's |
| **Wings** | any | 0.75 | 0.83 | 1.20 | 2 | Flies by at the height of a jump | **Don't jump.** Nor for the skin |
| **Pincer** | any | 0.85 | 0.82 | 1.00 | 2 | She on one side of you, a skin on the other, and both run | One jump, over both of them |

- **The skins** can't be poked. They glow brighter just before they go, and show where. She lets one finish before she starts again.
- **Crowding her:** stay inside her when an opening is over, and she hooks.
- **After a break** she always pincers, or rushes if you are too near a wall for two.
- **Second phase, from the second break:** faster, and joined up: rush → leap, leap → wings, wings → rush.
- **Greed:** the second hit of an opening, with the skin on its way.
- **The end:** on her back, with nothing left to climb out of.
- **Her light:** the frog is up again sooner after a hurt (0.1 s).

## Stilt

**One who let go,** T. Optional, after Hush, with the cling. Built: `libs/stilt.lua`, `just stilt`.

A harvestman as tall as his room, with a body no bigger than a barrel. When something has hold of him he lets go of the leg. **The leg goes on without him:** each of
the first two breaks leaves him two fewer, and two more that walk by themselves along the walls. The question is the walls: be up one, and be able to let go of it.

**The room** is T: 20 cells wide, 13 high, bare walls to the top. A shelf hangs under the shaft, new with this fight: without it nobody could get back up into the shaft.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Cage** | any | 0.75 | 0.78 | 0.95 | 2 | A foot down on each side of you, then one where you are | Stay, then step |
| **Scythe** | any | 0.75 | 1.07 | 0.95 | 2 | One foot along the whole floor at 600. From the first break on, a loose leg answers from the other wall 1.2 later | Jump, and jump again |
| **Rake** | any | 1.15 | 0.45 | 1.00 | 2 | All his feet through the floor, as high as a jump | Up a wall. Or a double jump, well timed |
| **Pin** | at a wall | 0.70 | 0.35 | 0.95 | 2 | His feet into both walls | Let go, and stay on the floor |
| **Drop** | any | 0.75 | 0.23 | 1.05 | 2 | Comes up over you, folds his legs, and falls | Aside |

- **Between moves** he hangs in reach of a double jump. He only comes down for an opening.
- **After a break** he always drops.
- **Second phase, from the second break:** faster, and joined up: cage → drop, scythe → cage, rake → pin, drop → scythe.
- **Greed:** living on the wall. He pins whoever does.
- **The end:** he sits down, and the legs stop.
- **His light:** you slide down a wall more slowly, 80 and not 150.

# Later: the heron and the stoat

The heron is built, with a small level of her own. The stoat is built, and in no level yet. The rules all bosses share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
Who they are, and the pictures of their moves, are in [concept/mobs](../mobs/README.md). The tells here are at least as long as the drawn ones.

## The heron

**Guardian of the sparse reeds.** Required. The frog has the double jump, the cling and the dash. Built: `libs/heron.lua`, her water in `maps/sparse/layout.lua`, `just heron`.

She waited for the light to come back, and stood so still that the water forgot it was water. **It holds whoever walks on it, like ice.** Her reflection has had enough of standing still: she strikes from above, and it strikes from below.
The question is the ground: what is about to come out of it, and where it has just been broken.

**The room:** one pane wide, open sky, a mirror from edge to edge, and nothing to stand on but the water. Her two legs are always within reach, and never hurt by themselves. Roots shut both sides.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Stab** | any | 0.90 | 0.16 | 1.20 | 3 | The neck folds, and the bill is where you stood. It sticks. Pulled out, it leaves a hole | One step aside. Her brow is down here now, and counts twice. Then off the cracks |
| **Stomp** | mid, far | 0.85 | 0.50 | 0.85 | 2 | One foot up, and down: a wave both ways | Out from under the foot, and jump the wave |
| **Wing gate** | mid | 0.85 | 0.95 | 0.95 | 2 | A wing comes down behind you and is dragged back to her feet | Jump over it |
| **Kick** | near | 0.75 | 0.16 | 0.75 | 1 | You are at her legs: one of them folds, and goes round | Step back |
| **The other one** | any | 0.95 | 1.86 | 1.00 | 2 | She stands stock-still and shuts her eye. Her reflection looks at you, and its bill comes up under you, three times | Keep walking |
| **Fly-by** (second phase) | any | 0.75 | 4.05 | 1.00 | 2 | She crosses the room, claws at the height of a jump. Then her reflection comes back the other way, a wing cutting the water | Don't jump. Then jump |
| **Dive** (second phase) | any | 0.70 | 1.75 | 1.70 | 4 | A light on the water follows you, stops, and she is there, bill first | Off that spot. The longest opening she has, and the biggest hole |

- **Holes:** the cracks spread for 0.6 s, then it is open for 4.2 s and hurts, and then it closes. Never more than three. Nobody falls in.
- **Crowding her:** whoever stays at her legs after an opening is kicked.
- **Second phase, from the second break:** she opens her wings and the night in them fills the room. That does nothing to you. She flies first, then dives. Faster, and joined up: stab → stab, stomp → wing gate, wing gate → stab.
- **Greed:** the last hit on the brow is the one that leaves you standing on the cracks.
- **The end:** she looks at her feet, sees that the moss has let go, and flies.
- **Her light:** the swipe. Her wing gate is one.

**What went from the older draft:** the logs that split and sink, the knee, the feathers, the lure, the gust and the shake. They were ways to be moved about, and none of them was hers. The reflection is.

## The stoat

**The Runner,** in her warren. **Parked:** an easier duel with her is built and tested, but no level has her yet ([below](#the-stoats-duel-as-built)).
Optional, the hardest fight in the game. All moves but the swipe are expected. The question is all of the others at once, at her speed.

**What changes from that draft**
- **The dance is no longer beaten by turning your back.** That is a riddle: once solved, there is nothing left in it. It is a rhythm now.
- **The dodge has a limit.** She dodges a poke thrown at her while she is free, once, and can't again for 2 s. So a second poke lands: pressure works, if you can stay alive in it. **In an opening she never dodges.**
- **Two coats, two bars.** She has 24 health, falls, gets up white with 24 more. She doesn't heal beyond that: each time she hits you she gets one back, and no more than three in a coat.
- **She breaks only after the flurry,** when she is out of breath. That is when a loose light comes out of the cage.
- **Tells are 0.45 and up, not 0.2.** The wind-up as drawn is too short for anyone to see and answer. The drawn frames can be held on their last one.

**The room:** 20 cells wide, 11 high, bare walls, eight mouths. Nothing in it.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Dash** | mid, far | 0.45 | 0.35 | 0.45 | 1 | Through you at 900 px/s, along the floor | Jump over. She skids |
| **Off the walls** | far | 0.45 | 0.55 | 0.45 | 1 | From wall to wall at the height of a jump, one to three times | **Don't jump.** Under her |
| **Claws** (clash) | near | 0.50 | 0.15 | 0.10 | 0 | One paw, the other, teeth: three of these in a row, 0.35 apart, each a step further | Back, back, and over the last. She has 0.5 open after the teeth, 1 hit |
| **Pounce** | mid | 0.45 | 0.40 | 0.50 | 1 | High, onto where you were | Toward her, under it |
| **Wheel** | far | 0.50 | 0.70 | 0.80 | 2 | Rolls along the floor at 720, up the wall and over the roof | Jump over, and stay off what she is on |
| **Burst** | any | 0.65 | 0.25 | 0.55 | 1 | Her light runs to a mouth in the floor under you. The tail in the other hole is only a tail | Off the mouth |
| **Dance** (clash) | mid | 0.60 | 0.15 | 0.55 | 1 | Three leaps, each closer, as even as a clock. On the fourth beat the bite, always | Step back on the fourth |
| **Flurry** | any | 0.60 | 0.30 | 2.20 | 4 | From the middle of the room, three passes through where you are, each 0.1 sooner after the last, then up from a mouth. Once in each coat, at 8 health left | Aside from each. Then she pants |

- **First coat:** pairs from the first second: dash → claws, off the walls → pounce, pounce → dash.
- **Second coat, white:** the same moves in threes: dash → off the walls → claws, pounce → burst, wheel → dance.
- **Greed:** the second hit. Every opening but two is worth one.
- **The end** stays. She keeps her light.

## The stoat's duel, as built

She was the Cradlewood's guardian for a while, and this is that fight: `libs/stoat.lua`, played by `tests/stoat_test.lua`, with her sheets in `sprites/enemies/stoat`. It is balanced for the double jump alone,
56 health and a break every 10, about a minute. A pane gets her with `boss = "stoat"` in its layout and a line in `BOSSES` (`main.lua`).
**To settle when she gets a place:** which level, how much of the harder fight above goes in, and what she leaves. For now her light still gives the cling.

**The room:** 26 cells of flat floor and two bare walls. Nothing in it. If you lose, you know to what.

**Between moves** she prowls, keeping 100 to 190 px off, quick to back away. **A poke thrown at her while she is free makes her hop back** 150 px, unhurt, and the answer comes at once. Then she can't for
2.5 s, so a second poke lands. She never does it in an opening, nor with a wall behind her.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Dash** | any, with room behind her | 0.60 | 0.45 | 0.75 | 2 | Flat to the ground, backing off. Then through you at 760 px/s, and a skid 80 px behind you | Jump over |
| **Kick off** | far | 0.60 | 0.90 | 0.10 | 0 | She runs to the wall further from you, a little way up it, and looks back over her shoulder. Then across the room at 860, at the height of a jump. She always goes on to a dive | **Don't jump.** She goes over you |
| **Dive** | any | 0.62 | 0.80 | 0.90 | 2 | From high on the other wall: out over the floor, then down where you were | Toward her, under her |
| **Claws** | near, with room behind you | 0.72 | 0.92 | 0.80 | 2 | She rears up. One paw, the other, each a step further, 0.36 apart, then the teeth, low and three times as far | Back, back, and jump over the teeth |
| **Pounce** | mid | 0.60 | 0.55 | 0.85 | 2 | Flat again, but looking up: a high arc onto where you were | Toward her, under it |
| **Wheel** (second phase) | any, with room behind her | 0.65 | 1.90 | 1.40 | 3 | Rolled up, along the floor at 700 to the wall, up it and down, and back again | Jump, land clear of the wall, and jump again. She unrolls dizzy |
| **Flurry** (second phase) | any | 0.80 | 2.60 | 2.00 | 5 | She leaps to the middle of the room and hangs there, rolled round her light. Three times down at where you are, each wait shorter than the last | Aside, as soon as she stops turning with you. Three times. Then she is spent |

- **First phase:** dash, walls (kick off → dive), claws and pounce, from the first second.
- **Second phase, at the second break:** it opens with the flurry, and that comes back after three other moves at the soonest. The wall takes two kicks before the dive.
  Dash → claws, dive → pounce, pounce → dash.
  **In a chain** her body does no harm while she winds up the second move: there is no opening to get clear of her in.
- **Greed:** the third hit. Only the wheel and the flurry pay for more than two.
- **The end:** she bows, and leaves the light where she stood. Then she runs to the left wall, up it, and out through the hole in the roof. Her light gives the cling, and that is your way out too.

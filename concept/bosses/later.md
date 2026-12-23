# Later: the heron, the stoat and the Swallower

The heron is built, with a small level of her own. The stoat and the Swallower are built too, in the wet meadow. The rules all bosses share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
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

## The Swallower

**Guardian of the wet meadow (B).** Required. The frog has the double jump, the cling and the dash. Built: `libs/swallower.lua`, `just swallower`.

She was given a light once, when she was small, and she has never been full since. Everything she swallowed shines through her skin. **What looks like islands in her pool is her.**
The question is where the rest of her is: you stand on her, and what you stand on is about to move. She is not the snake of the Rushes, large: that one plays dead and leaves its skin to fight. This one is the room.

**The room:** her pool, one pane wide, a bank five cells deep on each side, and three coils of her between them, level with the banks. Roots shut the way back and the shaft. Falling in costs a light, as everywhere.

**Her coils.** Between moves one goes under and the last one comes up again. **Its lights go out and it shakes for 0.8 s first.** In the first phase that is every second move, in the second every move. Never more than one at a time. Whoever is hurt has them all back.

**Before it starts** she lifts her head, looks at you, opens her mouth and waits 6.5 s to be fed. She knows you, and you always brought something. A poke starts it sooner. Only the first time.

**Her tell** is her lights: they run together at her throat, and the neck draws up into an S. Every opening ends with her head on a bank. In between it hangs over the pool, in reach of a jump.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Strike** | any | 0.95 | 0.45 | 1.35 | 3 | She backs off and shoots along the ground to the wall behind you, as long as she is | Jump over |
| **Weight** | you are on a bank | 1.00 | 0.25 | 1.35 | 3 | Her head goes up to the roof over you, and comes down with all of her behind it | Step aside |
| **Gulp** | you are on a coil | 1.00 | 0.60 | 1.40 | 2 | Light under the coil, and it sinks. Her mouth comes up where it was. Then she flops onto the nearest bank | Off that coil, to either side |
| **Lump** | any | 1.10 | 2.40 | 1.55 | 2 | She lies down across the whole room, her head on the far bank. Two lights go through her, one after the other, and what goes through her throws you | Hop over each. Then to her head |
| **Tail** | any | 0.85 | 1.05 | 1.40 | 3 | It comes up out of the pool on the far side, and sweeps the room at the height of a jump | **Don't jump** |
| **Noose** (second phase) | any | 0.95 | 0.52 | 1.45 | 3 | A loop of her lies round you, and is pulled tight | Double jump, as it closes |

- **Second phase, at the second break:** she opens her mouth and swallows the light in the room. Her own lights are all there is, and they are her tells. She starts with the noose. Faster, three lights in the lump, and joined up: strike → tail,
  weight → noose, gulp → strike, tail → strike.
- **Greed:** the fourth hit. And staying out on the coils after an opening, with one of them dark.
- **The end:** she rolls over and plays dead, one eye on you. Then she gives it all back: light after light goes up from her mouth, and with each she is thinner. The skin stays, grey and empty, and is the bridge over her pool. Out of it comes a
  snake no longer than your arm, and goes home.
- **Her light:** the spit. The frog lets one light go, in an arc. It lights the place where it lies, opens the shut buds, and comes back.

## The stoat

**Fleet, the Runner,** in her warren under the wet meadow (N). Optional. The frog has the double jump, the cling and the dash. Built: `libs/fleet.lua`, `just fleet`.

You told her once not to stop until it was safe, and gave her a light to carry. She has run with it for so long that **she is wherever it is.** She throws it, and a moment later she is there too.
Her tail burns out into light, and the marks on her flanks have never gone dark. The question is all your answers at once, at her speed, and the light tells you which.

**The room:** 20 cells wide, 11 high, flat, two bare walls, eight mouths where her tunnels end, and one shaft of daylight. Nothing in it: if you lose, you know to what. Roots shut the way in.

**Between moves** she prowls, 100 to 190 px off. **A poke thrown at her while she is free makes her hop back,** unhurt, and the answer comes at once. Then she can't for 2 s, so a second poke lands. She never does it in an opening.

**Her light** leaves her throat when 0.6 of a tell is over, which is when the spot is settled, and is there when the tell ends. **Poked out of the air it trips her:** she falls over her own feet and lies open for 1.7 s.
A ring round the light says that it can be. After that she holds on to it for 8 s, and there is no ring. It is never needed. It is for whoever comes back to a fight they love.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Fling** | any, with room behind her | 0.65 | 0.45 | 0.75 | 2 | Flat to the ground, backing off. The light goes past you along the floor, and she goes after it at 760 px/s | Jump over |
| **Kick off** | far | 0.62 | 0.75 | 0.10 | 0 | She runs to the wall further from you and a little way up it. The light flies across at the height of a jump, and she after it. She always goes on to a dive | **Don't jump.** She goes over you |
| **Dive** | any | 0.62 | 0.80 | 0.90 | 2 | From high on the other wall, down to the light, which is where you were | Toward her, under her |
| **Claws** | near, with room behind you | 0.72 | 0.92 | 0.80 | 2 | She rears up. One paw, the other, 0.36 apart, then the teeth, low and three times as far | Back, back, and jump over the teeth |
| **Pounce** | mid | 0.65 | 0.55 | 0.85 | 2 | The light goes up in an arc and comes down where you were, and she takes the same way | Toward her, under it |
| **Ring** (second phase) | any, with room behind her | 0.75 | 3.30 | 1.40 | 3 | The light runs round the whole room, floor, wall, roof and wall, and she runs after it, and past you a second time | Jump, get away from the walls, and jump again |
| **Flurry** (second phase) | any | 0.80 | 2.60 | 2.00 | 5 | She leaps to the middle of the room and hangs there, rolled up. The light drops to where you are and she drops on it, three times, each wait shorter | Aside each time. Then she is spent |

- **Second phase, at the second break: winter.** She shakes off her summer coat and is white, and snow comes down the shaft. It does nothing to you. She is faster, and opens with the ring and then the flurry. The wall takes two kicks before the dive.
  Joined up: fling → claws, dive → pounce, pounce → fling. **In a chain** her body does no harm while she winds up the second move.
- **Greed:** the third hit. Only the ring, the flurry and a trip pay for more than two.
- **The end:** she bows. Then, for once, she stops: she lies down round her light and sleeps, and all her tunnels glow.
- **Her light:** the first poke within 0.6 s of a dash counts twice.

**What went from the older drafts:** turning your back on her dance, the tail that is only a tail, the two bars of health and the light she wins back by hitting you. They were riddles, or made a long fight longer. The clash of claws became the light you can poke out of the air.

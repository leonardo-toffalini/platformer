# The Hollow: three fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).

## Tock

**The Doorkeeper.** Required. The frog has a single jump and the poke, so this fight teaches the three things all the others stand on: jump over, get
out from under, hit in the pause.

**Built,** in `libs/tock.lua`. `tests/tock_test.lua` plays whole fights with the real frog: the answers below win without losing a light, and
standing still, only jumping or only backing off all lose.

**What changed from his first fight:** he can be hurt all the time, so there is always a reason to be near him. Turning him over is his break, so his
three bark plates still come off one by one. He got two new moves, one of which punishes jumping. The charge no longer always crosses the
whole room. Later the slam, straight up and straight down, became a dive on open wings, and he got two moves of magic made of what he has kept: his
keys and his tally.

**The room** stays: 26 cells of flat floor between two walls. The shelves are for the way out, too high for a single jump.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Charge** | any, but touching | 0.50 | 0.75 | 0.70 | 1 | Runs through you at 540 px/s and brakes behind you. **With a wall close behind you he can't brake:** he crashes and is dazed for 1.5, worth 3 hits | Jump over. Better: stand with your back near a wall first |
| **Toss** | near | 0.60 | 0.15 | 0.75 | 2 | Head down, then up: a hook in front of him, as high as a jump | Step back, then in again |
| **Hop** | near, mid | 0.45 | 0.50 | 0.80 | 2 | A small click: he flies in a flat arc and lands well behind you | **Don't jump.** Stay, and he goes over you. Turn round and follow |
| **Toll** (magic) | near, mid | 0.50 | 0.50 | 0.70 | 1 | Rears up, his seal turning behind him, and strikes the floor. The days he counted run out along it both ways at 420, 34 high | Jump over them |
| **Keys** (magic) | any but touching | 0.50 | 1.50 | 0.90 | 2 | Flies over you in an arch and lets go of his three keys on the way. Each hangs for 0.45, shows its way for the last 0.18, and shoots down it. The first two go where you were, **the last where you are going** | Run, and turn back when the last one has settled |
| **Dive** | any | 0.35 | 1.05 | 0.85 | 2 | Bent, a click, and he takes wing: up and back in a curve, over the top without stopping, and down on you. His seal runs **ahead of you** on the floor, stops, and 0.55 later he is down on it. Standing and walking on both get hit | Keep moving, and turn back when the seal stops |

- **How it goes:** single moves until the first break, so that each is met alone once. A break turns him on his back and takes a plate, and he gets up with a dive. The room between you and the wall is the lesson:
  a player who chooses where to be charged gets three hits for one jump.
- **Every plate gone makes him 5% faster,** down to 0.85 without any, and from the first one on he joins moves: charge → hop, hop → dive, toll → hop, and dive → dive.
- **No plates left:** he clicks a second time at the top of a dive.
  Crashes and dives shake a cage loose above you, as now: it shakes for 0.7, then drops straight down. Two stay up.
- **Greed:** he is up again 0.2 after an opening (0.35 for the others), and the toss reaches whoever is still standing there.
- **The end** stays: three clicks, each weaker, and the double jump.

## Latch

**The other doorkeeper,** W17, behind the room with his name on it (W13). Optional, and open before Tock: single jump and poke. Built: `libs/latch.lua`, `just latch`.

A house centipede in old lock plates, with light in the keyholes. Tock was given a door and shut it. Latch was given one too, and it leads nowhere. He has
opened every other door there is, looking for the one that goes out. He goes in at one and pours out of another, and the rest of him follows, so he can be in
two places at once. Every door shines before he comes: the fight asks **where that is, and which way he goes from there**.

**The room:** 24 cells wide, 11 high, flat. Eight double doors, set into the wood: two in each side wall, one low and one high, two trapdoors in the ceiling and two in the floor. The one low on the left is the way in, and falls shut behind the frog. They rattle one after another when he wakes. **He only ever comes and goes by these**, and there is none that he doesn't use.

**His body:** what is seen of him is what counts. The tongue can hit any piece of him, and any piece hurts, but **only while he attacks**: then his keyholes burn. Between attacks he can be touched.

**Two of him:** every ring is a lock with 6 health of its own, and glows as it gives way. Break one in the middle (from the third to the eighth of eleven) and he falls in two. The hind part grows a face.
That counts as a break. The health that is left is shared out by length, and each half dies on its own. They take turns: one attacks while the other lies there and can be hit, then crawls to a door.
There are never more than two. Going for the head alone works as well, and he stays whole.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Hall** | any | 0.65 | 0.80 | 0.80 | 2 | The low door in the farther wall. He runs along the floor at 620 px/s, past you | Jump over him |
| **Lintel** | any | 0.65 | 0.80 | 0.85 | 2 | The high door in the farther wall. He goes over your head and lands behind you | **Don't jump.** Let him pass |
| **Hatch** | any | 0.70 | 0.40 | 0.95 | 2 | A ring runs along the floor **ahead of you**, and stops, and the trapdoor in the ceiling nearest to it shines. He drops from it onto the ring, and hangs there | Keep moving, and turn back when it stops |
| **Traps** | any | 0.55 | 2.25 | 1.00 | 2 | Three times out of a trapdoor in the floor, in a high arch and down on the ring: where you were when it began to shine, but **the last where you are going**. You can walk under him | Keep walking one way, and turn back at the third. He falls over after it |
| **Snap** | near | 0.60 | 0.14 | 0.75 | 1 | He rears up and strikes with both poison claws | Step back |

- **Leaving:** for all but the snap he first goes in at the nearest door in the floor or low in a wall, and all of him after his head. What still hangs out can be hit.
- **Each break makes him 5% faster,** down to 0.85 at the third, and from the first one on he joins moves: hall → lintel, lintel → hatch, hatch → hall, snap → hall.
- **After a break** he gets away through a door, and comes back by a hall, a hatch or the traps.
- **Greed:** hitting the half that lies there while the other one's door already shines.
- **The end:** he curls up in front of all those doors, and they fall shut. What was behind them goes up. If there are two of him, the first half beaten goes dark, and the other fights on.
- **His light:** pokes come back faster (0.12 s and not 0.2).

## Rime

**Four winters down,** Y3. Optional, after Tock: the double jump is new, and here it is worth the most. Built: `libs/rime.lua`, `just rime`.

A long-eared bat who hung herself up to sleep for one winter, and asked somebody to wake her when it was over. Four winters have settled on her since. She
wears them: a crown, icicles along her wings, a mantle. She is not wrong that it is winter, because it is wherever she is. Her call can be seen, and brings
the ice down. Where she falls, frost runs along the floor.

**The room:** 22 cells wide, 14 high, with three shelves. The only way out is the shaft you came down, and roots close it. She comes to the height you stand at, so no shelf is safe.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Swoop** | mid | 0.50 | 0.68 | 0.85 | 2 | Rears up, then comes down and along the floor with her wings high | Double jump over |
| **Glide** | mid | 0.50 | 0.70 | 0.90 | 2 | Comes down level with a jump, wings flat, and passes a frog's height over the floor | **Don't jump.** Let her pass |
| **Hail** | any | 0.60 | 0.86 | 0.90 | 2 | Icicles grow over you and to both sides. She calls, and they fall one after another, from the middle outward | One small step, to stand between two |
| **Drop** | any | 0.60 | 1.25 | 1.00 | 2 | Wraps herself up over **where you are going**, stops, and falls like a bell. Frost runs out both ways, knee high | Keep moving, turn back when she stops, then jump the frost |
| **Wrap** | near | 0.65 | 0.16 | 0.80 | 1 | Lands beside you, wings wide, and closes them | Step back |

- **From the air:** between moves she hovers just over a single jump. A double jump reaches her there, and a hit gives the double jump back.
- **The openings are on the ground:** after every move she sinks to the floor, out of breath, or stands stuck in it.
- **Breaks:** each takes a winter off her: the crown, the icicles, the mantle.
- **Each winter gone makes her 5% faster,** down to 0.85 without any, and from the first one on she joins moves: swoop → glide, glide → drop, hail → swoop, drop → drop.
- **Greed:** jumping up at her as she winds up. Winding up she is harmless, but the glide is meant for whoever is in the air.
- **The end:** she lies down with her wings out, and the winters go up as snow. The roots over the shaft let go.
- **Her light:** you stay safe for longer after a hurt (1.6 s and not 1.1).

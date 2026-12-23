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
| **Charge** | any, but touching | 0.70 | 0.90 | 0.70 | 1 | Runs through you at 440 px/s and brakes behind you. **With a wall close behind you he can't brake:** he crashes and is dazed for 1.5, worth 3 hits | Jump over. Better: stand with your back near a wall first |
| **Toss** | near | 0.70 | 0.15 | 0.75 | 2 | Head down, then up: a hook in front of him, as high as a jump | Step back, then in again |
| **Hop** | near, mid | 0.60 | 0.60 | 0.80 | 2 | A small click: he flies in a flat arc and lands well behind you | **Don't jump.** Stay, and he goes over you. Turn round and follow |
| **Toll** (magic) | near, mid | 0.65 | 0.50 | 0.70 | 1 | Rears up, his seal turning behind him, and strikes the floor. The days he counted run out along it both ways at 420, 34 high | Jump over them |
| **Keys** (magic) | any but touching | 0.60 | 1.70 | 0.90 | 2 | Flies over you in an arch and lets go of his three keys on the way. Each hangs for 0.45, shows its way for the last 0.18, and shoots down it | Keep running, and be there when he lands |
| **Dive** | any | 0.50 | 1.20 | 0.85 | 2 | Bent, a click, and he takes wing: up and back in a curve, over the top without stopping, and down on you. His seal on the floor follows you, stops, and 0.5 later he is down on it | Keep walking, and turn when the seal stops |

- **How it goes:** single moves only. A break turns him on his back and takes a plate, and he gets up with a dive. The room between you and the wall is the lesson:
  a player who chooses where to be charged gets three hits for one jump.
- **Second phase, at the third break, no plates left:** charge → hop, hop → dive, toll → hop, and dive → dive. He clicks a second time at the top of
  a dive, and comes down where you are going to be.
  Crashes and dives shake a cage loose above you, as now: it shakes for 0.7, then drops straight down. Two stay up.
- **Greed:** he is up again 0.35 after an opening, and the toss reaches whoever is still standing there.
- **The end** stays: three clicks, each weaker, and the double jump.

## Latch

**The other doorkeeper,** W13. Optional, and open before Tock: single jump and poke. A stag beetle, guarding a door that leads nowhere, who will not let
you behind him, because that is where the door is. The first duel, and the first to teach the clash.

**The room,** behind the tied door: 23 cells wide, 10 high, nothing in it but the door at the far end.

**His guard.** Walking and winding up, his horns are down and turn pokes aside from the front, as the beetles' shields do. His back is always open, and so is
his front from the end of an attack until he moves again.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Snip** (clash) | near | 0.60 | 0.12 | 0.55 | 1 | The horns snap shut low in front of him | Hop over it, or step back |
| **Lift** (clash) | near, mid | 0.60 | 0.20 | 0.80 | 2 | Horns under, then up: everything in front of and over his head, but not the floor further out | **Don't jump.** Step back, then in |
| **Shove** | mid, far | 0.65 | 0.80 | 0.85 | 2 | Head down, he runs you toward the wall at 460 px/s and stops | Jump over. You land behind him |
| **Back kick** | near, behind him | 0.60 | 0.12 | 0.45 | 1 | You have been behind him for more than a second: both hind legs | Step away from it |
| **Pin** (second phase) | any | 0.65 | 0.55 | 1.30 | 3 | He opens his wings, lifts off and comes down horns first where you stood | Move. The horns stick in the floor |

- **How it goes:** snip → lift is his sentence, and it comes from the first minute: over the low one, and don't jump again. Shove brings him to whoever
  keeps away. The fight opens up once you see that every jump over him is worth two hits on his back.
- **Second phase, at half:** snip → snip → lift, shove → back kick, and pin.
- **Greed:** staying behind him. It is the best place in the room for exactly one second.
- **The end:** he backs up against his door, and stands. The door behind him is a door with wood behind it.

## The maybug

**Four winters down,** Y3. Optional, after Tock: the double jump is new, and this is the fight about using it. A cockchafer, heavy, who flies like something thrown.

**The room:** 22 cells wide, two or three shelves in it (as in Y3 now). The shelves are good places for a moment and he flies through all of them.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Blunder** | far | 0.70 | 1.20 | 1.20 | 3 | Flies at the far wall at 460 px/s, a frog's height over the floor, and hits it | **Don't jump.** Run under him and after him |
| **Plough** | mid | 0.60 | 0.80 | 0.75 | 2 | Head down through the floor at 420, tall as a double jump is high | Double jump over |
| **Up from below** | any | 0.70 | 0.25 | 0.90 | 2 | He has dug in. A ridge follows you, slower than you run, and stops. That is the tell. Then he is up through it | Keep going when it stops |
| **Belly down** | any | 0.65 | 0.80 | 1.00 | 3 | Drops flat from the air. Earth runs out from him both ways, knee high | Out from under him, then jump the earth |
| **Rake** | near | 0.65 | 0.15 | 0.50 | 1 | Front legs, twice as wide as he is | Step back |

- **From the air:** he is broad and slow in a blunder. A poke down from a double jump bounces off him for a hit, and gives the double jump back.
- **Second phase, at half:** up from below → belly down, plough → blunder.
- **Greed:** he gets up from the wall with a rake.
- **The end:** he climbs toward the light at the top of the shaft, gets as far as the first shelf, and settles there to wait.

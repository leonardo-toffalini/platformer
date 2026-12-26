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
| **Charge** | any, but touching | 0.72 | 0.45 | 0.70 | 1 | Draws back from you like a spring, then runs through you at 960 px/s and brakes behind you. **With a wall close behind you he can't brake:** he crashes and is dazed for 1.5, worth 3 hits | Jump over. Better: stand with your back near a wall first |
| **Toss** | near | 0.60 | 0.15 | 0.75 | 2 | Head down, then up: a hook in front of him, as high as a jump | Step back, then in again |
| **Hop** | near, mid | 0.62 | 0.32 | 0.80 | 2 | A small click: he flies in a flat arc and lands well behind you | **Don't jump.** Stay, and he goes over you. Turn round and follow |
| **Toll** (magic) | near, mid | 0.68 | 0.50 | 0.70 | 1 | Rears up, his seal turning behind him, and strikes the floor. The days he counted run out along it both ways at 680, 34 high | Jump over them |
| **Keys** (magic) | any but touching | 0.50 | 1.35 | 0.90 | 2 | Flies over you in an arch and lets go of his three keys on the way. Each hangs for 0.55, shows its way for the last 0.2, and shoots down it. The first two go where you were, **the last where you are going** | Run, and turn back when the last one has settled |
| **Dive** | any | 0.45 | 1.04 | 0.85 | 2 | Bent, a click, and he takes wing: up and back in a curve, over the top without stopping, and down on you. His seal runs **ahead of you** on the floor, stops, and 0.6 later he is down on it. Standing and walking on both get hit | Keep moving, and turn back when the seal stops |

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
two places at once. The fight asks **what comes after this**: he doesn't stop for you between one door and the next.

**The room:** a hall 36 cells wide, a little more than a screen, and 13 high, flat, with his broom, his stool and his tally marks. (It goes on into W18; the view follows the frog through it.) Eight double doors, set into the wood: two in each side wall, one low and one high, two trapdoors in the ceiling and two in the floor. When one that is out of view is about to open, its light comes in at the edge of the screen, at its height. The one low on the left is the way in, and falls shut behind the frog. They rattle one after another when he wakes. **He only ever comes and goes by these**, and there is none that he doesn't use.

**His body:** what is seen of him is what counts. The tongue can hit any piece of him, and any piece hurts, but **only while he attacks**: then his keyholes burn. Between attacks, and while he makes for a door, he can be touched.

**The weave** is nearly all he does. He leaves by the nearest door, and then goes through the room again and again, out of one door and in at another, and only
after the last does he lie there. **Four ways through before the last, five after one break, six after two.** He comes out of the trapdoors in the floor too, and goes in at the first low door past the frog. Once all of him is past, he hurries off, so that the next one comes sooner. Never the same way twice in a row.
**Until the first break one door shines at a time:** the next one waits until all of him is past the frog. After it the next door shines while he is still on his way to the one before, 0.5 s before he comes out of it (0.7 for the first, and 0.2 longer when two in a row come along the floor), and the door he is going to shows a small cold light. **A faint drift of light runs from the shining door roughly along the way he will take,** never exactly, as it mustn't say where to stand to hit him on his way, so that a run can be told from a vault also when the door he is going to is out of view. After the first break he sometimes
waits 0.3 s behind the door: it goes on shining until he comes, so it is the light to go by, and no rhythm.

**All his doors:** from the second break on, each third time he goes through seven before the last, and they rattle before it. He lies there for 1.8 s after it.

**Two of him:** every ring is a lock with 6 health of its own, and glows as it gives way. Break one in the middle (from the third to the eighth of eleven) and he falls in two. The hind part grows a face.
That counts as a break. The health that is left is shared out by length, and each half dies on its own. **They weave together:** the second sets out 0.65 s after the first, so that both are in the room at once, but only one of them lies there at the end.
There are never more than two. Going for the head alone works as well, and he stays whole.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Run** | any | 0.50 | 0.95 | 0 | 0 | Low door or trapdoor to the next, along the floor at 1450 px/s, all of him | Jump, best of all toward him: standing still there is about 0.2 s to get it right in |
| **Vault** | any | 0.50 | 1.15 | 0 | 0 | Out of a low door, and over the frog to the high one opposite | **Don't jump.** It starts like a run, but the drift of light rises over you |
| **Leap** | room behind the frog | 0.50 | 1.05 | 0 | 0 | Out of a high door, over the frog, down on a ring behind it | **Don't jump** |
| **Plunge** | any | 0.50 | 0.95 | 0 | 0 | Out of a high door, down on a ring 270 px **before** the frog, and on along the floor | Jump, toward him. The ring tells it from a leap |
| **Column** | near a trapdoor | 0.50 | 0.62 | 0 | 0 | From a trapdoor to the one right over or under it | Off the trapdoor, to either side |
| **Cross** | near a trapdoor | 0.50 | 0.75 | 0 | 0 | After the first break: from a trapdoor to the one over or under the **other** | Off it, on the side he doesn't lean to |
| **Arch** | any | 0.50 | 1.10 | 0 | 0 | Out of the trapdoor that is farther away, down on the frog, and on to the wall | Back under him, toward where he came from |
| **Drop** | any | 0.50 | 0.35 | 1.15 | 2 | The last: a ring runs along the floor **ahead of you**, and stops. He drops onto it and lies there | Turn back when it stops |
| **Skid** | any | 0.50 | 0.50 | 1.15 | 2 | The last: along the floor, and he stops 170 px past you | Jump over his head. Once it is past you he only brakes |
| **Snap** | near | 0.60 | 0.14 | 0 | 0 | He rears up and strikes with both poison claws. Then **again, 0.36 s later, coming after you**, then he crouches for 0.55 s and runs, and then a drop or a skid | Step back, and keep going back, and jump |

- **Each break makes him 5% faster,** down to 0.85 at the third.
- **After a break** he is away through a door, and weaves.
- **It is not enough to keep off what shines:** a bot that does just that, and never jumps, lost all of its fights. So did those that only stand, jump, back off or chase.
- **Greed:** hitting him until he gets up. He snaps.
- **The end:** he curls up in front of all those doors, and they fall shut. What was behind them goes up. If there are two of him, the first half beaten goes dark, and the other fights on.
- **His light:** pokes come back faster (0.12 s and not 0.2).

## Rime

**Four summers down,** Y3. Optional, after Tock: the double jump is new, and here it is worth the most. Built: `libs/rime.lua`, `just rime`.

A moth with eyes on her wings, who hung herself up to sleep for one winter, and asked somebody to wake her when it was over. Four summers have gone by
above her since. Each of them warmed the tree until its resin ran, and it ran down to her: she wears a crown, drops along her wings and a collar of amber.
That is all she has ever had of a summer, and she doesn't know what it is. Her name is from the dust on her wings, pale as rime. Her call can be seen, and
brings the amber down, with whatever got stuck in it long ago. Where she falls, her dust runs along the floor.

**The room:** a hall 35 cells wide, a little more than a screen, and 15 high, with four shelves. (It goes on into Y4.) The only way out is the shaft you came down, and roots close it. She comes to the height you stand at, so no shelf is safe.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Swoop** | any | 0.74 | 0.48 | 1.20 | 2 | Flies off for a run-up, rears, then comes down and along the floor with her wings high | Double jump over |
| **Glide** | any | 0.76 | 0.48 | 1.20 | 2 | Comes down level with a jump, wings flat, and passes a frog's height over the floor | **Don't jump.** Let her pass |
| **Hail** | any | 0.60 | 0.86 | 1.20 | 2 | Spikes of amber grow over you and to both sides. She calls, and they fall one after another, from the middle outward | One small step, to stand between two |
| **Drop** | any | 0.74 | 0.78 | 1.20 | 2 | Wraps herself up over **where you are going**, stops, and falls like a bell. Her dust shoots out both ways, knee high | Keep moving, turn back when she stops, and jump as she lands |
| **Wrap** | near | 0.55 | 0.16 | 1.20 | 2 | Lands beside you, wings wide, and closes them. Never where a wall is close behind you | Step back |

She is only open after the last of a string. Until then the next attack begins this long after the one before it began: swoop 1.08 s, glide 0.6, hail 0.85, drop 1.0,
wrap 0.55, if somebody is free to do it.

- **She doesn't rest between attacks.** A string is four of them at first, five after one break, six after two. Then she is out of breath for 1.2 s. Everything may
  follow nearly everything: swoop → glide, glide → drop, hail → swoop, drop → drop. But never a swoop on a swoop: nobody has landed from the double jump by then.
- **Her summers fight too.** A summer that is knocked off her doesn't lie down. It is made of dust, has her shape, and flies in between her attacks: a swoop, a glide or a
  drop (that sends nothing along the floor), with the same tell and the same answer. It gathers on the other side of you, while she is still flying past. One poke and it is dust again;
  that costs her nothing, but it spares you the attack. There is one of them at a time, so two attacks at most.
- **The amber stays.** From the first break on, what fell stands in the floor for 7 s and hurts nobody. At her next call it goes back up **first**, and half a second later the new
  amber comes down: step off the stumps that shine, then between the spikes.
- **All four summers.** From the second break on, every third string is only drops: three summers and then she herself, one every 0.8 s, each over where you are
  going. She lies there for 1.8 s after it.
- **From the air:** between moves she hovers just over a single jump. A double jump reaches her there, and a hit gives the double jump back.
- **Breaks:** each takes a summer off her: the crown, the drops, the collar.
- **Each summer gone makes her 5% faster,** down to 0.85 without any.
- **Greed:** jumping up at her as she winds up. Winding up she is harmless, but the glide is meant for whoever is in the air.
- **The end:** she lies down with her wings out, and the summers go up as golden dust. The roots over the shaft let go.
- **Her light:** you stay safe for longer after a hurt (1.6 s and not 1.1).

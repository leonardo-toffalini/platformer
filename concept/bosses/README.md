# Boss fights: the mechanics

How every boss of the three levels fights, required and optional, and the two from [concept/mobs](../mobs/README.md) that have no level yet.
Mechanics only: looks, effects, sound and music are made elsewhere. **All of the three levels are built** (`libs/`, a file each), and no person has playtested them yet. So are the heron, with a small level of her own, and the stoat, in the wet meadow.

- **This page:** the rules all of them share, and the list.
- **[hollow.md](hollow.md):** Tock, Latch, Rime.
- **[cradlewood.md](cradlewood.md):** Hush, Briar, Vesper, Molt, Stilt.
- **[tangle.md](tangle.md):** the Weaver and the Suitor, Withy, Snarl, Eddy, Dirge, Cleave.
- **[later.md](later.md):** the heron, the stoat.

`just test` reads the tables on these pages and plays every move against the real frog ([what it checks](#what-has-been-checked)).

## What makes a fight here

1. **You can always hit it.** No waiting for the moment it may be hurt, no "do this three times". A few turn pokes aside from the front, and that is
   something you see and walk round. Bosses have health and never show it (REVIEW.md). The spider pair float out of reach, and that is the same rule:
   nothing shields them but the height, and you can always climb.
2. **The fight is distance and timing.** Never a trick, a lever or a thing you have to lure it into. Where the room matters, it makes you better off,
   and the fight can be won without it.
3. **One tell, one answer.** The same start always ends the same way, and the answer always works. No feints.
4. **You take your turn.** Every move ends in an opening priced in hits. One more than the price is greed, and the next move collects.
   (Latch, an optional boss, goes through several doors before he rests, and sometimes waits behind one. The door's light still tells the truth.
   Rime, the other one, attacks four to six times before she rests, and what was knocked off her attacks in between.)
5. **No single habit wins.** Each boss has a move that punishes jumping, one that punishes standing still, and one that punishes keeping away.
6. **It gets harder by joining moves you know,** not by new rules. A second phase is faster, in chains, with one or two new moves.
7. **It asks one question,** which nobody before it asked.

| From | Taken |
|---|---|
| Hollow Knight | Knocked off balance after enough hits, and then a few free hits |
| Silksong | Bosses as quick as you, who chain, and are best fought from the air |
| Ori | The move you have just won is what the next fights are about. Moving well is the defence |
| Blasphemous | Weight: long wind-ups, long reach, and a real price for each |
| Dead Cells | Pressure. Next to no time between attacks, and running away brings the boss to you |

## The rules they share

**Numbers.** A poke takes 1, a swipe 2 (`Player:attackDamage`), and everything here is balanced for the poke. The frog lands about three pokes a second
at best, and has three lights.

**The break.** Every so many hits the boss is knocked off balance, whatever it was doing: that is the *Break* column below. It lies open and
harmless for **2.2 s**, about four hits. They hurt, but don't count toward the next break: when they did, Tock spent half his fight falling over.

**No healing.** Nothing in a fight gives a light back: three lights are what you have. (A break used to shake a loose one out of the boss. That made every fight too easy, and it is gone.
Spending the special meter to heal, or on something wilder, may come later.)

**Contact.** A boss's body hurts, except in an opening or a break (Tock's `isHarmless` already works like this).

**Mercy.** A hit costs one light, whatever hit you. The boss finishes the move it is in, then starts no other for 0.6 s. The frog blinks for 1.1 s as now,
so no single mistake ever costs two.

**Choosing the next move.** *Range* in the tables is the distance between the two bodies when a move may start: near is under 120 px, mid up to 320, far beyond.
The boss picks at random among those that fit, never the same three times running, and any move that has not been seen for five turns
goes first. Between moves it waits 0.35 s (Tock and Latch 0.2, Rime 0.25), walking to the distance it likes.

**Chains.** Moves joined with → have no opening between them: the next tell starts as the last attack ends. The opening of the last move counts, and is
0.3 s longer.

**Second phase.** It starts at a break. (For the Hollow's three it comes on by degrees, a little at each break: [their page](hollow.md).) From then on tells and attacks last only the share of their time under *Faster*. Openings stay as long as they were.

**The trip.** Only the stoat has it. Her light flies ahead of her, and a poke that meets it in the air trips her: a long opening, once in 8 s ([her page](later.md#the-stoat)). It is never
needed, and it is what someone learns who comes back to a fight they love.

**Trying again.** A shrine within two panes of every door ([not everywhere yet](#to-build-it)). The greeting plays once: after a death the boss is up 0.7 s after you come in. It starts
from full health, and so do you.

**The end.** Health at zero starts the ending. Nothing can hurt you from then on.

## The list

*React* is the least time a player ever gets to see a move and start the answer, in the fastest phase. *Clean* is how long the fight takes without a
mistake, in seconds. A first win takes two to three times that.

| Boss | Where | You have | Health | Break | Faster | React | Clean | What it asks |
|---|---|---|---|---|---|---|---|---|
| [Tock](hollow.md#tock) | N | single jump | 56 | 8 | 0.85 | 0.35 | 65 | Over, under, and when to hit |
| [Latch](hollow.md#latch) | W17, optional | single jump | 46 | 10 | 0.85 | 0.30 | 79 | One answer right after another, with the next one shining already |
| [Rime](hollow.md#rime) | Y3, optional | double jump | 44 | 8 | 0.85 | 0.30 | 81 | The double jump, and when not to use it, while the last attack is still flying |
| [Hush](cradlewood.md#hush) | N | double jump | 60 | 10 | 0.85 | 0.35 | 96 | Where to stand next to something that size |
| [Briar](cradlewood.md#briar) | 2Q, optional | double jump | 64 | 8 | 0.85 | 0.30 | 84 | Off the line, and what comes back along it |
| [Vesper](cradlewood.md#vesper) | 4Q, optional | double jump | 72 | 8 | 0.85 | 0.30 | 81 | Where she is looking |
| [Molt](cradlewood.md#molt) | 5P, optional | double jump | 62 | 8 | 0.85 | 0.30 | 83 | Every answer twice |
| [Stilt](cradlewood.md#stilt) | T, optional | + cling | 64 | 8 | 0.85 | 0.30 | 75 | The walls: up one, and off it |
| [The Weaver and the Suitor](tangle.md#the-weaver-and-the-suitor) | B | + cling | 56 | 8 | 0.85 | 0.35 | 61 | Getting up to them, and two at once |
| [Withy](tangle.md#withy) | P, optional | + cling | 64 | 8 | 0.85 | 0.30 | 89 | Where a long thing comes down |
| [Snarl](tangle.md#snarl) | L, optional | + cling | 64 | 8 | 0.85 | 0.30 | 90 | Where the other two are |
| [Eddy](tangle.md#eddy) | U10, optional | + cling | 56 | 8 | 0.85 | 0.30 | 78 | Going along with the water |
| [Dirge](tangle.md#dirge) | G13, optional | + cling | 54 | 8 | 0.85 | 0.30 | 81 | Reading a tune |
| [Cleave](tangle.md#cleave) | M, optional | + dash | 66 | 8 | 0.82 | 0.30 | 76 | Restraint |
| [The heron](later.md#the-heron) | sparse reeds | + dash | 76 | 10 | 0.85 | 0.35 | 103 | The ground under you |
| [The Swallower](later.md#the-swallower) | wet meadow, B | + dash | 60 | 10 | 0.85 | 0.30 | 72 | Where the rest of her is |
| [The stoat](later.md#the-stoat) | wet meadow, optional | + dash | 64 | 13 | 0.85 | 0.30 | 85 | Everything, at speed, and watching her light |

The clean times are for someone who never misses, and leave out the soft spots. Latch's and Rime's are the bot's: they only rest after several moves, so the table can't tell. (A bot that plays the built Tock takes about 51 s, Latch 79, Rime 81, Hush about 53, Briar 68, Vesper 58, Molt 72, Stilt 59, Withy 68, Snarl 60, Eddy 65, Dirge 70, Cleave 74, the heron 65 and the Swallower 76: it gets more hits in than the table promises, and Hush can be hit all through his bellow.) The first lamplighter is not here: nothing about that fight is decided, and there is no art. Neither are the
guardians of the dense reeds, the water plants and the lake.

**How the order teaches.** Tock: over, under, when. Hush: where to stand. The pair: the air, and two of them. The Swallower: ground that is part of her. The heron: ground that breaks. The optional ones each take one of those further.

**Soft spots.** Three bosses are so big that where you hit them matters: Hush's swollen throat, the Weaver's body while her thorn is stuck, the heron's brow while her bill is stuck. A hit there counts twice, toward
the break as well. It is a reward for going where it is dangerous, and none of those fights needs it.

**Slow to start, quick to land.** The time to react is in the tell, not in the attack: a long windup you can read, drawn back like a spring, and then the attack goes through fast.
Seeing him already on his way is too late to think. When an attack gets faster, its tell gets longer by about as much, so the player has the same time in all.
(The three of the Hollow are built like this. The other levels' bosses still have the older, evener timing.)

**Aim.** Every attack that comes down on "where you stand" picks the spot when 60% of its tell is over. From then on it doesn't follow. (Tock's dive: when his seal stops.)

## What has been checked

`just test` (`tests/bosses_test.lua`) reads the tables above and plays every move against the game's own frog, with that boss's moves unlocked, in the first phase and at the speed of the second:

- standing still, or doing what the table warns against, gets hit;
- the answer in the table doesn't, there is at least the time under *React* to begin it, and at least 0.12 s to get it right in;
- the opening is long enough to get to the boss and land the hits it promises;
- every chain can be answered move by move, starting from wherever the last answer left the frog;
- nobody gets through a fight only by jumping on the spot, or only by backing away;
- the clean times.

So if a number in `libs/player.lua` changes, the test says which fights it breaks. `BOSSES=1 luajit tests/run.lua` prints it all.

**What it can't say:** whether a fight is any good. In the test bosses are boxes, the floor is flat, one attack comes at a time, and the pair don't fight together. Their heights are checked in `tests/spiders_test.lua`, and the built fight, both of them at once, in `tests/pair_test.lua`. Rhythm, reading a tell, and how fair it feels
need playing. The clash, the breaks and the rooms with holes, logs and shelves are not in it either.

## To build it

1. **What they share:** health, the break, mercy, choosing moves, chains, and the door: built, in `libs/boss.lua`. A pane names its guardian in the layout (`boss`), and `main.lua` takes any of them.
2. **Tock:** built. To do: a person playing him.
3. **Hush:** built, a third time: the giant bullfrog, with the bullfrog's drawings. The leap, the swipe and the open mouth borrow his sitting ones (`Hush:pose`). To do: a person playing him.
4. **The spider pair:** built, with their room (the tied chairs and lamps are in `libs/obstacle.lua`) and silk that the dash tears. They have pictures of their own: `weaver`, `suitor` and
   `spider-house` in `tools/spriteGen`. A bot that stays on the net takes about 80 s. To do: a person playing them.
5. **Latch and Rime:** built (`libs/latch.lua`, `libs/rime.lua`), with pictures of their own (`latch`, `rime` and `rime-amber` in `tools/spriteGen`). Every room keeps its own boss now, so a level can have several. To do: a person playing them.
6. **Briar, Vesper, Molt and Stilt:** built, with pictures of their own (`briar`, `briar-thorns`, `vesper`, `molt`, `stilt` and `stilt-legs` in `tools/spriteGen`). What they do alike is
   in `libs/boss.lua`, and one bot trial, `tests/trial.lua`, plays all four. To do: a person playing them.
7. **Withy, Snarl, Eddy, Dirge and Cleave:** built, with pictures of their own (a file each in `tools/spriteGen`), and played by the same trial. `tests/shafts_test.lua` climbs out of the two rooms with a shaft. To do: a person playing them.
8. **The heron:** built, with pictures of her own (`heron-boss` in `tools/spriteGen`) and the water that holds (`glass` in a layout). Her level is three panes for now. To do: the rest of the sparse reeds, a way there from the Rushes, and a person playing her.
9. **The stoat:** built, as Fleet (`libs/fleet.lua`), with pictures of her own (`fleet` in `tools/spriteGen`), in the Warren of the Flagmead. To do: a person playing her.
10. **The Swallower:** built (`libs/swallower.lua`), with pictures of her own (`swallower` and `swallower-skin` in `tools/spriteGen`; her body is drawn along a line, `ribbon`), in B of the Flagmead, and the spit she gives (`libs/spit.lua`). To do: a person playing her, and her in the other panes of the meadow.

**The levels need, for this:**
- **Shrines nearer the optional bosses.** Counted in panes from the boss: W17 and Y3 2 each (W12, Y1), 2Q, 4Q, 5P and T no more than 2 each, L, U10 and M 1 each (E3, U11, E10), and G13 3. Two at most is the rule above.
- **A room behind each tied door** (`J`), of the size its page gives.

## Assumed, and easy to change

1. **Optional bosses are harder than the boss of their level.** Latch and Rime are, by far. The others were not made harder yet.
2. **Tripping her by her light is new,** for the stoat only.
3. **All four optional bosses of the Cradlewood are new animals:** Briar, Vesper, Molt and Stilt for a plain shrike, a musk beetle, an ant queen and a grown-up bagworm. **In the Tangle** Snarl and Dirge took the places of an old water shrew and an old mole cricket, who crawl about there in small. The stick bug and the mantis stayed, with powers they didn't have. Eddy is new, for the island the bullfrog left.
4. **The bullfrog is Hush, and gives the cling.** The pair give the dash, the Swallower the spit. The heron gives the swipe, so nothing before her may need it.
5. **Optional bosses otherwise give one small number** from the `T` table in `libs/player.lua` (a shorter `pokeCooldown`, a longer `invulnTime`), never a move, a higher jump or a heart: those would open gates, or give away the three fireflies. Which
   one from whom is easy to swap: Latch gives the quicker poke, Rime the longer `invulnTime`, Briar a double fifth poke, Vesper a wider light, Molt a shorter stun, Stilt a slower slide, Withy a longer reach, Snarl a firefly for every tenth mob, Eddy a quicker swallow, Dirge double pokes after a hurt, Cleave a dash that is back sooner, and all of them go along into the next levels. Fleet, the stoat, gives a double poke right after a dash.
6. **Taken out of the concepts,** as gimmicks: sticky threads, and luring the Suitor onto them as the way to win, turning your back on the stoat, the heron's lure, hiding under water, and being unable to hurt Hush or the heron except at certain moments.
7. **Names:** Latch, Rime, Briar, Vesper, Molt, Stilt, Withy, Snarl, Eddy, Dirge, Cleave and Fleet are working names. The first two took the places of a stag beetle and a cockchafer, who were too much like what already crawls about in the Hollow.

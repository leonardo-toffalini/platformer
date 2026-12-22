# The Cradlewood: five fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
The frog has the double jump, and only against the moth the cling as well.

## Hush

**The Runner.** Required. A stoat with a stray light in a wicker cage at her throat, which she won't put down. The question is height, at speed: she comes along the
floor, through the air at the height of a jump, and down from above, and each asks for something else. Who she is and what she looks like is in
[concept/mobs](../mobs/README.md#6-the-stoat); her story here is in [the Cradlewood's DESIGN.md](../../maps/cradlewood/DESIGN.md#hush-the-runner).

**Built,** in `libs/hush.lua`. `tests/hush_test.lua` plays whole fights with the real frog: the answers below win without losing a light, and
standing still, only jumping, only backing off or only chasing her all lose.

**She was a bagworm before,** hung on threads, with holes in the floor and cradles to stand on. That fight is gone: a small mob made big, and a room that did the fighting for her.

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
- **She comes back,** white and on two bars, in [the Warren](later.md#the-stoat).

## The shrike

**Behind the tied door of 2Q,** past the thorns of the fly road. Optional. A small grey bird with a black mask, who keeps what she
catches on thorns. (A proposal: there is no art of her.) The question is the line: she attacks from perches, straight, and you learn to stand where the line isn't.

**The room:** 27 cells wide, 13 high, a perch in each upper corner and one low shelf in the middle.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Stoop** | far | 0.60 | 0.50 | 0.85 | 2 | From a perch, straight down the line to where you are, at 760 px/s | Walk toward her: the line passes over you |
| **Skim** | far | 0.60 | 1.10 | 0.55 | 1 | Across the room at your height, at 560 | Jump over. Or bounce off her back for one more hit |
| **Hammer** | near | 0.65 | 0.90 | 1.20 | 2 | Hangs over your head and stabs down three times, following you at walking pace | Keep going one way, out from under her |
| **Wing** | near | 0.60 | 0.15 | 0.50 | 1 | Both wings, as wide as she is long, when you crowd her on the ground | Step back |
| **Thorns** | mid | 0.65 | 0.80 | 1.05 | 2 | Shakes three thorns off her perch in a fan. The one in the middle comes at you | One step aside, in between |

- **Between moves** she flits to a perch, a jump above the floor. A double jump reaches her there: following her is how to end the fight quickly.
- **Second phase, at half:** stoop → skim, skim → skim (out and back), hammer → stoop.
- **Greed:** chasing her up with no jump left when she stoops.
- **The end:** she goes back to her thorns, and takes one thing off them, and leaves it.

## The musk beetle

**Behind the tied door of 4Q,** up on the cradle. Optional. Musk beetles live in old willows, and have feelers longer than themselves. (A proposal: there is no
art of him.) He is slow, and his reach is three times yours. The question is high or low.

**The room:** 24 cells of flat floor. Nothing in it.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Low lash** | near, mid | 0.60 | 0.20 | 0.80 | 1 | A feeler laid flat, then across the floor, 230 px out | Jump, forward |
| **High lash** | near, mid | 0.60 | 0.20 | 0.80 | 1 | A feeler held up, then across at the height of a jump | **Don't jump.** Walk in under it |
| **Crack** | mid | 0.70 | 0.20 | 1.10 | 2 | Both feelers over his back, then down. They land far out, and stay down a while | Go in. Next to him nothing lands |
| **Bite** | near | 0.65 | 0.15 | 0.60 | 1 | You are at his jaws | Step back, but not to where the lash lands |
| **Round** | near | 0.75 | 0.35 | 1.00 | 3 | Winds himself up and turns once, feelers out low on both sides | Jump straight up, and come down on him |

- **How it goes:** he walks at you, without hurry. All his danger is at arm's length and most of the safety is right beside him. The bite is there so that beside him isn't home.
- **Second phase, at half:** low lash → high lash, high lash → low lash (each always shown by its own feeler), crack → round.
- **Greed:** two hits after a lash.
- **The end:** he folds his feelers over his back, both of them, for the first time.

## The ant queen

**In the thick willow head,** 5P. Optional. A wood ant queen who carries everything home. (A proposal: there is no art of her.) She fights with what she carries: a seed as large as she is.
The question is two-in-one: with her load she is slow and guarded, without it fast and soft, and you decide how long she stays without.

**The room:** 22 cells of flat floor, 10 high.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Ram** | mid, far | 0.65 | 0.80 | 0.75 | 2 | Behind her load at 430 px/s. From the front it turns pokes aside | Double jump over her and the load |
| **Hurl** | mid, far | 0.65 | 0.60 | 0.50 | 1 | Throws the load in an arc to where you stand. It stays where it lands | Go toward her, under it |
| **Load slam** | near | 0.70 | 0.15 | 0.90 | 2 | Lifts it over her head and brings it down in front of her | Step back |
| **Rush** (empty-handed) | mid | 0.60 | 0.55 | 0.55 | 1 | Low and fast, jaws open, 520 px/s | Jump over |
| **Bite** (empty-handed) | near | 0.60 | 0.15 | 0.45 | 1 | Jaws | Step back |
| **Acid** (empty-handed) | mid | 0.65 | 0.40 | 0.80 | 2 | Tail under her and forward: a jet that falls in front of you and behind you, and lies there for 1.2 | Stand still. It lands on both sides |

- **How it goes:** after a hurl she fights two or three moves empty-handed, then walks to the load and lifts it: **1.2 open, 3 hits**, wherever it lies. So you want
  the load to land far from her, which means letting her throw from far away.
- **Second phase, at half:** hurl → rush, ram → load slam, rush → bite.
- **Greed:** standing between her and the load when she wants it back. She doesn't go round.
- **The end:** she puts the load down.

## The moth

**One who let go,** T. Optional, after Hush, with the cling. A bagworm who did leave the bag. (A proposal: there is no art of her.) She is the lightest boss and the
only one who doesn't seem to be angry. The question is the wall: half the fight is off the ground.

**The room** is T as it is: 20 cells wide, 13 high, bare walls to the top.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Swoop** | far | 0.60 | 1.00 | 0.70 | 2 | Down one wall, along the floor at 620, and up the other | Jump at the bottom of it. She slows down as she climbs: follow her up the wall |
| **Three darts** | mid | 0.60 | 0.45 | 0.75 | 2 | To where you are, stop, again, stop, again. Each has its own short tell | Up over each, and hit her as she stops the third time |
| **Settle** | any | 0.65 | 0.70 | 0.95 | 3 | Wings shut, she drops on where you stood | Aside |
| **Dust** | any | 0.70 | 0.90 | 0.80 | 2 | A sheet of dust sinks over the floor, as high as a jump, and is gone | Up on a wall, and stay there. She is up there too, and soft |
| **Fan** | near | 0.60 | 0.15 | 0.50 | 1 | One beat of her wings, close | Step back |

- **Second phase, at half:** swoop → settle, dust → three darts (off the wall and over them), swoop → swoop from the other side.
- **Greed:** a third hit on the wall, with the floor still full of dust.
- **The end:** nobody falls. She has had enough, sits down on the wall, and folds her wings.

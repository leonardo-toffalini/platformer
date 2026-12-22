# The Cradlewood: five fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
The frog has the double jump, and only against the moth the cling as well.

## Hush

**The Cradlekeeper.** Required. The question is height: she comes from every level of the room, and each asks for the right jump, or for none.
The story, the room and the ending stay as in [the Cradlewood's DESIGN.md](../../maps/cradlewood/DESIGN.md#hush-the-cradlekeeper).

**Built,** in `libs/hush.lua`. `tests/hush_test.lua` plays whole fights with the real frog: the answers below win without losing a light, and
standing still, only jumping or only backing off all lose.

**What changes from that draft:** she has health and can be hit at any time. Unlike the baglings' her bag is old, and every poke tears it. Her three layers come off at her first
three breaks. The holes in the floor are narrow enough for one jump, so a cradle is a help and never a must.

**The room:** 26 cells of woven floor, bare walls. Her humming stops as each tell begins, and her thread pulls tight.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **High crossing** | far | 0.60 | 1.40 | 0.10 | 0 | From the wall she kicks off to the other one, lying in the air, well over your head. She always goes on to a low one | **Don't jump.** Walk under her |
| **Low crossing** | far | 0.60 | 1.20 | 1.25 | 3 | Back again at 560 px/s, down onto the floor within the first 200 px, and she lands spent just past you | Double jump over. Right under her, by the wall, stay: she passes over |
| **Haul** | any, with room behind her | 0.65 | 0.60 | 0.80 | 2 | Backs off and throws a thread at the wall behind you, and it shines. Then she pulls herself along it at 700, along the floor | Jump over the thread. It shows exactly where she will be |
| **Swing** | any | 1.00 | 2.10 | 1.25 | 2 | From high at one side she swings through the middle and back on her thread, low there and high at the ends, and comes to rest in the middle | Leave the middle. She goes up over you at the end |
| **Claws** | near, with room behind you | 0.65 | 0.20 | 0.55 | 1 | Two long arms, high and low together | Step back |

- **First phase, in the bag:** high crossing → low crossing is the move you win from her, shown to you again and again. Swing and haul fill
  the space between.
- **Second phase, at the third break, without it:** half as big, and she runs on the walls. Two new moves:

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Scuttle** (second phase) | any, with room behind her | 0.60 | 0.60 | 0.60 | 1 | Along the floor at 520 on all her legs, low | Jump over |
| **Let go** (second phase) | any | 0.65 | 0.40 | 1.00 | 3 | She is on the roof above you, and falls | Move when she stops |

  Haul → haul, high crossing → low crossing → scuttle. **The first low crossing after each break tears the floor** where she lands: three holes by the end, three cells wide,
  always in the same places. Falling in costs a light. Two cradles hang over the outer holes, and she ties shut any you have let down when she next crosses over it.
  **In a chain** her body does no harm while she winds up the second move: there was no opening to get clear of her in.
- **Greed:** after a low crossing the third hit is safe and the fourth meets the claws.
- **The end** stays: she won't fight on, and you untie the last knot.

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

# The first level, designed again

Asked for by Leo on 2026-12-29: every section has a goal and reaches it. The first version did that in a row, one lesson a screen, and Leo's verdict was that it
felt like Mario and not like Castlevania. This is the second. It is in plain gray shapes: `just sketch first-level`, and F5 to play. The Hollow as it was is
still the game's first level, and a copy is in `maps/hollow-backup`.

## Rules

- **A place, not a row.** The well in the middle is come back to three times, each time able to do more. Every way out of it leads round and back.
- **See it before you can have it.** What needs a later move is in plain sight: the ledge at the start, the opening across the well, the wall at its bottom.
- **Mobs are opponents.** One or two at a time, on ground wide enough to step back on, away from landings where one can't. Nothing alive is a stepping stone:
  bouncing is for teasels (E) and thorns.
- **Something off the way.** Each stretch has money to find: in the open, behind a fight, behind a harder jump, or in a hidden room.
- **A lesson, room to breathe, a twist.** Not every screen teaches. A move comes back later in a place that turns it round.
- **The door before the key.** Nothing is given before the place it opens has been seen, and a move is a key like any other.
- **Every scene has a plan**: what it is for, what is in it, what is learned, what there is to collect, and how the frog should move through it.

Screens are numbered by row and column, both from 1 at the top left: 4,3 is the fourth row and the third column.

## Doors and keys

| Door | Where it is seen | Key |
|---|---|---|
| The wall at the bottom of the well | On the first way down. The way to the pogo opens only from down there | The pogo, in 3,4 The Shut Way |
| The ledge with money at the start | On the first screen | The double jump, from the boss |
| The opening across the well | At the top of the well, before the way down | The double jump, from the boss |
| The long pit in 2,4 Across the Well | In the same screen, over plain ground | A bounce gives the second jump back |

## The scenes

| Scene | Purpose | In it | Learned | To collect | Flow |
|---|---|---|---|---|---|
| **2,1 Out of Reach, 2,2 Two Floors** | Move about, and look around | Steps, gaps, a caterpillar | Jumping. Money lies about for whoever looks | Money at the end of the lower way. More on the ledge, for later | Over the steps, then across the top past the caterpillar, or through below |
| **2,3 to 4,3 The Well** | A place to stop. See where one can't go yet | Thin platforms, a beetle on a shelf, a teasel by a high wall | Thin platforms, a real fight | Money on a high ledge, for later. A hidden room at the bottom | Down to the beetle, down to the lantern, find the wall shut, and up the far side |
| **3,2 Low Roof** (extra) | A twist: do not jump high | Thorns above and below, a beetle | Short hops. A bounce can be a bad idea | Money behind the beetle | In low, fight, and back out the same way |
| **3,4 The Shut Way** | The first bounce, over plain ground | A trunk, a caterpillar, two teasels | The tongue opens things. The pogo | Money over a second bounce, for whoever tries more | Poke through, drop in, bounce up and out |
| **3,5 What Stings Carries** | Bounce where it counts, then fight | Thorns, a beetle | Thorns can be bounced off too | None | Across the thorns onto open ground, fight, drop down the shaft |
| **4,5 Over or Under, 4,4 Two Floors Again** | Choose: bounces or fights | Above, thorns and a teasel. Below, two beetles and a fly | Bounce after bounce, or fighting while climbing | Money on the lower way | Left along either way, out into the well above the lantern |
| **4,2 Down to the Grub, 4,1 Big Boss** | The gate of the level | A beetle on a shelf, a fly, a lantern, the stand-in (`libs/standin.lua`) | Fighting between jumps | Money on the far shelf. The double jump | Bounce up the wall that was shut, down past the shelf, rest, fight |
| **3,1 Up Again** | Enjoy the double jump, over plain ground | High steps, a fly | The second jump | Money across a gap, then the ledge from the start | Up and out onto that ledge, and back to the well |
| **2,4 Across the Well** | A bounce gives the jump back | A pit, a teasel, a beetle | Jump, jump, bounce, jump again | A hidden room at the bottom of the pit | Over the pit, and fight where you land |
| **1,4 The Loft** (extra) | A harder climb for whoever wants it | Two teasels | None, it is a test | Two piles | Up through the roof of 2,4 Across the Well, and back down |
| **2,5 and 2,6 The Long Hall** | The test, over two screens | Thorns, a teasel, two beetles, a fly | None, it is a test | None | Cross, win the fight on landing, up into the next, down the shaft |
| **3,6 Where the Ways Part** | Rest | A lantern | None | None | Go on (not built), or by the ledge back into 3,5 What Stings Carries |

The money (?) is a stand-in and is only drawn in sketches.

## Not built yet

- **Two ways from the last lantern, in any order.** Each frees one of the two lights that hold Tock's door.
- **Tock.** He no longer gives the double jump, so what his light gives is open.

## Numbers

- One jump: 3 up, 5 across at the most. With the double jump: 5 up, 7 to 8 across comfortably.
- A pogo lifts the frog nearly 3 cells from where it hits. It gives back the double jump, never the first jump.
- A dive (a poke diagonally down) stretches a leap by a cell or two. A gap that is meant to be shut has to allow for it: hence the thin platform in the middle of the
  well is two cells higher than its sides.

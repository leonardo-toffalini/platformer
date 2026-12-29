# The first level, designed again

Asked for by Leo on 2026-12-29: every section has a goal and reaches it. A move is shown where it is safe, then used where it matters, then tested. It is in plain
gray shapes first: `just sketch first-level`, and F5 to play. The Hollow as it was is still the game's first level, and a copy is in `maps/hollow-backup`.

Each screen builds only on what the ones before it taught. A part ends with a test and a lantern.

## Part 1: jumping

| Screen | What it teaches | How |
|---|---|---|
| A Solid Ground | Walking and jumping | Steps of one, two and three cells. Three is as high as a jump goes |
| B Small Gaps | Jumping across | Gaps of two, three and four over plain ground: a miss costs only the climb out |
| C Thin Ledges | Platforms are jumped up through | The only way on is up |
| D Thin Landings | Landing with care | Two cells to land on. A fall costs only the climb |
| E Thorns | A jump can cost something | Two cells of thorns on flat ground, then pits of three and four |
| F The Thorn Crossing | **Test** | Narrow landings over one long bed of thorns. Lantern |

## Part 2: the tongue and the pogo

| Screen | What it teaches | How |
|---|---|---|
| G The Shut Way | The tongue | A fallen trunk that only pokes open, then a caterpillar, then a beetle |
| H The First Bounce | The pogo | A wall five high with one fly before it, over plain ground. Then a gap with one fly |
| I What Stings Carries | Thorns can be bounced off, too | Lantern. Two beds too wide to jump |
| J Again and Again | Pogos can be chained | A bed that takes several bounces, then up a wall over two flies |
| K Never Touch the Ground | **Test** | Two flies, a pillar, then thorns on a pillar. Lantern |

## Part 3: the second jump

| Screen | What it teaches | How |
|---|---|---|
| L Big Boss | Must be beaten to go on | The room shuts. The grub is a stand-in (`libs/standin.lua`) until the boss is designed. It leaves the double jump, and the way out is five cells up, too high for one jump |
| M Twice as Far | Two jumps reach further | A gap of seven over plain ground, then one over thorns |
| N The Jump Comes Back | A pogo gives the second jump back | Jump, jump, bounce, jump again. Plain ground first, then thorns with two flies. Lantern after it (N2) |
| O The Way Home | **Test** | Upward, with everything so far |
| Q Where the Two Ways Part | Rest | Lantern. The shaft leads back to the start, over the wall that was too high in A |

## Not built yet

- **Part 4, two ways from Q, in any order.** Each frees one of the two lights that hold Tock's door. The high way tests the pogo and the jump that comes back. The low
  way tests fighting while jumping. The trader's shop, Latch and Rime are off these ways and can be left out.
- **Part 5, Tock.** He tests all of it. He no longer gives the double jump, so what his light gives is open.

## Numbers

- One jump: 3 up, 5 across at the most. With the double jump: 5 up, 7 to 8 across comfortably.
- A pogo lifts the frog nearly 3 cells from where it hits. It gives back the double jump, never the first jump. So the lesson in N needs the double jump.
- A dive (a poke diagonally down) stretches a leap by a cell or two. The second gap in H can be crossed that way without the fly; the wall before it can't be climbed without it.

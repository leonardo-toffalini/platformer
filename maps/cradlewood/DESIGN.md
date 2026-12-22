# The Cradlewood (second area)

Built: the way in from the Hollow, all 98 panes, the cradles, the four lights and the door they hold, the reed skaters, the baglings, the mirror water and a first version of
the humming. Not built yet: Hush and her fight, so the curtain of threads in M stays shut, the cling can't be earned, and
N, O, R, Q, S and T can only be seen by starting in them (`just cradlewood hush`); the way on from Q is sealed. The story under it is in [LORE.md](../../LORE.md).

Concept art is in [concept/cradlewood](../../concept/cradlewood): the water, Hush, her room, the end of her fight, and the small
things. `love tools/conceptGen` paints it.

## In short

| | |
|---|---|
| Place | The swamp forest: willows with their feet in black water, bare drowned trees |
| Theme | **Holding.** In the Hollow someone waited. Here someone won't put down what they carry |
| You arrive with | Jump, poke, double jump |
| You leave with | **The cling**: wall slide and wall jump (`wall` in the code) |
| Guardian | **Hush, the Cradlekeeper**, a bagworm who has tied the stray souls into hanging cradles |
| New things | Open water, cradles with knots, reed skaters, baglings |
| Size | 98 panes on 4 pages of the map. 18 shrines, 4 places for optional bosses. The quickest way to Hush's door is 45 panes |
| Time (estimated, not measured) | 10 to 40 minutes to finish, 25 to 70 for everything: 8 seconds a pane for someone who knows the way, 20 for a first visit, 1.5 to 5 minutes for Hush and for each optional boss |

The cling is the move of this area because it is the game's whole problem turned into a move. You win the power to hold
on from someone who is being destroyed by it. It also suits a tree frog among tall bare trunks.

## The story here

Hush is a bagworm, a caterpillar that lives inside a bag of twigs it has woven and drags everywhere. She was never meant to
stay one. She should have become a moth, but that means leaving the bag.

She and the lamplighter worked together. Some souls were too weak to rise alone, so she wove cradles and hauled them up the
willows on her threads, and at the top the lamplighter opened them. Then the lantern here went dark. A soul let out now
would only sink into the bog, so the cradles were tied shut, just for the night.

**You tied the first knot.** You were frightened, and you told her to keep them safe. She has done exactly that ever since.
With Tock your fault was that you left. Here it is worse: you taught her this. It also prepares the last secret, that you
put out your own lantern. The game never says any of this.

**A clue nobody points at:** every cradle is tied with the same clumsy reed knot, and so is the wrap on your hand.

## How it looks and sounds

- **Against the Hollow:** the Hollow is warm red-brown wood. This is silver-grey bark, pale yellow-green willow leaves in long
  curtains, and still black water. The only warm color is the light inside the cradles.
- **The water is a mirror.** Every cradle hangs twice, once in the air and once upside down below. That is the picture of the area.
- **The great willow** stands in the middle of the level and shows in the background from the first pane, always from another
  side. The route goes round it before it goes in. Twice, something large moves behind its leaves.
- **Sound:** Hush hums. It is faint from the first crown pane and grows as you come closer. At her door it fills the pane.

## The new pieces

**Open water.** The lowest row of panes stands over water. Falling in costs a firefly and puts you back, as it does already.

**Cradles and knots.** A cradle is a woven willow pod with a light in it, hanging high on a thread. Poke its reed knot and
the pod opens, the light rises out of sight, and the empty cradle drops to where you can stand on it. It sinks slowly
under your weight and rises again when you leave. So the way forward is always made by letting a soul go, long before
the game says so. Leaving a pane resets the platforms, but a freed light never comes back.

**Reed skaters.** Pond skaters that patrol the water's surface with a long pale thorn held out in front. Touching one hurts.
A poke from above bounces you off and dips them under for a moment. This is the pogo, which the game has but the Hollow
never teaches.

**Baglings.** Small bagworms on threads. One drops when you walk under it, sits dazed for a second with its head out, then climbs
back up. Poke the head and it is gone; poke the closed bag and nothing happens. They teach Hush's shape before you meet her.

Flies stay. Beetles appear only on the dry ground at the start. Emberthorn grows only up in the crown.

## The route

![The whole level: the low way, the high crown, the four lights, the shortcuts, the tied doors and the way back](../../concept/cradlewood/6-map.png)

```
      gx 0              1                 2                 3               4                5
gy 0 [I Last Light ] [H Cradle Row   ] [G 2nd Lantern ] [F Over Willow] [E Baglings    ] [Q Dry Bank    ] [S] -> next area
gy 1 [J Long Curtain] [P Way Back Up ] [R Empty Cradle] [O The Heart  ] [D Willow's Side] [A Landing     ] [T] <- the Hollow
gy 2 [K Black Mirror] [L Two Knots    ] [M Her Door    ] [N Hush       ] [C 1st Lantern ] [B Wet Feet    ]
```

This is the easternmost page of the map, *The Great Willow*, where the level starts and ends. Between I and J the way goes out over three
more pages and comes back: A to I, the long loop below, J K L M N, then up O, and back through D to A and Q. R is the side room.

### Her door, and the four lights

**Her door is held shut until three of four lights are free** (`knots` in the layout). They sit in great cages, opened with a poke, in any order:

| Light | Pane | How to get there |
|---|---|---|
| The highest | 5U | From the high crown at 5D, up over 5S and 5T |
| By the moon | 5X | From the high crown at 5I, up over 5V and 5W |
| The one nobody sees | 5R | The far end of the high crown, past the point where most go down |
| What the drop hides | 3R | On the hard shortcut from 3H |

One can be left out, so nobody has to take the way they like least. **P**, The Way Back Up, joins the door to H. The door can be found
early, before you know what holds it, and from it the crowns are close again for a light that was missed.

### The high crown

Everything over the old crowns is open: 25 panes, 5A to 5Y, with no walls and nothing underneath but the way below.
```
gy -2             [5Y]                     [5X*][5W][5V]                       [5U*][5T][5S]
gy -1  [5R*][5Q][5P!][5O][5N][5M]    <-    [5L][5K][5J][5I][5H][5G]    <-    [5F][5E][5D][5C][5B][5A]
gy 0   the crowns of stretch 4             the crowns of stretch 3             the crowns of stretch 2
```
It starts at 2A and rejoins the low way at 4H. It is no longer than the crowns below, but harder: most perches are two cells wide and most
gaps ask for the double jump. Falling lands in the pane below (or in its thorns, which cost a light), and **the ways back up** are in 2C, 2F, 2H, 3B, 3D, 4B and
4C, so a fall costs about two panes. Wood stands only at 5C and 5D, 5J and 5K, 5O and 5R: those are the rests and the landmarks.

| Pane | Its one idea |
|---|---|
| 5A The Loose Bough | Folding leaves for the first time, in a hook: out to the right, and back over your own head |
| 5B Two Nests Up | Land and go: a perch and a leaf right under two baglings. On top of their bough it is quiet |
| 5C The Broken Head | Two night flowers that take turns, then wood to stand on. A breather |
| 5D The Lantern Over Everything | Shrine and crossing. One knot opens the way west, one makes the climb to 5S easier |
| 5E The Slack Row | Two rollers in a row, a fly between them |
| 5F Leaning Out | Two swinging logs over nothing |
| 5G Where the Wood Stops | Three flowers on two beats: up and down again without a rest |
| 5H A Bough of Nests | Between two boughs: thorns in the middle, a bagling over each place to land |
| 5I Stairs of Nothing | A crossing: level on to the west, or a stair of leaves up to 5V |
| 5J The Top of the Fork | A hooked bough swings across the only perch: wait, then cross. After it, wood |
| 5K The Head of the Moonlit Willow | Shrine, the first wind. Then the long leap down from the high perch, or the leaf below it |
| 5L Over the Drop | One knot out of reach: jump at it, untie it in the air, and land on what comes down |
| 5M The Crown Beyond | Somebody's fence on a last small bough. Many go down here |
| 5N The Long Bough | Ground at last, with stakes in it: keep running |
| 5O The Bough Before the Head | Three leaves with nothing between them, then a shrine |
| 5P Too Thick for a Willow | Over the head on its roof, or in through the bark. A shelf that leads into the wood gives it away |
| 5Y Where the Cradles Look Small | Off the path, up from that roof: a seat, a fence, the fifth sign and one tied cradle |
| 5Q Two More, Still Tied | 5L twice, with no perch in between |
| 5R The Light Nobody Sees | The wind blows against you, and stops. The third light |

**The two side climbs** are the hardest of all, and have the most sky.

| Pane | Its one idea |
|---|---|
| 5S Over the Crown | A climb past the moon, perch and leaf in turn, and a leap down from the top |
| 5T Cradles in the Moon | Two knots untied from the air, the second higher than the first |
| 5U The Highest Light | Two flowers on two beats, as the last thing before the light |
| 5V Thin as Breath | Three leaves up without a stop, in a light wind |
| 5W Two Cells of Bark | A log, a leaf, a log. Two cells of wood at each end |
| 5X The Light by the Moon | A wheel of logs, and the light behind it |

### The long loop

Its panes are named by stretch and letter. On the map the pages lie as they do here, and left and right leaf through them. Out over the crowns, back along the water:
```
      4: The Far End                       3: The Thin Crown                    2: The Low Boughs
gy 0  [4H][4G][4F][4C][4B][4A]    <-   [3H][3G][3D][3C][3B][3A]    <-   [2H][2G][2F][2C][2B][2A]    <- I
gy 1  [4I][4R][4E][4D][4P][4Q*]        [3R][3F][3E][3M][3N][3Q]         [2Q*][2P][2E][2D][2N][2O]   -> J
gy 2  [4J][4K][4L][4M][4N][4O]    ->   [3I][3J][3K][3L][3O][3P]    ->   [2I][2J][2K][2L][2M]
```
- **2, out** (2A to 2H): flies, baglings over thorns, down under the boughs and up again, a second cradle row.
- **3, out** (3A to 3H): first drops with nothing at the bottom, the throat, and a row of cradles that all sink.
- **4** (4A to 4O): the sleeping hall, the last light as a lift down, then the water: skaters alone, cradles alone, knots.
- **3, back** (3I to 3P) and **2, back** (2I to 2O): everything mixed, and the hum grows again.

There is a shrine about every five panes.

**The hard ways down:** three rooms join the way out to the way back. Each is under a drop that looks bottomless: step off the
ledge you came in on, and there is a ledge below. Then west over thorns, down, and east again, with nothing safe to stand on
but moving things, and out through the roof of a pane by the water. None can be climbed back up.
- **3Q**, from 3A to 3P: past the rest of stretch 3 and all of 4. Night flowers, a swinging log, rollers.
- **3R**, from 3H to 3I: past all of 4. A wheel, two folding leaves, a night flower.
- **4R**, from 4G to 4K: past 4H, 4I and 4J. Rollers, a teasel to bounce off, and two swinging logs with thorns above.

**The four tied doors,** for optional bosses ([the fights](../../concept/bosses/cradlewood.md)). Each has a small test before it, and a shrine within two panes.
- **2Q, the shrike:** in 2G, The Fly Road, there is a gap in the thorns under the middle perch. Dropping into it leads to 2P, where nobody sweeps: thorns,
  a cane, a bagling, a shrine, and the door. The way out is a ladder of logs up into 2H, which can't be entered from above.
- **4Q, the musk beetle:** in 4N a cradle hangs under a hole in the roof. Untie it and it carries you high enough to jump in, to 4P, another cradle, a shrine and the
  door. You drop back out the way you came.
- **5P, the ant queen,** who carries everything home: in the high crown one willow's head is too thick. Its bark lets the frog through. Inside, thorns and a bagling
  before the ledge with the door, and things she has carried in. The shrine is in 5O.
- **T, the moth,** one who let go: from Q through a false wall to S and down, so only with the cling, after Hush. S has a pillar across it, too high to jump, and
  the shrine behind it. T itself stays bare, as her fight needs its walls. What Hush could have been.

**Off the path:** behind the wood at the bottom of G there is a hollow where somebody slept, with one cage of light still burning (the first false wall, with
glowing mushrooms before it). 5B has its roof, 5Y its seat, and P a place where a cradle was never finished.

**Going round**

| Pane | What happens | What it teaches |
|---|---|---|
| A The Landing | You come out of a root tunnel onto dry ground. Two bare trunks make a chimney with a light at its top. Its first foothold is far too high. The only way is down | The promise: you will be back here |
| B Wet Feet | Stumps in shallow black water, first gaps made for the double jump. One cradle is already open, hanging low | Water hurts; a cradle sinks if you stay |
| C The First Lantern | Shrine on a root island. Then a skater on a short stretch of water, with a stump to land on if you miss | Bouncing off a skater |
| D The Willow's Side | Up the outside of the great willow on broken branches. High on the trunk is a hole with light in it, out of reach | Looking up; the second promise |
| E The Baglings | A low bough with three threads: one over safe ground, one over a narrow branch, two together | Wait for the drop, then poke |
| F Over the Willow | The open crown, with the moon and the widest view in the area. Flies over gaps, and the hum begins | Rest, after the climb |
| G The Second Lantern | Shrine. Next to it, the first tied cradle, with nothing at stake. Its light rises into the open sky. In the hole under it, the wood on the right isn't wood | Poke the knot |
| H The Cradle Row | Five cradles over emberthorn. You choose which knots to poke to make a path | Knots as a route |
| I The West Bough | The great willow ends here. One cradle over thorns, and the way on over the other crowns. (The cradle as a lift is now in 4C and 4H) | There is much more of this |
| J The Long Curtain | Back at the great willow. A long drop between curtains of leaves, with flies to catch your fall and baglings to dodge | Control in the air |
| K The Black Mirror | Wide still water, three skaters, no stumps, and a bagling over the middle. Cradles above show the rhythm in their reflection | The test of the bounce |
| L The Two Knots | Cradles and skaters together: drop a cradle, ride it low, bounce off a skater to the next knot | Everything so far |
| M Her Door | Shrine. No enemies. The hum is loud. Roots hold the way in until three lights are free, and behind them is a curtain of threads | Quiet before the fight |
| N Hush | The boss | |

**Coming back with the cling**

| Pane | What happens |
|---|---|
| O The Heart | The inside of the willow, smooth and without a single branch, and full of lights at every height. Up from N, then ten cells of bare wall to the way out; a heavy root hangs in the middle to kick off from. This is the reward: the first long wall climb, with no danger |
| R The Empty Cradle | Optional, through a hole on the left of O, higher than the way out. One open cradle, exactly the size of a small frog, with the best hidden sign |
| D, then A | You come out of the hole you saw in D, and through a gap into the middle of A's chimney |
| Q The Dry Bank | The chimney's top. Stars, dry ground, and the first red twigs of the thickets below. The end, for now |

## Hush, the Cradlekeeper

Her fight is worked out, with numbers, in [concept/bosses](../../concept/bosses/cradlewood.md#hush), and so are the four optional ones. Where they differ from this page, they are newer.

A huge, soft, pale caterpillar in a bag of willow twigs, thorns and shed bark. Only her head and front claws show.

**The arena:** the hollow foot of the willow. The floor is a woven mat with black water under it, the walls are smooth, and dozens of
cradles hang above. Her threads draw shut behind you.

**Her tell is silence.** She hums all through the fight, and stops just before every attack. Her thread also pulls tight and
shines, so it can be played without sound. Tock is the opposite: you listen for his click.

- **The greeting:** she is rocking one cradle. She sees you, and lifts a claw to her mouth: hush. Then she sees what is
  following you, three lights with no cradle, and reaches for them.
- **Phase 1, in the bag.**
  - *The crossing:* she climbs a wall and kicks off to the other one, back and forth and lower each time, until she lands on
    the floor, spent. This is the move you win from her. Keep under her high crossings and jump the last one.
  - *The swing:* she hangs on her thread and sweeps the floor like a pendulum, twice. Jump her, or stand on a cradle.
  - *Your opening:* when she is spent her head is out. Two pokes, and she pulls in while a layer of the bag
    comes apart. Three layers.
- **Phase 2, without it.** She is thin, quick and much smaller than you thought. Her crossings end by tearing through the mat, and each hole
  stays: three by the end, always in the same places. Now you must poke knots for cradles to stand on, and she climbs up to
  tie them shut again. Three more openings.
- **The end:** she doesn't fall. She clings to the wall with one claw and holds the last cradle over the water with the
  others, humming, badly. She won't attack, and poking her does nothing. The only thing left to do is **untie the knot**. The
  light goes up. She watches it until it is gone, and then she lets go of the wall. Her own light is left hanging in the air.

You never land the last blow. The fight ends when you let something go.

**What the room says by itself:** hundreds of cradles, all tied with one knot, and a single one at the top whose reed is far older
than the rest.

Then the cradles open and the lights rise up through the Heart, the way you are about to go. Hush's is not among them, because you
swallowed it.

## The signs

| Where | The sign | First reading | Second reading |
|---|---|---|---|
| A, by the chimney | *You would have to hold on. / You were always good at that.* | You lack the move | You refused to let go |
| C | *What is under you can carry you. / It has before.* | Bounce off the skater | Your earlier lives |
| M | *She will not open her door / until three have been let go.* | Free three lights | Letting go is what she can't do |
| 5Y | *From up here they look like stars. / They should be.* | A view | What the souls in the cradles were meant to become |
| R | *I slept well here. / Do not.* | Someone rested here | An earlier life let itself be kept |

Five in 98 panes. The one at the bounce needs a new carved picture, because nothing else can teach that move. The knots explain
themselves: the first cradle hangs at tongue height beside the second shrine, with nothing else in the pane to poke.

## Numbers to build by

Worked out from the values in `libs/player.lua`, in tiles of 32 px, not yet played:

| | Limit | Use for the path | Use for a gate |
|---|---|---|---|
| Double jump, up | 6.1 | 5 or less | 9 or more |
| Double jump, across, level | 9.4 | 7 or less | 13 or more |

- A tongue hit gives the double jump back, so **no fly, skater or bagling may be near a gate** (A's chimney, D's hole).
- Water appears only in panes with nothing below them. H has nothing below it either, so its floor must be closed.
- With the cling, closed pane edges count as walls. The crown panes need checking for shortcuts after the boss.

## What has to be made

Roughly in this order:
1. (done) A way from one level to the next, keeping moves and health.
2. (done) Two painted styles: the willows, and the water's mirror.
3. (done) Cradles and knots, skaters, baglings, and the panes.
4. Hush. The humming is in, but nobody is there to stop it. The boss, his light and the new move are written for Tock alone in `main.lua` and need to take
   any guardian.

## To decide

**What R gives you.** Now it is only a clue. LORE.md says an extra heart is another of your earlier lives, but the last door
shows exactly three of them, so a fourth firefly would break the reveal. That needs settling before any heart is placed.

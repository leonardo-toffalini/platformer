# The Tangle: six fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
The frog has the double jump and the cling, and only against Cleave the dash as well.

## The Weaver and the Suitor

**The guardians,** B. Required, and won without the dash. **Built** (`libs/spiders.lua`). They float over your head on the two ends of one golden thread, turning round each other, and from the ground you get only what
they let fall. The question is height: get up there, and stay up there, with two of them to watch.

### Why they float

Souls rise. That is what they do in this swamp when nobody holds them. **He carries one, wrapped, and it carries him:** without it he would drop, and without her he would go up like a lost balloon and never
come back. **She has no lift at all.** She hangs from him, over black water, and is what keeps him here. So neither can ever let go, and each believes they are the one doing the holding.

Everything below comes out of that: the one thread, who sinks when, and what is left of the fight when one of them is gone.

### Who they are

You learn them from what they do. Nothing says it.

| | The Suitor | The Weaver |
|---|---|---|
| Is | Small, giddy, a show-off. He has never once arrived with nothing | Huge, exact, tired. She has never dropped a stitch, or him |
| Moves | In swoops, too far and back again. He falls upward when he forgets himself, and has to climb down his own thread | As little as she can. A leg at a time, always the right one, and the thread never goes slack |
| Between moves | Looks at her. Before each attack too | Never looks at him. Her hand on the thread tightens when he is in trouble |
| When he, or she, hits you | Holds the present up to show her, for 0.4 longer than the usual mercy | Has already turned to the next stitch |
| When the other is hit | **Forgets everything and dives.** His dive is always his next move | **Reels him in:** the third hit on him in one opening ends it, and he is pulled up out of reach |

The last row is the one to learn. Going for her brings him down to you. Going for him gets you two hits, and a third if you want her attention.

### The room: a house for two

Two old trunks, a net of silk for a floor, black water under it that you can see and not reach. In between somebody has kept house, in the air. **Everything here is there twice, and tied to its twin** over a beam
in the dark, with the same clumsy reed knot as everything else in this world that should have been let go: two chairs, two lamps.

So the room does what its owners do. **Stand on a chair and it sinks, and the other chair goes up.** It isn't a riddle and there is nothing to solve: it is the way up. Hop on one, and by the time it is down its twin
is a step higher than it was. Whoever keeps crossing the room keeps rising, and whoever sits down ends up on the floor.

```
row 0  #############||||#############   || silk: the way out, with the dash
    2  ##..........................##
    8  ##........LL......LL........##   L  the lamps, a pair, 2 cells wide
   10  55...........................55  5  the doors, shut during the fight. Bare wood over them
   12  55...CC................CC....55  C  the chairs, a pair, 2 cells wide
   16  ##==========================##   =  the net, 14 cells under the ceiling
   17  ##~~~~~~~~~~~~~~~~~~~~~~~~~~##   ~  black water. Nobody falls in: a fall costs you the climb
```
(Not to scale up and down. The heights are these, in pixels over the net, and for the two of them where the underside of the body is:)

| What | Lowest | At rest | Highest | |
|---|---|---|---|---|
| The chairs | 58 | 128 | 198 | Near the trunks. Under the frog one sinks at 50 px/s, and its twin rises as fast. Empty, they drift back at 30 |
| The lamps | 196 | 256 | 316 | Further in, a jump from the chairs. The same |
| The Suitor | 205 | 305 | 405 | 100 from the middle of the thread |
| The Weaver | 205 | 265 | 325 | 60 from it: she is the heavier |

**The ways up,** measured on the real frog:

| From | One jump and a poke up | With the double jump |
|---|---|---|
| The net | 188: neither of them, ever | 265: whoever is low, for a hit or two |
| A chair | 316: whoever is low | 393: her, anywhere |
| A lamp | 444: both, anywhere | |
| The trunks | The cling takes you to any height, and a kick off the wood into the middle. The quickest way, and she sews there too | |

**And then stay up.** A hit in the air gives back the double jump. So under one of them you can poke, jump, poke, jump, and not come down until you miss: about two hits a second. That is the fight at its best, and nobody
has to be told: it is what your tongue has always done. What ends it is the *Open* column.

**The room takes sides.** The net dips under whoever stands on it, the lamps swing before the two of them swing, and a hem runs through the net as a ripple first. Nothing in the room hurts.

### How they move: the turn

Between attacks they **turn round each other,** once in 6 seconds, the thread taut between them, and the middle of it drifts after you at 70 px/s. So there is always one low and one high, and they change places
every 3 seconds. You never wait for them longer than that.

**The thread tells you what is coming.** When an attack begins the turn stops, and how the thread hangs then is half the tell:

| The thread | Who is low | What can come |
|---|---|---|
| Upright | He is | His dive. Her needle, her hem |
| Upright | She is | Her embrace, if you are near. His present |
| Level | Nobody | Both together: she throws him, the skipping rope |

**One attack at a time.** The other hangs still and waits. Attacks of both together count as one.

### What they do

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **His dive** | any | 0.65 | 0.35 | 0.90 | 2 | Hugs the present shut, and with its light gone drops like a stone onto where you stood. Then he hangs at 40 upside down, letting the light out bit by bit, until it lifts him | Out from under |
| **His present** | any | 1.00 | 0.20 | 1.40 | 2 | He lets the present go. It floats to you, and unwraps where you were: a burst of light 100 px wide, higher than a jump. **Without it he has no lift,** and hangs at 100 until it has come back | Walk away from it. Or poke it before it opens: it goes back to him, and nobody ever gave him one before. He is open 0.3 longer |
| **She throws him** | any | 0.70 | 0.75 | 0.90 | 2 | Swings him down to one side of you and lets the thread run: along the net at 620, until it stops him 170 past you. There he hangs at 40, all legs | Jump over |
| **Her needle** | any | 0.75 | 0.25 | 1.20 | 3 | **She sews through the room.** She puts a thorn into the air beside her, and it comes out where you were: through the net, a trunk, a chair, or nothing at all if you were in the air. A bright slit opens there first. The thorn is stuck in it | Away from the slit. Then hit the thorn: she feels it. Or go up while she can't move: **hits on her body count twice** until it is out |
| **Her hem** | mid | 0.75 | 0.70 | 0.80 | 2 | The same thorn in and out along the net, stitch after stitch, at 480. The last stitch pulls her down to it: she hangs at 130 | Jump over. A chair is as good |
| **Her embrace** | near | 0.65 | 0.20 | 1.20 | 2 | All eight legs open, and close on whoever is within 75 px of her, over or under. They are empty, and she hangs at 205, holding herself | Let go of her: down, or aside |
| **The skipping rope** | any | 1.00 | 2.00 | 1.40 | 3 | They pull the thread straight across the whole room, and turn it. It comes along the net three times, 0.9 apart, ankle high. They are enjoying this. Then both are out of breath, and she hangs at 130, he beside her | Jump, jump, jump. On a chair, stay there: it passes under you |

- **How it goes:** on the net you can win it slowly, with the thorn, the dive and what the rope leaves you. The way up is quicker, and more dangerous: under her you are where her embrace is, and he is coming.
- **Joined,** from the first break of either: she throws him → her needle; her hem → his dive.
- **Greed:** the third hit on him. A fourth on her thorn.

**Their health is their own:** he has 24, she has 32, and each breaks at every 8 of their own.

- **He breaks:** the light goes out, and he falls to the end of the thread, 40 over the net. She holds on. You have him to yourself, on the ground.
- **She breaks:** he can't carry her. She sinks to 100, and **drags him down with her** to 205, tugging at the thread. The harder of the two to get to, and it opens both.

### One left

Whoever is left has at least 16 health again. What the fight becomes is up to you, by who you let stay, and both follow from who held whom.

**She is left.** Nothing holds her up any more. She comes down with the thread in her hand, and the house comes down after her: the lamps lie on the net, the chairs hang still. All the height is gone out
of the fight. She is on the net and the trunks, as big as she is, easy to reach and hard to be near.

**He is left.** Nothing holds him down. The house goes up: chairs and lamps rise to their highest and stay. He bumps along under the ceiling, at 340, hauling himself down by threads that end nowhere, and comes at you
whenever he manages it. Easy to beat and hard to get to: from the lamps, or off a trunk.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **She tears it down** (second phase) | mid | 0.70 | 0.80 | 1.00 | 3 | She comes through what is left of her house at 420, as tall as a double jump is high, and doesn't look where she is going | Double jump over, or up a trunk |
| **He falls up** (second phase) | any | 0.60 | 0.90 | 0.90 | 2 | Nobody has the other end. He drops to the net, falls up again, drops, falls, across the room toward you, 0.6 from one landing to the next. He ends on his back, and hangs at 40 | Wait for the first landing, then under him while he is up |

She alone: her needle → her needle, her hem → she tears it down. He alone: his dive → his dive → his dive, his present → he falls up.

**The end.** Whoever is left goes back to the other and holds on, and stops fighting. The golden thread is still tied, in a knot between them. Poke it. His present comes open, and for once she looks at him. Both lights rise, and the last of it is
**the dash,** the move that tears you free, and the silk in the ceiling with it. The house hangs as it did, so the lamps are the way up and out.

### What makes it different from the draft before

They were on the floor with you, and threads you could stick to were what the fight was about. Now nothing sticks. The gift, the thorns, the golden thread, both trunks, the doors and the ending are the same. It also needs no new art to be
tried: she waits, raises and stabs, he runs, pounces and is stuck.

## Withy

**The dead end,** P. Optional. Built: `libs/withy.lua`, `just withy`.

A stick bug who has stood so long in this thicket that everybody takes her for a branch. You stand on her before you know it. **She is her own bow and her own arrow:** she bends, and lets go. **And
whatever she lies down on grows.** The question is where a long thing comes down, and how soon to be gone from there.

**The room:** 22 cells of flat floor, 12 high. In and out over the ledge on the right, or by the false wall on the left. Roots shut both.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Arrow** | any | 0.75 | 0.60 | 1.05 | 2 | Draws herself like a bow, and shoots along the floor at 860. She sticks in the wall | Jump |
| **Topple** | any | 1.00 | 0.32 | 1.15 | 2 | Stands on end, as high as the room allows, and falls over you with her whole length | Go toward her foot, and past it |
| **Wheel** | any | 0.80 | 1.10 | 1.00 | 1 | Cartwheels across the room. Her ends touch the floor only where it glimmers | Stand between two marks |
| **Drop** | any | 0.90 | 0.30 | 1.15 | 2 | Hangs level over you, follows, stops, and falls flat | Out from under her |
| **Lash** | near | 0.60 | 0.14 | 0.80 | 1 | Bends right over, and strikes with her head | Step back |

- **What grows:** where she has lain after a topple or a drop, shoots come up as she rises: 176 wide, higher than the frog, half a second after the floor begins to glow. So hit her, and be gone.
- **After a break** she always drops.
- **Second phase, from the second break:** faster, and joined up: arrow → topple, topple → drop, wheel → drop, lash → arrow.
- **Greed:** the third hit after a topple.
- **The end:** she lies down among the twigs, and is a branch.
- **Her light:** the tongue reaches a little further (8 px more leeway).

## Snarl

**The larder,** L. Optional. Built: `libs/snarl.lua`, `just snarl`.

Three rats whose tails have grown into one knot: a fat one, a thin one, and a pale one who doesn't sleep. The walls were full of food, and each wanted another wall. **When they pull together they are a wheel, a flail
and a rope.** Each break puts another of them in front. The question is where the other two are.

**The room:** 24 cells of flat floor, 12 high. In by the hole in the roof, and out by it: a shelf hangs beside the shaft, new with this fight.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Wheel** | any | 0.80 | 0.80 | 1.10 | 2 | All three roll up round the knot, and across the room at 500 | Double jump |
| **Flail** | any | 0.75 | 1.00 | 1.05 | 1 | Two hold on, and the third is thrown at you by the tail. Then they drag it home along the floor | Aside. Jump it if you are in its way home |
| **Heap** | any | 0.85 | 0.31 | 1.00 | 2 | Up to the roof, and down, one on you and one on each side | Between two of them |
| **Tug** | any | 0.90 | 0.80 | 1.05 | 2 | Two run to the walls, and the one in the middle yanks them in | One jump, over both of them |
| **Bite** | near | 0.60 | 0.14 | 0.80 | 1 | The one in front, all teeth | Step back |

- **Only the one in front** can be hurt. The other two are in the way, and hurt only in the attacks.
- **After a break** they always heap.
- **Second phase, from the second break:** faster, and joined up: wheel → flail, flail → heap, heap → tug, tug → wheel.
- **Greed:** chasing the thrown one instead of the one who threw it.
- **The end:** they lie down on top of each other, as they slept.
- **Their light:** every tenth mob you finish off gives a firefly back.

## Eddy

**A mossy island,** U10. Optional. Built: `libs/eddy.lua`, `just eddy`.

An otter who drowned in his own pool, and hasn't noticed. Moss has grown over him. He is the island, until he blinks. He only wants to play, and he won't have you leave. **The water does what he does:** it stands on
its end, and when he throws it at the roof it stays up there a while. The question is to go along with it.

**The room:** 23 cells of floor under a skin of black water, 12 high. In by the false wall on the right. While the fight lasts, roots shut that and the opening in the roof.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Slide** | any | 0.70 | 0.70 | 1.05 | 2 | On his belly through the shallows, at 580 | Jump |
| **Twirl** | any | 0.75 | 0.70 | 1.00 | 2 | Through the air as if it were water, turning, at the height of a jump | **Don't jump** |
| **Rain** | any | 1.00 | 2.30 | 1.00 | 2 | Juggles the pool up to the roof, and it comes down everywhere but in one dry place. That begins where you are, and walks | Walk with it |
| **Spout** | any | 0.95 | 0.35 | 1.00 | 2 | Dives into a floor that is an inch deep. Rings follow you, stop, and a column of water goes up with him in it | Step off the rings when they stop |
| **Slap** | near | 0.60 | 0.15 | 0.80 | 1 | Both paws, flat | Step back |

- **After a break** he always makes it rain.
- **Second phase, from the second break:** faster, and joined up: slide → twirl, twirl → slide, spout → slide, rain → spout.
- **Greed:** jumping before you have seen how high he goes.
- **The end:** he rolls onto his front, and is an island.
- **His light:** the frog swallows faster.

## Dirge

**The choir,** G13. Optional. Built: `libs/dirge.lua`, `just dirge`.

A blind mole with a star for a face, who leads the singing down here. He doesn't walk: **the ground carries him, and when he lifts his hands it stands up like the pipes of an organ.** What he sings can be seen coming.
The question is the tune: read all of it, and go to him when he draws breath.

**The room:** 24 cells of earth floor, 12 high. In by the false floor of the pane above, and out the same way: a shelf hangs beside the shaft, new with this fight.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Tune** | any | 0.85 | 2.40 | 1.05 | 2 | Shows three notes over his head, high or low, and sings them along the room, 0.82 apart | Jump the low ones. **Stay down for the high ones** |
| **Pipes** | any | 1.00 | 1.15 | 1.00 | 2 | Every other strip of floor shoots up, higher than a jump. Then the others | On a quiet one, then one step over |
| **Breath** | any | 1.35 | 0.40 | 1.15 | 2 | Draws in the air of the whole room, and roars it out. Only close to him is it still | Go to him |
| **Toll** | any | 0.85 | 0.80 | 1.00 | 2 | A pipe lifts him over you, stops, and is gone. He comes down like a bell, and the floor rolls away from him on both sides | Aside, then jump |
| **Swat** | near | 0.60 | 0.15 | 0.80 | 1 | Both spades of hands | Step back |

- **After a break** he always plays the pipes.
- **Second phase, from the second break:** faster, four notes, and joined up: tune → toll, toll → pipes, pipes → tune, breath → swat.
- **Greed:** staying with him after the breath.
- **The end:** he stops in the middle of a line. The others in the walls finish it.
- **His light:** for four seconds after a hurt, pokes count twice.

## Cleave

**A table for one,** M. Optional, after the guardians, with the dash. The hardest fight of the level. Built: `libs/cleave.lua`, `just cleave`.

A mantis who ate the one she was tied to, and has set the table for one since. She cuts, and nothing happens. **The cut hangs in the air, a red thread, and opens a moment later.** She is never where the harm is. The question
is restraint: to stand still in a cage of cuts, and to leave her alone while she sits.

**The room:** 26 cells of flat floor, 10 high. In and out on the left. Roots shut it.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Draw** | any | 0.60 | 0.66 | 0.95 | 2 | She is past you before you see it, and there is a cut along the whole floor | Wait for it, then jump |
| **Hem** | any | 0.65 | 0.66 | 0.95 | 2 | Two cuts, close on either side of you, and one over your head | **Don't move, and don't jump** |
| **Cross** | any | 0.60 | 1.08 | 0.95 | 2 | A leap onto you, and where she lands two cuts through each other | Go under her, and on |
| **Weave** | any | 0.75 | 0.78 | 0.95 | 2 | Cuts from roof to floor through the whole room, one of them through you | Between two of them. When she is faster, a second set, in between |
| **At table** | near | 0.35 | 1.30 | 1.20 | 3 | Folds her blades, and sits. **Hit her now and she answers:** a cut to each side, at once | Leave her alone. Then she is open for longer than ever |
| **Reap** | near | 0.60 | 0.14 | 0.75 | 1 | Both blades | Step back |

- **Between moves** her blades are up, and turn a poke aside.
- **Crowding her:** whoever stays inside her finds her at table.
- **After a break** she always weaves.
- **Second phase, from the second break:** faster, and joined up: draw → hem, hem → cross, cross → draw, weave → draw, reap → hem.
- **Greed:** the only time in the whole list that a boss who looks open isn't. She shows it the same way every time.
- **The end:** she sits down again.
- **Her light:** the dash is back sooner.

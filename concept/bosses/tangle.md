# The Tangle: five fights

The rules they share and the full list are in [README.md](README.md). Times are in seconds, distances in pixels (a cell is 32).
The frog has the double jump and the cling, and only against the mantis the dash as well.

## The Weaver and the Suitor

**The guardians,** B. Required, and won without the dash. **Built** (`libs/spiders.lua`), with the concept's pictures. They float over your head on the two ends of one golden thread, turning round each other, and from the ground you get only what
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

## The stick bug

**The dead end,** P. Optional. The trick is only the way in: a branch you stand on moves. From then on it is an open fight with something as big as the room, all reach and weight. The question is where to stand
among legs.

**The room:** P as it is, 22 cells wide, 12 high. It stands over all of it on long legs, its body a double jump above the floor. Legs and body can be hit alike, and the head counts twice.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Spear** | any | 0.65 | 0.20 | 0.90 | 2 | A front leg comes down on where you stand, point first, and is stuck | One step aside |
| **Scythe** | mid | 0.75 | 0.55 | 0.80 | 2 | The same leg laid down and drawn across the floor | Jump over |
| **Stamp** | near | 0.70 | 0.90 | 0.75 | 2 | Two legs together, close by, and the floor jumps: a wave both ways, knee high | Back, and jump the wave |
| **Fall** | any | 1.00 | 0.35 | 1.60 | 4 | It sways, three times, like a twig in wind, and drops flat with its whole length | Up: a shelf, a wall, or a late double jump. Then the head is on the floor |

- **It sheds legs.** At each break it leaves one behind. It stands lower with every leg, so the body, then the head, come into reach of a single jump.
- **Second phase, at the third break:** spear → spear → spear, walking; scythe → fall.
- **Greed:** after a fall, being beside it as it stands up. That is a stamp.
- **The end:** it stops moving, and is a branch. You can stand on it.

## The old shrew

**The larder,** L. Optional. Small, half blind, never still, always eating too late. The question is breath: she attacks without a pause and pays for it all at once.

**The room:** 24 cells of flat floor, two shelves. A snail shell covers her back: a poke from above bounces you off and does nothing, from the front and behind it wounds.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Rush** | mid | 0.55 | 0.35 | 0.10 | 0 | A short dash through you at 640 px/s | A small jump. She turns at once |
| **Leap** | mid | 0.55 | 0.45 | 0.10 | 0 | At your face, in a flat arc | **Don't jump.** Toward her, under it |
| **Snap** | near | 0.60 | 0.12 | 0.10 | 0 | Up on her hind legs, teeth, as high as you jump | Step back. **Don't jump** |
| **Out of breath** | any | 0.10 | 0.10 | 1.50 | 4 | After three to five of the others she stops, sides heaving, and looks at the food on the walls | Hit her |

- **How it goes:** the chain is always three moves long at first, four after the first break, five after the third. Counting them is the fight. Within a chain she can be hit too, in
  passing, by someone who turns fast enough: a poke behind you as she goes by.
- **Second phase, at half:** faster. That is all.
- **Greed:** a poke at the end of a chain that had one more in it.
- **The end:** she takes something from the wall and eats it, and falls asleep.

## The mole cricket

**The choir,** G13. Optional. The old one who leads the singing. The question is rhythm: everything she does falls on a beat of **0.35**, which starts before the fight and holds until the second phase.

**The room:** 24 cells of earth floor, two shelves. She can't dig through shelves, but they shake after two beats and throw you off, so they are for a breath.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Burst** | any | 0.70 | 0.35 | 0.70 | 2 | Dug in, she follows you as a ridge. It stops for two beats, then she is up through it, as high as the first shelf | Keep going when it stops |
| **Furrow** | mid, far | 0.70 | 1.05 | 0.70 | 1 | Both hands into the floor, and a roll of earth runs across it at 380 px/s | Jump over |
| **Clap** | near | 0.70 | 0.15 | 0.75 | 2 | Both hands together in front of her | Step back |
| **Roof** | any | 0.70 | 1.05 | 1.05 | 3 | She sings one high note. Earth comes down in every other column of the room, and two beats later in the others | Between them, then one step over |

- **How it goes:** the tell is always two beats and the blow always on the third. Someone who hears it can close their eyes.
- **Second phase, at half:** the beat goes to 0.30, and each opening lasts until the next whole beat. The moves come joined: burst → clap, furrow → furrow, roof → burst.
- **Greed:** most openings are two beats. Three pokes don't fit in two beats.
- **The end:** she stops on the beat. The others in the walls go on for four more, and then don't.

## The mantis

**A table for one,** M. Optional, after the guardians, with the dash. The hardest fight of the level: a duel at blade's length. The question is restraint. She doesn't waste a move, and neither can you.

**The room:** M as it is, 26 cells of flat floor. One shelf.

| Move | Range | Tell | Lasts | Open | Hits | What happens | You answer |
|---|---|---|---|---|---|---|---|
| **Strike** (clash) | near, mid | 0.55 | 0.10 | 0.55 | 1 | One arm, straight out, 150 px along the ground. The fastest thing in the level | Jump over it, or dash back |
| **Reap** (clash) | near | 0.60 | 0.25 | 0.75 | 2 | Both blades up and through the air in front of her and over her | **Don't jump.** Back out |
| **Lunge** (clash) | mid, far | 0.55 | 0.45 | 0.80 | 2 | The length of the room at 800 px/s, blades first | Jump over, turn in the air |
| **From above** | mid | 0.60 | 0.55 | 0.90 | 2 | Wings open, up, and down with both blades where you stood | Dash under her |
| **At table** | near, mid | 0.50 | 1.20 | 0.10 | 0 | She folds her blades and stands quite still. **Hit her now and she answers with a strike that has no tell** | Leave her alone. Use it to get behind her or fetch your breath |

- **First phase:** pairs from the beginning: strike → reap, lunge → strike.
- **Second phase, at half:** she opens her wings, and it goes to threes and fours: strike → strike → reap, from above → lunge, strike → reap → lunge → at table.
- **The clash** is at its best here. Three met in a row break her at once.
- **Greed:** at table is the only time in the whole list that a boss who looks open isn't, and she shows it the same way every time.
- **The end:** she sits down again.

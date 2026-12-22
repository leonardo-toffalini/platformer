# Mob and NPC concepts

Designs for creatures that are not in the game yet: the art and a description of each. The world they have to fit is in
[LORE.md](../../LORE.md). **These are starting points, not final designs**, and the bosses need the most work.

- **[regular-mobs.md](regular-mobs.md):** sixteen regular mobs, with art.
- **[wetland-creatures.md](wetland-creatures.md):** the real animals behind them, with photos.
- **This page:** the bosses and the first elite mobs.

The pictures are at the game's own scale, with the frog in each for size. `love tools/mobConceptGen` paints them all, and
`love tools/mobConceptGen heron` only those with that word in their name.

The creatures in them are sprites drawn with LibreSprite, in [sprites](sprites): a layered file, a sheet and a moving picture of each.
[tools/spriteGen](../../tools/spriteGen/README.md) tells how they are made. Building one again replaces edits made by hand.

**The rules for a design**
- It starts from a real animal: its shape, and at least one true habit that becomes how it fights or behaves.
- Whatever it wears or carries is grown, shed, found or carved from the swamp. No metal, glass or cut stone.
- Its tell can be seen before it can hurt you.

| | Creature | Role | Where | Status |
|---|---|---|---|---|
| 1 | [Giant bullfrog](#1-giant-bullfrog) | Guardian (boss) | Open | Starting point |
| 2 | [Water scorpion](#2-water-scorpion) | Elite mob, several of them | Dense reeds | Starting point |
| 3 | [Dragonfly](#3-dragonfly) | Flying enemy, thief | Wet meadow | Starting point |
| 4 | [The spider pair](#4-the-spider-pair) | Guardians (dual boss) | Shrubs or wet meadow | Role decided, fight is a starting point |
| 5 | [Blue heron](#5-blue-heron) | Guardian (boss) | Sparse reeds | Role decided, fight is a starting point |
| 6 | [The stoat](#6-the-stoat) | Guardian (boss), small and very fast | Wet meadow | Starting point |

## 1. Giant bullfrog

![The bullfrog afloat, sitting, and with his throat full of lights](1-bullfrog.png)

![The bullfrog moving](sprites/bullfrog.gif)

[Layered file](sprites/bullfrog.ase) · [Before and after](before-after/1-bullfrog.png)

- **In nature:** bullfrogs float with only their eyes above water, swell their throats to call, and eat other frogs.
- **Look:** a huge, warty, moss-backed frog with heavy lids and a lily pad and its flower for a crown. The souls he has
  swallowed are kept in his throat, which glows when he swells.
- **Behavior:** afloat he passes for a mossy island. You can stand on him, until he blinks.
- **Tell and weak spot:** he swells before each big tongue lash. The swollen throat is where he can be hurt.
- **What he gives:** the tongue swipe. The frog already puffs up its throat to charge it.
- **In the story:** he swallows lights to keep them, as the first lamplighter did and as you are doing.

## 2. Water scorpion

![The water scorpion hiding, on guard, striking and spent](2-water-scorpion.png)

![The water scorpion moving](sprites/water-scorpion.gif)

[Layered file](sprites/water-scorpion.ase) · [Before and after](before-after/2-water-scorpion.png)

- **In nature:** it looks like a dead leaf, breathes through a long tail tube, folds its front legs like a pocket knife, and has a
  red back under its wings.
- **Look:** a leaf-brown body with bitten edges, and one long curved thorn, bound with reed, for a sword.
- **Behavior:** it waits head down under the water with only the tail tube showing, then climbs out to fight.
- **In numbers:** not a boss but an elite mob, and there are several. One alone teaches the fight; later two or three hide in
  the same stand of reeds. Only one comes out at a time while the others keep to the water, so first count the reeds that don't sway.
- **Tell and weak spot:** its tube is the one reed that doesn't sway. On guard, its armor turns pokes aside. After a full
  stroke it is spent and its wing covers spring open: hit the red.

## 3. Dragonfly

![Dragonflies carrying lights and diving at the frog, with empty shells on the reeds](3-dragonfly.png)

![The dragonfly moving](sprites/dragonfly.gif)

[Layered file](sprites/dragonfly.ase) · [Before and after](before-after/3-dragonfly.png)

- **In nature:** dragonflies catch prey in a basket made of their legs, and leave their empty larval shells on reeds.
- **Look:** petrol blue with amber rings, a head that is nearly all eye, and the skeletons of leaves for wings.
- **Behavior:** it doesn't wound you. It dives, takes one of your fireflies in its legs, and carries it off.
- **Tell and weak spot:** empty shells on the reeds say one is near. Poke it before it leaves the pane and the light comes back.
- **To settle:** the last door needs exactly three fireflies, so a stolen one must not be lost for good. Suggestion: it
  returns at the next shrine.

## 4. The spider pair

![The big spider at the hub of her web, the small one with his gift, and the frog caught on a sticky thread](4-spider-pair.png)

![The spider pair moving](sprites/spider-pair.gif)

[Layered file](sprites/spider-pair.ase) · [Before and after](before-after/4-spider-pair.png)

Working names: **the Weaver** (her) and **the Suitor** (him).

- **In nature:** they are nursery web spiders, which live in marshes. The male brings the female a gift wrapped in silk, and
  she guards her young in a tent of web. In a round web the spokes are dry and only the spiral is sticky.
- **Look:** warm brown with cream stripes and banded legs. She is huge and slow and weaves with two long thorns. He is a
  third of her size, all leg, and always carries his gift: a soul, wrapped in silk. One golden thread ties them together.

**You arrive with** the double jump, the wall slide and the wall jump, so this comes after Hush. These two are never still, and
neither should you be.

**The arena:** a web as big as the pane, hung between two solid walls of old trunk, over a sagging floor of silk with black water
under it. Wrapped lights hang along the top.
- **The walls are bare wood**, floor to ceiling, and never sticky. Slide down them, kick off them, and cross above the Suitor.
- **Dull threads are dry.** Stand on the flat ones.
- **Beaded threads stick.** They hold you until you have jumped a few times to tear loose. A poke cuts one.
- **She feels you through the web.** Every landing and every struggle on it tells her where you are. Stand still, or keep to the walls, and she loses you.
  To stop you waiting there, the Suitor climbs them too.

**Phase 1, together.** He hunts and she weaves.
- *The Suitor* runs along the dry threads and pounces. The thread he is about to use trembles first.
- *The Weaver* sits at the hub and strings new beaded threads across the gaps, so the room slowly closes. When she has felt
  where you are, she raises both thorns, then stabs there.
- *Your opening:* make him pounce across a beaded thread, and he is stuck. Hit him, or wait: she drops everything and
  climbs down to cut him free, with her back to you. Each always comes for the other. That is how you beat them.

**Phase 2, one left.** Whoever you beat first changes the rest of the fight. The one who fell is wrapped up and hung at the hub.
- *She is left:* she stops weaving and tears her own web down to reach you. Fewer threads to stand on, and nothing sticky.
- *He is left:* he takes up one of her thorns and strings threads behind him as he runs, badly. More and more of the room sticks.

**The end:** the last one goes back to the hub and holds on to the other, and stops fighting. The golden thread is still tied
between them. Cut it, and both lights rise.

- **In the story:** two who won't let go of each other. He would rather give her a stolen soul than come with nothing.
- **What they give:** suggestion: the **dash**, the move that tears you free. So the fight must work without it.
- **To settle:** the names, and the dash. Hush's fight also ends with something untied, so these two endings must feel different.

## 5. Blue heron

![The heron standing over the frog, one pane tall](5-heron.png)

![The heron standing and stepping](sprites/heron.gif)

[Layered file](sprites/heron.ase) · Before and after: [standing](before-after/5-heron.png), [striking](before-after/6-heron-strike.png)

- **In nature:** herons stand still for a very long time, then stab. Old folklore says their breast glows to lure fish.
- **Look:** slate-blue feathers laid like shingles, a black brow and crest, long pale breast plumes with a light behind them, and
  moss on her legs from standing still so long.
- **The size:** it stays. Hunched beside the frog, she is about one pane tall. You never fight the whole bird, only the part within reach.

**Before the fight:** she is in the area long before you meet her. Two mossy trunks in the background turn out to be legs,
a shadow passes over, and somewhere a bill comes down once on a frog-sized spot you have just left.

**The arena:** open water with a few floating logs and lily pads, and her two legs standing in it like trees.

**Her tell is stillness.** Before every attack everything about her stops for a moment. What moves next says which attack it is: the neck,
a foot, a wing, or her shadow.

**What hurts her:** pokes to the brow, to the light behind her plumes, and to a planted foot. She is never poked to death from the
ground; each move below leaves one of the three within reach.

### Her moves

| Move | You see | It does | You answer | It leaves open |
|---|---|---|---|---|
| **[Stab](sprites/heron-stab.gif)** | The neck folds into an S | The bill comes down where you have stood too long | Move at the last moment. On a log, the bill sticks | The brow: run up the bill while she tugs. Each stab splits a log, so choose which one to spend |
| **[Stomp](sprites/heron-stomp.gif)** | One foot lifts out of the moss, claws spreading | A wave runs out both ways and tips the pads | Jump the wave, or hang on the other leg | The planted foot, and then the climb up it to the light |
| **[Wing gate](sprites/heron-sweep.gif)** | One wing lifts, the other stays shut | The wing comes down ahead of her and is dragged back across the water like a gate | Double jump over the tip, or get in under her breast before it lands | The light, for whoever went under |
| **[Gust](sprites/heron-gust.gif)** | Both wings lift and she rears, bill open | Wind pushes you across the pane, two beats at a time | Stay in the lee of a leg, or cling to it | Nothing. It moves you to where the next stab wants you |
| **[Shake](sprites/heron-shake.gif)** | Eyes shut, every feather on end | Throws off a frog who has climbed too long, in a cloud of powder down | Let go first and land on her back | The cloud hangs a while, and her stabs into it miss |
| **[Lure](sprites/heron-lure.gif)** | A small light drops from her plumes and drifts | It looks like a lost firefly. She stabs whoever goes for it | It has no blink of its own. Use it: stand just past it, on a log | The brow, without having had to wait for her |
| **[Tent](sprites/heron-canopy.gif)** | Both wings swing forward and meet | Night falls under them. Only her eye and the light show, and she stabs from the dark | Watch the eye: it shuts just before the stab. Or go toward the light | The light, close and at frog height |
| **[Take-off](sprites/heron-take-off.gif)** | She crouches with her wings up | She leaves the pane, and only her shadow stays | Get off the water: the first beat makes a wave | Her feet, as they come loose |
| **[Fly-by](sprites/heron-fly-by.gif)** | Her shadow slides in from one side | She crosses the whole pane with her claws hanging down | Duck into the water between logs, or jump and cling to a foot | The ride: climb from the foot to the light before she shakes |
| **[Falling feathers](sprites/heron-feathers.gif)** | She hangs in the air on short beats | Old feathers drop point first, in a row with one gap | Find the gap | They stay stuck in the logs, and you can stand on them |
| **[Dive](sprites/heron-dive.gif)** | Her shadow stops and shrinks to a point | Wings shut, bill first, straight down | Lead the shadow onto a log and leave it | The longest one: the bill is in to the eyes |

![The heron's bill stuck in a log, with the frog running up it](6-heron-strike.png)
![The frog jumping the wave from the heron's stomp](7-heron-stomp.png)
![The heron's wing coming down like a gate, with the frog going over it](8-heron-sweep.png)
![The heron's wings closed over the frog like a tent, with only her light showing](9-heron-canopy.png)
![The heron flying across the pane with her claws down, after the frog](10-heron-fly-by.png)

**True of real herons:** they stab from stillness; they stir the water with a foot to scare up prey; black herons close their wings
into a tent to hunt in its shade; green herons drop bait and wait over it; and herons have patches of down that crumbles to powder.

### The fight

New moves come one or two at a time, and she never starts a second attack before the first has ended.

- **Phase 1, she won't move her feet.** Stab, and then the lure. Both teach the same thing: her bill goes where you were.
- **Phase 2, she steps.** For the first time in years a foot comes up. Stomp and wing gate join in, the logs are breaking, and the legs
  are now the way up (the cling won from Hush). Climb too slowly and she shakes.
- **Between the two,** once: the tent. It is short and quiet, and the first time you see her light up close.
- **Phase 3, she flies.** Take-off, then fly-bys with feathers in between. The feathers rebuild the footholds that her stabs took away.
  Each pass ends in a dive or in a landing with a gust.
- **The last run:** a dive into the last log. Run the whole way up: bill, brow, neck, and down to the light.
- **The end:** she doesn't fall. She looks at her own feet, sees that the moss has come off them, and flies. Her light is left
  hanging where she stood.

- **In the story:** patience that turned into never moving again. She was waiting for the light to come back.
- **What she gives:** open.
- **To settle:** her light; whether eleven moves are too many for one fight (the gust and the shake are the first to go); and whether you can
  hide in water at all, which the fly-by needs.

## 6. The stoat

![The stoat standing up over the frog, and in the middle of her dance](11-stoat.png)

![The stoat looking round and running](sprites/stoat.gif)

[Layered file](sprites/stoat.ase)

Working name: **the Runner**. She is the heron turned round: the heron waited until she could not move, and this one cannot stop.

- **In nature:** stoats dance, leaping and twisting in front of a rabbit until it only stares. They go down any hole their head fits.
  In winter they turn white, all but the black tip of the tail, and hawks strike at the tip and miss the stoat.
- **Look:** long and low, chestnut over cream, with a black-tipped tail. Standing up she is about four frogs tall; running, she is
  hardly taller than one. At her throat hangs a small wicker cage with a light in it.
- **The light is how you follow her.** It draws a line behind her wherever she goes, so even at full speed you can see where she went.

**The arena:** one pane of grassy bank between two old willow trunks, solid to the top, with three burrows in the
ground and a low bough on each side. It is small on purpose: she crosses it in about half a second.

**You cannot outrun her. You make her stop.** Pokes at a running stoat glance off. Every move below ends in a moment when she stands
still, and that is when she can be hurt. The moments are short, so take one poke and go; only the last kind is long enough for a swipe.

### Her moves

| Move | You see | It does | You answer | It leaves open |
|---|---|---|---|---|
| **[Dash](sprites/stoat-dash.gif)** | She drops flat, ears back, haunches winding: about a third of a second | Across the whole pane at frog height | Jump over it | The skid at the far end, facing the wall |
| **[Wheel](sprites/stoat-wheel.gif)** | She tucks her nose under | Rolls, and comes back off each wall one bounce higher | Under the high one, over the low one. Three bounces, always three | She unrolls dizzy |
| **[Pounce](sprites/stoat-pounce.gif)** | Flat again, but looking up at you | A high arc that comes down where you were when she left | Move toward her, under the arc | Her nose is in the grass |
| **[Burrow](sprites/stoat-burrow.gif)** | She dives down a hole, and her tail stays up, waving | The tail is a decoy. She comes up out of another hole, teeth first | Watch for the hole that glows before she bursts out | Stand beside the right hole and poke as she looks out |
| **[Dance](sprites/stoat-dance.gif)** | Her tail bristles and she starts to leap and twist, coming closer | Face her for too long and the frog only stares, for a moment, and she bites | **Turn your back.** It is the only attack you beat by looking away | She stops, puzzled, standing right behind you |

![The stoat dashing along the ground with the frog jumping over her](12-stoat-dash.png)
![The stoat's tail waving in one burrow while she looks out of another behind the frog](13-stoat-burrows.png)

### The fight

- **Phase 1, one thing at a time.** Dash, pounce, wheel, with a look round after each. It teaches the rhythm: move, stop, poke.
- **Phase 2, she joins them up.** A dash goes straight down a hole, a wheel ends in a pounce, never more than three in a row. The dance comes
  in here. It is slow, and after the speed it is a trap for a player who has stopped thinking.
- **Phase 3, her winter.** She [shakes off her summer coat](sprites/stoat-winter.gif) and is [white](sprites/stoat-white.gif), the sky goes dark, and her wind-up
  is a fifth shorter. By now the light is what you read, not her. Her chains grow to five, and after each she has to
  [stop and pant](sprites/stoat-tired.gif) while the light in the cage flickers. That is the long opening.
- **The end:** the last blow doesn't knock her down. She stops, and waits for the light to go out. It doesn't. She looks at it for a while,
  unhooks it, sets it on the grass, and [goes to sleep around it](sprites/stoat-asleep.gif), with the brown coming back into her coat.

![The stoat, white, dashing through the dark with her light](14-stoat-winter.png)
![The stoat asleep around her light, with the frog beside her](15-stoat-asleep.png)

- **In the story:** she was the runner who carried new souls to the nearest lantern. Then that one was dark, so she ran on to the next, and the
  next. Someone once told her not to stop until it was safe, and she believes the light lives only as long as she runs.
- **What she gives:** suggestion: the **dash**. It is how she fights, and Tock and Hush both give the move they fight with. It is promised to
  the spider pair at the moment, and the silk in [the Tangle](../../maps/tangle/DESIGN.md) counts on that, so moving it changes that level.
- **To settle:** the dash; whether taking her light at the end, while she sleeps around it, is too cruel or exactly right; and every
  number here, since speed can only be judged by playing.

## Set aside

![The spider in her bell of air, swimming, and the frog walking in a small bell](aside-bell-spider.png)

**The diving bell spider,** a friendly NPC who kept the last breaths of the drowned and lent you a bell to walk the bottom in. The
spiders became the dual boss above. If the underwater places get built, you will need another way to walk there.

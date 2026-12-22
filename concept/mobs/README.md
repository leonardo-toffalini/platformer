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
![The heron's bill stuck in a log, with the frog climbing it](6-heron-strike.png)

![The heron moving](sprites/heron.gif)

[Layered file](sprites/heron.ase) · Before and after: [standing](before-after/5-heron.png), [striking](before-after/6-heron-strike.png)

- **In nature:** herons stand still for a very long time, then stab. Old folklore says their breast glows to lure fish.
- **Look:** slate-blue feathers laid like shingles, a black brow and crest, long pale breast plumes with a light behind them, and
  moss on her legs from standing still so long.
- **The size:** it stays. Hunched beside the frog, she is about one pane tall. You never fight the whole bird, only the part within reach.

**Before the fight:** she is in the area long before you meet her. Two mossy trunks in the background turn out to be legs,
a shadow passes over, and somewhere a bill comes down once on a frog-sized spot you have just left.

**The arena:** open water with a few logs and lily pads, and her two legs standing in it like trees. Her head is above the pane.

**Her tell is stillness.** Everything about her stops, the neck folds back into an S, and her shadow settles on one spot. Then she stabs.

- **Phase 1, the bill.** She stabs where you have stood too long. In water or on a pad the bill comes straight back
  out. In a log it sticks. Run up it and poke the brow; she shakes you off. Each stab splits the log it hit, so you
  choose which one to spend.
- **Phase 2, the legs.** With the logs breaking up, she takes a step for the first time in years. The step makes a wave that
  tips the pads. Cling to a leg and climb it (the move won from Hush) to the breast plumes, and poke the light behind
  them. She lifts the leg and shakes it before she scrapes you off.
- **Phase 3, the wings.** She opens them, and the wind pushes you across the pane between stabs. Stay in the lee of a leg. One last
  stab sticks in the last log. Run the whole way up: bill, brow, neck.
- **The end:** she doesn't fall. She looks at her own feet, pulls them out of the moss, and flies, for the first time since
  the dark came. Her light is left hanging where she stood.

- **In the story:** patience that turned into never moving again. She was waiting for the light to come back.
- **What she gives:** open.
- **To settle:** her light, and whether you should be able to see her whole at all before she flies.

## Set aside

![The spider in her bell of air, swimming, and the frog walking in a small bell](aside-bell-spider.png)

**The diving bell spider,** a friendly NPC who kept the last breaths of the drowned and lent you a bell to walk the bottom in. The
spiders became the dual boss above. If the underwater places get built, you will need another way to walk there.

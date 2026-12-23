# Mob and NPC concepts

Designs for creatures that are not in the game yet: the art and a description of each. The world they have to fit is in
[LORE.md](../../LORE.md). **These are starting points, not final designs**, and the bosses need the most work.

- **[regular-mobs.md](regular-mobs.md):** sixteen regular mobs, with art.
- **[wetland-creatures.md](wetland-creatures.md):** the real animals behind them, with photos.
- **This page:** the bosses and the first elite mobs.
- **[../bosses](../bosses/README.md):** how the bosses fight. Where it differs from the moves and fights on this page, it is the newer one.

The pictures are at the game's own scale, with the frog in each for size. `love tools/mobConceptGen` paints them all, and
`love tools/mobConceptGen heron` only those with that word in their name.

The creatures in them are sprites drawn with LibreSprite, in [sprites](sprites): a layered file, a sheet and a moving picture of each.
[tools/spriteGen](../../tools/spriteGen/README.md) tells how they are made. Building one again replaces edits made by hand.

**The rules for a design**
- It starts from a real animal: its shape, and at least one true habit that becomes how it fights or behaves.
- Whatever it wears or carries is grown, shed, found or carved from the swamp. No metal, glass or cut stone.
- It can do at least one thing that no real animal can, and that thing grows out of its habit or of what it carries. If only the picture is
  fantastical, it isn't done.
- Its tell can be seen before it can hurt you.

| | Creature | Role | Where | Status |
|---|---|---|---|---|
| 1 | [Giant bullfrog](#1-giant-bullfrog) | Guardian (boss) | The Cradlewood | Built: he is [Hush](../bosses/cradlewood.md#hush) |
| 2 | [Water scorpion](#2-water-scorpion) | Elite mob, several of them | Dense reeds | Starting point |
| 3 | [Dragonfly](#3-dragonfly) | Flying enemy, thief | Wet meadow | Starting point |
| 4 | [The spider pair](#4-the-spider-pair) | Guardians (dual boss) | Shrubs or wet meadow | Role decided, fight is a starting point |
| 5 | [Blue heron](#5-blue-heron) | Guardian (boss) | Sparse reeds | Role decided, fight is a starting point |
| 6 | [The stoat](#6-the-stoat) | Optional boss, the hardest fight in the game | Under the wet meadow | Parked: an easier duel is [built](../bosses/later.md#the-stoats-duel-as-built) and not placed |

## 1. Giant bullfrog

![The bullfrog afloat, sitting, and with his throat full of lights](1-bullfrog.png)

![The bullfrog moving](sprites/bullfrog.gif)

[Layered file](sprites/bullfrog.ase) · [Before and after](before-after/1-bullfrog.png)

- **In nature:** bullfrogs float with only their eyes above water, swell their throats to call, and eat other frogs.
- **Look:** a huge, warty, moss-backed frog with heavy lids and a lily pad and its flower for a crown. The souls he has
  swallowed are kept in his throat, which glows when he swells.
- **Behavior:** afloat he passes for a mossy island. You can stand on him, until he blinks.
- **Tell and weak spot:** he swells before each big tongue lash. The swollen throat is where he can be hurt. (As built he can be hurt anywhere, and there twice.)
- **What he gives:** the cling, as Hush. In the first idea it was the tongue swipe, which nobody gives now.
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
- **To settle:** the names, and the dash.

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

![The stoat bowing to the frog in her warren, with her tunnels all round the room](11-stoat.png)

![The stoat looking round and running](sprites/stoat.gif)

[Layered file](sprites/stoat.ase)

Working name: **the Runner**. **Optional, and the hardest fight in the game.** Nobody has to meet her, and nothing behind her is needed.
She is the heron turned round: the heron waited until she could not move, and this one cannot stop.

- **In nature:** stoats hunt in tunnels, turn round in a space no wider than themselves, and climb straight up. They dance in front of
  a rabbit until it only stares. In winter they turn white, all but the black tip of the tail, and hawks strike at the tip and miss the stoat.
- **Look:** long and low, chestnut over cream, with a black-tipped tail. Under three frogs tall standing up; running, about as high as one.
  At her throat hangs a small wicker cage with a light in it.
- **The feel:** the Mantis Lords of Hollow Knight for the rhythm, Malenia of Elden Ring for the respect. No waiting, no filler, no luck.

This page says who she is, what she does and how it should feel. How it is built, its effects and its sound are made elsewhere, so the sprites have
no dust, streaks or glow in them. Their timings are the rhythm she was drawn for, a place to start from.

**What makes it hard, and fair**
- **She never waits.** The end of one move is the start of the next. You don't get a turn, you take one.
- **One tell, one answer.** Every attack starts from its own silhouette, held just long enough to read, and has one right answer that always works.
  She is never random within a move: the same start always ends the same way.
- **She dodges.** Poke at her while she is free and she isn't there any more, and the answer comes at once. Poke into an opening and it always lands.
- **Greed is what kills you.** Every opening is worth one hit. A second is possible, and only right if you know what she does next.
- **She is as fragile as she is fast.** Few hits beat her, so a perfect fight is short. So is a bad one.
- **Nothing else is in the room.** No thorns, no helpers, no falling things. If you lose, you know to what.

### The arena: the warren

One room dug into the earth under the wet meadow, with a flat floor, two bare walls, and a shaft of daylight in the roof.
- **The walls belong to both of you.** She runs up them and kicks off, and so can you: the cling, the wall jump and the dash are all expected by now.
- **Her tunnels run round the whole room,** and the earth is cut open so that you see into them. Eight mouths: two low in the walls, two high,
  two in the roof, two in the floor.
- **Her light is the tell.** In the tunnels she is a light moving fast in the dark. It shows which mouth she is coming to, however fast she goes. You
  watch the walls of the room as much as the room.
- **Finding it:** a proposal: a burrow in the wet meadow like any other, off the path, with a glow going past at the bottom of it.
  Close beside the door there has to be somewhere to come back to, since you will.

### Her moves

| Move | You see | She does | You answer |
|---|---|---|---|
| **[Dash](sprites/stoat-dash.gif)** | Flat to the ground, haunches winding | Crosses the room at frog height | Jump over. Hit her in the skid |
| **[Off the walls](sprites/stoat-wall.gif)** | She runs up a wall and looks back at you over her shoulder | Kicks off across the room at your height, and up to three times, wall to wall | Go under, or dash through behind her. Hit her when she lands, not between |
| **[Claws](sprites/stoat-slash.gif)** | She rears up, close, one paw back | Paw, other paw, teeth, without a breath between | Back, back, then over the bite. Hit her as she lands behind you |
| **[Pounce](sprites/stoat-pounce.gif)** | Flat again, but looking up | A high arc onto where you were when she left | Go toward her, under it. Her nose is in the ground |
| **[Wheel](sprites/stoat-wheel.gif)** | Her nose goes under | Rolls along the floor, up the wall, over the roof and down the other side | Stay off whatever surface she is on. She unrolls dizzy |
| **[Dig](sprites/stoat-dig.gif) and [burst](sprites/stoat-burrow.gif)** | She is down a hole. Her tail stays up in it, waving | The tail is a decoy. She bursts from the mouth her light runs to | Follow the light, not the tail. Hit her as she comes out |
| **[Dodge](sprites/stoat-dodge.gif)** | You attacked too soon | Back over herself, or flat underneath, and straight into a dash or the claws | Don't throw the poke. Or throw it on purpose, knowing what comes |
| **[Dance](sprites/stoat-dance.gif)** | Tail bristling, she leaps and twists and comes closer | Whoever keeps facing her only stares, and is bitten | **Turn your back.** The one attack you beat by looking away |
| **[The flurry](sprites/stoat-flurry.gif)** | She leaps to the middle of the room and hangs there, rolled round her light. Everything stops | Three passes straight through where you are, turning like a drill, each sooner after the last, then a fourth from a tunnel | Away from the first, under the second, through the third. Then find the light. The longest opening she has |

![The stoat in two moments: running up the wall, and kicking off it over the frog](12-stoat-wall.png)
![The stoat's tail waving in one hole while she digs under the frog toward another](13-stoat-tunnels.png)

### The fight

- **[The bow](sprites/stoat-bow.gif).** She is running laps through the tunnels when you come in. She stops, stands up, looks at you, and lowers her head. You
  can still leave. Nothing happens until you strike or step into the light.
- **Phase 1, chestnut.** Dash, claws, pounce and walls from the first second, already joined in twos and threes. Wheel and tunnels soon after. The dance
  comes when you have started to trust your hands. The flurry comes once, near the end of the phase, as a warning.
- **The false end.** She falls on her side, and the light in the cage goes low. Then she gets up and
  [shakes off her summer coat](sprites/stoat-winter.gif). The earth falls in on the shaft and the daylight goes.
- **Phase 2, [white](sprites/stoat-white.gif).** Every move again, a fifth faster, in longer chains, by the light of her own cage:
  [dash](sprites/stoat-white-dash.gif), [walls](sprites/stoat-white-wall.gif), [claws](sprites/stoat-white-slash.gif),
  [pounce](sprites/stoat-white-pounce.gif), [wheel](sprites/stoat-white-wheel.gif), [dig](sprites/stoat-white-dig.gif),
  [burst](sprites/stoat-white-burrow.gif), [dodge](sprites/stoat-white-dodge.gif), [dance](sprites/stoat-white-dance.gif),
  [flurry](sprites/stoat-white-flurry.gif). What is new is how they join: a dash runs up the wall, a pounce goes down a hole, a wheel ends in claws.
  - **Her light feeds on yours.** Each time she hits you the cage flares, and she gets back a little of what you took. Being hit costs you twice.
  - **She tires.** After the flurry, and only then, she has to [stand and pant](sprites/stoat-tired.gif).
- **The end:** the last blow doesn't knock her down. She stops, and waits for the light to go out. It doesn't. She looks at it, looks at you, and bows,
  lower than before. Then she unhooks the cage, sets it down, and [goes to sleep around it](sprites/stoat-asleep.gif), with the brown coming back into her coat.

![The stoat, white, in two moments: hanging rolled up in the dark, and shooting across the room](14-stoat-flurry.png)
![The stoat asleep around her light, with the frog beside her](15-stoat-asleep.png)

- **In the story:** she was the runner who carried new souls to the nearest lantern. Then that one was dark, so she ran on to the next, and the
  next. Someone once told her not to stop until it was safe, and she believes the light lives only as long as she runs.
- **What she gives:** no move, since she is optional. The dash stays with the spider pair. Suggestion: she keeps her light. It is the one light in the game
  you win and don't take, and every other light you have swallowed looks different after it.
- **To settle:** whether that is reward enough for the hardest fight in the game; whether she heals; and every timing, since speed
  can only be judged by playing.

## Set aside

![The spider in her bell of air, swimming, and the frog walking in a small bell](aside-bell-spider.png)

**The diving bell spider,** a friendly NPC who kept the last breaths of the drowned and lent you a bell to walk the bottom in. The
spiders became the dual boss above. If the underwater places get built, you will need another way to walk there.

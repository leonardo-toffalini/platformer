# Regular mobs

Designs for the sixteen creatures in [wetland-creatures.md](wetland-creatures.md), where each has its photo and its true habits. The rules for a
design, and the bosses, are in [README.md](README.md).

**All of these are starting points, not final designs.** Nine are in the game, which may differ from what is written here (README.md, Enemies): the
bombardier beetle, mole cricket, water shrew, horsefly, mayfly, crested newt, leech, whirligig beetles and grass snake. None has been playtested. The hit counts are in pokes, set
beside today's mobs: a fly or bagling takes 1, a beetle or skater 2.

The pictures are drawn at the game's scale and shown twice as large, with the frog in each for size. `love tools/mobConceptGen small` paints them.

Each one is also an animated sprite, drawn with LibreSprite: its layered file can be opened and edited there. `python3 tools/spriteGen/build.py
leech` draws one again from its script, which replaces edits made by hand. The drawings from before are beside the new ones for
[land](before-after/concepts-land.png), [water](before-after/concepts-water.png) and
[air and friends](before-after/concepts-air-and-friends.png).

| Creature | Role | Where | Pokes |
|---|---|---|---|
| [Mole cricket](#mole-cricket) | Enemy | Shrubs, wet meadow | 2 |
| [Bombardier beetle](#bombardier-beetle) | Enemy, ranged | Shrubs | 2 |
| [Grass snake](#grass-snake) | Elite enemy, rare | Wet meadow, dense reeds | 4, then 1 |
| [Water shrew](#water-shrew) | Enemy, fast | Shrubs, dense reeds | 2 |
| [Sundew](#sundew) | Hazard | Shrubs, wet meadow | Can't be killed |
| [Whirligig beetle](#whirligig-beetle) | Enemy, in groups | Sparse reeds, the lake | 1 each |
| [Backswimmer](#backswimmer) | Enemy, ambush | Sparse reeds | 1 |
| [Water tiger](#water-tiger) | Enemy, underwater | Underwater plants | 3 |
| [Leech](#leech) | Nuisance | Dense reeds, sparse reeds | 1 |
| [Crayfish](#crayfish) | Enemy, armored | Sparse reeds | 3 |
| [Stickleback](#stickleback) | Enemy, guards one place | Sparse reeds | 2 |
| [Crested newt](#crested-newt) | Enemy, slow | Shrubs, wet meadow | 3 |
| [Horsefly](#horsefly) | Enemy, flying | Wet meadow | 2 |
| [Mayfly](#mayfly) | Harmless, a way up | Wet meadow, the lake | 1 bounce |
| [Caddisfly larva](#caddisfly-larva) | Friendly NPC | Everywhere, one per area | Can't be hurt |
| [Pond turtle](#pond-turtle) | Neutral, a moving platform | Sparse reeds, the lake | Can't be hurt |

**How they could be paired:** a shrew and flies; a bombardier beetle at the end of a corridor of sundews; whirligigs in front and
backswimmers under the gaps; a crayfish in a pane with a wall on one side only.

## On land and in the mud

### Mole cricket

![A ridge of earth, the cricket bursting out, and standing with its lamp lit](small/mole-cricket.png)

![The mole cricket moving](sprites/mole-cricket.gif) [Layered file](sprites/mole-cricket.ase)

- **Look:** velvet brown, with pale thorny digging hands and an acorn cap for a helmet. A bit of glowing fungus on the brim is its lamp.
- **Behavior:** it hunts from below. A ridge of earth follows your steps, stops under you, and it bursts out, hands first. Then it stands blinking in the light before it digs in again.
- **Tell:** the ridge stops and its lamp shines up through the soil. It can't dig through wood or roots, so those are safe to stand on.
- **Opening:** poke it while it stands dazzled, before it digs back in.
- **Note:** it sings from its burrow, so a pane with one in it can be heard before it is seen.

### Bombardier beetle

![The beetle walking, heating up with its back turned, and firing over its shoulder](small/bombardier-beetle.png)

![The bombardier beetle moving](sprites/bombardier-beetle.gif) [Layered file](sprites/bombardier-beetle.ase)

- **Look:** slate-blue wing covers, rust-red head and legs, and a dried seed pod fitted to its tail like a nozzle. Two lights glow through its belly when it heats up.
- **Behavior:** it keeps its distance, turns its back on you, and fires a boiling jet that thins out into steam.
- **Tell:** it turns round, its tail comes up and the two lights brighten. The jet is straight, so jump over it or get in front of its face.
- **Opening:** it is helpless from the front, and for a moment after each shot.
- **Note:** the jet hurts other mobs too. Two beetles facing apart cover a corridor from both ends.

### Grass snake

![The snake rearing over the frog, and lying on its back playing dead](small/grass-snake.png)

![The grass snake moving](sprites/grass-snake.gif) [Layered file](sprites/grass-snake.ase)

- **Look:** grey-green, big, with a collar of marsh marigolds where the real one has its yellow mark.
- **Behavior:** it rears up out of its coils and strikes in a long straight line, then pulls back. Beaten, it rolls over with its mouth open and its tongue hanging out.
- **Tell:** the neck draws back into an S before it strikes. Playing dead, one eye still follows you, and the marigolds stay open.
- **Opening:** poke the head right after a strike. Poke it once more on the ground and it gives up and slides away; walk past instead and it strikes from behind.
- **Note:** it is one of the few animals here that really eats frogs. It leaves rather than dies.

### Water shrew

![The shrew running, biting with its venomous teeth, and stopping to eat a fly](small/water-shrew.png)

![The water shrew moving](sprites/water-shrew.gif) [Layered file](sprites/water-shrew.ase)

- **Look:** dark fur with a pale belly, red-tipped teeth that drip green, and a snail shell strapped on with reed as a larder.
- **Behavior:** it never stops. It rushes in short zigzags, bites, and rushes off again. It must eat all the time, and a fly will do as well as you.
- **Tell:** its whiskers and nose point at what it is about to rush.
- **Opening:** lead it to a fly: it stops to eat, and then it can be hit. The shell covers its back, so a poke from above only bounces you off.
- **Note:** it hoards food it never gets round to eating, which is this world's trouble in small.

### Sundew

![An open sundew, one with the frog caught in it, and one folded shut](small/sundew.png)

![The sundew moving](sprites/sundew.gif) [Layered file](sprites/sundew.ase)

- **Look:** round leaves with red hairs, each ending in a bright drop. A few of the drops glow like fireflies.
- **Behavior:** it doesn't move until you touch it. Then it holds you, and the hairs fold in slowly. Shut all the way, it hurts and lets go.
- **Tell:** the drops shine. A leaf that has just eaten is folded up, and safe to stand on for a while.
- **Dealing with it:** jump a few times to tear loose. Or throw it something else: a fly that touches it shuts it for you.
- **Note:** it teaches sticking and tearing loose, gently, before the web of the spider pair asks for it.

## On and under the water

### Whirligig beetle

![A row of whirligigs on the water with the frog diving at them](small/whirligig-beetle.png)

![The whirligig beetle moving](sprites/whirligig-beetle.gif) [Layered file](sprites/whirligig-beetle.ase)

- **Look:** polished shells that mirror the sky, with an orange eye for the air and a green one for the water.
- **Behavior:** six or more circle one patch of water, faster the closer you are. One alone does little harm; the ring is hard to land in.
- **Tell:** they all speed up together. Scattered by a hit, they take a moment to find each other again.
- **Opening:** bounce from one to the next. The ring turns at a steady pace, so crossing it is a matter of rhythm.
- **Note:** still water with a turning ring of light in it can be seen from two panes away.

### Backswimmer

![The backswimmer hanging under the surface, striking upward, and sinking back](small/backswimmer.png)

![The backswimmer moving](sprites/backswimmer.gif) [Layered file](sprites/backswimmer.ase)

- **Look:** it lives upside down, in half a seed pod it uses as a hull, with two long fringed legs for oars.
- **Behavior:** it hangs just under the surface and follows your shadow. When you come low over the water it kicks and shoots up out of it, thorn first, then falls back.
- **Tell:** the oars swing forward before the kick, and the surface dips.
- **Opening:** in the air it can't steer. Poke it on its way down, or bounce off its hull: the hull is always underneath, so only from the side.
- **Note:** unlike the reed skater, which guards the surface, this one guards the air just above it.

### Water tiger

![Water tigers hanging from the surface with open jaws, and one with its jaws shut](small/water-tiger.png)

![The water tiger moving](sprites/water-tiger.gif) [Layered file](sprites/water-tiger.ase)

- **Look:** long and amber, clear enough that the last lights it ate still shine inside. Two hollow, curved jaws.
- **Behavior:** it hangs by its tail from the surface, jaws open, perfectly still, and swings at anything that passes below.
- **Tell:** the jaws open wider and the lights inside it dim just before the swing.
- **Opening:** after a miss the jaws lock shut for a moment. Beaten, it lets go of the lights.
- **Note:** **it needs a way for the frog to be under water**, which the game doesn't have yet. It is the young of a beetle, so a grown one could come later.

### Leech

![The leech looping, reaching, drinking the frog's light, and rolling off full and glowing](small/leech.png)

![The leech moving](sprites/leech.gif) [Layered file](sprites/leech.ase)

- **Look:** olive with two rows of rust-red dots and a sucker at each end. It glows as it fills.
- **Behavior:** it feels your landings, loops toward you, and latches on. While it drinks, your fireflies dim and you jump lower. Full, it drops off by itself and rolls away, glowing.
- **Tell:** it stands up on its tail sucker and sways, feeling for you, before it reaches.
- **Opening:** a dash or a few quick jumps shake it off. Poke a full one and the light comes back.
- **Note:** it only borrows: a light is never lost for good, because the last door needs all three.

### Crayfish

![The crayfish on guard, and flicking itself backward against a wall](small/crayfish.png)

![The crayfish moving](sprites/crayfish.gif) [Layered file](sprites/crayfish.ase)

- **Look:** plates like old bark with moss in the cracks, long rust-red feelers, and claws with thorns for teeth.
- **Behavior:** it walks at you behind its claws and snips. Hit, it flicks its tail and shoots backward, fast.
- **Tell:** the claws open wide before a snip. The tail curls under before the flick.
- **Opening:** its front turns pokes aside. Jump over it, or drive it back until it hits a wall and lands on its back.
- **Note:** where the wall is decides the fight, so the same mob plays differently in each pane.

### Stickleback

![The stickleback beside his nest of lights, and leaping in an arc over the water](small/stickleback.png)

![The stickleback moving](sprites/stickleback.gif) [Layered file](sprites/stickleback.ase)

- **Look:** blue-green with a red throat and three thorns standing on his back. His nest is a tunnel of weed with a few lights in it.
- **Behavior:** he only cares about the nest. Come near it and he leaps from the water in a long arc, always over the same stretch, and turns round to do it again.
- **Tell:** a red flash under the surface where he is about to come out.
- **Opening:** poke his belly as he passes over you. Never bounce off his back: the thorns are up.
- **Note:** he thinks they are his eggs. Leave the nest alone and he never attacks.

### Crested newt

![The newt walking, rearing up to show his belly, and the poison he leaves](small/crested-newt.png)

![The crested newt moving](sprites/crested-newt.gif) [Layered file](sprites/crested-newt.ase)

- **Look:** near black, with a ragged crest tipped like flames, a silver streak on the tail, and a belly as bright as a warning.
- **Behavior:** he struts, and can't be hurried. When you are close he rears up, sways, and leaves a patch of poison where you were standing. It fades in a few seconds.
- **Tell:** the belly: when you can see the orange, move.
- **Opening:** while he is reared up the belly is open to a poke. The crest stings, so don't bounce on him.
- **Note:** it is a courtship dance. There is nobody left to dance it for.

## In the air

### Horsefly

![The horsefly circling a still frog, and diving at a running one](small/horsefly.png)

![The horsefly moving](sprites/horsefly.gif) [Layered file](sprites/horsefly.ase)

- **Look:** heavy and grey, with a long thorn for a mouth and eyes banded green and rose.
- **Behavior:** it sees only what moves. Run or jump and it dives at you in a straight line; stand still and it circles, looking.
- **Tell:** its hum rises to a whine before a dive. The dive goes to where you were heading.
- **Opening:** stop, let it come close, and poke it. After a missed dive its thorn is stuck in the ground.
- **Note:** the opposite lesson to the heron, who strikes when you stand still. They should never share a pane.

### Mayfly

![A cloud of glowing mayflies with the frog bouncing up through them](small/mayfly.png)

![The mayfly moving](sprites/mayfly.gif) [Layered file](sprites/mayfly.ase)

- **Look:** pale and thin as paper, with three long tails, upright wings and a faint light of their own.
- **Behavior:** at dusk a swarm rises from the water. Each can be bounced on once, then it folds up and drifts down. For a few seconds they make a stairway.
- **Tell:** rings on the water show where the swarm is about to rise.
- **Dealing with it:** they don't fight. Miss the swarm and another rises a little later.
- **Note:** they live for a day and don't mind. They are the only creatures here that hold on to nothing.

## Friendly or neutral

### Caddisfly larva

![The larva peering out of its case of twigs, hiding inside it, and a second one](small/caddisfly-larva.png)

![The caddisfly larva moving](sprites/caddisfly-larva.gif) [Layered file](sprites/caddisfly-larva.ase)

- **Look:** a small, pale, big-eyed grub in a case of whatever the place offers: twigs here, sand or shells further down. There is a bell of seed husk on a reed over its door.
- **Behavior:** it is a pedlar who can't stop collecting. Come close slowly and it looks out; come fast and it pulls in, and the bell swings.
- **Tell:** the bell, which can be heard before you find it.
- **Dealing with it:** poke the case and it stays shut until you leave the pane.
- **Note:** what it wears hints at what lies ahead. What it trades, and for what, is open.

### Pond turtle

![The turtle ashore with the frog on its back, and diving as the frog jumps off](small/pond-turtle.png)

![The pond turtle moving](sprites/pond-turtle.gif) [Layered file](sprites/pond-turtle.ase)

- **Look:** old and dark, with yellow flecks on its face and a small garden of moss and mushrooms on its back.
- **Behavior:** it basks, walks to the water and swims a slow round. Land softly and it carries you. Land hard, or poke it, and it dives with you on it.
- **Tell:** it pulls in its head just before it dives.
- **Dealing with it:** wait, and it comes up again further on.
- **Note:** it is slow on purpose: it is somewhere to rest between hard panes.

## To settle

- Which of them make it in. Sixteen is more than the next two areas need.
- The water tiger waits for a way to be under water.
- What the caddisfly larva trades.
- Dimmed fireflies from the leech and stolen ones from the dragonfly are close to each other. One of the two may be enough.

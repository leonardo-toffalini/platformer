# Regular mobs

Designs for the sixteen creatures in [wetland-creatures.md](wetland-creatures.md), where each has its photo and its true habits, and for two from [the trees](#in-the-trees). The rules for a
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
| [Flying squirrel](#flying-squirrel) | Nuisance, and a way up | The Hollow, the Cradlewood | 2 |
| [Barn owl](#barn-owl) | Elite enemy, rare | The Cradlewood, wet meadow | 5 |
| [Caddisfly larva](#caddisfly-larva) | Friendly NPC | Everywhere, one per area | Can't be hurt |
| [Pond turtle](#pond-turtle) | Neutral, a moving platform | Sparse reeds, the lake | Can't be hurt |

**What each can do that no real animal can** is under its own heading, as its *power*, for the mobs that are in the game. All thirteen
have theirs in the game now (README.md, Enemies). Where the game differs from the first design, this page says what the game does. Every power

- comes from something the animal really does, or from what it already wears;
- can be read before it matters, from its colors or its pose;
- can be turned to the frog's use, or undone with one good poke;
- is about holding on to something, like everyone else in the swamp.

**How they could be paired:** a shrew and flies; a bombardier beetle at the end of a corridor of sundews; whirligigs in front and
backswimmers under the gaps; a crayfish in a pane with a wall on one side only.

## The mobs from the first two areas

In the game since before this page, so only their powers are here. They are the first mobs anybody meets: the flies and beetles of the
Hollow stay plain, and show their powers from the Cradlewood on.

### Bog fly

![The fly splitting into three, one of them with a light, and the false ones fading](sprites/fly-mirage.gif) [Layered file](sprites/fly-mirage.ase)

- **Power, a thousand eyes:** it sees everything many times over, and when it is frightened it makes you see that way too. There are three of it, turning round each other.
- **How to tell them apart:** one light between the three: only the real one glows. The others are grey.
- **Dealing with it:** a poke at a false one goes through it, and tires nobody but you. Catch the real one and the others are gone.
- **Where:** from the Cradlewood on. The Hollow's flies stay as they are, as they teach the poke.

### Swamp beetle

![The beetle's spots lighting up blow by blow, and the blows coming back out as a wave](sprites/beetle-blows.gif) [Layered file](sprites/beetle-blows.ase)

- **Power, it keeps every blow:** each poke its shield turns away lights one of its three spots. With all three lit, it gives them back in one wave of light.
- **Tell:** count the spots. With the third, it lifts its shield high before it lets go.
- **Dealing with it:** jump over it and hit its back, as now. Or light it on purpose: the wave goes straight ahead, through whatever else is standing there, and leaves the beetle dark and tired.
- **Where:** from the Cradlewood on. The Hollow's beetles stay plain, like its flies.
- **Note:** today hammering at the shield is only useless. This way it is a mistake, and later a trick.

### Reed skater

![The skater lifting the water into a wave and riding it](sprites/skater-wave.gif) [Layered file](sprites/skater-wave.ase)

- **Power, the water is a cloth:** it walks on the water's skin, so it knows how to pick it up. It gathers a fold, stitches it with reed, and rides it at you with its thorn out.
- **Tell:** the water draws up under it before it sets off, and the stitches show.
- **Dealing with it:** the fold is only stitched. Poke the stitches and it comes down, skater and all. Or let it pass under you: from its crest you can reach ledges that the still water is too low for.
- **Note:** it still never leaves its water, but its water is now higher.

### Bagling

![A pale moth coming out of the sleeping bag, and breaking up as the bagling wakes](sprites/bagling-dream.gif) [Layered file](sprites/bagling-dream.ase)

- **Power, the dream:** a bagworm's daughter never grows wings. Asleep in her bag she dreams of the moth she will never be, and the dream comes out and flies, slowly, toward any light. You have three.
- **Tell:** pale mist gathers under the bag before the dream has a shape. Two gold eyes on its wings show it in the dark.
- **Dealing with it:** a dream can't be hurt, only woken from: poke it, or let it touch you, and she wakes with a start and drops. So stand clear of what is under the bag. It never costs you a light.
- **In the story:** the gentlest of them, and the one whose fight is saddest to win.

## On land and in the mud

### Mole cricket

![A ridge of earth, the cricket bursting out, and standing with its lamp lit](small/mole-cricket.png)

![The mole cricket moving](sprites/mole-cricket.gif) [Layered file](sprites/mole-cricket.ase)

- **Look:** velvet brown, with pale thorny digging hands and an acorn cap for a helmet. A bit of glowing fungus on the brim is its lamp.
- **Behavior:** it hunts like a shark, with the earth for a sea. Its cap and lamp cut through the soil after your steps; near you it leaps out in an arc, hands first, and dives back in, mostly twice.
- **Tell:** the ridge stops and its lamp shines up through the soil. It can't dig through wood or roots, so those are safe to stand on.
- **Opening:** poke it in the air, or run under it. (It used to stand dazzled after it burst out; the picture still shows that.)
- **Note:** it sings from its burrow, so a pane with one in it can be heard before it is seen.

### Bombardier beetle

![The beetle walking, heating up with its back turned, and firing over its shoulder](small/bombardier-beetle.png)

![The bombardier beetle moving](sprites/bombardier-beetle.gif) [Layered file](sprites/bombardier-beetle.ase)

- **Look:** slate-blue wing covers, rust-red head and legs, and a dried seed pod fitted to its tail like a nozzle. Two lights glow through its belly when it heats up.
- **Behavior:** it keeps its distance, turns its back on you, and fires a boiling jet that thins out into steam.
- **Tell:** it turns round, its tail comes up and the two lights brighten while the cannon follows you, level or at a slant up or down. It holds still just before the shot: move then, or get in front of its face.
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
![The snake slipping out of her skin, which rears up and fights without her](sprites/snake-skin.gif) [Layered file](sprites/snake-skin.ase)


- **Power, the empty skin:** what plays dead is only her skin. She has slid out of it into the reeds, and it gets up and fights without her: pale, full of holes, and hollow behind the eyes.
- **When:** she fights as herself first, and slips out of her skin when she is down to 3 health, and again at 1.
- **How to tell them apart:** her marigolds are yellow and open. The skin's are dry and brown.
- **Beating it:** the skin strikes as she does, but one good hit after its strike and it falls to flakes. She can only be hurt herself, so look for the yellow flowers low in the reeds while it keeps you busy.
- **In the story:** she can leave everything behind but her flowers.

### Water shrew

![The shrew running, biting with its venomous teeth, and stopping to eat a fly](small/water-shrew.png)

![The water shrew moving](sprites/water-shrew.gif) [Layered file](sprites/water-shrew.ase)

- **Look:** dark fur with a pale belly, red-tipped teeth that drip green, and a snail shell strapped on with reed as a larder.
- **Behavior:** it never stops. It rushes past, bites, and rushes off again. Its shell is bigger inside than out: it is sucked in whole and whirls about in it, hopping. It must eat all the time, and a fly will do as well as you.
- **Tell:** its whiskers and nose point at what it is about to rush.
- **Opening:** it falls out of the shell dizzy. Or lead it to a fly: it stops to eat, and then it can be hit. The shell covers its back, so a poke from above only bounces you off.
- **Note:** it hoards food it never gets round to eating, which is this world's trouble in small.

### Sundew

![An open sundew, one with the frog caught in it, and one folded shut](small/sundew.png)

![The sundew moving](sprites/sundew.gif) [Layered file](sprites/sundew.ase)

- **Look:** round leaves with red hairs, each ending in a bright drop. A few of the drops glow like fireflies.
- **Behavior:** it doesn't move until you touch it. Then it holds you, and the hairs fold in slowly. Shut all the way, it hurts and lets go.
- **Tell:** the drops shine. A leaf that has just eaten is folded up, and safe to stand on for a while.
- **Dealing with it:** jump a few times to tear loose. Or throw it something else: a fly that touches it shuts it for you.
- **Note:** it teaches sticking and tearing loose, gently. The spider pair don't ask for it any more: nothing in their room sticks.

## On and under the water

### Whirligig beetle

![A row of whirligigs on the water with the frog diving at them](small/whirligig-beetle.png)

![The whirligig beetle moving](sprites/whirligig-beetle.gif) [Layered file](sprites/whirligig-beetle.ase)

- **Look:** polished shells that mirror the sky, with an orange eye for the air and a green one for the water.
- **Behavior:** six or more circle one patch of water, faster the closer you are. One alone does little harm; the ring is hard to land in.
- **Tell:** they all speed up together. Scattered by a hit, they take a moment to find each other again.
- **Opening:** bounce from one to the next. The ring turns at a steady pace, so crossing it is a matter of rhythm.
- **Note:** still water with a turning ring of light in it can be seen from two panes away.
![The ring speeding up until the water inside it opens on a night sky](sprites/whirligig-well.gif) [Layered file](sprites/whirligig-well.ase)


- **Power, the well of sky:** their shells don't mirror the sky above, but another one. At full speed the ring wears the water through, and that sky shows in the hole, stars and all.
- **What it does:** drop into the well and you come up out of the next ring, thrown high. Rings come in pairs that show the same stars; a ring alone in its pane opens no well.
- **How to open it:** they hurry when you are near, so hang about over them without landing. Hit one out of the ring and the well closes.
- **In the story:** a way up for a soul, a ring at a time. Nobody has shown them which way is up.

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
![The full leech taking the shape of the frog, hopping off, and giving the light back](sprites/leech-frog.gif) [Layered file](sprites/leech-frog.ase)


- **Power, your shape:** a light is a life, and the life it drank was a frog's. Full, it swells into a clumsy frog of its own, with suckers for eyes, and hops away.
- **What it takes:** your double jump goes with the light, and it uses it: it gets up onto ledges you now can't reach. The poke, the walls and the single jump are still yours, so there is always a way after it.
- **Beating it:** one poke, and the light and the jump come back. Left alone it forgets the shape after a while, and lets both go by itself.
- **In the story:** the first thing in the swamp that wants to be you. It has no idea what for.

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
![The newt calling his partner up out of the poison, and their crests joining in flame](sprites/newt-partner.gif) [Layered file](sprites/newt-partner.ase)


- **Power, the partner:** somebody does come to dance. Out of the poison, on the far side of you, she rises in green flame and dances his steps back at him.
- **What it does:** you are between them. They sway together, and at the end of the dance their crests catch and join in an arch of fire over your head. Stay low, and don't jump.
- **Tell:** they both shut their eyes just before the arch.
- **Beating them:** she can't be hurt, and she lasts as long as he looks at her. A poke in his belly breaks the dance, and she goes out.
- **In the story:** he is not guarding the meadow. He is keeping her here, one dance at a time.

## In the air

### Horsefly

![The horsefly circling a still frog, and diving at a running one](small/horsefly.png)

![The horsefly moving](sprites/horsefly.gif) [Layered file](sprites/horsefly.ase)

- **Look:** heavy and grey, with a long thorn for a mouth and eyes banded green and rose.
- **Behavior:** it sees only what moves. Run or jump and it dives at you in a straight line; stand still and it circles, looking.
- **Tell:** its hum rises to a whine before a dive. The dive goes to where you were heading.
- **Opening:** stop, let it come close, and poke it. After a missed dive its thorn is stuck in the ground.
- **Note:** the opposite lesson to the heron, who strikes when you stand still. They should never share a pane.
![The horsefly drinking movement until it turns in its belly, and letting it go](sprites/horsefly-thief.gif) [Layered file](sprites/horsefly-thief.ase)


- **Power, the thief of movement:** it doesn't drink blood but movement. Whatever it stings stops dead, and the going of it turns round and round in its belly.
- **What it does to things:** a swinging log, a leaf or a roller (things that move, not traps) hangs still in the air until the fly lets go. So lead its dive into one, and you have somewhere to stand.
- **What it does to you:** a sting takes your dash, and the fly is the faster for it.
- **Beating it:** full, it is heavy and flies low. Poke it and everything it took starts again at once, so mind what you are standing on.
- **In the story:** it sees only what moves because that is all it is hungry for.

### Mayfly

![A cloud of glowing mayflies with the frog bouncing up through them](small/mayfly.png)

![The mayfly moving](sprites/mayfly.gif) [Layered file](sprites/mayfly.ase)

- **Look:** pale and thin as paper, with three long tails, upright wings and a faint light of their own.
- **Behavior:** at dusk a swarm rises from the water. Each can be bounced on once, then it folds up and drifts down. For a few seconds they make a stairway.
- **Tell:** rings on the water show where the swarm is about to rise.
- **Dealing with it:** they don't fight. Miss the swarm and another rises a little later.
- **Note:** they live for a day and don't mind. They are the only creatures here that hold on to nothing.
![The mayfly with dawn, noon and dusk in its wings, spending its day, and going out among stars](sprites/mayfly-day.gif) [Layered file](sprites/mayfly-day.ase)


- **Power, its one day:** it carries its whole day in its wings, and you can see how much is left: dawn is rose, noon is pale blue, dusk is orange.
- **What it does:** land on one and it spends the rest of its day at once. The sun goes over in a moment, and for that moment everything but you is slow. Dawn gives the longest, dusk hardly any.
- **How to use it:** the swarm is a stair with a choice in it: the nearest one, or the youngest. Past a fast trap, only the young ones will do.
- **In the story:** the only creature that gives everything it has to somebody it doesn't know, and doesn't notice.

## In the trees

Not in the game, and drawn after the others: the real animals are not on the page of wetland creatures.

### Flying squirrel

![The flying squirrel gliding, throwing an acorn, asleep in its tail, and the acorn growing into a small oak](sprites/flying-squirrel.gif) [Layered file](sprites/flying-squirrel.ase)

- **In nature:** it can't fly, only glide, on the skin between its hands and feet, and steers with its tail. It nests in hollow trees, buries more acorns than it finds again, and the ones it forgets become oaks.
- **Look:** russet with a dark stripe and a cream belly, a ringed tail as long as itself, and the cup of an acorn for a cap.
- **Behavior:** it glides from wall to wall high over you, always down and never up, then climbs again. Where it lands it sits up and throws an acorn at you.
- **Tell:** it lifts the acorn over its head in one hand before it throws.
- **Power, what it forgets grows:** an acorn that misses you is forgotten at once, and an oak shoots up where it fell, high enough to stand on. It withers after a while.
- **Dealing with it:** stand where you would like a step, and move at the last moment. Two pokes and it lets go of everything it carries, and runs.
- **In the story:** it holds on to so much that it no longer knows what it has. The best of it is what it lost.

### Barn owl

![The barn owl flying, listening with its head on one side, and striking feet first](sprites/barn-owl.gif) [Layered file](sprites/barn-owl.ase)

- **In nature:** *Tyto alba*. Its white heart of a face is a dish that gathers sound. It hunts in the dark by ear alone, and its feathers make no noise at all. It nests in hollow trees.
- **Look:** gold and ash above, white below, black eyes in a white heart, long white legs.
- **Behavior:** it sits still and doesn't look for you, it listens. A landing, a poke or a run makes a ring that you can see, and it comes down feet first on the spot where the ring began, not on you.
- **Tell:** its head goes over to one side and its eyes shut. Then all sound in the pane goes out, and that is when it is on its way.
- **Power, it takes the sound:** whatever it catches is silent from then on, and what it has caught it can let go again: your own footsteps, from somewhere you aren't.
- **Dealing with it:** be quiet, or be loud in the right place: poke a bell or a seed clock and be elsewhere. After it has struck the floor its claws are stuck for a moment.
- **In the story:** it is listening for one voice, and has to have everything else quiet for that.
- **To settle:** Vesper in the Cradlewood is an owl too, one who burns what she looks at. This one doesn't look. They shouldn't meet in one level, or she becomes the grown-up of the two.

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

- Powers that need the level to answer: rings of whirligigs in pairs (W12 has two; W8's has no partner, so no well opens there), logs and
  leaves a horsefly can stop, ledges over a skater's water.
- The leech and the horsefly both take a move from you, the double jump and the dash. Never both in one pane.
- Which of them make it in. Eighteen is more than the next two areas need.
- The water tiger waits for a way to be under water.
- What the caddisfly larva trades.
- Dimmed fireflies from the leech and stolen ones from the dragonfly are close to each other. One of the two may be enough.

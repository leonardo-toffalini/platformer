This is an ongoing review list, bugs, improvements, reworks and so on.

Each point is tagged `[E# P#]`:
- **E** effort, 1 = an hour or so, 5 = a large rework spanning many files
- **P** priority, 5 = do first, 1 = nice to have / later

What is finished is under [Done](#done), at the end.

## Enemies

- [E3 P2] Redesign the drop down enemy: when it hits the ground trying to smash
  you, it breaks out of its cradle and becomes a walker or a flyer, depending
  on what the real world insect would do. Keep the hanging, enclosed state as it
  is; drop the face that pops out.
  In the game now (`libs/bagling.lua`): it still sits dazed with its head out and
  climbs back up. New is only the moth it dreams of. To do: all of the above.

## Combat

- [E3 P5] The current attack feels too monotone, we need a 3 part combo, still
  the basic attack. We can keep the idea of the slash attack being a special
  attack the player unlocks later, but the basic attack needs more variation.

- [E5 P3] Boss fights. The rules and every fight are in `concept/bosses`. Built, and
  played by bots in `just test`: the guardians of the Hollow, the Cradlewood, the
  Tangle, the Flagmead and the sparse reeds, and twelve optional bosses.
  To do:
  - Playtest them.
  - The long windups and fast hits of the Hollow's three bosses, for the others too.
  - Not built: the guardian of the Rushes, and the optional bosses of the Flagmead
    (four of five) and the Rushes (all five).

- [E2 P3] We need to design the special meter. It should be fluid, not bar by
  bar, the player should not feel like the meter is at 2/5 but feel like the
  meter is roughly 40% filled without it actually showing at 40%, only roughly.
  The meter must not fill bar by bar, but when the player aquires the necessary
  resources it does not jump from 40% to 60% but instead it looks like it is
  slowly pumping in more resources fluidly.
  Parked for now: the frog gets the special later in the game. First dial in
  the core mechanics and feel of the first two levels (the Hollow and the
  Cradlewood). Still open when picked up: what fills it, what spending it does,
  and where it sits on the HUD.

## Obstacles

- [E3 P3] Moving obstacles.
  In the game now (`libs/obstacle.lua`, all of them in `just platformtest`): swinging
  and drifting logs, sinking boles, folding leaves, rollers, a ram, night flowers on
  two beats, a cap that throws you up and a wheel of logs. They are in the first five
  levels; the letters in each `layout.lua` say where. To do: playtest.

- [E3 P3] There should be more collideable obstacles, so not obstacles that are
  like thorns that damage you, but some obstacles like a felled log on the road
  or something like this that adds variety so that the map is not only made up by
  the wall tiles and the floating leaf tiles.
  In the game now: felled logs, a big trunk and stumps, but few: Hollow A, T, V9, W12,
  W15; Cradlewood 2D; Tangle A, N1, W8; Rushes L1, L2, T11; none in the Flagmead.
  To do: playtest, then more of them.

- Hazards besides emberthorn, in the game now (`libs/blade.lua`, `just thorntest`):
  splinters and cutgrass, a lashing cane, a swinging bough, stakes, falling chestnuts
  and teasels to bounce on, in the first five levels. To do: playtest.

- [E4 P3] Obstacles that can be disabled by doing something elsewhere, like a
  lever switch or something is hanging over the obstacle and you have to
  destroy something that is holding up that other something but you have to
  destroy it a pane up, this way you switch up the flow of the progression that
  you dont just have to sprint in one direction, but some time you have to go
  back do something and only then you can progress.
  In the game now: lights to set free in far corners, which open the guardian's door
  (Hollow, Cradlewood, Tangle, Flagmead, Rushes). To do: the smaller kind described
  here, an obstacle that is cleared from another pane.

## Level design

- [E5 P5] I dont like how the player is stuck with the basic movement for so
  long, the rewards should be a bit different than unlocking movenet, that feels
  like you are gatekeeping the fun movement part of the game behind bosses.

- [E5 P5] The world design should be 'tutorialized', meaning that there should
  be a hidden tutorial that shows you incrementally each feature of the game and
  how they are intended to interact.

- [E5 P5] I want a stipped down version of the level editor where i can create
  levels from scratch with the basic building blocks without art: place solid
  walls, platforms, hazards, enemies. In this stage of the level design art is
  not really needed, this is just the level mechanics

- [E4 P4] Group panes into sections between lanterns. Each section teaches one
  movement skill and gets harder as it goes, so reaching the next lantern feels
  earned. Jumps should be harder: the current platforms are way too wide, you
  cannot miss a jump.
  Parked for now. When picked up: start with a section plan for the Hollow
  (which lantern ends each section, which skill each teaches, how it gets
  harder), then rework one section and playtest before the next. The new thorn
  kinds (wall, ceiling, taller) are there to use.
  Since then: off the swept way the Hollow's landings are two cells wide
  (`maps/hollow/DESIGN.md`). The section plan is still to do.

## World and camera

- [E3 P3] The pane connections need more work: the seamless camera is in, but
  how neighbouring panes connect and the transition between them still need
  polish. The transition between levels, for example going into the
  Cradlewood, also needs a better transition.
  In the game now: two kinds of place fade into each other where their panes meet.
  Between levels the screen still only goes dark, and only the Hollow leads on to
  the next one. To do: a real transition, and the ways on from the other levels.

- [E5 P2] Later: redesign the map to feel less
  crammed in like the current one is. The world should feel more immersive.

- [E3 P2] The maps should have non important objects that the player can
  interact with, like a couple of tiny little fungus gnats that are just
  circling around some torch. They are not enemies, just environmental objects,
  but when the player attacks them they die. Or there could be some weeds like
  reedmace that do not have a collision box, but have a hitbox so that when the
  player attacks them they are cut down.
  The ideas i listed are not exhaustive, but they should be a starting point on
  what would make the world more immersive.
  In the game now, in the Hollow (`libs/toy.lua`): reeds the tongue cuts, seed clocks,
  puffballs, swept leaves, shy ferns, bells and chimes. Plants bend and hanging
  lanterns swing in every level. To do: the gnats around a torch, and as much to play
  with in the other levels.

## Text

- [E1 P2] Each sign should have a more cohesive text on it. Currently there are
  texts that are two different short sentences put back to back, in these cases
  i think it would be better if it was one coherent single sentence.
  The Tangle's and the Rushes' signs are single sentences now. To do: most of those in
  the Hollow, the Cradlewood and the Flagmead. The Hollow's are also in `LORE.md`.

## Mobs

- [EX PY] the mole crickets need to be a bit more dangerous, currently they are
  just underground where they are not dangerous then they burrow out really
  slowly and are two taps. The mole cricket needs a rework to have more
  personality and have at least a bit more dangerous, maybe it does not hop out
  and stay on the ground but it only lunges out of the ground and dives back in,
  like a shark.
  In the game now: its cap and lamp follow you like a fin, it leaps at where you
  are heading and dives back in, mostly twice, and can only be hit in the air (3
  health). Roots are still safe. To do: playtest (`just tangle R3`).

- [EX PY] The water shrew is really easy to beat and has no personality and is
  one dimensional. Currently the only thing it does is it sees you and it dives
  towards you. Even the beetle from level 1 is more complex as it dashes towards
  you with its shield up. I dont know yet how to make the water shrew better
  but we could possible give it some fantastical powers, maybe something
  pertraining to the snail shell it carries on its back.
  In the game now: it is sucked into the shell, which whirls and hops after you
  until it falls out dizzy. Hit while it runs, it hides in there at once. 3 health.
  To do: playtest (`just tangle W2`).

- [EX PY] The bombardier beetles attack is really great, i really like how its
  attack is not realistic but fantastical while still keeping in line with the
  'bombardier' aspect. The only thing i would change is to have it aim it's
  cannon, because right now it can only shoot horizontally so jumping over it or
  pogoing on it is an easy way to beat it, i want it to at least be able to
  shoot diagonally up and down in both directions. I dont think shooting up
  should be done because a beatle cannot look straight up for its but to be
  pointing in the sky. But it could somehow be smart enough to move over if the
  player is directly above it so it would be able to aim at it diagonally up.
  In the game now: the cannon follows you, level or two slants up or down, and
  stops just before the shot. It scurries out from under you. To do: playtest
  (`just tangle E7`).

## Done

- Bosses have health, never shown, instead of "do this three times"
  (`libs/boss.lua`).
- A new hit effect in place of the particles (`libs/impact.lua`, designed in
  `concept/vfx/hit`): the creature flashes white, a cut of light goes through it, and
  drops of its light burst out and are drunk. The last blow to an elite or a boss is
  bigger. The small white star is left for what can't be hurt.
  Worth keeping for later effects: the body reacts first, the effect is the creature's
  own material and follows the blow, and it is gone fast. Not ring, slash and lines all
  at once. Liked: Hollow Knight, Silksong, Blasphemous, Ori, Nine Sols.
- Layers in parallax, behind and in front (`DEPTHS` in `libs/terrain.lua`,
  `libs/veil.lua`), richest in the Hollow.

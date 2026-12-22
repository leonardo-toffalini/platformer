This is an ongoing review list, bugs, imrpovements, reworks and so on.

Each point is tagged `[E# P#]`:
- **E** effort, 1 = an hour or so, 5 = a large rework spanning many files
- **P** priority, 5 = do first, 1 = nice to have / later

## Enemies

- [E3 P2] Redesign the drop down enemy: when it hits the ground trying to smash
  you, it breaks out of its cradle and becomes a walker or a flyer, depending
  on what the real world insect would do. Keep the hanging, enclosed state as it
  is; drop the face that pops out.

## Combat

- [E3 P4] The bosses (for example Tock, which is the only one currently) should
  have health instead of do this 3 times plus do that 3 times again, because in
  this scenario there is no reason for the player to attack the boss while they
  are waiting for the special thing to happen to do it 3 more times. The bosses
  should have health but dont show the healthbar, that takes away from the
  immersion. (Mob health is in: `hp` per enemy, `Player:attackDamage`.)

- [E5 P3] The boss fight(s) need to be designed and well worked out. The
  current fight with Tock is way too single dimensional: it needs a lot more
  work to make it compelling and challenging. Do this before the boss health
  point above, which becomes part of it.
  Designed: all sixteen, in `concept/bosses`. Tock and Hush are built, health included,
  and `just test` plays whole fights with them. To do: playtest them, build the others.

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

- [E3 P4] Remove the current effect of hitting a mob, the little particles that
  fly off from killing a mob look out of place, instead design a new hit marker.
  Progress (unfinished):
  - In the game now: the particle burst on mob hits is gone. A procedural pixel
    star marks the hit (`Atmosphere:hitMark`): small and white when it wounds,
    bigger and warm with diagonal points when it kills. Better, but not it.
  - Rejected concepts: a symmetric ring, flying shards, and combinations that
    layer slash + ring + speed lines + ichor all at once (too much going on).
  - Liked references: Hollow Knight, Silksong, Blasphemous, Ori and the Will of
    the Wisps, Nine Sols. What they share: the body reacts first (white flash,
    jolt); effects follow the attack direction; the effect is made of the
    creature's own material; front-loaded and gone fast; hand-drawn impact
    frames rather than generic particles; a kill escalates through the body,
    not a bigger effect.
  - Current direction, sketched but not reviewed: white flash on the mob for
    ~3 frames, a small jolt back, a thin tapered streak through the contact
    point tilted slightly off the tongue (~100 ms), and 3 drops of ichor in the
    mob's own glow colour thrown with the blow. A kill adds a 50 ms hitstop, a
    longer streak, 6 drops, and the beetle's existing flip and tumble.
  - Next: review the sketch, then draw the streak as real art frames.

## Obstacles

- [E3 P3] Moving obstacles.
  In the game now (`libs/obstacle.lua`, `just platformtest`): a swinging log, a log
  drifting on water, a bole that sinks across the way, and a leaf that folds under
  you. Hollow H, K, L, O, T, U; Cradlewood 2L, 3E, 3K, 3N.
  Harder ones: rollers (Hollow J; 2G, 4A), a ram (Hollow R; 2O), night flowers on
  two beats (Hollow J, R; 3A, 3L), a cap that throws you up (Hollow U; 2I) and a
  wheel of logs (Hollow P; 2M, 4G). To do: playtest.

- [E3 P3] There should be more collideable obstacles, so not obstacles that are
  like thorns that damage you, but some obstacles like a felled log on the road
  or something like this that adds variety so that the map is not only made up by
  the wall tiles and the floating leaf tiles.
  In the game now: felled logs, a big trunk and stumps. Hollow A, T; Cradlewood 2D.
  To do: playtest, then more of them.

- Hazards besides emberthorn, in the game now (`libs/blade.lua`, `just thorntest`):
  splinters and cutgrass, a lashing cane (Hollow J, T; 2P, 4C), a swinging bough
  (Hollow I; 3E), stakes (Hollow E; 3D, 4D), falling chestnuts (Hollow K, U; 2K,
  3K, 4L) and teasels to bounce on (4D, 4R). To do: playtest.

- [E4 P3] Obstacles that can be disabled by doing something elsewhere, like a
  lever switch or something is hanging over the obstacle and you have to
  destroy something that is holding up that other something but you have to
  destroy it a pane up, this way you switch up the flow of the progression that
  you dont just have to sprint in one direction, but some time you have to go
  back do something and only then you can progress.

## Level design

- [E4 P4] Group panes into sections between lanterns. Each section teaches one
  movement skill and gets harder as it goes, so reaching the next lantern feels
  earned. Jumps should be harder: the current platforms are way too wide, you
  cannot miss a jump.
  Parked for now. When picked up: start with a section plan for the Hollow
  (which lantern ends each section, which skill each teaches, how it gets
  harder), then rework one section and playtest before the next. The new thorn
  kinds (wall, ceiling, taller) are there to use.

## World and camera

- [E3 P3] The pane connections need more work: the seamless camera is in, but
  how neighbouring panes connect and the transition between them still need
  polish. The transition between levels, for example going into the
  Cradlewood, also needs a better transition.

- [E5 P2] Later: redesign the map to feel less
  crammed in like the current one is. The world should feel more immersive.

- [E3 P3] Multiple layers of the map in parallax, for example foliage could be a
  front layer.

- [E3 P2] The maps should have non important objects that the player can
  interact with, like a couple of tiny little fungus gnats that are just
  circling around some torch. They are not enemies, just environmental objects,
  but when the player attacks them they die. Or there could be some weeds like
  reedmace that do not have a collision box, but have a hitbox so that when the
  player attacks them they are cut down.
  The ideas i listed are not exhaustive, but they should be a starting point on
  what would make the world more immersive.


## Text

- [E1 P2] Each sign should have a more cohesive text on it. Currently there are
  texts that are two different short sentences put back to back, in these cases
  i think it would be better if it was one coherent single sentence.

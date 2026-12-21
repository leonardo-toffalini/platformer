This is an ongoing review list, bugs, imrpovements, reworks and so on.

Each point is tagged `[E# P#]`:
- **E** effort, 1 = an hour or so, 5 = a large rework spanning many files
- **P** priority, 5 = do first, 1 = nice to have / later

## Enemies

- [E1 P2] The reed strider enemies should also have their reflections in the
  water be wavy like every other reflection.

- [E3 P3] The reed strider enemies currently dont do much, they have a weapon
  but dont use it. In their current state they are just moving obstacles not
  enemies. They should have some interaction with the player if they are living
  beings in the world. Keep their current shape. Their behaviour is still open:
  no concrete design yet.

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

- [E2 P3] We need to design the special meter. It should be fluid, not bar by
  bar, the player should not feel like the meter is at 2/5 but feel like the
  meter is roughly 40% filled without it actually showing at 40%, only roughly.
  The meter must not fill bar by bar, but when the player aquires the necessary
  resources it does not jump from 40% to 60% but instead it looks like it is
  slowly pumping in more resources fluidly.

- [E3 P4] Remove the current effect of hitting a mob, the little particles that
  fly off from killing a mob look out of place, instead design a new hit marker.

## Obstacles

- [E2 P4] Thorn variety: make vertical thorns and thorns that can be placed on
  the ceiling, and there can be variation in the height and width of the thorns
  too. (Currently there are only enemies and static horizontal thorns on the
  floor.)

- [E3 P3] Moving obstacles.

- [E3 P3] There should be more collideable obstacles, so not obstacles that are
  like thorns that damage you, but some obstacles like a felled log on the road
  or something like this that adds variety so that the map is not only made up by
  the wall tiles and the floating leaf tiles.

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

- [E2 P3] The hanging lanterns should have a slight swing to them to add life
  to the environment and somehow show that there may some slight breeze inside or
  something like this to make it feel alive.

## Text

- [E1 P2] Each sign should have a more cohesive text on it. Currently there are
  texts that are two different short sentences put back to back, in these cases
  i think it would be better if it was one coherent single sentence.

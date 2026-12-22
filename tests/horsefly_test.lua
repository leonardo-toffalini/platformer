-- The horsefly dives at what moves, where it was heading; a frog that stands still can wait for it
local kit = require("tests.mobkit")
local Horsefly = require("libs.horsefly")

local h, f = Horsefly(400, 250), kit.frog(520)
kit.run(h, 4, f)
assert(h.mode == "circle", "a frog that stands still should not be dived at")
assert(math.abs(h:middle() - 520) < 90 and h.y + h.h > 310, "but looked for, close by")
assert(not kit.hurts(h, f), "it should not touch a frog that stands still")

h, f = Horsefly(400, 250), kit.frog(520)
f.vx = 260
assert(kit.run(h, 1, f, "whine"), "a frog that runs should be seen")
assert(kit.run(h, 0.6, f, "dive") and h.dir == 1, "and dived at")
assert(kit.run(h, 1, kit.frog(100), "stuck") and h:middle() > 520, "the dive should go to where it was heading, and stick in the ground")
assert(not kit.hurts(h, kit.frog(h:middle())), "stuck, it is harmless")
assert(h:hit(kit.frog(560)) == true and h.mode == "circle", "a poke should shake it loose")
assert(h:hit(kit.frog(560)) == true and h.state == "tumble", "a second should beat it")
for i = 1, 1200 do
  if h.state == "tumble" then h:respawn() end
  f.vx = i % 90 < 45 and 200 or -200
  h:update({ kit.FLOOR }, 1 / 60, f)
  assert(h.x >= 17 and h.x + h.w <= 943 and h.y >= 17 and h.y + h.h <= 400, "it should stay in its pane and out of the ground")
end

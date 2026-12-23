-- The mole cricket swims after steps like a shark, warns, leaps at the frog in an arc and dives back in, mostly twice
local kit = require("tests.mobkit")
local Cricket = require("libs.cricket")

local c, f = Cricket(400, 400), kit.frog(600)
assert(not c:hit(f) and not kit.hurts(c, kit.frog(400)), "under the ground it can neither hurt nor be hurt")
assert(kit.run(c, 3, f, "lamp") and math.abs(c:gap(f)) > 70 and math.abs(c:gap(f)) < 200, "it should come nearer, and warn from a little way off")
assert(not kit.hurts(c, f), "the warning should not hurt")
assert(kit.run(c, 1, f, "leap") and c.dir * c:gap(f) > 0, "it should leap at the frog")
local hurt, top = false, 400
while c.mode == "leap" do
  c:update({ kit.FLOOR }, 1 / 60, f)
  hurt, top = hurt or kit.hurts(c, f), math.min(top, c.y)
end
assert(hurt and top < 320, "it should come down on a frog that stands still, out of the air")
assert(c.mode == "ridge" and c:feet() == 400 and not c:hit(f), "and dive back in, out of reach")
assert(kit.run(c, 1.7, f, "leap"), "it should soon leap again")
kit.run(c, 0.2, f)
assert(c:hit(f) == true and c.mode == "leap" and c.hp == 2, "in the air it is open to the tongue, which doesn't stop it")

-- a frog that runs is led; one that runs under it as it comes is missed
c, f = Cricket(400, 400), kit.frog(540)
c:go("lamp") f.vx = 200
assert(kit.run(c, 1, f, "leap") and c.far > 180, "it should leap to where the frog is heading")
f = kit.frog(420)
while c.mode == "leap" do c:update({ kit.FLOOR }, 1 / 60, f) assert(c.since < 0.15 or not kit.hurts(c, f), "it should go over a frog that ran under it") end

c = Cricket(400, 400)
local wall = { x = 500, y = 368, w = 60, h = 32 } -- a root in its ground
for i = 1, 600 do
  c:update({ kit.FLOOR, wall }, 1 / 60, kit.frog(520 + i % 20, 368))
  assert(c.mode == "ridge" and c.x + c.w <= 500, "a frog on a root is safe")
end

-- in a short stretch of ground it still leaps, and stays in it
c, f = Cricket(400, 400), kit.frog(332)
local patch, leapt = { { x = 320, y = 400, w = 160, h = 40 } }, false
for _ = 1, 600 do
  c:update(patch, 1 / 60, f)
  leapt = leapt or c.mode == "leap"
  assert(c.x >= 319 and c.x + c.w <= 481)
end
assert(leapt, "it should leap in a short stretch of ground too")
for _ = 1, 3 do c:go("leap") c.floor, c.fromX, c.far, c.high, c.since = 400, 400, 0, 92, 0.3 c:fly() c.appear = 0 c:hit(f) end
assert(c.state == "tumble", "three pokes should beat it")
kit.run(c, 6.1, kit.frog(900))
assert(c.state == "crawl" and c.hp == 3 and c.w == 70, "it should come back")

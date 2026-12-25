-- The caterpillar inches back and forth around its spot, slowly and whatever the frog does; it hurts to touch and one poke beats it
local kit = require("tests.mobkit")
local Caterpillar = require("libs.caterpillar")

local function watch(c, seconds, solids, frog)
  local lo, hi, turns, dir = 1e9, -1e9, 0, c.dir
  for _ = 1, seconds * 60 do
    local tail, front = c.dir > 0 and c.x or c.x + c.w, c.dir > 0 and c.x + c.w or c.x
    kit.run(c, 1 / 60, frog, nil, solids)
    lo, hi = math.min(lo, c.x), math.max(hi, c.x + c.w)
    if c.dir ~= dir then turns, dir = turns + 1, c.dir
    else
      local t, f = c.dir > 0 and c.x or c.x + c.w, c.dir > 0 and c.x + c.w or c.x
      assert((t - tail) * c.dir >= -0.01 and (f - front) * c.dir >= -0.01, "it should never slide back")
      assert(math.abs(t - tail) < 0.01 or math.abs(f - front) < 0.01, "its tail or its front should hold on")
    end
    assert(math.abs(c:feet() - 400) < 0.01, "it should stay on the ground")
  end
  return lo, hi, turns
end

local c = Caterpillar(400, 400)
local lo, hi, turns = watch(c, 40, nil, kit.frog(480))
assert(lo == 400 - 42 - 24 and hi == 400 + 42 + 24, "three steps to each side: " .. lo .. " to " .. hi)
assert(turns >= 4, "and back again")

-- slowly: a step of 14 pixels takes 1.28 seconds
c = Caterpillar(400, 400)
kit.run(c, 1.3, kit.frog(800))
assert(c.mid == 414, "one step")

-- it turns at walls and edges, and lies still where there is no room
lo, hi = watch(Caterpillar(400, 400), 20, { kit.FLOOR, { x = 440, y = 300, w = 40, h = 100 } })
assert(hi <= 440, "it should turn at a wall")
lo, hi = watch(Caterpillar(400, 400), 20, { { x = 370, y = 400, w = 96, h = 40 } })
assert(lo >= 370 and hi <= 466, "and at an edge")
lo, hi = watch(Caterpillar(400, 400), 5, { { x = 376, y = 400, w = 48, h = 40 } })
assert(lo == 376 and hi == 424, "without room it should lie still")

-- it hurts to touch, in every picture of its step, but not from above it
c = Caterpillar(400, 400)
for _ = 1, 80 do
  kit.run(c, 1 / 60)
  assert(kit.hurts(c, kit.frog(c:middle())) and not kit.hurts(c, kit.frog(c:middle(), 370)), "touching it should hurt")
end

-- one poke, and it is gone for good while the frog is there
local x = c:middle()
assert(c:hit(kit.frog(360)) == true and not c:isAlive() and not kit.hurts(c, kit.frog(c:middle())), "one poke should beat it")
kit.run(c, 20)
assert(c:middle() == x and c:feet() == 400, "it should stay where it was hit, not fly off")
assert(not c:isAlive() and c:hit(kit.frog(360)) == false, "it should not come back while the frog is there")

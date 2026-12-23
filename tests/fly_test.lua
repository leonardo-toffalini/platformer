-- A fly warns, darts and tires; dodges a miss but not a downward one; sits on a dead bough now and then, where it can be crept up on
local Player = require("libs.player")
local Fly = require("libs.fly")
love.math.random = function(n) return n and 1 or 0.5 end

local FLOOR = { x = 0, y = 400, w = 960, h = 40 }
local function frog(x, feet)
  return setmetatable({ x = x - 13, y = (feet or 400) - 28, w = 26, h = 28, vx = 0, vy = 0, grounded = true, swipeId = 0,
    attackKind = "poke", attackDir = "forward", damage = 1 }, { __index = Player })
end
local function fly()
  local f = setmetatable({ w = 22, h = 16, homeX = 400, homeY = 320, seed = 0 }, { __index = Fly })
  f:respawn()
  f.appear = 0
  return f
end
local function run(f, seconds, p, stop, perches)
  for _ = 1, math.floor(seconds * 60) do
    f:update({ FLOOR }, 1 / 60, p, perches)
    if stop and stop() then return true end
  end
end
local function is(f, state) return function() return f.state == state end end

-- the swoop
local f, p = fly(), frog(500)
assert(run(f, 3, p, is(f, "aim")), "it should aim at a frog nearby")
assert(run(f, 0.5, p, is(f, "dart")), "then dart")
assert(run(f, 1, p, is(f, "tired")), "then hang tired")
local x = f.x
run(f, 0.8, p)
assert(f.state == "tired" and math.abs(f.x - x) < 40, "tired, it should stay about where it is")

-- the dodge
local function attack(dir, hit)
  local f, p = fly(), frog(490)
  p.attacking, p.swipeId, p.attackDir = true, 1, dir
  f:update({ FLOOR }, 1 / 60, p)
  if hit then p.hitSwipe = 1 end
  p.attacking = false
  f:update({ FLOOR }, 1 / 60, p)
  return f.state
end
assert(attack("forward") == "dodge", "a miss close by should make it dodge")
assert(attack("forward", true) ~= "dodge", "an attack that hit something should not")
assert(attack("down") ~= "dodge", "nor a downward one, so it can be bounced on")

-- settling: harmless; hurrying up to it startles it, a few steps with a pause between don't
local function settled()
  local f = fly()
  assert(run(f, 20, frog(900), is(f, "landed"), { { x = 440, y = 350 } }), "left alone it should settle")
  return f
end
f = settled()
assert(f:isHarmless() and f.spot.y + 12 == 350, "it should sit on the bough, harmless")
local function walk(f, pauses)
  local p = frog(f.spot.x + 165)
  while p.x + 13 - f.spot.x > 60 do
    p.vx = -260
    for _ = 1, 10 do p.x = p.x + p.vx / 60 f:update({ FLOOR }, 1 / 60, p) if f.state ~= "landed" then return false end end
    p.vx = 0
    if pauses then run(f, 0.8, p) end
  end
  return true
end
assert(not walk(settled()), "running up to it should startle it")
assert(walk(settled(), true), "creeping up to it should not")
f = settled()
run(f, 10, frog(900))
assert(f.state == "fly", "it should get up again after a while")
f = fly()
assert(not run(f, 30, frog(900), is(f, "landed")), "without a bough it should never settle")
local taken = { x = 440, y = 350, by = settled() }
taken.by.spot.perch = taken
f = fly()
assert(not run(f, 30, frog(900), is(f, "landed"), { taken }), "nor on one with another fly on it")

-- frightened there are three of it, for a while; not in the Hollow
f = fly()
f:startle()
run(f, 0.5, frog(900))
assert(f.many > 0, "startled it should split")
local mx, my = 0, 0
for k = 1, 3 do local px, py = f:place(k) mx, my = mx + px, my + py end
assert(math.abs(mx) < 1 and math.abs(my) < 3, "the three should turn round their middle")
run(f, 4, frog(900))
assert(f.many == 0 and f:place(2) == 0, "and be one again")
f:startle()
assert(f.many == 0, "but not again at once")
f = fly() f.plain = true f:startle()
assert(f.many == 0, "the Hollow's never")

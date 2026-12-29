-- The jump: one pressed just before landing waits for the ground and keeps the double jump, unless that would hurt or there is no ground;
-- and the frog stops soon in the air when it is let go, but drifts on from what threw it
local F = require("tests.fight")
F.begin()
local T = require("libs.player").T
local GROUND = 2000
local FEET = GROUND - 28
local floor = { { x = -4000, y = GROUND, w = 8000, h = 64 } }
local function step(p, solids, keys)
  F.step({ frog = p, solids = solids, t = 0, lost = 0, by = {}, boss = { state = "", update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } },
    function(_, h) for k, v in pairs(keys or {}) do h[k] = v end end)
end
local function falling(high, double)
  local p = F.frog(0, FEET - high, {})
  p.can.doubleJump = double ~= false
  p.grounded, p.coyote, p.airJumps, p.vy = false, 0, 1, 600
  return p
end
-- holds jump from now on; how high it then gets over the ground, whether that took the double jump, and how many steps until it rose
local function press(p, solids, keys)
  keys = keys or {} keys.jump = true
  local top, rose, used = 1e9, nil, false
  for i = 1, 40 do
    step(p, solids, keys)
    top = math.min(top, p.y)
    used = used or p.airJumps == 0
    if p.vy < 0 and not rose then rose = i end
  end
  return FEET - top, used, rose
end

local plain = press(falling(20, false), floor)
local high, used = press(falling(20), floor)
assert(not used and math.abs(high - plain) < 1, "the press before landing took the double jump, or lost height: " .. high .. " not " .. plain)

local _, spent, rose = press(falling(150), floor)
assert(spent and rose == 1, "far above the ground a double jump has to come at once")
_, spent, rose = press(falling(20), {})
assert(spent and rose == 1, "with nothing to land on a double jump has to come at once")
local p = falling(20) p.danger = function() return true end
_, spent, rose = press(p, floor)
assert(spent and rose == 1, "above thorns a double jump can't wait")

-- the ground goes away while it waits: the press isn't lost
p = falling(35)
step(p, floor, { jump = true })
assert(p.jumpWaits and p.vy > 0, "it should wait here")
for _ = 1, 3 do step(p, {}, { jump = true }) end
assert(p.vy < 0 and p.airJumps == 0, "the press was lost with the ground")

-- thrown up while it waits: that is not followed by a double jump
p = falling(35)
step(p, floor, { jump = true })
p.vy = -T.pogoVel
for _ = 1, 10 do step(p, floor, { jump = true }) end
assert(p.airJumps == 1, "a pogo was followed by a double jump nobody asked for")

-- a wall beside it is no ground
p = falling(400) p.vx = 260 p.can.wall = false
_, spent, rose = press(p, { { x = 28, y = 0, w = 64, h = 4000 } }, { x = 1 })
assert(spent and rose == 1, "it took a wall for the ground")

-- let go in the air
local function drift(thrown)
  local q = F.frog(0, 0, {})
  q.grounded, q.coyote, q.vx, q.drifting = false, 0, 260, thrown
  for _ = 1, 40 do step(q, {}) end
  return q.x
end
assert(drift(false) < 22, "it drifts too far when let go: " .. drift(false))
assert(drift(true) > 32, "what throws it doesn't carry it as far any more: " .. drift(true))

-- The tongue: attack pressed while it is busy waits for it, a direction pressed just after attack still counts, and a hit
-- straight ahead pushes the frog back a little, but never off a ledge or into thorns
local F = require("tests.fight")
F.begin()
local T = require("libs.player").T
local FEET = 2000 - 28
local floor = { { x = -4000, y = 2000, w = 8000, h = 64 } }
local boss = { state = "", update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end }
local function step(p, keys, solids)
  F.step({ frog = p, solids = solids or floor, t = 0, lost = 0, by = {}, boss = boss }, function(_, h) for k, v in pairs(keys or {}) do h[k] = v end end)
end
local function standing(solids) local p = F.frog(0, FEET, {}) step(p, nil, solids) return p end

-- two quick taps are two pokes, however quick, and no sooner after each other than before; also after a kill
for _, kills in ipairs({ false, true }) do
  for gap = 4, 24 do
    local p = standing()
    local from, last, starts = p.swipeId, p.swipeId, {}
    for i = 0, 60 do
      step(p, { attack = i < 2 or i >= gap and i < gap + 2 })
      if p.swipeId ~= last then last = p.swipeId starts[#starts + 1] = i if kills then p:killed() end end
    end
    assert(p.swipeId - from == 2, "a second tap " .. gap .. " steps after the first gave " .. p.swipeId - from .. " pokes")
    assert((starts[2] - starts[1]) / 60 >= (kills and T.swallowCooldown or T.pokeCooldown) + 0.1, "it came before the tongue was ready")
  end
end

-- hurt meanwhile: the press is forgotten
local p = standing()
step(p, { attack = true }) step(p) step(p) step(p, { attack = true })
p:hurt(p.x + 40)
local id = p.swipeId
for _ = 1, 60 do step(p) end
assert(p.swipeId == id, "a poke came of a press from before the frog was hurt")

-- a direction a moment late
local function late(steps, keys, air, hits)
  local q = standing()
  q.facing = 1
  if air then q.y, q.grounded, q.coyote = 0, false, 0 end
  step(q, { attack = true })
  for _ = 1, steps do step(q) end
  if hits then q.hitSwipe = q.swipeId end
  local n = q.swipeId
  step(q, keys)
  assert(q.swipeId == n and q.attacking, "it should be the same poke")
  return q.attackDir, q.facing, q
end
local dir, facing = late(1, { x = -1 })
assert(dir == "forward" and facing == -1, "a late turn was lost")
assert(late(1, { y = -1 }) == "up" and late(1, { y = 1 }, true) == "down", "a late up or down was lost")
assert(late(1, { y = 1 }) == "forward", "no poke down on the ground")
_, facing = late(5, { x = -1 })
assert(facing == 1, "it turns too late")
_, facing = late(1, { x = -1 }, false, true)
assert(facing == 1, "it turned away from what it hit")
local _, _, q = late(1, { x = 1, y = 1 }, true)
assert(q.attackDir == "downForward" and q.dive > 0, "a late dive doesn't dive")
local n = 0
while q.attacking do step(q) n = n + 1 assert(n < 20, "the poke never ends") end

-- away from a wall the frog clings to, whatever is held
q = standing() q.wallSliding, q.wallDir = true, 1
q:startAttack("poke", 1, 0)
assert(q.facing == -1 and q.aiming == 0, "it can be turned into the wall")

-- pushed back
local function hit(solids, keys, danger)
  local r = standing(solids)
  r.danger = danger
  if keys then for _ = 1, 20 do step(r, keys, solids) end end
  r:startAttack("poke", 0, 0)
  local x = r.x
  r:tongueHit(r.x + 60, r.y, true)
  local back = 0
  for _ = 1, 10 do step(r, keys, solids) back = math.min(back, r.x - x) end
  return -back, r
end
local back = hit()
assert(back > 5 and back < 12, "pushed back by " .. back)
local ran, r = hit(nil, { x = 1 })
assert(ran > 5 and ran < 12 and r.vx >= T.runSpeed - 1, "it should run on at full speed, not at " .. r.vx)
local ledge = { { x = -2, y = 2000, w = 400, h = 64 } }
back = hit(ledge)
assert(back <= 3, "pushed over a ledge by " .. back)
back = hit(nil, nil, function(_, _, _, _, thornsOnly) return thornsOnly end)
assert(back == 0, "pushed into thorns")
-- a jump out of it goes on at the old speed
r = standing()
for _ = 1, 20 do step(r, { x = 1 }) end
r:startAttack("poke", 1, 0) r:tongueHit(r.x + 60, r.y, true)
step(r, { x = 1 }) step(r, { x = 1, jump = true }) step(r, { x = 1, jump = true })
assert(r.vy < 0 and r.vx >= T.runSpeed - 1, "the push cost the jump its speed: " .. r.vx)
-- in the air there is none: jumps from creature to creature stay as they were
r = standing() r.y, r.grounded, r.vx = 0, false, 200
r:startAttack("poke", 1, 0) r:tongueHit(r.x + 60, r.y, true)
assert(not r.recoilFrom and r.vx == 200, "pushed back in the air")
F.done()

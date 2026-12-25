-- The diagonal poke: it carries the frog down and forward, and off what it hits the frog flips, ready to poke again as the flip ends
local F = require("tests.fight")
F.begin()
local GROUND = 2000
local floor = { { x = -4000, y = GROUND, w = 8000, h = 64 } }
local function flying(y, abilities)
  local p = F.frog(0, y, abilities or {})
  p.grounded, p.coyote = false, 0
  return p
end
-- does(p, held) before every step; target: a box to hit, as main.lua's combat does, with the freeze after a hit
local function run(p, seconds, does, target)
  local f = { frog = p, solids = floor, t = 0, lost = 0, by = {}, boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } }
  while f.t < seconds do
    F.step(f, function(_, h) for k in pairs(h) do h[k] = nil end does(p, h, f.t) end)
    local x, y, w, h = p:getTongueHitbox()
    if target and x and target.last ~= p.swipeId and x < target.x + target.w and x + w > target.x and y < target.y + target.h and y + h > target.y then
      target.last, target.hits = p.swipeId, (target.hits or 0) + 1
      p:tongueHit(target.x + target.w / 2, target.y + target.h / 2, true)
      if target.kills then p:killed() end
    end
    if target and F.touching(p, target.x, target.y, target.w, target.h) then target.touched = true end
  end
end

-- a miss: further forward than falling with the same keys held, and a little speed is left
local far = {}
for _, poke in ipairs({ true, false }) do
  local p = flying(0) p.vx = 260
  run(p, 0.2, function(_, h) h.x, h.y, h.attack = 1, 1, poke end)
  far[poke] = p.x
  if poke then assert(p.vx > 260, "no speed left after a dive: " .. p.vx) end
end
assert(far[true] - far[false] > 15 and far[true] - far[false] < 40, "a dive goes too near or too far: " .. far[true] - far[false])

-- it ends a rise, but never slows a fall
local p = flying(0) p.vy = 800
run(p, 0.05, function(_, h) h.x, h.y, h.attack = 1, 1, true end)
assert(p.vy >= 680, "a dive slowed the fall")

-- only this poke dives: not one straight down, nor one on the ground
p = flying(0)
run(p, 0.05, function(_, h) h.y, h.attack = 1, true end)
assert(p.dive == 0 and p.vx == 0, "a poke straight down dived")
p = F.frog(0, GROUND - 28, {})
run(p, 0.05, function(_, h) h.x, h.y, h.attack = 1, 1, true end)
assert(p.attackDir == "forward" and p.dive == 0, "dived on the ground")

-- a hit: up, once round, and the next poke comes the moment the flip is over. Also with the gifts that make the tongue quicker, and after a kill
for _, c in ipairs({ { {}, 0.3 }, { { "quick" }, 0.22 }, { {}, 0.4, true }, { { "gulp" }, 0.22, true } }) do
  p = flying(0, c[1])
  local t = { x = 30, y = 40, w = 24, h = 24, kills = c[3] }
  local from, last, seen, order, up
  run(p, 0.8, function(p, h, now)
    if not t.hits then h.x, h.y, h.attack = 1, 1, true
    elseif now % 0.034 < 0.017 then h.attack = true end -- mashing
    if p.flip > 0 then
      from, last = from or now, now
      up = up or p.vy
      seen, order = seen or {}, p.anim.position
      seen[order] = true
      assert(p.anim == p.anims.flip and not p.attacking, "flips and pokes at once")
    elseif last and not order then error("no flip")
    elseif last and p.swipeId > 1 and not t.again then t.again = now end
  end, t)
  assert(t.hits and up and up < -500, "no bounce")
  for i = 1, 8 do assert(seen[i], "the flip skipped picture " .. i) end
  assert(math.abs(last - from - c[2]) < 0.04, ("a flip of %.2f s, not %.2f"):format(last - from, c[2]))
  assert(t.again and t.again - last < 0.06, "the next poke isn't ready when the flip ends")
end

-- over and over off one small thing: from one side, and back and forth over it. Without the other moves, and never touching it
for name, turns in pairs({ ["one side"] = false, ["both sides"] = true }) do
  p = flying(0)
  local t = { x = 60, y = 100, w = 24, h = 24 }
  local way, hits = 1, 0 -- the way it pokes; it waits 48 px short of the target
  run(p, 8, function(p, h)
    if (t.hits or 0) > hits then hits, way = t.hits, turns and -way or way end
    local off = t.x + 12 - way * 48 - p.x - 13
    if p.flip <= 0 and p.vy > 0 and t.y - p.y - 28 < 34 then h.x, h.y, h.attack = way, 1, not p.attacking
    elseif math.abs(off) > 6 then h.x = off > 0 and 1 or -1 end
  end, t)
  if os.getenv("DIVE") then print(name, t.hits, t.touched, p.x, p.y) end
  assert((t.hits or 0) >= 10 and not t.touched, ("%s: %d bounces in 8 s%s"):format(name, t.hits or 0, t.touched and ", and it ran into it" or ""))
end
F.done()

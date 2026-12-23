-- A beetle that sees the frog in front of it raises its shield, scrapes, and charges; the shield only covers its front
local Player = require("libs.player")
local Beetle = require("libs.beetle")

local FLOOR = { x = 0, y = 400, w = 960, h = 40 }
local function frog(x, dir, feet)
  return setmetatable({ x = x - 13, y = (feet or 400) - 28, w = 26, h = 28, attackKind = "poke", attackDir = dir or "forward", damage = 1 },
    { __index = Player })
end
local function beetle()
  local b = setmetatable({ w = 30, h = 20, spawnX = 285, spawnY = 380, startDir = 1, crawl = { update = function() end } }, { __index = Beetle })
  b:respawn()
  b.appear = 0
  return b
end
local function run(b, solids, seconds, f, stop)
  for _ = 1, math.floor(seconds * 60) do
    b:update(solids, 1 / 60, f)
    if stop and stop() then return true end
  end
end

-- warns first, then charges, and a wall stuns it
local wall = { x = 480, y = 300, w = 40, h = 100 }
local b, f = beetle(), frog(440)
run(b, { FLOOR, wall }, 0.5, f)
assert(b.mode == "scrape" and b.x < 290, "it should stand and scrape before it charges, got " .. b.mode)
assert(run(b, { FLOOR, wall }, 3, f, function() return b.daze > 1.5 end), "running into a wall should stun it")
assert(b.x + b.w <= 480, "it should stop at the wall")
assert(b:hit(frog(440)) == true and b.hp == 1, "stunned, it can be hit from the front")

-- it stops at the edge of its ledge, not stunned
b = beetle()
local ledge = { x = 200, y = 400, w = 300, h = 40 }
assert(run(b, { ledge }, 3, frog(450), function() return b.mode == "skid" end), "it should skid to a stop at an edge")
assert(b.daze == 0 and b.x + b.w <= 501, "an edge should not stun it or let it run off")

-- hitting the frog stops the charge, and it turns away
b = beetle()
assert(run(b, { FLOOR }, 2, frog(440), function() return b.mode == "charge" end))
b:stung()
run(b, { FLOOR }, 0.7, frog(440))
assert(b.mode == "crawl" and b.dir == -1, "it should turn away after hitting the frog")

-- the shield: front blocked, back and top soft
b = beetle()
run(b, { FLOOR }, 0.3, frog(400))
assert(b:hit(frog(400)) == "blocked" and b.hp == 2, "a poke at the shield should be turned away")
assert(b:hit(frog(320, "down", 370)) == true and b.hp == 1, "a poke from above should hurt it")
b = beetle()
run(b, { FLOOR }, 0.3, frog(400))
assert(b:hit(frog(250)) == true and b.hp == 1, "a poke from behind should hurt it")
assert(b.dir == -1, "it should come round to face the frog that hit it")

-- a frog close behind: it stops, its back open for a moment, then turns and charges
b = beetle()
run(b, { FLOOR }, 0.1, frog(200))
assert(b.mode == "turn" and b.dir == 1 and not b:shields(frog(200)), "it should stop before it turns, unshielded")
run(b, { FLOOR }, 0.4, frog(200))
assert(b.mode == "scrape" and b.dir == -1, "it should turn round and scrape")
assert(run(b, { FLOOR }, 1, frog(200), function() return b.mode == "charge" end), "and then charge")
b = beetle()
run(b, { FLOOR }, 0.1, frog(100))
assert(b.mode == "crawl", "a frog far behind should go unnoticed")

-- it doesn't see the frog behind a wall, or across a gap
for name, case in pairs({ ["a wall between"] = { { FLOOR, { x = 360, y = 300, w = 20, h = 100 } }, 420 },
  ["a gap between"] = { { { x = 200, y = 400, w = 160, h = 40 }, { x = 400, y = 400, w = 200, h = 40 } }, 450 } }) do
  assert(not beetle():sees(case[1], frog(case[2]), 1, 230), "it should not see the frog: " .. name)
end

-- the shield keeps three blows and gives them back, in front of it and through whatever stands there
do
  local b, f = beetle(), frog(360)
  local other = setmetatable({ w = 30, h = 20, spawnX = 350, spawnY = 380, startDir = 1, crawl = { update = function() end } }, { __index = Beetle })
  other:respawn() other.appear = 0
  b.mode, b.timer, b.dir = "scrape", 5, 1
  for _ = 1, 3 do assert(b:hit(f) == "blocked") end
  assert(b.mode == "full" and not b:hurts(f), "with the third it should lift its shield, as a warning")
  local hit, high, behind = false, false, false
  for _ = 1, 50 do
    b:update({ FLOOR }, 1 / 60, f, {}, { b, other })
    hit, high, behind = hit or b:hurts(f), high or b:hurts(frog(360, nil, 310)), behind or b:hurts(frog(250))
  end
  assert(hit and not high and not behind, "the wave should go straight ahead, not over or behind")
  assert(other.state == "tumble", "and take the other one with it")
  run(b, { FLOOR }, 0.2, f)
  assert(b.lit == 0 and b.daze > 0 and b:hit(f) ~= "blocked", "which leaves it dark and open")
  b = beetle() b.plain, b.mode, b.timer = true, "scrape", 5
  for _ = 1, 4 do assert(b:hit(f) == "blocked") end
  assert(b.mode == "scrape", "the Hollow's keep nothing")
end

-- The bombardier beetle turns its back on the frog, warns, and fires along the ground; only its face, or a shot fired, opens it
local Player = require("libs.player")
local Bombardier = require("libs.bombardier")

local FLOOR = { x = 0, y = 400, w = 960, h = 40 }
local function frog(x, dir, feet)
  return setmetatable({ x = x - 13, y = (feet or 400) - 28, w = 26, h = 28, attackKind = "poke", attackDir = dir or "forward", damage = 1 },
    { __index = Player })
end
local function beetle() -- its middle at 400, facing right
  local b = setmetatable({ w = 80, h = 34, spawnX = 360, spawnY = 366, startDir = 1 }, { __index = Bombardier })
  b:respawn()
  return b
end
local function run(b, solids, seconds, f, mode)
  for _ = 1, math.floor(seconds * 60) do
    b:update(solids, 1 / 60, f)
    if mode and b.mode == mode then return true end
  end
end

-- a frog in front of it: it turns its back, warns, fires, and is spent
local b, f = beetle(), frog(560)
run(b, { FLOOR }, 0.1, f)
assert(b.mode == "turn" and b.dir == 1, "it should stop before it turns")
assert(run(b, { FLOOR }, 1, f, "aim") and b.dir == -1, "it should aim with its back to the frog")
assert(not b:hurts(f), "the warning should not hurt")
assert(run(b, { FLOOR }, 1, f, "fire"), "it should fire")
run(b, { FLOOR }, 0.15, f)
for x = 455, 620, 15 do assert(b:hurts(frog(x)), "the jet should hit a frog standing at " .. x) end
assert(not b:hurts(frog(560, nil, 350)), "the jet should be jumped over")
assert(not b:hurts(frog(660)), "the jet should end")
assert(not b:hurts(frog(330)), "nothing should hurt in front of its face")
assert(run(b, { FLOOR }, 1, f, "spent") and not b:hurts(f), "after the shot it is harmless")

-- what its shell turns away, and what it doesn't
b = beetle()
assert(b:hit(frog(340)) == "blocked" and b:hit(frog(400, "down", 360)) == "bounced" and b.hp == 6, "its shell should hold")
assert(b:hit(frog(460)) == true and b.hp == 5, "its face is soft")
b.mode, b.timer = "spent", 1
assert(b:hit(frog(340)) == true and b:hit(frog(400, "down", 360)) == true and b.hp == 3, "spent, all of it is soft")
assert(b.mode == "spent", "a hit should not stop it")
for _ = 1, 3 do assert(b:hit(frog(340)) == true) end
assert(b.state == "tumble" and b.vx > 0 and not b:isSolidToPlayer(), "six pokes should beat it")
run(b, { FLOOR }, 10, f)
assert(b.state == "tumble", "it should not come back while the pane is live")

-- it aims up and down at a slant, both ways, and follows the frog until just before the shot
local HIGH = { { x = 0, y = 400, w = 500, h = 40 } } -- a ledge: below it, on the right, there is air
for _, w in ipairs({ { 540, 250, 45 }, { 260, 250, 45 }, { 570, 330, 22.5 }, { 230, 330, 22.5 }, { 560, 505, -45 } }) do
  b, f = beetle(), frog(w[1], nil, w[2])
  if w[3] < 0 then b.x = 411 end -- at the edge
  assert(run(b, HIGH, 3, f, "fire"), "it should fire at a frog at " .. w[1] .. ", " .. w[2])
  assert(b.aim[1] * w[3] > 0, "aimed at a slant: " .. b.aim[1])
  run(b, HIGH, 0.15, f)
  assert(b:hurts(f), "and hit it")
end
b = beetle()
assert(run(b, { FLOOR }, 2, frog(260), "aim"))
run(b, { FLOOR }, 0.3, frog(260, nil, 250))
assert(b.aim[1] == 45, "the cannon should follow the frog")
run(b, { FLOOR }, 0.3, frog(260, nil, 250)) run(b, { FLOOR }, 0.1, frog(260))
assert(b.aim[1] == 45, "and hold still before the shot")

-- it waits until a shot down gets past its own ledge
b, f = beetle(), frog(615, nil, 462)
b.x = 363
b:update(HIGH, 1 / 60, f)
assert(b.mode == "crawl", "it should not fire into its own ledge")

-- a frog right over it: it scurries out from under it, then fires up
b, f = beetle(), frog(400, nil, 270)
assert(run(b, { FLOOR }, 1, f, "over") and run(b, { FLOOR }, 2, f, "fire"), "it should find a place to aim from")
run(b, { FLOOR }, 0.15, f)
assert(b.aim[1] == 45 and b:hurts(f), "and hit a frog over it")

-- the jet stops at a wall
b = beetle()
b.mode, b.timer = "aim", 0
local wall = { x = 270, y = 300, w = 30, h = 100 }
b:update({ FLOOR, wall }, 1 / 60)
run(b, { FLOOR, wall }, 0.15)
assert(b:hurts(frog(315)) and not b:hurts(frog(250)), "the jet should not go through a wall")

-- it walks to and fro and stays on its ledge
b = beetle()
local ledge = { x = 250, y = 400, w = 300, h = 40 }
for _ = 1, 1800 do
  b:update({ ledge }, 1 / 60)
  assert(b.x >= 250 and b.x + b.w <= 550 and b.y == 366, "it should stay on its ledge")
end

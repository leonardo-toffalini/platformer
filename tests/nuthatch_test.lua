-- The nuthatch hangs on a wall, comes level with the frog, taps twice and lunges where it was at the second tap; stuck is when to hit it.
-- From half its health on a seed falls on the frog as well
local kit = require("tests.mobkit")
local Nuthatch = require("libs.nuthatch")
local ROOM = { kit.FLOOR, { x = 100, y = 0, w = 60, h = 400 }, { x = 800, y = 0, w = 60, h = 400 }, { x = 0, y = 0, w = 960, h = 60 } }

local function bird(x) local b = Nuthatch(x or 760, 200) kit.run(b, 0.05, nil, "climb", ROOM) return b end
local b = bird()
assert(b.mode == "climb" and b.side == 1 and b.x + b.w == 800, "on the nearest wall")
assert(bird(200).side == -1)

-- it comes down, no lower than a little over the frog, and warns for half a second
local f = kit.frog(400)
assert(kit.run(b, 4, f, "tap", ROOM))
assert(math.abs(b.y + 16 - (386 - 44)) < 6, "a little above the frog: " .. b.y)
assert(not kit.run(b, 0.4, f, "lunge", ROOM) and b.tapped == 2)
f.x = f.x + 120 -- after the second tap: too late for it
assert(kit.run(b, 0.2, f, "lunge", ROOM))
local hurt, near = false, 1e9
while b.mode == "lunge" do
  kit.run(b, 1 / 60, f, nil, ROOM)
  hurt = hurt or b.x < f.x + f.w and b.x + b.w > f.x and b.y < f.y + f.h and b.y + b.h > f.y
  near = math.min(near, math.abs(b.x + 16 - 400))
end
assert(b.mode == "stuck" and b:isSolidToPlayer(), "its beak sticks")

-- a frog that stands still is hit, one that jumps over or steps back isn't
local function meet(move)
  local m, g, hit = bird(), kit.frog(400), false
  assert(kit.run(m, 5, g, "tap", ROOM))
  for i = 1, 100 do
    if m.mode == "stuck" then break end
    move(g, m, i)
    kit.run(m, 1 / 60, g, nil, ROOM)
    hit = hit or m.mode == "lunge" and m.x < g.x + g.w and m.x + m.w > g.x and m.y < g.y + g.h and m.y + m.h > g.y
  end
  return hit, m
end
assert(meet(function() end), "standing still")
assert(not meet(function(g, m) if m.mode == "lunge" then g.y = math.max(g.y - 9, 262) end end), "jumping over it")

-- stuck for 1.2 s, then to a wall, harmless until it sits
b = bird() f = kit.frog(400)
assert(kit.run(b, 6, f, "stuck", ROOM) and not kit.run(b, 1.1, f, "fly", ROOM) and kit.run(b, 0.2, f, "fly", ROOM) and not b:isSolidToPlayer())
assert(kit.run(b, 4, f, "climb", ROOM) and b:isSolidToPlayer() and b:holds(ROOM, b.side, b.x, b.y))

-- three pokes while it is stuck; on the wall one, and it hops up out of reach
b = bird() kit.run(b, 6, f, "stuck", ROOM)
for i = 1, 3 do assert(b:hit(f) == true and b.mode == "stuck" and b.hp == 6 - i) end
b = bird() local y = b.y
assert(b:hit(f) == true and b.mode == "hop" and not b:hit(f), "only one on the wall")
kit.run(b, 1, nil, "climb", ROOM) assert(b.y < y - 80, "up")

-- from half on, a seed over the frog that shows before it falls, and then the lunge
b = bird() b.hp = 3
local others = { b }
assert(kit.run(b, 5, f, "rap", ROOM, others)) kit.run(b, 1 / 60, f, nil, ROOM, others)
local seed = others[2]
assert(seed and seed.state == "swell" and seed:isHarmless() and math.abs(seed.x + 9 - 400) < 2 and math.abs(seed.y - 60) < 12)
local fell, landed
for i = 1, 120 do
  kit.run(b, 1 / 60, f, nil, ROOM, others) seed:update(ROOM, 1 / 60)
  if seed.state == "fall" then fell = fell or i if seed.y + 18 >= f.y and seed.y < 400 then landed = landed or i end end
end
assert(fell and fell > 30 and landed, "it should fall on the spot")
assert(b.mode ~= "rap" and #others == 2)

-- anywhere in a room it always finds a wall again and never ends up in the wood
math.randomseed(7)
for n = 1, 30 do
  b = bird(200 + n * 18) others = { b }
  f = kit.frog(180 + math.random(600), 200 + math.random(200))
  b.hp = n % 2 == 0 and 3 or 6
  local lunges = 0
  for i = 1, 60 * 20 do
    local was = b.mode
    f.x = math.max(161, math.min(773, f.x + math.sin(i / 40 + n) * 4))
    kit.run(b, 1 / 60, f, nil, ROOM, others)
    if b.mode == "lunge" and was ~= "lunge" then lunges = lunges + 1 end
    assert(b.x >= 159 and b.x + b.w <= 801 and b.y >= 59 and b.y + b.h <= 401, "out of the room: " .. b.x .. "," .. b.y .. " " .. b.mode)
  end
  assert(lunges >= 2, "it hardly lunged: " .. lunges)
end
-- with no wall to hang on in reach it does nothing worse than wait
b = Nuthatch(480, 200) kit.run(b, 3, kit.frog(400), nil, { kit.FLOOR }) assert(b.mode == "settle" and not b:isSolidToPlayer())

-- beaten, it stays away
b = bird() b.hp = 1 b:hit(f) assert(b.state == "tumble") kit.run(b, 20, f, nil, ROOM) assert(b.state == "tumble")
-- hit while it raps a seed loose, it does so again the next time
b = bird() b.hp, others = 3, { b } kit.run(b, 5, f, "rap", ROOM, others) kit.run(b, 0.1, f, nil, ROOM, others)
assert(b:hit(f) == true and b.mode == "hop" and not b.rapped)

-- every picture it asks for is there, however it lunges, and its beak ends up in the wood
local cells = require("sprites.platelet-cells")
local seen = {}
for n = 1, 40 do
  b = bird(200 + n * 13) others = { b }
  f = kit.frog(180 + n * 15, n % 3 == 0 and 400 or 90 + n * 7)
  b.hp = n % 2 == 0 and 3 or 6
  for i = 1, 60 * 12 do
    local tag, k = b:pose()
    assert(cells.nuthatch.tags[tag] and k == math.floor(k), "no such picture: " .. tostring(tag))
    seen[tag] = true
    local was = b.mode
    if b.mode == "climb" and i == 500 then b:hit(f) end
    kit.run(b, 1 / 60, f, nil, ROOM, others)
    if b.mode == "stuck" and was == "lunge" then
      local a = math.rad(b.pitch) -- where the tip of its beak is in that picture
      local x, y = b:center()
      x, y = x + b.dir * (46 * math.cos(a) + 3.7 * math.sin(a)), y + 46 * math.sin(a) - 3.7 * math.cos(a)
      local inside
      for _, s in ipairs(ROOM) do inside = inside or x > s.x - 3 and x < s.x + s.w + 3 and y > s.y - 3 and y < s.y + s.h + 3 end
      assert(inside, "its beak is stuck in the air: " .. b.pitch)
    end
  end
end
for tag in pairs({ climb = 1, tap = 1, rap = 1, hop = 1, fly = 1, stuck30 = 1 }) do assert(seen[tag], tag .. " is never shown") end

-- The obstacles that don't hurt carry the frog, wait for it instead of crushing it, and stay inside their room
local Obstacle = require("libs.obstacle")
local Player = require("libs.player")

local function cellsOf(rows)
  local cells = {}
  for r = 0, 19 do cells[r] = {} for c = 0, 29 do cells[r][c] = (rows[r] or ("."):rep(30)):sub(c + 1, c + 1) end end
  return cells
end
local function frog(x, feet)
  return setmetatable({ x = x, y = feet - 28, w = 26, h = 28, vx = 0, vy = 0, grounded = true, dashTimer = 0, dropTimer = 0 }, { __index = Player })
end
local DT = 1 / 60
local wall = ("#"):rep(30)

-- found once each, at the size drawn; what stands still is apart from what moves
local found = Obstacle.find(cellsOf({ [0] = wall, [5] = "#....aaa...........ee.......uu#", [6] = "#...........................uu#",
  [15] = "#..llll......................#", [16] = "#..llll..t...................#", [17] = "#........t..........ddd......#" }), false, 552)
assert(#found.still == 2 and #found.moving == 4)
assert(found.still[1].w == 128 and found.still[1].h == 64 and found.still[2].h == 64)
assert(not pcall(Obstacle.find, cellsOf({ [5] = "aaaaa" .. ("."):rep(25) }), false), "a size with no art must be refused")

-- swinging and drifting: the frog goes along, stays on top, and neither leaves its range
for _, ch in ipairs({ "a", "d" }) do
  local row = "#.........." .. ch:rep(3) .. ("."):rep(15) .. "#"
  local o = Obstacle.new(Obstacle.find(cellsOf({ [0] = wall, [16] = row }), false, 552).moving[1])
  local p = frog(o.solid.x + 30, o.solid.y)
  local lo, hi = 1e9, -1e9
  for _ = 1, 900 do
    local rel = p.x - o.solid.x
    o:update(DT, p, {}, 0, 0)
    assert(p.y + p.h == o.solid.y and p.x - o.solid.x == rel, ch .. " lost the frog")
    lo, hi = math.min(lo, o.solid.x), math.max(hi, o.solid.x + o.solid.w)
  end
  assert(lo >= 32 and hi <= 29 * 32 and hi - lo > 96 + 100, ch .. " moves too little or into the wall")
end

-- carried against a wall, the frog stays outside it
local o = Obstacle.new(Obstacle.find(cellsOf({ [0] = wall, [16] = "#.........aaa.................#" }), false).moving[1])
local side = { x = 480, y = 300, w = 32, h = 300 }
local p = frog(o.solid.x + 10, o.solid.y)
for _ = 1, 400 do o:update(DT, p, { side }, 0, 0) assert(p.x + p.w <= side.x, "pushed into a wall") end

-- the bole waits over the frog, and goes down once it is gone; in another pane's coordinates too
local spot = Obstacle.find(cellsOf({ [0] = wall, [10] = "#....uu" .. ("."):rep(22) .. "#", [11] = "#....uu" .. ("."):rep(22) .. "#", [16] = wall }), false).moving[1]
assert(spot.drop == 4 * 32)
o = Obstacle.new(spot)
p = frog(spot.x + 10 + 960, 16 * 32)
for _ = 1, 600 do
  o:update(DT, p, {}, 960, 0)
  assert(o.solid.y + o.solid.h <= p.y, "the frog was crushed")
end
p.x = 0
local lowest = 0
for _ = 1, 300 do o:update(DT, p, {}, 960, 0) lowest = math.max(lowest, o.solid.y + o.solid.h) end
assert(lowest == 16 * 32, "it reaches the ground")
-- ridden up under a ceiling with no room for the frog, it waits
o = Obstacle.new(spot)
p = frog(spot.x + 10, spot.y)
local roof = { x = 0, y = spot.y - 40, w = 960, h = 40 - 28 + 20 }
p.y = 16 * 32 - 64 - 28 o.t = 1.1 + 0.5 + 0.1 o.solid.x, o.solid.y = o:at(o.t)
for _ = 1, 600 do o:update(DT, p, { roof }, 0, 0) assert(p.y >= roof.y + roof.h and p.y + p.h == o.solid.y, "squeezed into the ceiling") end

-- the leaf holds for a moment, lets go, and comes back
o = Obstacle.new(Obstacle.find(cellsOf({ [8] = "....ee" .. ("."):rep(24) }), false).moving[1])
p = frog(4 * 32 + 10, 8 * 32)
local held = 0
while o.solid.y == 8 * 32 do o:update(DT, p, {}, 0, 0) held = held + 1 end
assert(held > 20 and held < 60, "it held for " .. held .. " frames")
p.grounded = false
for _ = 1, 120 do o:update(DT, p, {}, 0, 0) end
assert(o.solid.y == 8 * 32 and o.load == 0, "it did not come back")

-- every layout asks only for obstacles there is art for
for _, level in ipairs({ "hollow", "cradlewood", "platformtest" }) do
  local layout = dofile("maps/" .. level .. "/layout.lua")
  for _, pane in ipairs(layout.panes) do
    local rows = {}
    for r = 0, 19 do rows[r] = pane.rows[r + 1] end
    local ok, err = pcall(Obstacle.find, cellsOf(rows), pane.place == "willows", layout.water and layout.water * 32 + 8)
    assert(ok, level .. " " .. pane.id .. ": " .. tostring(err))
  end
end

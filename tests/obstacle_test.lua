-- The obstacles that don't hurt carry the frog, wait for it instead of crushing it, and stay inside their room
local Obstacle = require("libs.obstacle")
local Looks = require("libs.looks")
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

-- a stalk or vine thins out only where nothing holds it: over the pane's lower edge, or under an open sky
local function fades(rows, openSky) return Obstacle.find(cellsOf(rows), false, nil, nil, openSky).moving[1].fade end
local LEAF, LOG = "....ee" .. ("."):rep(24), "....aaa" .. ("."):rep(23)
assert(fades({ [5] = LEAF }) == "foot" and not fades({ [5] = LEAF, [9] = wall }))
assert(fades({ [5] = LOG }, true) == "top" and not fades({ [5] = LOG }) and not fades({ [2] = wall, [5] = LOG }, true))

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

-- the harder ones ------------------------------------------------------------
local function one(row, extra)
  local rows = { [0] = wall, [12] = row }
  for r, t in pairs(extra or {}) do rows[r] = t end
  return Obstacle.find(cellsOf(rows), false).moving
end

-- the ram shoves the frog along, and stops at one with its back to a wall
o = Obstacle.new(one("#.........ppp.................#")[1])
o.t = 0 o.solid.x, o.solid.y = o:at(0)
p = frog(o.solid.x + 96 + 20, 13 * 32)
local from = p.x
for _ = 1, 60 do
  o:update(DT, p, {}, 0, 0)
  assert(p.x >= o.solid.x + 96 or p.y >= o.solid.y + 32, "the ram went into the frog")
end
assert(p.x > from + 30, "it was not shoved")
o.t = 0 o.solid.x, o.solid.y = o:at(0)
p = frog(o.solid.x + 96 + 4, 13 * 32)
side = { x = p.x + 30, y = 0, w = 32, h = 640 }
for _ = 1, 400 do
  o:update(DT, p, { side }, 0, 0)
  assert(p.x + p.w <= side.x and o.solid.x + 96 <= p.x, "squeezed against a wall")
end

-- the rollers drag both ways, no faster than the frog can run
o = Obstacle.new(one("#.........bbbb................#")[1])
p = frog(o.solid.x + 50, o.solid.y)
local least, most = 0, 0
for _ = 1, 300 do local x = p.x o:update(DT, p, {}, 0, 0) least, most = math.min(least, p.x - x), math.max(most, p.x - x) end
assert(least < -2 and most > 2 and most < 260 * DT, "rollers")

-- the two beats take turns, with a moment when both are open to cross in
local a, b = Obstacle.new(one("#...nn........................#")[1]), Obstacle.new(one("#...NN........................#")[1])
p = frog(800, 100)
local both, turns = 0, 0
for _ = 1, 600 do
  a:update(DT, p, {}, 0, 0) b:update(DT, p, {}, 0, 0)
  local x, y = a.solid.y < 1e5, b.solid.y < 1e5
  both, turns = both + (x and y and 1 or 0), turns + (x ~= y and 1 or 0)
end
assert(both > 10 and turns > 400, "the flowers don't take turns")

-- the wheel: three logs, always as far apart, and one of them carries the frog all the way round
local logs = one("#..............O..............#")
assert(#logs == 3)
for i = 1, 3 do logs[i] = Obstacle.new(logs[i]) end
p = frog(logs[1].solid.x + 20, logs[1].solid.y)
lo, hi = 1e9, -1e9
for _ = 1, 60 * 7 do
  for i = 1, 3 do logs[i]:update(DT, p, {}, 0, 0) end
  assert(p.y + p.h == logs[1].solid.y, "the wheel lost the frog")
  lo, hi = math.min(lo, p.y), math.max(hi, p.y)
end
assert(hi - lo > 150)
assert(not pcall(one, "#..O..........................#"), "a wheel in a wall must be refused")

-- the cap throws up what lands on it, not what jumps up past it
o = Obstacle.new(one("#...MM........................#")[1])
local thrown = 0
p = frog(o.solid.x + 20, o.solid.y)
p.spring = function(self, v) thrown = thrown + 1 self.vy = -v end
o:update(DT, p, {}, 0, 0) o:update(DT, p, {}, 0, 0)
assert(thrown == 1)

-- every layout asks only for obstacles there is art for
for _, level in ipairs({ "hollow", "cradlewood", "platformtest", "tangle", "meadow", "reeds", "sparse" }) do
  local layout = dofile("maps/" .. level .. "/layout.lua")
  for _, pane in ipairs(layout.panes) do
    local rows = {}
    for r = 0, 19 do rows[r] = pane.rows[r + 1] end
    local ok, err = pcall(Obstacle.find, cellsOf(rows), Looks[Looks.of(layout, pane)], layout.water and layout.water * 32 + 8)
    for _, o in ipairs(ok and err.moving or {}) do if o.sheet == "obstacles-wilds" then assert(o.frame >= 0 and o.frame < 75) end end
    assert(ok, level .. " " .. pane.id .. ": " .. tostring(err))
  end
end

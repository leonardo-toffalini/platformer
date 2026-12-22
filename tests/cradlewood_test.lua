-- Walks the Cradlewood (maps/cradlewood/layout.lua): all four great cages can be reached, from anywhere enough of them, her door opens, what
-- the cling is for stays shut, and the hard ways and the high crown lead where they should.
local L = require("tests.walk")("maps/cradlewood/layout.lua", { up = 5, across = 8, air = 2 }) -- a gap of seven
local AFTER = { N = true, O = true, R = true, Q = true, S = true, T = true } -- Hush's room, and the way back with the cling

local LIFTED = { ["4P"] = true, ["4Q"] = true } -- the cradle in 4N carries the frog up to these as it swings back, which the walk doesn't know

local spots, stood = L.walk(L.start, {})
local before = L.panesOf(spots)
for _, p in ipairs(L.layout.panes) do
  if AFTER[p.id] then assert(not before[p.id], p.id .. " is open too early") else assert(before[p.id] or LIFTED[p.id], p.id .. " can't be reached") end
end
local far = L.panesOf((L.walk(L.start, { ["5"] = true }, { up = 6, across = 9 }))) -- the most a double jump does, once her door is open
assert(far.N, "the open door leads to her")
for id in pairs(AFTER) do assert(id == "N" or not far[id], id .. " can be jumped into") end
local after = L.panesOf((L.walk(L.start, { ["5"] = true }, { cling = true })))
for id in pairs(AFTER) do assert(after[id], id .. " can't be reached with the cling") end

local knots = L.knots(stood)
assert(#knots == 4 and L.layout.knots == 3, "the frog gets to " .. #knots .. " cages")
L.neverStuck(spots, knots, {})

L.way("crown", "I 2A 2B 2C 2D 2E 2F 2G 2H 3A 3B 3C 3D 3E 3F 3G 3H")
L.way("high crown", "I 2A 5A 5B 5C 5D 5E 5F 5G 5H 5I 5J 5K 5L 5M 5N 5O 5P 5Q 5R")
L.way("highest light", "5C 5D 5S 5T 5U")
L.way("light by the moon", "5H 5I 5V 5W 5X")
L.way("found early", "H P L M")
L.way("back up", "M L P H I")
L.way("short way home", "3R 3I 3J 3K 3L 3M 3N 3O 3P 2I 2J 2K 2L 2M 2N 2O J K L M")
L.way("somebody's seat", "5O 5P 5Y")
for _, up in ipairs({ "2C 5C", "2F 5D", "2H 5F", "3B 5H", "3D 5J", "4B 5N", "4C 5O" }) do L.way("back up to the high crown", up) end

-- the walls the cling is for can't be jumped, and can be climbed: from a place where the frog stands to another in the same pane
local function reaches(id, c, r, c2, r2, cling)
  local p = L.grid[id]
  local function cell(x, y) return (p.gy * 20 + y + 100) * 2000 + p.gx * 30 + x + 600 end -- as tests/walk.lua numbers them
  local _, stood = L.walk(cell(c, r), {}, { only = { [id] = true }, up = 6, across = 9, cling = cling })
  return stood[cell(c2, r2)]
end
for name, w in pairs({ ["the pillar in S"] = { "S", 5, 13, 22, 13 }, ["the way out of O"] = { "O", 10, 16, 28, 6 } }) do
  local id, c, r, c2, r2 = unpack(w)
  assert(not reaches(id, c, r, c2, r2), name .. " can be jumped")
  assert(reaches(id, c, r, c2, r2, true), name .. " can't be climbed")
end
for _, p in ipairs(L.layout.panes) do
  if table.concat(p.rows):find("J") then -- an optional boss: a lantern within two panes of him
    local near
    for _, q in ipairs(L.layout.panes) do near = near or math.abs(q.gx - p.gx) + math.abs(q.gy - p.gy) <= 2 and table.concat(q.rows):find("S") end
    assert(near, "no shrine near the tied door of " .. p.id)
  end
end

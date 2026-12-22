-- Walks the Flagmead (maps/meadow/layout.lua): everything but the pool and what her light is for can be reached, the three lights
-- open the pool in any order, what her light is for stays shut, each way in DESIGN.md works, and nowhere is the frog stuck.
-- shortcut: jumps are counted in cells, 5 up and a gap of 10 (double jump and dash), not played; the hard ways need playtesting.
local L = require("tests.walk")("maps/meadow/layout.lua", { up = 5, across = 11, air = 2, cling = true })
local FAR = { up = 9, across = 19 } -- the most the double jump and the dash can do
local LATER = { S1 = true, S2 = true, C = true } -- behind the buds

for _, p in ipairs(L.layout.panes) do -- shut where there is nothing beyond, but for the open sky and the water
  for r, row in ipairs(p.rows) do assert(not row:find("[12]"), p.id .. ": something only marked in row " .. r - 1) end
  local X, Y = p.gx * 30, p.gy * 20
  local function shut(dx, dy)
    if L.grid[p.gx + dx .. "," .. p.gy + dy] then return end
    for i = 0, (dx ~= 0 and 20 or 30) - 1 do
      local x, y = X + (dx == 0 and i or dx > 0 and 29 or 0), Y + (dy == 0 and i or dy > 0 and 19 or 0)
      assert(L.at(x, y) == "#", ("%s: open to nothing at %d, %d"):format(p.id, x - X, y - Y))
    end
  end
  if not p.openTop then shut(-1, 0) shut(1, 0) shut(0, -1) end
  if p.dry then shut(0, 1) end
end

local OPEN, LIT = { ["5"] = true }, { ["5"] = true, ["|"] = true } -- the lights free; and the buds open too
local function sealed(spots) for _, k in ipairs(spots) do if L.owner(k) == "X" and (k % 2000 - 600) % 30 > 13 then return false end end return true end

local spots, stood = L.walk(L.start, {})
local before, untied = L.panesOf(spots), L.panesOf((L.walk(L.start, OPEN)))
local far, all = L.walk(L.start, OPEN, FAR), L.panesOf((L.walk(L.start, LIT)))
local farPanes = L.panesOf(far)
for _, p in ipairs(L.layout.panes) do
  local id = p.id
  assert((before[id] or false) == not (LATER[id] or id == "B"), id .. (before[id] and " is open too early" or " can't be reached"))
  assert(untied[id] or LATER[id], id .. " can't be reached once the lights are free")
  assert(not (LATER[id] and farPanes[id]), id .. " can be got into without her light")
  assert(all[id], id .. " can't be reached with her light")
end
assert(not L.panesOf((L.walk(L.start, {}, FAR))).B, "the pool can be got into")
assert(sealed(far) and not sealed((L.walk(L.start, LIT))), "the way on is wrong")

local lights, at = L.knots(stood), {}
for _, k in ipairs(lights) do at[L.owner(k)] = true end
assert(#lights == 3 and L.layout.knots == 3 and at.V6 and at.W6 and at.U10, "the frog gets to " .. #lights .. " lights")
table.insert(lights, L.start)
L.neverStuck(spots, lights, {}) -- from anywhere to each light and back: so in any order

for name, way in pairs({
  turf = "A F3 F4 H O P F5 F6 F7 F8 M12 M13 V6",
  heads = "A M3 M4 M5 M6 M7 M8 M9 M10 M11 M12 M13 V6",
  ["thin way"] = "A M3 M4 M5 M6 M7 M8 V1 V2 V3 V4 V5 V6",
  ["lark's road"] = "A M3 L1 L2 L3 L4 L5 V1 V2 V3 V4 V5 V6",
  bank = "A F2 F1 W1 W3 W6",
  ["black lane"] = "A D1 W5 W4 W7 W6",
  ["her side"] = "A F3 F4 H D4 R3 U1 U9 U10",
  well = "A F3 F4 D3 R2 R9 U8 U9 U10",
  underneath = "A D1 D2 D3 D4 R3 U1 U2 U3 U11 U10",
  ["dry warren"] = "U10 U11 U12 U4 U5 U6 R10 R7 D7 F8",
  ["low road"] = "W6 W7 W4 W5 R1 R8 U7 U8 U9 U10",
  gatherer = "A F2 M2 Y2 Y1",
  dancer = "W5 Q W7",
  runner = "F9 D8 N1 N",
  shed = "R10 R11 K",
}) do L.way(name, way, {}) end
-- her way out: from the pool to the reeds
L.way("out", "B S1 S2 D5 D6 D7 F8 F9 X", LIT)
L.way("home", "B S1 P O H", LIT)
L.way("voice", "D8 C", LIT)

-- Walks the Tangle (maps/tangle/layout.lua): every way gets where it should, the web stays shut until the three knots can be cut,
-- what the dash is for stays shut after that, and nowhere is the frog stuck.
local L = require("tests.walk")("maps/tangle/layout.lua", { up = 5, across = 8, air = 2, cling = true }) -- a gap of seven
local COLS, ROWS = 30, 20

-- shut where there is nothing beyond, but for the open tops and the water
for _, p in ipairs(L.layout.panes) do
  local X, Y = p.gx * COLS, p.gy * ROWS
  local function shut(dx, dy, what)
    if L.grid[p.gx + dx .. "," .. p.gy + dy] then return end
    for i = 0, (dx ~= 0 and ROWS or COLS) - 1 do
      local x, y = X + (dx == 0 and i or dx > 0 and COLS - 1 or 0), Y + (dy == 0 and i or dy > 0 and ROWS - 1 or 0)
      assert(L.at(x, y) == "#", ("%s: %s open to nothing at %d"):format(p.id, what, i))
    end
  end
  if not p.openTop then shut(-1, 0, "left") shut(1, 0, "right") shut(0, -1, "ceiling") end
  if p.dry then shut(0, 1, "floor") end
  for r, row in ipairs(p.rows) do assert(not row:find("[123]"), ("%s: something still to be made in row %d"):format(p.id, r - 1)) end
end

local spots, stood = L.walk(L.start, {})
local before = L.panesOf(spots)
local untied = L.panesOf((L.walk(L.start, { ["5"] = true })))
local after = L.panesOf((L.walk(L.start, { ["5"] = true, ["|"] = true })))
local DASH = { X = true, S1 = true, S2 = true, E10 = true, M = true } -- what is kept for the dash
for _, p in ipairs(L.layout.panes) do
  local early = not DASH[p.id] and p.id ~= "B"
  assert((before[p.id] or false) == early, p.id .. (early and " can't be reached" or " is open too early"))
  assert((untied[p.id] or false) == not DASH[p.id], p.id .. " is wrong once the knots are cut")
  assert(after[p.id], p.id .. " can't be reached with the dash")
end
local knots = L.knots(stood)
assert(#knots == 3 and L.layout.knots == 3, "the frog gets to " .. #knots .. " of the three knots")
L.neverStuck(spots, { L.start }, {}) -- and from the start it gets to all of them

-- the ways, from DESIGN.md: each works on its own, in no other pane
for name, way in pairs({
  air = "A K1 K3 K4 K5 K6 K7 K8 K14", thin = "A K1 K3 K9 K10 K11 K12 K13 K14",
  water = "A T1 T2 T3 E1 E6 E7 E8 U1 U2 U3 U9 U15", fall = "A K1 K3 K4 K5 K6 K7 K8 F1 F2 F3 F4 U3 U9 U15",
  slip = "A T1 T2 E2 E3 E4 E5 D2 E9 U5 U11 U12 U13 U14 U15",
  thread = "A H W1 W2 W3 W4 W8 R1 R3 R4 R5 G12 G11 G10 G9 G8 G7", hall = "A H W1 W2 W3 W4 W8 R1 R3 G6 G5 G4 G7",
  bush = "A H W1 W2 W3 N1 N2 N3 N4 N6 G1 G4 G7",
  throat = "A H W1 C1 C2 D1", tops = "A T1 T2 E2 E3 E4 E5 D2", maze = "A H W1 W2 W6 W7 R2 D1",
}) do L.way(name, way) end

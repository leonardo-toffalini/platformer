-- Walks the Rushes (maps/reeds/layout.lua): every way gets where it should, the nest's door stays shut until the
-- wrapped lights are torn open, what needs the breath stays shut after that, the bosses are really hidden, and nowhere is the frog stuck.
-- What is assumed: 5 cells up, 7 across with the double jump, 10 where a way is said to need the dash, and that any stem can be clung to.
-- shortcut: jumps are counted in cells and never touch thorns; how hard a way feels needs playing.
local PATH, Walk = "maps/reeds/layout.lua", require("tests.walk")
local REACH = { up = 5, across = 7, cling = true }
local L = Walk(PATH, REACH)
local COLS, ROWS = 30, 20

-- shut where there is nothing beyond, but for the open tops and the water; and wood meets wood where two panes meet
for _, p in ipairs(L.layout.panes) do
  local X, Y = p.gx * COLS, p.gy * ROWS
  local function edge(dx, dy, what)
    local q = L.grid[p.gx + dx .. "," .. p.gy + dy]
    for i = 0, (dx ~= 0 and ROWS or COLS) - 1 do
      local x, y = X + (dx == 0 and i or dx > 0 and COLS - 1 or 0), Y + (dy == 0 and i or dy > 0 and ROWS - 1 or 0)
      local here, there = L.at(x, y), q and L.at(x + dx, y + dy) or "#"
      assert(here == "#" or here == "7" or here == "|" or here == "5" or there ~= "#", ("%s: %s open to nothing at %d"):format(p.id, what, i))
    end
  end
  for _, s in ipairs({ { -1, 0, "left" }, { 1, 0, "right" }, { 0, -1, "ceiling" }, { 0, 1, "floor" } }) do
    if L.grid[p.gx + s[1] .. "," .. p.gy + s[2]] or not p.openTop and s[2] ~= 1 or p.dry then edge(s[1], s[2], s[3]) end
  end
end

-- no place is kept any more for a mob (1) or an obstacle (2)
for _, p in ipairs(L.layout.panes) do for _, row in ipairs(p.rows) do assert(not row:find("[12]"), p.id .. ": a mark that nothing stands in for") end end

local DOOR, BREATH = { ["5"] = true }, { ["5"] = true, ["|"] = true }
local AFTER = { R = true, U1 = true, U2 = true, U3 = true, U4 = true, U5 = true, U6 = true, U7 = true, X = true, V = true }
local spots, stood = L.walk(L.start, {})
local before, open, after = L.panesOf(spots), L.panesOf(L.walk(L.start, DOOR)), L.panesOf(L.walk(L.start, BREATH))
for _, p in ipairs(L.layout.panes) do
  local early = not AFTER[p.id] and p.id ~= "B"
  assert((before[p.id] or false) == early, p.id .. (early and " can't be reached" or " is open too early"))
  assert((open[p.id] or false) == not AFTER[p.id], p.id .. " is wrong once the door is open")
  assert(after[p.id], p.id .. " can't be reached with the breath")
end

-- the six wrapped lights, none of them behind another: any five, in any order
local lights = L.knots(stood)
assert(#lights == 6 and L.layout.knots == 5, "the frog gets to " .. #lights .. " of the six wrapped lights")

-- with every false stem taken for wood: the hidden places are hidden, and nobody has to find one to finish
do
  local real = dofile
  dofile = function(path)
    local layout = real(path)
    for _, p in ipairs(layout.panes) do for r, row in ipairs(p.rows) do p.rows[r] = row:gsub("7", "#") end end
    return layout
  end
  local ok, S = pcall(Walk, PATH, REACH)
  dofile = real
  assert(ok, S)
  local got, at = S.walk(S.start, BREATH)
  local plain = S.panesOf(got)
  for _, p in ipairs(S.layout.panes) do
    local hidden = ({ K4 = true, T8 = true, H1 = true, W14 = true, W1 = true, V = true })[p.id]
    assert((plain[p.id] or false) == not hidden, p.id .. (hidden and " is not hidden" or " needs a false stem"))
  end
  assert(#S.knots(at) == 5, "five of the wrapped lights must do without a false stem")
end

-- the ways, from DESIGN.md: each works on its own, in no other pane
for name, ids in pairs({
  ["cellar floor"] = "A K2 K3 K5 K7 K6 W1", ["bank's foot"] = "A K2 K3 K5 K7 W2 W1",
  roof = "A K1 T1 T2 T3 C1 C2 N1 N2 N3 N4", ["side door"] = "A K1 T1 T2 T3 C1 C2 C3 C4 C6 C8 C10 N4", neck = "W6 W7 N5 N4",
  ["over the stand"] = "A K1 T1 T2 H2 H3 T3 C1", lantern = "A K2 K3 T4 T5 T6 C5", dive = "K7 T10 T11 T12 W5",
  stalk = "C4 L1 L2 L3 O1 H7",
  ["inside the stalk"] = "O1 O2 O4 O6 O8", ["outside the stalk"] = "O1 O3 O5 O7 O8",
  ["straight down"] = "C4 L1 L4 L7 L10 W10 W11", ["the leaning stem"] = "L3 L6 L5 L8 L7 L10 W10 W11",
  high = "K1 T1 T2 T3 C1 C2 C3 C4 L1 L2 L3 O1", water = "W2 W3 W4 W5 W6 W7 W8 W9 W10 W11 W12 W13", ["home from the stalk"] = "O8 O7 L12 L11 L10 C10 N4 N3",
  rail = "K5 K4", bittern = "T7 T8", ["bittern from behind"] = "T9 T8", guest = "T2 H2 H1", pike = "W13 W14",
}) do L.way(name, ids) end
L.way("heads", "C4 L1 H4 H5 H6 H7", {}, { across = 10 })
L.way("way out", "N3 B N5 W7 U1 U2 U3 U4 U5 U6 U7 X", BREATH)
L.way("usurper", "U2 V", BREATH)

L.neverStuck(spots, { L.start }, {})
L.neverStuck((L.walk(L.start, BREATH)), { L.start }, BREATH)

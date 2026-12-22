-- Walks the Tangle's draft (maps/tangle/layout.lua): every way gets where it should, the web stays shut until the three knots
-- can be cut, what the dash is for stays shut after that, and nowhere is the frog stuck.
-- shortcut: jumps are counted in cells (5 up, 7 across, thorns never touched), not played; the hard ways need playtesting.
local Thorns = require("libs.thorns")
local layout = dofile("maps/tangle/layout.lua")
local COLS, ROWS, UP, ACROSS = 30, 20, 5, 7

local grid, start = {}, nil
for _, p in ipairs(layout.panes) do
  grid[p.gx .. "," .. p.gy] = p
  assert(#p.rows == ROWS, p.id .. ": rows")
  for r, row in ipairs(p.rows) do
    assert(#row == COLS, ("%s: row %d is %d wide"):format(p.id, r - 1, #row))
    if row:find("P") then start = { p.gx * COLS + row:find("P") - 1, p.gy * ROWS + r - 1 } end
  end
end
local function paneAt(x, y) return grid[math.floor(x / COLS) .. "," .. math.floor(y / ROWS)] end
local function at(x, y)
  local p = paneAt(x, y)
  if p then return p.rows[y % ROWS + 1]:sub(x % COLS + 1, x % COLS + 1), p end
  local below = grid[math.floor(x / COLS) .. "," .. math.floor(y / ROWS) + 1] -- jumping off the top of the screen
  if below and below.openTop and y % ROWS >= ROWS - UP and below.rows[1]:sub(x % COLS + 1, x % COLS + 1) ~= "#" then return "sky", below end
end

-- shut where there is nothing beyond, but for the open tops and the water
for _, p in ipairs(layout.panes) do
  local X, Y = p.gx * COLS, p.gy * ROWS
  local function shut(dx, dy, what)
    if grid[p.gx + dx .. "," .. p.gy + dy] then return end
    for i = 0, (dx ~= 0 and ROWS or COLS) - 1 do
      local x, y = X + (dx == 0 and i or dx > 0 and COLS - 1 or 0), Y + (dy == 0 and i or dy > 0 and ROWS - 1 or 0)
      assert(at(x, y) == "#", ("%s: %s open to nothing at %d"):format(p.id, what, i))
    end
  end
  if not p.openTop then shut(-1, 0, "left") shut(1, 0, "right") shut(0, -1, "ceiling")
  else assert(not grid[p.gx .. "," .. p.gy - 1], p.id .. ": an open top under another pane") end
  if p.dry then shut(0, 1, "floor") end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do -- every thorn grows from something
    local ch = at(X + c, Y + r)
    local d, n = Thorns.DIR[ch], 1
    if d then
      while at(X + c + d[1] * n, Y + r + d[2] * n) == ch do n = n + 1 end
      assert(at(X + c + d[1] * n, Y + r + d[2] * n) == "#", ("%s: thorn in the air at %d,%d"):format(p.id, c, r))
    end
  end end
end

-- everywhere the frog can stand or cling, from x, y. can: what is out of its way ("|" silk, "5" the web's doors).
-- only: the panes it may go through. found(x, y): stop there
local cells = {} -- "#", "=", "." or a door for each cell; nil where the frog can't be: thorns, water, past the edge
for _, p in ipairs(layout.panes) do
  local X, Y = p.gx * COLS, p.gy * ROWS
  for r = p.openTop and -UP or 0, ROWS - 1 do for c = 0, COLS - 1 do
    local ch = at(X + c, Y + r)
    local wet = r >= layout.water and not p.dry and not grid[p.gx .. "," .. p.gy + 1]
    if ch and not Thorns.is(ch) and (ch == "#" or not wet) then
      cells[(Y + r + UP) * 1000 + X + c] = (ch == "#" or ch == "=" or ch == "|" or ch == "5" or ch == "sky") and ch or "."
    end
  end end
end
local function walk(x0, y0, can, only, found)
  local best, spots, stood, queue, head = {}, {}, {}, {}, 1
  local function hold(k) local ch = cells[k] return ch == "#" or ((ch == "|" or ch == "5") and not can[ch]) end
  local function go(k, up, across)
    local ch = cells[k]
    if up > UP or across > ACROSS or not ch or hold(k) then return end
    if only and ch ~= "sky" and not only[paneAt(k % 1000, math.floor(k / 1000) - UP).id] then return end
    if ch ~= "sky" and (hold(k + 1000) or cells[k + 1000] == "=" or hold(k - 1) or hold(k + 1)) then
      up, across = 0, 0
      if not stood[k] then
        stood[k] = true
        spots[#spots + 1] = k
        if found and found(k) then return true end
      end
    end
    for u = 0, up do local a = best[k * 10 + u] if a and a <= across then return end end -- been here with more to spare
    best[k * 10 + up] = across
    queue[#queue + 1] = { k, up, across }
  end
  if go((y0 + UP) * 1000 + x0, 0, 0) then return true end
  while queue[head] do
    local k, up, across = unpack(queue[head])
    head = head + 1
    if go(k - 1000, up + 1, across) or go(k - 1, up, across + 1) or go(k + 1, up, across + 1) or go(k + 1000, up, across) then return true end
  end
  return not found and spots, stood
end
local function panesOf(spots)
  local ids = {}
  for _, k in ipairs(spots) do ids[paneAt(k % 1000, math.floor(k / 1000) - UP).id] = true end
  return ids
end

local spots, stood = walk(start[1], start[2], {})
local before = panesOf(spots)
local untied = panesOf(walk(start[1], start[2], { ["5"] = true }))
local after = panesOf(walk(start[1], start[2], { ["5"] = true, ["|"] = true }))
local shut = { X = true, S1 = true, S2 = true, E10 = true, M = true } -- what is kept for the dash
for _, p in ipairs(layout.panes) do
  local early = not shut[p.id] and p.id ~= "B"
  assert((before[p.id] or false) == early, p.id .. (early and " can't be reached" or " is open too early"))
  assert((untied[p.id] or false) == not shut[p.id], p.id .. " is wrong once the knots are cut")
  assert(after[p.id], p.id .. " can't be reached with the dash")
end
local knots = 0
for k in pairs(stood) do
  local x, y = k % 1000, math.floor(k / 1000) - UP
  if at(x, y) == "6" then knots = knots + 1 end
end
assert(knots == 3, "the frog gets to " .. knots .. " of the three knots")

-- the ways, from DESIGN.md: each works on its own, in no other pane
for name, way in pairs({
  air = "A K1 K3 K4 K5 K6 K7 K8 K14", thin = "A K1 K3 K9 K10 K11 K12 K13 K14",
  water = "A T1 T2 T3 E1 E6 E7 E8 U1 U2 U3 U9 U15", fall = "A K1 K3 K4 K5 K6 K7 K8 F1 F2 F3 F4 U3 U9 U15",
  slip = "A T1 T2 E2 E3 E4 E5 D2 E9 U5 U11 U12 U13 U14 U15",
  thread = "A H W1 W2 W3 W4 W8 R1 R3 R4 R5 G12 G11 G10 G9 G8 G7", hall = "A H W1 W2 W3 W4 W8 R1 R3 G6 G5 G4 G7",
  bush = "A H W1 W2 W3 N1 N2 N3 N4 N6 G1 G4 G7",
  throat = "A H W1 C1 C2 D1", tops = "A T1 T2 E2 E3 E4 E5 D2", maze = "A H W1 W2 W6 W7 R2 D1",
}) do
  local only, last = {}, nil
  for id in way:gmatch("%S+") do only[id], last = true, id end
  assert(panesOf(walk(start[1], start[2], {}, only))[last], "the way called " .. name .. " doesn't get to " .. last)
end

-- from everywhere it can get to, the frog can get back to the start
local good, left = { [(start[2] + UP) * 1000 + start[1]] = true }, spots
repeat
  local stuck = {}
  for _, k in ipairs(left) do
    if walk(k % 1000, math.floor(k / 1000) - UP, {}, nil, function(j) return good[j] end) == true then good[k] = true
    else stuck[#stuck + 1] = k end
  end
  local done = #stuck == 0 or #stuck == #left
  left = stuck
until done
if left[1] then
  local x, y = left[1] % 1000, math.floor(left[1] / 1000) - UP
  error(("stuck in %s at column %d, row %d"):format(paneAt(x, y).id, x % COLS, y % ROWS))
end

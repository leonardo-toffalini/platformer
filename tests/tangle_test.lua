-- Walks the Tangle's draft (maps/tangle/layout.lua): the ways through meet at the panes' edges, every route gets to the
-- guardians, what the dash is for stays shut, and nowhere is the frog stuck.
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
  local below = y < 0 and grid[math.floor(x / COLS) .. ",0"]
  if below and below.openTop and below.rows[1]:sub(x % COLS + 1, x % COLS + 1) ~= "#" then return "sky", below end
end

-- the edges: open on both sides or on neither, and shut where there is nothing beyond (but the open tops and the water)
for _, p in ipairs(layout.panes) do
  local X, Y = p.gx * COLS, p.gy * ROWS
  for i = 0, ROWS - 1 do
    for _, e in ipairs({ { X, X - 1 }, { X + COLS - 1, X + COLS } }) do
      local a, b = at(e[1], Y + i), at(e[2], Y + i) or (p.openTop and at(e[1], Y + i)) or "#"
      assert((a == "#") == (b == "#"), ("%s: side open to nothing at row %d"):format(p.id, i))
    end
  end
  for i = 0, COLS - 1 do
    local wet = not p.dry and not grid[p.gx .. "," .. p.gy + 1]
    local a, b = at(X + i, Y + ROWS - 1), at(X + i, Y + ROWS) or (wet and at(X + i, Y + ROWS - 1)) or "#"
    assert((a == "#") == (b == "#"), ("%s: floor open to nothing at column %d"):format(p.id, i))
    if not p.openTop then
      a, b = at(X + i, Y), at(X + i, Y - 1) or "#"
      assert((a == "#") == (b == "#"), ("%s: ceiling open to nothing at column %d"):format(p.id, i))
    end
  end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do -- every thorn grows from something
    local ch = at(X + c, Y + r)
    local d, n = Thorns.DIR[ch], 1
    if d then
      while at(X + c + d[1] * n, Y + r + d[2] * n) == ch do n = n + 1 end
      assert(at(X + c + d[1] * n, Y + r + d[2] * n) == "#", ("%s: thorn in the air at %d,%d"):format(p.id, c, r))
    end
  end end
end

-- everywhere the frog can stand or cling, from x, y. dash: silk is torn. only: the panes it may go through.
-- found(x, y): stop there
local function walk(x0, y0, dash, only, found)
  local function free(x, y)
    if y < -UP then return false end
    local ch, p = at(x, y)
    if not ch or ch == "#" or Thorns.is(ch) or (ch == "|" and not dash) or (only and not only[p.id]) then return false end
    return y < 0 or p.dry or grid[p.gx .. "," .. p.gy + 1] or y % ROWS < layout.water
  end
  local function hold(x, y)
    local ch = at(x, y)
    return ch == "#" or (ch == "|" and not dash)
  end
  local seen, spots, queue, head = {}, {}, {}, 1
  local function go(x, y, up, across)
    if up > UP or across > ACROSS or not free(x, y) then return end
    local spot = y >= 0 and (hold(x, y + 1) or at(x, y + 1) == "=" or hold(x - 1, y) or hold(x + 1, y))
    if spot then up, across = 0, 0 end
    local k = ((y + UP) * 1000 + x) * 100 + up * 10 + across
    if seen[k] then return end
    seen[k] = true
    if spot then
      spots[#spots + 1] = { x, y }
      if found and found(x, y) then return true end
    end
    queue[#queue + 1] = { x, y, up, across }
  end
  if go(x0, y0, 0, 0) then return true end
  while queue[head] do
    local q = queue[head]
    head = head + 1
    local x, y, up, across = q[1], q[2], q[3], q[4]
    if go(x, y - 1, up + 1, across) or go(x - 1, y, up, across + 1) or go(x + 1, y, up, across + 1) or go(x, y + 1, up, across) then return true end
  end
  return not found and spots
end
local function panesOf(spots)
  local ids = {}
  for _, s in ipairs(spots) do ids[paneAt(s[1], s[2]).id] = true end
  return ids
end

local spots = walk(start[1], start[2])
local before, after = panesOf(spots), panesOf(walk(start[1], start[2], true))
local shut = { X = true, S1 = true, S2 = true, E10 = true }
for _, p in ipairs(layout.panes) do
  assert((before[p.id] or false) == not shut[p.id], p.id .. (shut[p.id] and " is open without the dash" or " can't be reached"))
  assert(after[p.id], p.id .. " can't be reached with the dash")
end

-- the four ways to the guardians, from DESIGN.md: each works on its own, in no other pane
for name, way in pairs({
  thread = "A H W1 W2 W3 W4 W8 R1 R3 R4 R5 D1 B", throat = "A H W1 C1 C2 D1 B",
  tops = "A T1 T2 E2 E3 E4 E5 D2 B", lee = "A T1 T2 T3 E1 E6 E7 E8 E9 D2 B",
}) do
  local only = {}
  for id in way:gmatch("%S+") do only[id] = true end
  assert(panesOf(walk(start[1], start[2], false, only)).B, "the way called " .. name .. " doesn't get to the guardians")
end

-- from everywhere it can get to, the frog can get back to the start
local good, left = { [start[2] * 1000 + start[1]] = true }, spots
repeat
  local stuck = {}
  for _, s in ipairs(left) do
    if walk(s[1], s[2], false, nil, function(x, y) return good[y * 1000 + x] end) == true then good[s[2] * 1000 + s[1]] = true
    else stuck[#stuck + 1] = s end
  end
  local done = #stuck == 0 or #stuck == #left
  left = stuck
until done
if left[1] then
  local s = left[1]
  error(("stuck in %s at column %d, row %d"):format(paneAt(s[1], s[2]).id, s[1] % COLS, s[2] % ROWS))
end

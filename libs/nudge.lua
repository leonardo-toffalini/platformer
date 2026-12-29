-- Things that stand off the squares. The layout keeps a letter in the nearest cell for each, and `nudges` of its pane says how far
-- from there it is: { column, row, right, down } each, in screen pixels (32 to a cell), so that a ledge can hang at any height and
-- a jump be a little further than another. Wood and thorns stay on the squares.
-- What is several cells wide is named by its leftmost (and topmost) cell. A ledge named so also ends the ledge to its left.
-- What stands on a ledge goes with it, and can be nudged sideways on it. Everything that only asks what is near (the map, the plants, the
-- level tests) goes on reading the letters, which are never more than half a cell off. Pure Lua, so that tests can use it.
local Nudge = {}

local COLS = 30
Nudge.HALF = 16

-- which letters can be, and how: "any" way, or only to the "side", as they stand on something
local HOW = {}
for ch in ("=aeupbnNO89FU*AjI!cL/"):gmatch(".") do HOW[ch] = "any" end
for ch in ("ltMdEHTmorfwgkhBzQGRSPsD1234;?:"):gmatch(".") do HOW[ch] = "side" end
Nudge.HOW = HOW
local BIG = {} -- those with several cells to one of them
for ch in ("laeupbnNtdM89"):gmatch(".") do BIG[ch] = true end

-- the nudges of a pane by the number of their cell, from its list in the layout; nil if there are none
function Nudge.read(list)
  if not list or not list[1] then return nil end
  local map = {}
  for _, n in ipairs(list) do map[n[2] * COLS + n[1]] = { n[3], n[4] } end
  return map
end

-- cells: by row and column from 0
local function letter(cells, c, r) return cells[r] and cells[r][c] end

-- whether a new ledge starts at a "=", or just the next cell of one
local function starts(cells, map, c, r) return letter(cells, c - 1, r) ~= "=" or map ~= nil and map[r * COLS + c] ~= nil end
Nudge.starts = starts

-- how far what is in a cell is from it, right and down
function Nudge.at(cells, map, c, r)
  if not map then return 0, 0 end
  local ch = letter(cells, c, r)
  local how = HOW[ch]
  if not how then return 0, 0 end
  local c0, r0 = c, r
  if ch == "=" then while not starts(cells, map, c0, r) do c0 = c0 - 1 end
  elseif BIG[ch] then
    while letter(cells, c0 - 1, r) == ch and not map[r * COLS + c0] do c0 = c0 - 1 end
    while letter(cells, c0, r0 - 1) == ch and not map[r0 * COLS + c0] do r0 = r0 - 1 end
    if not map[r0 * COLS + c0] then c0, r0 = c, r end
  end
  local own = map[r0 * COLS + c0]
  local dx, dy = own and own[1] or 0, own and own[2] or 0
  if how == "side" and letter(cells, c, r + 1) == "=" then
    local x, y = Nudge.at(cells, map, c, r + 1)
    dx, dy = dx + x, dy + y
  end
  return dx, dy
end

-- the ledges of a pane, row by row: { c0, c1, r, dx, dy }
function Nudge.ledges(cells, map)
  local list = {}
  for r = 0, 19 do
    local last
    for c = 0, COLS - 1 do
      if letter(cells, c, r) ~= "=" then last = nil
      elseif last and not starts(cells, map, c, r) then last.c1 = c
      else
        last = { c0 = c, c1 = c, r = r }
        last.dx, last.dy = Nudge.at(cells, map, c, r)
        list[#list + 1] = last
      end
    end
  end
  return list
end

return Nudge

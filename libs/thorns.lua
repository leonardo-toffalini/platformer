-- Emberthorn grows out of the ground beside it: ^ from the ground below, v from above, > from a wall on its left and
-- < from a wall on its right. Cells of the same kind stacked away from that ground grow one bramble whose spikes
-- reach that many cells. Shared by libs/room.lua (where they hurt) and libs/terrain.lua (painting them), so the two always agree.
local Thorns = {}

local TS = 16
Thorns.REACH = 9 -- art pixels a one-cell bramble reaches out from its ground; each cell more adds a whole cell

-- toward the ground each kind grows from
Thorns.DIR = { ["^"] = { 0, 1 }, v = { 0, -1 }, [">"] = { -1, 0 }, ["<"] = { 1, 0 } }

function Thorns.is(ch) return Thorns.DIR[ch] ~= nil end

-- The brambles among cells c0..c1, r0..r1, at(c, r) giving a cell (nil or anything else past the edges):
-- { ch, c, r = its first cell on the ground, len = cells along the ground, n = cells tall }
function Thorns.find(at, c0, c1, r0, r1)
  local out = {}
  for ch, d in pairs(Thorns.DIR) do
    local ax, ay = d[2] ~= 0 and 1 or 0, d[1] ~= 0 and 1 or 0 -- one cell along the ground
    local function height(c, r)
      if at(c, r) ~= ch or at(c + d[1], r + d[2]) == ch then return 0 end -- not on the ground
      local n = 1
      while at(c - d[1] * n, r - d[2] * n) == ch do n = n + 1 end
      return n
    end
    for r = r0, r1 do for c = c0, c1 do
      local n = height(c, r)
      if n > 0 and (height(c - ax, r - ay) ~= n or c - ax < c0 or r - ay < r0) then
        local len = 1
        while c + ax * len <= c1 and r + ay * len <= r1 and height(c + ax * len, r + ay * len) == n do len = len + 1 end
        out[#out + 1] = { ch = ch, c = c, r = r, len = len, n = n }
      end
    end end
  end
  table.sort(out, function(a, b) if a.r ~= b.r then return a.r < b.r end if a.c ~= b.c then return a.c < b.c end return a.ch < b.ch end)
  return out
end

-- where a bramble hurts, in art pixels: from its ground out as far as it reaches
function Thorns.box(b)
  local reach, along = (b.n - 1) * TS + Thorns.REACH, b.len * TS
  if b.ch == "^" then return b.c * TS, (b.r + 1) * TS - reach, along, reach end
  if b.ch == "v" then return b.c * TS, b.r * TS, along, reach end
  if b.ch == ">" then return b.c * TS, b.r * TS, reach, along end
  return (b.c + 1) * TS - reach, b.r * TS, reach, along -- "<"
end

-- maps (u along the ground from the bramble's start, v out from the ground) to art pixels
function Thorns.frame(b)
  local c0, r0 = b.c * TS, b.r * TS
  if b.ch == "^" then return function(u, v) return c0 + u, r0 + TS - v end end
  if b.ch == "v" then return function(u, v) return c0 + u, r0 + v end end
  if b.ch == ">" then return function(u, v) return c0 + v, r0 + u end end
  return function(u, v) return c0 + TS - v, r0 + u end -- "<"
end

return Thorns

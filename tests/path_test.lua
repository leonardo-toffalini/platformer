-- The leaps of the swept way (the Hollow's main path): each is asked for with some care, and each can be done. The real frog runs at the edge and
-- presses jump at every moment there is; how many of those moments, 60 to a second, get it across is how hard the leap is.
-- Shelves are looked up where they are now, so they can be moved in the editor; this says when a leap has become impossible, or nothing at all.
-- shortcut: nothing that moves is there, and what swings, folds or shuts stands still where it hangs. How it feels needs playing.
love.math.noise = function() return 0.5 end
local F = require("tests.fight")
F.begin()
local room = require("libs.room").new("maps/hollow/layout.lua")
local C, PW, PH = 32, 960, 640
local NONE = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end }

local function overlaps(p, s) return p.x + p.w > s.x and p.x < s.x + s.w and p.y + p.h > s.y and p.y < s.y + s.h end

-- all there is to stand on and to be stung by in a pane and those around it, in its pixels
local function around(p)
  local solids, thorns = {}, {}
  for dx = -1, 1 do for dy = -1, 1 do
    local q = room:neighbour(p, dx, dy)
    if q then
      local function add(list, s, oneway, h) list[#list + 1] = { x = s.x + dx * PW, y = s.y + dy * PH, w = s.w, h = h or s.h, oneway = oneway } end
      for _, s in ipairs(q.solids) do add(solids, s) end
      for _, s in ipairs(q.oneways) do add(solids, s, true) end
      for _, o in ipairs(q.moverSpots) do if ("enNb"):find(o.ch) then add(solids, o, true, 12) end end
      for _, s in ipairs(q.hazards) do add(thorns, s) end
    end
  end end
  return solids, thorns
end

-- what is stood on nearest to a cell, on its top, as far as no thorns grow on it: from, to, y
local function footing(solids, thorns, c, r, where)
  local best, least = nil, 2 * C
  for _, s in ipairs(solids) do
    local d = math.max(s.x - (c + 0.5) * C, (c + 0.5) * C - s.x - s.w, 0) + math.abs(s.y - r * C)
    if d < least then best, least = s, d end
  end
  assert(best, where .. ": there is nothing to stand on any more")
  local x0, x1, x = best.x, best.x + best.w, (c + 0.5) * C
  for _, s in ipairs(thorns) do
    if s.y < best.y and s.y + s.h >= best.y then
      if s.x + s.w <= x then x0 = math.max(x0, s.x + s.w) elseif s.x >= x then x1 = math.min(x1, s.x) end
    end
  end
  return x0, x1, best.y
end

local function leap(id, from, to)
  local where = ("%s, from %d, %d to %d, %d"):format(id, from[1], from[2], to[1], to[2])
  local solids, thorns = around(room:findPane(id))
  local ax0, ax1, ay = footing(solids, thorns, from[1], from[2], where)
  local bx0, bx1, by = footing(solids, thorns, to[1], to[2], where)
  local dir = bx0 + bx1 > ax0 + ax1 and 1 or -1
  local edge = dir == 1 and ax1 - 2 or ax0 - 24 -- the last place with a foot on it
  local goal = dir == 1 and math.min(bx0 + 8, bx1 - 26) or math.max(bx1 - 34, bx0)
  local function across(early) -- frames before the edge; after it, minus
    local p = F.frog(edge - dir * math.max(early, 0) * 260 / 60, ay - 28, {})
    p.grounded, p.vx = true, dir * 260
    local f = { frog = p, solids = solids, t = 0, boss = NONE }
    for n = 0, 120 do
      F.step(f, function(_, h)
        local past = (p.x - goal) * dir
        h.x = past > 6 and -dir or past < 0 and dir or 0
        h.jump = n >= -early and n < 30 - early
      end)
      for _, s in ipairs(thorns) do if overlaps(p, s) then return false end end
      if n > 2 - early and p.grounded then return math.abs(p.y + 28 - by) < 9 and p.x + 26 > bx0 - 1 and p.x < bx1 + 1 end
    end
    return false
  end
  local frames = 0
  for early = -6, 30 do if across(early) then frames = frames + 1 end end
  if os.getenv("LEAPS") then print(where, frames) end
  return frames, where
end

-- pane, the cells it jumps from and to (column, and the row whose top is stood on), and the most frames there should be
for _, l in ipairs({
  { "C", { 12, 13 }, { 16, 12 }, 30 }, { "C", { 16, 12 }, { 21, 13 }, 24 },
  { "E", { 21, 14 }, { 12, 16 }, 16 },
  { "F", { 16, 14 }, { 9, 12 }, 16 }, { "F", { 6, 12 }, { 0, 14 }, 24 },
  { "I", { 3, 13 }, { 9, 11 }, 16 }, { "I", { 20, 13 }, { 26, 12 }, 16 },
  { "J", { 3, 12 }, { 12, 14 }, 20 },
  { "R", { 2, 8 }, { 9, 10 }, 24 }, { "R", { 10, 10 }, { 16, 11 }, 20 }, { "R", { 17, 11 }, { 22, 10 }, 16 },
  { "K", { 29, 13 }, { 22, 11 }, 16 }, { "K", { 22, 11 }, { 16, 11 }, 18 },
}) do
  local frames, where = leap(l[1], l[2], l[3])
  assert(frames >= 7, where .. ": only " .. frames .. " frames to jump in")
  assert(frames <= l[4], where .. ": " .. frames .. " frames to jump in, it asks for nothing")
end
-- where something else carries the frog, the leap alone is not enough
assert(leap("K", { 29, 13 }, { 16, 11 }) == 0, "K can be crossed without its leaf")
assert(leap("L", { 21, 11 }, { 11, 12 }) == 0, "L can be crossed without its log")
F.done()

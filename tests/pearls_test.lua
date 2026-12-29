-- The money (libs/pearls.lua): cups spill once, creatures leave some once, and pearls roll, stay out of walls and are picked up, wherever they fall
local kit = dofile("tests/mobkit.lua")
local Pearls = require("libs.pearls")
local seed = 7
love.math.random = function() seed = (seed * 16807) % 2147483647 return seed / 2147483647 end
local T = Pearls.T

-- a pane of level ground with a wall at its right end, and thorns
local function pane(gx) return { gx = gx or 0, gy = 0, hoards = {}, hazards = {}, collision = { kit.FLOOR, { x = 900, y = 0, w = 60, h = 400 } } } end
local function frog(x, tongue)
  local f = kit.frog(x)
  f.getTongueHitbox = function() if tongue then return f.x + 26, f.y + 6, 60, 12 end end
  return f
end
local function run(purse, near, at, f, seconds)
  for _ = 1, seconds * 60 do
    purse:update(1 / 60, near, at, f)
    for _, p in ipairs(purse.loose) do
      for _, n in ipairs(near) do for _, s in ipairs(n.pane.collision) do
        local x, y = p.x - n.pane.gx * 960, p.y
        assert(p.comes or p.t < T.still + 0.02 or not (x > s.x and x < s.x + s.w and y > s.y and y < s.y + s.h), "a pearl is in a wall")
      end end
    end
  end
end

-- cups: one ? is a small one, some side by side are one large one, and one beside a wall stands off it
local cells = { [0] = {} }
for c, ch in ("#?..???..?#"):gmatch("()(.)") do cells[0][c - 1] = ch end
local list = {}
for c = 0, 10 do if cells[0][c] == "?" then Pearls.cupAt(list, cells, c, 0, c * 32 + 16, 400) end end
assert(#list == 3 and list[1].size == "small" and list[2].size == "large" and list[2].n == 3 and list[2].x == 5 * 32 + 16)
assert(list[1].shift > 0 and list[3].shift < 0 and list[2].shift == 0)

local p = pane()
p.hoards = { { n = 1, x = 300, y = 400, shift = 0, size = "small", t = 0 } }
local near, purse = { { pane = p, ox = 0, oy = 0 } }, Pearls.new(960, 640)
purse:cups(p, 1 / 60, frog(200)) assert(not p.hoards[1].taken, "a cup spilled by itself")
purse:cups(p, 1 / 60, frog(230, true)) assert(p.hoards[1].taken and #purse.loose == T.cup)
purse:cups(p, 1 / 60, frog(230, true)) assert(#purse.loose == T.cup, "a cup spilled twice")
run(purse, near, p, frog(60), 6)
assert(purse.count == 0 and #purse.loose == T.cup)
for _, q in ipairs(purse.loose) do assert(q.y > 390 and q.y < 400 and q.vx == 0, "a pearl doesn't come to rest on the ground") end
for x = 60, 880, 4 do run(purse, near, p, frog(x), 1 / 60) end
run(purse, near, p, frog(880), 1)
assert(purse.count == T.cup and #purse.loose == 0, "not all of them were picked up")

-- creatures: what the frog has beaten, once; not what fell by itself, or something that isn't a creature
local function left(e) purse:clear() purse:leave(p, e) return #purse.loose end
local function beetle(o) local e = { x = 300, y = 380, w = 40, h = 20, kind = "beetle", state = "tumble", lastSwipe = 1 } for k, v in pairs(o or {}) do e[k] = v end return e end
local e = beetle()
assert(left(e) == T.worth.beetle and left(e) == 0, "one that came back left money again")
assert(left(beetle({ state = "crawl" })) == 0 and left(beetle({ lastSwipe = false })) == 0 and left(beetle({ kind = false })) == 0)
assert(left(beetle({ kind = "bombardier" })) > left(beetle()) and left(beetle({ kind = "leech" })) == T.other)

-- none is lost in thorns, in the ground or in the water; one rolls on into the next pane; what is left far behind is gone
for _, place in ipairs({ { 300, 385, hazard = { x = 0, y = 380, w = 900, h = 20 } }, { 300, 420 }, { 300, 630, dry = true } }) do
  purse:clear()
  p.hazards, p.collision = { place.hazard }, place.dry and {} or { kit.FLOOR }
  purse:spill(p, place[1], place[2], 5, 0)
  run(purse, near, p, frog(600), 4)
  assert(purse.count == 5, "money was lost")
end
p.hazards, p.collision = {}, { kit.FLOOR }
local q = pane(1)
purse:clear() purse:spill(p, 940, 390, 1, 1)
purse.loose[1].vx = 200
run(purse, { near[1], { pane = q, ox = 960, oy = 0 } }, p, frog(60), 3)
assert(#purse.loose == 1 and purse.loose[1].x > 960 and purse.loose[1].y < 400)
run(purse, near, p, frog(60), 0.1) assert(#purse.loose == 0)

-- every ? of the first level is a cup with ground under all of it and room over it
love.filesystem.load = loadfile
local room, all = require("libs.room").new("maps/first-level/layout.lua"), 0
for _, pn in pairs(room.panes) do for _, h in ipairs(pn.hoards) do
  all = all + h.n
  local b = Pearls.box(h)
  for x = b.x + 4, b.x + b.w - 4, 8 do for y = b.y + 4, b.y + b.h - 4, 8 do
    local c = pn.cells[math.floor(y / 32)][math.max(0, math.min(29, math.floor(x / 32)))]
    if c == "#" then error(pn.id .. ": a cup is in the wall") end
  end end
end end
assert(all > 40)

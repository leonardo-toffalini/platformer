-- The snail's shop (libs/shop.lua): the bed of the pool can be walked over, the water lies where the frog can get in and out, and the snail
-- greets and says goodbye when it should
package.loaded["libs.pictures"] = { new = function() return { ms = 100, things = { open = { n = 51 }, bye = { n = 59 } }, read = function() end, take = function() end } end }
local Shop = require("libs.shop")
local layout, pane = dofile("maps/hollow/layout.lua"), nil
for _, p in ipairs(layout.panes) do if p.shop then assert(not pane, "there is one snail in the level") pane = p end end
local raw = {}
for r = 0, 19 do raw[r] = {} for c = 0, 29 do raw[r][c] = pane.rows[r + 1]:sub(c + 1, c + 1) end end
for r = 0, 19 do for c = 0, 29 do if raw[r][c] == "_" then assert(raw[r + 1][c] == "_" or raw[r + 1][c] == "#") end end end

local bed = Shop.bed(raw, pane.shop.pool)
local floor = 14 * 32
assert(bed[1].x == 23 * 32 and bed[#bed].x + bed[#bed].w == 27 * 32, "the bed reaches from wall to wall")
for i, b in ipairs(bed) do
  assert(b.y > floor and b.y + b.h == floor + 64, "the bed lies in the pool")
  if i > 1 then assert(bed[i - 1].x + bed[i - 1].w == b.x, "there is a hole in the bed") end
  if i > 1 and math.abs(b.x - pane.shop.pool) < 48 then assert(math.abs(b.y - bed[i - 1].y) <= 8, "a step in the bed is too high to walk up") end
end

local shop = Shop.new(pane.shop, raw)
local frog = { x = 0, y = floor - 28, w = 26, h = 28, vx = 0, vy = 0 }
local function at(x, y) frog.x, frog.y = x - 13, (y or floor) - 28 return frog end
assert(not shop:depth(at(pane.shop.pool, floor)) and shop:depth(at(pane.shop.pool, floor + 40)) == 40 and not shop:depth(at(400, floor + 40)))

-- lets time pass, and says what the snail did in it
local function pass(seconds)
  local did, last = {}, shop.doing
  for _ = 1, seconds * 60 do
    shop:update(1 / 60, frog)
    if shop.doing ~= last then last = shop.doing did[#did + 1] = last end
  end
  return table.concat(did, " ")
end
at(100)
assert(pass(9) == "", "it leaves the frog alone at the door")
at(pane.shop.tent)
local did = pass(8)
assert(did == "settle open idle" or did == "open idle", "it greets the frog: " .. did)
assert(pass(8) == "", "once")
at(pane.shop.pool)
assert(pass(8) == "", "the pool is part of the visit")
at(300) frog.vx = -260
did = pass(8)
assert(did == "settle bye idle" or did == "bye idle", "it says goodbye: " .. did)
at(pane.shop.tent) frog.vx = 0
assert(pass(1.5) == "", "and doesn't start over at once")
assert(pass(20):find("open"), "but does later")
frog = nil
assert(not pass(8):find("bye"), "nobody is there to say goodbye to")

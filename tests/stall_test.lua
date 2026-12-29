-- What the snail sells (libs/stall.lua): it takes the price once, and only from a frog that has it; and when the frog is served (libs/shop.lua)
love.math.noise = function() return 0.5 end
package.loaded["libs.sound"] = { play = function() end }
package.loaded["libs.pictures"] = { new = function() return { ms = 100, things = { open = { n = 51 }, bye = { n = 59 } }, read = function() end, take = function() end } end }
local Stall, Shop, Carving = require("libs.stall"), require("libs.shop"), require("libs.carving")
local price = Stall.GOODS[1].price
assert(Stall.GOODS[1].id == "map", "the map comes first")
for _, g in ipairs(Stall.GOODS) do Carving.widthOf(g.name) Carving.widthOf(tostring(g.price)) end -- every letter can be carved
Carving.widthOf("0123456789")

local stall, purse = Stall.new(), { count = price - 1 }
stall:toggle()
assert(not stall:buy(purse) and purse.count == price - 1 and not stall.bought.map, "one pearl short")
purse.count = price + 5
assert(stall:buy(purse) and purse.count == 5 and stall.bought.map)
purse.count = 100
assert(not stall:buy(purse) and purse.count == 100, "it is paid for once")
stall:reset()
assert(not stall.bought.map and not stall.open, "a new game")

local raw = {}
for r = 0, 19 do raw[r] = {} for c = 0, 29 do raw[r][c] = r == 14 and c > 22 and c < 27 and "_" or "." end end
local shop = Shop.new({ snail = 315, tent = 614, pool = 800 }, raw)
local frog = { x = 601, y = 14 * 32 - 28, w = 26, h = 28, vx = 0, vy = 0 }
assert(shop:serves(frog), "at the tent")
frog.x = 100 assert(not shop:serves(frog), "at the door")
frog.x = 787 assert(not shop:serves(frog), "in the pool")
local function pass(seconds)
  local did, last = "", shop.doing
  for _ = 1, seconds * 60 do shop:update(1 / 60, frog) if shop.doing ~= last then last = shop.doing did = did .. last .. " " end end
  return did
end
frog.x = 601
assert(pass(8):find("open"), "it greets the frog")
shop:farewell()
assert(pass(9):find("bye"), "it says goodbye when the board is closed")
assert(pass(20) == "", "and leaves the frog alone while that stays")
frog.x = 300 frog.vx = -200
assert(pass(3) == "", "one goodbye is enough")
frog.x, frog.vx = 601, 0
assert(pass(20):find("open"), "it is greeted again when it comes back")

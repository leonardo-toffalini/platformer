-- A ring of whirligigs keeps its shape, turns faster near the frog, and can be crossed from back to back
local kit = require("tests.mobkit")
local Whirligig = require("libs.whirligig")

local function ring() local r = {} for i = 1, Whirligig.COUNT do r[i] = Whirligig(400, 552, (i - 1) / Whirligig.COUNT) end return r end
local function turned(f) local r = ring() local a = r[1].angle for _, w in ipairs(r) do kit.run(w, 1, f) end return r[1].angle - a, r end
local far, near = turned(kit.frog(900)), turned(kit.frog(400, 500))
assert(near > far * 1.5, "it should turn faster when the frog is near")
local _, r = turned(kit.frog(400, 500))
for i = 2, #r do assert(math.abs(r[i].angle - r[i - 1].angle - 2 * math.pi / #r) < 1e-6, "the ring should keep its shape") end

local w = r[1]
assert(w:hit(kit.frog(w:middle(), 530, "down")) == "bounced" and not w:isSolidToPlayer() and w.hp == 1, "one should duck under a poke from above")
kit.run(w, 0.7, kit.frog(900))
assert(w:isSolidToPlayer() and w:hit(kit.frog(w:middle() - 60)) == true and w.state == "tumble", "it should come up, and a poke from the side scatter it")
kit.run(w, 6.1, kit.frog(900)) kit.run(r[2], 6.8, kit.frog(900))
assert(w.state == "crawl" and math.abs(r[2].angle - w.angle - math.pi / 3) < 1e-6, "it should find its place in the ring again")

-- two rings are a pair: hang about over one, and both wells open; drop in and come up out of the other
local function pair()
  local all = {}
  for _, x in ipairs({ 300, 600 }) do for i = 1, Whirligig.COUNT do all[#all + 1] = Whirligig(x, 552, (i - 1) / Whirligig.COUNT) end end
  return all
end
local function both(all, seconds, f) for _ = 1, math.floor(seconds * 60) do for _, o in ipairs(all) do o:update({}, 1 / 60, f, {}, all) end end end
local all, over = pair(), kit.frog(300, 420)
both(all, 0.8, over)
assert(not all[1].well, "it should take a while")
both(all, 1, over)
assert(all[1].well and all[7].well, "then both should be open")
local drop, up = kit.frog(300, 516), nil
drop.vy, drop.grounded, drop.spring = 300, false, function(_, v) up = v end
both(all, 1 / 30, drop)
assert(up and math.abs(drop.x + 13 - 600) < 1 and drop.y + 28 < 520 and not all[1].well, "thrown up out of the other, and they close")
all = pair()
both(all, 1.8, over)
all[3]:beaten(1)
both(all, 1 / 30, over)
assert(not all[1].well and not all[7].well, "one hit out of the ring closes it")
all = pair() for i = 12, 7, -1 do table.remove(all, i) end
both(all, 3, over)
assert(not all[1].well, "a ring alone has no other side")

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

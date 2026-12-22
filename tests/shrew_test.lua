-- The water shrew points its nose, rushes, and stops for nothing but a fly
local kit = require("tests.mobkit")
local Shrew = require("libs.shrew")
local Fly = require("libs.fly")

local s, f = Shrew(400, 400), kit.frog(580)
assert(kit.run(s, 0.2, f, "sniff") and s.dir == 1, "it should point at the frog")
local x = s.x
assert(kit.run(s, 0.5, f, "bite") and s.x == x, "it should stand still for the warning")
kit.run(s, 0.4, f)
assert(kit.hurts(s, f), "it should rush into where the frog stands")
assert(kit.run(s, 1, f, "run"), "and run on")
assert(s:hit(kit.frog(s:middle(), 360, "down")) == "bounced" and s.hp == 2, "its shell should turn away a poke from above")
assert(s:hit(f) == true and s.hp == 1, "a poke from the side should hurt it")

-- a fly over its nose
s = Shrew(400, 400)
local fly = setmetatable({ w = 22, h = 16, homeX = 430, homeY = 330, seed = 0 }, { __index = Fly })
fly:respawn() fly.appear = 0
assert(kit.run(s, 0.1, f, "eat", nil, { fly }) and fly.state == "gone", "it should eat a fly that is low enough")
assert(not kit.hurts(s, kit.frog(s:middle())), "eating, it is harmless")
x = s.x
kit.run(s, 1, f)
assert(s.x == x and s:hit(f) == true and s:hit(f) == true and s.state == "tumble", "and stands still to be beaten")

-- stays on its ledge
s = Shrew(400, 400)
for _ = 1, 900 do s:update({ { x = 200, y = 400, w = 400, h = 40 } }, 1 / 60) assert(s.x >= 200 and s.x + s.w <= 600 and s.y == 368) end

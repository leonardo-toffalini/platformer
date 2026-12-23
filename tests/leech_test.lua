-- The leech warns before it reaches, drinks a light, and gives it back when it is poked while full
local kit = require("tests.mobkit")
local Leech = require("libs.leech")

local l, f = Leech(400, 400), kit.frog(560)
f.facing = 1
assert(kit.run(l, 4, f, "feel") and l.dir == 1 and l:middle() > 430, "it should loop toward the frog, then stand up")
assert(not kit.hurts(l, f), "the warning should not hurt")
assert(kit.run(l, 1, f, "reach") and kit.hurts(l, f), "it should reach the frog")
f.hp = 2 l:stung(f) -- as main.lua does
kit.run(l, 0.2, f)
assert(l.mode == "drink" and math.abs(l:middle() - f.x - 13) < 1 and not l:isSolidToPlayer(), "it should hold on")
f.airJumps = 1
local LEDGE = { x = 280, y = 270, w = 220, h = 20, oneway = true }
local ROOM = { kit.FLOOR, LEDGE }
assert(kit.run(l, 1, f, "full") and kit.run(l, 1.2, f, "sit"), "full, it should drop off and take the frog's shape")
assert(f.airJumps == 0 and not kit.hurts(l, kit.frog(l:middle())), "harmless, but it has the double jump")
l.x = 440
assert(kit.run(l, 1, f, "hop", ROOM) and kit.run(l, 2, f, "sit", ROOM) and l.y + l.h == 270, "it should hop up onto a ledge")
f.airJumps = 1
assert(l:hit(f) == true and f.hp == 3 and l.state == "tumble", "poked, it should give the light back")
kit.run(l, 0.5, f)
assert(f.airJumps == 1, "and the double jump")

l, f = Leech(400, 400), kit.frog(480)
f.hp = 2 l:stung(f)
for _ = 1, 720 do kit.run(l, 1 / 60, f) assert(l.x >= 17 and l.x + l.w <= 943 and l.y <= 378, "it should stay on its ground") end
assert(f.hp == 3 and l.mode ~= "sit", "left alone it should forget the shape and give the light back by itself")

l, f = Leech(400, 400), kit.frog(480)
f.hp = 2
assert(l:hit(f) == true and l.state == "tumble" and f.hp == 2, "an empty one has nothing to give")

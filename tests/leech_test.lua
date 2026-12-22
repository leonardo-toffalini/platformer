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
assert(kit.run(l, 1, f, "roll") and l.dir == -1, "full, it should drop off")
kit.run(l, 0.5, f)
assert(not kit.hurts(l, kit.frog(l:middle())) and l.y == 378, "and roll away, harmless")
assert(l:hit(f) == true and f.hp == 3 and l.state == "tumble", "poked, it should give the light back")

l, f = Leech(400, 400), kit.frog(480)
f.hp = 2
assert(l:hit(f) == true and l.state == "tumble" and f.hp == 2, "an empty one has nothing to give")

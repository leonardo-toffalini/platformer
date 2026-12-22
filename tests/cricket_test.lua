-- The mole cricket follows steps under the ground, warns, bursts out, and is open once it is out
local kit = require("tests.mobkit")
local Cricket = require("libs.cricket")

local c, f = Cricket(400, 400), kit.frog(560)
assert(not c:hit(f) and not kit.hurts(c, kit.frog(400)), "under the ground it can neither hurt nor be hurt")
assert(kit.run(c, 3, f, "lamp") and math.abs(c:middle() - 560) < 20, "it should come under the frog and warn")
assert(not kit.hurts(c, f), "the warning should not hurt")
assert(kit.run(c, 1, f, "burst") and kit.hurts(c, f) and not kit.hurts(c, kit.frog(620)), "it should burst out where it warned")
assert(kit.run(c, 1, f, "dazzled") and not kit.hurts(c, f), "dazzled, it is harmless")
assert(c:hit(f) == true and c.mode == "dazzled" and c:hit(f) == true and c.state == "tumble", "two pokes should beat it")
kit.run(c, 6.1, f)
assert(c.state == "crawl" and c.hp == 2, "it should come back")

c = Cricket(400, 400)
kit.run(c, 2, kit.frog(560, 368))
assert(c.mode == "ridge" and c:middle() == 400, "a frog on a root should not be felt")
local wall = { x = 500, y = 340, w = 60, h = 60 }
kit.run(c, 2, kit.frog(620), nil, { kit.FLOOR, wall })
assert(c.x + c.w <= 500, "it should not dig through a root")

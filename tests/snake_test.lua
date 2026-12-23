-- The grass snake plays dead, strikes in a line, is soft only once stretched out, and leaves rather than dies
local kit = require("tests.mobkit")
local Snake = require("libs.snake")

local s, f = Snake(400, 400), kit.frog(560)
kit.run(s, 2, f)
assert(s.mode == "play dead" and not kit.hurts(s, kit.frog(400)), "it should lie there, harmless, until somebody is close")
assert(kit.run(s, 1, kit.frog(480), "sway") and s.dir == 1, "then rear up at them")
assert(s:hit(f) == "blocked" and s.hp == 5, "its scales should hold")
assert(kit.run(s, 1, f, "draw back") and not kit.hurts(s, f), "it should warn")
assert(kit.run(s, 1, f, "strike") and kit.hurts(s, f) and not kit.hurts(s, kit.frog(600)), "and strike as far as it reaches")
assert(not kit.hurts(s, kit.frog(560, 310)), "a high jump should clear it")
assert(kit.run(s, 1, f, "spent") and not kit.hurts(s, f), "stretched out it is harmless")
assert(s:hit(f) == true and s.hp == 4 and s:hit(f) == true and s.hp == 3 and s.mode == "play dead", "hurt, it should play dead")

-- the empty skin
local others = {}
assert(kit.run(s, 1, f, "slip out", nil, others) and #others == 1, "and slip out of its skin")
local her = others[1]
assert(kit.run(s, 2, f, "sway", nil, others))
kit.run(her, 0.1, f)
assert(math.abs(her.cx - s.cx) > 100, "which gets up without it")
assert(her:isSolidToPlayer() and not kit.hurts(her, kit.frog(her.cx)), "the snake lies hidden, harmless")
assert(s:hit(f) == "blocked" and kit.run(s, 2, kit.frog(s.cx + s.dir * 150), "strike", nil, others), "the skin should fight as it did")
assert(kit.run(s, 1, f, "spent", nil, others) and s:hit(f) == "bounced" and s.mode == "crumple" and s.hp == 3, "one hit and the skin falls; the snake isn't hurt")
assert(kit.run(s, 1, f, "sway", nil, others) and not s.husk and s.cx == s.hideX and not her:isSolidToPlayer(), "and rises where it hid")
s:go("spent")
assert(s:hit(f) == true and s.hp == 2)
s:go("spent")
assert(s:hit(f) == true and s.mode == "play dead" and s.hp == 1 and kit.run(s, 3, f, "sway", nil, others) and #others == 1, "nearly beaten it does it again")
kit.run(her, 0.1, f)
assert(her:hit(kit.frog(900)) == true and s.hp == 0 and s.state == "tumble" and not her:isSolidToPlayer(), "found, one more poke and it gives up")
local x = s.cx
kit.run(s, 20, f)
assert(s.cx < x - 100 and s.state == "tumble", "it should slide away from the frog and not come back")

s = Snake(400, 400)
kit.run(s, 0.6, kit.frog(480)) kit.run(s, 0.1, kit.frog(300))
assert(s.dir == -1, "it should turn to a frog that is past it")

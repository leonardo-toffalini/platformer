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
for hp = 4, 2, -1 do assert(s:hit(f) == true and s.hp == hp) end
assert(s:hit(f) == true and s.mode == "play dead" and s.hp == 1, "nearly beaten it should play dead")
assert(kit.run(s, 2.8, kit.frog(480)) and s.mode == "play dead" and kit.run(s, 0.5, kit.frog(480), "sway"), "and rise again if it is left alone")
s:go("play dead")
assert(s:hit(f) == true and s.hp == 0 and not s:isSolidToPlayer(), "one more poke and it gives up")
local x = s.cx
kit.run(s, 20, f)
assert(s.cx < x - 100 and s.state == "tumble", "it should slide away from the frog and not come back")

s = Snake(400, 400)
kit.run(s, 0.6, kit.frog(480)) kit.run(s, 0.1, kit.frog(300))
assert(s.dir == -1, "it should turn to a frog that is past it")

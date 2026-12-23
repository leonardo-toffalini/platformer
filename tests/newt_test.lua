-- The crested newt rears up, poisons the ground where the frog stood, and is soft only while he is up
local kit = require("tests.mobkit")
local Newt = require("libs.newt")

local n, f = Newt(400, 400), kit.frog(530)
assert(n:hit(f) == "blocked" and n.hp == 3, "strutting, the tongue should glance off")
assert(kit.run(n, 0.2, f, "rear") and not kit.hurts(n, f), "he should rear up when the frog is close, as a warning")
local NARROW = { { x = 200, y = 400, w = 340, h = 40 } }
assert(kit.run(n, 1, f, "sway", NARROW) and kit.hurts(n, f), "and poison where it stood; no partner where there is no ground for her")
assert(not kit.hurts(n, kit.frog(620)) and not kit.hurts(n, kit.frog(530, 380)), "a step aside or a jump should be enough")
assert(n:hit(kit.frog(400, 360, "down")) == "blocked" and n:hit(kit.frog(320)) == "blocked", "his crest and back are never soft")
local x = n.x
assert(n:hit(f) == true and n.hp == 2 and n.mode == "sway" and n.x == x, "his belly is, and he isn't hurried")
assert(kit.run(n, 2, kit.frog(900), "strut") and kit.hurts(n, f), "the poison should outlast the dance")
kit.run(n, 3, kit.frog(900))
assert(not n.patch, "and dry up")

-- his partner
n, f = Newt(400, 400), kit.frog(480)
assert(kit.run(n, 1, f, "dance") == false and kit.run(n, 2, f, "dance"), "she should rise where there is room")
local low, jumps = kit.frog(480), kit.frog(480, 340)
n.patch = nil
assert(kit.run(n, 2, f, "join") and not kit.hurts(n, jumps), "their eyes shut first")
n.patch = nil
kit.run(n, 0.3, f)
assert(kit.hurts(n, jumps) and not kit.hurts(n, low), "the arch should burn whoever jumps, not who stays low")
n = Newt(400, 400)
kit.run(n, 2, f, "dance")
assert(n:hit(f) == true and n.mode == "alone" and kit.run(n, 1, kit.frog(900), "strut"), "a poke in his belly should break the dance")
n = Newt(400, 400)
for _ = 1, 900 do n:update({ { x = 200, y = 400, w = 400, h = 40 } }, 1 / 60) assert(n.x >= 200 and n.x + n.w <= 600) end

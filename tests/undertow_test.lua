-- The light of a poke: its streams start at the hit, end in the mouth, and are gone before the next poke
local Undertow = require("libs.undertow")
local T = 0.12 + 0.2 -- the shortest poke and its cooldown (libs/player.lua)
assert(Undertow.life < T, "the light should be down before the next poke")

local u = Undertow.new()
u:hit(100, 50, 1, 0, 1)
local x, y = Undertow.curve(u.waves[1], 21, 40, 30, 0)
assert(x == 100 and y == 50, "a stream starts where the tongue hit")
x, y = Undertow.curve(u.waves[1], 21, 40, 30, 1)
assert(x == 40 and y == 30, "and ends in the mouth")

-- the same to the left, mirrored
u:hit(-100, 50, -1, 0, -1)
local a, b = Undertow.curve(u.waves[1], 21, 40, 30, 0.4)
local c, d = Undertow.curve(u.waves[2], 21, -40, 30, 0.4)
assert(math.abs(a + c) < 1e-9 and math.abs(b - d) < 1e-9, "facing left should mirror it")

u:shift(960, 0)
assert(u.waves[1].x == 1060, "it moves into the next pane with the frog")
for _ = 1, math.ceil(Undertow.life * 60) + 1 do u:update(1 / 60, 0, 0, 10, 0) end
assert(#u.waves == 0, "and it ends")

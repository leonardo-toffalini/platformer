-- Landing a hit: longer for a kill, drops of light that fall and are drunk, none from an elite's final blow, and time runs normally again
love.math.random = function() return 0.5 end
local Impact = require("libs.impact")
local GROUND = { { x = 0, y = 100, w = 960, h = 40 } }
local function mob(hp, elite) return { x = 60, y = 70, w = 40, h = 30, hp = hp, elite = elite } end
local function run(i, seconds) for _ = 1, seconds * 60 do i:update(1 / 60, false, 20, 80, GROUND) end end

local i = Impact.new()
local wound = i:land(mob(1), {}, 60, 85, 1, 0)
assert(i:speed() == 1 and #i.drops > 0, "a wound doesn't slow the world, and light comes out")
local drops = #i.drops
i:update(wound / 2, true, 20, 80)
assert(i.drops[1].t < 0, "the drops wait for the freeze to end")
local landed
for _ = 1, 60 do i:update(1 / 60, false, 20, 80, GROUND) for _, d in ipairs(i.drops) do landed = landed or d.landed assert(not d.landed or d.fromX or d.y == 100, "they lie on the ground") end end
assert(landed, "they should land")
run(i, 2)
assert(#i.drops == 0 and #i.hits == 0, "all of it is drunk, and then it is over")

-- a swipe that hits two at once keeps both; the same one hit again replaces its last hit
local a, b = mob(0), mob(1)
local kill = i:land(a, {}, 60, 85, 1, 0, true)
assert(kill > wound and #i.drops > drops, "a kill is bigger")
i:land(b, {}, 60, 85, 1, 0)
i:land(b, {}, 60, 85, 1, 0)
assert(#i.hits == 2)
i:shift(960, 0)
assert(i.hits[1].x == 1020 and i.drops[1].x > 960, "it all moves into the next pane with the frog")
i:clear()
assert(i:land(a, {}, 60, 85, 1, 0, true, true) < wound, "the next one along the same attack barely freezes")
i:clear()

local boss = mob(nil, true)
i:land(boss, {}, 60, 85, 1, 0, true)
assert(#i.drops > 0 and i:dark() == 0, "an elite is hit like any other...")
i:clear()
i:land(boss, {}, 60, 85, 1, 0, false, true, true)
assert(#i.drops == 0 and i:dark() > 0, "...but the final blow darkens the world instead")
i:update(0.14, false, 20, 80, GROUND)
assert(i:speed() < 1, "and slows it")
run(i, 2)
assert(i:dark() == 0 and i:speed() == 1 and #i.hits == 0, "for a moment")

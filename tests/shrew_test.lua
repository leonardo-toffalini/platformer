-- The water shrew rushes, then whirls about in its shell and falls out dizzy; and stops for nothing but a fly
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
assert(s:hit(kit.frog(s:middle(), 360, "down")) == "bounced" and s.hp == 3, "its shell should turn away a poke from above")

-- the shell
assert(kit.run(s, 3, f, "tuck") and not kit.hurts(s, kit.frog(s:middle())), "next it should go into its shell")
assert(kit.run(s, 1, f, "whirl"), "and whirl off")
local top, back, dir = 400, false, s.dir
while s.mode == "whirl" do
  s:update({ kit.FLOOR }, 1 / 60, f)
  top, back = math.min(top, s:feet()), back or s.dir ~= dir
  if s.mode == "whirl" then assert(s:isSolidToPlayer() and s.w == 32 and kit.hurts(s, kit.frog(s:middle(), s:feet()))) end
end
assert(top < 340 and back, "the shell should hop, high enough to run under, and come back for the frog")
assert(s.mode == "dizzy" and s.w == 84 and s:feet() == 400 and not kit.hurts(s, kit.frog(s:middle())), "then it should fall out, harmless")
assert(s:hit(f) == true and s.mode == "dizzy" and s.hp == 2, "dizzy, it can be hit again and again")
assert(kit.run(s, 2, kit.frog(20), "run") and s:hit(f) == true and s.mode == "tuck" and s.hp == 1, "hit while it runs, it should hide in its shell")
kit.run(s, 0.5, f)
assert(s.mode == "whirl" and s:hit(kit.frog(s:middle() + 40)) == "blocked" and s.dir == -1 and s.hp == 1, "a poke should send the shell the other way")

-- a fly over its nose
s = Shrew(400, 400)
local fly = setmetatable({ w = 22, h = 16, homeX = 430, homeY = 330, seed = 0 }, { __index = Fly })
fly:respawn() fly.appear = 0
assert(kit.run(s, 0.1, f, "eat", nil, { fly }) and fly.state == "gone", "it should eat a fly that is low enough")
assert(not kit.hurts(s, kit.frog(s:middle())), "eating, it is harmless")
x = s.x
kit.run(s, 1, f)
assert(s.x == x and s:hit(f) == true and s:hit(f) == true and s:hit(f) == true and s.state == "tumble", "and stands still to be beaten")

-- stays on its ledge, in its shell too, and under a low roof
s = Shrew(400, 400)
local roof = { x = 200, y = 300, w = 400, h = 40 }
for i = 1, 1800 do
  s:update({ { x = 200, y = 400, w = 400, h = 40 }, roof }, 1 / 60, kit.frog(200 + i % 400))
  assert(s.x >= 200 and s.x + s.w <= 600 and s:feet() <= 400 and s.y >= 340)
end

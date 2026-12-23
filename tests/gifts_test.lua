-- The small gifts of the Cradlewood's optional bosses (Player.GIFTS), on the real frog: with each, and without
local F = require("tests.fight")
F.begin()
local function frog(gift) local p = F.frog(0, 0, { "wall", gift }) p.attackKind = "poke" return p end

local function pokes(p) local sum = 0 for _ = 1, 10 do sum = sum + p:attackDamage() p:tongueHit(0, 0, true) end return sum end
assert(pokes(frog("sharp")) == pokes(frog()) * 1.2, "every fifth poke counts twice")

local with, without = frog("steady"), frog()
with:hurt(50) without:hurt(50)
assert(with.stun < without.stun and with.stun > 0, "up again sooner")

local function slides(p)
  local boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end }
  local f = { frog = p, boss = boss, solids = { { x = 26, y = -500, w = 50, h = 5000 } }, t = 0, lost = 0, by = {} }
  for _ = 1, 60 do F.step(f, function(_, h) h.x = 1 end) end
  return p.vy
end
assert(slides(frog("grip")) == 80 and slides(frog()) == 150, "slower down a wall")
F.done()

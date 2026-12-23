-- The small gifts of the optional bosses of the Cradlewood and the Tangle (Player.GIFTS), on the real frog: with each, and without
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

local function reach(p)
  local boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end }
  local f, best = { frog = p, boss = boss, solids = {}, t = 0, lost = 0, by = {} }, 0
  for i = 1, 14 do
    F.step(f, function(_, h) h.attack = i < 3 end)
    local x, _, w = p:getTongueHitbox()
    if x then best = math.max(best, w) end
  end
  return best
end
assert(reach(frog("long")) > reach(frog()), "a longer reach")

local function eats(p) p.hp = p.maxHp - 1 local hp = p.hp for _ = 1, 10 do p:killed() end return p.hp - hp end
assert(eats(frog("hoard")) == 1 and eats(frog()) == 0, "the tenth gives a light back")

local angry, calm = frog("encore"), frog()
for _, p in ipairs({ angry, calm }) do p:hurt(50) end
assert(angry:attackDamage() == 2 * calm:attackDamage(), "twice, after a hurt")
angry.sinceHurt = 5
assert(angry:attackDamage() == calm:attackDamage(), "and not for long")

local quick = frog("swift")
quick.sinceDash = 0.2
local first = quick:attackDamage()
quick:tongueHit(0, 0, true)
assert(first == 2 * quick:attackDamage(), "twice right after a dash, once")
F.done()

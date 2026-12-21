-- Mobs have health; a poke takes player.damage, a swipe twice that (Player:attackDamage)
local Player = require("libs.player")
local Beetle = require("libs.beetle")

local function frog(kind, damage)
  return setmetatable({ x = 0, y = 0, w = 26, h = 28, attackKind = kind, damage = damage }, { __index = Player })
end
local function beetle()
  local b = setmetatable({ w = 30, h = 20, spawnX = 100, spawnY = 0, startDir = 1 }, { __index = Beetle })
  b:respawn()
  return b
end

local b = beetle()
b:hit(frog("poke", 1))
assert(b.state == "crawl" and b.daze > 0, "one poke should only daze")
b.daze = 0 -- health stays down after the daze wears off
b:hit(frog("poke", 1))
assert(b.state == "tumble", "a second poke should knock it over")

b = beetle()
b:hit(frog("swipe", 1))
assert(b.state == "tumble", "a swipe should knock it over")

b = beetle()
b:hit(frog("poke", 2))
assert(b.state == "tumble", "an upgraded poke should knock it over in one")

b:respawn()
assert(b.hp == 2, "respawn should restore health")

-- a poke that finishes a mob off is followed by a longer cooldown (Player:killed)
local p = frog("poke", 1)
p:killed()
assert(p.swallowing, "a killing poke should swallow")
p = frog("swipe", 1)
p:killed()
assert(not p.swallowing, "a swipe never swallows")

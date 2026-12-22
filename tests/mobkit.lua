-- What the tests of the mobs share: a floor, a frog, a mob, and running it
local Player = require("libs.player")
love.math.random = function(a, b) return a and (b and a or 1) or 0.5 end
local kit = { FLOOR = { x = 0, y = 400, w = 960, h = 40 } }

-- its middle at x, its feet at feet (400: on the floor)
function kit.frog(x, feet, dir)
  return setmetatable({ x = x - 13, y = (feet or 400) - 28, w = 26, h = 28, vx = 0, vy = 0, grounded = not feet or feet == 400, attackKind = "poke",
    attackDir = dir or "forward", damage = 1, hp = 3, maxHp = 3 }, { __index = Player })
end

-- runs it for some seconds, or until it is in that mode: whether it got there
function kit.run(mob, seconds, frog, mode, solids, others)
  for _ = 1, math.floor(seconds * 60 + 0.5) do
    mob:update(solids or { kit.FLOOR }, 1 / 60, frog, {}, others or {})
    if mode and mob.mode == mode then return true end
  end
  return not mode
end

-- as main.lua has it: whether touching it costs the frog a light
function kit.hurts(mob, frog)
  if not mob:isSolidToPlayer() or mob.isHarmless and mob:isHarmless() then return false end
  if mob.hurts then return mob:hurts(frog) end
  return frog.x < mob.x + mob.w and frog.x + frog.w > mob.x and frog.y < mob.y + mob.h and frog.y + frog.h > mob.y
end
return kit

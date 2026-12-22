-- The wind of the open air (wind in a pane of the layout: how strong, and minus is to the left). It comes and goes on one clock for
-- the whole level: a lull, then pale streaks run ahead of it, then it blows. It pushes the frog in the air, a little on its feet, and not
-- at all while it clings to a wall or dashes. The plants, lanterns and motes feel it too (libs/breeze.lua).
local Breeze = require("libs.breeze")

local Wind = { t = 0, now = 0 }

local T = {
  lull = 2.4, warn = 0.8, blow = 2.2, fade = 0.6, -- seconds
  push = 90,       -- how fast it moves the frog at full strength (it runs 260)
  standing = 0.2,  -- how much of that on the ground
  streaks = 26, speed = 900,
}
local ROUND = T.lull + T.warn + T.blow + T.fade

-- how hard it blows, 0 to 1, and how much of it can be seen, which starts earlier
function Wind.at(t)
  t = t % ROUND - T.lull
  if t < 0 then return 0, 0 end
  if t < T.warn then return 0, t / T.warn end
  t = t - T.warn
  if t < T.blow then return math.min(1, t / 0.3), 1 end
  local k = 1 - (t - T.blow) / T.fade
  return k, k
end

-- strength: of the pane the frog is in. still: what doesn't move, for Player:moveX
function Wind.update(dt, strength, player, still)
  Wind.t = Wind.t + dt
  local blow = Wind.at(Wind.t)
  Wind.now = Wind.now + ((strength or 0) - Wind.now) * math.min(1, dt * 4) -- into a pane without wind it dies down
  Breeze.gust = Wind.now * blow * 3
  if not strength or blow == 0 or player.wallSliding or player.dashTimer > 0 then return end
  player:moveX(still, strength * blow * T.push * (player.grounded and T.standing or 1) * dt)
end

-- over the world, on the screen (w by h); x, y: how far the view has moved
function Wind.draw(w, h, x, y)
  local _, seen = Wind.at(Wind.t)
  local a = seen * math.min(1, math.abs(Wind.now) * 1.6)
  if a < 0.03 then return end
  local dir = Wind.now < 0 and -1 or 1
  for i = 1, T.streaks do
    local deep = 0.5 + (i * 0.37) % 0.5 -- the nearer ones are faster, longer and brighter
    local long = 40 + 90 * deep
    local at = (i * 397.3 + dir * Wind.t * T.speed * deep - x) % (w + 2 * long) - long
    local sy = (i * 211.7 + 12 * math.sin(Wind.t * 1.3 + i) - y) % h
    love.graphics.setColor(0.8, 0.9, 0.95, a * 0.22 * deep)
    love.graphics.rectangle("fill", math.floor(at), math.floor(sy), long, 2)
    love.graphics.rectangle("fill", math.floor(at + (dir > 0 and long * 0.5 or 0)), math.floor(sy), long * 0.5, 2)
  end
  love.graphics.setColor(1, 1, 1)
end

return Wind

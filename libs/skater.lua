local Object = require("libs.classic")
local Room = require("libs.room")

-- A reed skater: glides back and forth on the water with a thorn held out in front. Touching it hurts. Hit from above
-- it dips under for a moment while the frog bounces off; from the side it is only pushed back. It never goes away.
local Skater = Object:extend()

local T = {
  speed = 62,
  range = 80,        -- strays this far from where it was placed
  dip = 0.45,        -- pushed under, and harmless, this long
  shove = 150, shoveDecel = 320,
  screenEdge = 30,
}
local CELL_W, CELL_H, OX, OY = 260, 90, 120, 70
local GLIDE, DIP = 4, 5
local image, quads

-- x: its middle; y: the water's surface
function Skater:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/cradlewood/skater.png")
    quads = {}
    for i = 1, DIP do quads[i] = love.graphics.newQuad((i - 1) * CELL_W, 0, CELL_W, CELL_H, image:getDimensions()) end
  end
  self.w, self.h = 76, 26
  self.homeX, self.water = x, y
  self.x, self.y = x - self.w / 2, y - 30
  self.dir = (math.floor(x / 32) % 2 == 0) and 1 or -1
  self.time, self.dipT, self.shove = x * 0.013, 0, 0
end

function Skater:isSolidToPlayer() return self.dipT <= 0 end

function Skater:hit(player)
  if player.attackDir == "down" or player.attackDir == "downForward" then self.dipT = T.dip
  else self.shove = (self.x + self.w / 2 >= player.x + player.w / 2 and 1 or -1) * T.shove end
  return true
end

function Skater:update(solids, dt)
  self.time = self.time + dt
  self.dipT = math.max(0, self.dipT - dt)
  local v = self.dir * T.speed * (0.75 + 0.5 * math.max(0, math.sin(self.time * 5))) -- a pull, then a glide
  if self.shove ~= 0 then
    v = self.shove
    self.shove = self.shove > 0 and math.max(0, self.shove - T.shoveDecel * dt) or math.min(0, self.shove + T.shoveDecel * dt)
  elseif self.dipT > 0 then v = 0 end
  local nx = self.x + v * dt
  local blocked = nx < T.screenEdge or nx + self.w > Room.paneW - T.screenEdge
  for _, s in ipairs(solids) do
    if not s.oneway and nx < s.x + s.w and nx + self.w > s.x and self.y < s.y + s.h and self.y + self.h > s.y then blocked = true end
  end
  local mid = nx + self.w / 2
  if blocked then if self.shove ~= 0 then self.shove = 0 else self.dir = -self.dir end
  else
    self.x = nx
    if mid > self.homeX + T.range then self.dir = -1 elseif mid < self.homeX - T.range then self.dir = 1 end
  end
end

function Skater:draw()
  local quad = quads[self.dipT > 0 and DIP or math.floor(self.time * 5) % GLIDE + 1]
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(image, quad, math.floor(self.x + self.w / 2 + 0.5), self.water + 1, 0, self.dir, 1, OX, OY)
end

function Skater:drawGlow(lighting, ox, oy)
  lighting:glowAt(self.x + self.w / 2 + self.dir * 31 + ox, self.y + 8 + oy, 13, 1, 0.6, 0.2, 0.35)
end

function Skater:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

return Skater

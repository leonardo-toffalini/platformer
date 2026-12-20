local Object = require("libs.classic")
local Sound = require("libs.sound")

-- A cradle: a woven willow pod on a thread with a soul tied into it. The tongue undoes its knot: the light rises out
-- of sight and the empty pod drops to where the frog can stand on it. It sinks under the frog's weight and
-- comes back up when left alone. Once open it stays open.
local Cradle = Object:extend()

local T = {
  drop = 620,       -- how fast the empty pod comes down
  sink = 46,        -- under the frog...
  rise = 80,        -- ...and back up
  depth = 5 * 32,   -- it never sinks further than this below where it hangs (or `sink` rows, in the layout)
  lift = 190,       -- the freed light
}
local W, H = 64, 59                  -- what can be stood on; how tall the tied pod is
local CELL_W, CELL_H, OX, OY = 96, 100, 48, 16
local RIM = 25                       -- the open pod's rim below its top
local image, quads

-- x: its middle; tiedY: the top of the tied pod, nil if it hangs open from the start; restY: where its rim hangs
-- once open; threadY: what it hangs from; sink: how far it may go down
function Cradle:new(x, tiedY, restY, threadY, sink)
  if not image then
    image = love.graphics.newImage("sprites/cradlewood/cradle.png")
    quads = {}
    for i = 1, 2 do quads[i] = love.graphics.newQuad((i - 1) * CELL_W, 0, CELL_W, CELL_H, image:getDimensions()) end
  end
  self.cx, self.tiedY, self.restY, self.threadY = x, tiedY, restY, threadY
  self.depth = sink or T.depth
  self.solid = { x = x - W / 2, y = restY, w = W, h = 12, oneway = true, draw = function() end }
  self.time = love.math.random() * 10
  self:reset()
end

-- tied again, as at the start of the level
function Cradle:reset()
  self.open = self.tiedY == nil
  self.light = nil
  self:settle()
end

-- the frog has come into the pane: wherever it was, it hangs still
function Cradle:settle()
  self.rim = self.restY
  self.swing = 0
  if not self.open then self.rim = self.tiedY + RIM end
  self.light = nil
  self:place()
end

function Cradle:place()
  self.x, self.y, self.w, self.h = self.cx - 22, self.rim - RIM, 44, H
  self.solid.y = self.rim
end

-- for combat() in main.lua: the tongue can hit it while it is tied, and it never hurts
function Cradle:isSolidToPlayer() return not self.open end
function Cradle:isHarmless() return true end
function Cradle:hit(player)
  self.open = true
  self.light = { x = self.cx, y = self.rim + 8, t = 0 }
  self.swing = player.facing * 0.2
  Sound.play("tap", 0.8)
  return true
end

-- is the frog standing on it?
function Cradle:carries(player)
  return player.grounded and math.abs(player.y + player.h - self.rim) < 2
    and player.x + player.w > self.solid.x and player.x < self.solid.x + W
end

function Cradle:update(_, dt, player)
  self.time = self.time + dt
  self.swing = self.swing * (1 - 1.8 * dt)
  if self.light then
    self.light.t = self.light.t + dt
    self.light.y = self.light.y - T.lift * math.min(1, self.light.t * 2) * dt
    if self.light.y < -60 then self.light = nil end
  end
  if not self.open then return end
  local old = self.rim
  if old < self.restY then self.rim = math.min(self.restY, old + T.drop * dt)
  elseif self:carries(player) then self.rim = math.min(self.restY + self.depth, old + T.sink * dt)
  else self.rim = math.max(self.restY, old - T.rise * dt) end
  self:place()
  -- coming up under falling feet it must not slip past them: logs only catch what is above them
  local feet = player.y + player.h
  if self.rim < old and player.vy >= 0 and feet > self.rim and feet <= old + 1
    and player.x + player.w > self.solid.x and player.x < self.solid.x + W then player.y = self.rim - player.h end
end

function Cradle:angle() return math.sin(self.time * 1.1) * 0.03 + self.swing * math.cos(self.time * 5) end

function Cradle:draw()
  local lg = love.graphics
  local x, y = math.floor(self.cx + 0.5), math.floor(self.y + 0.5)
  lg.setColor(0.85, 0.86, 0.8, 0.6)
  lg.setLineWidth(1)
  lg.line(x + 0.5, self.threadY, x + 0.5, y)
  lg.setColor(1, 1, 1)
  lg.draw(image, quads[self.open and 2 or 1], x, y, self:angle(), 1, 1, OX, OY)
end

function Cradle:addLights(list)
  if not self.open then list[#list + 1] = { x = self.cx, y = self.y + H * 0.55, radius = 210, color = { 1.25, 0.78, 0.34 } } end
  if self.light then list[#list + 1] = { x = self.light.x, y = self.light.y, radius = 190, color = { 1.3, 1.0, 0.5 } } end
end

function Cradle:drawGlow(lighting, ox, oy)
  if not self.open then
    local k = 0.34 + 0.05 * math.sin(self.time * 2)
    lighting:glowAt(self.cx + ox, self.y + H * 0.55 + oy, 54, 1, 0.66, 0.26, k)
    if lighting.waterY then lighting:glowAt(self.cx + ox, 2 * lighting.waterY - self.y - H * 0.55 + oy, 44, 1, 0.6, 0.24, k * 0.5) end
  end
  if self.light then
    local x, y = self.light.x + math.sin(self.light.t * 4) * 7 + ox, self.light.y + oy
    lighting:glowAt(x, y, 30, 1, 0.8, 0.4, 0.6)
    lighting:glowAt(x, y, 9, 1, 1, 0.85, 1)
  end
end

function Cradle:drawDebug()
  love.graphics.setColor(0, 1, 1)
  if self.open then love.graphics.rectangle("line", self.solid.x, self.solid.y, W, 12)
  else love.graphics.rectangle("line", self.x, self.y, self.w, self.h) end
  love.graphics.setColor(1, 1, 1)
end

return Cradle

-- A hanging seed-pod lantern (L in the layout): a pod with a light in it on a vine from the ceiling, swinging a little
-- in the breeze. Its light follows the pod.
local Decor = require("libs.decor")
local Breeze = require("libs.breeze")
local Sound = require("libs.sound")

local Lantern = {}
Lantern.__index = Lantern

local S = 2 -- art pixels to screen pixels
local CORD = { { 0.56, 0.48, 0.33 }, { 0.42, 0.35, 0.25 }, { 0.3, 0.25, 0.18 } }

-- x: the middle of its cell; y: the bottom of its cell (where the pod's foot rests); top: where the vine is tied
function Lantern.new(x, y, top, wx, kit)
  -- the vine runs from top down to the pod's cap, 12 art pixels above its foot
  return setmetatable({ x = x, y = y, top = top, wx = wx, kit = kit, len = y - top - 12 * S, angle = 0, dx = 0, dy = 0 }, Lantern)
end

-- the same gentle sway as the shrine lanterns (Shrine:swing), each at its own point in it, leaning a little with the breeze
function Lantern:update(dt)
  self.t = (self.t or self.wx * 0.013) + dt
  local lean = (Breeze.at(self.wx) - 0.35) * 0.02
  self.v = (self.v or 0) - (self.swung or 0) * 420 / math.max(60, self.len) * dt -- what a knock leaves, on top of the breeze
  self.v = self.v * (1 - 0.6 * dt)
  self.swung = (self.swung or 0) + self.v * dt
  self.angle = self.swung + math.sin(self.t * 1.3) * 0.05 + math.sin(self.t * 0.47) * 0.03 + lean
  -- where the pod is now, against where it hangs still
  self.dx = math.sin(self.angle) * self.len
  self.dy = (math.cos(self.angle) - 1) * self.len
  if self.light then self.light.x, self.light.y = self.lightX + self.dx, self.lightY + self.dy end
end

-- the frog or its tongue against the pod. It does nothing but swing, and its light with it. player: as in Decor.pressed
function Lantern:touch(player)
  local x, y = self.x + self.dx, self.y + self.dy
  local by = Decor.pressed(player, x, y, 10, 30)
  local struck = Decor.struck(self, player, x - 14, y - 32, 28, 32)
  if not struck and (not by or self.by) then self.by = by return end
  self.by = by
  local speed = (struck and player.facing * 150 or by * 90) / math.max(60, self.len)
  self.v = math.max(-2, math.min(2, (self.v or 0) + speed))
  Sound.play("tap", struck and 0.8 or 0.7)
end

-- its light (from Lighting:addPlaced), to carry along with the pod
function Lantern:carry(light)
  self.light, self.lightX, self.lightY = light, light.x, light.y
end

function Lantern:draw()
  local lg = love.graphics
  local cx, cy = self.x + self.dx, self.y - 12 * S + self.dy -- the pod's cap
  local n = math.max(1, math.floor(self.len / S))
  for i = 0, n do -- the vine, on the art's pixel grid, with the same slight wave as when it was painted
    local t = i / n
    local x = self.x + (cx - self.x) * t + math.sin((1 - t) * self.len * 0.045) * 3
    local y = self.top + (cy - self.top) * t
    lg.setColor(CORD[(i * 7) % 5 < 2 and 2 or 3])
    lg.rectangle("fill", math.floor(x / S) * S, math.floor(y / S) * S, S, S)
  end
  lg.setColor(1, 1, 1)
  Decor.pod(cx, cy, self.wx * 0.01, -self.angle, self.kit)
end

return Lantern

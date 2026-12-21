-- A hanging seed-pod lantern (L in the layout): a pod with a light in it on a vine from the ceiling, swinging a little
-- in the breeze. Its light follows the pod. Drawn live rather than painted into the terrain, so it can move.
local Terrain = require("libs.terrain")
local Breeze = require("libs.breeze")

local Lantern = {}
Lantern.__index = Lantern

local S = 2 -- art pixels to screen pixels
local POD_W, POD_H = 14, 16
local CORD = { { 0.56, 0.48, 0.33 }, { 0.42, 0.35, 0.25 }, { 0.3, 0.25, 0.18 } }
local img

-- x: the middle of its cell; y: the bottom of its cell (where the pod's foot rests); top: where the vine is tied
function Lantern.new(x, y, top, wx)
  if not img then
    img = love.graphics.newImage(Terrain.sprite("L", POD_W, POD_H))
    img:setFilter("nearest", "nearest")
  end
  -- the vine runs from top down to the pod's cap, 12 art pixels above its foot
  return setmetatable({ x = x, y = y, top = top, wx = wx, len = y - top - 12 * S, angle = 0, dx = 0, dy = 0 }, Lantern)
end

-- the same gentle sway as the shrine lanterns (Shrine:swing), each at its own point in it, leaning a little with the breeze
function Lantern:update(dt)
  self.t = (self.t or self.wx * 0.013) + dt
  local lean = (Breeze.at(self.wx) - 0.35) * 0.02
  self.angle = math.sin(self.t * 1.3) * 0.05 + math.sin(self.t * 0.47) * 0.03 + lean
  -- where the pod is now, against where it hangs still
  self.dx = math.sin(self.angle) * self.len
  self.dy = (math.cos(self.angle) - 1) * self.len
  if self.light then self.light.x, self.light.y = self.lightX + self.dx, self.lightY + self.dy end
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
  lg.draw(img, math.floor(cx / S) * S, math.floor(cy / S) * S, 0, S, S, POD_W / 2, POD_H - 2 - 12)
end

return Lantern

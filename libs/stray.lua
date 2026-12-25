-- A light that got lost (LORE.md): one of the earlier lives, waiting by itself in a place that has to be looked for. It hovers there
-- nearly out, and brightens as the frog comes near. Touched, it goes up to the others in the corner of the screen (HUD:welcome), and
-- from then on the frog has one more.
local HUD = require("libs.hud")

local Stray = {}
Stray.__index = Stray

local NEAR = 190 -- it feels the frog this far off
local TOUCH = 26

function Stray.new(x, y) return setmetatable({ x = x, y = y, t = 0, near = 0, taken = false }, Stray) end

function Stray:at() return self.x + math.sin(self.t * 0.9) * 10, self.y + math.sin(self.t * 1.7) * 7 end

-- returns true when the frog has got to it. player: in the coordinates of its pane
function Stray:update(dt, player)
  if self.taken then return end
  self.t = self.t + dt
  local x, y = self:at()
  local dx, dy = player.x + player.w / 2 - x, player.y + player.h / 2 - y
  local d = math.sqrt(dx * dx + dy * dy)
  local goal = math.max(0, math.min(1, 1 - (d - 50) / NEAR))
  self.near = self.near + (goal - self.near) * math.min(1, 3 * dt)
  if d > TOUCH then return end
  self.taken = true
  return true
end

-- a stutter while it is alone, a steady light with company
function Stray:light()
  local stutter = 0.16 + 0.12 * math.sin(self.t * 5.3) * math.sin(self.t * 1.9)
  return stutter + (0.85 - stutter) * self.near
end

function Stray:source()
  local x, y = self:at()
  local k = self:light()
  return { x = x, y = y, radius = 60 + 90 * k, color = { 0.7 * k, 0.95 * k, 0.4 * k } }
end

function Stray:draw(lighting, ox, oy)
  local x, y = self:at()
  HUD.drawFirefly(lighting, x + ox, y + oy, "large", self:light(), 0, 1, self.t, 0.7)
end

return Stray

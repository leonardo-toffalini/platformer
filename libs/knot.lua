local Object = require("libs.classic")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Kept = require("libs.kept")

-- A knot: a cage of roots with lights shut in it, somewhere far from the door it holds. The tongue opens it, once and for good.
-- When enough of them are open (knots, in the layout) the door lets go: see the held doors in main.lua. Where a root leads from it to the
-- door (libs/root.lua), it hangs from that root, stays there open and empty, and its lights are libs/freed.lua's.
local Knot = Object:extend()
local W, H = 44, 56

-- x: its middle; y: its foot; top: what it hangs from; kit: libs/looks.lua; kept: libs/kept.lua, if it hangs from a root
function Knot:new(x, y, top, kit, kept)
  self.cx, self.footY, self.top, self.kit, self.kept = x, y, top, kit, kept
  self.x, self.y, self.w, self.h = x - W / 2, y - H - 4, W, H
  self.seed = x * 0.7 + y
  self:reset()
end

function Knot:reset() self.open, self.t = false, 0 end

-- for combat() in main.lua: the tongue can hit it while it is shut, and it never hurts
function Knot:isSolidToPlayer() return not self.open end
function Knot:isHarmless() return true end
function Knot:hit()
  self.open, self.t = true, 0
  Sound.play("rootsOpen")
  return true
end

function Knot:update(_, dt) self.t = self.t + dt end

function Knot:draw()
  if self.kept then
    local x, y = self.cx, self.footY - 48
    if self.open then Kept.opened(x, y, self.t) else Decor.cage(x, y, self.seed) if self.kept == "left" then Kept.moss(x, y) end end
    Kept.leaf(self.kept, x, y)
    return
  end
  if self.open then Decor.vine(self.cx, self.top, self.cx, self.footY - 48, Decor.CORDS[self.kit])
  else Decor.cage(self.cx, self.footY - 48, self.seed, self.top, self.kit) end
end

function Knot:addLights(list)
  if not self.open then list[#list + 1] = { x = self.cx, y = self.footY - 24, radius = 230, color = { 0.95, 1.2, 0.5 } } end
end

function Knot:drawGlow(lighting, ox, oy)
  if self.open and (self.kept or self.t > 3) then return end
  for i = 1, 5 do
    local t = self.t * 1.4 + i * 1.7
    local x, y, a = self.cx + math.sin(t) * 9, self.footY - 24 + math.cos(t * 1.3) * 11, 0.6 + 0.3 * math.sin(t * 2)
    if self.open then x, y, a = x + (i - 3) * self.t * 16, y - self.t * self.t * 60, a * (1 - self.t / 3) end -- off they go
    lighting:glowAt(x + ox, y + oy, 9, 0.75, 1, 0.35, a)
  end
end

function Knot:drawDebug()
  love.graphics.setColor(0, 1, 1)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

-- the roots across a held door d, and a small light in them for each knot that is open already
function Knot.drawDoor(d) Decor.roots(d, 1) end
function Knot.drawDoorGlow(d, open, lighting, ox, oy)
  for i = 1, open do lighting:glowAt(d.x + d.w / 2 + ox, d.y + d.h - 24 - (i - 1) * 26 + oy, 14, 0.75, 1, 0.35, 0.8) end
end

return Knot

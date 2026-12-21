-- Shows where the frog is while it is above the top of the screen: its portrait in a small frame that
-- slides along the top edge right under it, with an arrow pointing up.
local Marker = {}
Marker.__index = Marker

local W, H = 44, 38
local TOP = 14            -- the frame's top edge; the arrow sits above it
local HUD_DROP = 52       -- it sits this much lower under the health fireflies...
local HUD_EASE = 40       -- ...easing down over this distance as it nears them
local FADE_IN, FADE_OUT = 0.08, 0.15
-- the idle frog's head in its cell, from the feet origin
local HEAD_X, HEAD_Y, HEAD_W, HEAD_H = -8, -42, 36, 30

function Marker.new(player)
  local art = player.art
  local row = art.anims.idle.row
  return setmetatable({
    sheet = player.sheet,
    head = love.graphics.newQuad(art.originX + HEAD_X, (row - 1) * art.cellH + art.originY + HEAD_Y, HEAD_W, HEAD_H,
      player.sheet:getDimensions()),
    alpha = 0, t = 0, x = 0, facing = 1,
  }, Marker)
end

-- shown: whether the frog may be marked at all now (not while dying or fading); ox, oy: where the world is on screen
function Marker:update(dt, player, shown, ox, oy)
  self.t = self.t + dt
  if shown and player.y + oy + player.h < 6 then -- only its toes are left on screen
    self.alpha = math.min(1, self.alpha + dt / FADE_IN)
  else
    self.alpha = math.max(0, self.alpha - dt / FADE_OUT)
  end
  self.x, self.facing = player.x + ox + player.w / 2, player.facing
end

-- hudRight: where the row of health fireflies ends
function Marker:draw(screenW, hudRight)
  if self.alpha <= 0 then return end
  local lg, a = love.graphics, self.alpha
  local cx = math.floor(self.x + 0.5)
  local x = math.max(4, math.min(screenW - W - 4, cx - W / 2))
  local under = math.max(0, math.min(1, (hudRight + HUD_EASE - x) / HUD_EASE))
  local y = math.floor(TOP + HUD_DROP * under + 0.5)
  lg.setColor(0.04, 0.06, 0.08, 0.82 * a)
  lg.rectangle("fill", x, y, W, H, 6, 6)
  lg.setColor(0.95, 0.78, 0.45, 0.8 * a)
  lg.rectangle("line", x + 0.5, y + 0.5, W - 1, H - 1, 6, 6)
  -- the arrow bobs above the frame, exactly over the spot where the frog will drop back in
  local tip = y - 10 + math.floor(math.sin(self.t * 9) * 1.5 + 0.5)
  local ax = math.max(x + 8, math.min(x + W - 8, cx))
  for i = 0, 5 do lg.rectangle("fill", ax - i - 1, tip + i, 2 * i + 2, 1) end
  lg.setColor(1, 1, 1, a)
  lg.draw(self.sheet, self.head, x + W / 2, y + 4, 0, self.facing, 1, HEAD_W / 2, 0)
  lg.setColor(1, 1, 1, 1)
end

return Marker

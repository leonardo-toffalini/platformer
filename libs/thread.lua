-- The golden threads: each runs through a level from a knot to the door it holds (threads in the layout: { knot = the knot's pane, then
-- { x, y } after { x, y } in cells of the world, from the door to the knot }). Lights run along it toward the door, so it shows the way both
-- out and back. Once its knot is open it hangs there dull and slack. Only to look at.
local Decor = require("libs.decor")

local Thread = {}
Thread.__index = Thread

local CELL = 32
local GLINT, SPEED = 420, 150 -- how far apart the lights are, and how fast they run, in pixels

-- pane: where it is a pane of the layout, hang(x, y): the wood over a cell of the world within reach, as a row of the world, or nil
function Thread.new(def, hang)
  local self = setmetatable({ knot = def.knot, parts = {}, length = 0 }, Thread)
  for i = 2, #def do
    local a, b = def[i - 1], def[i]
    local x0, y0, x1, y1 = (a[1] + 0.5) * CELL, (a[2] + 0.5) * CELL, (b[1] + 0.5) * CELL, (b[2] + 0.5) * CELL
    local len = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
    local top = hang(b[1], b[2])
    self.parts[i - 1] = { x0 = x0, y0 = y0, x1 = x1, y1 = y1, len = len, from = self.length, top = top and i < #def and top * CELL }
    self.length = self.length + len
  end
  return self
end

local function on(p, k, slack) -- a thread sags between where it is tied
  return p.x0 + (p.x1 - p.x0) * k, p.y0 + (p.y1 - p.y0) * k + math.sin(k * math.pi) * math.min(slack and 40 or 16, p.len * (slack and 0.16 or 0.06))
end
local function near(p, x, y, w, h) -- does it come through this piece of the world?
  return math.max(p.x0, p.x1) >= x - 40 and math.min(p.x0, p.x1) <= x + w + 40 and math.max(p.y0, p.y1) + 40 >= y and math.min(p.y0, p.y1) - 40 <= y + h
end

-- x, y, w, h: the pane it is drawn in, in pixels of the world. open: whether its knot is
function Thread:draw(x, y, w, h, open)

  for _, p in ipairs(self.parts) do
    if near(p, x, y, w, h) then
      if p.top then Decor.vine(p.x1 - x, p.top - y, p.x1 - x, p.y1 - y, { 0.5, 0.42, 0.3 }) end
      local n = math.max(2, math.ceil(p.len / 12))
      if open then love.graphics.setColor(0.42, 0.38, 0.32) else love.graphics.setColor(1, 0.8, 0.36) end
      for i = 0, n do
        local px, py = on(p, i / n, open)
        local qx, qy = on(p, math.min(1, (i + 1) / n), open)
        px, py = px - x, py - y
        if px > -20 and px < w + 20 and py > -20 and py < h + 20 then
          local steps = math.max(1, math.ceil(math.max(math.abs(qx - x - px), math.abs(qy - y - py)) / 4))
          for s = 0, steps - 1 do love.graphics.rectangle("fill", math.floor((px + (qx - x - px) * s / steps) / 2) * 2, math.floor((py + (qy - y - py) * s / steps) / 2) * 2, 4, 2) end
        end
      end
    end
  end
  love.graphics.setColor(1, 1, 1)
end

-- the lights on it. ox, oy: where the world is on the screen
function Thread:drawGlow(x, y, w, h, time, lighting, ox, oy)
  for _, p in ipairs(self.parts) do
    if near(p, x, y, w, h) then
      local first = (-time * SPEED - p.from) % GLINT
      for d = first, p.len, GLINT do
        local px, py = on(p, d / p.len)
        if px >= x and px < x + w and py >= y and py < y + h then
          lighting:glowAt(px + ox, py + oy, 26, 1, 0.75, 0.3, 0.45)
          lighting:glowAt(px + ox, py + oy, 9, 1, 0.92, 0.65, 0.9)
        end
      end
    end
  end
end

return Thread

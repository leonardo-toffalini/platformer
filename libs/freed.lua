-- The lights of an opened knot on their way (flight in the roots of a layout: { x, y } after { x, y } in cells of the world, from the cage to
-- near the lantern beside the door; wait = true where they stay until the frog comes). They go ahead of the frog, from one resting place to
-- the next, and at the end they circle that lantern, which burns brighter for them. Whoever comes back another way finds them there.
local Freed = {}
Freed.__index = Freed

local CELL = 32
local T = {
  many = 5, leave = 1.3,     -- how many they are, and how long they turn over the cage first
  speed = 300, hurry = 520,  -- how fast they go; and when the frog is already further on than they are
  near = 200, wide = 26,     -- so near the frog has to come before they go on; how far apart they keep
}
Freed.T = T

function Freed.new(flight)
  local self = setmetatable({ stops = {}, way = {}, length = 0 }, Freed)
  for i, p in ipairs(flight) do
    local x, y = p[1] * CELL, p[2] * CELL
    local b = self.way[i - 1]
    if b then self.length = self.length + math.sqrt((x - b.x) ^ 2 + (y - b.y) ^ 2) end
    self.way[i] = { x = x, y = y, at = self.length }
    if p.wait or i == #flight then self.stops[#self.stops + 1] = self.way[i] end
  end
  self:reset()
  return self
end

function Freed:reset() self.on, self.s, self.stop, self.t, self.home = false, 0, 1, 0, false end
function Freed:go() self.on, self.t = true, 0 end

function Freed:at(s)
  local w = self.way
  for i = 1, #w - 1 do
    if s <= w[i + 1].at then
      local k = math.max(0, (s - w[i].at) / (w[i + 1].at - w[i].at))
      return w[i].x + (w[i + 1].x - w[i].x) * k, w[i].y + (w[i + 1].y - w[i].y) * k
    end
  end
  return w[#w].x, w[#w].y
end

-- fx, fy: the frog in the world. there: it is in the pane of the lantern. True when they get to it
function Freed:update(dt, fx, fy, there)
  if not self.on or self.home then return end
  self.t = self.t + dt
  if self.t < T.leave then return end
  local stops = self.stops
  if there then -- it may have come another way: then they come in from the last place they rest at
    local last = stops[#stops - 1]
    if last then self.s = math.max(self.s, last.at) end
    self.stop = #stops
  end
  for i = #stops - 1, self.stop, -1 do
    if (stops[i].x - fx) ^ 2 + (stops[i].y - fy) ^ 2 < T.near ^ 2 then
      self.fast = self.s < stops[i].at - 400
      self.stop = i + 1
      break
    end
  end
  local left = stops[self.stop].at - self.s
  self.s = self.s + math.min(left, (self.fast and T.hurry or T.speed) * math.min(1, 0.15 + left / 120) * dt)
  if stops[self.stop].at - self.s < 1 then
    self.s = stops[self.stop].at
    if self.stop == #stops then self.home = true return true end
  end
end

-- each of them, in the world: x, y and how bright
function Freed:each(fn)
  if not self.on or self.home then return end
  local out = math.min(1, self.t / T.leave)
  for i = 1, T.many do
    local x, y = self:at(math.max(0, self.s - (i - 1) * 16))
    local t = self.t * (1.1 + i * 0.13) + i * 1.9
    local r = T.wide * (0.3 + 0.7 * out) * (0.7 + 0.3 * math.sin(t * 0.7))
    fn(x + math.cos(t) * r, y + math.sin(t * 1.3) * r * 0.7 - 62 * out * math.max(0, 1 - self.s / 60), 0.75 + 0.25 * math.sin(t * 2))
  end
end

function Freed:light()
  if not self.on or self.home then return end
  local x, y = self:at(self.s)
  return { x = x, y = y, radius = 170, color = { 0.75, 0.95, 0.4 } }
end

-- ox, oy: where the world is on the screen
function Freed:drawGlow(lighting, ox, oy)
  self:each(function(x, y, a)
    lighting:glowAt(x + ox, y + oy, 15, 0.7, 1, 0.35, 0.55 * a)
    lighting:glowAt(x + ox, y + oy, 5, 1, 1, 0.8, a)
  end)
end

return Freed

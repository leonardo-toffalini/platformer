-- The light of a tongue poke: crests of it run along the tongue, and when the poke hits something alive its light splashes
-- up, curls over and runs back into the frog's mouth in streams, like a wave leaving a beach. Drawn live and not from a
-- sheet, as the target is never at the same distance and the frog moves on while it swallows. Designed as H in
-- concept/vfx/tongue-poke/round-2; the numbers are from there.
local Undertow = {}
Undertow.__index = Undertow
local sin, cos, floor, ceil, sqrt, exp, min, max, pi = math.sin, math.cos, math.floor, math.ceil, math.sqrt, math.exp, math.min, math.max, math.pi

local function hex(s) return { tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255 } end
-- shade, lit, glint
local rosy = { hex("#b03458"), hex("#ffa684"), hex("#ffffff") }
local amber = { hex("#b8481c"), hex("#ffc848"), hex("#ffffff") }
local lime = { hex("#c8701c"), hex("#a8e03c"), hex("#fbffd8") }

local START, LAST = 0.04, 0.26 -- seconds on the design's clock: a hit shows the splash already open, for the hitstop
Undertow.life = LAST - START
-- at these times: how far along its path a stream's tail and head are, and how thick it is
local TIMES = { 0.03, 0.06, 0.095, 0.12, 0.15, 0.19, 0.23, 0.26 }
local TAIL = { 0, 0.03, 0.2, 0.42, 0.62, 0.8, 0.92, 1 }
local HEAD = { 0.26, 0.45, 0.62, 0.79, 0.93, 1, 1, 1 }
local THICK = { 3.8, 3.9, 3.6, 3.1, 2.6, 2, 1.3, 0.6 }
local STREAMS = { { 21, 0, 1 }, { -28, 0, 1 }, { -15, 0.06, 0.62 }, { 11, 0.06, 0.62 } } -- how far it swings out, how late, how thick
local DROPS = 7

local function at(times, values, t)
  if t <= times[1] then return values[1] end
  for i = 2, #times do
    if t <= times[i] then
      local k = (t - times[i - 1]) / (times[i] - times[i - 1])
      return values[i - 1] + (values[i] - values[i - 1]) * k
    end
  end
  return values[#values]
end
local function hash(a, b) local v = sin(a * 127.1 + b * 311.7) * 43758.5453 return v - floor(v) end

local function disc(x, y, r)
  x, y = floor(x + 0.5), floor(y + 0.5)
  for v = -ceil(r), ceil(r) do
    local w = r * r + 0.2 - v * v
    if w >= 0 then w = floor(sqrt(w)) love.graphics.rectangle("fill", x - w, y + v, 2 * w + 1, 1) end
  end
end

-- a band of liquid light along path(0..1), thickest at its head: rosy at the tail, then amber, then lime
local function band(path, thick)
  local px, py = path(0)
  local qx, qy = path(1)
  local n = max(8, min(48, ceil(sqrt((qx - px) ^ 2 + (qy - py) ^ 2) * 1.5)))
  for pass = 1, 3 do
    for i = 0, n do
      local t = i / n
      local x, y = path(t)
      local r = max(0.6, thick * (0.25 + 0.75 * t ^ 0.8))
      local c = (t < 0.3 and rosy or t < 0.62 and amber or lime)[pass]
      love.graphics.setColor(c[1], c[2], c[3])
      if pass == 1 then disc(x + r * 0.25, y + r * 0.4, r)
      elseif pass == 2 then disc(x, y, r)
      elseif r >= 1.1 then disc(x - r * 0.3, y - r * 0.35, r * 0.45) end
    end
  end
end

function Undertow.new() return setmetatable({ waves = {} }, Undertow) end

-- a hit at x, y by a tongue that points along dx, dy (length 1). facing: the frog's, 1 or -1
function Undertow:hit(x, y, dx, dy, facing)
  self.waves[#self.waves + 1] = { x = x, y = y, dx = dx, dy = dy, sx = -dy * facing, sy = dx * facing, t = 0 }
end

function Undertow:clear() self.waves = {} end

-- into the coordinates of another pane, with the frog
function Undertow:shift(x, y)
  for _, w in ipairs(self.waves) do w.x, w.y = w.x + x, w.y + y end
end

-- cx, cy: the frog's middle; mx, my: its mouth, which the streams follow as it moves and changes its pose
function Undertow:update(dt, cx, cy, mx, my)
  mx, my = mx - cx, my - cy
  if not self.mx or #self.waves == 0 then self.mx, self.my = mx, my end
  local k = min(1, 25 * dt)
  self.mx, self.my = self.mx + (mx - self.mx) * k, self.my + (my - self.my) * k
  for i = #self.waves, 1, -1 do
    local w = self.waves[i]
    w.t = w.t + dt
    if w.t >= Undertow.life then table.remove(self.waves, i) end
  end
end

-- a point on a stream: out sideways from the hit, over, and back to the mouth
local function curve(w, swing, mx, my, t)
  local m = 1 - t
  local a, b, c, d = m * m * m, 3 * m * m * t, 3 * m * t * t, t * t * t
  return a * w.x + b * (w.x + w.dx * 7 + w.sx * swing * 1.5) + c * (w.x - w.dx * 34 + w.sx * swing * 1.15) + d * mx,
    a * w.y + b * (w.y + w.dy * 7 + w.sy * swing * 1.5) + c * (w.y - w.dy * 34 + w.sy * swing * 1.15) + d * my
end
Undertow.curve = curve

-- drop i at time t on the clock, and how near it is to being swallowed: thrown back off the target, then it turns round
local function drop(w, i, mx, my, t)
  local h, e = hash(i, 251), max(0, t - 0.02)
  local a = math.atan2(-w.dy, -w.dx) + (hash(i, 252) - 0.5) * 4.4
  local far = (110 + 260 * hash(i, 253)) * (1 - exp(-7 * e)) / 7
  local s = max(0, min(1, (t - 0.08 - h * 0.035) / 0.125))
  s = s * s * (1.6 - 0.6 * s)
  local x, y = w.x + cos(a) * far, w.y + sin(a) * far + 380 * e * e
  return x + (mx - x) * s, y + (my - y) * s, s
end

-- unlit, over the lit scene. ox, oy: where the world is on screen; cx, cy: the frog's middle
function Undertow:draw(lighting, cx, cy, ox, oy)
  if #self.waves == 0 then return end
  local lg = love.graphics
  local mx, my = cx + self.mx, cy + self.my
  lg.push()
  lg.translate(ox, oy)
  for _, w in ipairs(self.waves) do
    local t = START + w.t
    local tail, head, thick = at(TIMES, TAIL, t), at(TIMES, HEAD, t), at(TIMES, THICK, t)
    lg.setBlendMode("add")
    for i = 1, 2 do
      local x, y = curve(w, STREAMS[i][1], mx, my, tail + (head - tail) * 0.7)
      lighting:glowAt(x, y, thick * 7, 0.7, 0.9, 0.3, 0.3)
    end
    local gulp = max(0, sin(pi * min(1, max(0, (t - 0.12) / (LAST - 0.12))))) -- the mouth, as it goes down
    lighting:glowAt(mx - w.dx * 4, my + 3, 20, 1, 0.75, 0.3, 0.55 * gulp)
    lg.setBlendMode("alpha")
    for _, s in ipairs(STREAMS) do
      local from, to = max(0, tail - s[2]), max(0.02, head - s[2])
      if to - from > 0.01 then band(function(k) return curve(w, s[1], mx, my, from + (to - from) * k) end, thick * s[3]) end
    end
    for i = 0, DROPS - 1 do
      local c = i % 2 == 0 and lime or amber
      local _, _, s = drop(w, i, mx, my, t)
      if s < 0.99 then
        for q = 21, 0, -1 do -- its tail lies along the way it came
          local x, y = drop(w, i, mx, my, t - q * 0.0011)
          local k = q < 4 and c[3] or q < 13 and c[2] or c[1]
          lg.setColor(k[1], k[2], k[3])
          lg.rectangle("fill", floor(x + 0.5), floor(y + 0.5), 1, q < 5 and 2 or 1)
        end
      end
    end
    if t > 0.045 and t < 0.11 then -- the ring the blow leaves in the air, across the tongue's way
      local r = 11 + (t - 0.045) * 190
      lg.setColor(amber[2][1], amber[2][2], amber[2][3], 1 - (t - 0.045) / 0.065)
      for i = 0, 71 do
        local a = i / 72 * 2 * pi
        lg.rectangle("fill", floor(w.x + w.dx * (3 + cos(a) * r * 0.36) + w.sx * sin(a) * r + 0.5), floor(w.y + w.dy * (3 + cos(a) * r * 0.36) + w.sy * sin(a) * r + 0.5), 1, 1)
      end
    end
  end
  lg.pop()
  lg.setColor(1, 1, 1)
end

-- crests of light on the tongue of a poke, out with it and then back. x, y: the mouth on screen; k: 0..4 through its
-- frames. The tongue jumps from frame to frame, so they do too, or they would stick out past its tip
local CREST_AT, CREST, LONG = { 0, 0.99, 1, 1.6, 1.99, 2, 2.99, 3, 4 }, { 22, 35, 48, 53, 50, 32, 27, 12, 4 }, { 14, 18, 24, 26, 24, 20, 16, 8, 3 }
function Undertow.crests(x, y, dx, dy, k)
  local head, long = at(CREST_AT, CREST, k), at(CREST_AT, LONG, k)
  for side = -1, 1, 2 do
    for n = 0, 1 do
      local front = head - n * 15
      if front > 2 then
        band(function(t)
          local u = max(0, front - long * (1 - t))
          local s = (u + 4) / 70
          local swell = s < 0.72 and (s / 0.72) ^ 0.8 or ((1 - s) / 0.28) ^ 0.6
          local v = side * (3 + 7.2 * swell + 2 * sin(u * 0.3 + n * 2 + k))
          return x + dx * u - dy * v, y + dy * u + dx * v
        end, n == 0 and 2 or 1.2)
      end
    end
  end
  love.graphics.setColor(1, 1, 1)
end

return Undertow

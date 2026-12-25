local Freed = require("libs.freed")

-- A root that holds a door shut (roots in the layout): it runs from a knot's cage through the level to the door, where it is woven across the
-- opening with the others. Faint lights go along it toward the door, so it shows the way both out and back. When its knot is opened it goes
-- dark and slack, from the cage on toward the door. All of them cut, the last one still stands in the doorway until the frog walks up to it.
--   { knot = the knot's pane, root = { x, y } after { x, y } from the door to the cage, flight = the way its lights take (libs/freed.lua),
--     kept = how its place looks (libs/kept.lua) }, all in cells of the world, whole numbers being the edges of cells
local Root = {}
Root.__index = Root

local CELL, STEP = 32, 2
local T = {
  runs = 620,                 -- how fast it goes slack, in pixels a second
  glint = 300, speed = 110,   -- how far apart its lights are, and how fast they go
  near = 230,                 -- so near the frog has to come for the last root to give way
  waits = 0.35, falls = 0.55, -- it creaks, and then comes down
}
Root.T = T

-- a way of { x, y } points with its corners rounded, as points STEP pixels apart
local function smooth(points, step)
  for _ = 1, 3 do
    local s = { points[1] }
    for i = 1, #points - 1 do
      local a, b = points[i], points[i + 1]
      s[#s + 1] = { a[1] * 0.75 + b[1] * 0.25, a[2] * 0.75 + b[2] * 0.25 }
      s[#s + 1] = { a[1] * 0.25 + b[1] * 0.75, a[2] * 0.25 + b[2] * 0.75 }
    end
    s[#s + 1] = points[#points]
    points = s
  end
  local list, left = { { points[1][1], points[1][2] } }, step
  for i = 1, #points - 1 do
    local a, b = points[i], points[i + 1]
    local dx, dy = b[1] - a[1], b[2] - a[2]
    local len, at = math.sqrt(dx * dx + dy * dy), left
    while at <= len do list[#list + 1] = { a[1] + dx * at / len, a[2] + dy * at / len } at = at + step end
    left = at - len
  end
  return list
end
Root.smooth = smooth

local LIVE = { { 0.09, 0.06, 0.05 }, { 0.40, 0.28, 0.17 }, { 0.62, 0.47, 0.28 } } -- its edge, itself, its lit side
local DEAD = { { 0.06, 0.05, 0.06 }, { 0.22, 0.20, 0.21 }, { 0.31, 0.29, 0.29 } }

-- one stretch of it at x, y, w wide, with put(layer, x, y, w, h)
local function stamp(put, x, y, w)
  x, y = math.floor(x / 2) * 2, math.floor(y / 2) * 2
  local h = math.floor(w / 4) * 2
  put(1, x - h - 2, y - h - 2, 2 * h + 4, 2 * h + 4)
  put(2, x - h, y - h, 2 * h, 2 * h)
  put(3, x - h, y - h, math.max(2, math.floor(h / 4) * 2), 2)
end

-- open(x, y): whether nothing solid is at this cell of the world
function Root.new(def, open)
  local self = setmetatable({ knot = def.knot, kept = def.kept, points = {} }, Root)
  local way = {}
  for i = 1, #def.root do way[i] = { def.root[#def.root + 1 - i][1] * CELL, def.root[#def.root + 1 - i][2] * CELL } end -- from the cage on
  way = smooth(way, STEP)
  for i, p in ipairs(way) do
    local ends = math.min(1, (i - 1) / 30, (#way - i) / 30) -- it is where it is tied, and wanders between
    local d = i * STEP
    self.points[i] = {
      x = p[1] + ends * (5 * math.sin(d * 0.031) + 3 * math.sin(d * 0.083 + 1)), y = p[2] + ends * (5 * math.cos(d * 0.027) + 3 * math.sin(d * 0.071)),
      open = open(math.floor(p[1] / CELL), math.floor(p[2] / CELL)),
    }
  end
  self.freed = Freed.new(def.flight)
  self:reset()
  return self
end

function Root:reset()
  self.cutFor = nil -- how long ago it was cut, or nil
  self.freed:reset()
end

function Root:cut() if not self.cutFor then self.cutFor = 0 self.freed:go() end end

-- how many of its points are dark by now
function Root:slack() return self.cutFor and math.min(#self.points, math.floor(self.cutFor * T.runs / STEP)) or 0 end

function Root:update(dt) if self.cutFor then self.cutFor = self.cutFor + dt end end

-- the whole root as three batches for each of its looks: all the edges, then the root, then its light side
function Root:build()
  local white = love.image.newImageData(1, 1)
  white:setPixel(0, 0, 1, 1, 1, 1)
  white = love.graphics.newImage(white)
  self.batches = {}
  for look, colors in ipairs({ LIVE, DEAD }) do
    local b = {}
    for i = 1, 3 do b[i] = love.graphics.newSpriteBatch(white, #self.points * 2, "static") b[i]:setColor(colors[i]) end
    local function put(layer, x, y, w, h) b[layer]:add(x, y, 0, w, h) end
    for i, p in ipairs(self.points) do
      local thick = 6 + 5 * (i / #self.points) + math.sin(i * 0.05)
      local sag = look == 2 and 7 * (0.6 + 0.6 * math.sin(i * 0.021)) or 0
      stamp(put, p.x, p.y + sag, look == 2 and thick - 2 or thick)
      -- fine side roots; every point adds two stamps, so that a number of points is a number of sprites
      local k = i % 38
      local side = (math.floor(i / 38) % 2) * 2 - 1
      local q = k < 9 and k or 0
      stamp(put, p.x + (q > 0 and side * q * 1.6 or 0), p.y + sag + (q > 0 and q * q * 0.22 or 0), q > 0 and 2 or 4)
    end
    self.batches[look] = b
  end
end

-- in pixels of the world
function Root:draw()
  if not self.batches then self:build() end
  local dark, n = self:slack(), #self.points
  love.graphics.setColor(1, 1, 1)
  for look, b in ipairs(self.batches) do
    local from, count = look == 1 and dark or 0, look == 1 and n - dark or dark
    if count > 0 then for i = 1, 3 do
      b[i]:setDrawRange(from * 2 + 1, count * 2)
      love.graphics.draw(b[i])
    end end
  end
end

-- ox, oy: where the world is on the screen
function Root:drawGlow(time, lighting, ox, oy, w, h)
  local function at(i, r, a)
    local p = self.points[i]
    if not p or not p.open then return end
    local x, y = p.x + ox, p.y + oy
    if x > -60 and x < w + 60 and y > -60 and y < h + 60 then
      lighting:glowAt(x, y, r, 0.75, 1, 0.35, a)
      lighting:glowAt(x, y, r * 0.35, 0.95, 1, 0.7, a)
    end
  end
  local dark = self:slack()
  local every = T.glint / STEP
  for i = math.floor(time * T.speed / STEP) % every + 1, #self.points, every do if i > dark then
    for back = 0, 4 do if i - back * 5 > dark then at(i - back * 5, 24 - 3 * back, 0.42 - 0.08 * back) end end
  end end
  if self.cutFor and dark < #self.points then for back = 0, 7 do at(dark - back * 7, 44 - 4 * back, 0.8 - 0.1 * back) end end -- what was in it runs off
end

---------------------------------------------------------------- the doorway

-- how each of them is woven across the door, in cells from its upper left corner: as it holds, limp, and on the ground
local WOVEN = {
  { { { 2.2, 0.1 }, { 1.5, 0.1 }, { 0.4, 0.55 }, { 1.65, 1.15 }, { 0.35, 1.75 }, { 1.6, 2.35 }, { 0.9, 3 } },
    { { 2.2, 0.1 }, { 1.8, 0.2 }, { 1.55, 0.6 }, { 1.7, 1.0 }, { 1.5, 1.35 }, { 1.65, 1.65 }, { 1.4, 1.85 } },
    { { 2.0, 2.9 }, { 1.8, 2.5 }, { 1.45, 2.95 }, { 1.0, 2.35 }, { 0.75, 2.95 }, { 0.3, 2.6 }, { 0.1, 2.9 } } },
  { { { 2.2, 2.85 }, { 1.6, 2.9 }, { 0.4, 2.4 }, { 1.65, 1.8 }, { 0.35, 1.2 }, { 1.6, 0.6 }, { 0.8, 0 } },
    { { 2.2, 2.85 }, { 1.7, 2.9 }, { 1.2, 2.6 }, { 1.5, 2.3 }, { 0.9, 2.5 }, { 0.6, 2.8 }, { 0.2, 2.9 } },
    { { 2.2, 2.85 }, { 1.7, 2.95 }, { 1.3, 2.45 }, { 0.9, 2.95 }, { 0.5, 2.6 }, { 0.1, 2.95 }, { -0.3, 2.8 } } },
}
local HAIRS = { { 0, 0, 20 }, { 0.3, 0.32, 8 }, { -0.25, -0.3, 6 } } -- the root itself, and two thin ones that go with it: moved so far, and so thick

local Door = {}
Door.__index = Door
Root.Door = Door

function Door.new(roots) local self = setmetatable({ roots = roots }, Door) self:reset() return self end
function Door:reset() self.t, self.last = nil, nil end -- t: how long the last root has been giving way

function Door:cut() local n = 0 for _, r in ipairs(self.roots) do if r.cutFor then n = n + 1 end end return n end
function Door:shut() return not self.t or self.t < T.waits + T.falls * 0.6 end
function Door:down() return self.t ~= nil and self.t >= T.waits + T.falls end

-- root r was just cut: the last of them is the one that still stands
function Door:cutBy(r) if self:cut() == #self.roots then self.last = r end end

-- near: the frog is this far from the door, in pixels, or nil if it can't be seen. Says "creaks" and "falls" as they happen
function Door:update(dt, near)
  if self.t then
    local before = self.t
    self.t = before + dt
    return before < T.waits and self.t >= T.waits and "falls" or nil
  elseif self:cut() == #self.roots and near and near < T.near then self.t = 0 return "creaks" end
end

-- the ways of root i now: from one of WOVEN to another
function Door:pose(i)
  local r, w = self.roots[i], WOVEN[i]
  local from = r.cutFor and r ~= self.last and 2 or 1
  local k = self.t and math.max(0, math.min(1, (self.t - T.waits) / T.falls)) or 0
  k = k * k
  local shake = self.t and self.t < T.waits and math.sin(self.t * 70) * 0.05 or 0
  local list = {}
  for j = 1, #w[1] do list[j] = { w[from][j][1] * (1 - k) + w[3][j][1] * k + shake, w[from][j][2] * (1 - k) + w[3][j][2] * k } end
  return list, r.cutFor and r ~= self.last or self.t ~= nil
end

-- d: the door, in the pixels of its pane
function Door:draw(d)
  for i in ipairs(self.roots) do
    local way, dead = self:pose(i)
    local layers = { {}, {}, {} }
    local function put(layer, x, y, w, h) local l = layers[layer] l[#l + 1] = { x, y, w, h } end
    for _, hair in ipairs(HAIRS) do
      local pts = {}
      for j, p in ipairs(way) do
        local tied = (j == 1) and 0 or 1
        pts[j] = { d.x + (p[1] + hair[1] * tied) * CELL, d.y + math.min(2.95, math.max(0, p[2] + hair[2] * tied)) * CELL }
      end
      local list = smooth(pts, 4)
      for n, p in ipairs(list) do stamp(put, p[1] + 2 * math.sin(n * 0.35 + i), p[2], math.min(hair[3], 11 + n * 0.8) * (1 - 0.45 * n / #list)) end -- as thick at first as the root that comes in
    end
    for n, color in ipairs(dead and DEAD or LIVE) do
      love.graphics.setColor(color)
      for _, q in ipairs(layers[n]) do love.graphics.rectangle("fill", q[1], q[2], q[3], q[4]) end
    end
  end
  love.graphics.setColor(1, 1, 1)
end

function Door:drawGlow(d, time, lighting, ox, oy)
  for i in ipairs(self.roots) do
    local way, dead = self:pose(i)
    if not dead then
      local pts = {}
      for j, p in ipairs(way) do pts[j] = { d.x + p[1] * CELL, d.y + p[2] * CELL } end
      local list = smooth(pts, 4)
      for n = math.floor(time * 14 + i * 9) % 18 + 1, #list, 18 do
        lighting:glowAt(list[n][1] + ox, list[n][2] + oy, 26, 0.75, 1, 0.35, 0.4)
        lighting:glowAt(list[n][1] + ox, list[n][2] + oy, 8, 0.95, 1, 0.7, 0.6)
      end
    end
  end
end

return Root

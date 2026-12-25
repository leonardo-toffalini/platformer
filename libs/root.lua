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

local function hex(...) -- a ramp as in tools/spriteGen/swamp.js
  local ramp = {}
  for i, h in ipairs({ ... }) do ramp[i] = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 } end
  return ramp
end
local INK = hex("0c0a18")[1]
local LIVE = hex("1e1220", "3e2430", "673c36", "945c42", "c08a58") -- as in tools/spriteGen/doorroots.js, whose roots these run into
local DEAD = hex("1a151b", "352c2c", "574a42", "7c6c5a", "a39178")
-- It is shaded as the sprites are, with the light from up and left: disks laid along it, one color over the other, each smaller and
-- further toward the light. How large, how far, and which color of the ramp
local SHADES = { { 1, 0, 0, 2 }, { 0.76, -0.12, -0.2, 3 }, { 0.44, -0.22, -0.4, 4 }, { 0.14, -0.28, -0.56, 5 } }
local MOST = 24 -- the widest disk, in pixels

local disks, quads
local function loadDisks()
  if disks then return end
  local data = love.image.newImageData(MOST, MOST * MOST)
  quads = {}
  for d = 1, MOST do
    for y = 0, d - 1 do for x = 0, d - 1 do
      if (x + 0.5 - d / 2) ^ 2 + (y + 0.5 - d / 2) ^ 2 <= d * d / 4 then data:setPixel(x, (d - 1) * MOST + y, 1, 1, 1, 1) end
    end end
    quads[d] = love.graphics.newQuad(0, (d - 1) * MOST, d, d, MOST, MOST * MOST)
  end
  disks = love.graphics.newImage(data)
  disks:setFilter("nearest", "nearest")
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

-- the whole root as batches for each of its looks: its edge, its shades, and its furrows and knots. Every point adds as many disks to a
-- batch as any other, so that so many points are so many disks
function Root:build()
  loadDisks()
  self.batches, self.sprigs = {}, {}
  local n = #self.points
  for look, ramp in ipairs({ LIVE, DEAD }) do
    local list = {}
    local function batch(each, color)
      local b = love.graphics.newSpriteBatch(disks, n * each, "static")
      if color then b:setColor(color) end
      list[#list + 1] = { b = b, each = each }
      return b
    end
    local function disk(b, x, y, r)
      local d = math.max(1, math.min(MOST, math.floor(2 * r + 0.5)))
      b:add(quads[d], math.floor(x - d / 2 + 0.5), math.floor(y - d / 2 + 0.5))
    end
    local edge = batch(2, INK)
    local shades = {}
    for i, s in ipairs(SHADES) do shades[i] = batch(2, ramp[s[4]]) end
    local marks = batch(4)
    for i, p in ipairs(self.points) do
      local sag = look == 2 and 7 * (0.6 + 0.6 * math.sin(i * 0.021)) * math.min(1, (n - i) / 40, i / 20) or 0
      local r = (3.2 + 2.3 * i / n) * (1 + 0.1 * math.sin(i * 0.09) + 0.07 * math.sin(i * 0.23)) - (look == 2 and 0.4 or 0)
      local x, y = p.x, p.y + sag
      -- fine roots that fork off it, now on one side and now on the other
      local from, k = math.floor(i / 47), i % 47
      local side, long = from % 2 * 2 - 1, 11 + from * 7 % 9
      local fx, fy, fr = x, y, 1
      if k < long then fx, fy, fr = x + side * k * 0.9, y + k * 0.5 + k * k * 0.07, 2 * (1 - k / long) + 0.5 end
      disk(edge, x, y, r + 1) disk(edge, fx, fy, k < long and fr + 1 or 1)
      for s, shade in ipairs(SHADES) do
        disk(shades[s], x + shade[2] * r, y + shade[3] * r, shade[1] * r)
        disk(shades[s], fx + shade[2] * fr, fy + shade[3] * fr, shade[1] * fr)
      end
      local q = self.points[math.min(n, i + 1)]
      local o = self.points[math.max(1, i - 1)]
      local dx, dy = q.x - o.x, q.y - o.y
      local len = math.max(0.01, math.sqrt(dx * dx + dy * dy))
      for f = 0, 1 do -- furrows: short dark lines along it, that wander
        local dash = math.floor((i + f * 6) / 11)
        local at = (math.sin(dash * 2.7 + f * 2) * 0.55 + 0.1 * math.sin(i * 0.2)) * r
        marks:setColor(ramp[math.sin(dash * 5.1 + f) > -0.2 and (f == 0 and 2 or 3) or 4])
        marks:add(quads[1], math.floor(x - dy / len * at), math.floor(y + dx / len * at), 0, 2, 1)
      end
      local knot = i % 131 == 60 and i > 20
      for size = 1, 2 do -- the knot's rim and its hole; elsewhere two that don't show
        marks:setColor(ramp[size == 1 and 4 or 1])
        if knot then disk(marks, x, y, size == 1 and 2.6 or 1.4) else marks:add(quads[1], x, y, 0, 0, 0) end
      end
      if look == 1 and i % 97 == 40 and p.open then self.sprigs[#self.sprigs + 1] = { i = i, x = x, y = y, r = r } end
    end
    self.batches[look] = list
  end
end

-- the sheet of tools/spriteGen/doorroots.js
local SHEET = { w = 160, h = 144, ox = 44, oy = 124, wide = 5, held = 0, first = { 13, 1 }, strains = 3, falls = 8, sprig = 25, dry = 26 }
local function picture(frame, x, y, flip)
  if not SHEET.image then
    SHEET.image, SHEET.quads = love.graphics.newImage("sprites/places/doorroots.png"), {}
    SHEET.image:setFilter("nearest", "nearest")
    local w, h = SHEET.image:getDimensions()
    for i = 0, SHEET.dry do SHEET.quads[i] = love.graphics.newQuad(i % SHEET.wide * SHEET.w, math.floor(i / SHEET.wide) * SHEET.h, SHEET.w, SHEET.h, w, h) end
  end
  love.graphics.draw(SHEET.image, SHEET.quads[frame], math.floor(x), math.floor(y), 0, flip and -1 or 1, 1, SHEET.ox, SHEET.oy)
end

-- in pixels of the world
function Root:draw()
  if not self.batches then self:build() end
  local dark, n = self:slack(), #self.points
  love.graphics.setColor(1, 1, 1)
  for look, list in ipairs(self.batches) do
    local from, count = look == 1 and dark or 0, look == 1 and n - dark or dark
    if count > 0 then for _, l in ipairs(list) do
      l.b:setDrawRange(from * l.each + 1, count * l.each)
      love.graphics.draw(l.b)
    end end
  end
  for k, s in ipairs(self.sprigs) do
    if s.i > dark then picture(SHEET.sprig, s.x, s.y - s.r * 0.6, k % 2 == 0) else picture(SHEET.dry, s.x, s.y + s.r + 4, k % 2 == 0) end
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

-- where the lights go in each of them while it holds, in pixels from the upper left corner of the door
local WAYS = {
  { { 74, 3 }, { 59, 8 }, { 41, 20 }, { 29, 38 }, { 35, 57 }, { 28, 76 }, { 9, 87 }, { -13, 94 } },
  { { 74, 91 }, { 57, 87 }, { 43, 74 }, { 47, 54 }, { 33, 35 }, { 13, 23 }, { -1, 6 }, { -11, -8 } },
}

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
  if near then for _, r in ipairs(self.roots) do if r.cutFor then r.cutFor = math.max(r.cutFor, #r.points * STEP / T.runs) end end end -- whoever is back this soon finds them slack all the way
  if self.t then
    local before = self.t
    self.t = before + dt
    return before < T.waits and self.t >= T.waits and "falls" or nil
  elseif self:cut() == #self.roots and near and near < T.near then self.t = 0 return "creaks" end
end

-- d: the door, in the pixels of its pane
function Door:draw(d)
  local frame = SHEET.held
  if self:cut() > 0 then
    local last = 1
    for i, r in ipairs(self.roots) do if r == self.last or not self.last and not r.cutFor then last = i end end
    frame = SHEET.first[last]
    if self.t and self.t < T.waits then frame = frame + 1 + math.floor(self.t / T.waits * 6) % SHEET.strains
    elseif self.t then frame = frame + SHEET.strains + math.min(SHEET.falls, 1 + math.floor((self.t - T.waits) / T.falls * SHEET.falls)) end
  end
  love.graphics.setColor(1, 1, 1)
  picture(frame, d.x, d.y + d.h)
end

function Door:drawGlow(d, time, lighting, ox, oy)
  for i, r in ipairs(self.roots) do
    if not r.cutFor or r == self.last and not self.t then
      self.ways = self.ways or {}
      self.ways[i] = self.ways[i] or smooth(WAYS[i], 2)
      local list = self.ways[i]
      for n = math.floor(time * 28 + i * 18) % 60 + 1, #list, 60 do
        local x, y = list[n][1] + d.x + ox, list[n][2] + d.y + oy
        lighting:glowAt(x, y, 22, 0.75, 1, 0.35, 0.4)
        lighting:glowAt(x, y, 7, 0.95, 1, 0.7, 0.6)
      end
    end
  end
end

return Root

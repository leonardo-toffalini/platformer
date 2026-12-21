-- Swamp ambience: murky water along the bottom, drifting mist, fireflies and torch embers.
local Atmosphere = {}
Atmosphere.__index = Atmosphere

local Breeze = require("libs.breeze")
local random = love.math.random

function Atmosphere.new(w, h, lighting)
  local self = setmetatable({}, Atmosphere)
  self.w, self.h = w, h
  self.lighting = lighting
  self.waterY = h - 26
  self.water = true
  self.time = 0
  self.fireflies = {}
  self.embers = {}
  self.splashes = {}
  self.sparks = {}
  self.marks = {}
  -- a few fireflies in the air, in the world: they stay where they are as the view moves, and the ones it leaves
  -- behind come back in on its other side
  for _ = 1, 10 do
    table.insert(self.fireflies, {
      x = random() * w, y = 80 + random() * (h - 160),
      phase = random() * 100, speed = 10 + random() * 14, pulse = math.pi, -- one slow pulse every 2 seconds
    })
  end
  -- motes on the breeze: bits of leaf tumbling along and pale seed fluff floating, in the world like the fireflies
  self.motes = {}
  for i = 1, 12 do
    table.insert(self.motes, { x = random() * w, y = random() * h, phase = random() * 100, leaf = i % 3 ~= 0 })
  end
  self.mist = {
    { y = h - 120, speed = 9, alpha = 0.10, scale = 1.0 },
    { y = h - 70, speed = -6, alpha = 0.13, scale = 1.3 },
    { y = h * 0.45, speed = 4, alpha = 0.05, scale = 1.6 },
  }
  return self
end

-- a new pane: clear passing particles; water is shown only in panes with nothing below them
-- level: where still, mirroring water stands instead of the murky strip at the bottom
function Atmosphere:reset(water, level)
  self.water = water
  self.waterY = level or self.h - 26
  self.mirror = level ~= nil
  self.embers, self.sparks, self.splashes, self.marks = {}, {}, {}, {}
end

-- the frog walked into the next pane: what is flying about moves with the world
function Atmosphere:shift(dx, dy)
  self.drift = (self.drift or 0) + dx -- keeps the mist where it was in the world
  for _, list in ipairs({ self.fireflies, self.motes, self.embers, self.sparks, self.splashes, self.marks }) do
    for _, p in ipairs(list) do p.x, p.y = p.x + dx, p.y + dy end
  end
end

function Atmosphere:splash(x)
  for _ = 1, 14 do
    table.insert(self.splashes, {
      x = x + (random() - 0.5) * 16, y = self.waterY,
      vx = (random() - 0.5) * 160, vy = -120 - random() * 200, life = 0.6,
    })
  end
end

-- glowing sparks and shell chips where the tongue knocks out an enemy
function Atmosphere:burst(x, y)
  for i = 1, 18 do
    local a = random() * math.pi * 2
    local v = 120 + random() * 260
    table.insert(self.sparks, {
      x = x, y = y, vx = math.cos(a) * v, vy = math.sin(a) * v - 120,
      life = 0.35 + random() * 0.35, max = 0.7, glow = i % 3 ~= 0,
    })
  end
end

-- the hit marker: a sharp star where the tongue lands, opening out from the middle as it fades. A hit that wounds gets
-- a small white one; one that finishes the mob off (kill) a bigger, warmer one with diagonal points
function Atmosphere:hitMark(x, y, kill)
  table.insert(self.marks, { x = x, y = y, kill = kill, t = 0, dur = kill and 0.2 or 0.12 })
end

-- vx, vy: the view's top-left in the world
function Atmosphere:update(dt, vx, vy)
  self.time = self.time + dt
  self.viewX = vx
  self.windShift = (self.windShift or 0) + Breeze.at(vx + self.w / 2) * 12 * dt -- the mist drifts with the breeze
  for _, m in ipairs(self.motes) do
    local t, wind = self.time + m.phase, Breeze.at(m.x)
    if m.leaf then -- carried along, tumbling and sinking slowly
      m.x = m.x + (wind * 46 + math.sin(t * 1.7) * 10) * dt
      m.y = m.y + (14 + math.sin(t * 2.3) * 16 - wind * 8) * dt
    else -- fluff: lighter, it floats and rises in a gust
      m.x = m.x + (wind * 30 + math.sin(t * 0.9) * 6) * dt
      m.y = m.y + (4 + math.sin(t * 0.7) * 8 - wind * 10) * dt
    end
    m.x = vx - 10 + (m.x - vx + 10) % (self.w + 20)
    m.y = vy - 10 + (m.y - vy + 10) % (self.h + 20)
  end
  for _, f in ipairs(self.fireflies) do
    local t = self.time + f.phase
    f.x = f.x + math.cos(t * 0.7) * f.speed * dt + math.sin(t * 1.9) * 6 * dt + Breeze.at(f.x) * 7 * dt
    f.y = f.y + math.sin(t * 0.9) * f.speed * 0.6 * dt
    f.x = vx - 10 + (f.x - vx + 10) % (self.w + 20)
    f.y = vy - 10 + (f.y - vy + 10) % (self.h + 20)
  end

  -- embers rise from torch flames
  for _, l in ipairs(self.lighting.lights) do
    if l.embers and random() < dt * 5 then
      table.insert(self.embers, {
        x = l.x + (random() - 0.5) * 6, y = l.y, vx = (random() - 0.5) * 20, vy = -30 - random() * 40,
        life = 0.8 + random() * 0.8, max = 1.6,
      })
    end
  end
  for i = #self.embers, 1, -1 do
    local e = self.embers[i]
    e.life = e.life - dt
    e.x = e.x + (e.vx + math.sin(self.time * 6 + i) * 12 + Breeze.at(e.x) * 22) * dt
    e.y = e.y + e.vy * dt
    if e.life <= 0 then table.remove(self.embers, i) end
  end
  for i = #self.marks, 1, -1 do
    local m = self.marks[i]
    m.t = m.t + dt
    if m.t >= m.dur then table.remove(self.marks, i) end
  end
  for i = #self.sparks, 1, -1 do
    local p = self.sparks[i]
    p.life = p.life - dt
    p.vx = p.vx * (1 - 3 * dt)
    p.vy = p.vy + 700 * dt
    p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
    if p.life <= 0 then table.remove(self.sparks, i) end
  end
  for i = #self.splashes, 1, -1 do
    local s = self.splashes[i]
    s.life = s.life - dt
    s.vy = s.vy + 900 * dt
    s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
    if s.life <= 0 or s.y > self.waterY + 4 then table.remove(self.splashes, i) end
  end
end

-- drawn inside the lit scene, between the background layers and the ground
function Atmosphere:drawWater()
  local lg = love.graphics
  local y0 = self.waterY
  if self.mirror then -- a hole in the picture: libs/lighting.lua fills it with the reflection
    lg.setBlendMode("replace")
    lg.setColor(0, 0, 0, 0)
    lg.rectangle("fill", 0, y0, self.w, self.h - y0)
    lg.setBlendMode("alpha")
    lg.setColor(1, 1, 1, 1)
    return
  end
  lg.setColor(0.05, 0.11, 0.11, 0.92)
  lg.rectangle("fill", 0, y0, self.w, self.h - y0)
  lg.setColor(0.09, 0.2, 0.19, 0.95)
  lg.rectangle("fill", 0, y0, self.w, 2)
  -- drifting ripples
  for i = 0, 11 do
    local y = y0 + 6 + (i % 3) * 6
    local x = ((i * 97 + self.time * (14 + (i % 4) * 5)) % (self.w + 80)) - 40
    lg.setColor(0.16, 0.3, 0.28, 0.7)
    lg.rectangle("fill", math.floor(x), y, 18 + (i % 3) * 8, 2)
  end
  lg.setColor(1, 1, 1, 1)
end

-- soft mist bands, drawn over the world but still inside the lit scene. They lie at a height on the screen but drift
-- through the world, so they pass by as the view moves along
function Atmosphere:drawMist()
  local lg = love.graphics
  local img = self.lighting.glowImg
  for _, m in ipairs(self.mist) do
    for k = -1, 3 do
      local x = ((self.time * m.speed + (self.windShift or 0) + k * 360 - (self.viewX or 0) + (self.drift or 0)) % (self.w + 360)) - 180
      lg.setColor(0.6, 0.75, 0.75, m.alpha)
      lg.draw(img, x - 200 * m.scale, m.y - 50 * m.scale, 0, 400 * m.scale / 64, 100 * m.scale / 64)
    end
  end
  lg.setColor(1, 1, 1, 1)
end

-- the motes on the breeze, in the lit scene. ox, oy: where the world is on screen
function Atmosphere:drawMotes(ox, oy)
  local lg = love.graphics
  for _, m in ipairs(self.motes) do
    local x, y = math.floor((m.x + ox) / 2) * 2, math.floor((m.y + oy) / 2) * 2
    if m.leaf then -- a leaf bit, turning: flat, then edge-on
      local flip = math.sin((self.time + m.phase) * 5) > 0
      lg.setColor(0.78, 0.74, 0.4)
      lg.rectangle("fill", x, y, flip and 4 or 2, 2)
      lg.setColor(0.56, 0.5, 0.26)
      if flip then lg.rectangle("fill", x + 2, y + 2, 2, 2) else lg.rectangle("fill", x, y + 2, 2, 2) end
    else
      lg.setColor(0.95, 0.94, 0.86, 0.8)
      lg.rectangle("fill", x, y, 2, 2)
    end
  end
  lg.setColor(1, 1, 1)
end

-- glowing particles, drawn additively after lighting. ox, oy: where the world is on screen
function Atmosphere:drawGlowing(ox, oy)
  local lg = love.graphics
  local L = self.lighting
  lg.setBlendMode("add")
  for _, f in ipairs(self.fireflies) do
    local a = 0.5 + 0.5 * math.sin(self.time * f.pulse + f.phase)
    a = a * a * 0.7
    L:glowAt(f.x + ox, f.y + oy, 6, 0.7, 1, 0.35, 0.4 * a)
    lg.setColor(0.95, 1, 0.6, a)
    lg.rectangle("fill", math.floor(f.x + ox), math.floor(f.y + oy), 2, 2)
  end
  for _, e in ipairs(self.embers) do
    local a = e.life / e.max
    lg.setColor(1, 0.55 + 0.3 * a, 0.2, a)
    lg.rectangle("fill", math.floor(e.x + ox), math.floor(e.y + oy), 2, 2)
  end
  for _, m in ipairs(self.marks) do
    local k = m.t / m.dur
    local x, y = math.floor((m.x + ox) / 2) * 2, math.floor((m.y + oy) / 2) * 2 -- on the art's 2 px grid
    local len = (m.kill and 26 or 14) * (0.6 + 0.4 * k) -- the points shoot out...
    local gap = len * k * 0.7                            -- ...and the middle empties as it fades
    local a = 1 - k * k
    L:glowAt(x, y, m.kill and 28 or 14, 1, 0.95, 0.7, (m.kill and 0.5 or 0.3) * a)
    if m.kill then lg.setColor(1, 0.9, 0.55, a) else lg.setColor(1, 1, 1, a) end
    local function spike(dx, dy, l)
      for r = gap, l, 2 do lg.rectangle("fill", x + math.floor(dx * r / 2) * 2, y + math.floor(dy * r / 2) * 2, 2, 2) end
    end
    spike(1, 0, len) spike(-1, 0, len) spike(0, 1, len) spike(0, -1, len)
    if m.kill then
      local d = len * 0.5
      spike(0.7, 0.7, d) spike(-0.7, 0.7, d) spike(0.7, -0.7, d) spike(-0.7, -0.7, d)
    end
  end
  for _, p in ipairs(self.sparks) do
    local a = math.min(1, p.life / 0.3)
    if p.glow then
      L:glowAt(p.x + ox, p.y + oy, 7, 0.85, 1, 0.35, 0.5 * a)
      lg.setColor(0.95, 1, 0.55, a)
    else
      lg.setColor(0.55, 0.45, 0.85, a)
    end
    lg.rectangle("fill", math.floor(p.x + ox), math.floor(p.y + oy), 2, 2)
  end
  lg.setBlendMode("alpha")
  for _, s in ipairs(self.splashes) do
    lg.setColor(0.5, 0.75, 0.7, s.life / 0.6)
    lg.rectangle("fill", math.floor(s.x + ox), math.floor(s.y + oy), 3, 3)
  end
  lg.setColor(1, 1, 1, 1)
end

return Atmosphere

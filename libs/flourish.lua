-- What every boss stirs up as it moves: dust, chips, light drawn in and thrown out, rings, the star that says "now", and the
-- pictures of itself it leaves behind when it is fast. Only to look at: nothing here touches anybody.
-- libs/boss.lua calls it (Boss:live), so a boss has all of it without asking.
local Flourish = {}
Flourish.__index = Flourish
local sin, cos, floor, max, min, pi = math.sin, math.cos, math.floor, math.max, math.min, math.pi
local MOST = 320

function Flourish.new(light, dust) return setmetatable({ list = {}, ghosts = {}, light = light, dust = dust, seed = 1 }, Flourish) end

-- its own chance, so that looks don't change what a boss does next
function Flourish:random(a, b)
  self.seed = (self.seed * 16807) % 2147483647
  return a + (b - a) * self.seed / 2147483647
end

function Flourish:add(p)
  if #self.list >= MOST then return end
  p.t = p.t or 0
  self.list[#self.list + 1] = p
  return p
end

-- n clouds along the floor from x, y, rolling out this fast. way: only to this side
function Flourish:puffs(x, y, n, speed, way)
  for i = 1, n do
    local d = way or i % 2 * 2 - 1
    local v = self:random(0.15, 1) * speed
    self:add({ kind = "puff", x = x + d * self:random(0, 16), y = y - self:random(1, 5), vx = d * v, vy = -self:random(8, 60) * (1.2 - v / speed), drag = 3.6, life = self:random(0.35, 0.8), size = self:random(4, 10) })
  end
end

function Flourish:chips(x, y, n, speed)
  for _ = 1, n do self:add({ kind = "chip", x = x + self:random(-20, 20), y = y, vx = self:random(-1, 1) * speed, vy = -self:random(0.3, 1) * speed, fall = 1100, floor = y, life = self:random(0.4, 0.9), size = self:random(0, 1) > 0.6 and 4 or 2 }) end
end

-- sparks thrown out all round, or about this angle
function Flourish:burst(x, y, n, speed, angle, wide)
  for i = 1, n do
    local a, v = angle and angle + self:random(-wide, wide) or i / n * 2 * pi + self:random(-0.2, 0.2), speed * self:random(0.4, 1)
    self:add({ kind = "spark", x = x, y = y, vx = cos(a) * v, vy = sin(a) * v, drag = 4.5, life = self:random(0.2, 0.5) })
  end
end

function Flourish:ring(x, y, r, flat, wait, life) self:add({ kind = "ring", x = x, y = y, r = r, flat = flat or 1, t = -(wait or 0), life = life or 0.4 }) end
function Flourish:star(x, y, size) self:add({ kind = "star", x = x, y = y, size = size, life = 0.2 }) end
-- a stroke through the air, from one angle to another around x, y: r far out and so wide in the middle
function Flourish:arc(x, y, r, from, to, wide, life) self:add({ kind = "arc", x = x, y = y, r = r, from = from, to = to, wide = wide or 26, life = life or 0.24 }) end
-- light on its way up
function Flourish:ember(x, y, speed) self:add({ kind = "ember", x = x, y = y, vx = self:random(-14, 14), vy = -self:random(0.5, 1) * speed, sway = self:random(0, 6), life = self:random(0.6, 1.3) }) end
-- light on its way in, to wherever the boss is by then
function Flourish:inward(far) self:add({ kind = "in", a = self:random(0, 2 * pi), r = self:random(0.6, 1) * far, life = self:random(0.28, 0.45) }) end

-- hx, hy: the middle of the boss. ground: how high the floor is
function Flourish:update(dt, hx, hy, ground)
  self.hx, self.hy, self.floor = hx, hy, ground
  local list = self.list
  for i = #list, 1, -1 do
    local p = list[i]
    p.t = p.t + dt
    if p.t > p.life then list[i] = list[#list] list[#list] = nil
    elseif p.vx then
      if p.drag then local k = 1 - min(1, p.drag * dt) p.vx, p.vy = p.vx * k, p.vy * k end
      if p.fall then p.vy = p.vy + p.fall * dt end
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      if p.floor and p.y > p.floor then p.y, p.vx, p.vy = p.floor, p.vx * 0.5, -p.vy * 0.3 end
    end
  end
  for i = #self.ghosts, 1, -1 do
    self.ghosts[i].t = self.ghosts[i].t + dt
    if self.ghosts[i].t > 0.24 then table.remove(self.ghosts, i) end
  end
end

-- a boss with a sheet of its own (tools/spriteGen/magic.js) has all of this as pixel art. n: which picture of that name, from 0
local WAYS = 24 -- so many directions its rings and sparks are drawn in
function Flourish.way(angle) return floor(angle / (2 * pi) * WAYS + 0.5) % WAYS end
function Flourish:stamp(name, n, x, y, flip, r) self.sheet:draw(self.sheet.keys[name] + n, floor(x + 0.5), floor(y + 0.5), r or 0, flip or 1) end
-- the same, k (0..1) of the way through its pictures
function Flourish:play(name, k, x, y, flip, r)
  local s = self.sheet
  self:stamp(name, floor(max(0, min(1, k)) * (s.byKey[s.keys[name]][3] - 1) + 0.5), x, y, flip, r)
end
-- a ring on its way out, u (0..1) through its life: of pieces that each point outward. A flat one runs along the floor to both sides
function Flourish:circle(x, y, r, u, flat)
  local fade = min(2, floor(u * 3))
  if (flat or 1) < 0.5 then
    for i = 0, 2 do for d = -1, 1, 2 do self:stamp("wave", (d > 0 and 0 or WAYS / 2) * 3 + min(2, fade + i), x + d * r * (1 - 0.13 * i), y - 5) end end
    return
  end
  local n = max(8, floor(2 * pi * r / 24))
  for i = 0, n - 1 do
    local a = i / n * 2 * pi
    self:stamp("wave", Flourish.way(a) * 3 + fade, x + cos(a) * r, y + sin(a) * r * (flat or 1))
  end
end

-- what the light of the room falls on. x0, x1: nothing past the walls
function Flourish:draw(x0, x1)
  local lg, c = love.graphics, self.dust
  for _, p in ipairs(self.list) do
    if (p.kind == "puff" or p.kind == "chip") and p.x > x0 + 4 and p.x < x1 - 4 then
      local u = p.t / p.life
      if p.kind == "chip" then
        lg.setColor(c[1] * 0.8, c[2] * 0.8, c[3] * 0.8, min(1, (1 - u) * 4))
        lg.rectangle("fill", floor(p.x), floor(p.y) - p.size, p.size, p.size)
      elseif self.sheet then
        lg.setColor(1, 1, 1)
        self:play("puff", p.size < 6 and 0.3 + 0.7 * u or u, p.x, min(p.y, self.floor or p.y))
      else
        local r = max(1, floor(p.size * (0.5 + 0.9 * u ^ 0.5)))
        local x, y, small = floor(p.x), floor(p.y - r * 0.6), floor(r * 0.6)
        lg.setColor(c[1], c[2], c[3], 0.5 * (1 - u) ^ 1.3)
        lg.rectangle("fill", x - r, y - small, 2 * r, 2 * small)
        lg.rectangle("fill", x - small, y - r, 2 * small, 2 * r)
      end
    end
  end
  lg.setColor(1, 1, 1)
end

-- what shines by itself, drawn additively over the lit room. ox, oy: the room's place on the screen
function Flourish:glow(lighting, ox, oy)
  local lg, c = love.graphics, self.light
  for _, g in ipairs(self.ghosts) do
    local k = (1 - g.t / 0.24) * min(1, (math.abs(g.hx - self.hx) + math.abs(g.hy - self.hy)) / 60) ^ 0.5 -- none on top of itself
    lg.setColor(c[1], c[2], c[3], 0.4 * k * k)
    g.figure:draw(g.i, g.x + ox, g.y + oy, g.r, g.sx, g.sy, g.ox, g.oy, g.row)
  end
  for _, p in ipairs(self.list) do
    local u, kind = max(0, p.t) / p.life, p.kind
    if p.t < 0 then -- not yet
    elseif self.sheet then self:pixels(p, u, lighting, ox, oy)
    elseif kind == "spark" then
      lg.setColor(c[1], c[2], c[3], 1 - u)
      lg.setLineWidth(u < 0.5 and 2 or 1)
      lg.line(p.x + ox, p.y + oy, p.x - p.vx * 0.045 + ox, p.y - p.vy * 0.045 + oy)
    elseif kind == "ember" then
      local x, k = p.x + sin(p.t * 4 + p.sway) * 6 + ox, min(1, u * 5) * (1 - u)
      lighting:glowAt(x, p.y + oy, 8, c[1], c[2], c[3], 0.6 * k)
      lg.setColor(1, 0.96, 0.86, k)
      lg.rectangle("fill", floor(x), floor(p.y + oy), 2, 2)
    elseif kind == "in" then
      local far, k = p.r * (1 - u) ^ 1.8, min(1, u * 3)
      local ca, sa = cos(p.a + u), sin(p.a + u)
      if self.hy + sa * far * 0.8 > self.floor then k = 0 end -- not out of the ground
      lg.setColor(c[1], c[2], c[3], 0.85 * k)
      lg.setLineWidth(1)
      lg.line(self.hx + ca * far + ox, self.hy + sa * far * 0.8 + oy, self.hx + ca * (far * 1.18 + 3) + ox, self.hy + sa * (far * 1.18 + 3) * 0.8 + oy)
      lighting:glowAt(self.hx + ca * far + ox, self.hy + sa * far * 0.8 + oy, 6, c[1], c[2], c[3], 0.6 * k)
    elseif kind == "ring" then
      local out = 1 - (1 - u) ^ 3
      lg.setColor(c[1], c[2], c[3], 0.7 * (1 - u))
      lg.setLineWidth(1 + 3 * (1 - u))
      lg.ellipse("line", p.x + ox, p.y + oy, 6 + p.r * out, (6 + p.r * out) * p.flat)
    elseif kind == "arc" then
      local head, a = min(1, u * 2.6), p.to - p.from
      for i = 0, 19 do -- thin where it began, and gone from there first
        local v, w = i / 20, (i + 1) / 20
        if w <= head then
          local k = max(0, v / head - max(0, u - 0.35) * 1.3)
          local x1, y1, x2, y2 = cos(p.from + a * v), sin(p.from + a * v), cos(p.from + a * w), sin(p.from + a * w)
          local r1, r2 = p.r - p.wide * sin(pi * v / head) ^ 0.7, p.r - p.wide * sin(pi * min(1, w / head)) ^ 0.7
          lg.setColor(c[1], c[2], c[3], 0.6 * k * (1 - u))
          lg.polygon("fill", p.x + x1 * p.r + ox, p.y + y1 * p.r + oy, p.x + x2 * p.r + ox, p.y + y2 * p.r + oy, p.x + x2 * r2 + ox, p.y + y2 * r2 + oy, p.x + x1 * r1 + ox, p.y + y1 * r1 + oy)
          lg.setColor(1, 0.97, 0.88, k * (1 - u))
          lg.setLineWidth(2)
          lg.line(p.x + x1 * p.r + ox, p.y + y1 * p.r + oy, p.x + x2 * p.r + ox, p.y + y2 * p.r + oy)
        end
      end
    elseif kind == "star" then
      local s = p.size * sin(pi * min(1, u * 0.85 + 0.15))
      lighting:glowAt(p.x + ox, p.y + oy, s, c[1], c[2], c[3], 0.8)
      lg.setColor(1, 1, 0.94, 1 - u * u)
      local x, y, w = floor(p.x + ox), floor(p.y + oy), max(1, s * 0.09)
      lg.polygon("fill", x - s, y, x, y - w, x + s, y, x, y + w)
      lg.polygon("fill", x, y - s, x + w, y, x, y + s, x - w, y)
    end
  end
  lg.setLineWidth(1)
  lg.setColor(1, 1, 1)
end

function Flourish:pixels(p, u, lighting, ox, oy)
  local lg, c, kind = love.graphics, self.light, p.kind
  lg.setColor(1, 1, 1)
  if kind == "spark" then self:stamp("spark", Flourish.way(math.atan2(p.vy, p.vx)) * 3 + min(2, floor(u * 3)), p.x + ox, p.y + oy)
  elseif kind == "ember" then
    local x, k = p.x + sin(p.t * 4 + p.sway) * 6 + ox, min(1, u * 5) * (1 - u)
    lighting:glowAt(x, p.y + oy, 8, c[1], c[2], c[3], 0.4 * k)
    lg.setColor(1, 1, 1)
    self:play("mote", u, x, p.y + oy)
  elseif kind == "in" then
    local far, a = p.r * (1 - u) ^ 1.8, p.a + u
    local y = self.hy + sin(a) * far * 0.8
    if y <= self.floor then self:stamp("spark", Flourish.way(a + pi) * 3 + (u < 0.3 and 2 or 1), self.hx + cos(a) * far + ox, y + oy) end
  elseif kind == "ring" then self:circle(p.x + ox, p.y + oy, 6 + p.r * (1 - (1 - u) ^ 3), u, p.flat)
  elseif kind == "arc" then self:play("arc", u, p.x + ox, p.y + oy, p.to > p.from and 1 or -1) -- its reach is in the sheet
  elseif kind == "star" then
    lighting:glowAt(p.x + ox, p.y + oy, p.size, c[1], c[2], c[3], 0.4)
    lg.setColor(1, 1, 1)
    self:play("star", u, p.x + ox, p.y + oy)
  end
end

return Flourish

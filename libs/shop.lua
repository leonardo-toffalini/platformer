local Pictures = require("libs.pictures")
local Sound = require("libs.sound")

-- The room of the travelling trader: an old snail, the bell tent it sells from, and a pond to swim in. What it sells: libs/stall.lua. A pane has one
-- if its layout says so: shop = { snail = , tent = , pool = }, where they stand, in pixels from the left. The pool is dug where the layout has "_".
-- Everything in it is drawn picture by picture (tools/spriteGen/shop), going round in 64 of them.
local Shop = {}
Shop.__index = Shop

local T = {
  near = 120,     -- pixels from the tent: here the snail shows the frog what it has
  linger = 0.25,  -- seconds, and it has to stay that long
  leave = 70,     -- so far off and on the way out, the snail says goodbye
  serve = 95,     -- so near the tent, the frog can see what is for sale
  forget = 12,    -- seconds after a goodbye until it greets the frog again
}
local CELL, ROUND = 32, 64
local REACH = 70 -- half as wide as the pool, as edgeAt in tools/spriteGen/shop/glade.js

-- { what, x, how bright, turned around, how far up }: behind the ground, and before it. Each sways in its own time
local BACK = { { "rootsA", 158, 0.42, false, 84 }, { "rootsC", 850, 0.5, true, 56 }, { "rootsB", 610, 0.4, false, 40 }, { "mid", 512, 0.55 }, { "tall", 878, 0.75, true } }
local FRONT = { { "small", 890, 0.9, true }, { "small", 52, 0.7 } }
local DARK, DEEP = { 14, 34, 40 }, { 16, 40, 38 }
-- a drop falls from the big bellflower, once in every round
local DROP = { x = 773, top = -144, from = 0.1, falls = 0.205, lands = 0.3 }
local SPRAY = { { -1, 0.75 }, { -0.4, 1.15 }, { 0.45, 1 }, { 1, 0.65 } }

local pictures -- of all shops: there is one snail

---------------------------------------------------------------- the pool

local function edgeAt(x)
  if math.abs(x) >= REACH then return 0 end
  return 60 * (1 - (math.abs(x) / REACH) ^ 2.7) ^ 0.62 * (1 + 0.035 * math.sin(x * 0.05 + 2.2)) + 0.6 * math.sin(x * 0.17)
end
-- how deep the bed lies x pixels from the middle, as bedAt in glade.js
local function bedAt(x)
  return math.max(0, edgeAt(x) - math.max(0, 7 + 3 * math.sin(x * 0.06 + 0.6) + 1.5 * math.sin(x * 0.17)) * math.max(0, 1 - (math.abs(x) / 58) ^ 4))
end

-- the bed of a pane's pool, for the frog to stand on: a list of { x, y, w, h }. raw: the letters of the pane
function Shop.bed(raw, middle)
  local list, STEP = {}, 4
  for c = 0, 29 do
    local top, foot
    for r = 0, 19 do if raw[r][c] == "_" then top, foot = top or r * CELL, (r + 1) * CELL end end
    for x = c * CELL, top and (c + 1) * CELL - STEP or -1, STEP do
      local y = math.min(foot, math.floor(top + bedAt(x + STEP / 2 - middle)))
      local last = list[#list]
      if last and last.y == y and last.x + last.w == x then last.w = last.w + STEP
      elseif y < foot then list[#list + 1] = { x = x, y = y, w = STEP, h = foot - y } end
    end
  end
  return list
end

-- whether x, y of its pane has to stay in sight, so that no plants grow before it: the pool and the way into the tent
function Shop:clear(x, y)
  return y < self.y + 3 * CELL and (math.abs(x - self.pool) < REACH + 14 or math.abs(x - self.tent) < 56 and y < self.y + 24)
end

---------------------------------------------------------------- the snail

function Shop.new(def, raw)
  local ground
  for r = 19, 0, -1 do for c = 0, 29 do if raw[r][c] == "_" then ground = r * CELL end end end
  return setmetatable({ snail = def.snail, tent = def.tent, pool = def.pool, y = ground, t = 0, doing = "idle", f = 0, close = 0, key = 0, since = 99, rings = {}, spray = {} }, Shop)
end

-- the pictures of a round that lie between how it rests in it and the start of a gesture: four from each eighth
local BRIDGE = 4

-- what the snail does next, once its picture has had its time
function Shop:step()
  self.f = self.f + 1
  if self.doing == "idle" then
    self.f = self.f % ROUND
    if self.wants and self.f % (ROUND / 8) == 0 then
      if self.f == 0 then self.doing, self.wants = self.wants, nil
      else self.doing, self.f = "settle", (self.f / (ROUND / 8) - 1) * BRIDGE end
    end
  elseif self.doing == "settle" then
    if self.f % BRIDGE == 0 then self.doing, self.f, self.wants = self.wants, 0, nil end
  elseif self.f >= self.last[self.doing] then -- its last picture is the first of the round
    self.said, self.doing, self.f = self.doing, "idle", 0
  end
end

-- frog: the player, in this pane's pixels, or nil if it isn't in it
function Shop:meet(dt, frog)
  self.since = self.since + dt
  local x = frog and frog.x + frog.w / 2
  if not x or math.abs(x - self.tent) >= T.near then self.served = false end
  self.key = math.max(0, math.min(1, self.key + (frog and self:serves(frog) and 5 or -5) * dt))
  self.close = x and math.abs(x - self.tent) < T.near and self.close + dt or 0
  if not self.met then
    if not self.served and self.close > T.linger and self.since > T.forget then self.met, self.wants = true, "open" end
  elseif self.doing == "idle" and not self.wants and (not x or x < self.tent - T.leave and frog.vx < 0) then
    self.met, self.since = false, 0
    if x then self.wants = "bye" end
  end
end

-- whether the frog stands where it is served
function Shop:serves(frog)
  local feet = frog.y + frog.h
  return math.abs(frog.x + frog.w / 2 - self.tent) < T.serve and feet > self.y - 40 and feet < self.y + 6
end
-- the frog has looked at what there is and turns away: a goodbye, and no new greeting before it has been away
function Shop:farewell() self.met, self.served, self.since, self.wants = false, true, 0, "bye" end

function Shop:update(dt, frog)
  pictures = pictures or Pictures.new("sprites/shop")
  pictures:read()
  pictures:take()
  self.last = self.last or { open = pictures.things.open.n - 1, bye = pictures.things.bye.n - 1 }
  local before = math.floor(self.t * 1000 / pictures.ms)
  self.t = self.t + dt
  if math.floor(self.t * 1000 / pictures.ms) > before then self:step() end
  self:meet(dt, frog)
  self:wet(dt, frog)
end

---------------------------------------------------------------- the water

-- how deep the frog's feet are in the pool, or nil
function Shop:depth(frog)
  local x, feet = frog.x + frog.w / 2 - self.pool, frog.y + frog.h - self.y
  if math.abs(x) < REACH - 4 and feet > 0 and feet < 80 then return feet end
end

-- the frog goes in or comes out: it splashes, and rings go over the water
function Shop:wet(dt, frog)
  local deep = frog and self:depth(frog) or 0
  local inside = deep > 6
  if frog and inside ~= (self.inside or false) and math.abs(frog.vy) > 60 then
    local x, k = frog.x + frog.w / 2, math.min(1, math.abs(frog.vy) / 500)
    Sound.play("splash", 1.15)
    self.rings[#self.rings + 1] = { x = x - self.pool, t = 0, wide = 22 + 26 * k }
    for i = 1, 5 + 7 * k do
      local a = (love.math.random() - 0.5) * 2
      self.spray[#self.spray + 1] = { x = x + a * 12, y = self.y - 2, vx = a * 70, vy = -(70 + 150 * k) * (1.1 - math.abs(a) * 0.6) * (0.6 + 0.4 * love.math.random()) }
    end
  end
  self.inside = inside
  for i = #self.rings, 1, -1 do local r = self.rings[i] r.t = r.t + dt / 1.6 if r.t > 1 then table.remove(self.rings, i) end end
  for i = #self.spray, 1, -1 do
    local s = self.spray[i]
    s.vy = s.vy + 620 * dt
    s.x, s.y = s.x + s.vx * dt, s.y + s.vy * dt
    if s.y > self.y then table.remove(self.spray, i) end
  end
end

---------------------------------------------------------------- drawing

-- where the round is, in pictures. late: so many of them behind
local function now(self, late) return (math.floor(self.t * 1000 / pictures.ms) + (late or 0)) % ROUND end
-- plant i of BACK or FRONT: which picture it shows
local function sway(self, i, late, name) return now(self, name == "tall" and 0 or 17 * (i - 1) + late) end

-- behind the ground of the pane
function Shop:drawBack()
  pictures = pictures or Pictures.new("sprites/shop")
  pictures:ready()
  love.graphics.setColor(1, 1, 1)
  pictures:draw("ribs", 0, 0, self.y, false, 0.27, DEEP)
  for i, p in ipairs(BACK) do pictures:draw(p[1], sway(self, i, 0, p[1]), p[2], p[5] and p[5] + 244 or self.y, p[4], p[3], DARK) end
end

-- the slime it left as it came in, from the opening to its tail: where nothing has dried yet it shines
local SLIME = { { 0.24, 0.52, 0.41 }, { 0.45, 0.72, 0.53 }, { 0.71, 0.89, 0.66 } }
local function trail(from, to, y)
  for x = from, to, 2 do
    local wet = 0.5 + 0.5 * math.sin(x * 0.071) * math.sin(x * 0.023 + 1) + 0.25 * math.sin(x * 0.31)
    if wet > 0.22 then
      love.graphics.setColor(SLIME[wet > 0.86 and 3 or wet > 0.5 and 2 or 1])
      love.graphics.rectangle("fill", x, y, 2, wet > 0.62 and 2 or 1)
    end
  end
end

function Shop:draw()
  trail(-124, self.snail - 236, self.y)
  love.graphics.setColor(1, 1, 1)
  for i, p in ipairs(FRONT) do pictures:draw(p[1], sway(self, i, 9), p[2], self.y + 1, p[4], p[3], DARK) end
  pictures:draw("bundles", 0, 118, self.y + 1, false, 0.62, DARK)
  pictures:draw("tent", now(self), self.tent, self.y + 1)
  pictures:draw(self.doing, self.f, self.snail, self.y + 1)
  pictures:draw("pond", now(self), self.pool, self.y + 1)
end

-- the water before the frog
function Shop:drawWater()
  local lg, x, y = love.graphics, self.pool, self.y + 1
  lg.setColor(1, 1, 1)
  pictures:draw("veil", 0, x, y)
  pictures:draw("water", now(self), x, y)
  for _, r in ipairs(self.rings) do -- ovals that open and fade, as those of the drop
    local wide = 6 + r.wide * (1 - (1 - r.t) ^ 1.7)
    local high = math.min(5.4, wide * 0.16)
    lg.setColor(0.7, 0.9, 0.72, 0.8 * (1 - r.t))
    for X = -math.floor(wide), math.floor(wide) do
      local h, at = high * math.sqrt(1 - (X / wide) ^ 2), r.x + X
      if at * at / 4900 < 0.84 then
        lg.rectangle("fill", math.floor(x + at), math.floor(y + 1.5 - h), 1, 1)
        lg.rectangle("fill", math.floor(x + at), math.floor(y + 1.5 + h), 1, 1)
      end
    end
  end
  lg.setColor(0.8, 1, 0.92)
  for _, s in ipairs(self.spray) do lg.rectangle("fill", math.floor(s.x), math.floor(s.y), 2, 2) end
  local t = self.t * 1000 / pictures.ms / ROUND % 1
  local top = self.y + DROP.top
  if t > DROP.from and t < DROP.lands then -- it gathers at the petal's edge, then falls straight
    local u = math.max(0, (t - DROP.falls) / (DROP.lands - DROP.falls))
    local size = u > 0 and 3 or math.min(3, 1 + math.floor((t - DROP.from) / 0.035))
    lg.setColor(0.62, 0.9, 0.82)
    lg.rectangle("fill", DROP.x, math.floor(top + (self.y - 2 - top) * u * u) - size + 1, 2, size)
    lg.setColor(0.95, 1, 0.98)
    if size > 1 then lg.rectangle("fill", DROP.x, math.floor(top + (self.y - 2 - top) * u * u), 1, 1) end
  elseif t >= DROP.lands and t < DROP.lands + 0.1 then
    local u = (t - DROP.lands) / 0.1
    lg.setColor(0.8, 1, 0.92)
    for _, d in ipairs(SPRAY) do local n = u < 0.45 and 2 or 1 lg.rectangle("fill", math.floor(DROP.x + d[1] * (3 + 10 * u)), math.floor(self.y - 4 - 30 * u * (1 - u) * d[2]), n, n) end
  end
  lg.setColor(1, 1, 1)
end

-- calls fn(x, y, how big, how bright) for every lamp in the flowers
local function lamps(self, fn)
  for l, list in ipairs({ BACK, FRONT }) do for i, p in ipairs(list) do
    local t = pictures.things[p[1]]
    for _, g in ipairs(t.glows and t.glows[sway(self, i, l == 2 and 9 or 0, p[1]) + 1] or {}) do fn(p[2] + (p[4] and -g[1] or g[1]), self.y + 1 + g[2], g[3], p[3]) end
  end end
end

function Shop:addLights(list)
  local y, w = self.y + 1, self.t * 1000 / pictures.ms / ROUND * 2 * math.pi
  local function add(x, up, radius, r, g, b, k) list[#list + 1] = { x = x, y = y - up, radius = radius, color = { r * (k or 1), g * (k or 1), b * (k or 1) } } end
  add(self.tent, 70, 200, 0.5, 0.42, 0.42)
  add(self.snail + 95, 120, 190, 0.42, 0.4, 0.36)
  add(self.snail - 40, 125, 210, 0.44, 0.42, 0.38)
  local n = 0
  lamps(self, function(x, ly, size, bright)
    local k = bright * (1 + 0.1 * math.sin(2 * w + n * 2) + 0.05 * math.sin(5 * w + n))
    n = n + 1
    add(x, y - ly, 34 + size * 1.1, 0.62, 0.5, 0.42, k)
  end)
  add(-30, 20, 120, 0.3, 0.42, 0.34) -- on the slime at the way in
  add(self.pool, 9, 130, 0.2, 0.34, 0.32)
  add(self.pool, -49, 105, 0.62, 0.68, 0.6, 1 + 0.05 * math.sin(w) + 0.03 * math.sin(3 * w))
end

function Shop:drawGlow(lighting, ox, oy)
  love.graphics.setBlendMode("add")
  lighting:glowAt(self.tent + ox, self.y - 44 + oy, 80, 1, 0.6, 0.2, 0.05)
  lamps(self, function(x, y, _, bright) lighting:glowAt(x + ox, y + oy, 20, 1, 0.65, 0.25, 0.09 * bright) end)
  love.graphics.setBlendMode("alpha")
  love.graphics.setColor(1, 1, 1)
end

Shop.T = T
return Shop

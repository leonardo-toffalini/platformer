local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")
local Obstacle = require("libs.obstacle")

-- The Swallower, guardian of the Flagmead: a grass snake who was given a light once, and has never been full since. What looks like islands in
-- her pool is her. The question is where the rest of her is: you stand on her, and what you stand on is about to move. Everything she
-- swallowed shines through her skin, and runs to where she is going to be. Designed in concept/bosses/later.md, on the rules all bosses share
-- (libs/boss.lua). Her head is a sheet (tools/spriteGen/swallower.js); her body is a ribbon of her skin along whatever line she lies in.
-- Her light gives the spit (libs/spit.lua).
local Swallower = Boss:extend()
Swallower.gives, Swallower.learn = "spit", "F or left trigger: let a light go"

local T = {
  wakeTime = 2.4, metTime = 0.9, asks = 6.5, dark = 2.1, -- asks: how long she waits with her mouth open
  health = 60, breakEvery = 10, halfway = 2, faster = 0.85,
  strike = { tell = 0.95, open = 1.35, from = -2000, to = 2000 },
  weight = { tell = 1, open = 1.35, from = -2000, to = 2000 },
  gulp = { tell = 1, open = 1.4, from = -2000, to = 2000 },
  lump = { tell = 1.1, open = 2.7, from = -2000, to = 2000 },
  tail = { tell = 0.85, open = 1.4, from = -2000, to = 2000 },
  noose = { tell = 0.95, open = 1.45, from = -2000, to = 2000 },
  back = 270, speed = 1150,                                   -- the strike: from how far, and how fast
  high = 305, falls = 0.15, wide = 60,                        -- her weight: from how high, how quickly, and half as wide as that
  rises = 0.2, stands = 0.4, gulpWide = 56, gulpHigh = 175,
  lumps = 2, lumpEvery = 0.8, lumpSpeed = 430, lumpWide = 40, lumpHigh = 34,
  tailSpeed = 900, tailWide = 130, tailLow = 58, tailHigh = 150, -- over a frog that stays down
  loop = 165, tight = 16, closes = 0.36, holds = 0.16, loopHigh = 76,
  warns = 0.8, sinks = 0.95, comesUp = 1.5, depth = 200,      -- her coils: how long before one goes, how fast it goes down and up, and how far
  gives = 4.6,                                                -- the end
}
Swallower.T = T
Swallower.CHAIN = { strike = "tail", weight = "noose", gulp = "strike", tail = "strike" }
Swallower:states({ "strike", "weight", "gulp", "lump", "tail", "noose" }, "strike weight gulp", "tail")
for _, s in ipairs({ "ask", "dark", "giving" }) do Swallower.SOFT[s] = true end
Swallower.UNHURT.giving = true
Swallower.flash = 0.3 -- her neck flashes with her (libs/impact.lua)
Swallower.LIGHT, Swallower.DUST = { 1, 0.78, 0.38 }, { 0.46, 0.56, 0.5 }
local W, H, LIES = 112, 54, 27 -- her head, and how high its middle is when it lies on a bank
local N = 6                    -- the points her neck goes through, from the water up to the back of her head
local around, through, touching = Boss.around, Boss.through, Boss.touching
local K
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function mix(a, b, k) return a + (b - a) * k end
local function smooth(k) k = clamp(k, 0, 1) return k * k * (3 - 2 * k) end

---------------------------------------------------------------- her skin round a line

local ribbon = {}
do
  local mesh, skins
  local function load() -- two pictures side by side, each of which has to go on without end
    skins = {}
    local both = love.image.newImageData("sprites/enemies/swallower-skin.png")
    for i = 0, 1 do
      local one = love.image.newImageData(128, 64)
      one:paste(both, 0, 0, i * 128, 0, 128, 64)
      skins[i] = love.graphics.newImage(one)
      skins[i]:setWrap("repeat", "clamp")
    end
    mesh = love.graphics.newMesh(400, "strip", "stream")
  end
  -- a smooth line through points { x, y }: samples { x, y, s } with s the length so far
  function ribbon.line(points, each)
    local out, s = {}, 0
    for i = 1, #points - 1 do
      local a, b, c, d = points[math.max(1, i - 1)], points[i], points[i + 1], points[math.min(#points, i + 2)]
      for j = 0, each - (i < #points - 1 and 1 or 0) do
        local t = j / each
        local function at(k) return 0.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t * t * t) end
        local x, y, last = at(1), at(2), out[#out]
        if last then s = s + math.sqrt((x - last[1]) ^ 2 + (y - last[2]) ^ 2) end
        out[#out + 1] = { x, y, s }
      end
    end
    return out, s
  end
  -- wide(u, x, y): half as wide as it is there, u from 0 to 1 along it. slide: moves the scales along. shade(u, x, y): how light
  function ribbon.draw(line, wide, shed, slide, flip, shade)
    if not mesh then load() end
    local total, list = line[#line][3], {}
    for i, p in ipairs(line) do
      local a, b = line[math.max(1, i - 1)], line[math.min(#line, i + 1)]
      local dx, dy = b[1] - a[1], b[2] - a[2]
      local l = math.max(0.01, math.sqrt(dx * dx + dy * dy))
      local w = wide(p[3] / total, p[1], p[2]) * (flip and -1 or 1)
      local nx, ny, c = dy / l * w, -dx / l * w, shade and shade(p[3] / total, p[1], p[2]) or 1
      local u = (p[3] + (slide or 0)) / 128
      list[#list + 1] = { p[1] + nx, p[2] + ny, u, 1 / 64, c, c, c, 1 }
      list[#list + 1] = { p[1] - nx, p[2] - ny, u, 63 / 64, c, c, c, 1 }
    end
    mesh:setTexture(skins[shed and 1 or 0])
    mesh:setVertices(list)
    mesh:setDrawRange(1, #list)
    love.graphics.draw(mesh)
  end
end

-- draws it above the water, and what is under it as a shadow
local function afloat(water, draw)
  local lg = love.graphics
  local cx, cy, cw, ch = lg.getScissor()
  local x0, y0 = lg.transformPoint(-100, -400)
  local x1, y1 = lg.transformPoint(1100, water + 1)
  lg.intersectScissor(x0, y0, x1 - x0, math.max(0, y1 - y0))
  draw()
  if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
end

---------------------------------------------------------------- a coil of hers: an island, as long as she lies still

local Coil = setmetatable({}, { __index = Obstacle }) -- carries the frog as the logs do
Coil.__index = Coil
function Coil.new(of, spot, n)
  local c = setmetatable({ of = of, n = n, o = { ch = "+", x = spot.x, y = spot.y, w = spot.w, h = 14 }, load = 0 }, Coil)
  c.solid = { w = spot.w, h = 14, oneway = true, slick = true, moving = true, draw = function(s) love.graphics.rectangle("line", s.x, s.y, s.w, s.h) end }
  c:still()
  return c
end
function Coil:still() self.t, self.low, self.dip, self.down, self.soon, self.trod = 0, 0, 0, false, nil, false self.solid.x, self.solid.y = self:at() end
function Coil:middle() return self.o.x + self.o.w / 2 end
function Coil:at() return self.o.x, math.floor(self.o.y + self.dip + self.low * self.low * T.depth + 0.5) end
function Coil:phase() end
function Coil:light() return { x = self:middle(), y = self.solid.y + 20, radius = 150, color = { 0.4, 0.44, 0.34 } } end
function Coil:update(dt, player, still, ox, oy)
  self.trod = player.grounded and math.abs(player.y + player.h - self.solid.y - oy) < 2 and player.x + player.w > self.solid.x + ox and player.x < self.solid.x + ox + self.solid.w
  Obstacle.update(self, dt, player, still, ox, oy)
end
-- how it moves, told by her
function Coil:lie(dt)
  self.dip = self.dip + ((self.trod and 5 or 0) - self.dip) * math.min(1, 9 * dt)
  if self.soon then
    self.soon = self.soon - dt
    if self.soon <= 0 then self.soon, self.down = nil, true Sound.play("splash", 0.6) end
  end
  self.low = clamp(self.low + (self.down and T.sinks * self.fast or -T.comesUp * (self.of.mercy and 5 or 1)) * dt, 0, 1)
end
function Coil:sink(at, fast) if not self.down then self.soon, self.fast = at, fast or 1 end end
function Coil:rise() self.soon, self.down = nil, false end
function Coil:lights() return self.soon and clamp(self.soon / T.warns * 1.4 - 0.4, 0, 1) or self.down and 0 or 1 - self.low end
function Coil:draw()
  local of, m, y = self.of, self:middle(), self.solid.y
  if self.low >= 1 then return end
  local shake = self.soon and math.sin(of.clock * 46) * 1.6 or 0
  m = m + shake
  local b, r, shed = self.o.w / 2, 27 - 7 * of.thin, of.state == "dead"
  local breath = math.sin(of.clock * 1.3 + self.n * 2) * 1.2
  afloat(of.arena.water, function()
    love.graphics.setColor(1, 1, 1)
    local line = ribbon.line({ { m - b - 26, y + 240 }, { m - b - 22, y + 120 }, { m - b - 6, y + 50 }, { m - b + 24, y + r + 1 }, { m + b - 24, y + r + 1 }, { m + b + 6, y + 50 }, { m + b + 22, y + 120 }, { m + b + 26, y + 240 } }, 7)
    ribbon.draw(line, function(_, x) return r + breath + of:bulge(x) end, shed, self.n * 47 + (self.down and self.low * 90 or 0), false, function(_, _, py) return clamp(1.02 - (py - y) / 190, 0.35, 1) end)
    of.figure:draw(of.figure:frame({}, K.tuft + self.n - 1, 0), math.floor(m), y + 5, math.sin(of.clock * 1.1 + self.n) * 0.015, b / 50, 1, nil, nil, shed and 1 or 0)
  end)
  love.graphics.setColor(0.42, 0.62, 0.56, 0.7 * (1 - self.low)) -- where the water meets her
  for i = -1, 1, 2 do love.graphics.rectangle("fill", math.floor(m + i * (b + 24) - 34 + math.sin(of.clock * 2 + i) * 3), of.arena.water, 68, 2) end
  love.graphics.setColor(1, 1, 1)
end

---------------------------------------------------------------- the snake

local function load()
  if K then return end
  Swallower.figure = Figure.load("swallower")
  K = Swallower.figure.keys
end

function Swallower:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self.coils = {}
  for i, c in ipairs(arena.coils) do self.coils[i] = Coil.new(self, c, i) end
  self:reset()
end
function Swallower:reset()
  self:fresh(0, 0, -1)
  self.hx, self.hy, self.ha, self.thin, self.dusk, self.lay = (self.arena.x0 + self.arena.x1) / 2, self.arena.water + 110, 0, 0, 0, 0
  self.lumps, self.up, self.turns, self.lastState, self.flow, self.shown = {}, {}, 0, nil, 0, nil
  self.tailX, self.loop, self.fed, self.lying = nil, nil, false, false
  self.neck = self:wants()
  for _, c in ipairs(self.coils) do c:still() end
  self:settle()
end

function Swallower:fast() return self.breaks >= T.halfway end
function Swallower:woken(player) return player.y > 180 and player.x > self.arena.x0 + 4 and player.x + player.w < self.arena.x1 - 4 end
function Swallower:isGone() return self.hy > self.arena.water + 40 end
function Swallower:isSolidToPlayer() return self.state ~= "sleep" and self.state ~= "dead" and self.hy < self.arena.water - 10 end
function Swallower:isHarmless() return not self.ATTACK[self.state] end -- she is everywhere: only what strikes hurts
function Swallower:settle() self.x, self.y = self.hx - W / 2, self.hy - H / 2 end
function Swallower:hit(player)
  local what = Boss.hit(self, player)
  if what and self.state == "ask" then self:go("gap") end
  return what
end

-- which bank x is nearer to (-1 left, 1 right), where the water begins there, and whether x is on it
function Swallower:side(x) return x < (self.arena.x0 + self.arena.x1) / 2 and -1 or 1 end
function Swallower:edge(side) return self.arena.pool[side < 0 and 1 or 2] end
function Swallower:onBank(x) return x < self.arena.pool[1] or x > self.arena.pool[2] end
function Swallower:bankMiddle(side) return (self:edge(side) + (side < 0 and self.arena.x0 or self.arena.x1)) / 2 end
function Swallower:coilAt(x)
  local best
  for _, c in ipairs(self.coils) do if not best or math.abs(c:middle() - x) < math.abs(best:middle() - x) then best = c end end
  return best
end

function Swallower:hurts(p)
  local st, t, f, x = self.state, self.t, self.arena.floor, self.hx
  if st == "strike" then return touching(p, x - W / 2, f - H, W, H)
  elseif st == "weight" then return t > T.falls * 0.4 and touching(p, self.aim - T.wide, self.hy - 30, 2 * T.wide, f - self.hy + 30)
  elseif st == "gulp" then return t > 0.05 and touching(p, self.aim - T.gulpWide, math.max(self.hy - 40, f - T.gulpHigh), 2 * T.gulpWide, 400) end
end
-- what the rest of her does: a light going down inside her, her tail, and a loop pulled tight
function Swallower:cageHits(x, y, w, h)
  local p, f = { x = x, y = y, w = w, h = h }, self.arena.floor
  for _, l in ipairs(self.lumps) do if touching(p, l.x - T.lumpWide / 2, f - T.lumpHigh, T.lumpWide, T.lumpHigh + 16) then return { x = l.x, what = "lump" } end end
  if self.tailX and touching(p, self.tailX - T.tailWide / 2, f - T.tailHigh, T.tailWide, T.tailHigh - T.tailLow) then return { x = self.tailX, what = "tail" } end
  if self.loop and self.state == "noose" then
    for d = -1, 1, 2 do if touching(p, self.aim + d * self.loop - 14, f - T.loopHigh, 28, T.loopHigh + 10) then return { x = self.aim, what = "noose" } end end
  end
end

-- one of her coils goes under, and whichever was under comes up. Never two from the same place running
function Swallower:shift()
  self.turns = self.turns + 1
  if not self:fast() and self.turns % 2 == 0 then return end
  local pick = {}
  for _, c in ipairs(self.coils) do if not c.down and not c.soon then pick[#pick + 1] = c end end
  for _, c in ipairs(self.coils) do c:rise() end
  if #pick > 0 then pick[love.math.random(#pick)]:sink(T.warns) end
end

function Swallower:turnOver()
  self.breaks, self.quake = self.breaks + 1, 0.16
  self.lumps, self.tailX, self.loop, self.lying = {}, nil, nil, true
  if self:beaten() then for _, c in ipairs(self.coils) do c:rise() end end -- the way back stays
  Sound.play("crack", 0.7)
  self:go("flip")
end
function Swallower:stung() -- and she comes up under you, so that one mistake doesn't cost two lights: she isn't out to drown you
  Boss.stung(self)
  self.lumps = {}
  for _, c in ipairs(self.coils) do c:rise() end
end
function Swallower:again()
  if self.breaks == T.halfway and self.dusk == 0 then self.unseen.noose = 9 self:go("dark") Sound.play("inhale", 0.6)
  else Boss.again(self) end
end
function Swallower:fits(move, player)
  local px = player.x + player.w / 2
  if move == "weight" then return self:onBank(px)
  elseif move == "gulp" then return not self:onBank(px) and not self:coilAt(px).down
  elseif move == "noose" then return self:fast() end
  return true
end
function Swallower:choose(player, moves)
  for _, m in ipairs(moves) do if not self:fits(m, player) then self.unseen[m] = math.min(self.unseen[m] or 0, 4) end end
  return Boss.choose(self, player, moves)
end

-- her head goes there; a: how far it points down. rate: how fast
function Swallower:bring(x, y, a, rate, dt)
  local k = 1 - math.exp(-rate * dt)
  self.hx, self.hy, self.ha = self.hx + (x - self.hx) * k, self.hy + (y - self.hy) * k, self.ha + (a - self.ha) * k
end
function Swallower:watch(side, dt) -- from over the pool, while the rest of her is busy
  self.lying, self.dir = false, side
  self:bring(self:edge(side) - side * 130, self.arena.floor - 150 + math.sin(self.clock * 2) * 6, 0.35, 7, dt)
end
function Swallower:chin(side, dt) -- laid on the near end of a bank
  self.lying, self.dir = true, side
  self:bring(self:edge(side) + side * 72, self.arena.floor - LIES, 0, 10, dt)
end

function Swallower:update(solids, dt, player)
  self:before(dt, player)
  self.saw = player.x + player.w / 2
  self.close = false
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, f = player.x + player.w / 2, a.floor
  local side = self:side(px)
  self.quick = 9
  if self:fast() and not self.DOWN[st] then self.dusk = clamp(self.dusk + dt * ((st == "dead" or st == "giving") and -0.4 or 0.6), 0, 1) end

  if st == "flip" then -- over she goes, onto the bank you are nearer to
    local to = self:side(self:onBank(px) and px or self.hx)
    if t <= dt then self.fell = to self.fromX, self.fromY = self.hx, math.min(self.hy, a.water) end
    local k = math.min(1, t / 0.5)
    self.dir = self.fell
    self.hx, self.hy, self.ha = mix(self.fromX, self:bankMiddle(self.fell), smooth(k)), mix(self.fromY, f - LIES, k * k) - 90 * math.sin(math.pi * k), 0
    self.quick = 16
    if k >= 1 then
      Sound.play("thud", 0.8)
      self.quake = 0.14
      if self:beaten() then self:go("dying") else self:go("down") self:settle() self:loosenLight(player) end
      if self.light then self.light.homeX = self:bankMiddle(self.fell) + (self.light.homeX > self.hx and 1 or -1) * 78 self.light.x = self.light.homeX end
    end
  elseif st == "dying" then if t > 2.6 then self:go("giving") Sound.play("swell", 0.8) end
  elseif st == "giving" then
    self.thin = smooth((t - 0.6) / (T.gives - 1))
    if t > T.gives then self.thin = 1 self:go("dead") self.justDied = true end
  elseif self:shared(solids, dt, player) then
    if st == "wake" then
      self.lying = false
      self:face(player)
      self:bring(clamp(px - side * 190, a.x0 + 150, a.x1 - 150), f - 170, 0.1, t < 0.5 and 1.5 or 3.2, dt)
      if self.state == "gap" and not self.fed and t > T.metTime + 0.2 then self:go("ask") end -- only the first time
      self.fed = true
    end
  elseif st == "ask" then -- she knows you, and you always brought something
    self:face(player)
    self:bring(px - side * 175, f - 84 + math.sin(t * 1.6) * 5, 0.12, 2.6, dt)
    if t > T.asks then self:go("gap") end
  elseif st == "dark" then
    self:face(player)
    self.lying = false
    self:bring((a.x0 + a.x1) / 2 - side * 60, f - 210, -0.75, 4, dt)
    if t > T.dark then Boss.again(self) end
  elseif st == "gap" then
    if self.lying or t <= dt then self:shift() end
    self.lying = false
    self:face(player)
    self:bring(clamp(px - side * 165, a.x0 + 90, a.x1 - 90), f - 118 + math.sin(self.clock * 2.1) * 9, 0.16, 6, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then self:gather(player, px, side, dt)
  elseif st == "strike" then
    self.quick, self.lying = 26, true
    self.hx = self.hx + self.dir * T.speed * dt
    self.hy, self.ha = self.hy + (f - LIES - self.hy) * math.min(1, 24 * dt), self.ha * 0.8
    local wall = (self.dir < 0 and a.x0 or a.x1) - self.dir * (W / 2 + 4)
    if (self.hx - wall) * self.dir >= 0 then self.hx, self.hy, self.quake = wall, f - LIES, 0.12 Sound.play("bite", 0.7) self:finish(player) end
  elseif st == "weight" then
    self.quick, self.lying = 26, true
    local k = math.min(1, t / T.falls)
    self.hx, self.hy, self.ha = self.aim, mix(f - T.high, f - LIES, k * k), 1.35 * (1 - k * k)
    if k >= 1 and not self.landed then self.landed, self.quake = true, 0.24 Sound.play("thud", 0.6) end
    if t > T.falls + 0.1 then self.landed = nil self:finish(player) end
  elseif st == "gulp" then
    self.quick, self.dir = 30, side
    self.hx, self.hy, self.ha = self.aim, mix(a.water + 60, f - T.gulpHigh + 58, 1 - (1 - math.min(1, t / T.rises)) ^ 2), -1.5
    if t > T.rises + T.stands then self:finish(player) end
  elseif st == "lump" then
    local n = T.lumps + (self:fast() and 1 or 0)
    if self.count < n and t >= self.count * T.lumpEvery * pace then
      self.count = self.count + 1
      self.lumps[#self.lumps + 1] = { x = self.hx - self.dir * 40, way = -self.dir }
      Sound.play("swell", 1.1)
    elseif self.count == n and t > (n - 1) * T.lumpEvery * pace + 0.45 then self:finish(player) end
  elseif st == "tail" then
    if not self.lying then self:watch(self.way, dt) end
    self.tailX = self.tailX + self.way * T.tailSpeed * dt
    if self.way > 0 and self.tailX > a.x1 + 60 or self.way < 0 and self.tailX < a.x0 - 60 then self.tailX = nil self:finish(player) end
  elseif st == "noose" then
    self:watch(self.way, dt)
    self.loop = mix(T.loop, T.tight, smooth(t / T.closes))
    if t > T.closes + T.holds then self.loop = nil self.quake = 0.06 self:finish(player) end
  elseif st == "open" then
    if self.move == "tail" or self.move == "noose" or self.move == "gulp" then self:chin(self.way, dt) end
    if t > self:openFor() then self:go("gap") end
  end
  if self.state ~= "tail" then self.tailX = nil end
  if self.state ~= "noose" and self.state ~= "nooseTell" then self.loop = nil end

  local spread = (self.state == "lumpTell" or self.state == "lump" or #self.lumps > 0) and 1 or -1
  self.lay = clamp(self.lay + spread * 3 * dt, 0, 1)
  for i = #self.lumps, 1, -1 do
    local l = self.lumps[i]
    l.x = l.x + l.way * T.lumpSpeed * dt
    if l.x < a.x0 or l.x > a.x1 then table.remove(self.lumps, i) end
  end
  for _, c in ipairs(self.coils) do c:lie(dt) end
  for i, p in ipairs(self:wants()) do -- the neck follows, the more slowly the further down
    local n, k = self.neck[i], 1 - math.exp(-self.quick * (0.55 + 0.45 * i / N) * dt)
    n[1], n[2] = n[1] + (p[1] - n[1]) * k, n[2] + (p[2] - n[2]) * k
  end
  self:settle()
  self:flourish(dt)
  self:done(solids, dt, player)
end

-- winding up: each move from its own place
function Swallower:gather(player, px, side, dt)
  local move, a, f = self.move, self.arena, self.arena.floor
  local ready = self:tell(player, T[move].tell)
  local settling = self.t < T[move].tell * self:pace() * Boss.R.aimed
  if settling or not self.way then self.way = side end
  local way = self.way
  if move == "strike" then
    self.lying, self.dir = false, way
    if self.t <= dt or settling then self.fromX = clamp(self.aim - way * T.back, a.x0 + 100, a.x1 - 100) end
    self:bring(self.fromX - way * 34 * smooth(self.t / T.strike.tell), f - 88, 0.12, 8, dt)
  elseif move == "weight" then
    self.lying, self.dir = false, way
    local near, far = self:edge(way) + way * 50, (way < 0 and a.x0 or a.x1) - way * (T.wide + 1)
    self.aim = clamp(self.aim, math.min(near, far), math.max(near, far))
    self:bring(self.aim, f - T.high, 1.35, 8, dt)
  elseif move == "gulp" then
    self.lying = false
    self.under = self.t <= dt and self:coilAt(px) or self.under -- settled at once
    local c = self.under
    self.aim = c:middle()
    if not settling and not c.down and not c.soon then c:sink((T.gulp.tell * self:pace() - self.t) + 0.02, 3) end
    self:bring(self.aim, a.water + 130, 1.2, 7, dt)
    if self.t <= dt then for _, o in ipairs(self.coils) do if o ~= c then o:rise() end end end
  elseif move == "lump" then -- she lies down from end to end, her head as far from you as it goes
    self.lying, self.dir = true, -way
    for _, c in ipairs(self.coils) do c:rise() end
    self:bring(self:bankMiddle(-way) - way * 10, f - LIES, 0, 7, dt)
  elseif move == "tail" then if not self.chained then self:watch(way, dt) end
  elseif move == "noose" then self:watch(way, dt) self.aim, self.loop = clamp(self.aim, a.x0 + 30, a.x1 - 30), T.loop end
  if not ready then return end
  if move == "strike" then Sound.play("whip", 0.6)
  elseif move == "weight" then Sound.play("whip", 0.5)
  elseif move == "gulp" then Sound.play("splash", 0.5) self.quake = 0.14
  elseif move == "lump" then self.count = 0
  elseif move == "tail" then self.tailX = way > 0 and a.x0 - 40 or a.x1 + 40 Sound.play("whip", 0.8)
  elseif move == "noose" then Sound.play("creak", 1.2) end
  self:go(move)
end
function Swallower:begin(move) self.way = nil Boss.begin(self, move) self.aim = self.saw end -- it is drawn before it is updated

---------------------------------------------------------------- where the rest of her is

-- the back of her head
function Swallower:nape() return self.hx - self.turn * math.cos(self.ha) * 52, self.hy - math.sin(self.ha) * 52 + 2 end
-- where the points of her neck would like to be
function Swallower:wants()
  local a, f, d = self.arena, self.arena.floor, self.dir
  local nx, ny = self:nape()
  local deep = a.water + 120
  if self.lying then
    local side = self:side(self.hx)
    local e = self:edge(side)
    local over = (nx - e) * side
    return { { e - side * 62, deep }, { e - side * 58, a.water - 40 }, { e - side * 34, f - 34 }, { e + side * math.max(-6, over * 0.35), f - 30 }, { mix(e, nx, 0.72), f - 25 }, { nx, ny } }
  end
  local root = clamp(self.hx - d * 40, a.pool[1] + 90, a.pool[2] - 90)
  local s = self.state:sub(-4) == "Tell" and 1.35 or 1 -- the S draws tighter as she gathers herself
  local sway = math.sin((self.clock or 0) * 1.7) * 9
  return { { root, deep }, { mix(root, nx, 0.1) + d * 26 * s, mix(a.water, ny, 0.2) }, { mix(root, nx, 0.3) + d * 40 * s + sway, mix(a.water, ny, 0.5) },
    { mix(root, nx, 0.62) - d * 34 * s + sway, mix(a.water, ny, 0.86) + 10 }, { nx - d * 30 * math.cos(self.ha), ny - 30 * math.sin(self.ha) + 6 }, { nx, ny } }
end
-- how much thicker she is at x, with a light going through there
function Swallower:bulge(x)
  local w = 0
  for _, l in ipairs(self.lumps) do w = w + 13 * math.exp(-((x - l.x) / 20) ^ 2) end
  return w
end

---------------------------------------------------------------- how she looks

function Swallower:pose()
  local st, t, pace = self.state, self.t, self:pace()
  local k = self.move and T[self.move] and math.min(1, t / (T[self.move].tell * pace)) or 0
  if st == "ask" then return K.gape + clamp(t - 0.5, 0, 2)
  elseif st == "dark" then return K.gape + 2 * smooth(t * 1.6)
  elseif st == "weightTell" then return K.gape + 2 * k
  elseif st:sub(-4) == "Tell" then return K.gather + 2 * k
  elseif st == "strike" or st == "weight" or st == "gulp" then return K.strike + around(t, 14, 2)
  elseif st == "lump" then return K.gather + 2 - 1.6 * smooth((t % (T.lumpEvery * pace)) / 0.3)
  elseif st == "open" or st == "tail" or st == "noose" then return K.shut + around(t, 1.6, 2)
  elseif st == "flip" or st == "down" or st == "dying" then return K.limp + around(t, 0.5, 2)
  elseif st == "giving" then return K.retch + 1 - math.cos(t * 9)
  elseif st == "dead" then return K.shut end
  if t % 2.6 > 1.7 or st == "gap" then return K.taste + around(self.clock, 6, 4) end
  return K.calm + around(self.clock, 1.2, 2)
end
function Swallower:heart() return self.hx - self.dir * 20, math.min(self.hy, self.arena.water) end
function Swallower:reach() return 170 end
function Swallower:eye() return self.hx + self.turn * 20, self.hy - 12 end

function Swallower:flourish(dt)
  local fx, st, f, a, d = self.fx, self.state, self.arena.floor, self.arena, self.dir
  local spray = { 0.5, 0.72, 0.68 }
  if st ~= self.lastState then
    if st == "wake" or st == "gulp" then self:shards(st == "gulp" and self.aim or self.hx, a.water, 30, 620, spray) for i = 0, 2 do fx:ring(st == "gulp" and self.aim or self.hx, a.water, 90 + 50 * i, 0.16, i * 0.08, 0.6) end end
    if st == "gulp" then fx:arc(self.aim, f - 40, 120, -2.6, -0.5, 36) end
    if st == "strike" then fx:burst(self.hx, self.hy, 14, 520, d > 0 and math.pi or 0, 0.6) end
    if st == "dark" then for i = 0, 3 do fx:ring(self.hx, self.hy, 380 - 80 * i, 1, i * 0.16, 0.8) end end
    if st == "open" and self.move == "strike" then local w = d < 0 and a.x0 or a.x1 fx:ring(w, f - 30, 120) self:shards(w - d * 8, f - 30, 16, 380, { 0.42, 0.34, 0.26 }) end
    if st == "giving" then fx:ring(self.hx, self.hy, 200, 1, 0, 0.9) end
    self.lastState = st
  end
  if self.landed and not self.thumped then self.thumped = true for i = 0, 2 do fx:ring(self.aim, f - 2, 130 + 60 * i, 0.14, i * 0.07, 0.55) end self:shards(self.aim, f, 22, 480, { 0.42, 0.34, 0.26 }) elseif not self.landed then self.thumped = nil end
  if self.tailX and fx:random(0, 1) < dt * 60 then fx:burst(self.tailX - self.way * 50, f - fx:random(T.tailLow, T.tailHigh), 1, 420, self.way > 0 and math.pi or 0, 0.2) end
  for _, l in ipairs(self.lumps) do if fx:random(0, 1) < dt * 26 then fx:ember(l.x + fx:random(-16, 16), f - 26, 70) end end
  for _, c in ipairs(self.coils) do
    if (c.soon or c.low > 0.1 and c.low < 0.95) and fx:random(0, 1) < dt * 40 then self:shards(c:middle() + fx:random(-80, 80), a.water, 1, 220, spray) end
  end
  if st == "giving" and self.t > 0.6 and self.t < T.gives - 0.5 then
    self.next = (self.next or 0) - dt
    if self.next < 0 then self.next = 0.2 self.up[#self.up + 1] = { x = self.hx + d * 50, y = self.hy + 4, t = 0, sway = fx:random(0, 6), size = fx:random(9, 20) } Sound.play("gulp", fx:random(1, 1.5)) end
  end
  for i = #self.up, 1, -1 do
    local u = self.up[i]
    u.t = u.t + dt
    u.x, u.y = u.x + (math.sin(u.t * 1.6 + u.sway) * 34 + d * 60 * math.max(0, 1 - u.t)) * dt, u.y - (40 + 70 * u.t) * dt
    if u.y < -60 then table.remove(self.up, i) end
  end
  local hurry = st:sub(-4) == "Tell" and 2.6 or st == "sleep" and 0.15 or 0.5
  self.flow = self.flow + hurry * dt
end

function Swallower:drawBody()
  if self:isGone() then return end
  local a, shed = self.arena, self.state == "dead"
  local thick = 1 - 0.32 * self.thin
  local flat = self.lying and self.state ~= "strike"
  local shiver = (self.state == "open" and self.move == "strike" and self.t > 0.7 and math.sin(self.t * 34) * 1.5) or 0 -- pulling herself back
  afloat(a.water, function()
    local neck = { unpack(self.neck, 1, N - 1) }
    local nx, ny = self:nape()
    neck[N] = { nx, ny }
    local line = ribbon.line(neck, 9)
    ribbon.draw(line, function(u, x) return (mix(33, 24, u ^ 1.5) + self:bulge(x) + (flat and 0 or 1.5 * math.sin(u * 9 - self.flow * 5))) * thick end, shed, self.flow * 12, self.turn < 0, function(_, _, y) return clamp(1.02 - (y - a.floor) / 210, 0.35, 1) end)
    local belly = (self.state == "flip" or self.state == "down" or self.state == "dying") and -1 or 1
    local s = (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn))
    self:put(self:pose(), math.floor(self.hx + shiver + 0.5), math.floor(self.hy + 0.5), self.ha * (s < 0 and -1 or 1), s, belly, nil, nil, shed and 1 or 0)
  end)
end

function Swallower:draw()
  local lg, a, f = love.graphics, self.arena, self.arena.floor
  if self.dusk > 0 then
    lg.setColor(0.01, 0.015, 0.05, 0.62 * self.dusk)
    lg.rectangle("fill", a.x0 - 64, 0, a.x1 - a.x0 + 128, 640)
  end
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1)
  if self.dusk > 0 then for _, c in ipairs(self.coils) do c:draw() end end -- over the dark
  if self.lay > 0 then -- the end of her, on the bank her head isn't on
    local side = self:side(self.hx) * -1
    local e, wall = self:edge(side), side < 0 and a.x0 or a.x1
    local tip = mix(e - side * 40, wall - side * 6, smooth(self.lay))
    afloat(a.water, function() ribbon.draw(ribbon.line({ { e - side * 66, a.water + 60 }, { e - side * 58, a.water - 50 }, { e - side * 30, f - 6 }, { e + side * 10, f - 12 }, { mix(e, tip, 0.6), f - 10 }, { tip, f - 7 } }, 9), function(u, x) return math.max(2, 21 * (1 - u ^ 3) * smooth(self.lay * 2)) + self:bulge(x) end, false, 0, side < 0, function(_, _, y) return clamp(1.02 - (y - f) / 210, 0.35, 1) end) end)
  end
  if self.loop then
    local k = self.state == "noose" and 1 or smooth(self.t / 0.4)
    for lap = 0, 2 do
      local points = {}
      for i = 0, 16 do local w = i / 16 * 2 * math.pi + lap points[#points + 1] = { self.aim + math.cos(w) * (self.loop + 8), f - 12 - lap * 22 * (self.state == "noose" and 1 or 0.15 * k) + math.sin(w) * 9 } end
      ribbon.draw(ribbon.line(points, 4), function() return 13 * k end, false, self.clock * 160, false)
    end
  end
  if self.tailX or self.state == "tailTell" then
    local w, mid = self.way or 1, (a.x0 + a.x1) / 2
    local tx, y = self.tailX, f - (T.tailLow + T.tailHigh) / 2
    local line
    if tx then
      local root = clamp(tx - w * 60, a.pool[1] + 60, a.pool[2] - 60)
      line = { { root, a.water }, { mix(root, tx, 0.2) - w * 10, mix(a.water, y, 0.62) }, { mix(root, tx, 0.55) - w * 46, y - 20 }, { tx - w * 30, y - 8 }, { tx + w * 66, y + 12 + 10 * math.sin(self.clock * 9) } }
    else -- it comes up out of the water first, drawn back, and shivers
      local k = smooth(self.t / (T.tail.tell * self:pace() * 0.8))
      local root, up, s = mid - w * 160, 330 * k, math.sin(self.clock * 5) * 8 + math.sin(self.clock * 38) * 2.5 * k
      line = { { root, a.water + 6 }, { root + w * 16, a.water - up * 0.3 }, { root - w * 14 + s * 0.3, a.water - up * 0.62 }, { root - w * 58 + s, a.water - up * 0.88 }, { root - w * (104 * k + 6) + s * 1.6, a.water - up * 0.93 } }
    end
    ribbon.draw(ribbon.line(line, 10), function(u) return math.max(1.5, 34 * (1 - u ^ 2.2)) end, false, 0, w < 0, function(_, _, py) return clamp(1.02 - (py - f) / 210, 0.35, 1) end)
  end
  lg.setColor(1, 1, 1)
  self:drawBody()
  if self.state == "dead" then -- out of the skin, no longer than your arm, and into the water
    local d, u = self.dir, self.t - 0.9
    local x, y = self.hx + d * (60 - math.max(0, u) * 62), f
    local e = self:edge(self:side(self.hx))
    if u > 0 and (x - e) * d > -46 then
      if (x - e) * d < 0 then y = f + ((x - e) / 46) ^ 2 * 150 end
      if y < a.water then self.figure:draw(self.figure:frame({}, K.small + around(self.clock, 7, 4), 0), math.floor(x), math.floor(y), 0, -d, 1) end
    end
  end
  self:drawBits()
end

function Swallower:drawGlow(lighting, ox, oy)
  local lg, st, t, a = love.graphics, self.state, self.t, self.arena
  local f, k = a.floor, self.move and T[self.move] and math.min(1, t / (T[self.move].tell * self:pace())) or 0
  local full = st == "dead" and 0 or 1 - self.thin
  local tell = st:sub(-4) == "Tell"
  local function lamp(x, y, r, b) -- something she swallowed, through her skin
    if y > a.water + 30 or b <= 0 then return end
    if y > a.water then b = b * 0.4 end
    lighting:glowAt(x + ox, y + oy, r * 2.3, 1, 0.62, 0.22, 0.34 * b)
    lighting:glowAt(x + ox, y + oy, r, 1, 0.84, 0.45, 0.75 * b)
  end
  for _, c in ipairs(self.coils) do
    local m, y, b = c:middle(), c.solid.y, c:lights() * full * (0.62 + 0.38 * self.dusk)
    for i = -2, 2 do
      local x = i * 27 + math.sin(self.flow * 1.3 + i * 1.9 + c.n) * 9
      lamp(m + x, y + 29 + math.max(0, math.abs(x) - 30) ^ 1.55 * 0.32, 8 + (i * c.n) % 3 * 3, b * (0.8 + 0.2 * math.sin(self.clock * 1.7 + i * 2 + c.n)))
    end
  end
  if not self:isGone() and full > 0 then -- they run to her throat when she gathers herself
    local line, long = ribbon.line(self.neck, 9)
    for i = 1, 8 do
      local u = (i / 8 + self.flow * 0.12) % 1
      if tell then u = mix(u, 0.72 + 0.03 * i, smooth(k * 1.3)) end
      local at = line[1]
      for _, p in ipairs(line) do if p[3] <= u * long then at = p end end
      lamp(at[1], at[2], 8 + i % 3 * 3, full * (tell and 1 or 0.75) * math.min(1, u * 5))
    end
  end
  for _, l in ipairs(self.lumps) do lamp(l.x, f - 14, 24, 1.2) lighting:glowAt(l.x + ox, f - 16 + oy, 11, 1, 0.95, 0.75, 1) end

  if st == "strikeTell" then
    local wall = self.dir < 0 and a.x0 or a.x1
    local x0, x1 = math.min(self.hx, wall), math.max(self.hx, wall)
    Boss.band(x0 + ox, f - H + 6 + oy, x1 - x0, H - 8, 1, 0.7, 0.35, 0.03 + 0.14 * k)
  elseif st == "weightTell" then
    lg.setLineWidth(2) lg.setColor(1, 0.8, 0.42, 0.25 + 0.65 * k) lg.ellipse("line", self.aim + ox, f + 1 + oy, T.wide * (1.7 - 0.7 * k), 7)
    Boss.band(self.aim - 24 + ox, f - T.high + 60 + oy, 48, T.high - 60, 1, 0.8, 0.4, 0.04 + 0.08 * k)
  elseif st == "gulpTell" then -- her mouth, coming up under you
    local y = mix(a.water + 60, a.water + 6, k)
    lighting:glowAt(self.aim + ox, y + oy, 40 + 60 * k, 1, 0.55, 0.2, 0.75 * k)
    lg.setLineWidth(3) lg.setColor(1, 0.8, 0.42, 0.3 + 0.7 * k) lg.ellipse("line", self.aim + ox, a.water + 3 + oy, 30 + 34 * k, 8)
  elseif st == "tailTell" then
    Boss.band(a.x0 + ox, f - T.tailHigh + oy, a.x1 - a.x0, T.tailHigh - T.tailLow, 0.75, 0.85, 0.5, 0.03 + 0.1 * k)
  end
  if self.loop then
    for i = 1, 10 do local w = i / 10 * 2 * math.pi + self.clock * 4 lighting:glowAt(self.aim + math.cos(w) * self.loop + ox, f - 12 + math.sin(w) * 9 + oy, 13, 1, 0.75, 0.35, 0.4 + 0.5 * k) end
    lg.setLineWidth(2) lg.setColor(1, 0.8, 0.42, 0.2 + 0.4 * k) lg.ellipse("line", self.aim + ox, f + 1 + oy, self.loop, 11)
  end
  if st == "dark" then -- what light there was goes down her
    for i = 1, 26 do
      local u = (t * 0.9 + i * 0.37) % 1
      local r, w = 420 * (1 - u) ^ 1.6, i * 2.4 + u * 1.6
      lighting:glowAt(self.hx + self.dir * 40 + math.cos(w) * r + ox, self.hy - 40 + math.sin(w) * r * 0.6 + oy, 7 + 6 * u, 0.75, 0.85, 1, 0.7 * math.min(1, u * 4))
    end
  end
  lg.setLineWidth(1)
  if tell and not self:isGone() then local ex, ey = self:eye() lighting:glowAt(ex + ox, ey + oy, 12 + 10 * k, 1, 0.75, 0.3, 0.6 * k) end
  for _, u in ipairs(self.up) do
    lighting:glowAt(u.x + ox, u.y + oy, u.size * 2.2, 1, 0.7, 0.3, 0.4 * math.min(1, u.t * 4))
    lighting:glowAt(u.x + ox, u.y + oy, u.size * 0.8, 1, 0.92, 0.65, math.min(1, u.t * 4))
  end
  lg.setColor(1, 1, 1)
  self:drawLight(lighting, ox, oy)
end

function Swallower:addLights(list)
  local a, dim = self.arena, 1 - 0.75 * self.dusk
  if not self:isGone() then list[#list + 1] = { x = self.hx, y = self.hy, radius = 250, color = { 0.66, 0.6, 0.42 } } end
  for i = 1, 4 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 4, y = a.floor - 50, radius = 250, color = { 0.34 * dim, 0.4 * dim, 0.42 * dim } } end
  for i = 1, math.min(4, #self.up) do local u = self.up[i] list[#list + 1] = { x = u.x, y = u.y, radius = 150, color = { 0.8, 0.6, 0.3 } } end
end

function Swallower:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  love.graphics.setColor(1, 1, 1)
end

return Swallower

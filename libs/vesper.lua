local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Vesper: an owl who watches over what is left up here, with two moons where her eyes were. She makes no sound. She shuts her eyes and
-- isn't there, and opens them somewhere else; and what she looks at burns. Whether she looks along the floor or over it is the fight:
-- high or low. It is designed in concept/bosses/cradlewood.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: with her light the frog sees further in the dark (main.lua).
local Vesper = Boss:extend()
Vesper.gives, Vesper.learn = "farsight", "The dark keeps further away from you now"

local T = {
  wakeTime = 2.4, metTime = 0.6,
  health = 72, breakEvery = 8, halfway = 2, faster = 0.85,
  low = { tell = 0.75, open = 0.95, from = -200, to = 1000 },
  high = { tell = 0.75, open = 0.95, from = -200, to = 1000 },
  moon = { tell = 0.95, open = 0.95, from = -200, to = 1000 },
  pounce = { tell = 0.65, open = 0.95, from = -200, to = 1000 },
  cuff = { tell = 0.6, open = 0.8, from = -200, to = 1000 },
  blink = 0.16, away = 215,                                 -- how long her eyes take to shut, and how far off they open
  lowTime = 0.28, lowHigh = 24, highTime = 0.5, highFrom = 46, highTo = 175,
  moonTime = 0.3, moonWide = 88,
  pounceFar = 245, pounceTime = 0.62, pouncePeak = 150, gust = 105, gustTime = 0.14, -- gust: what her wings throw up as she lands, to both sides
  cuffTime = 0.15, cuffReach = 78, cuffHigh = 100, cuffFrom = 44,
}
Vesper.T = T
Vesper.CHAIN = { low = "high", high = "low", moon = "pounce", pounce = "low" }
local MOVES = { "low", "high", "moon", "pounce", "cuff" }
local W, H = 66, 84
local K -- the keys of her sheet (tools/spriteGen/vesper.js), which also notes where the wells of her eyes are: near x, y, far x, y
Vesper.LIGHT, Vesper.DUST = { 1, 0.9, 0.62 }, { 0.42, 0.4, 0.44 }

local function load()
  if K then return end
  Vesper.figure = Figure.load("vesper")
  K = Vesper.figure.keys
end
function Vesper:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Vesper:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, -1)
  self.seen, self.look = 1, 0 -- how much of her is there, 0..1
end

function Vesper:fast() return self.breaks >= T.halfway end
Vesper.SOFT = { sleep = true, wake = true, gap = true, open = true, flip = true, down = true, dying = true, dead = true, low = true, high = true, moon = true }
Vesper.ATTACK = { pounce = true, cuff = true }
Vesper.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Vesper.DOWN = { flip = true, down = true }
for _, m in ipairs(MOVES) do Vesper.SOFT[m .. "Tell"] = true end
function Vesper:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" and self.seen > 0.5 end
function Vesper:woken(player) return player.x > self.arena.x0 + 30 and player.y > self.arena.floor - 150 end
local touching = Boss.touching

function Vesper:cuffBox()
  local long = W / 2 + T.cuffReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + H - T.cuffHigh, long, T.cuffHigh
end
function Vesper:hurts(p) return Boss.hurts(self, p) or self.state == "cuff" and touching(p, self:cuffBox()) end

-- what she burns: along the floor, over it, or a round patch of moonlight from the roof down
function Vesper:beam()
  local a, m = self.arena, self:middle()
  local x0, x1 = self.dir > 0 and m or a.x0, self.dir > 0 and a.x1 or m
  local move = self.move
  if move == "low" then return x0, a.floor - T.lowHigh, x1 - x0, T.lowHigh
  elseif move == "high" then return x0, a.floor - T.highTo, x1 - x0, T.highTo - T.highFrom
  elseif move == "moon" then return self.aim - T.moonWide / 2, a.top, T.moonWide, a.floor - a.top end
end

function Vesper:cageHits(x, y, w, h)
  local st = self.state
  if self.gust and self.t < T.gustTime and st == "open" then
    if touching({ x = x, y = y, w = w, h = h }, self:middle() - T.gust, self.arena.floor - 30, T.gust * 2, 30) then return { x = self:middle(), what = "gust" } end
  end
  if st ~= "low" and st ~= "high" and st ~= "moon" or self.t > T[st .. "Time"] then return end
  if touching({ x = x, y = y, w = w, h = h }, self:beam()) then return { x = st == "moon" and self.aim or self:middle() } end
end

function Vesper:turnOver(player)
  self.seen = 1
  self:shards(self:middle(), self.y + H / 2, 22, 380, { 0.62, 0.56, 0.5 })
  self:knock(player)
end
function Vesper:again() self:start("pounce") self.after = nil end
function Vesper:soulAt() return self:middle(), self.arena.floor - 60 end
function Vesper:release() self.opening, self.freed = true, 0 end
function Vesper:begin(move) self.placed, self.gust = false, false self:go(move .. "Tell") end

function Vesper:fits(move, player, chained)
  local px, a = player.x + player.w / 2, self.arena
  if move == "cuff" and (px < a.x0 + 200 or px > a.x1 - 200) then return false end -- room to step back
  return chained or Boss.fits(self, move, player)
end

-- her eyes shut, and open again at x, facing the frog. True once she is all there
function Vesper:blinkTo(x, player, dt)
  if not self.placed then
    self.seen = self.seen - dt / T.blink
    if self.seen <= 0 then
      self.seen, self.placed, self.x, self.y = 0, true, self:within(x - W / 2), self.arena.floor - H
      self:face(player)
      self.turn = self.dir
    end
    return false
  end
  self.seen = math.min(1, self.seen + dt / T.blink)
  return self.seen == 1
end

function Vesper:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px = player.x + player.w / 2
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then self.seen = math.min(1, self.seen + dt * 5)
  elseif st == "gap" then
    if t > 0.1 + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if first then -- the dark first, and her eyes where she will look from
      local far = move == "pounce" and T.pounceFar or move == "cuff" and W / 2 + 13 + T.cuffFrom or T.away
      if not self.placed then self.side = self:sideOf(px, far) self.side = (move == "cuff" and -player.facing or self.side) end
      self:blinkTo(px + self.side * far, player, dt)
    else self.seen = math.min(1, self.seen + dt / T.blink) end
    if self:tell(player, T[move].tell) then
      self.fromX, self.goalX = self.x, self:within((self.aim or px) - W / 2)
      Sound.play(move == "pounce" and "whip" or move == "cuff" and "whip" or "lampUp", move == "moon" and 0.8 or 0.7)
      self.quake = move ~= "pounce" and move ~= "cuff" and 0.06 or nil
      self:go(move)
    end
  elseif st == "low" or st == "high" or st == "moon" then
    if t > T[st .. "Time"] then self:finish(player) end
  elseif st == "pounce" then
    local u = math.min(1, t / (T.pounceTime * pace))
    self.x, self.y = self.fromX + (self.goalX - self.fromX) * u, a.floor - H - 4 * T.pouncePeak * u * (1 - u)
    if u >= 1 then
      Sound.play("thud", 1)
      self.quake = 0.12
      self:shards(self:middle(), a.floor - 4, 10, 260, { 0.5, 0.4, 0.3 })
      self:finish(player)
      self.gust = self.state == "open"
    end
  elseif st == "cuff" then
    if t > T.cuffTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    self.seen = 1
    if t > self:openFor() then self:crowded(player, "cuff") end
  end
  self:flourish(dt)
  self:done(solids, dt, player)
end

function Vesper:pose()
  local st, t, pace, through, around = self.state, self.t, self:pace(), Boss.through, Boss.around
  if st:sub(-4) == "Tell" and not self.placed then return self.wasKey or K.stand end -- shuts her eyes as she was
  if st == "sleep" then return K.asleep + around(t, 0.7, 2)
  elseif st == "wake" then return t < 1 and not self.met and K.stand or K.spread + through(t - (self.met and 0 or 1), 0.6, 2)
  elseif st == "lowTell" or st == "low" then return K.low + around(t, 3, 2)
  elseif st == "highTell" or st == "high" then return K.high + around(t, 3, 2)
  elseif st == "moonTell" or st == "moon" then return K.sky + around(t, 3, 2)
  elseif st == "pounceTell" then return K.crouch + through(t, T.pounce.tell * pace * 0.85, 2)
  elseif st == "pounce" then return K.pounce + math.min(2, t / (T.pounceTime * pace) * 2.2)
  elseif st == "cuffTell" then return K.spread + through(t - 0.12, T.cuff.tell * pace * 0.6, 2)
  elseif st == "cuff" then return K.cuff + math.min(1, t / T.cuffTime * 1.4)
  elseif st == "open" then
    if self.gust and t < 0.25 then return K.land + through(t, 0.25, 2) end
    if t < 0.25 and self.last[1] ~= "cuff" and self.last[1] ~= "pounce" then return self.wasKey or K.pant end -- what she looked at goes out first
    return K.pant + around(t, 5, 4)
  elseif st == "flip" then return K.limp
  elseif st == "down" then return t < 1.8 and K.limp + around(t, 1.6, 2) or K.pant + around(t, 8, 4)
  elseif st == "dying" then return t < 1.2 and K.pant + around(t, 4, 4) or K.limp + 1
  elseif st == "dead" then return K.limp + 1 end
  return K.stand + around(t, 1.5, 2)
end

-- where her eyes are now: near x, y, far x, y
function Vesper:eyes()
  local m, ground, s = math.floor(self:middle() + 0.5) + math.floor(self.nudge + 0.5), math.floor(self.y + H + 0.5), self.press
  local e = self.figure.marks[self.shown and self.shown.i or 1]
  local wide = self.dir * (1 + s * 0.7)
  return m + e[1] * wide, ground + e[2] * (1 - s), m + e[3] * wide, ground + e[4] * (1 - s)
end
function Vesper:eye() local x1, y1, x2, y2 = self:eyes() return (x1 + x2) / 2, (y1 + y2) / 2 end
function Vesper:isGone() return self.seen < 0.4 end

-- what stirs as she comes and goes, and where she looks
function Vesper:flourish(dt)
  local fx, st, t, a, hx, hy = self.fx, self.state, self.t, self.arena, self:middle(), self.y + 34
  if self.state ~= self.lastState then
    if st == "low" or st == "high" then
      local d = self.dir
      local x, y, w, h = self:beam()
      for i = 0, 11 do fx:burst(x + w * (i + 0.5) / 12, y + h * (st == "low" and 0.9 or fx:random(0.1, 0.9)), 1, 300, d > 0 and -0.4 or math.pi + 0.4, 0.5) end
      local ex, ey = self:eye()
      fx:ring(ex, ey, 70, 1, 0, 0.3)
      fx:burst(d > 0 and x + w - 4 or x + 4, y + h / 2, 14, 420, d > 0 and math.pi or 0, 1.2)
    elseif st == "moon" then
      fx:ring(self.aim, a.floor - 2, 130, 0.14, 0, 0.5) fx:ring(self.aim, a.floor - 2, 80, 0.14, 0.08, 0.45)
      fx:burst(self.aim, a.floor - 8, 18, 520, -math.pi / 2, 1.3)
      fx:puffs(self.aim, a.floor, 10, 260)
      for _ = 1, 14 do fx:ember(self.aim + fx:random(-40, 40), a.floor - fx:random(0, 200), 120) end
    elseif st == "cuff" then
      local d = self.dir
      fx:arc(hx + d * 6, self.y + H - 52, T.cuffReach + 30, d > 0 and -1.9 or math.pi + 1.9, d > 0 and 0.8 or math.pi - 0.8, 38)
      fx:puffs(hx + d * 50, a.floor, 8, 320, d)
    end
    self.lastState = st
  end
  local gone = self:isGone()
  if gone ~= self.wasGone and st ~= "sleep" and st ~= "dead" then -- the dark closes over her, or lets her go
    for i = 1, 16 do
      local w = i / 16 * 2 * math.pi
      fx:add({ kind = "puff", x = hx + math.cos(w) * 26, y = hy + math.sin(w) * 40, vx = math.cos(w) * (gone and -60 or 150), vy = math.sin(w) * (gone and -80 or 120), drag = 3, life = fx:random(0.25, 0.5), size = fx:random(6, 13) })
    end
  end
  self.wasGone = gone
  if st:sub(-4) ~= "Tell" then self.wasKey = self:pose() end
end

-- a moon of radius r, waned this much (0 full, 1 dark), open this far (0..1), in whole pixels
local function moon(x, y, r, waned, open)
  local lg, h = love.graphics, r * open
  for dy = -r, r do
    if math.abs(dy) <= h then
      local half = math.sqrt(r * r - dy * dy)
      local from = -half + 2 * half * waned
      if half - from > 0.5 then
        lg.setColor(1, 0.93, 0.72)
        lg.rectangle("fill", math.floor(x + from + 0.5), math.floor(y + dy), math.max(1, math.floor(half - from + 0.5)), 1)
      end
    end
  end
  if open > 0.6 and waned < 0.5 then lg.setColor(0.86, 0.72, 0.5) lg.rectangle("fill", math.floor(x + 1), math.floor(y - 2), 2, 2) lg.rectangle("fill", math.floor(x + 2), math.floor(y + 2), 1, 1) end
  lg.setColor(1, 1, 1)
end

-- how far open her eyes are: the last of her to go, and the first to come
function Vesper:open()
  local st = self.state
  if st == "sleep" or st == "dead" then return 0 end
  if st == "wake" and not self.met then return math.min(1, math.max(0, self.t - 0.5) * 2) end
  if st == "dying" then return math.max(0, 1 - self.t / 2) end
  if self.DOWN[st] then return 0.45 end
  return math.min(1, self.seen * 2)
end

function Vesper:draw()
  local lg = love.graphics
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1, math.max(0, self.seen * 2 - 1))
  local face = self.state == "flip" and -self.dir * self.t * 7 or 0
  self:indoors(function() self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - 40, face, self.dir, 1, 140, 136, nil, 40) end)
  lg.setColor(1, 1, 1)
  if self.state ~= "flip" then
    local x1, y1, x2, y2 = self:eyes()
    local waned = math.min(0.85, self.breaks * T.breakEvery / T.health)
    moon(x1, y1, 6, waned, self:open())
    moon(x2, y2, 5, waned, self:open())
  end
  self:drawBits()
end

function Vesper:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  local looks = st == "low" or st == "high" or st == "moon"
  local k = self.move and math.min(1, self.t / (T[self.move].tell * self:pace())) or 0
  if self.state ~= "flip" and self:open() > 0 then
    local x1, y1, x2, y2 = self:eyes()
    local bright = (looks and 0.7 or st:sub(-4) == "Tell" and 0.2 + 0.25 * k or 0.16) * self:open()
    lighting:glowAt(x1 + ox, y1 + oy, looks and 34 or 20, 1, 0.92, 0.65, bright)
    lighting:glowAt(x2 + ox, y2 + oy, looks and 30 or 17, 1, 0.92, 0.65, bright)
  end
  if looks or (st == "lowTell" or st == "highTell" or st == "moonTell") and self.aim and self.placed then
    local x, y, w, h = self:beam()
    local fade = looks and 1 - math.min(1, self.t / T[st .. "Time"]) ^ 2 or 0
    if looks then
      Boss.band(x + ox, y + oy, w, h, 1, 0.88, 0.58, 0.62 * fade)
      if self.move ~= "moon" then -- from her eyes to where it falls
        local ex, ey = self:eyes()
        local far = self.dir > 0 and x + w or x
        lg.setColor(1, 0.9, 0.6, 0.16 * fade)
        lg.polygon("fill", ex + ox, ey + oy, far + ox, y + oy, far + ox, y + h + oy, self:middle() + ox, y + h + oy)
        lg.setColor(1, 0.97, 0.85, 0.5 * fade) -- the heart of it, thinning out
        lg.polygon("fill", ex + ox, ey - 3 + oy, far + ox, y + h * (0.5 - 0.3 * fade) + oy, far + ox, y + h * (0.5 + 0.3 * fade) + oy, ex + ox, ey + 3 + oy)
      end
    else
      Boss.band(x + ox, y + oy, w, h, 1, 0.88, 0.58, 0.05 + 0.15 * k)
      lg.setColor(1, 0.9, 0.6, 0.2 + 0.5 * k)
      if self.move == "moon" then lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, w / 2, 7)
      else lg.line(x + ox, y + oy, x + w + ox, y + oy) lg.line(x + ox, y + h - 1 + oy, x + w + ox, y + h - 1 + oy) end
    end
  elseif st == "pounceTell" and self.aim then
    lg.setColor(1, 0.9, 0.6, 0.2 + 0.5 * k)
    lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, 74 - 34 * k, 7)
  elseif st == "cuffTell" and self.placed then lighting:glowAt(self:middle() + self.dir * 60 + ox, self.y + 40 + oy, 44, 1, 0.8, 0.5, 0.45 * k) end
  if self.gust and st == "open" and self.t < 0.3 then
    for s = -1, 1, 2 do lighting:glowAt(self:middle() + s * (30 + self.t * 260) + ox, a.floor - 12 + oy, 32, 0.9, 0.8, 0.6, 0.7 * (1 - self.t / 0.3)) end
  end
  self:drawFreed(lighting, ox, oy, 1, 0.92, 0.7)
  self:drawLight(lighting, ox, oy)
end

function Vesper:addLights(list)
  local a, k = self.arena, (self.state == "dead" and 0.5 or 1) * (0.35 + 0.65 * self.seen)
  list[#list + 1] = { x = self:middle(), y = self.y + 30, radius = 230, color = { 0.82 * k, 0.76 * k, 0.66 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 130 + (i % 2) * 120, radius = 250, color = { 0.3, 0.34, 0.48 } } end
  if self.state == "moon" or self.state == "moonTell" and self.aim then
    local lit = self.state == "moon" and 0.9 or 0.45
    for y = a.top + 40, a.floor, 110 do list[#list + 1] = { x = self.aim, y = y, radius = 120, color = { lit, lit * 0.9, lit * 0.7 } } end
  end
end

function Vesper:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "cuff" then love.graphics.rectangle("line", self:cuffBox()) end
  if self.state == "low" or self.state == "high" or self.state == "moon" then love.graphics.rectangle("line", self:beam()) end
  love.graphics.setColor(1, 1, 1)
end

return Vesper

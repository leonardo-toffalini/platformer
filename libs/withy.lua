local Boss = require("libs.boss")
local Platform = require("libs.platform")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Withy: a stick bug who has stood in this thicket for so long that the thicket takes her for a branch, and so does the frog. She bends, and
-- lets go: she is her own bow and her own arrow. And whatever she lies down on grows. The question is where a long thing comes down, and how
-- soon to be gone from there. Designed in concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua). An optional boss: with her
-- light the frog's tongue reaches a little further (longPad in libs/player.lua).
local Withy = Boss:extend()
Withy.gives, Withy.learn = "long", "Your tongue reaches a little further now"

local T = {
  wakeTime = 2.4, metTime = 0.6,
  health = 64, breakEvery = 8, halfway = 2, faster = 0.85,
  arrow = { tell = 0.75, open = 1.05, from = -200, to = 1000 },
  topple = { tell = 1.0, open = 1.15, from = -200, to = 1000 },
  wheel = { tell = 0.8, open = 1.0, from = -200, to = 1000 },
  drop = { tell = 0.9, open = 1.15, from = -200, to = 1000 },
  lash = { tell = 0.6, open = 0.8, from = -200, to = 1000 },
  tall = 206,                                          -- how long she is, end to end
  arrowSpeed = 860,
  toppleFar = 80, toppleTime = 0.32,
  wheelSpeed = 330, wheelHigh = 88,                    -- her middle over the floor; so her ends touch it every pi * wheelHigh
  dropHigh = 300, dropSpeed = 1000,
  lashTime = 0.14, lashReach = 88, lashHigh = 112,
  sproutTime = 0.26, sproutHigh = 62, sproutTell = 0.5, -- what grows where she lay, as she gets up
}
Withy.T = T
Withy.CHAIN = { arrow = "topple", topple = "drop", wheel = "drop", lash = "arrow" }
Withy:states({ "arrow", "topple", "wheel", "drop", "lash" }, "arrow topple wheel drop lash", "drop")
Withy.SOFT.sprout = true
local STAND, FLAT = { 44, 96 }, { 176, 30 }
local K -- the keys of the sheet (tools/spriteGen/withy.js)
local through, around = Boss.through, Boss.around
Withy.LIGHT, Withy.DUST = { 0.8, 1, 0.45 }, { 0.5, 0.44, 0.3 }
local function load()
  if K then return end
  Withy.figure = Figure.load("withy")
  K = Withy.figure.keys
end

function Withy:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, FLAT[1], FLAT[2]
  self:reset()
end

function Withy:reset()
  self.w, self.h = FLAT[1], FLAT[2]
  self:fresh((self.arena.x0 + self.arena.x1) / 2 - self.w / 2, self.arena.floor - 92, -1)
  self.angle, self.grew, self.leaned, self.lastState, self.touched = math.pi / 2, nil, -math.pi / 2, nil, nil -- leaned: how far the picture is turned
end

function Withy:fast() return self.breaks >= T.halfway end
function Withy:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
-- whoever stands on the branch, or under it
function Withy:woken(player) return math.abs(player.x + player.w / 2 - self:middle()) < 118 end
local touching = Boss.touching

-- her whole length as a line from (x, y), a: from upright, to the right. Does it touch p?
local function along(p, x, y, a, long)
  for d = 0, long, 8 do
    local cx, cy = x + math.sin(a) * d, y - math.cos(a) * d
    if touching(p, cx - 7, cy - 7, 14, 14) then return true end
  end
end
function Withy:hurts(p)
  local st, a = self.state, self.arena
  if st == "topple" then return math.abs(self.angle) > 0.3 and along(p, self.foot, a.floor, self.angle, T.tall)
  elseif st == "wheel" then
    local mx, my, half = self:middle(), a.floor - T.wheelHigh, T.wheelHigh
    return along(p, mx - math.sin(self.angle) * half, my + math.cos(self.angle) * half, self.angle, half * 2)
  elseif st == "lash" then return Boss.hurts(self, p) or touching(p, self:strikeBox(T.lashReach, T.lashHigh)) end
  return Boss.hurts(self, p)
end
function Withy:cageHits(x, y, w, h)
  if self.state ~= "sprout" or self.t > T.sproutTime then return end
  if touching({ x = x, y = y, w = w, h = h }, self.grew - FLAT[1] / 2, self.arena.floor - T.sproutHigh, FLAT[1], T.sproutHigh) then return { x = self.grew } end
end

function Withy:turnOver(player)
  self.grew = nil
  self:shape(STAND[1], STAND[2])
  self.x = self:within(self.x)
  self:shards(self:middle(), self.y + self.h / 2, 24, 400, { 0.5, 0.42, 0.24 })
  self:knock(player)
end
function Withy:fits(move, player, chained)
  if move == "lash" then return self:roomBehind(player, 190) end
  return chained or Boss.fits(self, move, player)
end
function Withy:begin(move)
  self.grew = nil
  self:shape(STAND[1], STAND[2])
  self.x = self:within(self.x)
  self:go(move .. "Tell")
end

-- where the ends of the wheel will touch the floor
function Withy:marks()
  local l, step = {}, math.pi * T.wheelHigh
  local x = self.aim - math.ceil((self.aim - self.arena.x0) / step) * step
  while x < self.arena.x1 do if x > self.arena.x0 then l[#l + 1] = x end x = x + step end
  return l
end

function Withy:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px = player.x + player.w / 2
  if self.freed then self.freed = self.freed + dt end
  if st == "sleep" and not self.perch then -- the branch holds, for now
    self.perch = Platform(self.x, self.y + 4, self.w, 10, { 0, 255, 255 })
    self.perch.oneway = true
    table.insert(solids, self.perch)
  elseif st ~= "sleep" and self.perch then
    for i = #solids, 1, -1 do if solids[i] == self.perch then table.remove(solids, i) end end
    self.perch = nil
    self:shape(STAND[1], STAND[2])
  end

  if self:shared(solids, dt, player) then
    self.angle = 0
    if st == "sleep" then self.angle = math.pi / 2 elseif st == "wake" then self:fall(dt) end
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, 190) * 190, a.floor - 60 * math.abs(math.sin(t * 9)), 420, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if t < 0.03 then
      self.side = move == "topple" and self:sideOf(px, T.toppleFar) or move == "lash" and self:sideOf(px, 100) or px < (a.x0 + a.x1) / 2 and 1 or -1
      self.vy = 0
    end
    if move == "arrow" then self:fly(self.side > 0 and a.x1 or a.x0, a.floor - 2, 1500, dt)
    elseif move == "wheel" then self:fly(self.side > 0 and a.x1 or a.x0, a.floor - 30, 1500, dt)
    elseif move == "topple" then if first then self:fly(px + self.side * T.toppleFar, a.floor, 1000, dt) end
    elseif move == "lash" then if first then self:fly(px + self.side * 88, a.floor, 900, dt) end
    else self:fly(first and px or self.aim, a.floor - T.dropHigh, 1300, dt) end
    if self:tell(player, T[move].tell) then
      Sound.play(move == "arrow" and "crack" or "whip", move == "topple" and 0.6 or 0.9)
      self.angle, self.dir = 0, (move == "arrow" or move == "wheel" or move == "topple") and -self.side or self.dir
      if move == "arrow" then self:shape(FLAT[1], FLAT[2]) self.y = a.floor - FLAT[2]
      elseif move == "wheel" then self.y = a.floor - T.wheelHigh - self.h / 2
      elseif move == "drop" then self:shape(FLAT[1], FLAT[2]) end
      self.x, self.foot = self:within(self.x), self:middle()
      self:go(move)
    end
  elseif st == "arrow" then
    local x = self.x + self.dir * T.arrowSpeed / pace * dt
    self.x = self:within(x)
    if self.x ~= x then
      Sound.play("thud", 1.3)
      self.quake = 0.12
      self:shards(self.dir > 0 and a.x1 or a.x0, a.floor - 16, 12, 260, { 0.5, 0.42, 0.24 })
      self:finish(player)
    end
  elseif st == "topple" then
    self.angle = self.dir * math.min(1, t / (T.toppleTime * pace)) ^ 2 * math.pi / 2
    if t >= T.toppleTime * pace then
      self:shape(FLAT[1], FLAT[2])
      self.x = self:within(self.foot + self.dir * T.tall / 2 - self.w / 2)
      self:landed(player)
    end
  elseif st == "wheel" then
    self.x = self.x + self.dir * T.wheelSpeed / pace * dt
    self.angle = (self:middle() - self.aim) / T.wheelHigh
    if self.x < a.x0 or self.x + self.w > a.x1 then self.x, self.angle, self.vy = self:within(self.x), 0, 0 self:finish(player) end
  elseif st == "drop" then
    self.y = math.min(a.floor - self.h, self.y + T.dropSpeed / pace * dt)
    if self.y >= a.floor - self.h then self:landed(player) end
  elseif st == "lash" then
    if t > T.lashTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then
      if self.grew then
        Sound.play("stakes", 0.9)
        self:shape(STAND[1], STAND[2])
        self:go("sprout")
      else self:crowded(player, "lash") end
    end
  elseif st == "sprout" then
    self:fly(self.grew, a.floor - 150, 900, dt)
    if t > T.sproutTime + 0.15 then self.grew = nil self:go("gap") end
  end
  self:flourish(dt)
  self:done(solids, dt, player)
end

-- flat on the floor
function Withy:landed(player)
  Sound.play("thud", 0.9)
  self.quake = 0.16
  self:shards(self:middle(), self.arena.floor - 4, 14, 260, { 0.5, 0.4, 0.3 })
  self:finish(player)
  self.grew = self.state == "open" and self:middle() or nil
end

-- the picture, and how far it is turned; lying: along the floor
function Withy:pose()
  local st, t = self.state, self.t
  local lying = self.dir * math.pi / 2
  if st == "sleep" then local u = t % 24 return K.pole + (u > 20 and math.sin((u - 20) / 4 * math.pi) ^ 0.4 or 0), -math.pi / 2
  elseif st == "wake" then return t < 0.9 and not self.met and K.pole + 1 or K.hunch + around(t, 3, 2), 0
  elseif st == "arrowTell" then return K.bow + through(t, 0.6, 3), 0
  elseif st == "arrow" then return K.pole + 1, lying
  elseif st == "toppleTell" then return K.pole + 1, math.sin(t * 14) * 0.02 * self.dir * (1 + t * 3)
  elseif st == "wheelTell" then return K.pole + 1, math.sin(t * 20) * 0.04
  elseif st == "topple" or st == "wheel" then return K.pole + 1, self.angle
  elseif st == "dropTell" then return K.pole + 1, lying + (t > 0.5 and math.sin(t * 50) * 0.02 or 0)
  elseif st == "drop" then return K.pole + 1, lying
  elseif st == "lashTell" then return K.bow + through(t, 0.45, 3), 0
  elseif st == "lash" then return K.lash + math.min(1, t / T.lashTime), 0
  elseif st == "open" then
    if self.w > 100 then return K.pole + 0.5 + 0.5 * math.sin(t * 9), lying + math.sin(t * 60) * 0.05 * math.max(0, 1 - t * 2) end
    return K.pant + around(t, 4, 2), 0
  elseif st == "flip" then return K.limp, -self.dir * t * 6
  elseif st == "down" then return K.limp + around(t, 2, 2), 0
  elseif st == "dying" then return t < 1.2 and K.limp + around(t, 5, 2) or K.pole, t < 1.2 and 0 or lying
  elseif st == "dead" then return K.pole, lying end
  return K.hunch + around(t, 5, 2), 0
end
function Withy:eye()
  local st, feet = self.state, self.y + self.h
  if st == "dropTell" then return self:middle() + self.dir * 92, feet - 15 end
  if st == "toppleTell" or st == "wheelTell" then return self:middle(), feet - 184 end
  return self:middle() + self.dir * 48, feet - 100
end

function Withy:drawBody()
  local key, angle = self:pose()
  local st, x, y = self.state, math.floor(self:middle() + 0.5), math.floor(self.y + self.h + 0.5)
  if st == "topple" then return self:put(key, self.foot, self.arena.floor, angle, self.dir, 1, 120, 248)
  elseif st == "wheel" then return self:put(key, x, self.arena.floor - T.wheelHigh, self.leaned, self.dir, 0.86, 120, 145)
  elseif st == "flip" then return self:put(key, x, y, angle, self.dir, 1, 120, 200) end
  local flat = math.min(1, math.abs(self.leaned) / (math.pi / 2)) -- upright she stands on her end, flat she lies on her side
  local face = flat > 0.2 and self.dir or (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn))
  self:put(key, x, y - 15 * flat, self.leaned, face, 1, 120, 248 - 103 * flat)
end

function Withy:draw()
  local lg, a = love.graphics, self.arena
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1)
  self:indoors(function()
    self:drawBody()
    if self.grew then -- what comes up where she lies
      local left, shoot = self:openFor() - self.t, self.figure.tags[7][4]
      for i = 0, 7 do
        local up = self.state == "sprout" and math.sin(math.min(1, math.max(0, self.t - math.abs(i - 3.5) * 0.008) / (T.sproutTime + 0.15)) * math.pi) ^ 0.5 or left < T.sproutTell and 0.14 + 0.1 * (1 - left / T.sproutTell) or 0
        if up > 0 then self.figure:draw(shoot + i % 3, self.grew - FLAT[1] / 2 + 11 + i * 22, a.floor + (1 - up) * (T.sproutHigh + 18), math.sin(self.clock * 17 + i * 1.7) * 0.05, i % 2 * 2 - 1, 0.9 + 0.12 * up) end
      end
    end
  end)
  self:drawBits()
end

-- leaves and splinters
function Withy:flourish(dt)
  local fx, st, a, d = self.fx, self.state, self.arena, self.dir
  local _, want = self:pose()
  if st == "wheel" then -- she tips into it; angle is where she really is
    if st ~= self.lastState then self.tips = want - 2 * math.pi * math.floor(want / (2 * math.pi) + 0.5) end
    self.leaned = want - self.tips * math.exp(-self.t * 22)
  elseif st == "topple" or st == "flip" then self.leaned = want
  else
    self.leaned = self.leaned - 2 * math.pi * math.floor((self.leaned - want) / (2 * math.pi) + 0.5)
    self.leaned = self.leaned + (want - self.leaned) * (1 - math.exp((st == "arrow" and -55 or -15) * dt))
  end
  local x, feet = self:middle(), self.y + self.h
  if st ~= self.lastState then
    if st == "topple" then fx:arc(self.foot, a.floor, T.tall - 10, -math.pi / 2, d > 0 and 0 or -math.pi, 30, T.toppleTime + 0.12)
    elseif st == "lash" then fx:arc(x, a.floor - 30, T.lashReach + 24, d > 0 and -1.9 or math.pi + 1.9, d > 0 and 0.35 or math.pi - 0.35, 30)
    elseif st == "sprout" then
      for i = 0, 7 do fx:chips(self.grew - FLAT[1] / 2 + 11 + i * 22, a.floor, 2, 300) fx:burst(self.grew - FLAT[1] / 2 + 11 + i * 22, a.floor - 20, 2, 330, -math.pi / 2, 0.5) end
      fx:puffs(self.grew, a.floor, 10, 260)
      fx:ring(self.grew, a.floor - 2, 120, 0.16, 0, 0.4)
    elseif st == "open" and self.w > 100 then for i = -3, 3 do fx:puffs(x + i * 30, a.floor, 2, 120) end
    elseif st == "flip" then for _ = 1, 14 do fx:ember(x + fx:random(-50, 50), feet - fx:random(10, 90), 70) end end
    self.lastState, self.touched = st, nil
  end
  if st == "arrow" and fx:random(0, 1) < dt * 45 then fx:burst(x - d * 90, feet - fx:random(4, 26), 1, 300, d > 0 and math.pi or 0, 0.4)
  elseif st == "wheel" then
    local under = math.floor(self.angle / math.pi) -- one end after the other comes down
    if self.touched and under ~= self.touched then
      fx:chips(x, a.floor, 5, 260) fx:puffs(x, a.floor, 6, 170) fx:ring(x, a.floor - 2, 60, 0.16, 0, 0.3) fx:burst(x, a.floor - 6, 6, 330, -math.pi / 2, 1)
    end
    self.touched = under
  end
  if self.grew and st == "open" and self:openFor() - self.t < T.sproutTell and fx:random(0, 1) < dt * 30 then fx:chips(self.grew + fx:random(-0.5, 0.5) * FLAT[1], a.floor, 1, 140) end
end

function Withy:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  local k = self.move and math.min(1, self.t / (T[self.move].tell * self:pace())) or 0
  local x, y = self:middle() + ox, self.y + oy
  if st ~= "dead" and st ~= "sleep" then lighting:glowAt(x, y + self.h / 2, 40, 0.75, 0.95, 0.4, 0.14) end
  if self.aim and st:sub(-4) == "Tell" then
    local move = self.move
    if move == "arrow" then Boss.band(a.x0 + ox, a.floor - 30 + oy, a.x1 - a.x0, 30, 0.8, 1, 0.45, 0.04 + 0.14 * k)
    elseif move == "topple" then local far = -self.side * T.tall Boss.band(math.min(self:middle(), self:middle() + far) + ox, a.floor - 18 + oy, T.tall, 18, 0.8, 1, 0.45, 0.06 + 0.24 * k)
    elseif move == "wheel" then for _, m in ipairs(self:marks()) do lg.setColor(0.8, 1, 0.45, 0.25 + 0.5 * k) lg.ellipse("fill", m + ox, a.floor - 2 + oy, 30, 5) end
    elseif move == "drop" then Boss.band(self.aim - FLAT[1] / 2 + ox, a.floor - 14 + oy, FLAT[1], 14, 0.8, 1, 0.45, 0.08 + 0.3 * k)
    else lighting:glowAt(x + self.dir * 60, y + 40, 44, 0.8, 1, 0.45, 0.45 * k) end
  elseif self.grew then
    local left = self:openFor() - self.t
    if st == "sprout" or left < T.sproutTell then Boss.band(self.grew - FLAT[1] / 2 + ox, a.floor - T.sproutHigh + oy, FLAT[1], T.sproutHigh, 0.6, 1, 0.4, st == "sprout" and 0.32 or 0.2 * (1 - left / T.sproutTell)) end
  end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 0.8, 1, 0.5)
  self:drawLight(lighting, ox, oy)
end

function Withy:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.4 or self.state == "sleep" and 0.3 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + self.h / 2, radius = 230, color = { 0.76 * k, 0.76 * k, 0.56 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 120 + (i % 2) * 130, radius = 250, color = { 0.38, 0.3, 0.3 } } end
end

function Withy:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.state == "lash" then love.graphics.rectangle("line", self:strikeBox(T.lashReach, T.lashHigh)) end
  if self.grew then love.graphics.rectangle("line", self.grew - FLAT[1] / 2, self.arena.floor - T.sproutHigh, FLAT[1], T.sproutHigh) end
  love.graphics.setColor(1, 1, 1)
end

return Withy

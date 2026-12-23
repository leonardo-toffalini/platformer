local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Stilt: a harvestman as tall as the room he stands in. When something has hold of him he lets go of the leg, and the leg goes on without
-- him: each break leaves him two fewer, and two more that walk by themselves. What he asks is the walls, which the frog has just learned to
-- hold on to: be up one when his feet rake the floor, and be able to let go of it when they come for that. The fight is designed in
-- concept/bosses/cradlewood.md, on the rules all bosses share (libs/boss.lua). An optional boss: with his light the frog slides down a
-- wall more slowly (gripSpeed in libs/player.lua).
local Stilt = Boss:extend()
Stilt.gives, Stilt.learn = "grip", "Walls hold you longer now"

local T = {
  wakeTime = 2.8, metTime = 0.6,
  health = 64, breakEvery = 8, halfway = 2, faster = 0.85,
  cage = { tell = 0.75, open = 0.95, from = -200, to = 1000 },
  scythe = { tell = 0.75, open = 0.95, from = -200, to = 1000 },
  rake = { tell = 1.15, open = 1.0, from = -200, to = 1000 },
  pin = { tell = 0.7, open = 0.95, from = -200, to = 1000 },
  drop = { tell = 0.75, open = 1.05, from = -200, to = 1000 },
  hoverHigh = 135, hoverFar = 120, hoverSpeed = 230, workHigh = 215, -- his body over the floor, between moves and while his legs work
  cageApart = 78, cageWide = 34, cageTime = 0.16, cageThen = 0.62,   -- two feet beside the frog, then one on it
  scytheSpeed = 600, scytheHigh = 30, scytheWide = 46,
  rakeTime = 0.45, rakeHigh = 90,
  pinTime = 0.35, pinWide = 46, pinFrom = 44, pinTo = 330,
  dropFrom = 285, dropSpeed = 1050,
}
Stilt.T = T
Stilt.CHAIN = { cage = "drop", scythe = "cage", rake = "pin", drop = "scythe" }
local MOVES = { "cage", "scythe", "rake", "drop", "pin" }
local W, H = 62, 46
-- his body (tools/spriteGen/stilt.js), and his legs a thigh and a shin at a time (stilt-legs.js): how long those are
local K
local THIGH, SHIN, LIT = 1, 2, 3
Stilt.LIGHT, Stilt.DUST = { 1, 0.72, 0.34 }, { 0.5, 0.46, 0.4 }
local LONG = { 150, 230 }
local legs, legQuads

local function load()
  if legs then return end
  Stilt.figure = Figure.load("stilt")
  K, legs = Stilt.figure.keys, love.graphics.newImage("sprites/enemies/stilt-legs.png")
  legQuads = Boss.cut(legs, 3, 1, 256, 28)
end
function Stilt:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Stilt:reset()
  self:fresh((self.arena.x0 + self.arena.x1) / 2 - W / 2, self.arena.top + 30, -1)
  self.blades, self.stamps, self.lean, self.lastState, self.wasX = nil, {}, 0, nil, nil
  self:stand()
end

function Stilt:fast() return self.breaks >= T.halfway end
Stilt.SOFT = { sleep = true, wake = true, gap = true, open = true, flip = true, down = true, dying = true, dead = true, cage = true, scythe = true, rake = true, pin = true }
Stilt.ATTACK = { drop = true }
Stilt.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Stilt.DOWN = { flip = true, down = true }
for _, m in ipairs(MOVES) do Stilt.SOFT[m .. "Tell"] = true end
function Stilt:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Stilt:woken(player) return player.y > self.arena.floor - 190 end
local touching = Boss.touching

-- what his feet are hitting now: a list of { x, y, w, h }
function Stilt:struck()
  local st, t, a, l = self.state, self.t, self.arena, {}
  if st == "cage" then
    local later = t - T.cageThen * self:pace()
    if t < T.cageTime then
      for s = -1, 1, 2 do l[#l + 1] = { x = self.aim + s * T.cageApart - T.cageWide / 2, y = a.top, w = T.cageWide, h = a.floor - a.top } end
    elseif later >= 0 and later < T.cageTime then l[1] = { x = self.aim - T.cageWide / 2, y = a.top, w = T.cageWide, h = a.floor - a.top } end
  elseif st == "scythe" then
    for _, b in ipairs(self.blades) do if b.t >= 0 then l[#l + 1] = { x = b.x - T.scytheWide / 2, y = a.floor - T.scytheHigh, w = T.scytheWide, h = T.scytheHigh } end end
  elseif st == "rake" and t < T.rakeTime then l[1] = { x = a.x0, y = a.floor - T.rakeHigh, w = a.x1 - a.x0, h = T.rakeHigh }
  elseif st == "pin" and t < T.pinTime then
    for _, x in ipairs({ a.x0, a.x1 - T.pinWide }) do l[#l + 1] = { x = x, y = a.floor - T.pinTo, w = T.pinWide, h = T.pinTo - T.pinFrom } end
  end
  return l
end

function Stilt:cageHits(x, y, w, h)
  for _, b in ipairs(self:struck()) do if touching({ x = x, y = y, w = w, h = h }, b.x, b.y, b.w, b.h) then return { x = self.state == "rake" and x + w / 2 or b.x + b.w / 2 } end end
end

function Stilt:turnOver(player)
  self.blades = nil
  self:shards(self:middle(), self.y + H / 2, 18, 360, { 0.6, 0.42, 0.3 })
  self:knock(player)
  self:letGo()
end
function Stilt:again() self:start("drop") self.after = nil end
function Stilt:soulAt() return self:middle(), self.arena.floor - 60 end
function Stilt:release() self.opening, self.freed = true, 0 end
function Stilt:begin(move) self:go(move .. "Tell") end

function Stilt:fits(move, player, chained)
  local px, a = player.x + player.w / 2, self.arena
  if move == "pin" and not chained then return px < a.x0 + 110 or px > a.x1 - 110 end -- for whoever keeps to the walls
  return chained or Boss.fits(self, move, player)
end

function Stilt:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, mid = player.x + player.w / 2, (a.x0 + a.x1) / 2
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then
    if st == "wake" then self:fly(mid, a.floor - T.hoverHigh, 200, dt) end
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, T.hoverFar) * T.hoverFar, a.floor - T.hoverHigh + math.sin(t * 5) * 7, T.hoverSpeed, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if move == "drop" then self:fly(first and px or self.aim, a.floor - T.dropFrom, 900, dt)
    else self:fly(move == "cage" and (first and px or self.aim) or mid, a.floor - T.workHigh, 420, dt) end
    if self:tell(player, T[move].tell) then
      if move == "scythe" then
        local from = self.aim < mid and 1 or -1 -- from the wall further away; once a leg is loose, it answers from the other
        self.blades = { { dir = -from, t = 0 } }
        if self.breaks > 0 then self.blades[2] = { dir = from, t = -1.2 * pace } end
        for _, b in ipairs(self.blades) do b.x = b.dir > 0 and a.x0 or a.x1 end
      end
      self.quake = move ~= "drop" and move ~= "scythe" and 0.12 or nil
      Sound.play(move == "scythe" and "whip" or "thud", move == "scythe" and 0.6 or 1.3)
      self:go(move)
    end
  elseif st == "cage" then
    local third = T.cageThen * pace
    if t >= third and t - dt < third then self.quake = 0.12 Sound.play("thud", 1.1) end
    if t > third + T.cageTime then self:finish(player) end
  elseif st == "scythe" then
    local going
    for _, b in ipairs(self.blades) do
      b.t = b.t + dt
      if b.t >= 0 then
        if b.t - dt < 0 then Sound.play("whip", 0.75) end
        b.x = b.x + b.dir * T.scytheSpeed / pace * dt
      end
      going = going or b.x > a.x0 - 30 and b.x < a.x1 + 30
    end
    if not going then self:finish(player) end
  elseif st == "rake" or st == "pin" then
    if t > T[st .. "Time"] then self:finish(player) end
  elseif st == "drop" then
    self.y = math.min(a.floor - H, self.y + T.dropSpeed / pace * dt)
    if self.y >= a.floor - H then
      Sound.play("thud", 0.8)
      self.quake = 0.2
      self:shards(self:middle(), a.floor - 4, 12, 280, { 0.5, 0.36, 0.26 })
      self:finish(player)
    end
  elseif st == "open" then
    self:fly(self:middle(), a.floor, 900, dt) -- his knees give
    if t > self:openFor() then self:go("gap") end
  end
  self:step(dt, player)
  self:flourish(dt)
  self:done(solids, dt, player)
end

---------------------------------------------------------------- his legs. Only pictures: what they hit is in struck()

-- where a foot stands when nothing is asked of it: out to its side, and up the wall if the floor ends first
function Stilt:stance(l)
  local a = self.arena
  local x, y = self:middle() + l.side * l.far, a.floor
  if x < a.x0 then y, x = y - (a.x0 - x), a.x0 elseif x > a.x1 then y, x = y - (x - a.x1), a.x1 end
  return x, y
end

function Stilt:stand()
  self.legs, self.loose = {}, {} -- loose: { x, y, side }, the legs he has let go of
  for i = 1, 4 do for side = -1, 1, 2 do
    local l = { side = side, far = 40 + i * 58, i = i }
    l.x, l.y = self:stance(l)
    self.legs[#self.legs + 1] = l
  end end
end

-- a break: the longest two come off, and stay standing
function Stilt:letGo()
  if #self.legs <= 4 then return end
  for _ = 1, 2 do
    local l = table.remove(self.legs)
    self.loose[#self.loose + 1] = { x = l.x, y = self.arena.floor, side = l.side, hop = 0 }
  end
end

-- where the attack going on wants this foot (the n-th), or nothing: x, y, how quickly
function Stilt:asked(n)
  local st, t, a, move = self.state, self.t, self.arena, self.move
  local tell, late = st:sub(-4) == "Tell", st ~= "gap" and self.aim
  if not late or not tell and st ~= move then return end
  if move == "cage" and n <= 3 then
    local x = self.aim + (n == 1 and -1 or n == 2 and 1 or 0) * T.cageApart
    local down = st == "cage" and (n < 3 or t >= T.cageThen * self:pace())
    return x, down and a.floor or a.floor - 170 + math.sin(self.t * 40) * 2, down and 90 or 14
  elseif move == "scythe" and n == 1 then
    local b = self.blades and self.blades[1]
    if b then return math.max(a.x0, math.min(a.x1, b.x)), a.floor - 4, 60 end
    return self.aim < (a.x0 + a.x1) / 2 and a.x1 or a.x0, a.floor - 30, 12
  elseif move == "rake" then
    local x = a.x0 + (a.x1 - a.x0) * (n - 0.5) / #self.legs
    if tell then return x, a.floor - 60 - 70 * math.min(1, t), 9 end
    return x + math.sin(t * 60 + n * 2) * 26, a.floor - (math.floor(t * 24 + n) % 2) * 50, 70
  elseif move == "pin" then
    local x = n % 2 == 0 and a.x1 or a.x0
    local y = a.floor - 80 - 75 * math.floor((n - 1) / 2)
    if tell then return x + (n % 2 == 0 and -90 or 90), y, 12 end
    return x, y, 80
  end
end

function Stilt:step(dt, player)
  local moving = {}
  for _, l in ipairs(self.legs) do if l.t then moving[l.side * (l.i % 2 == 0 and 1 or -1)] = true end end
  for n, l in ipairs(self.legs) do
    local x, y, quick = self:asked(n)
    if x then
      local k = 1 - math.exp(-quick * dt)
      l.x, l.y, l.t = l.x + (x - l.x) * k, l.y + (y - l.y) * k, nil
    else
      local hx, hy = self:stance(l)
      if self.DOWN[self.state] or self.state == "dying" or self.state == "dead" then l.x, l.y, l.t = l.x + (hx - l.x) * math.min(1, 6 * dt), math.min(self.arena.floor, l.y + 700 * dt), nil
      elseif l.t then -- a stride, over the floor
        l.t = math.min(1, l.t + dt / 0.17)
        l.x, l.y = l.fx + (hx - l.fx) * l.t, l.fy + (hy - l.fy) * l.t - math.sin(l.t * math.pi) * 34
        if l.t == 1 then l.t = nil self.fx:puffs(l.x, l.y, 2, 60) end
      elseif math.abs(hx - l.x) + math.abs(hy - l.y) > 52 and not moving[l.side * (l.i % 2 == 0 and -1 or 1)] then l.t, l.fx, l.fy = 0, l.x, l.y end
    end
  end
  local a = self.arena
  for i, l in ipairs(self.loose) do -- they keep to the walls, a little restless, and come out when they are asked
    local b = self.blades and self.blades[2]
    local rest = l.side < 0 and a.x0 + 26 + 34 * math.floor((i - 1) / 2) or a.x1 - 26 - 34 * math.floor((i - 1) / 2)
    if b and i == 1 and b.t >= 0 then l.x = math.max(a.x0 + 6, math.min(a.x1 - 6, b.x))
    elseif self.state ~= "dead" then l.x = l.x + math.max(-260 * dt, math.min(260 * dt, rest - l.x)) end
    l.hop = math.max(0, math.sin(self.t * 5 + i * 2.1) - 0.7) * 20
  end
end

function Stilt:pose()
  local st, t, through, around = self.state, self.t, Boss.through, Boss.around
  if st == "sleep" then return K.asleep + around(t, 0.7, 2)
  elseif st == "wake" then return t < 0.9 and not self.met and K.asleep or K.calm + around(t, 4, 2)
  elseif st == "drop" or st == "dropTell" and t > 0.35 then return K.drop + (st == "drop" and 1 or through(t - 0.35, 0.3, 2))
  elseif st == "open" then return K.pant + around(t, 4, 2)
  elseif st == "flip" then return K.limp
  elseif st == "down" then return t < 1.8 and K.limp + around(t, 3, 2) or K.pant + around(t, 8, 2)
  elseif st == "dying" then return t < 1.2 and K.pant + around(t, 4, 2) or K.limp
  elseif st == "dead" then return K.limp
  elseif st ~= "gap" then return K.strain + around(t, 10, 2) end
  return K.calm + around(t, 2, 2)
end
function Stilt:eye() return self:middle() + self.dir * 24, self.y - 2 end
function Stilt:heart() return self:middle(), self.y + H / 2 end

-- what his feet throw up
function Stilt:flourish(dt)
  local fx, st, t, a, pace = self.fx, self.state, self.t, self.arena, self:pace()
  local began = st ~= self.lastState
  local function stamp(x)
    fx:ring(x, a.floor - 2, 74, 0.16, 0, 0.35)
    fx:puffs(x, a.floor, 7, 220)
    fx:chips(x, a.floor, 4, 260)
    fx:burst(x, a.floor - 6, 8, 420, -math.pi / 2, 0.9)
    self.stamps[#self.stamps + 1] = { x = x, t = 0 }
  end
  if began and st == "cage" then stamp(self.aim - T.cageApart) stamp(self.aim + T.cageApart) end
  if st == "cage" and t >= T.cageThen * pace and t - dt < T.cageThen * pace then stamp(self.aim) end
  if st == "scythe" then
    for _, b in ipairs(self.blades) do
      if b.t >= 0 and b.x > a.x0 and b.x < a.x1 and fx:random(0, 1) < dt * 45 then
        fx:burst(b.x, a.floor - 5, 2, 420, b.dir > 0 and -2.5 or -0.64, 0.4)
        fx:puffs(b.x, a.floor, 1, 80, -b.dir)
      end
    end
  elseif st == "rake" and t < T.rakeTime then
    for _, l in ipairs(self.legs) do if l.y > a.floor - 8 and fx:random(0, 1) < dt * 30 then fx:burst(l.x, a.floor - 5, 2, 340, -math.pi / 2, 1.1) fx:puffs(l.x, a.floor, 1, 90) end end
  elseif began and st == "pin" then
    for _, l in ipairs(self.legs) do
      local left = l.x < (a.x0 + a.x1) / 2
      fx:burst(left and a.x0 + 4 or a.x1 - 4, l.y, 6, 360, left and 0 or math.pi, 1)
      fx:ring(left and a.x0 + 3 or a.x1 - 3, l.y, 30, 1, 0, 0.3)
    end
  end
  for i = #self.stamps, 1, -1 do local s = self.stamps[i] s.t = s.t + dt if s.t > 0.22 then table.remove(self.stamps, i) end end
  local drift = math.max(-0.22, math.min(0.22, ((self.x - (self.wasX or self.x)) / dt) * 0.0009))
  self.wasX = self.x
  self.lean = self.lean + (drift - self.lean) * (1 - math.exp(-9 * dt))
  self.lastState = st
end

-- one stretch of a leg, from a joint to the next
local function bone(kind, x1, y1, x2, y2)
  local d = math.sqrt((x2 - x1) ^ 2 + (y2 - y1) ^ 2)
  love.graphics.draw(legs, legQuads[kind], x1, y1, math.atan2(y2 - y1, x2 - x1), d / (kind == THIGH and LONG[1] or LONG[2]), 1, 12, 14)
end

-- where the knee is between a hip and a foot: as high as it can be
local function knee(hx, hy, fx, fy)
  local dx, dy = fx - hx, fy - hy
  local d = math.max(1, math.sqrt(dx * dx + dy * dy))
  local far = math.max(LONG[2] - LONG[1] + 4, math.min(LONG[1] + LONG[2] - 4, d))
  local along = (LONG[1] ^ 2 - LONG[2] ^ 2 + far * far) / (2 * far)
  local out = math.sqrt(math.max(0, LONG[1] ^ 2 - along * along))
  local ux, uy = dx / d, dy / d
  along = along * d / far
  if ux < 0 then out = -out end
  return hx + ux * along + uy * out, hy + uy * along - ux * out
end

function Stilt:drawLeg(l)
  local hx, hy = self:middle() + l.side * (6 + l.i * 4), self.y + H / 2 + 4
  local kx, ky = knee(hx, hy, l.x, l.y)
  bone(THIGH, hx, hy, kx, ky)
  bone(SHIN, kx, ky, l.x, l.y)
end

function Stilt:drawBody()
  local shake = self.state:sub(-4) == "Tell" and self.t > 0.3 and math.sin(self.t * 95) * math.min(1.6, self.t * 2) or 0
  local face = (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn))
  self:put(self:pose(), math.floor(self:middle() + shake + 0.5), math.floor(self.y + H / 2 + 0.5), self.state == "flip" and 0 or self.lean, face, 1)
end

function Stilt:draw()
  local lg, a = love.graphics, self.arena
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1)
  self:indoors(function()
    lg.setColor(0.62, 0.6, 0.66)
    for _, l in ipairs(self.legs) do if l.i % 2 == 0 then self:drawLeg(l) end end
    lg.setColor(1, 1, 1)
    self:drawBody()
    for _, l in ipairs(self.legs) do if l.i % 2 == 1 then self:drawLeg(l) end end
    for i, l in ipairs(self.loose) do -- a shin on its own, with the knee lit, and what is left of the thigh nodding over it
      local x, y = l.x + math.sin(self.t * 1.7 + i) * 7, a.floor - 168 - l.hop
      bone(LIT, x, y, l.x, a.floor - l.hop)
      bone(THIGH, x, y, x - l.side * (46 + math.sin(self.t * 2.3 + i) * 8), y + 34)
    end
    lg.setColor(1, 1, 1)
  end)
  self:drawBits()
end

function Stilt:drawGlow(lighting, ox, oy)
  local lg, st, a, move = love.graphics, self.state, self.arena, self.move
  local tell = st:sub(-4) == "Tell" and self.aim
  local k = tell and math.min(1, self.t / (T[move].tell * self:pace())) or 1
  local function spot(x, wide) lg.setColor(1, 0.7, 0.3, 0.2 + 0.6 * k) lg.ellipse("line", x + ox, a.floor - 2 + oy, wide, 7) end
  if move == "cage" and (tell or st == "cage") then
    if tell then for s = -1, 1, 2 do spot(self.aim + s * T.cageApart, 40 - 20 * k) end
    elseif self.t < T.cageThen * self:pace() then k = self.t / (T.cageThen * self:pace()) spot(self.aim, 46 - 26 * k) end
  elseif move == "scythe" and tell then
    local x = self.aim < (a.x0 + a.x1) / 2 and a.x1 or a.x0
    for i = 0, 3 do lighting:glowAt(x + (x == a.x0 and 1 or -1) * i * 34 * k + ox, a.floor - 12 + oy, 30, 1, 0.6, 0.25, 0.5 * k) end
  elseif move == "scythe" and st == "scythe" then
    for _, b in ipairs(self.blades) do
      if b.t >= 0 then lighting:glowAt(b.x + ox, a.floor - 12 + oy, 34, 1, 0.65, 0.3, 0.7)
      else lighting:glowAt((b.dir > 0 and a.x0 or a.x1) + ox, a.floor - 14 + oy, 40, 1, 0.6, 0.25, 0.35 + 0.25 * math.sin(self.t * 20)) end
    end
  elseif move == "rake" and (tell or st == "rake") then
    Boss.band(a.x0 + ox, a.floor - T.rakeHigh + oy, a.x1 - a.x0, T.rakeHigh, 1, 0.55, 0.22, tell and 0.05 + 0.2 * k or 0.4)
    lg.setColor(1, 0.7, 0.3, 0.2 + 0.5 * k)
    lg.line(a.x0 + ox, a.floor - T.rakeHigh + oy, a.x1 + ox, a.floor - T.rakeHigh + oy)
  elseif move == "pin" and (tell or st == "pin") then
    for _, x in ipairs({ a.x0, a.x1 - T.pinWide }) do
      Boss.band(x + ox, a.floor - T.pinTo + oy, T.pinWide, T.pinTo - T.pinFrom, 1, 0.55, 0.22, tell and 0.06 + 0.26 * k or 0.45)
    end
  elseif tell and move == "drop" then spot(self.aim, 70 - 34 * k) end
  if st ~= "sleep" and not self.DOWN[st] and st ~= "dying" and st ~= "dead" then lighting:glowAt(self:middle() + self.dir * 24 + ox, self.y - 2 + oy, tell and 26 or 18, 1, 0.75, 0.35, tell and 0.8 or 0.45) end
  for i, l in ipairs(self.loose) do lighting:glowAt(l.x + math.sin(self.t * 1.7 + i) * 7 + ox, a.floor - 168 - l.hop + oy, 20, 1, 0.75, 0.35, 0.5) end
  for _, s in ipairs(self.stamps) do -- the way a foot came down
    local u = 1 - s.t / 0.22
    lg.setColor(1, 0.8, 0.45, 0.5 * u * u)
    lg.rectangle("fill", s.x - 9 * u + ox, a.top + (a.floor - a.top) * (1 - u) * 0.5 + oy, 18 * u, (a.floor - a.top) * (1 - (1 - u) * 0.5))
    lg.setColor(1, 0.97, 0.85, 0.7 * u)
    lg.rectangle("fill", s.x - 2 + ox, a.floor - 190 * u + oy, 4, 190 * u)
  end
  self:drawFreed(lighting, ox, oy, 1, 0.8, 0.5)
  self:drawLight(lighting, ox, oy)
end

function Stilt:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 14, radius = 260, color = { 1.05 * k, 0.86 * k, 0.6 * k } }
  for i = 1, 4 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i % 2 == 0 and 0.8 or 0.2), y = a.top + i * 100 - 40, radius = 240, color = { 0.4, 0.38, 0.36 } } end
  for _, l in ipairs(self.loose) do list[#list + 1] = { x = l.x, y = a.floor - 160, radius = 100, color = { 0.6, 0.45, 0.25 } } end
end

function Stilt:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  for _, b in ipairs(self:struck()) do love.graphics.rectangle("line", b.x, b.y, b.w, b.h) end
  love.graphics.setColor(1, 1, 1)
end

return Stilt

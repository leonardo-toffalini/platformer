local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")
local smear = require("libs.smear")

-- Molt: a cicada who has kept every skin she ever grew out of. She climbs out of the one she has on, and it stays behind and does what
-- she has just done, from the same place and the same way: whatever the frog has got past comes once more. Each break takes a skin off
-- her for good, and what is under it is paler and quicker. The fight is designed in concept/bosses/cradlewood.md, on the rules all
-- bosses share (libs/boss.lua). An optional boss: with her light the frog is up again sooner after it is hurt (steadyStun in libs/player.lua).
local Molt = Boss:extend()
Molt.gives, Molt.learn = "steady", "You are back on your feet sooner now"

local T = {
  wakeTime = 2.6, metTime = 0.6,
  health = 62, breakEvery = 8, skins = 3, halfway = 2, faster = 0.85,
  rush = { tell = 0.7, open = 1.25, from = -200, to = 1000 },
  leap = { tell = 0.7, open = 1.25, from = -200, to = 1000 },
  hook = { tell = 0.7, open = 1.15, from = -200, to = 60 },
  wings = { tell = 0.75, open = 1.2, from = -200, to = 1000 },
  pincer = { tell = 0.85, open = 1.0, from = -200, to = 1000 },
  echo = 0.95,                              -- the skin does it again this long after she began
  walk = 210, keep = 190,
  rushSpeed = 520, rushPast = 220,
  leapTime = 0.62, leapPeak = 150, leapMost = 330,
  hookTime = 0.14, hookReach = 76, hookHigh = 80, hookFrom = 50,
  wingsHigh = 48, wingsSpeed = 480, wingsPast = 210,
  pincerFar = 205,
}
Molt.T = T
Molt.CHAIN = { rush = "leap", leap = "wings", wings = "rush" }
local MOVES = { "rush", "leap", "wings", "pincer", "hook" }
local W, H = 78, 48
local EMPTY = 4 -- the row of a skin with nobody in it (tools/spriteGen/molt.js); the others: how many skins she has lost
local K, OLD
Molt.LIGHT, Molt.DUST = { 1, 0.68, 0.32 }, { 0.55, 0.44, 0.34 }

local function load()
  if K then return end
  Molt.figure = Figure.load("molt")
  K = Molt.figure.keys
  OLD = { { 0, 90, K.walk }, { 0, 190, K.low + 2 }, { 1, 70, K.raise + 1 }, { 1, 170, K.walk + 1 }, { 1, 250, K.low + 2 } } -- the skins on the walls: { left or right, below the roof, key }
end
function Molt:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Molt:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, -1)
  self.husks = {} -- { x, y, dir, move, t (below 0: it waits), fromX, goalX, lasts }
end

function Molt:fast() return self.breaks >= T.halfway end
Molt.SOFT = { sleep = true, wake = true, gap = true, open = true, flip = true, down = true, dying = true, dead = true }
Molt.ATTACK = { rush = true, leap = true, hook = true, wings = true, pincer = true }
Molt.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Molt.DOWN = { flip = true, down = true }
for _, m in ipairs(MOVES) do Molt.SOFT[m .. "Tell"] = true end
function Molt:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Molt:woken(player) return player.x > self.arena.x0 + 40 end
local touching = Boss.touching

-- where a move has it after u (0..1): she and her skins go the same way
function Molt:path(o, u)
  local x, ground = o.fromX + (o.goalX - o.fromX) * u, self.arena.floor - H
  if o.move == "leap" then return x, ground - 4 * T.leapPeak * u * (1 - u) end
  if o.move == "wings" then return x, ground - T.wingsHigh end
  return x, ground
end

local function hits(o, p)
  if o.move == "hook" then
    local long = W / 2 + T.hookReach
    if touching(p, o.dir > 0 and o.x + W / 2 or o.x + W / 2 - long, o.y + H - T.hookHigh, long, T.hookHigh) then return true end
  end
  return touching(p, o.x + 4, o.y + 4, W - 8, H - 4)
end
function Molt:hurts(p) return hits(self, p) end

function Molt:cageHits(x, y, w, h)
  for _, o in ipairs(self.husks) do if o.t >= (o.move == "leap" and 0.12 or 0) and o.t <= o.lasts and hits(o, { x = x, y = y, w = w, h = h }) then return { x = o.x + W / 2, what = "skin-" .. o.move } end end
end

function Molt:turnOver(player)
  for _, o in ipairs(self.husks) do self:shards(o.x + W / 2, o.y + H / 2, 12, 300, { 0.8, 0.56, 0.26 }) end
  self.husks = {}
  self:shards(self:middle(), self.y + H / 2, 24, 420, { 0.7, 0.46, 0.24 })
  self:knock(player)
end
function Molt:again(player) self:start(self:fits("pincer", player) and "pincer" or "rush") self.after = nil end
function Molt:soulAt() return self:middle(), self.arena.floor - 60 end
function Molt:release() self.opening, self.freed = true, 0 end

function Molt:begin(move)
  if move == "pincer" then self.husks = {} end
  self.side = nil
  self:go(move .. "Tell")
end

function Molt:fits(move, player, chained)
  local px, a = player.x + player.w / 2, self.arena
  if move == "hook" and (px < a.x0 + 150 or px > a.x1 - 150) then return false end -- room for her, and for the frog to step back
  if move == "pincer" and (px < a.x0 + T.pincerFar + W / 2 or px > a.x1 - T.pincerFar - W / 2) then return false end -- and room for both of them
  return chained and move ~= "hook" or Boss.fits(self, move, player)
end

-- she does it, and leaves a skin behind that will
function Molt:launch(move, player)
  local dir, speed = self.dir, move == "wings" and T.wingsSpeed or T.rushSpeed
  self.fromX, self.goalX = self.x, self.x
  if move == "leap" then
    local d = self.aim - self:middle()
    self.goalX = self:within(self.x + math.max(-T.leapMost, math.min(T.leapMost, d)))
    self.lasts = T.leapTime * self:pace()
  elseif move == "hook" then self.lasts = T.hookTime
  else
    self.goalX = self:within(self.aim + dir * (move == "wings" and T.wingsPast or T.rushPast) - W / 2)
    self.lasts = math.max(0.2, math.abs(self.goalX - self.x) / speed * self:pace())
  end
  if move == "pincer" then
    local o = self.husks[1]
    if o then o.fromX, o.goalX, o.lasts, o.t = o.x, self:within(self.aim + o.dir * T.rushPast - W / 2), self.lasts, 0 end
  else self.husks[#self.husks + 1] = { x = self.x, y = self.y, dir = dir, move = move, t = -T.echo * self:pace(), fromX = self.fromX, goalX = self.goalX, lasts = self.lasts } end
  Sound.play("whip", move == "wings" and 1.3 or 0.8)
  self:go(move)
end

function Molt:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - H
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then
  elseif st == "gap" then
    self:face(player)
    self:fall(dt)
    local side = self:sideOf(px, T.keep)
    local to = px + side * T.keep
    if math.abs(to - self:middle()) > 6 then self.x = self:within(self.x + (to > self:middle() and 1 or -1) * T.walk * dt) end
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) and (#self.husks == 0 or t > 1.2) then self.mercy = false self:start(self:choose(player, MOVES)) end

  elseif st:sub(-4) == "Tell" then
    if self.move ~= "pincer" and #self.husks > 0 then self.t = math.min(self.t, 0.15) t = self.t end -- she lets her skin finish
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if move == "hook" and first then
      self:face(player)
      local to = px - self.dir * (W / 2 + 13 + T.hookFrom)
      local d = to - self:middle()
      self.x = self:within(self.x + math.max(-420 * dt, math.min(420 * dt, d)))
    elseif move ~= "pincer" and first then -- she takes her run-up
      self.side = self.side or self:sideOf(px, T.keep)
      local d = px + self.side * T.keep - self:middle()
      self.x = self:within(self.x + math.max(-560 * dt, math.min(560 * dt, d)))
    end
    if move == "wings" then self.y = self.y + (ground - T.wingsHigh - self.y) * (1 - math.exp(-9 * dt))
    elseif move == "pincer" and first then -- one skin goes to the other side of the frog, and they wait for each other
      local side = self:middle() < px and -1 or 1
      local mine = self:within(px + side * T.pincerFar - W / 2)
      self.x = self.x + math.max(-520 * dt, math.min(520 * dt, mine - self.x))
      local o = self.husks[1]
      if not o then o = { x = self.x, y = ground, dir = side, move = "pincer", t = -99, lasts = 1 } self.husks[1] = o end
      o.x, o.dir = self:within(px - side * T.pincerFar - W / 2), side
    end
    if self:tell(player, T[move].tell) then
      if move == "wings" then self.y = ground - T.wingsHigh end
      self:launch(move, player)
    end
  elseif self.ATTACK[st] then
    local u = math.min(1, t / self.lasts)
    self.x, self.y = self:path(self, u)
    if u >= 1 then
      if st == "leap" then Sound.play("thud", 1) self.quake = 0.12 self:shards(self:middle(), a.floor - 4, 8, 240, { 0.5, 0.36, 0.26 }) end
      self.vy = 0
      self:finish(player)
    end
  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then self:crowded(player, "hook") end
  end

  self:flourish(dt)
  for i = #self.husks, 1, -1 do
    local o = self.husks[i]
    o.t = o.t + dt
    if o.t >= 0 then
      if o.t - dt < 0 then Sound.play("whip", 1.1) end
      if o.t <= o.lasts then o.x, o.y = self:path(o, o.t / o.lasts)
      else
        self:shards(o.x + W / 2, o.y + H / 2, 12, 260, { 0.8, 0.56, 0.26 })
        table.remove(self.husks, i)
      end
    end
  end
  self:done(solids, dt, player)
end

-- what somebody looks like who does this move, or is about to. u: how far along it is, 0..1; t: seconds
local through, around = Boss.through, Boss.around
local function doing(move, acting, u, t)
  if move == "leap" then return acting and K.leap + math.min(1, u) * 2 or K.sit + through(u, 0.7, 2)
  elseif move == "hook" then return acting and K.hook + math.min(1, u * 1.3) * 2 or K.raise + through(u, 0.7, 2)
  elseif move == "wings" then return K.hover + around(t, 22, 2) end
  return acting and K.run + around(t, 16, 3) or K.low + through(u, 0.7, 3)
end

function Molt:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return K.low + 2
  elseif st == "wake" then return t < 1 and not self.met and K.low + 2 - through(t, 1, 2) or K.hover + around(t, 18, 2)
  elseif st:sub(-4) == "Tell" then return doing(self.move, false, t / (T[self.move].tell * self:pace()), t)
  elseif self.ATTACK[st] then return doing(st, true, t / self.lasts, t)
  elseif st == "open" then return st == "open" and self.last[1] == "hook" and t < 0.1 and K.hook + 2 or K.pant + around(t, 4, 2)
  elseif st == "flip" then return K.limp
  elseif st == "down" then return t < 1.8 and K.limp + around(t, 5, 2) or K.pant + around(t, 8, 2)
  elseif st == "dying" then return t < 1.2 and K.pant + around(t, 4, 2) or K.limp + 1
  elseif st == "dead" then return K.limp + 1 end
  return K.walk + around(t, 11, 4)
end
function Molt:eye() return self:middle() + self.dir * 32, self.y + 10 end

function Molt:drawBody()
  local spin = self.state == "flip" and self.dir * -self.t * 7 or 0
  local face = (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn))
  self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - 24, spin, face, 1, 108, 92, math.min(T.skins, self.breaks), 24)
end

-- the skin o, dt seconds ago
function Molt:drawHusk(o, dt)
  local t = o.t - dt
  local x, y = o.x, o.y
  if dt > 0 then x, y = self:path(o, math.max(0, t / o.lasts)) end
  local soon = t > -0.3 and t < 0 and math.sin(o.t * 95) * 2 or 0
  local waits = o.move == "pincer" and self.t or math.max(0, t + T.echo)
  local key = doing(o.move, t >= 0, t >= 0 and t / o.lasts or waits / 0.5, math.abs(t))
  o.shows = o.shows or {}
  local i = self.figure:frame(dt > 0 and {} or o.shows, key, self.clock)
  local s = o.t < 0 and math.max(0, 1 + o.t / 0.3) * 0.08 or -0.05 -- it gathers itself too
  self.figure:draw(i, math.floor(x + W / 2 + soon + 0.5), math.floor(y + H + 0.5), 0, o.dir * (1 + s), 1 - s, 108, 116, EMPTY)
end

function Molt:draw()
  local lg, a = love.graphics, self.arena
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1, 0.55)
  for _, o in ipairs(OLD) do self.figure:draw(self.figure:frame({}, o[3], 0), o[1] == 0 and a.x0 or a.x1, a.top + o[2], o[1] == 0 and math.pi / 2 or -math.pi / 2, o[1] == 0 and -0.8 or 0.8, 0.8, 108, 116, EMPTY) end
  self:indoors(function()
    for _, o in ipairs(self.husks) do
      if o.t > 0 and o.move ~= "hook" then for j = 3, 1, -1 do lg.setColor(1, 0.85, 0.6, 0.34 - 0.08 * j) self:drawHusk(o, j * 0.035) end end
      lg.setColor(1, 1, 1, o.t < -0.3 and o.move ~= "pincer" and 0.75 or 1)
      self:drawHusk(o, 0)
    end
    lg.setColor(1, 1, 1)
  end)
  local fast = self.ATTACK[self.state] and self.state ~= "hook" and self.goalX ~= self.x
  if fast then smear(math.floor(self:middle() + 0.5), math.floor(self.y + H / 2), self.dir * 24, 0, math.floor(self.t * 20), function() self:drawBody() end)
  else self:indoors(function() self:drawBody() end) end
  self:drawBits()
end

-- the hook, hers or a skin's
local function swing(fx, x, y, dir) fx:arc(x + dir * 14, y + H - 26, T.hookReach + 20, dir > 0 and -1.9 or math.pi + 1.9, dir > 0 and 0.6 or math.pi - 0.6, 26) end

function Molt:flourish(dt)
  local fx, a = self.fx, self.arena
  if self.state ~= self.lastState then
    if self.state == "hook" then swing(fx, self:middle(), self.y, self.dir) end
    if self.ATTACK[self.state] then -- out of her skin
      local x, y = self:middle(), self.y + H / 2
      fx:ring(x, y, 80, 1, 0, 0.35)
      for i = 1, 10 do fx:ember(x + fx:random(-34, 34), y + fx:random(-20, 20), 90) end
    end
    self.lastState = self.state
  end
  for _, o in ipairs(self.husks) do
    local x, y = o.x + W / 2, o.y + H / 2
    if o.t < 0 then
      if fx:random(0, 1) < dt * (o.t > -0.4 and 26 or 7) then fx:ember(x + fx:random(-30, 30), y + fx:random(-10, 20), 60) end
    else
      if o.t - dt < 0 then
        fx:burst(x, y, 9, 380, o.dir > 0 and math.pi or 0, 0.7)
        fx:puffs(x, a.floor, 5, 170, -o.dir)
        if o.move == "hook" then swing(fx, x, o.y, o.dir) end
      end
      if fx:random(0, 1) < dt * 30 then fx:burst(x - o.dir * 20, y + fx:random(-14, 14), 1, 60) end
      if o.t + dt > o.lasts then -- it falls to pieces
        fx:ring(x, y, 70, 1, 0, 0.35)
        fx:burst(x, y, 14, 420)
        if o.move == "leap" then fx:puffs(x, a.floor, 10, 220) end
      end
    end
  end
end

-- a warning where this one is going: x is its middle
local function mark(lighting, move, x, dir, floor, k)
  if move == "wings" then lighting:glowAt(x + dir * 46, floor - 70, 34, 1, 0.7, 0.3, 0.5 * k)
  elseif move == "hook" then lighting:glowAt(x + dir * 70, floor - 34, 44, 1, 0.55, 0.25, 0.5 * k)
  else lighting:glowAt(x + dir * 52, floor - 10, 36, 1, 0.55, 0.25, 0.5 * k) end
end

function Molt:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  local function landing(x, k)
    lg.setColor(1, 0.65, 0.3, 0.2 + 0.5 * k)
    lg.ellipse("line", x + ox, a.floor - 2 + oy, 78 - 36 * k, 7)
  end
  if st:sub(-4) == "Tell" and self.aim then
    local k = math.min(1, self.t / (T[self.move].tell * self:pace()))
    if self.move == "leap" then landing(math.max(self:middle() - T.leapMost, math.min(self:middle() + T.leapMost, self.aim)), k) else mark(lighting, self.move, self:middle() + ox, self.dir, a.floor + oy, k) end
    lighting:glowAt(self:middle() + self.dir * 32 + ox, self.y + 10 + oy, 18, 1, 0.5, 0.2, 0.75 * k)
  end
  for _, o in ipairs(self.husks) do -- the light it still has in it, and brighter just before it goes
    local k = o.move == "pincer" and o.t < 0 and math.min(1, self.t) or math.max(0, math.min(1, 1 + o.t / 0.5))
    lighting:glowAt(o.x + W / 2 + ox, o.y + H / 2 + oy, 40, 1, 0.62, 0.25, 0.2 + 0.5 * k)
    if o.t < 0 and k > 0 then if o.move == "leap" then landing(o.goalX + W / 2, k) else mark(lighting, o.move, o.x + W / 2 + ox, o.dir, a.floor + oy, k) end end
  end
  self:drawFreed(lighting, ox, oy, 0.8, 1, 0.8)
  self:drawLight(lighting, ox, oy)
end

function Molt:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  local pale = math.min(1, self.breaks / T.skins)
  list[#list + 1] = { x = self:middle(), y = self.y + 14, radius = 220, color = { (1.05 - 0.2 * pale) * k, (0.8 + 0.2 * pale) * k, (0.55 + 0.35 * pale) * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 90 + (i % 2) * 90, radius = 250, color = { 0.48, 0.38, 0.28 } } end
  for _, o in ipairs(self.husks) do list[#list + 1] = { x = o.x + W / 2, y = o.y + H / 2, radius = 130, color = { 0.8, 0.52, 0.26 } } end
end

function Molt:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  for _, o in ipairs(self.husks) do love.graphics.rectangle("line", o.x, o.y, W, H) end
  love.graphics.setColor(1, 1, 1)
end

return Molt

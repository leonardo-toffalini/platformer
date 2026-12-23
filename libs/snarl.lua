local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")

-- Snarl: three rats whose tails have grown into one knot. Each wants the food on another wall, so none of them has ever got to any. When they
-- pull together, they are a wheel, a flail and a rope. After each break another of them leads. The question is where the other two are.
-- Designed in concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua). self is the one that leads, the only one with
-- anything to hit; mates are the other two. An optional boss: with their light every tenth mob the frog finishes off gives a firefly back
-- (hoardEvery in libs/player.lua).
local Snarl = Boss:extend()
Snarl.gives, Snarl.learn = "hoard", "Every tenth thing you swallow does you good now"

local T = {
  wakeTime = 2.4, metTime = 0.6,
  health = 64, breakEvery = 8, halfway = 2, faster = 0.85,
  wheel = { tell = 0.8, open = 1.1, from = -200, to = 1000 },
  flail = { tell = 0.75, open = 1.05, from = -200, to = 1000 },
  heap = { tell = 0.85, open = 1.0, from = -200, to = 1000 },
  tug = { tell = 0.9, open = 1.05, from = -200, to = 1000 },
  bite = { tell = 0.6, open = 0.8, from = -200, to = 1000 },
  wheelSpeed = 500, wheelWide = 78,
  flailFar = 250, flailTime = 0.5, flailPeak = 130, flailRest = 0.22, flailBack = 560, -- thrown so far, and dragged home so fast
  heapApart = 172, heapHigh = 330, heapSpeed = 1050,
  tugSpeed = 540, tugStop = 62,
  biteTime = 0.14, biteReach = 80, biteHigh = 58,
}
Snarl.T = T
Snarl.CHAIN = { wheel = "flail", flail = "heap", heap = "tug", tug = "wheel" }
Snarl:states({ "wheel", "flail", "heap", "tug", "bite" }, "wheel heap bite", "heap")
local W, H, MW, MH = 68, 46, 56, 38
local cycle = Boss.cycle
-- the sheet (tools/spriteGen/snarl.js): a row of these for each of the three, by whose turn it is
local SLEEP, RUN, CROUCH, REAR, LEAP, BALL, BITE, PANT, LIMP, N = 1, 2, 6, 7, 8, 9, 10, 12, 14, 14
local TAIL = { { 0.62, 0.42, 0.38 }, { 0.5, 0.4, 0.42 }, { 0.7, 0.58, 0.5 } }
local load = Boss.sheet("snarl", 3 * N, N, 150, 110)

function Snarl:new(home, _, door, arena)
  self.sheet, self.quads = load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Snarl:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, -1)
  self.mates = {}
  for i = 1, 2 do self.mates[i] = { x = self:middle() + (i * 2 - 3) * 52, y = self.arena.floor, dir = i * 2 - 3, pose = SLEEP, turn = 0 } end
  self.knot = { x = self:middle(), y = self.arena.floor - 14 }
end

function Snarl:fast() return self.breaks >= T.halfway end
function Snarl:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Snarl:woken(player) return player.y > self.arena.floor - 170 end
local touching = Boss.touching

function Snarl:hurts(p)
  if self.state == "wheel" then return touching(p, self:middle() - T.wheelWide / 2, self.arena.floor - T.wheelWide, T.wheelWide, T.wheelWide) end
  return Boss.hurts(self, p) or self.state == "bite" and touching(p, self:strikeBox(T.biteReach, T.biteHigh))
end
-- the two others, while they are on their way
function Snarl:cageHits(x, y, w, h)
  local st = self.state
  if st ~= "flail" and st ~= "heap" and st ~= "tug" then return end
  for _, m in ipairs(self.mates) do
    if m.bites and touching({ x = x, y = y, w = w, h = h }, m.x - MW / 2, m.y - MH, MW, MH) then return { x = m.x, what = st } end
  end
end

function Snarl:turnOver(player)
  for _, m in ipairs(self.mates) do m.bites = false end
  self:shards(self:middle(), self.y + H / 2, 20, 360, { 0.45, 0.36, 0.34 })
  self:knock(player)
end
function Snarl:fits(move, player, chained)
  if move == "bite" then return self:roomBehind(player, 180) end
  return chained or Boss.fits(self, move, player)
end

-- a mate goes to (x, feet), running if that is on the floor
local function go(m, x, y, speed, dt)
  local dx, dy = x - m.x, y - m.y
  local d = math.sqrt(dx * dx + dy * dy)
  local step = math.min(d, math.min(speed, d * 9 + 20) * dt)
  if d > 0.5 then m.x, m.y = m.x + dx / d * step, m.y + dy / d * step end
  if math.abs(dx) > 6 then m.dir = dx > 0 and 1 or -1 end
  m.pose = d > 8 and "run" or "sit"
  return d < 8
end

-- where the other two stay when nothing is asked of them: behind, each pulling its own way
function Snarl:gather(dt, speed)
  for i, m in ipairs(self.mates) do
    m.bites, m.turn = false, 0
    local x = self:middle() - self.dir * (46 + 34 * (i - 1)) + math.sin(self.t * (2.3 + i) + i * 2) * 16
    go(m, math.max(self.arena.x0 + 24, math.min(self.arena.x1 - 24, x)), self.arena.floor, speed or 340, dt)
  end
end

function Snarl:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, mid = player.x + player.w / 2, (a.x0 + a.x1) / 2
  local m1, m2 = self.mates[1], self.mates[2]
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then
    if st == "wake" then self:gather(dt, 160)
    elseif st == "flip" then for i, m in ipairs(self.mates) do go(m, self:middle() + (i * 2 - 3) * 60, math.min(a.floor, self.y + self.h + 14), 700, dt) m.pose = "limp" end
    elseif st == "down" or st == "dying" or st == "dead" then for _, m in ipairs(self.mates) do m.y, m.pose = math.min(a.floor, m.y + 500 * dt), st == "down" and "pant" or "limp" end end
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, 170) * 170, a.floor, 300, dt)
    self:gather(dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if t < 0.03 then self.side = move == "wheel" and (px < mid and 1 or -1) or self:sideOf(px, move == "flail" and T.flailFar or 105) end
    if move == "wheel" then
      self:fly(self.side > 0 and a.x1 or a.x0, a.floor, 1100, dt)
      for i, m in ipairs(self.mates) do local r = t * 9 + i * 2.1 go(m, self:middle() + math.cos(r) * 22, a.floor - 26 - math.sin(r) * 22, 1300, dt) m.pose, m.turn = "ball", r end
    elseif move == "flail" then
      if first then self:fly(px + self.side * T.flailFar, a.floor, 900, dt) end
      for i, m in ipairs(self.mates) do local r = -self.side * t * 15 + i * 0.5 go(m, self:middle() + math.cos(r) * 74, a.floor - 86 - math.sin(r) * 40, 1200, dt) m.pose, m.turn = "ball", r end
    elseif move == "heap" then
      if t > 0.22 * pace then self:fly(first and px or self.aim, a.floor - T.heapHigh, 1500, dt) end
      for i, m in ipairs(self.mates) do if t > 0.22 * pace then go(m, self:within((first and px or self.aim) + (i * 2 - 3) * T.heapApart - W / 2) + W / 2, a.floor - T.heapHigh, 1500, dt) m.pose = "leap" else m.pose = "crouch" end end
    elseif move == "tug" then
      self:fly(mid, a.floor, 900, dt)
      go(m1, a.x0 + MW / 2, a.floor, 1100, dt) go(m2, a.x1 - MW / 2, a.floor, 1100, dt)
    else
      if first then self:fly(px + self.side * 96, a.floor, 800, dt) end
      self:gather(dt)
    end
    if self:tell(player, T[move].tell) then
      Sound.play(move == "bite" and "bite" or "whip", move == "wheel" and 0.6 or 0.8)
      if move == "wheel" then self.dir = -self.side end
      for i, m in ipairs(self.mates) do m.fromX, m.fromY, m.bites = m.x, m.y, move ~= "wheel" and move ~= "bite" and move ~= "tug" and (move ~= "flail" or i == 1) end
      self:go(move)
    end
  elseif st == "wheel" then
    local x = self.x + self.dir * T.wheelSpeed / pace * dt
    self.x = self:within(x)
    for i, m in ipairs(self.mates) do local r = self.dir * t * 11 + i * 2.1 m.x, m.y, m.pose, m.turn = self:middle() + math.cos(r) * 24, a.floor - 20 + math.sin(r) * 24, "ball", r end
    if self.x ~= x then
      Sound.play("thud", 1)
      self.quake = 0.12
      self:finish(player)
    end
  elseif st == "flail" then
    local out, rest = T.flailTime * pace, T.flailRest
    if t < out then
      local u = t / out
      m1.x, m1.y, m1.pose, m1.turn = m1.fromX + (self.aim - m1.fromX) * u, m1.fromY + (a.floor - m1.fromY) * u - 4 * T.flailPeak * u * (1 - u), "ball", t * 16
    else
      if t - dt < out then Sound.play("thud", 1.2) self.quake = 0.1 self:shards(m1.x, a.floor - 4, 8, 220, { 0.5, 0.4, 0.3 }) end
      m1.y, m1.turn, m1.pose = a.floor, 0, "limp"
      if t > out + rest then
        local toward = self:middle() > m1.x and 1 or -1
        m1.x = m1.x + toward * T.flailBack / pace * dt
        if (self:middle() - m1.x) * toward < 50 then m1.bites = false self:finish(player) end
      end
    end
    go(m2, self:middle() + self.side * 44, a.floor, 500, dt)
  elseif st == "heap" then
    local fall = T.heapSpeed / pace * dt
    self.y = math.min(a.floor - H, self.y + fall)
    for i, m in ipairs(self.mates) do m.x, m.y, m.pose = self:within(self.aim + (i * 2 - 3) * T.heapApart - W / 2) + W / 2, math.min(a.floor, m.y + fall), "leap" end
    if self.y >= a.floor - H then
      Sound.play("thud", 0.8)
      self.quake = 0.16
      for _, m in ipairs(self.mates) do m.y, m.bites = a.floor, false self:shards(m.x, a.floor - 4, 6, 220, { 0.5, 0.4, 0.3 }) end
      self:shards(self:middle(), a.floor - 4, 6, 220, { 0.5, 0.4, 0.3 })
      self:finish(player)
    end
  elseif st == "tug" then
    local there = true
    for i, m in ipairs(self.mates) do
      local toward = i == 1 and 1 or -1
      m.x = m.x + toward * T.tugSpeed / pace * math.min(1, 0.2 + t * 2) * dt -- their claws hold for a moment
      m.pose, m.turn, m.dir, m.bites = "limp", 0, toward, m.bites or t > 0.15 and math.abs(px - m.x) > 45 -- not whoever stands at the wall already
      if (self:middle() - m.x) * toward < T.tugStop then m.x, m.bites = self:middle() - toward * T.tugStop, false else there = false end
    end
    if there then Sound.play("thud", 1.3) self.quake = 0.1 self:finish(player) end
  elseif st == "bite" then
    if t > T.biteTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    for _, m in ipairs(self.mates) do m.bites, m.turn, m.y, m.pose = false, 0, math.min(a.floor, m.y + 700 * dt), "pant" end
    if t > self:openFor() then self:crowded(player, "bite") end
  end
  local cx, cy = (self:middle() + m1.x + m2.x) / 3, (self.y + H + m1.y + m2.y) / 3 - 16
  local k = math.min(1, 14 * dt)
  self.knot.x, self.knot.y = self.knot.x + (cx - self.knot.x) * k, self.knot.y + (cy - self.knot.y) * k
  self:done(solids, dt, player)
end

local POSES = { run = function(t) return RUN + cycle(t, 14, 4) end, sit = function(t) return PANT + cycle(t, 3, 2) end, crouch = function() return CROUCH end, leap = function() return LEAP end,
  ball = function() return BALL end, pant = function(t) return PANT + cycle(t, 6, 2) end, limp = function() return LIMP end }

function Snarl:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return SLEEP
  elseif st == "wake" then return t < 0.8 and PANT or REAR
  elseif st == "wheelTell" or st == "wheel" then return BALL
  elseif st == "flailTell" then return REAR
  elseif st == "flail" then return CROUCH
  elseif st == "heapTell" then return t < 0.22 and CROUCH or LEAP
  elseif st == "heap" then return LEAP
  elseif st == "tugTell" then return REAR
  elseif st == "tug" then return CROUCH
  elseif st == "biteTell" then return REAR
  elseif st == "bite" then return BITE + math.min(1, math.floor(t / 0.05))
  elseif st == "open" or st == "down" and t > 1.7 then return PANT + cycle(t, 6, 2)
  elseif st == "flip" or st == "down" or st == "dead" then return LIMP
  elseif st == "dying" then return t < 1.3 and PANT + cycle(t, 3, 2) or LIMP end
  return RUN + cycle(t, 14, 4)
end

-- a tail, from a rat's back to the knot: slack, or taut
local function tail(x0, y0, x1, y1, taut, color)
  local lg, n = love.graphics, 14
  local far = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
  local sag = taut and 2 or math.max(3, 34 - far * 0.2)
  local before
  for pass = 1, 2 do
    before = nil
    for i = 0, n do
      local u = i / n
      local x, y = math.floor(x0 + (x1 - x0) * u), math.floor(y0 + (y1 - y0) * u + sag * 4 * u * (1 - u) * 0.6)
      if before then
        if pass == 1 then lg.setColor(0.07, 0.04, 0.06) lg.setLineWidth(8 - 2 * u) else local k = i % 2 == 0 and 1 or 0.84 lg.setColor(color[1] * k, color[2] * k, color[3] * k) lg.setLineWidth(5 - 2 * u) end
        lg.line(before[1], before[2], x, y)
      end
      before = { x, y }
    end
  end
  lg.setLineWidth(1)
end

function Snarl:draw()
  local lg, a, st = love.graphics, self.arena, self.state
  self:drawDoors(Decor.roots)
  local who = self.breaks % 3
  local body = { { x = self:middle(), y = self.y + H, dir = self.dir, frame = self:pose(), turn = st == "wheel" and self.dir * self.t * 11 or st == "wheelTell" and self.t * 9 or st == "flip" and -self.dir * self.t * 7 or 0, who = who } }
  for i, m in ipairs(self.mates) do body[i + 1] = { x = m.x, y = m.y, dir = m.dir, frame = type(m.pose) == "string" and POSES[m.pose](self.t + i * 0.13) or m.pose, turn = m.turn or 0, who = (who + i) % 3 } end
  self:indoors(function()
    for i = 3, 1, -1 do
      local b = body[i]
      local back = b.frame == BALL and 0 or -30 * b.dir
      tail(b.x + back, b.y - (b.frame == BALL and 20 or 16), self.knot.x, self.knot.y, st == "tug" or st == "tugTell" or st == "flail", TAIL[b.who + 1])
    end
    for i = 3, 1, -1 do
      local b = body[i]
      lg.setColor(1, 1, 1)
      local spin = b.frame == BALL or st == "flip"
      lg.draw(self.sheet, self.quads[b.who * N + b.frame], math.floor(b.x + 0.5), math.floor(b.y + 0.5) - (spin and 22 or 0), b.turn, b.dir, 1, 75, spin and 62 or 84)
    end
    -- the knot itself
    local x, y = math.floor(self.knot.x), math.floor(self.knot.y)
    for i = 0, 5 do
      local r = i * 1.05 + self.t * 0.6
      lg.setColor(0.07, 0.04, 0.06) lg.ellipse("fill", x + math.cos(r) * 7, y + math.sin(r) * 5, 7, 6)
    end
    for i = 0, 5 do
      local r, c = i * 1.05 + self.t * 0.6, TAIL[i % 3 + 1]
      lg.setColor(c) lg.ellipse("fill", x + math.cos(r) * 7, y + math.sin(r) * 5, 5, 4)
      lg.setColor(c[1] * 1.3, c[2] * 1.3, c[3] * 1.3) lg.rectangle("fill", math.floor(x + math.cos(r) * 7) - 2, math.floor(y + math.sin(r) * 5) - 3, 3, 2)
    end
  end)
  lg.setColor(1, 1, 1)
  self:drawBits()
end

function Snarl:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  local k = self.move and math.min(1, self.t / (T[self.move].tell * self:pace())) or 0
  if st ~= "dead" then lighting:glowAt(self.knot.x + ox, self.knot.y + oy, 24, 1, 0.7, 0.4, 0.4) end
  if self.aim and st:sub(-4) == "Tell" then
    local move = self.move
    if move == "wheel" then Boss.band(a.x0 + ox, a.floor - T.wheelWide + oy, a.x1 - a.x0, T.wheelWide, 1, 0.62, 0.4, 0.03 + 0.1 * k)
    elseif move == "flail" then lg.setColor(1, 0.62, 0.4, 0.2 + 0.5 * k) lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, 50 - 18 * k, 6)
    elseif move == "heap" then for i = -1, 1 do lg.setColor(0.02, 0.01, 0.03, 0.3 + 0.4 * k) lg.setColor(1, 0.62, 0.4, 0.2 + 0.4 * k) lg.ellipse("fill", self:within(self.aim + i * T.heapApart - W / 2) + W / 2 + ox, a.floor - 2 + oy, 16 + 20 * k, 5) end
    elseif move == "tug" then Boss.band(a.x0 + ox, a.floor - 26 + oy, a.x1 - a.x0, 20, 1, 0.62, 0.4, 0.03 + 0.15 * k)
    else lighting:glowAt(self:middle() + self.dir * 56 + ox, a.floor - 26 + oy, 36, 1, 0.62, 0.4, 0.45 * k) end
  end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 1, 0.8, 0.5)
  self:drawLight(lighting, ox, oy)
end

function Snarl:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 10, radius = 210, color = { 0.8 * k, 0.68 * k, 0.56 * k } }
  for _, m in ipairs(self.mates) do list[#list + 1] = { x = m.x, y = m.y - 24, radius = 150, color = { 0.55 * k, 0.45 * k, 0.4 * k } } end
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 120 + (i % 2) * 130, radius = 250, color = { 0.4, 0.31, 0.25 } } end
end

function Snarl:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  for _, m in ipairs(self.mates) do if m.bites then love.graphics.rectangle("line", m.x - MW / 2, m.y - MH, MW, MH) end end
  if self.state == "bite" then love.graphics.rectangle("line", self:strikeBox(T.biteReach, T.biteHigh)) end
  love.graphics.setColor(1, 1, 1)
end

return Snarl

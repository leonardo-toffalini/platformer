local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Cleave: a mantis who ate the one she was tied to, and has set the table for one since. She cuts, and nothing happens: the cut hangs in the
-- air, a red thread, and opens a moment later. She is never where the harm is. The question is restraint: to stand still inside a cage of
-- cuts, and to leave her alone while she sits. Designed in concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua). An
-- optional boss, only after the guardians: with her light the frog's dash is back sooner (keenCooldown in libs/player.lua).
local Cleave = Boss:extend()
Cleave.gives, Cleave.learn = "keen", "Your dash comes back sooner now"

local T = {
  wakeTime = 2.8, metTime = 0.6,
  health = 66, breakEvery = 8, halfway = 2, faster = 0.82,
  draw = { tell = 0.6, open = 0.95, from = -200, to = 1000 },
  hem = { tell = 0.65, open = 0.95, from = -200, to = 1000 },
  cross = { tell = 0.6, open = 0.95, from = -200, to = 1000 },
  weave = { tell = 0.75, open = 0.95, from = -200, to = 1000 },
  table = { tell = 0.35, open = 1.2, from = -200, to = 1000 },
  reap = { tell = 0.6, open = 0.75, from = -200, to = 1000 },
  opens = 0.16, thick = 11,                         -- a cut hurts for so long once it opens, this far to each side
  drawSpeed = 2400, drawHigh = 17, drawThen = 0.5,  -- drawThen and so on: how long after it the cut opens
  hemWide = 66, hemHigh = 66, hemThen = 0.5,
  crossFar = 190, crossTime = 0.5, crossPeak = 165, crossThen = 0.42,
  weaveApart = 112, weaveThen = 0.62,
  tableTime = 1.3, answerThen = 0.34, answerFar = 150, answerHigh = 26,
  reapTime = 0.14, reapReach = 94, reapHigh = 108,
}
Cleave.T = T
Cleave.CHAIN = { draw = "hem", hem = "cross", cross = "draw", weave = "draw", reap = "hem" }
Cleave:states({ "draw", "hem", "cross", "weave", "table", "reap" }, "cross reap", "weave")
Cleave.SOFT.answer = true
local W, H = 50, 92
local K -- the keys of the sheet (tools/spriteGen/cleave.js)
local through, around = Boss.through, Boss.around
Cleave.LIGHT, Cleave.DUST = { 1, 0.5, 0.4 }, { 0.56, 0.42, 0.38 }
local function load()
  if K then return end
  Cleave.figure = Figure.load("cleave")
  K = Cleave.figure.keys
end

function Cleave:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end
function Cleave:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, -1)
  self.cuts, self.trail, self.lastState = {}, nil, nil
end

function Cleave:fast() return self.breaks >= T.halfway end
function Cleave:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Cleave:woken(player) return player.x > self.arena.x0 + 60 end
local touching = Boss.touching
function Cleave:hurts(p) return Boss.hurts(self, p) or self.state == "reap" and touching(p, self:strikeBox(T.reapReach, T.reapHigh)) end

-- a cut from (x0, y0) to (x1, y1) that opens in so long
function Cleave:cut(x0, y0, x1, y1, wait) self.cuts[#self.cuts + 1] = { x0, y0, x1, y1, wait = wait * self:pace(), t = 0, all = wait * self:pace() } end
function Cleave:cageHits(x, y, w, h)
  for _, c in ipairs(self.cuts) do
    if c.t >= c.wait and c.t < c.wait + T.opens then
      local n = math.ceil(math.max(math.abs(c[3] - c[1]), math.abs(c[4] - c[2])) / 8)
      for i = 0, n do
        local cx, cy = c[1] + (c[3] - c[1]) * i / n, c[2] + (c[4] - c[2]) * i / n
        if cx > x - T.thick and cx < x + w + T.thick and cy > y - T.thick and cy < y + h + T.thick then return { x = c[1] == c[3] and cx or self:middle(), what = "cut" } end
      end
    end
  end
end

-- at her table: whoever touches her there is answered
function Cleave:hit(player)
  if self.state == "table" then
    self:face(player)
    local m, f = self:middle(), self.arena.floor
    for i = 0, 1 do self:cut(m - T.answerFar, f - 14 - i * T.answerHigh, m + T.answerFar, f - 14 - i * T.answerHigh, T.answerThen) end
    self:go("answer")
    return "blocked"
  end
  if self.state == "gap" or self.state:sub(-4) == "Tell" and self.t < 0.2 then return "blocked" end -- between moves her blades are up
  return Boss.hit(self, player)
end

function Cleave:turnOver(player)
  self.cuts = {}
  self:shards(self:middle(), self.y + H / 2, 22, 400, { 0.7, 0.6, 0.36 })
  self:knock(player)
end
function Cleave:stung() Boss.stung(self) self.cuts = {} end
function Cleave:fits(move, player, chained)
  local a, px = self.arena, player.x + player.w / 2
  if move == "reap" then return self.last[2] ~= "reap" and self:roomBehind(player, 200)
  elseif move == "hem" then return px > a.x0 + 40 and px < a.x1 - 40 end
  return chained or Boss.fits(self, move, player)
end

-- whoever can't leave her alone finds her at table
function Cleave:choose(player, moves)
  if self:gapTo(player) < 25 and self.last[1] ~= "table" and self.last[2] ~= "table" then return "table" end
  return Boss.choose(self, player, moves)
end

function Cleave:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, mid = player.x + player.w / 2, (a.x0 + a.x1) / 2
  if self.freed then self.freed = self.freed + dt end
  for i = #self.cuts, 1, -1 do
    local c = self.cuts[i]
    if c.t < c.wait and c.t + dt >= c.wait then Sound.play("whip", 1.4) self.quake = 0.05 self:opens(c) end
    c.t = c.t + dt
    if c.t > c.wait + 0.4 then table.remove(self.cuts, i) end
  end
  if self.trail then self.trail.t = self.trail.t + dt if self.trail.t > 0.25 then self.trail = nil end end
  local open = 0 -- what still hangs in the air
  for _, c in ipairs(self.cuts) do if c.t < c.wait + T.opens then open = open + 1 end end

  if self:shared(solids, dt, player) then
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, 200) * 200, a.floor, 300, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    local far = move == "cross" and T.crossFar or move == "reap" and 104 or move == "table" and 150 or 220
    if t < 0.03 then self.side = move == "draw" and (px < mid and 1 or -1) or self:sideOf(px, far) end
    if move == "draw" then self:fly(math.max(a.x0, math.min(a.x1, px + self.side * 260)), a.floor, 1000, dt)
    elseif move == "table" then self:fly(self:middle(), a.floor, 900, dt)
    elseif first then self:fly(px + self.side * far, a.floor, 1000, dt) end
    if self:tell(player, T[move].tell) then
      Sound.play("whip", move == "draw" and 1.3 or 1)
      local f, x = a.floor, self.aim
      self.fromX, self.goalX = self.x, self:within(x - W / 2)
      if move == "draw" then
        self.dir = -self.side
        self.goalX = self:within(px - self.side * 240 - W / 2)
      elseif move == "hem" then
        self:cut(x - T.hemWide, a.top, x - T.hemWide, f, T.hemThen) self:cut(x + T.hemWide, a.top, x + T.hemWide, f, T.hemThen)
        self:cut(x - T.hemWide, f - T.hemHigh, x + T.hemWide, f - T.hemHigh, T.hemThen)
      elseif move == "weave" then
        for i = -9, 9 do local cx = x + i * T.weaveApart if cx > a.x0 and cx < a.x1 then self:cut(cx, a.top, cx, f, T.weaveThen) end end
      end
      self:go(move)
    end
  elseif st == "draw" then
    local from = self.x
    self.x = self.x + math.max(-T.drawSpeed * dt, math.min(T.drawSpeed * dt, self.goalX - self.x))
    if math.abs(self.x - self.goalX) < 1 and not self.drawn then
      self.drawn = true
      self.trail = { x0 = self.fromX + W / 2, x1 = self:middle(), t = 0 }
      self:cut(a.x0, a.floor - T.drawHigh, a.x1, a.floor - T.drawHigh, T.drawThen)
    end
    if self.drawn and self.x == from and open == 0 then self.drawn = nil self:finish(player) end
  elseif st == "hem" or st == "weave" then
    if open == 0 then
      if st == "weave" and self:fast() and not self.again2 then -- and once more, between the first ones
        self.again2 = true
        for i = -9, 9 do local cx = self.aim + (i + 0.5) * T.weaveApart if cx > a.x0 and cx < a.x1 then self:cut(cx, a.top, cx, a.floor, T.weaveThen) end end
      else self.again2 = nil self:finish(player) end
    end
  elseif st == "cross" then
    local u = math.min(1, t / (T.crossTime * pace))
    if not self.landed then
      self.x, self.y = self.fromX + (self.goalX - self.fromX) * u, a.floor - H - 4 * T.crossPeak * u * (1 - u)
      if u >= 1 then
        self.landed, self.quake = true, 0.1
        Sound.play("thud", 1.3)
        local m, r = self:middle(), 230
        self:cut(m - r / 2, a.floor - r, m + 34, a.floor, T.crossThen) self:cut(m + r / 2, a.floor - r, m - 34, a.floor, T.crossThen)
      end
    elseif open == 0 then self.landed = nil self:finish(player) end
  elseif st == "table" then
    if t > T.tableTime then self:finish(player) end
  elseif st == "answer" then
    if open == 0 then self.mercy = false self:go("gap") end
  elseif st == "reap" then
    if t > T.reapTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then self:crowded(player, "reap") end
  end
  if st ~= "cross" then self.landed = nil end
  if st ~= "draw" then self.drawn = nil end
  if st ~= "weave" then self.again2 = nil end
  self:flourish(dt)
  self:done(solids, dt, player)
end
-- once she has landed on the cross she is only in the way
function Cleave:isHarmless() return Boss.isHarmless(self) or self.state == "cross" and self.landed or false end

local function beat(t, rate) return 0.5 - 0.5 * math.cos(t * rate) end -- out and in again, 0..1
function Cleave:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return K.sit + around(t, 0.6, 2)
  elseif st == "wake" then return t < 1.2 and not self.met and K.stand + around(t, 2, 2) or K.wide + beat(t, 9)
  elseif st == "drawTell" then return K.ready + through(t, 0.45, 2)
  elseif st == "draw" then return self.drawn and K.slash + math.min(1, self.trail and self.trail.t / 0.15 or 1) or K.dash
  elseif st == "hemTell" or st == "weaveTell" then return K.wide + beat(t, 12)
  elseif st == "hem" or st == "weave" then return K.slash + through(t, 0.22, 2)
  elseif st == "crossTell" then return K.ready + through(t, 0.5, 2) * 0.6
  elseif st == "cross" then return self.landed and K.slash + 1 or t < T.crossTime * self:pace() / 2 and K.leap or K.fall
  elseif st == "tableTell" or st == "table" then return K.sit + around(t, 1.5, 2)
  elseif st == "answer" then return K.slash + math.min(1, t / 0.14)
  elseif st == "reapTell" then return K.wide + through(t, 0.45, 2)
  elseif st == "reap" then return K.reap + math.min(1, t / 0.09)
  elseif st == "open" and self.move == "reap" and t < 0.12 then return K.reap + 1
  elseif st == "open" or st == "down" and t > 1.7 then return K.pant + around(t, 5, 4)
  elseif st == "flip" or st == "down" then return K.limp + around(t, 2, 2)
  elseif st == "dying" then return t < 1.4 and K.pant + around(t, 4, 4) or K.sit
  elseif st == "dead" then return K.sit end
  return K.stand + around(t, 5, 2)
end
function Cleave:eye() return self:middle() + self.dir * 26, self.y + H - ((self.state == "drawTell" or self.state == "crossTell") and 82 or 106) end

-- a cut opens: sparks all along it
function Cleave:opens(c)
  local fx, dx, dy = self.fx, c[3] - c[1], c[4] - c[2]
  local long, turn = math.sqrt(dx * dx + dy * dy), math.atan2(dy, dx)
  for i = 1, math.floor(long / 60) do
    local u = fx:random(0, 1)
    fx:burst(c[1] + dx * u, c[2] + dy * u, 1, 420, turn + (fx:random(0, 1) < 0.5 and 0 or math.pi), 0.3)
  end
  if c[4] > self.arena.floor - 4 then fx:puffs(c[3], self.arena.floor, 4, 170) fx:chips(c[3], self.arena.floor, 3, 240) end
end

function Cleave:flourish(dt)
  local fx, st, a, d = self.fx, self.state, self.arena, self.dir
  local x, feet = self:middle(), self.y + H
  if st ~= self.lastState then
    if st == "reap" then
      fx:arc(x + d * 12, a.floor - 52, T.reapReach + 20, d > 0 and -1.9 or math.pi + 1.9, d > 0 and 0.75 or math.pi - 0.75, 32)
      fx:arc(x + d * 6, a.floor - 60, T.reapReach - 6, d > 0 and -1.5 or math.pi + 1.5, d > 0 and 0.95 or math.pi - 0.95, 20)
    elseif st == "hem" or st == "weave" then fx:arc(x + d * 16, feet - 66, 84, d > 0 and -2 or math.pi + 2, d > 0 and 0.7 or math.pi - 0.7, 24)
    elseif st == "answer" then for s = 0, 1 do fx:arc(x, feet - 54, 96, s * math.pi - 1, s * math.pi + 1, 26) end fx:ring(x, feet - 50, 150, 1, 0, 0.4)
    elseif st == "table" then fx:ring(x, a.floor - 3, T.answerFar, 0.08, 0, 0.5) end
    self.lastState = st
  end
  if st == "draw" and not self.drawn and fx:random(0, 1) < dt * 55 then fx:burst(x - d * 40, feet - fx:random(20, 90), 1, 260, d > 0 and math.pi or 0, 0.3) end
  if st == "table" and fx:random(0, 1) < dt * 20 then fx:ember(x + fx:random(-60, 60), a.floor - fx:random(0, 30), 70) end
end

function Cleave:drawBody()
  local spins = self.state == "flip" and 40 or 0
  self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - spins, spins > 0 and -self.dir * self.t * 7 or 0,
    (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn)), 1, 160, 200 - spins, nil, spins)
end

function Cleave:draw()
  local lg, trail = love.graphics, self.trail
  self:drawDoors(Decor.roots)
  self:indoors(function()
    if trail then
      local dash = self.figure:frame({}, K.dash, 0)
      for i = 0, 7 do lg.setColor(1, 0.5, 0.45, (0.42 - i * 0.045) * (1 - trail.t / 0.25)) self.figure:draw(dash, math.floor(trail.x0 + (trail.x1 - trail.x0) * (1 - i / 8)), math.floor(self.y + H + 0.5), 0, self.dir, 1) end
    end
    lg.setColor(1, 1, 1)
    self:drawBody()
  end)
  self:drawBits()
end

function Cleave:drawGlow(lighting, ox, oy)
  local lg, st, a, t = love.graphics, self.state, self.arena, self.t
  local k = self.move and math.min(1, t / (T[self.move].tell * self:pace())) or 0
  local x = self:middle() + ox
  for _, c in ipairs(self.cuts) do
    local x0, y0, x1, y1 = c[1] + ox, c[2] + oy, c[3] + ox, c[4] + oy
    local drawn = math.min(1, c.t / 0.08) -- it runs along the line first
    local ex, ey = x0 + (x1 - x0) * drawn, y0 + (y1 - y0) * drawn
    if c.t < c.wait then
      local near = c.t / c.all
      lg.setLineWidth(5) lg.setColor(1, 0.16, 0.2, 0.1 + 0.25 * near) lg.line(x0, y0, ex, ey)
      lg.setLineWidth(2) lg.setColor(1, 0.35 + 0.4 * near, 0.35, 0.65 + 0.35 * near) lg.line(x0, y0, ex, ey)
    else
      local fade = math.max(0, 1 - (c.t - c.wait) / 0.4)
      local hot = c.t < c.wait + T.opens
      lg.setLineWidth(hot and T.thick * 2 or T.thick * 2 * fade) lg.setColor(1, 0.25, 0.25, 0.5 * fade) lg.line(x0, y0, x1, y1)
      local dx, dy = x1 - x0, y1 - y0
      local n = (hot and 7 or 5 * fade) / math.sqrt(dx * dx + dy * dy)
      local wx, wy = -dy * n, dx * n -- the core is a sliver: widest in the middle
      lg.setColor(1, 0.95, 0.9, fade)
      lg.polygon("fill", x0 + wx * 0.3, y0 + wy * 0.3, x0 + dx / 2 + wx, y0 + dy / 2 + wy, x1 + wx * 0.3, y1 + wy * 0.3, x1 - wx * 0.3, y1 - wy * 0.3, x0 + dx / 2 - wx, y0 + dy / 2 - wy, x0 - wx * 0.3, y0 - wy * 0.3)
    end
  end
  lg.setLineWidth(1)
  if st == "drawTell" then Boss.band(a.x0 + ox, a.floor - 30 + oy, a.x1 - a.x0, 26, 1, 0.3, 0.3, 0.02 + 0.12 * k)
  elseif st == "crossTell" and self.aim then lg.setColor(1, 0.35, 0.3, 0.2 + 0.5 * k) lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, 74 - 34 * k, 7)
  elseif st == "table" then -- don't
    lg.setColor(1, 0.25, 0.25, 0.35 + 0.15 * math.sin(t * 6)) lg.ellipse("line", x, a.floor - 3 + oy, T.answerFar, 9)
    lighting:glowAt(x, self.y + 30 + oy, 70, 1, 0.2, 0.2, 0.3)
  elseif st == "reapTell" then lighting:glowAt(x + self.dir * 66, a.floor - 50 + oy, 48, 1, 0.35, 0.3, 0.45 * k) end
  if st:sub(-4) == "Tell" and st ~= "tableTell" then lighting:glowAt(x + self.dir * 30, self.y + 14 + oy, 22 + 12 * k, 1, 0.6, 0.45, 0.5 * k) end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 1, 0.55, 0.45)
  self:drawLight(lighting, ox, oy)
end

function Cleave:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 30, radius = 230, color = { 0.82 * k, 0.7 * k, 0.6 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 100 + (i % 2) * 110, radius = 250, color = { 0.44, 0.27, 0.27 } } end
end

function Cleave:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "reap" then love.graphics.rectangle("line", self:strikeBox(T.reapReach, T.reapHigh)) end
  love.graphics.setColor(1, 1, 1)
end

return Cleave

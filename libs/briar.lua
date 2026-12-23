local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")
local smear = require("libs.smear")

-- Briar: a shrike with a black mask, who hangs up everything she catches so that it can't be lost. Whatever she throws takes root:
-- thorns stick in the air behind the frog until she calls them home, and the seeds in the floor flower when she knocks. She comes in
-- straight lines, and the fight is about not standing on one. It is designed in concept/bosses/cradlewood.md, on the rules all bosses
-- share (libs/boss.lua). An optional boss: with her light every fifth poke counts twice (sharpEvery in libs/player.lua).
local Briar = Boss:extend()
Briar.gives, Briar.learn = "sharp", "Every fifth poke bites deeper now"

local T = {
  wakeTime = 2.2, metTime = 0.6,
  health = 64, breakEvery = 8, halfway = 2, faster = 0.85, -- halfway: faster after this many breaks
  stoop = { tell = 0.65, open = 0.9, from = -200, to = 1000 },
  skim = { tell = 0.65, open = 0.95, from = -200, to = 1000 },
  cast = { tell = 0.65, open = 1.0, from = -200, to = 1000 },
  bloom = { tell = 0.8, open = 0.95, from = -200, to = 1000 },
  wing = { tell = 0.6, open = 0.75, from = -200, to = 190 },
  hoverHigh = 110, hoverFar = 215, hoverSpeed = 340,
  stoopFar = 280, stoopHigh = 250, stoopSpeed = 760,
  skimFar = 260, skimPast = 230, skimSpeed = 560,
  castHigh = 58, castOut = 720, castPast = 250, castWait = 0.42, castBack = 600, -- over a standing frog, and home along the floor
  bloomAgain = 0.95, bloomTime = 0.18, bloomHigh = 26,
  wingTime = 0.15, wingReach = 76, wingHigh = 84, wingFrom = 44,
}
Briar.T = T
Briar.CHAIN = { stoop = "skim", skim = "cast", bloom = "stoop", wing = "skim" }
local MOVES = { "stoop", "skim", "cast", "bloom", "wing" }
local W, H, BODY = 60, 44, 24
-- the sheets (tools/spriteGen/briar.js), and what she throws, grows and keeps (briar-thorns.js)
local KEPT = { { 0.2, 92, 0 }, { 0.31, 148, 2 }, { 0.44, 80, 1 }, { 0.56, 130, 0 }, { 0.68, 88, 2 }, { 0.8, 140, 1 }, { 0.92, 96, 0 } } -- her larder: { how far along, below the roof, which }
local thorns, K
Briar.LIGHT, Briar.DUST = { 1, 0.45, 0.28 }, { 0.5, 0.4, 0.36 }

local function load()
  if thorns then return end
  Briar.figure, thorns = Figure.load("briar"), Figure.load("briar-thorns")
  K = Briar.figure.keys
end
function Briar:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Briar:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, 1)
  self.base, self.thorns, self.tilt = self.arena.floor, nil, 0
end

function Briar:fast() return self.breaks >= T.halfway end
Briar.SOFT = { sleep = true, wake = true, gap = true, open = true, flip = true, down = true, dying = true, dead = true, cast = true, bloom = true }
Briar.ATTACK = { stoop = true, skim = true, wing = true }
Briar.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Briar.DOWN = { flip = true, down = true }
for _, m in ipairs(MOVES) do Briar.SOFT[m .. "Tell"] = true end
function Briar:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Briar:woken(player) return player.x < self.arena.x1 - 100 end
local touching = Boss.touching

function Briar:wingBox()
  local long = W / 2 + T.wingReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + H - T.wingHigh, long, T.wingHigh
end
function Briar:hurts(p) return Boss.hurts(self, p) or self.state == "wing" and touching(p, self:wingBox()) end

-- the floor in flower: how far out the thorns are, 0..1
function Briar:inBloom()
  if self.state ~= "bloom" then return 0 end
  local t = self.t % (T.bloomAgain * self:pace())
  return t < T.bloomTime and 1 or math.max(0, 1 - (t - T.bloomTime) * 7)
end

function Briar:cageHits(x, y, w, h)
  local box = { x = x, y = y, w = w, h = h }
  if self:inBloom() == 1 and y + h > self.arena.floor - T.bloomHigh then return { x = x + w / 2 } end
  local c = self.thorns
  for i = 1, c and c.mode ~= "wait" and 3 or 0 do
    local tx, ty = self:thornAt(i)
    if touching(box, tx - 18, ty - 6, 36, 12) then return { x = tx } end
  end
end

-- three thorns, one behind the other: on the way out over the frog's head, and low on the way back
function Briar:thornAt(i)
  local c = self.thorns
  local x = c.x - c.dir * (i - 2) * 34 * (c.mode == "back" and -1 or 1)
  return math.max(self.arena.x0 + 6, math.min(self.arena.x1 - 6, x)), c.y - (c.mode ~= "back" and (i - 1) * 13 or 0)
end

function Briar:turnOver(player)
  self.thorns = nil
  self:shards(self:middle(), self.y + H / 2, 22, 420, { 0.62, 0.6, 0.6 })
  self:knock(player)
end
function Briar:again() self:start("stoop") self.after = nil end
function Briar:soulAt() return self:middle(), self.arena.floor - 60 end
function Briar:release() self.opening, self.freed = true, 0 end

function Briar:begin(move) self.side = nil self:go(move .. "Tell") end

function Briar:fits(move, player, chained)
  local px, a = player.x + player.w / 2, self.arena
  if move == "wing" and (px >= self:middle() and px > a.x1 - 120 or px < self:middle() and px < a.x0 + 120) then return false end -- room to step back
  if move == "cast" and (px < a.x0 + 170 or px > a.x1 - 170) then return false end -- room for her, and for the thorns to turn
  return chained or Boss.fits(self, move, player)
end

function Briar:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a, wasX = self.state, self.t, self:pace(), self.arena, self.x
  local px = player.x + player.w / 2
  local settled = self.move and st == self.move .. "Tell" and t >= T[self.move].tell * pace * Boss.R.aimed
  if player.grounded and not settled and not self.ATTACK[st] then self.base = math.min(a.floor, player.y + player.h) end -- shelves too
  local base = self.base
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, T.hoverFar) * T.hoverFar, base - T.hoverHigh + math.sin(t * 7) * 6, T.hoverSpeed, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, MOVES)) end

  elseif st == "stoopTell" or st == "skimTell" then
    local high = st == "stoopTell"
    local far = high and T.stoopFar or T.skimFar
    if not settled then
      self.side = self.side or self:sideOf(px, far)
      self.spotX = px + self.side * far
    end
    self:fly(self.spotX, high and base - T.stoopHigh or base, 1000, dt)
    if self:tell(player, T[self.move].tell) then
      self.fromX, self.fromY = self.x, self.y
      self.goalX = self:within((high and self.aim or self.aim + self.dir * T.skimPast) - W / 2)
      self.goalY = base - H
      self.lasts = math.max(0.2, math.sqrt((self.goalX - self.x) ^ 2 + (self.goalY - self.y) ^ 2) / (high and T.stoopSpeed or T.skimSpeed)) * pace
      Sound.play("whip", high and 0.7 or 0.9)
      self:go(self.move)
    end
  elseif st == "stoop" or st == "skim" then
    local u = math.min(1, t / self.lasts)
    self.x, self.y = self.fromX + (self.goalX - self.fromX) * u, self.fromY + (self.goalY - self.fromY) * u
    if u >= 1 then
      if st == "stoop" then Sound.play("thud", 1.3) self.quake = 0.06 self:shards(self:middle(), self.y + H, 8, 240, { 0.5, 0.36, 0.26 }) end
      self:finish(player)
    end

  elseif st == "castTell" then
    if not settled then -- with her back to the nearer wall: the thorns turn far behind the frog
      self.side = self.side or (px < (a.x0 + a.x1) / 2 and -1 or 1)
      self.spotX = px + self.side * T.hoverFar
    end
    self:fly(self.spotX, base - T.castHigh + 14, 900, dt)
    if self:tell(player, T.cast.tell) then
      self.thorns = { x = self:middle() + self.dir * 30, y = base - T.castHigh, dir = self.dir, mode = "out", t = 0, to = self.aim + self.dir * T.castPast }
      Sound.play("whip", 1.4)
      self:go("cast")
    end
  elseif st == "cast" then
    local c = self.thorns
    c.t = c.t + dt
    if c.mode == "out" then
      c.x = c.x + c.dir * T.castOut / pace * dt
      if (c.x - c.to) * c.dir >= 0 or c.x < a.x0 + 40 or c.x > a.x1 - 40 then c.mode, c.t = "wait", 0 end
    elseif c.mode == "wait" then
      if c.t > T.castWait * pace then c.mode, c.y = "back", base - 13 Sound.play("whip", 1.8) end
    else
      c.x = c.x - c.dir * T.castBack / pace * dt
      if (self:middle() - c.x) * c.dir >= 0 then self.thorns = nil self:finish(player) end
    end

  elseif st == "bloomTell" then
    if not settled then self.side = self.side or self:sideOf(px, T.hoverFar) self.spotX = px + self.side * T.hoverFar end
    self:fly(self.spotX, a.floor, 800, dt)
    if self:tell(player, T.bloom.tell) then self.quake = 0.12 Sound.play("crack", 1.1) self:go("bloom") end
  elseif st == "bloom" then
    local again = T.bloomAgain * pace
    if t >= again and t - dt < again then self.quake = 0.12 Sound.play("crack", 1.25) end
    if t > again + T.bloomTime + 0.1 then self:finish(player) end

  elseif st == "wingTell" then
    if not settled then self:face(player) self:fly(px - self.dir * (W / 2 + 13 + T.wingFrom), base, 620, dt) end
    if self:tell(player, T.wing.tell) then Sound.play("whip", 0.9) self:go("wing") end
  elseif st == "wing" then
    if t > T.wingTime then self:finish(player) end

  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then self:go("gap") end
  end
  if st == "gap" or st == "wing" then self.vy = 0 end
  local lean = st == "stoop" and self.dir * 0.75 or st == "gap" and math.max(-0.3, math.min(0.3, (self.x - wasX) / dt * 0.001)) or 0
  self.tilt = self.tilt + (lean - self.tilt) * (1 - math.exp(-16 * dt))
  self:flourish(dt)
  self:done(solids, dt, player)
end

function Briar:pose()
  local st, t, pace, through, around = self.state, self.t, self:pace(), Boss.through, Boss.around
  local flying = K.flap + around(t, st == "gap" and 14 or 17, 6)
  local high = self.y + H < self.arena.floor - 6
  local function tell(share) return t / (T[self.move].tell * pace) / share end
  if st == "sleep" then return K.perch + around(t, 0.8, 2)
  elseif st == "wake" then return t < 0.8 and not self.met and K.perch or K.spread + through(t - (self.met and 0 or 0.8), 0.5, 2)
  elseif st == "stoopTell" then return t < 0.26 and flying or K.poise + through(t - 0.26, 0.3, 3)
  elseif st == "stoop" then return K.stoop + around(t, 14, 2)
  elseif st == "skimTell" then return t < 0.26 and flying or K.skim + around(t, 14, 2)
  elseif st == "skim" then return K.skim + around(t, 14, 2)
  elseif st == "castTell" then return t < 0.2 and flying or K.wind + through(t - 0.2, 0.35, 2)
  elseif st == "cast" then
    if t < 0.24 then return K.throw + t / 0.12 end
    return self.thorns and self.thorns.mode == "back" and K.call + around(t, 8, 2) or flying
  elseif st == "bloomTell" then return high and flying or K.bow + math.min(1, tell(0.7))
  elseif st == "bloom" then -- her beak hits the floor as each of the two begins
    local u, again = t, T.bloomAgain * pace
    if u >= again then u = u - again
    elseif u > again - 0.3 then return K.knock + 1 + math.min(1, (u - again + 0.3) / 0.2) + math.max(0, (u - again + 0.06) / 0.06) end
    return K.knock + math.min(1, u / 0.3)
  elseif st == "wingTell" then return K.spread + through(t, T.wing.tell * pace * 0.7, 2)
  elseif st == "wing" then return K.buffet + math.min(1, t / T.wingTime)
  elseif st == "open" then return high and flying or K.pant + around(t, 5, 4)
  elseif st == "flip" then return K.limp
  elseif st == "down" then return t < 1.8 and K.limp + around(t, 1.4, 2) or K.pant + around(t, 8, 4)
  elseif st == "dying" then return t < 1.2 and K.pant + around(t, 4, 4) or K.limp + 1
  elseif st == "dead" then return K.limp + 1 end
  return flying
end
function Briar:eye() return self:middle() + self.dir * 28, self.y + 4 end
function Briar:heart() return self:middle(), self.y + H - BODY end

function Briar:drawBody()
  local face = (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn))
  local spin = self.state == "flip" and self.dir * -self.t * 7 or self.tilt
  self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY, spin, face, 1, 128, 124 - BODY, nil, BODY)
end

-- how high the thorns stand in the floor at x, 0..1. They come up outward from her, and all of them are out before they can hurt
function Briar:shoots(x)
  local st, t, again = self.state, self.t, T.bloomAgain * self:pace()
  local far = math.abs(x - self:middle()) / 900
  if st == "bloomTell" then return math.max(0, math.min(0.22, (t - 0.25 - far * 0.3) * 1.6)) end
  if st ~= "bloom" then return 0 end
  local u = t % again
  if u < T.bloomTime then return math.min(1, 0.45 + math.max(0, u - far * 0.03) * 12) end
  local down = 1 - (u - T.bloomTime) * 5
  return math.max(0, down, t < again and math.min(0.22, (u - 0.35) * 0.9) or 0)
end

-- what flies up as she moves
function Briar:flourish(dt)
  local fx, st, t, a = self.fx, self.state, self.t, self.arena
  local function now(at) return t >= at and t - dt < at end
  local c = self.thorns
  if c and c.mode ~= "wait" then
    for i = 1, 3 do local x, y = self:thornAt(i) if fx:random(0, 1) < dt * 26 then fx:burst(x, y, 1, 90) end end
  elseif c and c.t < dt * 1.5 then local x, y = self:thornAt(1) fx:ring(x, y + 12, 46, 1, 0, 0.3) end
  if st == "cast" and now(0) then fx:burst(self:middle() + self.dir * 40, self.y + 8, 10, 460, self.dir > 0 and 0 or math.pi, 0.35) end
  if st == "bloom" and (now(0) or now(T.bloomAgain * self:pace())) then
    fx:ring(self:middle() + self.dir * 30, a.floor - 2, 260, 0.1, 0, 0.5)
    for x = a.x0 + 20, a.x1, 46 do fx:burst(x, a.floor - 24, 2, 260, -math.pi / 2, 0.7) if fx:random(0, 1) < 0.5 then fx:ember(x, a.floor - 26, 70) end end
  end
  if st == "wing" and now(0) then
    local d = self.dir
    fx:arc(self:middle() + d * 12, self.y + H - 34, T.wingReach + 26, d > 0 and -1.7 or math.pi + 1.7, d > 0 and 0.7 or math.pi - 0.7, 34)
    fx:puffs(self:middle() + d * 50, self.y + H, 8, 320, d)
  end
end

function Briar:draw()
  local lg, a = love.graphics, self.arena
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1)
  for i, k in ipairs(KEPT) do thorns:draw(thorns.tags[3][4] + k[3], math.floor(a.x0 + (a.x1 - a.x0) * k[1]), a.top + k[2], math.sin(love.timer.getTime() * 0.8 + i) * 0.05, i % 2 == 0 and -1 or 1, 1, 28, 24) end
  if self:isSolidToPlayer() and self.y + H < a.floor - 4 then -- how high she is
    lg.setColor(0, 0, 0, 0.45)
    lg.ellipse("fill", self:middle(), a.floor - 1, 34, 4)
    lg.setColor(1, 1, 1)
  end
  local long = (self.state == "stoop" or self.state == "skim") and 26 or 0
  if long > 0 then
    local dx, dy = self.goalX - self.fromX, self.goalY - self.fromY
    local d = math.max(1, math.sqrt(dx * dx + dy * dy))
    smear(math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY, dx / d * long, dy / d * long, math.floor(self.t * 20), function() self:drawBody() end)
  else self:indoors(function() self:drawBody() end) end
  if self.state == "bloom" or self.state == "bloomTell" then
    local tag = thorns.tags[2]
    for i = 0, math.floor((a.x1 - a.x0) / 34) do
      local x = a.x0 + 14 + i * 34
      local n = self:shoots(x)
      if n > 0.02 then thorns:draw(tag[4] + math.floor(n * (tag[5] - 1) + 0.5), x, a.floor, math.sin(self.clock * 9 + i) * 0.05, i % 2 == 0 and -1 or 1, 1) end
    end
  end
  local c = self.thorns
  for i = 1, c and 3 or 0 do
    local x, y = self:thornAt(i)
    local way = c.mode == "back" and -c.dir or c.dir
    local spin = c.mode == "wait" and c.t * 22 + i or 0
    thorns:draw(1, math.floor(x), math.floor(y), spin * way, way, 1)
  end
  self:drawBits()
end

function Briar:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  local k = self.move and T[self.move] and math.min(1, self.t / (T[self.move].tell * self:pace())) or 0
  if st == "stoopTell" and self.aim then -- the line she will come down
    lg.setColor(1, 0.35, 0.2, 0.15 + 0.45 * k)
    lg.setLineWidth(2)
    lg.line(self:middle() + ox, self.y + H / 2 + oy, self.aim + ox, self.base - 6 + oy)
    lg.ellipse("line", self.aim + ox, self.base - 2 + oy, 60 - 26 * k, 7)
    lg.setLineWidth(1)
  elseif st == "bloomTell" or st == "bloom" and self:inBloom() == 0 and self.t < T.bloomAgain * self:pace() then
    for x = a.x0 + 30, a.x1, 68 do lighting:glowAt(x + ox, a.floor - 3 + oy, 30, 1, 0.3, 0.22, 0.2 + 0.35 * (st == "bloom" and 1 or k)) end
  elseif st == "skimTell" then lighting:glowAt(self:middle() + self.dir * 50 + ox, self.base - 10 + oy, 40, 1, 0.4, 0.22, 0.5 * k) end
  if st:sub(-4) == "Tell" then lighting:glowAt(self:middle() + self.dir * 28 + ox, self.y + 4 + oy, 18, 1, 0.45, 0.2, 0.8 * math.min(1, self.t * 3)) end
  for i = 1, self.thorns and 3 or 0 do
    local x, y = self:thornAt(i)
    lighting:glowAt(x + ox, y + oy, self.thorns.mode == "wait" and 30 or 22, 1, 0.4, 0.25, 0.6)
    if self.thorns.mode ~= "wait" then -- the way it came
      local way = self.thorns.mode == "back" and 1 or -1
      for j = 0, 5 do
        lg.setColor(1, 0.45, 0.28, 0.4 * (1 - j / 6))
        lg.setLineWidth(4 - j * 0.6)
        lg.line(x + way * self.thorns.dir * (14 + j * 13) + ox, y + oy, x + way * self.thorns.dir * (27 + j * 13) + ox, y + oy)
      end
      lg.setLineWidth(1)
    end
  end
  self:drawFreed(lighting, ox, oy, 1, 0.7, 0.6)
  self:drawLight(lighting, ox, oy)
end

function Briar:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 16, radius = 220, color = { 1.0 * k, 0.78 * k, 0.7 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 120 + (i % 2) * 130, radius = 260, color = { 0.5, 0.36, 0.38 } } end
  if self.thorns then list[#list + 1] = { x = self.thorns.x, y = self.thorns.y, radius = 110, color = { 0.8, 0.4, 0.32 } } end
end

function Briar:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "wing" then love.graphics.rectangle("line", self:wingBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Briar

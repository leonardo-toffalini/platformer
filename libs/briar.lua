local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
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
local cycle = Boss.cycle
-- the sheet (tools/spriteGen/briar.js), and what she throws, grows and keeps (briar-thorns.js)
local PERCH, FLAP, POISE, STOOP, SKIM, CAST, KNOCK, SPREAD, BUFFET, PANT, LIMP = 1, 3, 9, 11, 13, 15, 18, 21, 23, 25, 29
local THORN, SHOOT, HUNG = 1, 2, 5
local KEPT = { { 0.2, 92, 5 }, { 0.31, 148, 7 }, { 0.44, 80, 6 }, { 0.56, 130, 5 }, { 0.68, 88, 7 }, { 0.8, 140, 6 }, { 0.92, 96, 5 } } -- her larder: { how far along, below the roof, which }
local sheet, quads, thorns, thornQuads

local function load()
  if sheet then return end
  sheet, thorns = love.graphics.newImage("sprites/enemies/briar.png"), love.graphics.newImage("sprites/enemies/briar-thorns.png")
  quads, thornQuads = Boss.cut(sheet, 30, 8, 256, 200), Boss.cut(thorns, 7, 7, 56, 64)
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
  self:done(solids, dt, player)
end

function Briar:pose()
  local st, t = self.state, self.t
  local flying = FLAP + cycle(t, 14, 6)
  if st == "sleep" then return PERCH + (t % 3 < 0.2 and 1 or 0)
  elseif st == "wake" then return t < 0.8 and not self.met and PERCH or SPREAD + cycle(t, 8, 2)
  elseif st == "stoopTell" then return t < 0.3 and flying or POISE + cycle(t, 10, 2)
  elseif st == "stoop" then return STOOP + cycle(t, 14, 2)
  elseif st == "skimTell" then return t < 0.3 and flying or SKIM + cycle(t, 14, 2)
  elseif st == "skim" then return SKIM + cycle(t, 14, 2)
  elseif st == "castTell" then return t < 0.25 and flying or CAST
  elseif st == "cast" then return self.thorns and self.thorns.mode == "out" and CAST + 1 or self.thorns and self.thorns.mode == "back" and CAST + 2 or flying
  elseif st == "bloomTell" then return self.y + H < self.arena.floor - 6 and flying or KNOCK
  elseif st == "bloom" then return t % (T.bloomAgain * self:pace()) < 0.3 and KNOCK + 1 or t > 0.5 and t < T.bloomAgain * self:pace() and KNOCK or KNOCK + 2
  elseif st == "wingTell" then return SPREAD + cycle(t, 8, 2)
  elseif st == "wing" then return BUFFET + math.min(1, math.floor(t / 0.07))
  elseif st == "open" then return self.y + H < self.arena.floor - 6 and flying or PANT + cycle(t, 5, 4)
  elseif st == "flip" then return LIMP
  elseif st == "down" then return t < 1.8 and LIMP + (cycle(t, 3, 4) == 0 and 1 or 0) or PANT + cycle(t, 8, 4)
  elseif st == "dying" then return t < 1.2 and PANT + cycle(t, 4, 4) or LIMP + 1
  elseif st == "dead" then return LIMP + 1 end
  return flying
end

function Briar:drawBody()
  local face = (self.turn < 0 and -1 or 1) * math.max(0.3, math.abs(self.turn))
  local spin = self.state == "flip" and self.dir * -self.t * 7 or self.tilt
  love.graphics.draw(sheet, quads[self:pose()], math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY, spin, face, 1, 128, 124 - BODY)
end

-- how high the thorns in the floor stand now: 0, or 1 (tips) to 3 (in flower)
function Briar:shoots()
  if self.state == "bloomTell" then return self.t > 0.3 * self:pace() and 1 or 0 end
  if self.state ~= "bloom" then return 0 end
  local out = self:inBloom()
  return out > 0.6 and 3 or out > 0 and 2 or self.t < T.bloomAgain * self:pace() and 1 or 0
end

function Briar:draw()
  local lg, a = love.graphics, self.arena
  self:drawDoors(Decor.roots)
  lg.setColor(1, 1, 1)
  for i, k in ipairs(KEPT) do lg.draw(thorns, thornQuads[k[3]], math.floor(a.x0 + (a.x1 - a.x0) * k[1]), a.top + k[2], math.sin(love.timer.getTime() * 0.8 + i) * 0.05, i % 2 == 0 and -1 or 1, 1, 28, 24) end
  if self:isSolidToPlayer() and self.y + H < a.floor - 4 then -- how high she is
    lg.setColor(0, 0, 0, 0.45)
    lg.ellipse("fill", self:middle(), a.floor - 1, 34, 4)
    lg.setColor(1, 1, 1)
  end
  local long = (self.state == "stoop" or self.state == "skim") and 26 or 0
  if long > 0 then
    local dx, dy = self.goalX - self.fromX, self.goalY - self.fromY
    local d = math.max(1, math.sqrt(dx * dx + dy * dy))
    smear(math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY, dx / d * long, dy / d * long, cycle(self.t, 20, 99), function() self:drawBody() end)
  else self:indoors(function() self:drawBody() end) end
  local n = self:shoots()
  if n > 0 then for i = 0, math.floor((a.x1 - a.x0) / 34) do lg.draw(thorns, thornQuads[SHOOT + n - 1], a.x0 + 14 + i * 34, a.floor, 0, i % 2 == 0 and -1 or 1, 1, 28, 44) end end
  local c = self.thorns
  for i = 1, c and 3 or 0 do
    local x, y = self:thornAt(i)
    local way = c.mode == "back" and -c.dir or c.dir
    local spin = c.mode == "wait" and c.t * 22 + i or 0
    lg.draw(thorns, thornQuads[THORN], math.floor(x), math.floor(y), spin * way, way, 1, 28, 44)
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
  elseif st == "bloomTell" or st == "bloom" and self:shoots() == 1 then
    for x = a.x0 + 30, a.x1, 68 do lighting:glowAt(x + ox, a.floor - 3 + oy, 30, 1, 0.3, 0.22, 0.2 + 0.35 * (st == "bloom" and 1 or k)) end
  elseif st == "skimTell" then lighting:glowAt(self:middle() + self.dir * 50 + ox, self.base - 10 + oy, 40, 1, 0.4, 0.22, 0.5 * k) end
  if st:sub(-4) == "Tell" then lighting:glowAt(self:middle() + self.dir * 28 + ox, self.y + 4 + oy, 18, 1, 0.45, 0.2, 0.8 * math.min(1, self.t * 3)) end
  for i = 1, self.thorns and 3 or 0 do
    local x, y = self:thornAt(i)
    lighting:glowAt(x + ox, y + oy, self.thorns.mode == "wait" and 30 or 22, 1, 0.4, 0.25, 0.6)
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

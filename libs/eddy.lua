local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Eddy: an otter who drowned in his own pool and never noticed. Moss has grown over him, and he passes for an island. He plays with whatever
-- comes in, and won't have it leave. The water does what he does: it stands on its end, it goes up to the roof when he throws it, and the
-- floor is as good as a pool to him. The question is to go along with it: the rain leaves one dry place, and that walks. Designed in
-- concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua). An optional boss: with his light the frog swallows faster
-- (gulpCooldown in libs/player.lua).
local Eddy = Boss:extend()
Eddy.gives, Eddy.learn = "gulp", "You swallow faster now"

local T = {
  wakeTime = 2.6, metTime = 0.6,
  health = 56, breakEvery = 8, halfway = 2, faster = 0.85,
  slide = { tell = 0.7, open = 1.05, from = -200, to = 1000 },
  twirl = { tell = 0.75, open = 1.0, from = -200, to = 1000 },
  rain = { tell = 1.0, open = 1.0, from = -200, to = 1000 },
  spout = { tell = 0.95, open = 1.0, from = -200, to = 1000 },
  slap = { tell = 0.6, open = 0.8, from = -200, to = 1000 },
  slideSpeed = 580, twirlSpeed = 540, twirlHigh = 52,
  rainTime = 2.3, rainRest = 0.3, rainSpeed = 165, dry = 136,
  spoutTime = 0.35, spoutWide = 66,
  slapTime = 0.15, slapReach = 86, slapHigh = 66,
}
Eddy.T = T
Eddy.CHAIN = { slide = "twirl", twirl = "slide", spout = "slide", rain = "spout" }
Eddy:states({ "slide", "twirl", "rain", "spout", "slap" }, "slide twirl slap", "rain")
local W, H = 80, 44
local K -- the keys of the sheet (tools/spriteGen/eddy.js)
local through, around = Boss.through, Boss.around
Eddy.LIGHT, Eddy.DUST = { 0.6, 0.96, 0.96 }, { 0.5, 0.68, 0.7 } -- it is spray that he throws up
local function load()
  if K then return end
  Eddy.figure = Figure.load("eddy")
  K = Eddy.figure.keys
end

function Eddy:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end
function Eddy:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, 1)
  self.patch, self.under, self.pool, self.lastState = nil, 0, 1, nil -- under: how far he is in the floor, 0..1; pool: how much water stands on it
end

function Eddy:fast() return self.breaks >= T.halfway end
function Eddy:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" and self.under < 0.5 end
function Eddy:woken(player) return player.x + player.w / 2 < self:middle() + 175 and player.y > self.arena.floor - 200 end
local touching = Boss.touching
function Eddy:hurts(p) return Boss.hurts(self, p) or self.state == "slap" and touching(p, self:strikeBox(T.slapReach, T.slapHigh)) end

function Eddy:cageHits(x, y, w, h)
  local mid = x + w / 2
  if self.state == "rain" and self.t < T.rainTime then
    local off = mid - self.patch
    if math.abs(off) > (T.dry - w) / 2 then return { x = mid + (off > 0 and 9 or -9) } end -- it washes the frog back in
  elseif self.state == "spout" and self.t < T.spoutTime then
    if math.abs(mid - self.aim) < (T.spoutWide + w) / 2 then return { x = self.aim } end
  end
end

function Eddy:turnOver(player)
  self.under, self.patch = 0, nil
  self:shards(self:middle(), self.y + H / 2, 24, 380, { 0.42, 0.62, 0.6 })
  self:knock(player)
end
function Eddy:fits(move, player, chained)
  if move == "slap" then return self:roomBehind(player, 190) end
  return chained or Boss.fits(self, move, player)
end

function Eddy:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, mid = player.x + player.w / 2, (a.x0 + a.x1) / 2
  if self.freed then self.freed = self.freed + dt end
  local up = st == "rain" or st == "rainTell" and t > 0.4
  self.pool = math.max(up and 0.15 or 0, math.min(1, self.pool + (up and -2.5 or 0.8) * dt))
  if st ~= "spoutTell" then self.under = math.max(0, self.under - 6 * dt) end

  if self:shared(solids, dt, player) then
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, 185) * 185, a.floor - 34 * math.abs(math.sin(t * 8)), 440, dt) -- he can't just walk
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if t < 0.03 then self.side = (move == "slide" or move == "twirl") and (px < mid and 1 or -1) or self:sideOf(px, move == "slap" and 102 or 225) end
    if move == "slide" then self:fly(self.side > 0 and a.x1 or a.x0, a.floor, 1100, dt)
    elseif move == "twirl" then self:fly(self.side > 0 and a.x1 or a.x0, a.floor - T.twirlHigh, 1100, dt)
    elseif move == "rain" then self:fly(px + self.side * 225, a.floor, 700, dt)
    elseif move == "slap" then if first then self:fly(px + self.side * 102, a.floor, 900, dt) end
    else
      self.under = math.min(1, self.under + 4 * dt)
      if self.under > 0.9 then self:fly(first and px or self.aim, a.floor, 900, dt) end
    end
    if self:tell(player, T[move].tell) then
      Sound.play(move == "spout" and "splash" or "whip", move == "rain" and 0.6 or 0.8)
      if move == "slide" or move == "twirl" then self.dir = -self.side
      elseif move == "rain" then self.patch, self.walks = self.aim, self.aim < mid and 1 or -1
      elseif move == "spout" then self.under, self.quake = 0, 0.12 self.x = self:within(self.aim - W / 2) self.vy = -620 end
      self:go(move)
    end
  elseif st == "slide" or st == "twirl" then
    local x = self.x + self.dir * T[st .. "Speed"] / pace * dt
    self.x = self:within(x)
    if self.x ~= x then
      if st == "slide" then self:shards(self:middle() + self.dir * 40, a.floor - 6, 16, 300, { 0.45, 0.7, 0.72 }) Sound.play("splash", 1.2) end
      self.vy = 0
      self:finish(player)
    end
  elseif st == "rain" then
    self:face(player)
    if t > T.rainRest then self.patch = self.patch + self.walks * T.rainSpeed / pace * dt end
    if self.patch < a.x0 + T.dry / 2 then self.patch, self.walks = a.x0 + T.dry / 2, 1 elseif self.patch > a.x1 - T.dry / 2 then self.patch, self.walks = a.x1 - T.dry / 2, -1 end
    if t > T.rainTime then self.patch = nil self:finish(player) end
  elseif st == "spout" then
    self:fall(dt)
    if t > T.spoutTime and self.vy == 0 then self:shards(self:middle(), a.floor - 6, 12, 260, { 0.45, 0.7, 0.72 }) self:finish(player) end
  elseif st == "slap" then
    if t > T.slapTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then self:crowded(player, "slap") end
  end
  self:flourish(dt)
  self:done(solids, dt, player)
end

function Eddy:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return K.island + (t % 22 > 20 and 1 or 0)
  elseif st == "wake" then return t < 1.1 and not self.met and K.stand + around(t, 14, 2) or K.juggle + around(t, 7, 4)
  elseif st == "slideTell" or st == "twirlTell" then return K.crouch + through(t, 0.55, 2)
  elseif st == "slide" then return K.slide + around(t, 12, 2)
  elseif st == "twirl" then return K.twirl + around(t, 16, 4)
  elseif st == "rainTell" or st == "rain" then return K.juggle + around(t, 8, 4)
  elseif st == "spoutTell" then return K.dive
  elseif st == "spout" then return self.vy ~= 0 and self.vy < 200 and K.up or self.vy ~= 0 and K.hop + 3 or K.hop
  elseif st == "slapTell" then return K.slap
  elseif st == "slap" then return K.slap + math.min(1, t / 0.09)
  elseif st == "open" and self.move == "slap" and t < 0.12 then return K.slap + 1
  elseif st == "open" or st == "down" and t > 1.7 then return K.pant + around(t, 6, 4)
  elseif st == "flip" or st == "down" then return K.limp + around(t, 2, 2)
  elseif st == "dying" then return t < 1.4 and K.pant + around(t, 4, 4) or K.limp + 1
  elseif st == "dead" then return K.island + 1 end
  return K.hop + math.min(3.999, t * 8 / math.pi % 1 * 4) -- in step with the hops in update
end
function Eddy:isGone() return self.under > 0.5 end
function Eddy:eye()
  local st, feet = self.state, self.y + H
  if st == "rainTell" then return self:middle() + self.dir * 14, feet - 84 elseif st == "slapTell" then return self:middle() + self.dir * 8, feet - 80 end
  return self:middle() + self.dir * 48, feet - 18
end

function Eddy:splash(x, n, speed)
  local fx, f = self.fx, self.arena.floor
  fx:ring(x, f - 4, 24 + n * 5, 0.2, 0, 0.45)
  fx:burst(x, f - 6, n, speed, -math.pi / 2, 0.8)
  fx:puffs(x, f, math.ceil(n / 2), speed * 0.4)
end
function Eddy:flourish(dt)
  local fx, st, a, d, t = self.fx, self.state, self.arena, self.dir, self.t
  local x, feet = self:middle(), self.y + H
  if st ~= self.lastState then
    if st == "slap" then fx:arc(x + d * 6, a.floor - 36, T.slapReach + 10, d > 0 and -1.9 or math.pi + 1.9, d > 0 and 0.6 or math.pi - 0.6, 30) self:splash(x + d * 60, 8, 340)
    elseif st == "spout" then
      self:splash(self.aim, 18, 620)
      fx:ring(self.aim, a.floor - 60, 90, 1, 0, 0.4)
    elseif st == "wake" or st == "flip" or st == "dead" then self:splash(x, 12, 360)
    elseif st == "open" and self.move == "twirl" then self:splash(x, 6, 220) end
    self.lastState = st
  end
  local function often(rate) return fx:random(0, 1) < dt * rate end
  if st == "gap" and math.floor(t * 8 / math.pi) ~= math.floor((t - dt) * 8 / math.pi) then self:splash(x, 5, 220)
  elseif st == "slide" then -- a wave before him, and one behind
    if often(55) then fx:burst(x + d * 54, a.floor - 6, 2, 360, d > 0 and -0.9 or math.pi + 0.9, 0.5) end
    if often(30) then fx:ring(x - d * 30, a.floor - 4, 34, 0.2, 0, 0.4) end
  elseif st == "twirl" then
    local r = t * 25
    if often(60) then fx:burst(x + fx:random(-40, 40), self.y + H / 2 + math.sin(r) * 18, 1, 260, math.sin(r) > 0 and 1.4 or -1.4, 0.6) end
  elseif st == "spoutTell" then
    if self.under > 0.1 and self.under < 0.9 and often(40) then self:splash(x, 3, 240) end
    if self.under > 0.9 and often(10 + 30 * t) then fx:burst(x + fx:random(-24, 24), a.floor - 6, 1, 220, -math.pi / 2, 0.4) end
  elseif st == "spout" and t < T.spoutTime then
    for _ = 1, 2 do if often(60) then fx:burst(self.aim + fx:random(-0.5, 0.5) * T.spoutWide, a.floor - fx:random(0, 260), 1, 420, -math.pi / 2, 0.25) end end
  elseif st ~= "dead" and st ~= "sleep" and often(7) then fx:burst(x + fx:random(-40, 40), feet - fx:random(16, 40), 1, 30, math.pi / 2, 0.3) end -- he drips
end

-- the pool on the floor: a skin of black water, with rings where he is
function Eddy:drawPool()
  local lg, a, t = love.graphics, self.arena, love.timer.getTime()
  local deep = math.floor(3 + 9 * self.pool)
  lg.setColor(0.03, 0.07, 0.09, 0.62)
  lg.rectangle("fill", a.x0, a.floor - deep, a.x1 - a.x0, deep)
  for x = a.x0, a.x1 - 6, 6 do
    local up = math.sin(x * 0.045 + t * 1.7) + math.sin(x * 0.11 - t * 2.3)
    lg.setColor(0.5, 0.78, 0.76, 0.3 + 0.18 * up)
    lg.rectangle("fill", x, a.floor - deep + (up > 0.7 and -2 or 0), 6, 2)
  end
end

function Eddy:drawBody()
  if self.under >= 0.95 then return end
  local spins = self.state == "flip" and 22 or 0
  self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + self.under * 90 + 0.5) - spins, spins > 0 and -self.dir * self.t * 7 or 0,
    (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn)), 1, 120, 140 - spins, nil, spins)
end

function Eddy:draw()
  self:drawDoors(Decor.roots)
  love.graphics.setColor(1, 1, 1)
  self:indoors(function()
    self:drawBody()
    self:drawPool()
  end)
  self:drawBits()
end

function Eddy:drawGlow(lighting, ox, oy)
  local lg, st, a, t = love.graphics, self.state, self.arena, self.t
  local k = self.move and math.min(1, t / (T[self.move].tell * self:pace())) or 0
  local x = self:middle() + ox
  if st ~= "dead" and st ~= "sleep" then lighting:glowAt(x, self.y + 20 + oy, 40, 0.4, 0.9, 0.85, 0.14 * (1 - self.under)) end
  if st == "rainTell" and t > 0.4 then -- it goes up, all but where the frog stands
    for i = 0, 40 do
      local dx = a.x0 + (i * 137.3) % (a.x1 - a.x0)
      local u = (t - 0.4) * 1.9 + (i % 7) * 0.08
      if u < 1.1 then lg.setColor(0.6, 0.95, 0.95, 0.55) lg.rectangle("fill", dx + ox, a.floor - u * (a.floor - a.top) + oy, 2, 10) end
    end
    if self.aim then lg.setColor(0.7, 1, 0.95, 0.25 + 0.5 * k) lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, T.dry / 2, 7) end
  elseif st == "rain" then
    local fade = math.min(1, t * 5, (T.rainTime - t) * 5)
    local l, r, h = self.patch - T.dry / 2, self.patch + T.dry / 2, a.floor - a.top
    lg.setColor(0.3, 0.62, 0.68, 0.16 * fade)
    lg.rectangle("fill", a.x0 + ox, a.top + oy, math.max(0, l - a.x0), h)
    lg.rectangle("fill", r + ox, a.top + oy, math.max(0, a.x1 - r), h)
    for i = 0, 150 do
      local dx = a.x0 + (i * 61.7) % (a.x1 - a.x0)
      if dx < l or dx > r then
        local dy = (t * 760 + i * 97) % h
        lg.setColor(0.66, 0.95, 0.97, (0.35 + 0.3 * (i % 3) / 2) * fade)
        lg.rectangle("fill", dx + ox, a.top + dy + oy, 2, math.min(22, h - dy))
        if i % 3 == 0 then local s = (t * 5 + i * 0.37) % 1 lg.setColor(0.8, 1, 1, 0.5 * (1 - s) * fade) lg.ellipse("line", dx + ox, a.floor - 3 + oy, 3 + 9 * s, 1 + 2 * s) end
      end
    end
    lg.setColor(0.85, 1, 0.95, 0.7 * fade)
    lg.rectangle("fill", l + ox, a.top + oy, 2, h) lg.rectangle("fill", r - 2 + ox, a.top + oy, 2, h)
  elseif st == "slideTell" or st == "twirlTell" then
    local low = st == "slideTell"
    Boss.band(a.x0 + ox, (low and a.floor - 40 or a.floor - T.twirlHigh - H) + oy, a.x1 - a.x0, 40, 0.5, 0.95, 0.95, 0.03 + 0.15 * k)
  elseif st == "slide" or st == "twirl" then
    for i = 1, 6 do lighting:glowAt(x - self.dir * i * 20, self.y + 22 + math.sin(t * 30 + i) * (st == "twirl" and 14 or 3) + oy, 20 - i * 2, 0.5, 0.95, 0.95, 0.4 - i * 0.05) end
  elseif st == "spoutTell" and self.under > 0.5 then
    lighting:glowAt(x, a.floor - 6 + oy, 46, 0.5, 0.95, 0.95, 0.3 + 0.5 * k)
    lg.setColor(0.7, 1, 0.97, 0.35 + 0.5 * k) lg.ellipse("fill", x, a.floor - 2 + oy, T.spoutWide / 2, 3 + 9 * k)
    for i = 0, 2 do local s = (t * 1.8 + i / 3) % 1 lg.setColor(0.7, 1, 0.97, (1 - s) * (0.3 + 0.6 * k)) lg.ellipse("line", x, a.floor - 3 + oy, 10 + 44 * s, 2 + 7 * s) end
  elseif st == "spout" then
    local fade = math.max(0, 1 - t / (T.spoutTime + 0.1))
    Boss.band(self.aim - T.spoutWide / 2 + ox, a.top + oy, T.spoutWide, a.floor - a.top, 0.55, 0.92, 0.95, 0.5 * fade)
    for i = -3, 3 do -- strands of it, racing up
      local sx = self.aim + i / 3 * (T.spoutWide / 2 - 4)
      for y = a.floor - (t * 1500 + i * i * 37) % 90, a.top, -90 do
        lg.setColor(0.85, 1, 1, 0.75 * fade)
        lg.rectangle("fill", math.floor(sx + math.sin(y * 0.03 + t * 20 + i) * 3) + ox, math.max(a.top, y - 46) + oy, i % 2 == 0 and 4 or 2, math.min(46, y - a.top))
      end
    end
    lg.setColor(0.9, 1, 1, 0.8 * fade)
    for i = 0, 7 do lg.ellipse("fill", self.aim + (i - 3.5) * 11 + ox, a.floor - 5 + oy, 9 + 3 * math.sin(t * 30 + i * 2), 6 + 4 * math.sin(t * 24 + i)) end
  elseif st == "slapTell" then lighting:glowAt(x + self.dir * 66, a.floor - 30 + oy, 44, 0.5, 0.95, 0.95, 0.45 * k)
  elseif st == "slap" then for i = 1, 5 do lighting:glowAt(x + self.dir * i * 24, a.floor - 14 - i * 6 + oy, 22, 0.6, 1, 1, 0.5) end end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 0.6, 1, 0.95)
  self:drawLight(lighting, ox, oy)
end

function Eddy:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.4 or self.state == "sleep" and 0.45 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 10, radius = 220, color = { 0.62 * k, 0.76 * k, 0.72 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 120 + (i % 2) * 130, radius = 250, color = { 0.22, 0.36, 0.4 } } end
  if self.patch then list[#list + 1] = { x = self.patch, y = a.floor - 60, radius = 150, color = { 0.7, 0.8, 0.72 } } end
end

function Eddy:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "slap" then love.graphics.rectangle("line", self:strikeBox(T.slapReach, T.slapHigh)) end
  if self.patch then love.graphics.rectangle("line", self.patch - T.dry / 2, self.arena.top, T.dry, self.arena.floor - self.arena.top) end
  love.graphics.setColor(1, 1, 1)
end

return Eddy

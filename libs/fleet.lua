local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Fleet, the stoat: the optional boss of the wet meadow. She carries a stray light, because she was told once not to stop until it was
-- safe, and she has run with it for so long that she is wherever it is: she throws it, and a moment later she is there too. Whoever watches
-- the light knows where she will be, and whoever pokes it out of the air trips her. Designed in concept/bosses/later.md, on the rules all
-- bosses share (libs/boss.lua). From her second break on it is winter: she is white, faster, and runs round the whole room.
local Fleet = Boss:extend()
Fleet.gives, Fleet.learn = "swift", "A poke right after a dash counts twice"

local T = {
  wakeTime = 2.4, metTime = 0.7,
  health = 64, breakEvery = 13, halfway = 2, faster = 0.85,
  fling = { tell = 0.65, open = 0.75, from = -300, to = 1000 },
  walls = { tell = 0.62, open = 0.9, from = -300, to = 1000 },
  claws = { tell = 0.72, open = 0.8, from = -300, to = 130 },
  pounce = { tell = 0.65, open = 0.85, from = 40, to = 420 },
  ring = { tell = 0.75, open = 1.4, from = -300, to = 1000 },
  flurry = { tell = 0.8, open = 2, from = -300, to = 1000 },
  prowl = 230, near = 100, far = 190,   -- between moves she keeps this far from the frog
  drawBack = 280, slack = 150, dash = 760, past = 80,
  runSpeed = 700, climbSpeed = 620, kickSpeed = 860, kickHigh = 58, -- off the wall and across: how far over the floor
  perch = 215, diveTell = 0.62, diveSpeed = 900, least = 0.28, slide = 30,
  swipe = 0.12, between = 0.24, step = 50, clawReach = 35, clawHigh = 90, bite = 0.2, lunge = 165, room = 230,
  pounceTime = 0.55, pounceHigh = 170,
  ringSpeed = 800, ahead = 260, corner = 44, -- the light runs so far ahead of her
  hang = 200, waits = { 0.52, 0.46, 0.4 }, dartSpeed = 950, spring = 0.3, flurryEvery = 3,
  dodgeEvery = 2, dodgeReach = 75, dodgeTime = 0.3, dodgeFar = 150,
  thrown = 0.6,                         -- the light goes after this much of a tell: when its place is settled
  tripped = 1.7, wary = 8, bat = 14,    -- the light poked out of the air: how long she is open, and how long until it works again
}
Fleet.T = T
Fleet.CHAIN = { fling = "claws", walls = "pounce", pounce = "fling" }
Fleet:states({ "claws", "pounce", "walls", "ring", "flurry", "fling" }, "fling kick dive claws pounce ring dart", "ring")
for _, s in ipairs({ "way", "climb", "hop", "dodge", "trip", "winter", "kickTell", "diveTell", "waitTell" }) do Fleet.SOFT[s] = true end
Fleet.UNHURT.dodge, Fleet.UNHURT.winter = true, true
local LATER = { ring = true, flurry = true }
local LOW, TALL, BALL, WALL = { 126, 44 }, { 60, 100 }, { 60, 60 }, { 46, 104 } -- her body: the tail and the whiskers don't count
local K -- the keys of the sheet (tools/spriteGen/fleet.js)
local through, around, touching = Boss.through, Boss.around, Boss.touching
Fleet.LIGHT, Fleet.DUST = { 1, 0.74, 0.36 }, { 0.5, 0.42, 0.34 }
local COLD = { 0.62, 0.84, 1 }
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

function Fleet:new(home, _, door, arena)
  if not K then Fleet.figure = Figure.load("fleet") K = Fleet.figure.keys end
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, TALL[1], TALL[2]
  self:reset()
end
function Fleet:reset()
  self.w, self.h = TALL[1], TALL[2]
  self:fresh(self.home.x - self.w / 2, self.arena.floor - self.h, -1)
  self.dodged, self.wary, self.ran, self.white, self.tripped, self.blow, self.lastState = T.dodgeEvery, 0, 0, 0, nil, nil, nil
  self.px = self.home.x
end

function Fleet:fast() return self.breaks >= T.halfway end
function Fleet:woken(player) return player.x > self.arena.x0 + 60 end
function Fleet:isSolidToPlayer() return not self.UNHURT[self.state] or self.state == "dodge" or self.state == "winter" end
function Fleet:size(s) self:shape(s[1], s[2]) self.x = self:within(self.x) end
function Fleet:feet() return self.y + self.h end
function Fleet:setAt(cx, feet) self.x, self.y = self:within(cx - self.w / 2), feet - self.h end
-- along the floor or through the air: true if a wall stopped her
function Fleet:along(dx) local was = self.x self.x = self:within(self.x + dx) return self.x == was end
function Fleet:edge(x) return clamp(x, self.arena.x0 + LOW[1] / 2, self.arena.x1 - LOW[1] / 2) end

function Fleet:clawBox() -- a paw, and the teeth
  if self.blow == 3 then return self:strikeBox(10, LOW[2]) end
  return self:strikeBox(T.clawReach, T.clawHigh)
end
function Fleet:hurts(p) return touching(p, self.x, self.y, self.w, self.h) or self.state == "claws" and self.blow and touching(p, self:clawBox()) or false end
function Fleet:cageHits() end

function Fleet:turnOver(player)
  self:size(BALL)
  self.blow, self.tripped = nil, nil
  self:shards(self:middle(), self.y + 20, 18, 360, self.white > 0.5 and { 0.85, 0.92, 1 } or { 0.66, 0.3, 0.17 })
  self:knock(player)
end
function Fleet:again()
  if self.breaks == T.halfway and self.white == 0 then self.unseen.ring, self.unseen.flurry = 9, 8 self:size(TALL) self:go("winter") Sound.play("whip", 0.6)
  else self:size(LOW) self:go("gap") end
end
function Fleet:openFor() return self.tripped and T.tripped or Boss.openFor(self) end

---------------------------------------------------------------- choosing

-- a dash needs her to have room to back off, and the claws need the frog to, or there would be no answer to them
function Fleet:fits(move, player, chained)
  if LATER[move] and not self:fast() then return false end
  if not (chained and move == "claws" and self:gapTo(player) < 230 or Boss.fits(self, move, player)) then return false end
  local a, px, mid = self.arena, player.x + player.w / 2, self:middle()
  local side = px >= mid and 1 or -1
  if move == "fling" or move == "ring" then return self:gapTo(player) > 120 or self:edge(mid - side * 100) == mid - side * 100
  elseif move == "claws" then local back = px + side * T.room return back > a.x0 and back < a.x1
  elseif move == "flurry" then return (self.unseen.flurry or 0) >= T.flurryEvery end
  return true
end
function Fleet:choose(player, moves)
  if not self:fast() then for m in pairs(LATER) do self.unseen[m] = 0 end end
  return Boss.choose(self, player, moves)
end

function Fleet:begin(move)
  local a = self.arena
  self.tripped = nil
  if move == "walls" then -- the wall further from the frog
    self.kicks, self.side = self:fast() and 2 or 1, self.px < (a.x0 + a.x1) / 2 and 1 or -1
    self.dir = self.side
    self:size(LOW)
    self:go("way")
  elseif move == "flurry" then
    self.darts = 0
    self:hopTo((a.x0 + a.x1) / 2, "flurryTell")
  else self:size(move == "claws" and TALL or LOW) self:go(move .. "Tell") end
end

function Fleet:clingTo(high, tell)
  self:size(WALL)
  self:setAt(self.side > 0 and self.arena.x1 or self.arena.x0, self:feet())
  self.dir, self.high, self.arrive = -self.side, self.arena.floor - high, tell
  self:go("climb")
end
function Fleet:hopTo(x, after) -- harmless, to a place in the air
  self.from, self.to, self.arrive = { self:middle(), self:feet() }, x, after
  self:size(BALL)
  self:go("hop")
end
-- through the air to where the light is: out first and then down, so that there is room to go under her
function Fleet:aimAt(speed)
  self:size(LOW)
  self.from, self.aim = { self:middle(), self:feet() }, self:edge(self.aim)
  local dx, dy = self.aim - self.from[1], self.arena.floor - self.from[2]
  self.time = math.max(T.least, math.sqrt(dx * dx + dy * dy) / speed) * self:pace()
  if dx ~= 0 then self.dir = dx > 0 and 1 or -1 end
  self.down, self.on = 0, math.abs(dx) > 40 and self.dir or 0 -- from right above she doesn't slide
  Sound.play("whip", 1.1)
end
function Fleet:sail(dt) -- flying there, and on along the floor for a little. True once she has stopped
  local u, x, y = self.t / self.time, self:middle(), self:feet()
  if u < 1 then
    self:setAt(self.from[1] + (self.aim - self.from[1]) * u, self.from[2] + (self.arena.floor - self.from[2]) * u ^ 3)
    self.down = math.atan2(self:feet() - y, math.max(1, math.abs(self:middle() - x)))
    return false
  end
  if self.down then self.quake = 0.08 Sound.play("thud", 1.3) end
  self.down = nil
  self:setAt(self:middle() + self.on * T.slide / 0.1 * dt, self.arena.floor)
  return self.t > self.time + 0.1
end
-- where the frog is, until the light goes there
function Fleet:track(player, time)
  if self.t < time * self:pace() * T.thrown or not self.aim then self.aim = self:edge(player.x + player.w / 2) if self.state ~= "diveTell" then self:face(player) end end
  return self.t >= time * self:pace()
end
function Fleet:backOff(player, time, dt)
  if self.t < time * self:pace() * T.thrown and self:gapTo(player) < T.slack then self:along(-self.dir * T.drawBack * dt) end
end
function Fleet:spent(player)
  self.blow, self.down = nil, nil
  self:size(LOW)
  self:setAt(self:middle(), self.arena.floor)
  self:finish(player)
end

-- round the room, so far on from where she set out: the place against wood, and how far round she is turned there
function Fleet:wood(s)
  local a, d = self.arena, self.dir
  local far, near = d > 0 and a.x1 or a.x0, d > 0 and a.x0 or a.x1
  local first, high, wide = math.abs(far - self.ringFrom), a.floor - a.top, a.x1 - a.x0
  if s < first then return self.ringFrom + d * s, a.floor, 0 end
  s = s - first
  if s < high then return far, a.floor - s, 1 end
  s = s - high
  if s < wide then return far - d * s, a.top, 2 end
  s = s - wide
  if s < high then return near, a.top + s, 3 end
  return near + d * (s - high), a.floor, 4
end
function Fleet:round(s) -- the same, with round corners
  local x0, y0, q0 = self:wood(math.max(0, s - T.corner))
  local x1, y1, q1 = self:wood(s + T.corner)
  return (x0 + x1) / 2, (y0 + y1) / 2, (q0 + q1) / 2
end

---------------------------------------------------------------- the light

-- where it is while it is not at her throat; u: how far it has flown, 0..1, while it can still be poked out of the air
function Fleet:lampAt()
  local st, a, f = self.state, self.arena, self.arena.floor
  local function flies(time, x, y, arch)
    local u = (self.t / (time * self:pace()) - T.thrown) / (1 - T.thrown)
    if u <= 0 or not x then return end
    u = math.min(1, u)
    local hx, hy = self:heart()
    return hx + (x - hx) * u, hy + (y - hy) * u - (arch or 0) * 4 * u * (1 - u), u
  end
  if st == "flingTell" then return flies(T.fling.tell, self:goal(), f - 24)
  elseif st == "fling" then return self.goalX, f - 24
  elseif st == "kickTell" then return flies(T.walls.tell, self.side > 0 and a.x0 + 16 or a.x1 - 16, f - T.kickHigh - 24)
  elseif st == "kick" then return self.dir > 0 and a.x1 - 16 or a.x0 + 16, f - T.kickHigh - 24
  elseif st == "diveTell" then return flies(T.diveTell, self.aim, f - 22)
  elseif st == "flurryTell" then return flies(T.flurry.tell, self.aim, f - 22)
  elseif st == "waitTell" then return flies(T.waits[self.darts + 1] or 1, self.aim, f - 22)
  elseif st == "pounceTell" then return flies(T.pounce.tell, self.aim, f - 22, 130)
  elseif (st == "dive" or st == "dart") and self.down or st == "pounce" then return self.aim, f - 22
  elseif st == "ringTell" or st == "ring" then
    local lead = st == "ring" and T.ahead or T.ahead * clamp((self.t / (T.ring.tell * self:pace()) - T.thrown) / (1 - T.thrown), 0, 1)
    if lead == 0 or not self.ringFrom then return end
    local s = (self.gone or 0) + lead
    if self.stopAt and s > self.stopAt then s = self.stopAt end
    local x, y = self:round(s)
    return x + clamp((a.x0 + a.x1) / 2 - x, -20, 20), y + clamp((a.top + f) / 2 - y, -22, 22)
  elseif st == "trip" then
    local hx, hy = self:heart()
    local u = math.min(1, self.t / 0.35)
    return self.batX + (hx - self.batX) * u, self.batY + (hy - self.batY) * u - 60 * math.sin(math.pi * u)
  end
end
function Fleet:goal() return self.aim and self:edge(self.aim + self.dir * (LOW[1] / 2 + 13 + T.past)) end

function Fleet:batted(player)
  local x, y, u = self:lampAt()
  if not u or u >= 1 or self.wary > 0 then return end
  local tx, ty, tw, th = player:getTongueHitbox()
  if not tx or not touching({ x = tx, y = ty, w = tw, h = th }, x - T.bat, y - T.bat, 2 * T.bat, 2 * T.bat) then return end
  self.batX, self.batY, self.wary, self.after, self.tripped = x, y, T.wary, nil, true
  Sound.play("crack", 1.6)
  player:tongueHit(x, y, true)
  self.fx:ring(x, y, 120) self.fx:burst(x, y, 20, 560)
  self:size(BALL)
  self.vx, self.vy = (x > self:middle() and 1 or -1) * 120, -260
  self:go("trip")
  return true
end

---------------------------------------------------------------- the fight

function Fleet:update(solids, dt, player)
  self:before(dt, player)
  local st, t, a, pace = self.state, self.t, self.arena, self:pace()
  local px, f, was = player.x + player.w / 2, a.floor, self:middle()
  self.px, self.dodged, self.wary = px, self.dodged + dt, math.max(0, self.wary - dt)
  if self.freed then self.freed = self.freed + dt end

  if self:batted(player) then -- and that was that
  elseif self:shared(solids, dt, player) then
    if self.state == "gap" then self:size(LOW) end
  elseif st == "winter" then
    self.white = math.min(1, t / 1.1)
    if t > 1.7 then self:size(LOW) self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    local gap = self:gapTo(player)
    self:along((gap > T.far and 1 or gap < T.near and -1 or 0) * self.dir * T.prowl * dt)
    local back = self.x - self.dir * T.dodgeFar
    if player.attacking and gap < T.dodgeReach and (px - self:middle()) * player.facing < 0 and self.dodged > T.dodgeEvery and self:within(back) == back then
      self.dodged = 0
      Sound.play("tap", 1.4)
      self:go("dodge")
    elseif t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end
  elseif st == "dodge" then -- back out of reach, and the answer comes at once
    local u = math.min(1, t / T.dodgeTime)
    self:along(-self.dir * T.dodgeFar / T.dodgeTime * dt)
    self.y = f - self.h - 240 * u * (1 - u)
    if u == 1 then self:start(self:choose(player, self.MOVES)) end

  elseif st == "flingTell" then
    self:backOff(player, T.fling.tell, dt)
    if self:tell(player, T.fling.tell) then self.goalX = self:goal() Sound.play("whip") self:go("fling") end
  elseif st == "fling" then
    local stopped = self:along(self.dir * T.dash / pace * dt)
    if stopped or (self:middle() - self.goalX) * self.dir > 0 then self:spent(player) end

  elseif st == "way" then
    if self:along(self.side * T.runSpeed / pace * dt) then self:clingTo(T.kickHigh, "kickTell") end
  elseif st == "climb" then
    self:setAt(self:middle(), math.max(self.high, self:feet() - T.climbSpeed / pace * dt))
    if self:feet() <= self.high + 0.01 then self.aim = nil self:go(self.arrive) end
  elseif st == "kickTell" then
    if t >= T.walls.tell * pace then self:size(LOW) self.kicks = self.kicks - 1 Sound.play("whip", 0.8) self:go("kick") end
  elseif st == "kick" then
    if self:along(self.dir * T.kickSpeed / pace * dt) then
      self.side = self.dir
      if self.kicks > 0 then self:clingTo(T.kickHigh, "kickTell") else self:clingTo(T.perch, "diveTell") end
    end
  elseif st == "diveTell" then if self:track(player, T.diveTell) then self:aimAt(T.diveSpeed) self:go("dive") end
  elseif st == "dive" then if self:sail(dt) then self:spent(player) end

  elseif st == "clawsTell" then
    if self:gapTo(player) > 40 and t < T.claws.tell * pace * T.thrown then self:along(self.dir * T.prowl * dt) end
    if self:tell(player, T.claws.tell) then self:go("claws") end
  elseif st == "claws" then -- a paw, the other paw, the teeth
    local beat = (T.swipe + T.between) * pace
    local n = math.min(3, math.floor(t / beat) + 1)
    local since, long = t - (n - 1) * beat, (n == 3 and T.bite or T.swipe) * pace
    if since < long then
      if self.blow ~= n then self.blow = n Sound.play("whip", 1.1 + n * 0.15) if n == 3 then self:size(LOW) end self:cuts(n) end
      self:along(self.dir * (n == 3 and T.lunge or T.step) / long * dt)
    else
      self.blow = nil
      if n == 3 then self:spent(player) end
    end

  elseif st == "pounceTell" then
    if self:track(player, T.pounce.tell) then self.from = self:middle() Sound.play("whip", 0.9) self:go("pounce") end
  elseif st == "pounce" then
    local u = math.min(1, t / (T.pounceTime * pace))
    self:setAt(self.from + (self.aim - self.from) * u, f - 4 * T.pounceHigh * u * (1 - u))
    self.down = math.atan2(-4 * T.pounceHigh * (1 - 2 * u), math.max(60, math.abs(self.aim - self.from)))
    if u == 1 then self.quake = 0.08 Sound.play("thud", 1.3) self:spent(player) end

  elseif st == "ringTell" then
    self:backOff(player, T.ring.tell, dt)
    self.ringFrom, self.gone, self.stopAt = self:middle(), 0, nil
    if self:tell(player, T.ring.tell) then Sound.play("whip", 0.7) self:go("ring") end
  elseif st == "ring" then
    self.gone = self.gone + T.ringSpeed * dt
    local first = math.abs((self.dir > 0 and a.x1 or a.x0) - self.ringFrom) + 2 * (f - a.top) + a.x1 - a.x0 -- back on the floor from here on
    if not self.stopAt and self.gone > first - 200 then self.stopAt = first + clamp((px - (self.dir > 0 and a.x0 or a.x1)) * self.dir + 160, 200, a.x1 - a.x0 - LOW[1] / 2) end
    local x, y, q = self:round(self.gone)
    if q < 0.2 or q > 3.8 then self.w, self.h = LOW[1], LOW[2] self:setAt(x, y)
    else
      self.w, self.h = BALL[1], BALL[2]
      self.x, self.y = clamp(x - 30, a.x0, a.x1 - 60), clamp(y - 30, a.top, f - 60)
    end
    if self.stopAt and self.gone >= self.stopAt then self:spent(player) end

  elseif st == "hop" then
    local u = math.min(1, t / (T.spring * pace))
    self:setAt(self.from[1] + (self.to - self.from[1]) * u, self.from[2] + (f - T.hang - self.from[2]) * math.sin(u * math.pi / 2))
    if u == 1 then self.aim = nil self:go(self.arrive) end
  elseif st == "flurryTell" or st == "waitTell" then
    if self:track(player, st == "flurryTell" and T.flurry.tell or T.waits[self.darts + 1]) then self.darts = self.darts + 1 self:aimAt(T.dartSpeed) self:go("dart") end
  elseif st == "dart" then
    if self:sail(dt) then if self.darts < #T.waits then self:hopTo(self:middle(), "waitTell") else self:spent(player) end end

  elseif st == "trip" then
    self:along(self.vx * dt)
    if self:fall(dt) and t > 0.2 then self.quake = 0.08 Sound.play("thud", 1.4) self:size(LOW) self:go("open") end
  elseif st == "open" then
    if t > self:openFor() then self.tripped = nil self:go("gap") end
  end
  if self.state ~= "dive" and self.state ~= "dart" and self.state ~= "pounce" then self.down = nil end
  if self.state == "down" and st == "flip" then self:size(LOW) self:face(player) end
  self.moved = (self:middle() - was) * self.dir
  self.ran = self.ran + clamp(self.moved, -20, 20)
  self:flourish(dt)
  self:done(solids, dt, player)
end

---------------------------------------------------------------- how she looks

function Fleet:pose()
  local st, t, pace = self.state, self.t, self:pace()
  local function twice(time) return t < time * pace * T.thrown and K.coil + through(t, time * pace * 0.45, 2) or K.throw + through(t - time * pace * T.thrown, 0.12, 2) end
  if st == "sleep" then return K.sleep + around(t, 0.7, 2)
  elseif st == "wake" then return t < 0.5 and not self.met and K.sleep or K.bow + 2 * math.sin(math.pi * clamp((t - 0.7) / 1.4, 0, 1))
  elseif st == "winter" then return K.rear + 0.5 - 0.5 * math.cos(t * 16)
  elseif st == "flingTell" then return twice(T.fling.tell)
  elseif st == "ringTell" then return twice(T.ring.tell)
  elseif st == "pounceTell" then return twice(T.pounce.tell)
  elseif st == "kick" then return K.flow + 0.5 + 0.4 * math.sin(self.clock * 14)
  elseif st == "fling" or st == "dive" or st == "dart" or st == "ring" then return self.down and K.flow + 0.5 + 0.4 * math.sin(self.clock * 14) or K.flow + around(t, 22, 8)
  elseif st == "pounce" then return K.flow + 0.5 + 0.4 * math.sin(self.clock * 14)
  elseif st == "way" then return K.run + (self.ran / 30) % 8
  elseif st == "climb" then return K.climb + around(t, 18, 4)
  elseif st == "kickTell" or st == "diveTell" then return K.cling + around(t, 4, 2)
  elseif st == "clawsTell" then return K.rear + through(t, 0.35, 2)
  elseif st == "claws" then
    local beat = (T.swipe + T.between) * pace
    local n = math.min(3, math.floor(t / beat) + 1)
    return (n == 1 and K.paw or n == 2 and K.other or K.teeth) + math.min(1, (t - (n - 1) * beat) / 0.07)
  elseif st == "hop" or st == "flurryTell" or st == "waitTell" or st == "flip" or st == "trip" then return K.ball + around(self.clock, st == "flurryTell" and 7 or 16, 4)
  elseif st == "dodge" then return K.skid
  elseif st == "open" then return t < 0.22 and K.skid + through(t, 0.22, 2) or K.pant + around(t, 7, 4)
  elseif st == "down" then return K.limp + around(t, 1.4, 2)
  elseif st == "dying" then return K.bow + through(math.max(0, t - 0.5), 1.4, 3)
  elseif st == "dead" then return K.sleep + around(t, 0.5, 2) end
  if math.abs(self.moved or 0) > 0.5 then return K.run + (self.ran / 30) % 8 end
  return K.calm + around(t, 0.9, 2)
end

function Fleet:heart()
  local lift = self.h == TALL[2] and 62 or self.h == LOW[2] and 30 or self.h / 2
  return self:middle() + (self.w == LOW[1] and self.dir * 52 or 0), self:feet() - lift
end
function Fleet:eye()
  local s = self.shown
  if not s or self.state == "ring" then return self:heart() end
  local m = self.figure.marks[s.i]
  return s.x + (s.sx < 0 and -1 or 1) * m[1], s.y + m[2] - 14
end
function Fleet:cuts(n)
  local m, f, d = self:middle(), self.arena.floor, self.dir
  if n == 3 then self.fx:burst(m + d * 90, f - 26, 10, 420, d > 0 and 0 or math.pi, 0.5) return end
  local lo, hi = d > 0 and 0.5 or math.pi - 0.5, d > 0 and -1.4 or math.pi + 1.4
  self.fx:arc(m, f - 46, 78, n == 1 and hi or lo, n == 1 and lo or hi, 30)
end

function Fleet:flourish(dt)
  local fx, st = self.fx, self.state
  fx.light = self.white > 0.5 and COLD or Fleet.LIGHT
  if st ~= self.lastState then
    if st == "kick" or st == "fling" or st == "dive" or st == "dart" then local x, y = self:heart() fx:burst(x, y, 12, 460, self.dir > 0 and math.pi or 0, 0.9)
    elseif st == "winter" then for i = 0, 3 do fx:ring(self:middle(), self:feet() - 50, 120 + 90 * i, 1, i * 0.12, 0.8) end end
    self.lastState = st
  end
  if st == "winter" and fx:random(0, 1) < dt * 50 then self:shards(self:middle(), self:feet() - 60, 1, 300, self.white < 0.5 and { 0.66, 0.3, 0.17 } or { 0.9, 0.95, 1 }) end
  if st == "ring" and fx:random(0, 1) < dt * 60 then fx:burst(self:middle(), self.y + self.h / 2, 1, 160) end
  local x, y = self:lampAt()
  if x and fx:random(0, 1) < dt * 45 then fx:ember(x, y, 40) end
  if not self.DOWN[st] and st ~= "sleep" and st ~= "dead" and fx:random(0, 1) < dt * 16 then fx:ember(self:middle() - self.dir * self.w * 0.8, self:feet() - self.h * 0.9, 50) end
end

function Fleet:drawBody()
  local st, d, s = self.state, self.turn < 0 and -1 or 1, math.max(0.55, math.abs(self.turn))
  local x, y, r = self:middle(), self:feet(), 0
  local row = self.white > 0 and (self.white >= 1 or math.floor(self.clock * 24) % 2 == 0) and 1 or 0
  if st == "climb" or st == "kickTell" or st == "diveTell" then d, s, x, y = self.side, 1, (self.side > 0 and self.arena.x1 or self.arena.x0) - self.side * 10, y + 4
  elseif st == "ring" then
    local q
    x, y, q = self:round(self.gone)
    d, s, r = self.dir, 1, -self.dir * q * math.pi / 2
  elseif self.down then
    d, s, r = self.dir, 1, self.down * self.dir
    x, y = x - 30 * math.sin(r), y - 30 + 30 * math.cos(r)
  elseif st == "flurryTell" or st == "waitTell" then y = y + 4 * math.sin(self.clock * 9) end
  self:put(self:pose(), math.floor(x + 0.5), math.floor(y + 0.5), r, d * s, 1, nil, nil, row)
end

-- the shaft of daylight, and in her winter the snow that comes down it: nothing here touches anybody
function Fleet:drawSnow(ox, oy)
  local lg, a = love.graphics, self.arena
  for i = 1, 70 do
    local u = (self.clock * (0.1 + 0.05 * (i % 5) / 5) + i * 0.617) % 1
    local wide = 30 + u * 290
    local x = 448 + ((i * 0.381) % 1 * 2 - 1) * wide + 10 * math.sin(self.clock + i)
    if x > a.x0 and x < a.x1 then
      lg.setColor(0.86, 0.93, 1, 0.75 * self.white * math.min(1, (1 - u) * 6))
      lg.rectangle("fill", math.floor(x + ox), math.floor(a.top - 40 + u * (a.floor - a.top + 40) + oy), i % 4 == 0 and 3 or 2, i % 4 == 0 and 3 or 2)
    end
  end
end

function Fleet:draw()
  self:drawDoors(Decor.roots)
  love.graphics.setColor(1, 1, 1)
  self:indoors(function() self:drawBody() end)
  local x, y = self:lampAt()
  if x and not self.outlined then
    love.graphics.setColor(1, 1, 1)
    self.figure:draw(self.figure:frame({}, K.lamp, 0), math.floor(x), math.floor(y - 18), 0, 1, 1, nil, nil, self.white > 0.5 and 1 or 0)
  end
  self:drawBits()
end

function Fleet:drawGlow(lighting, ox, oy)
  local lg, st, a, t = love.graphics, self.state, self.arena, self.t
  local f, c = a.floor, self.white > 0.5 and COLD or Fleet.LIGHT
  local r, g, b = c[1], c[2], c[3]
  lg.setColor(1, 0.95, 0.8, 0.07) -- daylight
  lg.polygon("fill", 418 + ox, a.top - 64 + oy, 478 + ox, a.top - 64 + oy, 560 + ox, f + oy, 336 + ox, f + oy)
  lg.polygon("fill", 430 + ox, a.top - 64 + oy, 466 + ox, a.top - 64 + oy, 510 + ox, f + oy, 386 + ox, f + oy)
  if self.white > 0 then self:drawSnow(ox, oy) end

  -- the light has been through all her tunnels: it runs from mouth to mouth as she wakes, and stays in all of them once she rests
  for i, m in ipairs(self.mouths or {}) do
    local on = st == "wake" and not self.met and clamp(1 - math.abs(t * 4.5 - i) * 0.8, 0, 1) or self.freed and clamp(self.freed * 1.5 - i * 0.4, 0, 0.6) or 0
    if on > 0 then lighting:glowAt(m[1] + ox, m[2] + oy, 40, r, g, b, on) end
  end

  local k = st:sub(-4) == "Tell" and self.move and math.min(1, t / (T[self.move].tell * self:pace())) or 0
  if st == "flingTell" and self.aim then
    local x0, x1 = self:middle(), self:goal()
    Boss.band(math.min(x0, x1) + ox, f - 40 + oy, math.abs(x1 - x0), 38, r, g, b, 0.04 + 0.13 * k)
  elseif st == "kickTell" then Boss.band(a.x0 + ox, f - T.kickHigh - LOW[2] + oy, a.x1 - a.x0, LOW[2], r, g, b, 0.05 + 0.13 * k)
  elseif st == "ringTell" then
    Boss.band(a.x0 + ox, f - 30 + oy, a.x1 - a.x0, 28, r, g, b, 0.12 * k) Boss.band(a.x0 + ox, a.top + oy, a.x1 - a.x0, 28, r, g, b, 0.12 * k)
    Boss.band(a.x0 + ox, a.top + oy, 28, f - a.top, r, g, b, 0.12 * k) Boss.band(a.x1 - 28 + ox, a.top + oy, 28, f - a.top, r, g, b, 0.12 * k)
  elseif self.aim and (st == "diveTell" or st == "flurryTell" or st == "waitTell" or st == "pounceTell" or self.down) then
    lg.setLineWidth(2) lg.setColor(r, g, b, 0.85) lg.ellipse("line", self.aim + ox, f + 1 + oy, 58, 7) lg.setLineWidth(1)
  end

  local x, y, u = self:lampAt()
  local hx, hy = self:heart()
  if x then
    for i = 1, 7 do -- it drags its own light after it
      local v = i / 8
      lighting:glowAt(hx + (x - hx) * v + ox, hy + (y - hy) * v + oy, 9 + 12 * v, r, g, b, 0.5 * v * v)
    end
    lighting:glowAt(x + ox, y + oy, 46, r, g, b, 1)
    lighting:glowAt(x + ox, y + oy, 14, 1, 1, 0.9, 1)
    if u and u < 1 and self.wary == 0 then -- it can be poked out of the air
      lg.setColor(1, 1, 0.9, 0.9) lg.setLineWidth(2) lg.circle("line", x + ox, y + oy, 20 + 8 * (1 - u)) lg.setLineWidth(1)
    end
  elseif st ~= "dead" and st ~= "sleep" then lighting:glowAt(hx + ox, hy + oy, 34, r, g, b, 0.6 + 0.1 * math.sin(self.clock * 5)) end
  if k > 0 then local ex, ey = self:eye() lighting:glowAt(ex + ox, ey + oy, 10 + 12 * k, r, g, b, 0.7 * k) end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 1, 0.84, 0.5)
  self:drawLight(lighting, ox, oy)
end

function Fleet:addLights(list)
  local a, w = self.arena, self.white
  list[#list + 1] = { x = self:middle(), y = self:feet() - 40, radius = 210, color = { 0.62 - 0.12 * w, 0.5 + 0.06 * w, 0.36 + 0.3 * w } }
  list[#list + 1] = { x = 448, y = a.floor - 90, radius = 330, color = { 0.5 - 0.1 * w, 0.48, 0.42 + 0.16 * w } }
  local x, y = self:lampAt()
  if x then list[#list + 1] = { x = x, y = y, radius = 150, color = { 0.7 - 0.36 * w, 0.55 - 0.1 * w, 0.32 + 0.2 * w } } end
end

function Fleet:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.blow then love.graphics.rectangle("line", self:clawBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Fleet

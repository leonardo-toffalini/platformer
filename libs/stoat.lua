local Boss = require("libs.boss")
local Sound = require("libs.sound")

-- The stoat, the Runner: an optional boss, parked. Her fight is finished and tested (tests/stoat_test.lua), but no level has her yet:
-- a pane gets her with boss = "stoat" in its layout and a line in BOSSES (main.lua). See concept/bosses/later.md.
-- A duel in an empty room: she is hardly ever still, uses the floor, both walls and the air between them, and hops back from a
-- poke thrown at her while she is free. From her second break on she is faster, joins her moves in twos, and has two more: the
-- wheel and the flurry. Beaten, she bows, leaves a light, and runs up the wall and out.
local Stoat = Boss:extend()
Stoat.gives, Stoat.learn = "wall", "Hold toward a wall to cling, and jump off it" -- from when she was a guardian: settle it when she gets her place

local T = {
  wakeTime = 2.0, metTime = 0.7,        -- the greeting, and how long she takes once she knows you
  health = 56, breakEvery = 10,
  faster = 0.85,                        -- from the second break on, tells and attacks take this much of their time
  -- each move: how long its tell and its opening are, and the distances between the two bodies it starts from
  dash = { tell = 0.6, open = 0.75, from = -300, to = 1000 },
  walls = { tell = 0.6, open = 0.9, from = -300, to = 1000 },
  claws = { tell = 0.72, open = 0.8, from = -300, to = 130 },
  pounce = { tell = 0.6, open = 0.85, from = 40, to = 420 },
  wheel = { tell = 0.65, open = 1.4, from = -300, to = 1000 },
  flurry = { tell = 0.8, open = 2.0, from = -300, to = 1000 },
  prowl = 230, near = 100, far = 190,   -- between moves she keeps this far from the frog
  drawBack = 280, slack = 150,          -- winding up a dash she backs off this fast, until this far from the frog
  dashSpeed = 760, past = 80,           -- and stops this far behind where the frog was
  runSpeed = 700, climbSpeed = 620,
  kickSpeed = 860, kickHigh = 58,       -- off the wall and across: how fast, and how far over the floor
  perch = 215, diveTell = 0.62, diveSpeed = 900, least = 0.28, slide = 30,
  swipe = 0.12, between = 0.24, step = 50, clawReach = 35, clawHigh = 90, bite = 0.2, lunge = 165, room = 230,
  pounceTime = 0.55, pounceHigh = 170,
  wheelSpeed = 700, wheelTurn = 0.45, wheelPast = 170,
  hang = 200, waits = { 0.52, 0.46, 0.4 }, dartSpeed = 950, spring = 0.3,
  flurryEvery = 3,                      -- at least this many other moves between two of them
  dodgeEvery = 2.5, dodgeReach = 75, dodgeTime = 0.3, dodgeFar = 150,
  gravity = 2300,
}
Stoat.T = T
Stoat.CHAIN = { dash = "claws", walls = "pounce", pounce = "dash" }
local FIRST, SECOND = { "claws", "pounce", "walls", "dash" }, { "claws", "pounce", "walls", "wheel", "flurry", "dash" }

Stoat.SOFT = { sleep = true, wake = true, way = true, climb = true, open = true, flip = true, back = true, dodge = true, spring = true, bow = true, leave = true, dead = true }
Stoat.ATTACK = { dash = true, kick = true, dive = true, claws = true, pounce = true, wheel = true, dart = true }
Stoat.UNHURT = { sleep = true, wake = true, dodge = true, bow = true, leave = true, dead = true }
Stoat.DOWN = { flip = true, back = true }

-- her body in each shape, smaller than she looks: the tail and the whiskers don't count
local LOW, TALL, BALL, WALL = { 126, 44 }, { 60, 100 }, { 60, 60 }, { 46, 104 }

local CELL_W, CELL_H, OX, OY = 400, 260, 210, 210
local sheets, quads
local function load()
  if sheets then return end
  sheets, quads = {}, {}
  for _, n in ipairs({ "run", "dash", "wall", "dodge", "slash", "flurry", "pounce", "wheel", "bow" }) do
    sheets[n] = love.graphics.newImage("sprites/enemies/stoat/" .. n .. ".png")
    quads[n] = {}
    for i = 0, 11 do quads[n][i + 1] = love.graphics.newQuad(i % 4 * CELL_W, math.floor(i / 4) * CELL_H, CELL_W, CELL_H, sheets[n]:getDimensions()) end
  end
end

function Stoat:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena = home, door, arena
  self:reset()
end

function Stoat:reset()
  self:resetRules()
  self.breaks, self.dodged, self.ran, self.lit = 0, T.dodgeEvery, 0, nil
  self.dir, self.vx, self.vy = -1, 0, 0
  self.cx, self.by = self.home.x, self.home.y
  self.shut, self.wall, self.opening = 0, nil, false
  self:shape(TALL)
  self:go("sleep")
end

function Stoat:fast() return self.breaks >= 2 end
function Stoat:isSolidToPlayer() return not (self.state == "dead" or self.state == "sleep" or self.state == "bow" or self.state == "leave") end

-- a chain leaves the frog no opening to get clear of her in, so her body doesn't hurt while she winds up the second move
function Stoat:isHarmless() return Boss.isHarmless(self) or self.chained and self.state:find("Tell") ~= nil end

function Stoat:place() self.x, self.y = self.cx - self.w / 2, self.by - self.h end
function Stoat:shape(s) self.w, self.h = s[1], s[2] self:place() end
function Stoat:within(x) return math.max(self.arena.x0 + self.w / 2, math.min(self.arena.x1 - self.w / 2, x)) end

-- what a paw hits, and the teeth: from the middle of her to in front of her nose
function Stoat:clawBox()
  local long, high = self.w / 2 + T.clawReach, self.blow == 3 and LOW[2] or T.clawHigh
  if self.blow == 3 then long = LOW[1] / 2 + 10 end
  return self.dir > 0 and self.cx or self.cx - long, self.by - high, long, high
end
function Stoat:hurts(p) return Boss.hurts(self, p) or self.state == "claws" and self.blow and Boss.touching(p, self:clawBox()) or false end

function Stoat:turnOver(player)
  self.breaks = self.breaks + 1
  if self.breaks == 2 then self.unseen.flurry = 9 end -- she opens the second phase with it
  self.vx, self.vy, self.quake = self:thrown(player) * 150, -380, 0.1
  Sound.play("crack", 1.2)
  self:shape(BALL)
  self:go("flip")
end

---------------------------------------------------------------- choosing

-- a dash needs her to have room to back off, and the claws need the frog to, or there would be no answer to them
function Stoat:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  local px = player.x + player.w / 2
  local side = px >= self.cx and 1 or -1
  if move == "dash" or move == "wheel" then
    local back = self.cx - side * 100
    return self:gapTo(player) > 120 or back > self.arena.x0 + LOW[1] / 2 and back < self.arena.x1 - LOW[1] / 2
  elseif move == "claws" then
    local back = px + side * T.room
    return back > self.arena.x0 and back < self.arena.x1
  elseif move == "flurry" then return (self.unseen.flurry or 0) >= T.flurryEvery end
  return true
end

function Stoat:begin(move)
  local a = self.arena
  if move == "walls" then -- the wall further from the frog
    self.kicks = self:fast() and 2 or 1
    self:toWall(self.px < (a.x0 + a.x1) / 2 and 1 or -1)
  elseif move == "flurry" then
    self.darts = 0
    self:leapTo((a.x0 + a.x1) / 2, a.floor - T.hang, "flurryTell")
  else
    self:shape(move == "claws" and TALL or LOW)
    self:go(move .. "Tell")
  end
end

-- running to a wall (side: which) and up it
function Stoat:toWall(side)
  self.side, self.dir = side, side
  self:shape(LOW)
  self:go("way")
end

function Stoat:clingTo(high, tell)
  self:shape(WALL)
  self.cx = self.side > 0 and self.arena.x1 - self.w / 2 or self.arena.x0 + self.w / 2
  self.dir, self.climbTo, self.arrive = -self.side, self.arena.floor - high, tell
  self:go("climb")
end

-- a harmless leap to a place in the air
function Stoat:leapTo(x, by, after)
  self.from, self.to, self.arrive = { self.cx, self.by }, { x, by }, after
  self:shape(BALL)
  self:go("spring")
end

-- through the air to where the frog was: out first and then down, so that there is room to go under her
function Stoat:aimAt(speed)
  self.from, self.aim = { self.cx, self.by }, self:within(self.aim)
  local dx, dy = self.aim - self.cx, self.arena.floor - self.by
  self.time = math.max(T.least, math.sqrt(dx * dx + dy * dy) / speed) * self:pace()
  if dx ~= 0 then self.dir = dx > 0 and 1 or -1 end
  self.down, self.slid, self.on = 0, 0, math.abs(dx) > 40 and self.dir or 0 -- from right above she doesn't slide
  Sound.play("whip", 1.1)
end

-- flying there, and on along the floor for a little. True once she has stopped
function Stoat:fly(dt)
  local u, x, y = self.t / self.time, self.cx, self.by
  if u < 1 then
    self.cx, self.by = self.from[1] + (self.aim - self.from[1]) * u, self.from[2] + (self.arena.floor - self.from[2]) * u ^ 3
    self.down = math.atan2(self.by - y, math.abs(self.cx - x))
    return false
  end
  self.by, self.down, self.slid = self.arena.floor, nil, self.slid + dt
  self.cx = self:within(self.cx + self.on * T.slide / 0.1 * dt)
  return self.slid >= 0.1
end

-- where the frog is, until most of the tell is over
function Stoat:track(player, time)
  if self.t < time * self:pace() * Boss.R.aimed or not self.aim then self.aim = player.x + player.w / 2 self:face(player) end
  return self.t >= time * self:pace()
end

function Stoat:backOff(player, time, dt)
  if self.t < time * self:pace() * Boss.R.aimed and self:gapTo(player) < T.slack then self.cx = self:within(self.cx - self.dir * T.drawBack * dt) end
end

function Stoat:spent(player)
  self.by, self.blow = self.arena.floor, nil
  self:shape(LOW)
  self.cx = self:within(self.cx)
  self:finish(player)
end

---------------------------------------------------------------- the fight

function Stoat:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, a, pace = self.state, self.t, self.arena, self:pace()
  local px = player.x + player.w / 2
  self.px, self.dodged = px, self.dodged + dt
  local on = Boss.touching(player, self.x, self.y, self.w, self.h)
  self.close = on and (self.SOFT[st] or self.close)
  local was = self.cx

  if st == "sleep" then
    if px > a.wake then self:go("wake") self:shutDoor(solids) end
  elseif st == "wake" then
    self:face(player)
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:shape(LOW)
    self.cx = self:within(self.cx)
    self:face(player)
    local gap = self:gapTo(player)
    local way = gap > T.far and 1 or gap < T.near and -1 or 0
    self.cx = self:within(self.cx + way * self.dir * T.prowl * dt)
    local back = self.cx - self.dir * T.dodgeFar
    if player.attacking and gap < T.dodgeReach and (px - self.cx) * player.facing < 0 and self.dodged > T.dodgeEvery and self:within(back) == back then
      self.dodged = 0
      Sound.play("tap", 1.4)
      self:go("dodge")
    elseif t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then
      self.mercy = false
      self:start(self:choose(player, self:fast() and SECOND or FIRST))
    end
  elseif st == "dodge" then -- back out of reach, and the answer comes at once
    self.cx = self:within(self.cx - self.dir * T.dodgeFar / T.dodgeTime * dt)
    self.by = a.floor - 4 * 60 * math.min(1, t / T.dodgeTime) * (1 - math.min(1, t / T.dodgeTime))
    if t > T.dodgeTime then self.by = a.floor self:start(self:choose(player, self:fast() and SECOND or FIRST)) end

  elseif st == "dashTell" then
    self:backOff(player, T.dash.tell, dt)
    if self:tell(player, T.dash.tell) then Sound.play("whip") self:go("dash") end
  elseif st == "dash" then
    self.cx = self:within(self.cx + self.dir * T.dashSpeed / pace * dt)
    if self.cx == was or (self.cx - self.aim) * self.dir > self.w / 2 + 13 + T.past then self:spent(player) end

  elseif st == "way" then
    self.cx = self:within(self.cx + self.side * T.runSpeed / pace * dt)
    if self.cx == was then self:clingTo(T.kickHigh, "kickTell") end
  elseif st == "climb" then
    self.by = math.max(self.climbTo, self.by - T.climbSpeed / pace * dt)
    if self.by == self.climbTo then self.aim = nil self:go(self.arrive) end
  elseif st == "kickTell" then
    if t >= T.walls.tell * pace then self:shape(LOW) self.kicks = self.kicks - 1 Sound.play("whip", 0.8) self:go("kick") end
  elseif st == "kick" then
    self.cx = self:within(self.cx + self.dir * T.kickSpeed / pace * dt)
    if self.cx == was then
      self.side = self.dir
      if self.kicks > 0 then self:clingTo(T.kickHigh, "kickTell") else self:clingTo(T.perch, "diveTell") end
    end
  elseif st == "diveTell" then
    local ready = self:track(player, T.diveTell)
    self.dir = -self.side
    if ready then self:shape(LOW) self.cx = self:within(self.cx) self:aimAt(T.diveSpeed) self:go("dive") end
  elseif st == "dive" then
    if self:fly(dt) then self.quake = 0.08 Sound.play("thud", 1.4) self:spent(player) end

  elseif st == "clawsTell" then
    if self:gapTo(player) > 40 and t < T.claws.tell * pace * Boss.R.aimed then self.cx = self:within(self.cx + self.dir * T.prowl * dt) end
    if self:tell(player, T.claws.tell) then self:go("claws") end
  elseif st == "claws" then -- a paw, the other paw, the teeth
    local beat = (T.swipe + T.between) * pace
    local n = math.min(3, math.floor(t / beat) + 1)
    local since = t - (n - 1) * beat
    local long = (n == 3 and T.bite or T.swipe) * pace
    if since < long then
      if self.blow ~= n then self.blow = n Sound.play("whip", 1.1 + n * 0.15) if n == 3 then self:shape(LOW) end end
      self.cx = self:within(self.cx + self.dir * (n == 3 and T.lunge or T.step) / long * dt)
    else
      self.blow = nil
      if n == 3 then self:spent(player) end
    end

  elseif st == "pounceTell" then
    if self:tell(player, T.pounce.tell) then
      self.from, self.aim = self.cx, self:within(self.aim)
      Sound.play("whip", 0.9)
      self:go("pounce")
    end
  elseif st == "pounce" then
    local u = math.min(1, t / (T.pounceTime * pace))
    self.cx, self.by = self.from + (self.aim - self.from) * u, a.floor - 4 * T.pounceHigh * u * (1 - u)
    if u == 1 then self.quake = 0.08 Sound.play("thud", 1.3) self:spent(player) end

  elseif st == "wheelTell" then
    self:backOff(player, T.wheel.tell, dt)
    if self:tell(player, T.wheel.tell) then self.turned = false self:shape(BALL) Sound.play("whip", 0.7) self:go("wheel") end
  elseif st == "wheel" then -- to the wall, a little way up it, and back
    if self.turned and self.turned < T.wheelTurn * pace then
      self.turned = self.turned + dt
      local u = math.min(1, self.turned / (T.wheelTurn * pace))
      self.by = a.floor - 4 * 110 * u * (1 - u)
      if u == 1 then self.dir, self.aim = -self.dir, px end
    else
      self.cx = self:within(self.cx + self.dir * T.wheelSpeed / pace * dt)
      if self.cx == was and not self.turned then self.turned = 0 Sound.play("thud", 1.5)
      elseif self.turned and (self.cx == was or (self.cx - self.aim) * self.dir > T.wheelPast) then self:spent(player) end
    end

  elseif st == "spring" then
    local u = math.min(1, t / (T.spring * pace))
    self.cx, self.by = self.from[1] + (self.to[1] - self.from[1]) * u, self.from[2] + (self.to[2] - self.from[2]) * math.sin(u * math.pi / 2)
    if u == 1 then self.aim = nil self:go(self.arrive) end
  elseif st == "flurryTell" or st == "waitTell" then
    if self:track(player, st == "flurryTell" and T.flurry.tell or T.waits[self.darts + 1]) then
      self.darts = self.darts + 1
      self:shape(LOW)
      self:aimAt(T.dartSpeed)
      self:go("dart")
    end
  elseif st == "dart" then
    if self:fly(dt) then
      self.quake = 0.08
      Sound.play("thud", 1.2 + self.darts * 0.1)
      if self.darts < #T.waits then self:leapTo(self.cx, a.floor - T.hang, "waitTell") else self:spent(player) end
    end

  elseif st == "open" then
    if t > self:openFor() then self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.cx, self.by = self:within(self.cx + self.vx * dt), math.min(a.floor, self.by + self.vy * dt)
    if self.by >= a.floor and t > 0.2 then
      self.quake = 0.08
      Sound.play("thud", 1.3)
      self:shape(TALL)
      self:face(player)
      self:go(self:beaten() and "bow" or "back")
      if not self:beaten() then self:loosenLight(player) end
    end
  elseif st == "back" then
    if t > Boss.R.broken then
      self:shape(LOW) -- longer on all fours: not onto a frog beside her
      self.cx = self:within(self.cx)
      self:place()
      self.close = Boss.touching(player, self.x, self.y, self.w, self.h)
      self:go("gap")
    end
  elseif st == "bow" then -- the light is free; and then she goes the way the frog soon can
    if t > 1.6 and not self.lit then self.lit = self.cx self.justDied = true end
    if t > 2.4 then self:shape(LOW) self.side, self.dir = -1, -1 self:go("leave") end
  elseif st == "leave" then
    if self.w == LOW[1] then
      self.cx = self:within(self.cx - T.runSpeed * dt)
      if self.cx == was then self:shape(WALL) self.cx = a.x0 + self.w / 2 end
    else
      self.by = self.by - T.climbSpeed * dt
      if self.by < -80 then self:go("dead") end
    end
  end
  self:place()
  self.ran = self.ran + math.abs(self.cx - was)
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
end

function Stoat:soulAt() return self.lit, self.arena.floor - 60 end
function Stoat:release() self.opening = true end -- her light has been swallowed

---------------------------------------------------------------- drawing

local function cycle(t, from, n, rate) return from + math.floor(t * rate) % n end

-- which sheet and frame, and how far it is turned
function Stoat:pose()
  local st, t, pace = self.state, self.t, self:pace()
  if st == "sleep" then return "run", cycle(t, 1, 4, 4)
  elseif st == "wake" then return "bow", self.met and 1 or t < 0.6 and 1 or t > 1.6 and 2 or math.min(4, 1 + math.floor((t - 0.6) / 0.12))
  elseif st == "bow" then return "bow", math.min(4, 1 + math.floor(t / 0.25))
  elseif st == "back" then return "bow", cycle(t, 3, 2, 5)
  elseif st == "flip" then return "wheel", cycle(t, 2, 8, 24)
  elseif st == "dodge" then return "dodge", math.min(4, 1 + math.floor(t / T.dodgeTime * 4))
  elseif st == "dashTell" then return "dash", cycle(t, 1, 3, 14)
  elseif st == "dash" or st == "kick" then return "dash", cycle(t, 4, 3, 16)
  elseif st == "dive" or st == "dart" then
    return st == "dart" and "flurry" or "dash", st == "dart" and cycle(t, 5, 4, 20) or 4, self.down
  elseif st == "climb" or st == "leave" and self.w == WALL[1] then return "wall", cycle(t, 1, 4, 16)
  elseif st == "kickTell" or st == "diveTell" then return "wall", cycle(t, 5, 2, 8)
  elseif st == "clawsTell" then return "slash", 1
  elseif st == "claws" then
    local beat = (T.swipe + T.between) * pace
    local n = math.min(3, math.floor(t / beat) + 1)
    return "slash", self.blow and n * 2 or n == 1 and 3 or 5
  elseif st == "pounceTell" then return "pounce", 1
  elseif st == "pounce" then return "pounce", 2 + math.min(3, math.floor(t / (T.pounceTime * pace) * 4))
  elseif st == "wheelTell" then return "wheel", 1
  elseif st == "wheel" then return "wheel", cycle(t, 2, 8, 24)
  elseif st == "spring" or st == "flurryTell" or st == "waitTell" then return "flurry", cycle(t, 2, 3, st == "spring" and 20 or 8)
  elseif st == "open" then
    if self.move == "pounce" then return "pounce", t < 0.15 and 6 or 7 end
    return "dash", t < 0.2 and 7 or 8
  end
  return "run", 5 + math.floor(self.ran / 26) % 8
end

function Stoat:draw()
  local lg = love.graphics
  if self.shut > 0 then
    lg.setColor(0.88, 0.9, 0.82, 0.55)
    for i = 0, 8 do -- the threads that shut the door
      local x = self.door.x + 2 + i * 3.5
      lg.line(x, self.door.y, x, self.door.y + self.door.h * self.shut)
    end
  end
  lg.setColor(1, 1, 1)
  if self.state == "dead" then return end
  local name, frame, down = self:pose()
  local x, y, d = self.cx, self.by, self.dir
  if name == "wall" then -- drawn with the wall on her right, and by where it is
    d = self.side
    x, y = d > 0 and self.arena.x1 or self.arena.x0, y - 34
  elseif name == "flurry" and frame <= 4 then y = y + 62            -- these hang high in their cells
  elseif name == "pounce" and self.state == "pounce" then y = y + (frame == 4 and 76 or frame == 3 and 42 or 0)
  elseif name == "dodge" then x, y = x + d * 40, y + 18 end
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if down and down > 0 then lg.draw(sheets[name], quads[name][frame], x, y - 22, down * d, d, 1, OX, name == "flurry" and OY - 50 or OY - 28)
  else lg.draw(sheets[name], quads[name][frame], x, y + (name == "flurry" and frame > 4 and 24 or 0), 0, d, 1, OX, OY) end
end

function Stoat:drawGlow(lighting, ox, oy) self:drawLight(lighting, ox, oy) end

function Stoat:addLights(list)
  if self.state ~= "dead" then list[#list + 1] = { x = self.cx, y = self.y + self.h * 0.3, radius = 240, color = { 1, 0.85, 0.6 } } end
end

function Stoat:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.state == "claws" and self.blow then love.graphics.rectangle("line", self:clawBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Stoat

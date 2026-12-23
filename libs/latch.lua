local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Latch, the other doorkeeper: a house centipede in a room full of doors. His own leads nowhere, so he opens others: in
-- the walls, the ceiling and the floor. He goes in at one and pours out of another, and his body follows, so that he can
-- be in two places at once. A door shines before he comes out of it: the fight asks where that is, and which way he
-- will go from there. The fight is designed in concept/bosses/hollow.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: his light makes the frog's pokes come back faster (quickCooldown in libs/player.lua).
local Latch = Boss:extend()
Latch.gives, Latch.learn = "quick", "Your tongue is quicker now"
Latch.theme = "latch"
Latch.MAGIC = "latch-magic"

local T = {
  wakeTime = 2.4, metTime = 0.7,
  health = 60, breakEvery = 8,
  halfway = 2,                             -- this many breaks, and all his doors open
  quicker = 0.05, most = 3,                -- each break takes this share off the time of tells and attacks, up to so many. From the first on he joins his moves in twos
  gap = 0.2,                               -- between moves: shorter than the others' (Boss.R.gap)
  hall = { tell = 0.65, open = 0.8, from = -200, to = 1000 },
  lintel = { tell = 0.65, open = 0.85, from = -200, to = 1000 },
  hatch = { tell = 0.7, open = 0.95, from = -200, to = 1000 },
  traps = { tell = 0.55, open = 1.0, from = -200, to = 1000 },
  snap = { tell = 0.6, open = 0.75, from = -200, to = 110 },
  walk = 150, near = 90, nearest = 40,
  hallSpeed = 620, past = 170,
  lintelHigh = 210, lintelSpeed = 740, lintelPast = 190,
  fall = 950,
  lead = 0.55, leadEase = 12,              -- the hatch runs this far ahead of the frog, and how quickly it follows when the frog turns
  trapEvery = 0.5, trapWarn = 0.5, trapOut = 0.24, trapHigh = 150, -- each under where the frog was when it began to shine...
  trapLead = 0.6,                          -- ...but the last where it will be this much later
  snapTime = 0.14, snapReach = 75, snapHigh = 90,
  inTime = 0.12, through = 900,            -- how long his head takes into a door, and how fast the rest follows
  gravity = 2300,
}
Latch.T = T
Latch.CHAIN = { hall = "lintel", lintel = "hatch", hatch = "hall", snap = "hall" }

local W, H = 90, 46
local UP = 24                              -- his middle over the floor
local GAP, SEGMENTS = 24, 11               -- his body: rings this far apart, and a tail
local SPIKES = 3                           -- so many of the rings hurt while he attacks
local K -- the keys of his sheet (tools/spriteGen/latch.js)
Latch.LIGHT, Latch.DUST = { 1, 0.75, 0.36 }, { 0.5, 0.4, 0.32 }

local function load()
  if K then return end
  Latch.figure = Figure.load("latch")
  K = Latch.figure.keys
end

function Latch:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Latch:reset()
  self:resetRules()
  self.x, self.y = self.home.x - W / 2, self.arena.floor - UP - H / 2
  self.dir, self.vx, self.vy, self.breaks = -1, 0, 0, 0
  self.shut, self.wall, self.opening = 0, nil, false
  self.doors, self.bits, self.freed, self.ajar = {}, {}, {}, {}
  self.hidden, self.lift, self.loop, self.faced, self.close = false, 0, nil, -1, nil
  self.rearing, self.lunging, self.lastState = 0, 0, nil -- how far his front is raised, and thrown forward
  self.trail, self.length = {}, 0          -- where his head has been: { x, y, s, hidden, side }, the last one last
  for i = 0, 30 do self:push(self.home.x + (30 - i) * 9, self.arena.floor - UP) end
  self:go("sleep")
end

function Latch:fast() return self.breaks >= T.halfway end
function Latch:worn() return math.min(T.most, self.breaks) end

Latch.SOFT = { sleep = true, wake = true, open = true, flip = true, down = true, flop = true, dying = true, dead = true }
Latch.ATTACK = { hall = true, lintel = true, hatch = true, traps = true, snap = true }
Latch.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Latch.DOWN = { flip = true, down = true }
function Latch:isSolidToPlayer() return not self.hidden and self.state ~= "dead" and self.state ~= "sleep" end
local touching = Boss.touching

function Latch:snapBox()
  local long = W / 2 + T.snapReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.arena.floor - T.snapHigh, long, T.snapHigh
end

function Latch:hurts(p)
  if Boss.hurts(self, p) or self.state == "snap" and touching(p, self:snapBox()) then return true end
  if not self.ATTACK[self.state] or self.state == "snap" then return false end
  for i = 1, SPIKES do
    local x, y, hidden = self:ringAt(i)
    if not hidden and touching(p, x - 13, y - 16, 26, 32) then return true end
  end
end

---------------------------------------------------------------- his body

-- jump: he was somewhere else before, and nothing lies between
function Latch:push(x, y, jump)
  local list, last = self.trail, self.trail[#self.trail]
  local step = last and not jump and math.sqrt((x - last.x) ^ 2 + (y - last.y) ^ 2) or 0
  if last and not jump and step < 0.5 and last.hidden == self.hidden then return end
  self.length = self.length + step
  list[#list + 1] = { x = x, y = y, s = self.length, hidden = self.hidden, side = self.dir, jump = jump }
  while #list > 2 and list[2].s < self.length - (SEGMENTS + 2) * GAP do table.remove(list, 1) end
end

-- where a ring of his is, whether a door hides it, which way it goes and which side its legs are on
function Latch:ringAt(i)
  local list, at = self.trail, self.length - i * GAP
  for n = #list, 2, -1 do
    local a, b = list[n - 1], list[n]
    if a.s <= at and not b.jump then
      local k = b.s > a.s and math.max(0, math.min(1, (at - a.s) / (b.s - a.s))) or 1
      return a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k, a.hidden or b.hidden, math.atan2(b.y - a.y, b.x - a.x), b.side
    end
  end
  local a = list[1]
  return a.x, a.y, true, 0, a.side
end

function Latch:place(cx, cy) self.x, self.y = cx - W / 2, cy - H / 2 end
function Latch:height() return self.y + H / 2 end

-- a door in the "floor", the "ceiling", or the wall on the "left" or "right": it shines, and swings open
function Latch:openDoor(side, x, y, wait)
  local d = { side = side, x = x, y = y, t = 0, wait = wait, life = wait + 0.6 }
  self.doors[#self.doors + 1] = d
  Sound.play("scrape", 1.5)
  return d
end

-- in at the floor under him, while the next door begins to shine
function Latch:leave(dt)
  local a = self.arena
  if self.hidden then -- his body follows his head in
    local last = self.trail[#self.trail]
    self:push(last.x, last.y + T.through * dt)
    return
  end
  if self.t - dt <= 0 then self:openDoor("floor", self:middle(), a.floor, 0).life = 0.55 end
  self.y = self.y + (H + 30) / T.inTime * dt
  if self.y > a.floor then self.hidden = true end
end

-- out of a door: his head is there now, and the rest still comes from where he was
function Latch:comeOut(cx, cy)
  self.hidden = false
  self:place(cx, cy)
  self:push(cx, cy, true)
  self.lift, self.loop, self.faced = 0, nil, self.dir
end

function Latch:shards(x, y, n, speed)
  for i = 1, n do
    self.bits[#self.bits + 1] = { x = x, y = y, t = 0, life = 0.4 + love.math.random() * 0.5, size = i % 3 == 0 and 4 or 2, lit = i % 2 == 0,
      vx = (love.math.random() - 0.5) * speed, vy = -love.math.random() * speed * 0.8 }
  end
end

function Latch:turnOver(player)
  self.breaks = self.breaks + 1
  self.doors = {}
  Sound.play("crack", 0.8)
  self:shards(self:middle(), self:height(), 14, 340)
  self.vx, self.vy, self.quake = self:thrown(player) * 150, -360, 0.12
  self:go("flip")
end

function Latch:soulAt() return self:middle(), self.arena.floor - 60 end
function Latch:release()
  self.opening = true
  for i = 1, 8 do self.freed[i] = { x = self:middle() + (i - 4.5) * 34, t = -i * 0.12, seed = i * 1.7 } end
end

---------------------------------------------------------------- what he does

-- which wall he comes out of: the one farther from the frog. 1: he goes right
function Latch:far(px) return px > (self.arena.x0 + self.arena.x1) / 2 and 1 or -1 end

function Latch:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  local px, a = player.x + player.w / 2, self.arena
  if move == "snap" then return px >= self:middle() and px < a.x1 - 120 or px < self:middle() and px > a.x0 + 120 end -- room to step back
  if move ~= "lintel" then return true end -- and this one, to land behind the frog
  local land = px + self:far(px) * T.lintelPast
  return land > a.x0 + W / 2 and land < a.x1 - W / 2
end

function Latch:begin(move) self.count, self.gate = 0, nil self:go(move .. "Tell") end

local MOVES = { "hall", "lintel", "hatch", "traps", "snap" }
function Latch:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - UP - H / 2
  local function within(cx) return math.max(a.x0 + W / 2, math.min(a.x1 - W / 2, cx)) end
  self.close = (self.SOFT[st] or self.close) and touching(player, self.x, self.y, W, H)

  if st == "sleep" then
    if px > a.wake then
      self:go("wake")
      self:shutDoor(solids)
    end
  elseif st == "wake" then
    if math.floor(t / 0.3) ~= math.floor((t - dt) / 0.3) and t < 1.6 and not self.met then Sound.play("tap", 0.7 + t * 0.3) end
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    local apart = self:gapTo(player)
    local way = apart > T.near and 1 or apart < T.nearest and -1 or 0
    if not self.mercy then self.x = within(self:middle() + self.dir * way * T.walk * dt) - W / 2 end
    if t > T.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, MOVES)) end
  elseif st == "snapTell" then
    if self:gapTo(player) > 45 and t < T.snap.tell * pace * Boss.R.aimed then self.x = within(self:middle() + self.dir * 190 * dt) - W / 2 end
    if self:tell(player, T.snap.tell) then Sound.play("whip", 0.8) self:go("snap") end
  elseif st == "snap" then
    if t > T.snapTime then self:finish(player) end

  elseif st == "hallTell" or st == "lintelTell" then
    local high = st == "lintelTell" and T.lintelHigh or UP
    self:leave(dt)
    if not self.gate and t > 0.2 * pace then
      self.way = self:far(px)
      self.gate = self:openDoor(self.way > 0 and "left" or "right", self.way > 0 and a.x0 or a.x1, a.floor - high, (T[self.move].tell - 0.2) * pace)
    end
    if t >= T[self.move].tell * pace then
      self.dir = self.way
      self:comeOut(self.gate.x, a.floor - high)
      self.fromX = self.gate.x
      self.goal = within(px + self.way * (st == "hallTell" and T.past or T.lintelPast))
      Sound.play("whip", 0.6)
      self:go(self.move)
    end
  elseif st == "hall" then
    self.x = self.x + self.dir * T.hallSpeed / pace * dt
    if (self:middle() - self.goal) * self.dir >= 0 then self.x = self.goal - W / 2 self:finish(player) end
  elseif st == "lintel" then -- out over the frog, and down behind it
    local u = math.min(1, t / (math.abs(self.goal - self.fromX) / T.lintelSpeed * pace))
    self:place(self.fromX + (self.goal - self.fromX) * u, a.floor - UP - (T.lintelHigh - UP) * (1 - u ^ 2.6))
    if u >= 1 then self:land(0.12) self:finish(player) end

  elseif st == "hatchTell" then
    self:leave(dt)
    if not self.gate and t > 0.2 * pace then self.gate = self:openDoor("ceiling", within(px), a.top, (T.hatch.tell - 0.2) * pace) end
    if self.gate and t < T.hatch.tell * pace * Boss.R.aimed then
      self.gate.x = self.gate.x + (within(px + player.vx * T.lead) - self.gate.x) * (1 - math.exp(-T.leadEase * dt))
    end
    if t >= T.hatch.tell * pace then
      self.dir = px >= self.gate.x and 1 or -1
      self:comeOut(self.gate.x, a.top)
      Sound.play("whip", 0.6)
      self:go("hatch")
    end
  elseif st == "hatch" then
    self.y = math.min(ground, self.y + T.fall / pace * dt)
    if self.y >= ground then self:land(0.2) self:finish(player) end

  elseif st == "trapsTell" then
    self:leave(dt)
    if t >= T.traps.tell * pace then self.spots = {} self:go("traps") end
  elseif st == "traps" then -- three in the floor, each where the frog was when it began to shine, and the last where it is going
    if self.count < 3 and t >= self.count * T.trapEvery * pace then
      self.count = self.count + 1
      local x = within(px + (self.count == 3 and player.vx * T.trapLead * pace or 0))
      self.spots[self.count] = x
      self:openDoor("floor", x, a.floor, T.trapWarn * pace)
    end
    for i, x in ipairs(self.spots) do
      local since = t - (i - 1) * T.trapEvery * pace - T.trapWarn * pace
      if since >= 0 and since - dt < 0 then
        self.dir = px >= x and 1 or -1
        self:comeOut(x, a.floor + 20)
        Sound.play("whip", 0.9 + 0.1 * i)
      end
      if since >= 0 and since < T.trapOut * pace then
        local u = since / (T.trapOut * pace)
        self.y = a.floor + 20 - (T.trapHigh - 20) * math.sin(math.pi * u * (i == 3 and 0.5 or 1)) - H / 2
      elseif since >= T.trapOut * pace and since < T.trapEvery * pace then -- back in, until the next opens
        if i == 3 then self.vy = 0 self:go("flop") else self.hidden = true end
      end
    end
    if self.hidden then local last = self.trail[#self.trail] self:push(last.x, last.y + T.through * dt) end
  elseif st == "flop" then -- the third time he is too far out, and falls over in front of the frog
    self.vy = self.vy + T.gravity * dt
    self.x, self.y = within(self:middle() + self.dir * 190 * dt) - W / 2, math.min(ground, self.y + self.vy * dt)
    if self.y >= ground then self:land(0.1) self:finish(player) end

  elseif st == "open" then
    self.y = math.min(ground, self.y + T.fall * dt)
    if t > self:openFor() then self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.x, self.y = within(self:middle() + self.vx * dt) - W / 2, math.min(ground, self.y + self.vy * dt)
    if t > 0.3 and self.y >= ground then
      self:land(0.08)
      if self:beaten() then self:go("dying") else self:go("down") self:loosenLight(player) end
    end
  elseif st == "down" then
    if t > Boss.R.broken then self:start(self:choose(player, { "hall", "hatch", "traps" })) self.after = nil end -- away through the floor
  elseif st == "dying" then
    if t > 3 then self:go("dead") self.justDied = true end
  end

  if not self.hidden then self:follow(dt) end
  if self.DOWN[self.state] or self.state == "dying" then -- what hangs out of a ceiling comes down, and lies along the floor
    for _, p in ipairs(self.trail) do
      if not p.hidden and p.y < a.floor - UP - 1 then p.y = math.min(a.floor - UP, p.y + 800 * dt) p.x = math.max(a.x0 + 10, math.min(a.x1 - 10, p.x - self.dir * 420 * dt)) end
    end
  end
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
  for i = #self.doors, 1, -1 do
    local d = self.doors[i]
    d.t = d.t + dt
    if d.t > d.life then table.remove(self.doors, i) end
  end
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t, b.vy = b.t + dt, b.vy + 900 * dt
    b.x, b.y = b.x + b.vx * dt, math.min(a.floor - 2, b.y + b.vy * dt)
    if b.t > b.life then table.remove(self.bits, i) end
  end
  for _, f in ipairs(self.freed) do f.t = f.t + dt end
  self:flourish(dt)
  self:live(dt)
end

function Latch:isGone() return self.hidden end
function Latch:heart() return self:ringAt(0) end
function Latch:eye()
  local x, y = self:ringAt(0)
  return x + self.dir * (16 - 26 * self.rearing), y - 5 - 54 * self.rearing
end

local OUT = { left = { 1, 0 }, right = { -1, 0 }, ceiling = { 0, 1 }, floor = { 0, -1 } } -- which way each door opens
function Latch:flourish(dt)
  local fx, st, a = self.fx, self.state, self.arena
  local want = (st == "snapTell" or st == "wake" and self.t < (self.met and T.metTime or T.wakeTime) - 0.3) and 1 or 0
  self.rearing = self.rearing + (want - self.rearing) * (1 - math.exp((want == 1 and -11 or -20) * dt))
  self.lunging = self.lunging + ((st == "snap" and 1 or 0) - self.lunging) * (1 - math.exp((st == "snap" and -45 or -9) * dt))
  for _, d in ipairs(self.doors) do
    local out = OUT[d.side]
    if d.t < d.wait then
      if fx:random(0, 1) < dt * 30 then -- light leaks out of the crack
        local along = fx:random(-40, 40) * math.min(1, d.t / d.wait + 0.3)
        fx:burst(d.x + along * math.abs(out[2]), d.y + along * math.abs(out[1]), 1, 200, math.atan2(out[2], out[1]), 0.3)
      end
    elseif not d.burst then
      d.burst = true
      fx:burst(d.x, d.y, 16, 560, math.atan2(out[2], out[1]), 0.7)
      fx:ring(d.x + out[1] * 8, d.y + out[2] * 8, 62, 1, 0, 0.35)
      if d.side == "floor" then fx:puffs(d.x, a.floor, 6, 200) elseif d.side ~= "ceiling" then fx:puffs(d.x + out[1] * 12, d.y + 26, 5, 220, out[1]) end
    end
  end
  if st ~= self.lastState then
    if st == "snap" then
      local x, d = self:middle(), self.dir
      fx:arc(x + d * 10, a.floor - 40, T.snapReach + 28, d > 0 and -1.5 or math.pi + 1.5, d > 0 and 0.55 or math.pi - 0.55, 26)
    end
    self.lastState = st
  end
  if self.ATTACK[st] and not self.hidden and fx:random(0, 1) < dt * 26 then -- his feet, and what falls from his locks
    local x, y = self:ringAt(1 + math.floor(fx:random(0, 4.9)))
    fx:burst(x, y + 14, 1, 160)
  end
end

function Latch:land(quake)
  self.quake = quake
  Sound.play("thud", 1.3)
  self:shards(self:middle(), self.arena.floor - 4, 6, 200)
end

-- his head goes where he is; it turns round in a loop, and walks back over his own body
function Latch:follow(dt)
  local cx, cy, onFloor = self:middle(), self:height(), self.y + H / 2 >= self.arena.floor - UP - 1
  if self.dir ~= self.faced and onFloor then self.loop, self.faced = { t = 0, from = self.faced }, self.dir end
  local ox = 0
  if self.loop then
    self.loop.t = self.loop.t + dt / 0.2
    local u = math.min(1, self.loop.t) * math.pi
    ox, self.lift = self.loop.from * math.sin(u) * 16, math.max(self.lift, (1 - math.cos(u)) * 12)
    if self.loop.t >= 1 then self.loop = nil end
  else
    local over = false
    for _, p in ipairs(self.trail) do over = over or p.s < self.length - 50 and not p.hidden and math.abs(p.x - cx) < 14 and p.y > cy - 8 end
    if not over or not onFloor then self.lift = math.max(0, self.lift - 90 * dt) end
  end
  self:push(cx + ox, cy - self.lift)
end

---------------------------------------------------------------- drawing

-- a door; angle: a quarter turn or none, so its pixels stay whole
function Latch:sprite(key, x, y, angle)
  local i = self.figure:frame({}, key, self.clock)
  self.figure:draw(i, math.floor(x + 0.5), math.floor(y + 0.5), angle or 0, 1, 1, nil, nil, 2)
end
local SIDES = { floor = 0, right = -math.pi / 2, ceiling = math.pi, left = math.pi / 2 }

function Latch:drawBack()
  local a, awake = self.arena, self.state ~= "sleep"
  local n = 5
  for i = 1, n do -- the doors that lead nowhere: they come ajar one after another when he wakes, and swing wide when he is angry
    local x = a.x0 + (a.x1 - a.x0 - 130) * (i - 0.5) / n -- up to the tied one
    local ajar = awake and (self.state ~= "wake" or self.met or self.t > i * 0.3) and self.state ~= "dead"
    local d = self.ajar[i] or 0
    local to = ajar and (self:fast() and 2 or 1) or 0
    if not self.outlined then d = d + (to - d) * 0.09 self.ajar[i] = d end
    self:sprite(K["back door"] + math.min(2, d + (d > 0.5 and 0.06 * math.sin(self.clock * 2.4 + i * 2) or 0)), x, a.floor - 52)
  end
end

function Latch:draw()
  local a = self.arena
  if self.shut > 0 then Decor.roots(self.door, self.shut) end
  love.graphics.setColor(0.62, 0.62, 0.7)
  self:drawBack()
  love.graphics.setColor(1, 1, 1)
  for _, d in ipairs(self.doors) do
    local u = (d.t - d.wait) / 0.16
    local open = u < 0 and 0 or 3 * math.min(1, 1 - (1 - math.min(1, u)) ^ 2) + 0.35 * math.sin(math.min(1, u / 2) * math.pi * 2) * math.max(0, 1 - u / 2)
    open = math.max(0, math.min(3, open, (d.life - d.t) / 0.16 * 3))
    local rattle = u < 0 and math.sin(d.t * 80) * 1.4 * math.min(1, d.t / d.wait) or 0
    self:sprite(K.door + open, d.x + rattle, d.y, SIDES[d.side])
  end
  self.fx:draw(a.x0, a.x1)
  self:drawBody()
  for _, b in ipairs(self.bits) do
    if not b.lit then
      love.graphics.setColor(0.55, 0.36, 0.26, math.min(1, (b.life - b.t) * 4))
      love.graphics.rectangle("fill", math.floor(b.x), math.floor(b.y), b.size, b.size)
    end
  end
  love.graphics.setColor(1, 1, 1)
end

local WAYS = 24 -- so many directions each piece of him is drawn in
-- which of them shows him going this way (radians). flip: -1 for the mirrored picture, his legs on the other side
function Latch.way(angle, flip)
  return math.floor((flip < 0 and math.pi - angle or angle) / (2 * math.pi) * WAYS + 0.5) % WAYS
end

function Latch:headPose()
  local st, t = self.state, self.t
  if st == "dead" or st == "sleep" or st == "dying" and t > 1.6 then return K.limp end
  if st == "down" or st == "flip" or st == "open" and (self.last[1] ~= "snap" or t > 0.15) or st == "dying" then return K.dazed + Boss.around(t, 5, 2) end
  if st == "snapTell" then return K.jaws + Boss.through(t, T.snap.tell * self:pace() * 0.7, 3) end
  if st == "snap" then return K.bite + math.min(2, t / T.snapTime * 2) end
  if st == "open" then return K.bite + 2 end
  if self.ATTACK[st] then return K.jaws + 2 end
  return K.calm + Boss.around(t, 4, 2)
end

function Latch:drawBody()
  local st, t = self.state, self.t
  local limp = st == "dead" or st == "sleep" or st == "dying" and t > 1.6
  local over = self.DOWN[st] or st == "dying" or st == "dead" and self:beaten()
  local rear, lunge = self.rearing, self.lunging
  if rear < 0.01 then rear = 0 end
  if lunge < 0.01 then lunge = 0 end
  -- nothing of him shows past the walls: that part is still behind a door
  local lg, a = love.graphics, self.arena
  local cx, cy, cw, ch = lg.getScissor()
  local x0, y0 = lg.transformPoint(a.x0 - 6, a.top - 6)
  local x1, y1 = lg.transformPoint(a.x1 + 6, a.floor + 1)
  lg.intersectScissor(x0, y0, math.max(0, x1 - x0), math.max(0, y1 - y0))
  -- every piece of him is drawn for the way it points, so nothing is turned or stretched here; first all the legs behind, then one dark
  -- edge round the whole of him, then the body in it: so he is one long animal, and no row of beads
  local pieces = {}
  local rootX, rootY, rootHidden, rootAngle = self:ringAt(5)
  local headX, headY = self:ringAt(0)
  for i = SEGMENTS, 0, -1 do
    local x, y, hidden, angle, side = self:ringAt(i)
    if not hidden then
      local k = math.max(0, 1 - i / 5)
      if rear > 0 and i < 5 then
        local u, toX, toY = k, x - self.dir * 26 * k, y - 54 * k ^ 1.3
        if i > 0 and not rootHidden then -- one curve, from where his body lies still up to his head, also when he has just turned round over himself
          local a, b, c, d = 2 * u ^ 3 - 3 * u ^ 2 + 1, u ^ 3 - 2 * u ^ 2 + u, 3 * u ^ 2 - 2 * u ^ 3, u ^ 3 - u ^ 2
          toX = a * rootX + b * 85 * math.cos(rootAngle) + c * (headX - self.dir * 26) + d * 85 * self.dir
          toY = a * rootY + b * 85 * math.sin(rootAngle) + c * (headY - 54)
        end
        x, y = x + (toX - x) * rear, y + (toY - y) * rear
      end
      if lunge > 0 then x, y = x + self.dir * 62 * k, y - 30 * k * (1 - k) * 2 end
      y = y + math.sin(self.clock * 6 - i * 0.7) * (over and 0 or 0.8) -- a ripple down his back
      if i == 0 and (rear > 0.3 or lunge > 0.3 or self:height() >= self.arena.floor - UP - 1 and not self.loop) then angle = self.dir > 0 and 0 or math.pi side = self.dir end
      local flip = (side < 0 and -1 or 1) * (over and -1 or 1)
      pieces[#pieces + 1] = { i = i, x = math.floor(x + 0.5), y = math.floor(y + 0.5), flip = flip, angle = angle }
    end
  end
  for n, p in ipairs(pieces) do -- raised or thrown forward he bends: each ring points at the one before it
    local ahead = pieces[n + 1]
    if ahead and p.i < 6 and (rear > 0 or lunge > 0) and (ahead.x ~= p.x or ahead.y ~= p.y) then p.angle = math.atan2(ahead.y - p.y, ahead.x - p.x) end
    p.way = Latch.way(p.angle, p.flip)
  end
  for _, p in ipairs(pieces) do
    if p.i == 0 then
      local key = self:headPose()
      if p.way > 0 then key = (key >= K.dazed and key < K.limp + 1 and K.falling or self.ATTACK[st] and K.lunging or K.turning) + p.way end
      p.n = self.figure:frame(self.shows, key, self.clock)
      if not self.outlined then self.shown = { figure = self.figure, i = p.n, x = p.x, y = p.y, r = 0, sx = p.flip, sy = 1, row = 2 } end
    else
      p.n = self.figure:frame({}, p.i == SEGMENTS and K.tail + p.way * 4 + math.floor(Boss.around(t, 6, 4)) or limp and K["ring limp"] + p.way
        or K.ring + p.way * 8 + math.floor(Boss.around((over and t * 60 or self.length) / 7 + p.i * 2.6, 1, 8)), self.clock)
    end
  end
  for row = 0, 2 do
    for _, p in ipairs(pieces) do
      if row > 0 or p.i > 0 and p.i < SEGMENTS then self.figure:draw(p.n, p.x, p.y, 0, p.flip, 1, nil, nil, row) end
    end
  end
  if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
end

function Latch:drawGlow(lighting, ox, oy)
  local lg, a = love.graphics, self.arena
  for _, d in ipairs(self.doors) do
    local k = d.t < d.wait and math.min(1, d.t / d.wait) or math.max(0, 1 - (d.t - d.wait) / 0.6)
    local x, y = d.x + ox, d.y + oy
    local nx, ny = d.side == "left" and 1 or d.side == "right" and -1 or 0, d.side == "floor" and -1 or d.side == "ceiling" and 1 or 0
    for i = 0, 5 do lighting:glowAt(x + nx * i * 16, y + ny * i * 16, 40 + 5 * i, 1, 0.75, 0.35, (d.t < d.wait and 0.2 + 0.6 * k or 0.3 * k) * (1 - i / 6)) end
    if d.t < d.wait then -- light through the crack, a line as long as he is wide
      local flicker = 0.75 + 0.25 * math.sin(d.t * 40)
      lg.setColor(1, 1, 1)
      self.fx:stamp("crack", math.floor(k * 4 + 0.5) * 2 + (flicker < 0.75 and 1 or 0), x, y, 1, SIDES[d.side])
    end
  end
  if self.state ~= "sleep" and self.state ~= "dead" and not self.hidden then
    local tell = self.state == "snapTell"
    local x, y = self:ringAt(0)
    if tell then x, y = x - self.dir * 14, y - 54 end
    lighting:glowAt(x + self.dir * 16 + ox, y - 5 + oy, tell and 22 or 12, 1, tell and 0.55 or 0.75, 0.3, tell and 0.8 or 0.4)
  end
  for _, b in ipairs(self.bits) do if b.lit then lighting:glowAt(b.x + ox, b.y + oy, 9, 1, 0.7, 0.3, 0.7 * (1 - b.t / b.life)) end end
  for _, f in ipairs(self.freed) do -- what was behind the doors goes up
    if f.t > 0 and f.t < 5 then lighting:glowAt(f.x + math.sin(f.t * 2 + f.seed) * 26 + ox, a.floor - 30 - f.t * 80 + oy, 13, 0.75, 1, 0.4, 0.8 * math.min(1, 5 - f.t)) end
  end
  if self.ATTACK[self.state] or self.state:sub(-4) == "Tell" then -- the light in his keyholes
    local a0 = self.arena
    for i = 1, SEGMENTS - 1 do
      local x, y, hidden = self:ringAt(i)
      if not hidden and x > a0.x0 and x < a0.x1 and y < a0.floor and y > a0.top then lighting:glowAt(x + ox, y - 6 + oy, 13, 1, 0.75, 0.35, 0.35 + 0.3 * math.sin(self.clock * 12 - i)) end
    end
  end
  for _, d in ipairs(self.doors) do -- what falls out of an open one
    local u = d.t - d.wait
    if u > 0 and u < 0.45 then
      lg.setColor(1, 1, 1)
      self.fx:play("beam", u / 0.45, d.x + ox, d.y + oy, 1, SIDES[d.side])
    end
  end
  self:drawLight(lighting, ox, oy)
end

function Latch:addLights(list)
  local a = self.arena
  if not self.hidden then local x, y = self:ringAt(0) list[#list + 1] = { x = x, y = y - 6, radius = 190, color = { 0.95, 0.8, 0.58 } } end
  for _, d in ipairs(self.doors) do list[#list + 1] = { x = d.x, y = d.y, radius = 170, color = { 1.1, 0.8, 0.4 } } end
  local k = self.state == "sleep" and 0.35 or self:fast() and 0.9 or 0.6
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.floor - 110, radius = 260, color = { 0.8 * k, 0.64 * k, 0.42 * k } } end
end

function Latch:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "snap" then love.graphics.rectangle("line", self:snapBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Latch

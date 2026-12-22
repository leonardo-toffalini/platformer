local Object = require("libs.classic")
local Platform = require("libs.platform")
local Sound = require("libs.sound")
local Decor = require("libs.decor")

-- Tock, the Doorkeeper. A click beetle: turned on his back, he snaps himself into the air with a click. The fight is
-- designed in concept/bosses/hollow.md, on the rules all bosses share (concept/bosses/README.md).
-- He can be hurt at any time. Every 8 hits he is turned over (the break): a bark plate comes off, he lies there for a
-- while, and shakes a light loose if the frog is hurt. Then he clicks, shoots up and comes down where the frog stands.
-- With no plates left he is faster, joins his moves in twos, clicks a second time in the air, and shakes the cages loose.
local Tock = Object:extend()
Tock.elite = true -- his final blow gets the big effect (libs/impact.lua)

local T = {
  wakeTime = 2.7, metTime = 0.7,           -- the greeting, and how long he takes once he knows you
  health = 56, breakEvery = 8, plates = 3,
  faster = 0.85,                           -- without plates, tells and attacks take this much of their time. Openings don't
  aimed = 0.6,                             -- where an attack goes is settled after this much of its tell
  -- each move: how long its tell and its opening are, and the distances between the two bodies it starts from
  charge = { tell = 0.7, open = 0.7, from = 30, to = 1000 },
  toss = { tell = 0.7, open = 0.75, from = -200, to = 120 },
  hop = { tell = 0.6, open = 0.8, from = 30, to = 320 },
  slam = { tell = 0.5, open = 0.85, from = -200, to = 1000 },
  chained = 0.3,                           -- the opening after a chain is this much longer
  gap = 0.35, walk = 120, near = 100, nearest = 45, -- between moves he walks to this far from the frog
  mercy = 0.6,                             -- after hurting the frog he waits this much longer
  chargeSpeed = 440, chargeAccel = 5000, brake = 3000,
  past = 144,                              -- the middle of him stops this far behind the frog
  dazed = 1.5,                             -- when there was a wall there instead
  tossTime = 0.15, tossReach = 80, tossHigh = 110,
  sidle = 160,                             -- comes closer this fast while he winds up a toss, down to:
  sidleTo = 35,
  hopTime = 0.6, hopHigh = 130, hopPast = 180,
  riseSpeed = 1150, top = 96,              -- how high he goes (his feet, from the top of the screen)
  hang = 0.47, track = 420,                -- follows the frog this fast while up there...
  lock = 0.22,                             -- ...until this long before he drops
  dart = 1500,                             -- the second click: sideways this fast to where the frog is now
  slamSpeed = 1250,
  flipTime = 0.4, broken = 2.2, coilTime = 0.5,
  lightAway = 150, lightBack = 0.3,        -- the loose light: how far from him, and how long it takes to go back in
  gravity = 2300,
  cagesKept = 2,                           -- these stay up, to open when it is over
  cageWarn = 0.7, cageFall = 900,
}
local CHAIN = { charge = "hop", hop = "slam", slam = "slam" } -- what follows what without plates

local W, H = 104, 46                       -- his body; a little smaller than he looks
local CELL_W, CELL_H, FOOT_X, FOOT_Y = 240, 132, 114, 112
local BODY = 34                            -- the middle of his body above his feet, which he spins around
local S = 2

-- columns of the sheet (tools/spriteGen)
local STAND, SLEEP, CLAW, BRACE, RUN, DAZED, BACK, BENT, AIR, LAND, COIL, DEAD = 1, 5, 6, 8, 10, 18, 22, 26, 27, 28, 29, 30

local sheet, quads, barkImg

local function load()
  if sheet then return end
  sheet = love.graphics.newImage("sprites/enemies/tock.png")
  quads = {}
  for p = 0, T.plates do
    quads[p] = {}
    for c = 1, DEAD do quads[p][c] = love.graphics.newQuad((c - 1) * CELL_W, p * CELL_H, CELL_W, CELL_H, sheet:getDimensions()) end
  end
  -- a loose bark plate: a curved shard
  local d = love.image.newImageData(22, 10)
  for y = 0, 9 do for x = 0, 21 do
    local u = (x - 10.5) / 11
    local top, low = 1 + u * u * 5, 5 + u * u * 4.5 + (x % 5 == 0 and -1 or 0)
    if y >= top and y <= low then
      local v = y - top < 1 and 0.62 or ((x + y * 2) % 7 < 1 and 0.2 or 0.42)
      d:setPixel(x, y, v * 1.05, v * 0.96, v * 0.78, 1)
    end
  end end
  barkImg = love.graphics.newImage(d)
end

-- boss: { x, y } where he stands (feet); cages: { { x, y, top } } hanging; door: the opening he shuts, { x, y, w, h }
function Tock:new(boss, cages, door, arena)
  load()
  self.home, self.cageSpots, self.door, self.arena = boss, cages, door, arena
  self.w, self.h = W, H
  self:reset()
end

function Tock:reset()
  self.x, self.y = self.home.x - W / 2, self.home.y - H
  self.vx, self.vy = 0, 0
  self.dir = 1
  self.plates = T.plates
  self.hp, self.toBreak = T.health, T.breakEvery
  self.last, self.unseen = {}, { charge = 0, toss = 0, hop = 0, slam = 0 }
  self.after, self.chained, self.mercy, self.light = nil, false, false, nil
  self.quake = nil
  self.spin = 0
  self.shut = 0                            -- how far the roots have closed the door, 0..1
  self.bits, self.freed, self.rings = {}, {}, {}
  self.cages = {}
  for i, c in ipairs(self.cageSpots) do self.cages[i] = { x = c.x, y = c.y, top = c.top, state = "hang", t = i * 1.3 } end
  self:go("sleep")
  self.wall = nil
end

function Tock:go(state) self.state, self.t = state, 0 end
function Tock:pace() return self.plates == 0 and T.faster or 1 end
function Tock:beaten() return self.hp <= 0 end
function Tock:isDead() return self.state == "dead" end
function Tock:middle() return self.x + W / 2 end

-- the interface the game uses for every enemy
local SOFT = { sleep = true, wake = true, open = true, dazed = true, flip = true, back = true, bent = true, rise = true, dying = true, dead = true }
local ATTACK = { charge = true, toss = true, hop = true, slam = true }
local UNHURT = { sleep = true, wake = true, dying = true, dead = true }
function Tock:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
-- an opening doesn't end on top of the frog: he stays harmless until it is clear of him or he attacks
function Tock:isHarmless() return SOFT[self.state] or (self.close and not ATTACK[self.state]) end

local function touching(p, x, y, w, h) return p.x < x + w and p.x + p.w > x and p.y < y + h and p.y + p.h > y end

-- what a toss hits: from his middle to well in front of him, as high as a jump
function Tock:tossBox()
  local long = W / 2 + T.tossReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + H - T.tossHigh, long, T.tossHigh
end

function Tock:hurts(p)
  if touching(p, self.x, self.y, W, H) then return true end
  return self.state == "toss" and touching(p, self:tossBox())
end

-- he hurt the frog: he ends what he is doing, and then lets it get up
function Tock:stung() self.mercy, self.after = true, nil end

function Tock:ring(x, y) self.rings[#self.rings + 1] = { x = x, y = y, t = 0 } end
function Tock:click(pitch)
  Sound.play("click", pitch)
  self:ring(self:middle(), self.y + H * 0.4)
end

function Tock:dust(x, n, speed)
  for _ = 1, n do
    self.bits[#self.bits + 1] = { x = x + (love.math.random() - 0.5) * 70, y = self.arena.floor - 2, t = 0, life = 0.5 + love.math.random() * 0.4,
      vx = (love.math.random() - 0.5) * speed, vy = -30 - love.math.random() * 90, size = 2 + 2 * love.math.random(0, 1), grey = true }
  end
end

-- "heavy" for the blow that turns him over. The last one is seen by his health (main.lua)
function Tock:hit(player)
  if UNHURT[self.state] or self:beaten() then return false end
  local damage = player:attackDamage()
  self.hp = math.max(0, self.hp - damage)
  if self.state ~= "flip" and self.state ~= "back" then self.toBreak = self.toBreak - damage end -- a break doesn't lead to the next
  if self.toBreak > 0 and self.hp > 0 then return true end
  self.toBreak = T.breakEvery
  self:turnOver(player)
  return "heavy"
end

function Tock:turnOver(player)
  local away = self:middle() >= player.x + player.w / 2 and 1 or -1
  if self:middle() < self.arena.x0 + 110 then away = 1 elseif self:middle() > self.arena.x1 - 110 then away = -1 end
  if self.plates > 0 then
    self.plates = self.plates - 1
    Sound.play("crack")
    for i = 1, 3 do
      self.bits[#self.bits + 1] = { x = self:middle() + (i - 2) * 26, y = self.y + 6, t = 0, life = 1.6, bark = true,
        vx = (i - 2) * 120 - away * 60, vy = -380 - i * 40, rot = i, spin = 6 + i * 2 }
    end
  end
  self.vx, self.vy = away * 130, -420
  self.quake = 0.1
  self.after, self.goal, self.light = nil, nil, nil
  self:go("flip")
end

-- on his back: a light comes out of him if the frog is hurt, on his far side unless the wall is there
function Tock:loosenLight(player)
  if player.hp >= player.maxHp then return end
  local a, side = self.arena, self:middle() >= player.x + player.w / 2 and 1 or -1
  local x = self:middle() + side * T.lightAway
  if x < a.x0 + 20 or x > a.x1 - 20 then x = self:middle() - side * T.lightAway end
  self.light = { x = x, y = a.floor - 34, homeX = x, t = 0 }
end

function Tock:updateLight(dt, player)
  local l = self.light
  if not l then return end
  l.t = l.t + dt
  local back = (l.t - T.broken + T.lightBack) / T.lightBack
  if back >= 1 or self.state ~= "back" then self.light = nil return end
  l.x = l.homeX + (self:middle() - l.homeX) * math.max(0, back)
  local x, y, w, h = player:getTongueHitbox()
  if touching(player, l.x - 15, l.y - 15, 30, 30) or x and touching({ x = x, y = y, w = w, h = h }, l.x - 15, l.y - 15, 30, 30) then
    self.light = nil
    player.hp = math.min(player.maxHp, player.hp + 1)
    player:gulp()
    Sound.play("snuff", 1.3)
  end
end

-- shakes the cage nearest to the frog loose
function Tock:loosen(player)
  local best, near, left = nil, nil, 0
  for _, c in ipairs(self.cages) do if c.state == "hang" then left = left + 1 end end
  if left <= T.cagesKept then return end
  for _, c in ipairs(self.cages) do
    local d = math.abs(c.x - player.x - player.w / 2)
    if c.state == "hang" and (not near or d < near) then best, near = c, d end
  end
  if best then best.state, best.t = "shake", 0 end
end

function Tock:free(c)
  c.state = "gone"
  Sound.play("crack", 1.3)
  for i = 1, 6 do
    self.bits[#self.bits + 1] = { x = c.x, y = c.y - 20, t = 0, life = 0.9, bark = true, rot = i, spin = 9, vx = (i - 3.5) * 70, vy = -150 - 30 * (i % 3) }
    self.freed[#self.freed + 1] = { x = c.x + (i - 3.5) * 6, y = c.y - 22, t = 0, seed = i * 2.4 + c.x }
  end
end

-- his light has been swallowed: the cages open and so does the door
function Tock:release()
  for _, c in ipairs(self.cages) do if c.state == "hang" or c.state == "shake" then self:free(c) end end
  self.opening = true
end

function Tock:face(player) self.dir = player.x + player.w / 2 >= self:middle() and 1 or -1 end

---------------------------------------------------------------- choosing what to do

-- a hop needs room to land behind the frog. A charge doesn't: that is how he hits the wall
function Tock:fits(move, player)
  local px, m = player.x + player.w / 2, T[move]
  local gap = math.abs(px - self:middle()) - W / 2 - player.w / 2
  if gap < m.from or gap > m.to then return false end
  local land = px + (px >= self:middle() and 1 or -1) * T.hopPast
  return move ~= "hop" or land - W / 2 >= self.arena.x0 and land + W / 2 <= self.arena.x1
end

-- at random among the moves that fit: never the same three times running, and one unseen for five turns goes first
function Tock:choose(player)
  local fit, best = {}, nil
  for _, m in ipairs({ "charge", "toss", "hop", "slam" }) do
    if self:fits(m, player) and not (self.last[1] == m and self.last[2] == m) then
      fit[#fit + 1] = m
      if self.unseen[m] >= 5 and (not best or self.unseen[m] > self.unseen[best]) then best = m end
    end
  end
  return best or fit[love.math.random(#fit)] or "slam"
end

function Tock:start(move, chained)
  for m, n in pairs(self.unseen) do self.unseen[m] = m == move and 0 or n + 1 end
  self.last = { move, self.last[1] }
  self.move, self.chained = move, chained
  self.after = self.plates == 0 and not chained and CHAIN[move] or nil
  self.aim, self.darted = nil, false
  self:go(move == "slam" and "coil" or move .. "Tell")
end

-- an attack is over: the next one of a chain, or the opening
function Tock:finish(player, open)
  local nextMove = self.after
  self.after = nil
  if nextMove and self:fits(nextMove, player) then self:start(nextMove, true) return end
  self:go(open or "open")
end

function Tock:openFor()
  return (self.state == "dazed" and T.dazed or T[self.move].open) + (self.chained and T.chained or 0)
end

-- winding up: he turns with the frog until the spot is settled. True when it is time
function Tock:tell(player, time)
  time = time * self:pace()
  if self.t < time * T.aimed or not self.aim then self:face(player) self.aim = player.x + player.w / 2 end
  return self.t >= time
end

function Tock:update(solids, dt, player)
  self.t = self.t + dt
  local st, pace = self.state, self:pace()
  local t = self.t
  local bare = self.plates == 0
  local a = self.arena
  local ground = a.floor - H
  local px = player.x + player.w / 2
  local function within(x) return math.max(a.x0, math.min(a.x1 - W, x)) end
  -- the frog stands in him as an opening ends: see isHarmless
  self.close = SOFT[st] and touching(player, self.x, self.y, W, H) or self.close and touching(player, self.x, self.y, W, H)

  if st == "sleep" then
    if px < a.wake then
      self:go("wake")
      Sound.play("thud", 1.4)
      self.wall = Platform(self.door.x, self.door.y, self.door.w, self.door.h, { 255, 0, 0 })
      table.insert(solids, self.wall)
    end
  elseif st == "wake" then
    self:face(player)
    if not self.met and t > 2.1 and t - dt <= 2.1 then self:click(0.9) end
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    local apart = math.abs(px - self:middle()) - W / 2 - player.w / 2
    local way = apart > T.near and 1 or apart < T.nearest and -1 or 0
    self.x = within(self.x + self.dir * way * T.walk * dt)
    if t > T.gap + (self.mercy and T.mercy or 0) then self.mercy = false self:start(self:choose(player)) end
  elseif st == "chargeTell" then
    if self:tell(player, T.charge.tell) then self.vx = 0 self:go("charge") end
  elseif st == "charge" then
    self.vx = math.min(T.chargeSpeed / pace, math.abs(self.vx) + T.chargeAccel * dt) * self.dir
    self.x = self.x + self.vx * dt
    if math.floor(t * 14) ~= math.floor((t - dt) * 14) then self:dust(self:middle() - self.dir * 40, 2, 60) end
    if self.x <= a.x0 or self.x + W >= a.x1 then
      self.x, self.vx = within(self.x), 0
      self.quake, self.after = 0.22, nil -- the wall ends a chain too
      Sound.play("thud")
      self:dust(self.dir > 0 and a.x1 - 16 or a.x0 + 16, 12, 160)
      if bare then self:loosen(player) end
      self:finish(player, "dazed")
    elseif (self:middle() - self.aim) * self.dir >= T.past then self:finish(player) end
  elseif st == "tossTell" then
    if math.abs(px - self:middle()) - W / 2 > T.sidleTo and t < T.toss.tell * pace * T.aimed then self.x = within(self.x + self.dir * T.sidle * dt) end
    if self:tell(player, T.toss.tell) then self:go("toss") end
  elseif st == "toss" then
    if t > T.tossTime then self:finish(player) end
  elseif st == "hopTell" then
    if self:tell(player, T.hop.tell) then
      self:click(1.4)
      self.fromX, self.goal = self.x, within(self.aim + self.dir * T.hopPast - W / 2)
      self:go("hop")
    end
  elseif st == "hop" then
    local u = math.min(1, t / (T.hopTime * pace))
    self.x = self.fromX + (self.goal - self.fromX) * u
    self.y = ground - 4 * T.hopHigh * u * (1 - u)
    if u >= 1 then
      self.y, self.goal, self.quake = ground, nil, 0.08
      Sound.play("thud", 1.3)
      self:dust(self:middle(), 8, 120)
      self:finish(player)
    end
  elseif st == "open" or st == "dazed" then
    self.vx = self.vx > 0 and math.max(0, self.vx - T.brake * dt) or math.min(0, self.vx + T.brake * dt)
    self.x = within(self.x + self.vx * dt)
    if t > self:openFor() then self.vx = 0 self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.x = math.max(a.x0, math.min(a.x1 - W, self.x + self.vx * dt))
    self.y = math.min(ground, self.y + self.vy * dt)
    self.spin = math.min(1, t / T.flipTime)
    if t > T.flipTime and self.y >= ground then
      self.spin = 0
      self.quake = 0.08
      Sound.play("thud", 1.3)
      self:dust(self:middle(), 8, 120)
      if self:beaten() then self:go("dying") else self:go("back") self:loosenLight(player) end
    end
  elseif st == "back" then
    if t > T.broken then self:start("slam") self.after = nil self:go("bent") end
  elseif st == "bent" or st == "coil" then
    if st == "coil" then self:face(player) end
    if t > T.coilTime * pace then self:click() self:dust(self:middle(), 10, 140) self:go("rise") end
  elseif st == "rise" then
    self.y = self.y - T.riseSpeed / pace * dt
    if self.y + H <= T.top then self.y = T.top - H self:go("hang") end
  elseif st == "hang" then
    local left = T.hang * pace - t
    if left > T.lock * pace then
      local want = math.max(a.x0, math.min(a.x1 - W, px - W / 2))
      local step = T.track / pace * dt
      self.x = self.x + math.max(-step, math.min(step, want - self.x))
      self:face(player)
    elseif bare and not self.darted then
      -- the second click: he throws himself sideways
      self.darted = true
      self:click(1.25)
      self.goal = math.max(a.x0, math.min(a.x1 - W, px + player.vx * 0.12 - W / 2))
    end
    if self.darted and self.goal then
      local step = T.dart * dt
      self.x = self.x + math.max(-step, math.min(step, self.goal - self.x))
    end
    if left <= 0 then self.goal = nil self:go("slam") end
  elseif st == "slam" then
    self.y = self.y + T.slamSpeed / pace * dt
    if self.y >= ground then
      self.y = ground
      self.quake = 0.28
      Sound.play("thud", 0.85)
      self:dust(self:middle(), 18, 260)
      if bare then self:loosen(player) end
      self:finish(player)
    end
  elseif st == "dying" then
    -- three clicks, each weaker, and then no more
    for i, at in ipairs({ 1.0, 2.1, 3.4 }) do
      if t >= at and t - dt < at then
        self:click(1 - i * 0.12)
        self.vy = ({ -330, -170, 0 })[i]
      end
    end
    self.vy = self.vy + T.gravity * 0.6 * dt
    self.y = math.min(ground, self.y + self.vy * dt)
    if t > 5 then self.y = ground self:go("dead") self.justDied = true end
  end

  self:updateLight(dt, player)
  for _, c in ipairs(self.cages) do
    c.t = c.t + dt
    if c.state == "shake" and c.t > T.cageWarn then c.state, c.vy = "fall", 0
    elseif c.state == "fall" then
      c.vy = math.min(700, c.vy + T.cageFall * dt)
      c.y = c.y + c.vy * dt
      if c.y >= a.floor then c.y = a.floor self:free(c) end
    end
  end

  self.shut = math.max(0, math.min(1, self.shut + ((self.wall and not self.opening) and 2.5 or -1) * dt))
  if self.opening and self.wall and self.shut == 0 then
    for i, s in ipairs(solids) do if s == self.wall then table.remove(solids, i) break end end
    self.wall = nil
  end
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t = b.t + dt
    b.vy = b.vy + (b.grey and 120 or 1100) * dt
    b.x, b.y = b.x + b.vx * dt, b.y + b.vy * dt
    if b.bark and b.y > a.floor - 6 then b.y, b.vy, b.vx, b.spin = a.floor - 6, -b.vy * 0.3, b.vx * 0.5, b.spin * 0.4 end
    if b.t > b.life then table.remove(self.bits, i) end
  end
  for i = #self.rings, 1, -1 do
    self.rings[i].t = self.rings[i].t + dt
    if self.rings[i].t > 0.35 then table.remove(self.rings, i) end
  end
  for i = #self.freed, 1, -1 do -- up and out through the opening
    local f = self.freed[i]
    f.t = f.t + dt
    local pull = math.min(1, f.t / 2.5)
    f.x = f.x + (math.sin(f.t * 2.2 + f.seed) * 40 + (a.exit - f.x) * 0.9 * pull) * dt
    f.y = f.y - (14 + 95 * pull) * dt
    if f.y < -20 then table.remove(self.freed, i) end
  end
end

-- falling cages hurt too: says whether one touches the frog
function Tock:cageHits(x, y, w, h)
  for _, c in ipairs(self.cages) do
    if c.state == "fall" and x < c.x + 18 and x + w > c.x - 18 and y < c.y and y + h > c.y - 40 then return c end
  end
end

---------------------------------------------------------------- drawing

local function wave(t, speed, n) return math.floor(t * speed) % (n or 2) end -- 0 to n - 1, over and over

function Tock:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return SLEEP
  elseif st == "wake" then
    if t < 0.5 then return STAND + wave(t, 8, 4) end
    if t < 0.7 or (t > 1.7 and t < 1.85) then return CLAW end
    if t < 1.7 then return CLAW + 1 end
    return t < 2.1 and STAND or COIL
  elseif st == "gap" then return STAND + wave(t, 8, 4)
  elseif st == "chargeTell" then return BRACE + wave(t, 12)
  -- shortcut: the toss and the hop have no drawings of their own yet (tools/spriteGen/tock.js); these stand in
  elseif st == "tossTell" then return LAND
  elseif st == "toss" then return CLAW + 1
  elseif st == "hopTell" then return STAND
  elseif st == "charge" then return RUN + wave(t, self.plates == 0 and 29 or 23, 8)
  elseif st == "dazed" then return DAZED + wave(t, 5, 4)
  elseif st == "flip" then return AIR
  elseif st == "back" then return BACK + wave(t, 13, 4)
  elseif st == "bent" then return BENT
  elseif st == "coil" then return COIL
  elseif st == "open" then return self.move == "slam" and t < 0.4 and LAND or DAZED + wave(t, 5, 4)
  elseif st == "dying" then
    if t < 0.55 or (t > 1.35 and t < 1.7) then return BACK + wave(t, 9, 4) end
    if (t < 1.0) or (t > 1.7 and t < 2.1) or (t > 2.8 and t < 3.4) then return BENT end
    if t > 2.1 and t < 2.8 then return BACK + wave(t, 4, 4) end
    return DEAD
  elseif st == "dead" then return DEAD end
  return AIR -- hop, rise, hang, slam
end

local ON_BACK = { [BACK] = true, [BACK + 1] = true, [BACK + 2] = true, [BACK + 3] = true, [BENT] = true, [DEAD] = true }

function Tock:drawDoor()
  if self.shut > 0 then Decor.roots(self.door, self.shut) end
end

function Tock:draw()
  local lg = love.graphics
  local a = self.arena
  self:drawDoor()
  for _, c in ipairs(self.cages) do
    if c.state ~= "gone" then
      local sway = c.state == "shake" and math.floor(math.sin(c.t * 55) * 2) * S or 0
      lg.setColor(1, 1, 1)
      Decor.cage(c.x + sway, c.y - 48, c.x, c.state ~= "fall" and c.top)
    end
  end
  -- where he will come down
  if self.state == "rise" or self.state == "hang" or self.state == "slam" then
    local high = (a.floor - self.y - H) / a.floor
    lg.setColor(0, 0, 0, 0.6 - 0.35 * high)
    lg.ellipse("fill", self:middle(), a.floor - 1, 62 - 22 * high, 5)
  end
  for _, b in ipairs(self.bits) do
    local fade = math.min(1, (b.life - b.t) / 0.4)
    if b.bark then
      lg.setColor(1, 1, 1, fade)
      lg.draw(barkImg, b.x, b.y, b.rot + b.spin * b.t, S, S, 11, 5)
    else
      lg.setColor(0.6, 0.5, 0.38, 0.6 * fade)
      lg.rectangle("fill", math.floor(b.x / S) * S, math.floor(b.y / S) * S, b.size, b.size)
    end
  end
  lg.setColor(1, 1, 1)
  self:drawBody()
end

function Tock:drawBody()
  local pose = self:pose()
  local x, y = math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5)
  local face, rot = self.dir, 0
  if ON_BACK[pose] then face = -face end -- turned over, his head lies the other way in the sheet
  if self.state == "flip" then rot = -self.dir * math.pi * self.spin
  elseif self.state == "rise" then rot = self.dir * self.t * 26
  elseif self.state == "slam" then rot = self.dir * 0.35
  elseif self.state == "bent" or self.state == "coil" then x = x + (wave(self.t, 30) * 2 - 1) * math.floor(self.t / T.coilTime * 2.5)
  elseif self.state == "toss" then rot = -self.dir * 0.45
  elseif self.state == "hopTell" then rot = -self.dir * 0.3 * math.min(1, self.t * 4)
  elseif self.state == "chargeTell" then x = x - self.dir * math.floor(math.min(1, self.t * 2) * 8)
  end
  love.graphics.draw(sheet, quads[self.plates][pose], x, y - BODY, rot, face, 1, FOOT_X, FOOT_Y - BODY)
end

-- cages, freed lights and the ring of a click, drawn after the lighting (additively)
function Tock:drawGlow(lighting, ox, oy)
  local lg = love.graphics
  for _, c in ipairs(self.cages) do
    if c.state ~= "gone" then
      for i = 1, 4 do
        local t = c.t * 1.4 + i * 1.7
        lighting:glowAt(c.x + math.sin(t) * 9 + ox, c.y - 24 + math.cos(t * 1.3) * 11 + oy, 8, 0.75, 1, 0.35, 0.5 + 0.3 * math.sin(t * 2))
      end
    end
  end
  for _, f in ipairs(self.freed) do
    local a = math.min(1, f.t * 3) * (0.75 + 0.25 * math.sin(f.t * 7 + f.seed))
    lighting:glowAt(f.x + ox, f.y + oy, 13, 0.75, 1, 0.4, 0.8 * a)
    lighting:glowAt(f.x + ox, f.y + oy, 4, 1, 1, 0.8, a)
  end
  if self.light then
    local l = self.light
    lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 26, 0.75, 1, 0.4, 0.8)
    lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 9, 1, 1, 0.8, 1)
  end
  for _, r in ipairs(self.rings) do
    local u = r.t / 0.35
    lg.setColor(1, 0.95, 0.75, 0.5 * (1 - u))
    lg.setLineWidth(3) lg.circle("line", r.x + ox, r.y + oy, 24 + 90 * u) lg.setLineWidth(1)
  end
  if self.state == "dazed" then -- specks circling his head
    for i = 1, 3 do
      local t = self.t * 5 + i * 2.1
      lighting:glowAt(self:middle() + self.dir * 52 + math.cos(t) * 18 + ox, self.y - 12 + math.sin(t) * 5 + oy, 6, 1, 0.9, 0.5, 0.8)
    end
  end
end

-- the light his arena gets from the cages and the freed lights
function Tock:addLights(list)
  for _, c in ipairs(self.cages) do
    if c.state ~= "gone" then list[#list + 1] = { x = c.x, y = c.y - 22, radius = 240, color = { 0.9, 0.95, 0.45 } } end
  end
  -- he carries a little light of his own: the one the frog is after. It leaves with him
  local glow = self.state == "dead" and 0.45 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 4, radius = 210, color = { 1.0 * glow, 0.86 * glow, 0.62 * glow } }
  for i = 1, #self.freed, 3 do
    local f = self.freed[i]
    list[#list + 1] = { x = f.x, y = f.y, radius = 120, color = { 0.6, 0.75, 0.3 } }
  end
end

function Tock:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.state == "toss" then love.graphics.rectangle("line", self:tossBox()) end
  if self.wall then self.wall:draw() end
  love.graphics.setColor(1, 1, 1)
end

return Tock

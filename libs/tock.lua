local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")

-- Tock, the Doorkeeper. A click beetle: turned on his back, he snaps himself into the air with a click. The fight is
-- designed in concept/bosses/hollow.md, on the rules all bosses share (concept/bosses/README.md).
-- He can be hurt at any time. Every 8 hits he is turned over (the break): a bark plate comes off, he lies there for a
-- while, and shakes a light loose if the frog is hurt. Then he clicks, takes wing and dives at where the frog stands.
-- His magic is what he has kept: the three keys on his ring, which he throws as light, and the tally of the days he waited,
-- which runs along the floor. With no plates left he is faster, joins his moves in twos, clicks a second time in the air,
-- and shakes the cages loose.
local Tock = Boss:extend()
Tock.gives, Tock.learn = "doubleJump", "Press jump again in the air"

local T = {
  wakeTime = 2.7, metTime = 0.7,           -- the greeting, and how long he takes once he knows you
  health = 56, breakEvery = 8, plates = 3,
  faster = 0.85,                           -- without plates, tells and attacks take this much of their time. Openings don't
  -- each move: how long its tell and its opening are, and the distances between the two bodies it starts from
  charge = { tell = 0.7, open = 0.7, from = 30, to = 1000 },
  toss = { tell = 0.7, open = 0.75, from = -200, to = 120 },
  hop = { tell = 0.6, open = 0.8, from = 30, to = 320 },
  dive = { tell = 0.5, open = 0.85, from = -200, to = 1000 },
  keys = { tell = 0.6, open = 0.9, from = 30, to = 1000 },
  toll = { tell = 0.65, open = 0.7, from = 30, to = 330 },
  walk = 120, near = 100, nearest = 45, -- between moves he walks to this far from the frog
  chargeSpeed = 440, chargeAccel = 5000, brake = 3000,
  past = 144,                              -- the middle of him stops this far behind the frog
  dazed = 1.5,                             -- when there was a wall there instead
  tossTime = 0.15, tossReach = 80, tossHigh = 110,
  sidle = 160,                             -- comes closer this fast while he winds up a toss, down to:
  sidleTo = 35,
  hopTime = 0.6, hopHigh = 130, hopPast = 180,
  climbTime = 0.75, diveTime = 0.45,       -- one curve: up and back, over the top, and down on the frog
  top = 180, back = 240,                   -- the top of it (his feet, from the top of the screen), and how far behind the frog
  track = 420,                             -- the top follows the frog this fast...
  lock = 0.62,                             -- ...and where he comes down is settled this long after taking off
  lead = 0.12,                             -- without plates he clicks again there, and dives at where the frog will be this much later
  skid = 480,
  crossTime = 1.7, crossHigh = 270, crossPast = 180, -- throwing his keys he flies over the frog, to this far behind it
  throws = { 0.3, 0.6, 0.9 },              -- when he lets go of each key
  keyAim = 0.27, keyHang = 0.45,           -- a key hangs there; where it goes is settled after keyAim
  keySpeed = 950, keyWide = 22,
  tollTime = 0.5, waveSpeed = 420, waveLife = 1, waveHigh = 34, waveWide = 44,
  flipTime = 0.4, coilTime = 0.5,
  gravity = 2300,
  cagesKept = 2,                           -- these stay up, to open when it is over
  cageWarn = 0.7, cageFall = 900,
}
Tock.T = T
Tock.CHAIN = { charge = "hop", hop = "dive", dive = "dive", toll = "hop" } -- what follows what without plates

local W, H = 104, 46                       -- his body; a little smaller than he looks
local CELL_W, CELL_H, FOOT_X, FOOT_Y, WIDE = 300, 200, 146, 168, 13
local BODY = 34                            -- the middle of his body above his feet, which he spins around
local S = 2

-- columns of the sheet (tools/spriteGen)
local STAND, SLEEP, CLAW, BRACE, RUN, DAZED, BACK, BENT, FLY, UNFOLD, SWOOP, TOSS, CROUCH, LAND, REAR, TOLL, SORRY, AIR, DEAD =
  1, 9, 11, 15, 18, 26, 30, 34, 36, 42, 44, 46, 52, 55, 57, 60, 62, 64, 65

local EYE_HIGH, EYE = 36, { chargeTell = 9, tossTell = 4, tollTell = 62 } -- his eye above his feet, and where a tell takes it
local SMEAR = 440                          -- the canvas he is smeared on: he fits in it turned any way
local sheet, quads, barkImg, smear, canvas

local function load()
  if sheet then return end
  sheet = love.graphics.newImage("sprites/enemies/tock.png")
  quads = {}
  for p = 0, T.plates do
    quads[p] = {}
    for c = 1, DEAD do
      local i = p * DEAD + c - 1
      quads[p][c] = love.graphics.newQuad(i % WIDE * CELL_W, math.floor(i / WIDE) * CELL_H, CELL_W, CELL_H, sheet:getDimensions())
    end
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
  self:resetRules()
  self.spin = 0
  self.shut = 0                            -- how far the roots have closed the door, 0..1
  self.bits, self.freed, self.rings = {}, {}, {}
  self.keys, self.waves, self.trail = {}, {}, {}
  self.unbound = false
  -- how he is drawn, easing after what he does: which way he faces (-1..1), his tilt, his squash and its speed, and how fast he goes
  self.turn, self.tilt, self.squash, self.squashV = self.dir, 0, 0, 0
  self.wasX, self.wasY, self.goX, self.goY = self.x, self.y, 0, 0
  self.cages = {}
  for i, c in ipairs(self.cageSpots) do self.cages[i] = { x = c.x, y = c.y, top = c.top, state = "hang", t = i * 1.3 } end
  self:go("sleep")
  self.wall = nil
end

function Tock:fast() return self.plates == 0 end

-- the interface the game uses for every enemy
Tock.SOFT = { sleep = true, wake = true, open = true, dazed = true, flip = true, back = true, bent = true, climb = true, keys = true, dying = true, dead = true }
Tock.ATTACK = { charge = true, toss = true, hop = true, dive = true, toll = true }
Tock.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Tock.DOWN = { flip = true, back = true }
Tock.FLYING = { climb = true, dive = true, keys = true, hop = true }
function Tock:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
local touching = Boss.touching

-- what a toss hits: from his middle to well in front of him, as high as a jump
function Tock:tossBox()
  local long = W / 2 + T.tossReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + H - T.tossHigh, long, T.tossHigh
end

function Tock:hurts(p)
  return Boss.hurts(self, p) or self.state == "toss" and touching(p, self:tossBox())
end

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

-- specks of lamplight, for drawGlow
function Tock:sparks(x, y, n, speed)
  for i = 1, n do
    local a = love.math.random() * math.pi * 2
    self.bits[#self.bits + 1] = { x = x, y = y, t = 0, life = 0.3 + love.math.random() * 0.45, spark = true, size = i % 3 == 0 and 4 or 2,
      vx = math.cos(a) * speed * love.math.random(), vy = math.sin(a) * speed * love.math.random() - 20 }
  end
end

-- he pushes off with a click
function Tock:takeOff(pitch)
  self:click(pitch)
  self:dust(self:middle(), 10, 140)
  self:sparks(self:middle(), self.y + H, 8, 160)
  self.fromX, self.fromY, self.squash = self.x, self.y, 0.3
end

function Tock:touchDown(quake, squash)
  self.quake, self.squash = quake, squash
  self:dust(self:middle(), math.floor(quake * 70), 200)
end

function Tock:turnOver(player)
  for _, k in ipairs(self.keys) do self:sparks(k.x, k.y, 6, 120) end
  self.keys, self.waves = {}, {}
  local away = self:thrown(player)
  if self.plates > 0 then
    self.plates = self.plates - 1
    Sound.play("crack")
    for i = 1, 3 do
      self.bits[#self.bits + 1] = { x = self:middle() + (i - 2) * 26, y = self.y + 6, t = 0, life = 1.6, bark = true,
        vx = (i - 2) * 120 - away * 60, vy = -380 - i * 40, rot = i, spin = 6 + i * 2 }
    end
  end
  self.vx, self.vy = away * 130, -420
  self.quake, self.squash = 0.1, -0.2
  self.goal = nil
  self:go("flip")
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

function Tock:soulAt() return self:middle(), self.y - 26 end

-- his light has been swallowed: the cages open and so does the door
function Tock:release()
  for _, c in ipairs(self.cages) do if c.state == "hang" or c.state == "shake" then self:free(c) end end
  self.opening = true
end

-- a hop needs room to land behind the frog. A charge doesn't: that is how he hits the wall
function Tock:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  local px = player.x + player.w / 2
  local land = px + (px >= self:middle() and 1 or -1) * T.hopPast
  return move ~= "hop" or land - W / 2 >= self.arena.x0 and land + W / 2 <= self.arena.x1
end

function Tock:begin(move) self:go(move == "dive" and "coil" or move .. "Tell") end

function Tock:openFor() return Boss.openFor(self) + (self.state == "dazed" and T.dazed - T[self.move].open or 0) end

local function curve(a, b, c, d, u)
  local v = 1 - u
  return v * v * v * a + 3 * v * v * u * b + 3 * v * u * u * c + u * u * u * d
end

-- takes wing for a dive. It goes toward the frog, unless there is no room behind it to come from
function Tock:climb(px)
  local a = self.arena
  local s = px >= self:middle() and 1 or -1
  local from = px - s * T.back
  if from < a.x0 + W / 2 or from > a.x1 - W / 2 then s = -s end
  self:takeOff()
  self.dir, self.mark, self.locked = s, px, false
  self.topX = px - s * T.back - W / 2
  self:go("climb")
end

local MOVES = { "charge", "toss", "hop", "toll", "keys", "dive" }
function Tock:update(solids, dt, player)
  self.t = self.t + dt
  local st, pace = self.state, self:pace()
  local t = self.t
  local bare = self:fast()
  local a = self.arena
  local ground = a.floor - H
  local px = player.x + player.w / 2
  local function within(x) return math.max(a.x0, math.min(a.x1 - W, x)) end
  -- the frog stands in him as an opening ends: see isHarmless
  self.close = self.SOFT[st] and touching(player, self.x, self.y, W, H) or self.close and touching(player, self.x, self.y, W, H)

  if st == "sleep" then
    if px < a.wake then
      self:go("wake")
      Sound.play("thud", 1.4)
      self:shutDoor(solids)
    end
  elseif st == "wake" then
    self:face(player)
    if not self.met and t > 2.1 and t - dt <= 2.1 then self:click(0.9) end
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    local apart = math.abs(px - self:middle()) - W / 2 - player.w / 2
    local way = apart > T.near and 1 or apart < T.nearest and -1 or 0
    self.sorry = self.mercy
    self.walking = way ~= 0 and not self.sorry
    if self.walking then self.x = within(self.x + self.dir * way * T.walk * dt) end
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, MOVES)) end
  elseif st == "chargeTell" then
    if self:tell(player, T.charge.tell) then self.vx = 0 self:go("charge") end
  elseif st == "charge" then
    self.vx = math.min(T.chargeSpeed / pace, math.abs(self.vx) + T.chargeAccel * dt) * self.dir
    self.x = self.x + self.vx * dt
    if math.floor(t * 14) ~= math.floor((t - dt) * 14) then self:dust(self:middle() - self.dir * 40, 2, 60) end
    if self.x <= a.x0 or self.x + W >= a.x1 then
      self.x, self.vx = within(self.x), 0
      self.quake, self.after, self.squash = 0.22, nil, 0.3 -- the wall ends a chain too
      Sound.play("thud")
      self:dust(self.dir > 0 and a.x1 - 16 or a.x0 + 16, 12, 160)
      if bare then self:loosen(player) end
      self:finish(player, "dazed")
    elseif (self:middle() - self.aim) * self.dir >= T.past then self:finish(player) end
  elseif st == "tossTell" then
    if math.abs(px - self:middle()) - W / 2 > T.sidleTo and t < T.toss.tell * pace * Boss.R.aimed then self.x = within(self.x + self.dir * T.sidle * dt) end
    if self:tell(player, T.toss.tell) then self:go("toss") end
  elseif st == "toss" then
    if t > T.tossTime then self:finish(player) end
  elseif st == "hopTell" then
    if self:tell(player, T.hop.tell) then
      self:takeOff(1.4)
      self.goal = within(self.aim + self.dir * T.hopPast - W / 2)
      self:go("hop")
    end
  elseif st == "hop" then
    local u = math.min(1, t / (T.hopTime * pace))
    self.x = self.fromX + (self.goal - self.fromX) * u
    self.y = ground - 4 * T.hopHigh * u * (1 - u)
    if u >= 1 then
      self.y, self.goal = ground, nil
      Sound.play("thud", 1.3)
      self:touchDown(0.08, -0.2)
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
      Sound.play("thud", 1.3)
      self:touchDown(0.08, -0.15)
      if self:beaten() then self:go("dying") else self:go("back") self:loosenLight(player) end
    end
  elseif st == "back" then
    if t > Boss.R.broken then self:start("dive") self.after = nil self:go("bent") end
  elseif st == "bent" or st == "coil" then
    if st == "coil" then self:face(player) end
    if t > T.coilTime * pace then
      if bare and not self.unbound then -- the last plate is gone: his light gets out
        self.unbound, self.quake = true, 0.2
        self:sparks(self:middle(), self.y + 10, 40, 420)
        for i = 1, 3 do self.rings[#self.rings + 1] = { x = self:middle(), y = self.y + H * 0.4, t = -0.09 * i, big = true } end
      end
      self:climb(px)
    end
  elseif st == "climb" then
    local q = math.min(1, t / (T.climbTime * pace))
    if t < T.lock * pace then self.mark = px
    elseif not self.locked then
      self.locked = true
      if bare then -- the second click
        self:click(1.25)
        self:sparks(self:middle(), self.y + H, 10, 200)
        self.mark = px + player.vx * T.lead
      end
    end
    local step, want = T.track / pace * dt, within(self.mark - self.dir * T.back - W / 2)
    self.topX = within(self.topX + math.max(-step, math.min(step, want - self.topX)))
    local u, high = q * (1.55 - 0.55 * q), T.top - H
    self.x = within(curve(self.fromX, self.fromX - self.dir * 40, self.topX - self.dir * 130, self.topX, u))
    self.y = curve(self.fromY, self.fromY - 190, high - 30, high, u)
    if q >= 1 then
      Sound.play("whip", 0.6)
      self.fromX, self.fromY, self.goal = self.x, self.y, within(self.mark - W / 2)
      self:go("dive")
    end
  elseif st == "dive" then
    local q = math.min(1, t / (T.diveTime * pace))
    local u = q * (0.4 + 0.6 * q)
    self.x = within(curve(self.fromX, self.fromX + self.dir * 100, self.goal - self.dir * 95, self.goal, u))
    self.y = curve(self.fromY, self.fromY + 12, ground - 115, ground, u)
    if q >= 1 then
      self.y, self.goal, self.vx = ground, nil, self.dir * T.skid
      Sound.play("thud", 0.85)
      self:touchDown(0.28, -0.32)
      self:sparks(self:middle(), a.floor - 6, 14, 300)
      if bare then self:loosen(player) end
      self:finish(player)
    end
  elseif st == "keysTell" then
    if self:tell(player, T.keys.tell) then
      self:takeOff(1.15)
      self.goal, self.let = self.x, 0
      self:go("keys")
    end
  elseif st == "keys" then
    local q = math.min(1, t / (T.crossTime * pace))
    local u = 0.6 * q + 0.4 * q * q * (3 - 2 * q)
    if q < 0.5 then -- he lands behind the frog, or before it if there is a wall
      local land = px + self.dir * T.crossPast
      if land < a.x0 + W / 2 or land > a.x1 - W / 2 then land = px - self.dir * T.crossPast end
      local step, want = 2 * T.track / pace * dt, within(land - W / 2)
      self.goal = self.goal + math.max(-step, math.min(step, want - self.goal))
    end
    self.x = within(curve(self.fromX, self.fromX - self.dir * 60, self.goal, self.goal, u))
    self.y = curve(ground, ground - T.crossHigh * 4 / 3, ground - T.crossHigh * 4 / 3, ground, u)
    local at = T.throws[self.let + 1]
    if at and t >= at * pace then
      self.let = self.let + 1
      self.keys[#self.keys + 1] = { x = self:middle(), y = self.y + H + 6, vx = self.goX * 0.4, t = 0 }
      Sound.play("tap", 1.5 + 0.25 * self.let)
    end
    if q >= 1 then
      self.y, self.goal = ground, nil
      Sound.play("thud", 1.4)
      self:touchDown(0.06, -0.15)
      self:finish(player)
    end
  elseif st == "tollTell" then
    if self:tell(player, T.toll.tell) then
      self:go("toll")
      Sound.play("thud", 1.1) self:click(0.7)
      self:touchDown(0.15, -0.2)
      for d = -1, 1, 2 do self.waves[#self.waves + 1] = { x = self:middle() + self.dir * 60, dir = d, t = 0 } end
    end
  elseif st == "toll" then
    if t > T.tollTime * pace then self:finish(player) end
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

  self:updateMagic(dt, player, pace)
  self:animate(dt)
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

  self:updateDoor(solids, dt)
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t = b.t + dt
    b.vy = b.vy + (b.spark and 60 or b.grey and 120 or 1100) * dt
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

-- his keys: each hangs where he let go of it, settles where to go, and goes there. And the marks along the floor
function Tock:updateMagic(dt, player, pace)
  local a = self.arena
  for i = #self.keys, 1, -1 do
    local k = self.keys[i]
    k.t = k.t + dt
    if not k.toX and k.t > T.keyAim * pace then k.toX, k.toY = player.x + player.w / 2, player.y + player.h / 2 end
    if k.t <= T.keyHang * pace then
      k.x, k.vx = k.x + k.vx * dt, k.vx * math.exp(-7 * dt)
    else
      if not k.dx then
        local dx, dy = k.toX - k.x, math.max(40, k.toY - k.y) -- always downward, so that it ends at the floor
        local d = math.sqrt(dx * dx + dy * dy)
        k.dx, k.dy = dx / d, dy / d
        Sound.play("whip", 1.5)
      end
      k.x, k.y = k.x + k.dx * T.keySpeed / pace * dt, k.y + k.dy * T.keySpeed / pace * dt
      if k.y > a.floor - 8 or k.x < a.x0 or k.x > a.x1 then
        self:sparks(k.x, math.min(k.y, a.floor - 8), 14, 260)
        self.rings[#self.rings + 1] = { x = k.x, y = math.min(k.y, a.floor - 4), t = 0, small = true }
        Sound.play("tap", 1.1)
        table.remove(self.keys, i)
      end
    end
  end
  for i = #self.waves, 1, -1 do
    local w = self.waves[i]
    w.t, w.x = w.t + dt, w.x + w.dir * T.waveSpeed / pace * dt
    if w.t > T.waveLife or w.x < a.x0 or w.x > a.x1 then table.remove(self.waves, i) end
  end
end

-- his keys, the marks and falling cages hurt too: says what touches the frog
function Tock:cageHits(x, y, w, h)
  for _, c in ipairs(self.cages) do
    if c.state == "fall" and x < c.x + 18 and x + w > c.x - 18 and y < c.y and y + h > c.y - 40 then return c end
  end
  local box, r = { x = x, y = y, w = w, h = h }, T.keyWide / 2
  for _, k in ipairs(self.keys) do if k.dx and touching(box, k.x - r, k.y - r, 2 * r, 2 * r) then return k end end
  for _, v in ipairs(self.waves) do
    if touching(box, v.x - T.waveWide / 2, self.arena.floor - T.waveHigh, T.waveWide, T.waveHigh) then return v end
  end
end

-- nothing about him changes at once: he turns, tilts and springs back into shape
function Tock:animate(dt)
  local st, d = self.state, self.dir
  self.goX, self.goY = (self.x - self.wasX) / dt, (self.y - self.wasY) / dt
  self.wasX, self.wasY = self.x, self.y
  local want = 0
  if self.FLYING[st] then -- nose along the way he goes
    want = math.max(-0.75, math.min(0.85, math.atan2(self.goY, math.max(160, self.goX * d)))) * (st == "hop" and 0.5 or 0.85)
    -- he lifts his nose before he lands
    if want > 0 then want = want * (st == "keys" and 0.35 or math.min(1, (self.arena.floor - H - self.y) / 110)) end
  elseif st == "toss" then want = -0.22
  elseif st == "charge" then want = 0.05
  elseif st == "chargeTell" then want = 0.07
  elseif st == "hopTell" or st == "coil" then want = -0.14 end
  self.tilt = self.tilt + (want - self.tilt) * (1 - math.exp(-(st == "dive" and 26 or 16) * dt))
  if self.DOWN[st] or st == "bent" or st == "dying" or st == "dead" then self.turn, self.tilt = d, 0
  else self.turn = math.max(-1, math.min(1, self.turn + d * 15 * dt)) end
  self.squashV = self.squashV + (-520 * self.squash - 24 * self.squashV) * dt
  self.squash = self.squash + self.squashV * dt
  -- the light he leaves in the air
  if self.FLYING[st] then
    table.insert(self.trail, 1, { x = self:middle() - d * 30, y = self.y + 10, t = 0 })
    if math.floor(self.t * 30) ~= math.floor((self.t - dt) * 30) then self:sparks(self:middle() - d * 40, self.y + 20, 1, 60) end
  elseif self.unbound and self:isSolidToPlayer() and love.math.random() < dt * 9 then self:sparks(self:middle() + (love.math.random() - 0.5) * W, self.y + 6, 1, 40) end
  for i = #self.trail, 1, -1 do
    self.trail[i].t = self.trail[i].t + dt
    if self.trail[i].t > 0.32 then table.remove(self.trail, i) end
  end
end

---------------------------------------------------------------- drawing

local function wave(t, speed, n) return math.floor(t * speed) % (n or 2) end -- 0 to n - 1, over and over

-- from the first of n frames to the last over that many seconds, and stays there
local function through(t, time, n) return math.min(n - 1, math.floor(t / time * n)) end

function Tock:pose()
  local st, t, pace = self.state, self.t, self:pace()
  if st == "sleep" then return SLEEP + wave(t, 0.7)
  elseif st == "wake" then
    if t < 0.5 then return STAND + wave(t, 10, 8) end
    if t < 0.8 then return CLAW + through(t - 0.5, 0.3, 3) end
    if t < 1.55 then return CLAW + 2 + wave(t, 7) end
    if t < 1.8 then return CLAW + 2 - through(t - 1.55, 0.25, 3) end
    return CROUCH + through(t - 1.8, 0.3, 3)
  elseif st == "gap" then
    if self.sorry then return SORRY + wave(t, 4) end -- he has hurt somebody he may know
    return self.walking and RUN + wave(t, 13, 8) or STAND + wave(t, 10, 8)
  elseif st == "chargeTell" then return BRACE + through(t, 0.3, 3)
  elseif st == "charge" then return RUN + wave(t, self.plates == 0 and 32 or 26, 8)
  elseif st == "tossTell" then return TOSS + through(t, 0.3, 3)
  elseif st == "toss" then return TOSS + 3 + through(t, T.tossTime, 3)
  elseif st == "hopTell" or st == "coil" then return CROUCH + through(t, 0.3, 3)
  elseif st == "keysTell" then return t < 0.35 and CLAW + through(t, 0.3, 3) or UNFOLD + through(t - 0.35, T.keys.tell * pace - 0.35, 2)
  elseif st == "tollTell" then return REAR + through(t, 0.35, 3)
  elseif st == "toll" then return TOLL + through(t, 0.12, 2)
  elseif st == "climb" or st == "keys" or st == "hop" then
    if t < 0.07 then return UNFOLD + through(t, 0.07, 2) end
    return FLY + wave(t, 45, 6)
  elseif st == "dive" then return SWOOP + wave(t, 30)
  elseif st == "dazed" then return DAZED + wave(t, 5, 4)
  elseif st == "back" then return BACK + wave(t, 13, 4)
  elseif st == "bent" then return BENT + through(t, 0.25, 2)
  elseif st == "open" then
    if self.FLYING[self.move] then -- folds his wings away
      if t < 0.1 then return UNFOLD + 1 - through(t, 0.1, 2) end
      if t < 0.35 then return LAND + through(t - 0.1, 0.25, 2) end
    end
    return DAZED + wave(t, 5, 4)
  elseif st == "dying" then
    if t < 0.55 or (t > 1.35 and t < 1.7) then return BACK + wave(t, 9, 4) end
    if (t < 1.0) or (t > 1.7 and t < 2.1) or (t > 2.8 and t < 3.4) then return BENT + 1 end
    if t > 2.1 and t < 2.8 then return BACK + wave(t, 4, 4) end
    return DEAD
  elseif st == "dead" then return DEAD end
  return AIR -- flip
end

local ON_BACK = { [BACK] = true, [BACK + 1] = true, [BACK + 2] = true, [BACK + 3] = true, [BENT] = true, [BENT + 1] = true, [DEAD] = true }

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
  if self.FLYING[self.state] then
    local high = (a.floor - self.y - H) / a.floor
    lg.setColor(0, 0, 0, 0.6 - 0.35 * high)
    lg.ellipse("fill", self:middle(), a.floor - 1, 62 - 22 * high, 5)
  end
  for _, b in ipairs(self.bits) do
    local fade = math.min(1, (b.life - b.t) / 0.4)
    if b.spark then -- see drawGlow
    elseif b.bark then
      lg.setColor(1, 1, 1, fade)
      lg.draw(barkImg, b.x, b.y, b.rot + b.spin * b.t, S, S, 11, 5)
    else
      lg.setColor(0.6, 0.5, 0.38, 0.6 * fade)
      lg.rectangle("fill", math.floor(b.x / S) * S, math.floor(b.y / S) * S, b.size, b.size)
    end
  end
  lg.setColor(1, 1, 1)
  local speed = math.sqrt(self.goX ^ 2 + self.goY ^ 2)
  local long = self.ATTACK[self.state] or self.FLYING[self.state]
  long = long and math.min(46, (speed - 240) * 0.05) or 0
  if long > 3 then self:drawSmeared(self.goX / speed * long, self.goY / speed * long) else self:drawBody() end
end

-- drags him out behind himself, in rough strokes as a brush would: dx, dy is how far he is ahead of the end of it
function Tock:drawSmeared(dx, dy)
  local lg = love.graphics
  smear = smear or lg.newShader([[
    extern vec2 go; // in pixels of the canvas
    extern number size, seed;
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
      vec4 own = Texel(tex, uv);
      vec2 d = normalize(go);
      number stroke = floor(dot(uv * size, vec2(-d.y, d.x)) / 3.0);
      number reach = 0.3 + 0.7 * fract(sin(stroke * 12.9898 + seed) * 43758.5453);
      vec4 behind = vec4(0.0);
      for (int i = 1; i <= 16; i++) {
        number f = float(i) / 16.0;
        vec4 c = Texel(tex, uv + go / size * f * reach);
        if (c.a > 0.6) {
          behind = vec4(mix(c.rgb, vec3(0.95, 0.72, 0.38), 0.15 + 0.35 * f), 1.0) * (1.0 - 0.75 * f);
          break;
        }
      }
      return (own + behind * (1.0 - own.a)) * color;
    }
  ]])
  canvas = canvas or lg.newCanvas(SMEAR, SMEAR)
  local x, y = math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY
  lg.push("all")
  lg.setCanvas(canvas)
  lg.clear(0, 0, 0, 0)
  lg.origin()
  lg.translate(SMEAR / 2 - x, SMEAR / 2 - y)
  self:drawBody()
  lg.pop()
  lg.push("all")
  lg.setBlendMode("alpha", "premultiplied")
  smear:send("go", { dx, dy })
  smear:send("size", SMEAR)
  smear:send("seed", math.floor(self.t * 20) % 7)
  lg.setShader(smear)
  lg.draw(canvas, x - SMEAR / 2, y - SMEAR / 2)
  lg.pop()
end

function Tock:drawBody()
  local pose, st = self:pose(), self.state
  local x, y = math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5)
  local face, rot = self.turn, self.dir * self.tilt
  face = (face < 0 and -1 or 1) * math.max(0.3, math.abs(face))
  if ON_BACK[pose] then face = -face end -- turned over, his head lies the other way in the sheet
  if st == "flip" then rot = -self.dir * math.pi * self.spin
  elseif st == "bent" or st == "coil" then x = x + (wave(self.t, 30) * 2 - 1) * math.floor(self.t / T.coilTime * 2.5)
  elseif st == "chargeTell" then x = x - self.dir * math.floor(math.min(1, self.t * 2.5) ^ 0.5 * 12)
  end
  local sx, sy = 1 - self.squash * 0.6, 1 + self.squash
  if self.FLYING[st] then sx, sy = 1 + math.abs(self.squash) * 0.5 + (st == "dive" and 0.12 or 0), 1 - math.abs(self.squash) * 0.3 - (st == "dive" and 0.08 or 0) end -- long, the way he goes
  local middle = self.y + H < self.arena.floor - 1 and BODY or BODY * sy -- on the ground his feet stay there
  love.graphics.draw(sheet, quads[self.plates][pose], x, y - middle, rot, face * sx, sy, FOOT_X, FOOT_Y - BODY)
end

-- a seal of his: a ring with the days he waited scratched around it, four strokes and one across. flat: how round it is
local function seal(x, y, r, turn, a, flat)
  local lg = love.graphics
  flat = flat or 1
  lg.setColor(1, 0.8, 0.4, a)
  lg.setLineWidth(2)
  lg.ellipse("line", x, y, r, r * flat)
  lg.setLineWidth(1)
  lg.ellipse("line", x, y, r * 0.72, r * 0.72 * flat)
  lg.setLineWidth(2)
  local n = math.max(3, math.floor(r / 9))
  for g = 0, n - 1 do
    local from = turn + g * 2 * math.pi / n
    local wide = math.pi / n * 1.2
    for i = 0, 3 do
      local c, s = math.cos(from + wide * i / 3), math.sin(from + wide * i / 3) * flat
      lg.line(x + c * r * 0.77, y + s * r * 0.77, x + c * r * 0.95, y + s * r * 0.95)
    end
    local b, e = from - wide * 0.15, from + wide * 1.15
    lg.line(x + math.cos(b) * r * 0.8, y + math.sin(b) * r * 0.8 * flat, x + math.cos(e) * r * 0.92, y + math.sin(e) * r * 0.92 * flat)
  end
  lg.setLineWidth(1)
end

function Tock:drawMagic(lighting, ox, oy)
  local lg, st, t, pace, a = love.graphics, self.state, self.t, self:pace(), self.arena
  local mx, my, d = self:middle() + ox, self.y + oy, self.dir
  for i = 1, #self.trail - 1 do -- the ribbon behind his wings
    local p, q = self.trail[i], self.trail[i + 1]
    local k = 1 - p.t / 0.32
    lg.setLineWidth(1 + 9 * k)
    lg.setColor(1, 0.66, 0.25, 0.32 * k * k)
    lg.line(p.x + ox, p.y + oy, q.x + ox, q.y + oy)
  end
  lg.setLineWidth(1)
  if st == "climb" or st == "dive" then -- where he will come down
    local k = st == "dive" and 1 or math.min(1, t / (T.lock * pace))
    local since = self.locked and (st == "dive" and 1 or t / pace - T.lock) or 0
    seal(self.mark + ox, a.floor - 2 + oy, 92 - 34 * k, self.locked and 0.4 or t * 3, self.locked and 0.6 + 0.4 * math.max(0, 1 - since * 6) or 0.15 + 0.25 * k, 0.2)
  elseif st == "keysTell" or st == "tollTell" then
    local k = math.min(1, t / (T[self.move].tell * pace))
    seal(mx, my + 14, 40 + 50 * k ^ 0.5, t * 2.4 * d, 0.55 * k)
    for i = 1, 7 do -- light drawn in out of the air
      local far = 1 - (t * 1.7 + i * 0.37) % 1
      local w = i * 2.4 + t
      lighting:glowAt(mx + math.cos(w) * 130 * far, my + 14 + math.sin(w) * 80 * far, 7, 1, 0.8, 0.4, (1 - far) * k)
    end
  elseif st == "toll" then seal(mx + d * 60, a.floor - 2 + oy, 50 + 160 * t, t, math.max(0, 0.8 - t * 1.7), 0.2)
  end
  -- his eye warns: amber for his body, and white hot for his magic
  local tell = st:sub(-4) == "Tell" or st == "coil"
  if tell or self.unbound and st ~= "dead" and st ~= "dying" and not self.DOWN[st] and st ~= "bent" then
    local k = tell and math.min(1, t * 3) or 0.35
    local magic = st == "keysTell" or st == "tollTell"
    local up = EYE_HIGH + ((EYE[st] or EYE_HIGH) - EYE_HIGH) * math.min(1, t / 0.3) -- he lowers his head, or rears up
    lighting:glowAt(mx + d * (st == "chargeTell" and 55 or 65), my + H - up, 22, 1, magic and 0.9 or 0.6, magic and 0.6 or 0.2, 0.7 * k)
    lighting:glowAt(mx + d * (st == "chargeTell" and 55 or 65), my + H - up, 7, 1, 1, 0.8, k)
  end
  for _, k in ipairs(self.keys) do
    local x, y, u = k.x + ox, k.y + oy, math.min(1, k.t / (T.keyHang * pace))
    if k.dx then
      for i = 0, 9 do lighting:glowAt(x - k.dx * i * 9, y - k.dy * i * 9, 20 - 1.7 * i, 1, 0.72 - 0.03 * i, 0.3, 0.8 - 0.075 * i) end
    else
      seal(x, y, 34 - 12 * u, k.t * 5, 0.25 + 0.5 * u)
      if k.toX then -- the way it will go
        lg.setColor(1, 0.8, 0.4, 0.75)
        for i = 0.12, 0.95, 0.07 do lg.rectangle("fill", x + (k.toX - k.x) * i - 1, y + (k.toY - k.y) * i - 1, 3, 3) end
      end
    end
    lighting:glowAt(x, y, 26, 1, 0.62, 0.22, 0.7)
    lg.push()
    lg.translate(math.floor(x), math.floor(y))
    lg.rotate(k.dx and math.atan2(k.dy, k.dx) - math.pi / 2 or k.t * 9 * (1 - u))
    lg.setColor(1, 0.85, 0.5, 1)
    lg.circle("line", 0, -9, 4) lg.rectangle("fill", -1, -5, 3, 14) lg.rectangle("fill", 2, 4, 4, 2) lg.rectangle("fill", 2, 8, 5, 2)
    lg.pop()
  end
  for _, w in ipairs(self.waves) do -- the days, scratched up out of the floor one after another
    local out = math.min(1, (T.waveLife - w.t) / 0.15, w.t / 0.05)
    for i = -1, 8 do
      local k = i < 1 and 1 or (1 - i / 9) ^ 1.5
      local at = math.floor((w.x - w.dir * i * 9) / 9) * 9
      local high = (T.waveHigh + 6 + 6 * math.sin(at * 1.7)) * k * out
      if at > a.x0 and at < a.x1 then
        lg.setColor(1, 0.78, 0.36, 0.95 * k * out)
        lg.rectangle("fill", at + ox, a.floor - high + oy, 3, high)
        if at / 9 % 5 == 0 and i > -1 then lg.setLineWidth(3) lg.line(at - 14 + ox, a.floor - high * 0.3 + oy, at + 32 + ox, a.floor - high * 0.75 + oy) lg.setLineWidth(1) end
      end
    end
    lighting:glowAt(w.x + ox, a.floor - 12 + oy, 48, 1, 0.62, 0.22, 0.6 * out)
  end
  for _, b in ipairs(self.bits) do
    if b.spark then
      local k = 1 - b.t / b.life
      lg.setColor(1, 0.8, 0.4, k)
      lg.rectangle("fill", math.floor((b.x + ox) / S) * S, math.floor((b.y + oy) / S) * S, b.size, b.size)
      if b.size > 2 then lighting:glowAt(b.x + ox, b.y + oy, 10, 1, 0.65, 0.25, 0.5 * k) end
    end
  end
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
  self:drawMagic(lighting, ox, oy)
  self:drawLight(lighting, ox, oy)
  for _, r in ipairs(self.rings) do
    local u = r.t / 0.35
    if u >= 0 then
      lg.setColor(1, 0.95, 0.75, 0.5 * (1 - u))
      lg.setLineWidth(3) lg.circle("line", r.x + ox, r.y + oy, r.big and 24 + 300 * u or r.small and 6 + 30 * u or 24 + 90 * u) lg.setLineWidth(1)
    end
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
  for _, k in ipairs(self.keys) do list[#list + 1] = { x = k.x, y = k.y, radius = 130, color = { 0.9, 0.6, 0.25 } } end
  for _, w in ipairs(self.waves) do list[#list + 1] = { x = w.x, y = self.arena.floor - 16, radius = 120, color = { 0.9, 0.58, 0.24 } } end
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

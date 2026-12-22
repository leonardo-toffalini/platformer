local Boss = require("libs.boss")
local Sound = require("libs.sound")

-- Hush, the Cradlekeeper: a bagworm who ties stray souls into cradles. The fight is designed in concept/bosses/cradlewood.md,
-- on the rules all bosses share (libs/boss.lua). Her tell is silence: she hums, and stops as an attack begins.
-- A break takes a layer off her bag. After the third she is out of it: half as big, faster, on the floor and the roof,
-- and she joins her moves. The first low crossing after each of those breaks tears a hole in the floor.
-- The last blow isn't one: she hangs on the wall with one cradle, and the fight ends when the frog unties it.
local Hush = Boss:extend()
Hush.gives, Hush.learn = "wall", "Hold toward a wall to cling, and jump off it"

local T = {
  wakeTime = 2.4, metTime = 0.7,        -- the greeting, and how long she takes once she knows you
  health = 48, breakEvery = 6, layers = 3,
  faster = 0.85,                        -- without the bag, tells and attacks take this much of their time
  crossing = { tell = 0.6, open = 1.25, from = -300, to = 1000 }, -- high, then low, with a tell each
  haul = { tell = 0.65, open = 0.8, from = 20, to = 1000 },
  swing = { tell = 1.0, open = 1.25, from = -300, to = 1000 },
  claws = { tell = 0.65, open = 0.55, from = -300, to = 130 },
  scuttle = { tell = 0.6, open = 0.6, from = 20, to = 500 },
  letgo = { tell = 0.65, open = 1.0, from = -300, to = 1000 },
  walk = 110, near = 120,               -- between moves she comes this close
  drawBack = 260, slack = 170,          -- winding up a dash she backs off this fast, until this far from the frog
  climb = 1000, arch = 110,              -- on her way to where a move starts: how fast, and how far up she goes
  crossSpeed = 560, high = 90,          -- how far over the floor a high crossing is
  sink = 200,                           -- a low one starts as high, and is down on the floor after this far
  least = 300,                          -- and it goes on at least this far
  haulSpeed = 700, scuttleSpeed = 520,
  past = 60,                            -- she stops with this much floor between her and where the frog was
  thread = 448, angle = math.rad(50), beat = 0.8, -- the swing: her thread, how far out, and from one side to the other
  clawTime = 0.2, clawReach = 80, clawHigh = 130,
  room = 110,
  sidle = 160, sidleTo = 35,            -- comes closer while she winds up the claws
  track = 420, dropSpeed = 900,         -- on the roof, before she lets go
  gravity = 2300,
  tearWarn = 0.7, hole = 96, holesAt = { 160, 368, 576 }, deep = 40, -- the holes, from the left wall
  watch = 2.6,                          -- how long she looks after the last light
}
Hush.T = T
Hush.CHAIN = { crossing = "scuttle", haul = "haul" }
local BAG, BARE = { "crossing", "haul", "swing", "claws" }, { "crossing", "haul", "swing", "claws", "scuttle", "letgo" }

-- her body, a little smaller than she looks: upright, crossing or lying, hauling, falling. In the bag and without it
local UP, FLAT, LOW, BALL = { { 100, 180 }, { 56, 108 } }, { { 180, 76 }, { 130, 46 } }, { { 200, 52 }, { 130, 46 } }, { { 110, 80 }, { 110, 80 } }
local TOP = 32 -- the roof

Hush.SOFT = { sleep = true, wake = true, way = true, open = true, flip = true, back = true, hold = true, watch = true, last = true, dead = true }
Hush.ATTACK = { high = true, low = true, haul = true, swing = true, claws = true, scuttle = true, letgo = true }
Hush.UNHURT = { sleep = true, wake = true, hold = true, watch = true, last = true, dead = true }
Hush.DOWN = { flip = true, back = true }

local sheet, quads
local CELL_W, CELL_H = 420, 440
local SHH, REACH, SPENT, ROCK, CRAWL, CLING, HOLD = 1, 2, 3, 4, 1, 2, 3 -- columns (tools/hushGen)

local function load()
  if sheet then return end
  sheet = love.graphics.newImage("sprites/cradlewood/hush.png")
  sheet:setFilter("linear", "linear") -- drawn smaller than it is
  quads = {}
  for r = 1, 4 do
    quads[r] = {}
    for c = 1, 4 do quads[r][c] = love.graphics.newQuad((c - 1) * CELL_W, (r - 1) * CELL_H, CELL_W, CELL_H, sheet:getDimensions()) end
  end
end

-- cradles: those of the pane (libs/cradle.lua). The first is the one she holds at the end
function Hush:new(home, _, door, arena, cradles)
  load()
  self.home, self.door, self.arena, self.cradles = home, door, arena, cradles
  for _, c in ipairs(cradles) do c.home = c.home or { cx = c.cx, tiedY = c.tiedY } end -- the end moves one
  self:reset()
end

function Hush:reset()
  self:resetRules()
  self.layers, self.over = T.layers, false
  self.dir, self.vx, self.vy = 1, 0, 0
  self.cx, self.by = self.home.x, self.home.y - 110
  self.shut, self.wall, self.opening = 0, nil, false
  self.bits, self.holes, self.tears = {}, {}, 0
  for i in ipairs(self.cradles) do self:tie(i) end
  self:shape(UP)
  self:go("sleep")
end

local QUIET = { sleep = true, dead = true } -- her pane's own humming then (main.lua)
function Hush:go(state)
  Boss.go(self, state)
  if not QUIET[state] then Sound.hum((self.ATTACK[state] or state:find("Tell")) and 0 or self.over and 0.2 or 0.5) end
end

function Hush:fast() return self.layers == 0 end
function Hush:beaten() return self.over end
function Hush:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end

-- a chain leaves the frog no opening to get clear of her in, so her body doesn't hurt while she winds up the second move
function Hush:isHarmless() return Boss.isHarmless(self) or self.chained and self.state:find("Tell") ~= nil end

function Hush:place() self.x, self.y = self.cx - self.w / 2, self.by - self.h end
function Hush:shape(s)
  self.flat = s ~= UP
  self.w, self.h = unpack(s[self.layers == 0 and 2 or 1])
  self:place()
end

function Hush:tie(i)
  local c = self.cradles[i]
  c.cx, c.tiedY = c.home.cx, c.home.tiedY
  c.solid.x = c.cx - c.solid.w / 2
  c:reset()
end

-- what a claw hits: from the middle of her to well in front
function Hush:clawBox()
  local long = self.w / 2 + T.clawReach
  return self.dir > 0 and self.cx or self.cx - long, self.by - T.clawHigh, long, T.clawHigh
end
function Hush:hurts(p) return Boss.hurts(self, p) or self.state == "claws" and Boss.touching(p, self:clawBox()) end

function Hush:hit(player)
  local what = Boss.hit(self, player)
  if self.hp <= 0 and not self.over then self.hp, self.over = 1, true end -- not a last blow: nothing in the game takes it for one
  return what
end

function Hush:turnOver(player)
  local layer = self.layers > 0
  self.layers = self.hp <= 0 and 0 or math.max(0, self.layers - 1)
  if layer then
    self.tears = self.tears + 1
    Sound.play("crack", 0.8)
    for i = 1, 14 do
      self.bits[i] = { x = self.cx + (i - 7.5) * 8, y = self.y + self.h * 0.4, t = 0, life = 1.4, rot = i, spin = 5 + i % 4, len = 18 + i % 5 * 5,
        vx = (i - 7.5) * 34, vy = -260 - 40 * (i % 5) }
    end
  end
  self.vx, self.vy, self.quake = self:thrown(player) * 90, -260, 0.1
  self:shape(FLAT)
  self:go("flip")
end

---------------------------------------------------------------- the floor and the cradles

-- the floor and the open cradles as the frog meets them: the pane builds its own list afresh when it wakes
function Hush:sync(solids)
  local floor = self.arena.floor
  for _, c in ipairs(self.cradles) do
    local at
    for i, s in ipairs(solids) do if s == c.solid then at = i end end
    if c.open and not at then solids[#solids + 1] = c.solid elseif at and not c.open then table.remove(solids, at) end
  end
  for _, h in ipairs(self.holes) do
    if h.t >= T.tearWarn then
      for i, s in ipairs(solids) do
        if s.y == floor and s.x < h.x and s.x + s.w > h.x + T.hole then
          local right = setmetatable({}, { __index = s })
          right.x, right.w = h.x + T.hole, s.x + s.w - h.x - T.hole
          solids[i] = setmetatable({ w = h.x - s.x }, { __index = s })
          solids[#solids + 1] = right
          break
        end
      end
    end
  end
end

-- the first low crossing after a break: the mat gives way at the place nearest to where she came down
function Hush:tear()
  if self.tears == 0 then return end
  self.tears = self.tears - 1
  local best
  for _, x in ipairs(T.holesAt) do
    x = self.arena.x0 + x
    local free = true
    for _, h in ipairs(self.holes) do if h.x == x then free = false end end
    if free and (not best or math.abs(x + T.hole / 2 - self.cx) < math.abs(best + T.hole / 2 - self.cx)) then best = x end
  end
  if best then self.holes[#self.holes + 1] = { x = best, t = 0 } Sound.play("scratch", 0.6) end
end

function Hush:holeUnder(p)
  for _, h in ipairs(self.holes) do
    if h.t >= T.tearWarn and p.y + p.h > self.arena.floor + T.deep and p.x + p.w > h.x and p.x < h.x + T.hole then return h end
  end
end

function Hush:safeX(x)
  for _, h in ipairs(self.holes) do
    local off = x - h.x - T.hole / 2
    if math.abs(off) < T.hole / 2 + 20 then return h.x + T.hole / 2 + (off < 0 and -1 or 1) * (T.hole / 2 + 45) end
  end
  return x
end

---------------------------------------------------------------- the fight

function Hush:travel(x, by, after)
  self.from, self.to, self.arrive = { self.cx, self.by }, { x, by }, after
  self.time = math.max(0.3, math.sqrt((x - self.cx) ^ 2 + (by - self.by) ^ 2) / T.climb)
  self:shape(UP)
  self:go("way")
end

-- a dash needs her to have room to back off, and the claws need the frog to, or there would be no answer to them
function Hush:fits(move, player, chained)
  if not chained and not Boss.fits(self, move, player) then return false end
  local px, side = player.x + player.w / 2, player.x + player.w / 2 >= self.cx and 1 or -1
  if move == "haul" or move == "scuttle" then return self:gapTo(player) > 100 or self:within(self.cx - side * 90) == self.cx - side * 90 end
  if move ~= "claws" then return true end
  local back = px + side * T.room
  for _, h in ipairs(self.holes) do if math.max(px, back) > h.x and math.min(px, back) < h.x + T.hole then return false end end
  return back > self.arena.x0 and back < self.arena.x1
end

function Hush:begin(move)
  local a, px = self.arena, self.aimAt
  local mid = (a.x0 + a.x1) / 2
  self:shape(UP)
  if move == "crossing" then -- from the wall further from the frog
    local side = px < mid and 1 or -1
    self:travel(side > 0 and a.x1 - UP[1][1] / 2 or a.x0 + UP[1][1] / 2, a.floor - T.high, "highTell")
  elseif move == "swing" then
    self.side = self.cx < mid and -1 or 1
    self.lean = self.side * T.angle
    self:travel(mid + self.side * T.thread * math.sin(T.angle), a.floor - T.thread * (1 - math.cos(T.angle)), "swingTell")
  elseif move == "letgo" then self:travel(self:within(px), TOP + self.h, "letgoTell")
  else self:go(move .. "Tell") end
end

function Hush:within(x) return math.max(self.arena.x0 + self.w / 2, math.min(self.arena.x1 - self.w / 2, x)) end

-- a dash along the floor, past where the frog was. True when it is over
function Hush:run(speed, dt, least)
  local a = self.arena
  self.cx = self.cx + self.dir * speed / self:pace() * dt
  self.gone = self.gone + speed / self:pace() * dt
  local wall = self.dir > 0 and a.x1 - 50 or a.x0 + 50
  if (self.cx - wall) * self.dir >= 0 then self.cx = wall return true end
  return self.gone >= (least or 0) and (self.cx - self.aim) * self.dir >= self.w / 2 + 13 + T.past
end

function Hush:backOff(player, time, dt)
  if self.t < time * self:pace() * Boss.R.aimed and self:gapTo(player) < T.slack then self.cx = self:within(self.cx - self.dir * T.drawBack * dt) end
end

function Hush:spent(player)
  self.by, self.quake = self.arena.floor, 0.12
  Sound.play("thud", 1.1)
  self:finish(player)
end

function Hush:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, a, pace = self.state, self.t, self.arena, self:pace()
  local px = player.x + player.w / 2
  self.aimAt = px
  local on = Boss.touching(player, self.x, self.y, self.w, self.h)
  self.close = on and (self.SOFT[st] or self.close)

  if st == "sleep" then
    if px > a.wake then self:go("wake") self:shutDoor(solids) end
  elseif st == "wake" then
    self:face(player)
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:travel(self.cx, a.floor, "gap") end
  elseif st == "way" then
    local u = math.min(1, t / self.time)
    local arch = math.min(T.arch, math.min(self.from[2], self.to[2]) - self.h - TOP)
    self.cx = self.from[1] + (self.to[1] - self.from[1]) * u
    self.by = self.from[2] + (self.to[2] - self.from[2]) * u - 4 * math.max(0, arch) * u * (1 - u)
    self:face(player)
    if self.arrive == "hold" then self.dir = 1 end -- toward the cradle
    if u >= 1 then self:go(self.arrive) end
  elseif st == "gap" then
    if self.flat then self:shape(UP) end
    self:face(player)
    if self:gapTo(player) > T.near then self.cx = self:within(self.cx + self.dir * T.walk * dt) end
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self:fast() and BARE or BAG)) end

  elseif st == "highTell" then
    self.dir = self.cx < (a.x0 + a.x1) / 2 and 1 or -1
    if t > T.crossing.tell * pace then self.gone = 0 self:shape(FLAT) Sound.play("whip", 0.7) self:go("high") end
  elseif st == "high" then
    local was = self.cx
    self.aim = self.dir * 1e5 -- all the way
    if self:run(T.crossSpeed, dt) then self.dir = -self.dir self:shape(UP) self:go("lowTell") end
    for i, c in ipairs(self.cradles) do -- she ties what the frog let down, on her way past
      if c.open and (c.cx - was) * (c.cx - self.cx) <= 0 and not c:carries(player) then self:tie(i) Sound.play("tap", 0.6) end
    end
  elseif st == "lowTell" then
    if t < T.crossing.tell * pace * Boss.R.aimed then self.aim = px end
    if t > T.crossing.tell * pace then self.gone = 0 self:shape(FLAT) Sound.play("whip", 0.8) self:go("low") end
  elseif st == "low" then
    local over = self:run(T.crossSpeed, dt, T.least)
    self.by = a.floor - T.high * (1 - math.min(1, self.gone / T.sink) ^ 2)
    if over then self:tear() self:spent(player) end

  elseif st == "haulTell" then
    self:backOff(player, T.haul.tell, dt)
    if self:tell(player, T.haul.tell) then self.gone = 0 self:shape(LOW) Sound.play("whip") self:go("haul") end
  elseif st == "haul" then
    if self:run(T.haulSpeed, dt) then self:spent(player) end
  elseif st == "scuttleTell" then
    self:backOff(player, T.scuttle.tell, dt)
    if self:tell(player, T.scuttle.tell) then self.gone = 0 self:shape(FLAT) self:go("scuttle") end
  elseif st == "scuttle" then
    if self:run(T.scuttleSpeed, dt) then self:spent(player) end

  elseif st == "swingTell" then
    if t > T.swing.tell * pace then Sound.play("whip", 0.6) self:go("swing") end
  elseif st == "swing" then
    local u = math.min(t / pace, T.beat * 2.5)
    self.lean = self.side * T.angle * math.cos(math.pi * u / T.beat)
    self.cx = (a.x0 + a.x1) / 2 + T.thread * math.sin(self.lean)
    self.by = a.floor - T.thread * (1 - math.cos(self.lean))
    if u >= T.beat * 2.5 then self.by, self.lean = a.floor, 0 self:finish(player) end

  elseif st == "clawsTell" then
    if self:gapTo(player) > T.sidleTo - 13 and t < T.claws.tell * pace * Boss.R.aimed then self.cx = self:within(self.cx + self.dir * T.sidle * dt) end
    if self:tell(player, T.claws.tell) then Sound.play("whip", 1.2) self:go("claws") end
  elseif st == "claws" then
    if t > T.clawTime * pace then self:finish(player) end

  elseif st == "letgoTell" then
    if t < T.letgo.tell * pace * Boss.R.aimed then
      local step = T.track / pace * dt
      self.cx = self.cx + math.max(-step, math.min(step, self:within(px) - self.cx))
    end
    if t > T.letgo.tell * pace then self:shape(BALL) self:go("letgo") end
  elseif st == "letgo" then
    self.by = self.by + T.dropSpeed / pace * dt
    if self.by >= a.floor then self:shape(FLAT) self:spent(player) end

  elseif st == "open" then
    if t > self:openFor() then self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.cx, self.by = self:within(self.cx + self.vx * dt), math.min(a.floor, self.by + self.vy * dt)
    if self.by >= a.floor and t > 0.3 then
      self.quake = 0.08
      Sound.play("thud", 1.3)
      self:go("back")
      if not self.over then self:loosenLight(player) end
    end
  elseif st == "back" then
    if self.over and t > 1.2 then self:holdOn() elseif t > Boss.R.broken then self:go("gap") end
  elseif st == "hold" then
    if self.cradles[1].open then self:go("watch") end
  elseif st == "watch" then
    if t > T.watch then self.vy = 0 self:go("last") end
  elseif st == "last" then -- she lets go of the wall
    self.vy = self.vy + T.gravity * 0.5 * dt
    self.by = math.min(a.floor, self.by + self.vy * dt)
    if t > 1.6 then self:go("dead") self.justDied = true end
  end
  self:place()

  for _, h in ipairs(self.holes) do
    local was = h.t
    h.t = h.t + dt
    if was < T.tearWarn and h.t >= T.tearWarn then self.quake = 0.15 Sound.play("crack", 0.7) end
  end
  self:sync(solids)
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t, b.vy = b.t + dt, b.vy + 900 * dt
    b.x, b.y = b.x + b.vx * dt, math.min(a.floor - 4, b.y + b.vy * dt)
    if b.t > b.life then table.remove(self.bits, i) end
  end
end

-- the end: on the left wall by one claw, with the last cradle tied and in reach of the frog
function Hush:holdOn()
  self:tie(1)
  local c = self.cradles[1]
  c.cx, c.tiedY = self.arena.x0 + 126, self.arena.floor - 150
  c.solid.x = c.cx - c.solid.w / 2
  c:reset()
  self:travel(self.arena.x0 + 77, self.arena.floor - 85, "hold")
end

function Hush:soulAt() return self.arena.x0 + 77, self.arena.floor - 70 end

-- her light has been swallowed: the cradles open, and so does the door
function Hush:release()
  for _, c in ipairs(self.cradles) do if not c.open then c:hit({ facing = 1 }) end end
  self.opening = true
end

---------------------------------------------------------------- drawing

-- row and column of the sheet
function Hush:pose()
  local st = self.state
  if self.layers == 0 then
    return 4, (st == "hold" or st == "watch") and HOLD or (st == "letgo" or not self.flat) and CLING or CRAWL
  end
  local col = SHH
  if st == "sleep" then col = ROCK
  elseif st == "claws" or st == "haul" or st == "haulTell" or st == "high" or st == "low" or st == "highTell" or st == "lowTell" then col = REACH
  elseif st == "open" or st == "back" or st == "flip" then col = SPENT end
  return 4 - self.layers, col
end

local function line(x0, y0, x1, y1, bright)
  love.graphics.setColor(0.88, 0.9, 0.82, bright and 1 or 0.55)
  love.graphics.setLineWidth(bright and 2 or 1)
  love.graphics.line(x0, y0, x1, y1)
  love.graphics.setLineWidth(1)
end

function Hush:draw()
  local lg, a = love.graphics, self.arena
  for i = 0, 8 do -- the threads that shut the door
    local x = self.door.x + 2 + i * 3.5
    if self.shut > 0 then line(x, self.door.y, x, self.door.y + self.door.h * self.shut) end
  end
  for _, h in ipairs(self.holes) do
    if h.t >= T.tearWarn then
      lg.setColor(0.012, 0.02, 0.03)
      lg.rectangle("fill", h.x, a.floor - 2, T.hole, 700 - a.floor)
      lg.setColor(0.2, 0.28, 0.32, 0.7)
      lg.rectangle("fill", h.x + 6, a.floor + 62, T.hole - 12, 2) -- the water under the mat
    end
    for i = 0, 11 do -- torn ends, and before that the threads giving way
      local x = h.x + i * T.hole / 11
      local len = h.t >= T.tearWarn and (i < 3 or i > 8) and 14 or 0
      local shake = h.t < T.tearWarn and math.sin(h.t * 60 + i * 2) * 3 or 0
      if h.t < T.tearWarn or len > 0 then line(x, a.floor - 4 + shake, x + (i < 6 and 5 or -5) * (len > 0 and 1 or 0), a.floor + 4 + len + shake, true) end
    end
  end
  for _, b in ipairs(self.bits) do
    local c, s, r = math.cos(b.rot + b.spin * b.t), math.sin(b.rot + b.spin * b.t), b.len / 2
    lg.setColor(0.36, 0.29, 0.23, math.min(1, (b.life - b.t) / 0.4))
    lg.setLineWidth(4)
    lg.line(b.x - c * r, b.y - s * r, b.x + c * r, b.y + s * r)
    lg.setLineWidth(1)
  end
  local st = self.state
  if st == "haulTell" or st == "haul" then line(self.cx, a.floor - 26, self.dir > 0 and a.x1 or a.x0, a.floor - 26, true)
  elseif st == "swing" or st == "swingTell" then line((a.x0 + a.x1) / 2, TOP, self.cx, self.y + 20, st == "swingTell")
  elseif not self.flat and st ~= "dead" and self.layers > 0 then line(self.cx, TOP, self.cx, self.y + 12, st:find("Tell")) end
  lg.setColor(1, 1, 1)
  self:drawBody()
end

function Hush:drawBody()
  if self.state == "dead" then return end
  local row, col = self:pose()
  local x, y, d = math.floor(self.cx + 0.5), math.floor(self.by + 0.5), self.dir
  if self.state == "last" then love.graphics.setColor(1, 1, 1, math.max(0, 1 - self.t / 1.5)) end
  if row < 4 then
    local rot = self.flat and d * math.pi / 2 or self.state == "swing" and -self.lean * 0.7 or 0
    love.graphics.draw(sheet, quads[row][col], x, y - self.h / 2, rot, 0.62 * d, 0.62, 194, 191)
  elseif col == CRAWL then love.graphics.draw(sheet, quads[4][CRAWL], x, y, 0, 0.6 * d, 0.6, 170, 258)
  else love.graphics.draw(sheet, quads[4][col], x, y, 0, 0.6 * d, 0.6, 172, 318) end
  love.graphics.setColor(1, 1, 1)
end

function Hush:drawGlow(lighting, ox, oy) self:drawLight(lighting, ox, oy) end

function Hush:addLights(list)
  if self.state ~= "dead" then list[#list + 1] = { x = self.cx, y = self.y + self.h * 0.3, radius = 240, color = { 0.95, 0.9, 0.78 } } end
end

function Hush:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.state == "claws" then love.graphics.rectangle("line", self:clawBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Hush

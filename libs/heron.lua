local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- The heron, guardian of the sparse reeds. She waited for the light to come back, and stood so still that the water forgot it was water: it
-- holds like glass. Her reflection has had enough of standing still. She strikes from above, and it from below; and where her bill comes out
-- of the glass, the glass breaks. The question is the ground. Designed in concept/bosses/later.md, on the rules all bosses share
-- (libs/boss.lua). Only her legs are always within reach; when her bill is stuck, so is her brow, where a hit counts twice.
-- Her light gives the swipe.
local Heron = Boss:extend()
Heron.gives, Heron.learn = "swipe", "Hold attack, and let go to swipe"

local T = {
  wakeTime = 2.8, metTime = 0.6,
  health = 76, breakEvery = 10, halfway = 2, faster = 0.85,
  stab = { tell = 0.9, open = 1.2, from = -20, to = 235 },
  stomp = { tell = 0.85, open = 0.85, from = 80, to = 1000 },
  gate = { tell = 0.85, open = 0.95, from = -30, to = 170 },
  kick = { tell = 0.75, open = 0.75, from = -200, to = 12 },
  fly = { tell = 0.75, open = 1, from = -200, to = 1000 },
  dive = { tell = 0.7, open = 1.7, from = -200, to = 1000 },
  other = { tell = 0.95, open = 1, from = -200, to = 1000 },
  likes = 200, walk = 240, slide = 330,               -- how far from the frog she wants her feet
  near = 116, far = 286, bill = 24, stabTime = 0.16,  -- where the bill can come down, ahead of her feet
  stompTime = 0.5, foot = 94, footWide = 32, footHigh = 110, wave = 400, waveWide = 34, waveHigh = 30,
  gateTime = 0.95, gateFrom = 330, gateTo = -90, gateWide = 60, gateHigh = 66,
  kickTime = 0.16, kickReach = 122, kickHigh = 90,
  spears = 3, spearEvery = 0.55, spearWait = 0.52, spearTime = 0.24, spearWide = 24, spearHigh = 190,
  leave = 0.42, away = 700,
  passAt = 0.95, pass = 780, clawLow = 58, clawHigh = 190, clawWide = 74, -- across the room, over a frog that stays down
  finAt = 2.45, fin = 540, finWide = 40, finHigh = 40, back = 4.05,       -- and her reflection the other way, under the glass
  hangs = 1.25, falls = 1.6, struck = 1.75, diveWide = 44, diveHigh = 230,
  crackTime = 0.6, holeTime = 4.2, hole = 38, bigHole = 52, holes = 3,
}
Heron.T = T
Heron.CHAIN = { stab = "stab", stomp = "gate", gate = "stab" }
Heron:states({ "stab", "stomp", "gate", "kick", "fly", "dive", "other" }, "stab stomp gate kick fly dive", "other")
Heron.SOFT.night, Heron.SOFT.rise, Heron.UNHURT.fly, Heron.UNHURT.dive = true, true, true, true
local W, H = 96, 140 -- her two legs, up to the feathers
local LATER = { fly = true, dive = true }
local K -- the keys of the sheet (tools/spriteGen/heron-boss.js)
local through, around, touching = Boss.through, Boss.around, Boss.touching
Heron.LIGHT, Heron.DUST = { 0.72, 0.84, 1 }, { 0.62, 0.74, 0.84 }
local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

---------------------------------------------------------------- her brow, when it is down here

local Brow = {}
Brow.__index = Brow
Brow.elite = true
function Brow:isSolidToPlayer() return self.of:browAt() ~= nil end
function Brow:isHarmless() return true end
function Brow:hit(player)
  local of, more = self.of, player:attackDamage()
  if of.UNHURT[of.state] or of:beaten() then return false end
  of.hp = math.max(1, of.hp - more)
  if not of.DOWN[of.state] then of.toBreak = of.toBreak - more end
  local what = of:hit(player)
  self.hp = of.hp
  return what
end
function Brow:update() end
function Brow:draw() end
function Brow:drawBody() self.of:drawBody() end -- in white, when it is hit
function Brow:drawGlow() end
function Brow:addLights() end
function Brow:drawDebug() if self:isSolidToPlayer() then love.graphics.rectangle("line", self.x, self.y, self.w, self.h) end end

---------------------------------------------------------------- the heron

local function load()
  if K then return end
  Heron.figure = Figure.load("heron")
  K = Heron.figure.keys
end

function Heron:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self.brow = setmetatable({ of = self, x = 0, y = 0, w = 72, h = 160 }, Brow)
  self.parts = { self.brow }
  self:reset()
end
function Heron:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, -1)
  self.lift, self.holes, self.waves, self.marks, self.past = 0, {}, {}, {}, {}
  self.fin, self.dusk, self.step, self.twinShows, self.twinK, self.lastState = nil, 0, 0, {}, 0, nil
  self.brow.hp = self.hp
end

function Heron:fast() return self.breaks >= T.halfway end
function Heron:woken(player) return player.x > self.arena.x0 + 90 end
function Heron:placeAt(cx) self.x = self:within(cx - W / 2) end
function Heron:standing() return self.lift < 60 and not (self.state == "open" and self.move == "dive") end
function Heron:isSolidToPlayer() return self.state ~= "sleep" and self.state ~= "dead" and (self:standing() or self.state == "fly" or self.state == "dive") end
function Heron:isGone() return self.lift >= T.away end
-- she is as long as the room is high: only what strikes hurts, never her legs
function Heron:isHarmless() return not self.ATTACK[self.state] end

-- where her brow can be reached: its middle, and how high
function Heron:browAt()
  local st = self.state
  if st == "open" and self.move == "stab" then return self.aim - self.dir * 10, 160
  elseif st == "open" and self.move == "dive" then return self.aim, 200
  elseif st == "down" then return self:middle() + self.dir * 200, 130 end
end

function Heron:gateX()
  local u = self.t / (T.gateTime * self:pace())
  return self:middle() + self.dir * (T.gateFrom + (T.gateTo - T.gateFrom) * u)
end

function Heron:hurts(p)
  local st, t, f, m, d = self.state, self.t, self.arena.floor, self:middle(), self.dir
  local function box(x, wide, low, high) return touching(p, x - wide, f - high, 2 * wide, high - low) end
  if st == "stab" then return t < 0.12 and box(self.aim, T.bill, 0, 150)
  elseif st == "stomp" then return t < 0.12 and box(m + d * T.foot, T.footWide, 0, T.footHigh)
  elseif st == "gate" then return box(self:gateX(), T.gateWide / 2, 0, T.gateHigh)
  elseif st == "kick" then return box(m, T.kickReach, 0, T.kickHigh)
  elseif st == "fly" then return self.passing and box(self.passing, T.clawWide, T.clawLow, T.clawHigh)
  elseif st == "dive" then return t > T.falls and box(self.aim, T.diveWide, 0, T.diveHigh) end
end

-- what goes on without her: waves, the bill from below, its wing, and the holes in the glass
function Heron:cageHits(x, y, w, h)
  local p, f = { x = x, y = y, w = w, h = h }, self.arena.floor
  for _, v in ipairs(self.waves) do if touching(p, v.x - T.waveWide / 2, f - T.waveHigh, T.waveWide, T.waveHigh) then return { x = v.x, what = "wave" } end end
  for _, m in ipairs(self.marks) do
    if m.t > m.wait and m.t < m.wait + T.spearTime and touching(p, m.x - T.spearWide, f - T.spearHigh, 2 * T.spearWide, T.spearHigh) then return { x = m.x, what = "spear" } end
  end
  if self.fin and touching(p, self.fin - T.finWide / 2, f - T.finHigh, T.finWide, T.finHigh) then return { x = self.fin, what = "fin" } end
  for _, o in ipairs(self.holes) do
    if o.t > T.crackTime and o.t < T.crackTime + T.holeTime and touching(p, o.x - o.wide + 8, f - 5, 2 * o.wide - 16, 5) then return { x = o.x, what = "hole" } end
  end
end

function Heron:breakGlass(x, wide)
  local a = self.arena
  local open = 0
  for _, o in ipairs(self.holes) do if o.t < T.crackTime + T.holeTime then open = open + 1 end end
  if open >= T.holes then self.holes[1].t = math.max(self.holes[1].t, T.crackTime + T.holeTime) end
  self.holes[#self.holes + 1] = { x = clamp(x, a.x0 + wide, a.x1 - wide), wide = wide, t = 0, seed = self.clock }
end

function Heron:turnOver(player)
  self.breaks, self.quake, self.marks, self.fin, self.passing = self.breaks + 1, 0.16, {}, nil, nil
  if self.state == "open" and self.move == "dive" then self.lift = 0 self:placeAt(self.aim - self.dir * 60) end
  Sound.play("crack", 0.8)
  self:shards(self:middle() + self.dir * 90, self.arena.floor - 190, 26, 420, { 0.35, 0.42, 0.7 })
  self.vx, self.vy = 0, 0
  self:go("flip")
end
function Heron:stung() Boss.stung(self) self.marks = {} end

-- once, when she has had enough: her wings open, and it is night
function Heron:again()
  if self.breaks == T.halfway and self.dusk == 0 then self.unseen.fly, self.unseen.dive = 9, 8 self:go("night") Sound.play("whip", 0.6)
  else Boss.again(self) end
end

function Heron:fits(move, player, chained)
  if LATER[move] and not self:fast() then return false end
  if LATER[move] and LATER[self.last[1]] then return false end
  if chained then return move ~= "stomp" or self:gapTo(player) > 40 end
  return Boss.fits(self, move, player)
end
function Heron:choose(player, moves)
  if self:gapTo(player) < 0 and self.last[1] ~= "kick" then return "kick" end -- somebody at her legs
  for _, m in ipairs(moves) do if LATER[m] and not self:fast() then self.unseen[m] = 0 end end
  return Boss.choose(self, player, moves)
end

-- her feet toward x, true once they are there
function Heron:wade(x, speed, dt)
  local to = self:within(x - W / 2)
  local d = clamp(to - self.x, -speed * dt, speed * dt)
  self.x, self.step = self.x + d, self.step + d * self.dir / 34
  return math.abs(to - self.x) < 2, math.abs(d) > 0.2
end
-- so far from the frog, on the side she is on if there is room there
function Heron:off(px, far) return px + self:sideOf(px, far) * far end

function Heron:update(solids, dt, player)
  self:before(dt, player)
  self.close = false
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, f = player.x + player.w / 2, a.floor
  if self.freed then self.freed = self.freed + dt end
  self.wading, self.passing = false, nil
  if self:fast() and st ~= "flip" and st ~= "down" then self.dusk = clamp(self.dusk + dt * (st == "dead" and -0.5 or 0.8), 0, 1) end

  if self:shared(solids, dt, player) then
    if st == "dead" and t > 0.7 then self.lift = math.min(T.away, 420 * (t - 0.7) ^ 2) end
  elseif st == "night" then
    if t > 1.7 then Boss.again(self) end
  elseif st == "gap" then
    self:face(player)
    local there
    there, self.wading = self:wade(self:off(px, T.likes), T.walk, dt)
    local least = Boss.R.gap + (self.mercy and Boss.R.mercy or 0)
    if t > least and (there or t > least + 0.6) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move = self.move
    if move == "stab" and self.aim then -- her bill has to get there
      local d = (self.aim - self:middle()) * self.dir
      if d < T.near then self:wade(self.aim - self.dir * (T.near + 6), T.slide, dt) elseif d > T.far then self:wade(self.aim - self.dir * (T.far - 6), T.slide, dt) end
    end
    if self:tell(player, T[move].tell) then
      if move == "stab" then
        self.aim = clamp(self.aim, a.x0 + 20, a.x1 - 20)
        self.dir = self.aim >= self:middle() and 1 or -1
        Sound.play("crack", 0.8) self.quake = 0.1
      elseif move == "stomp" then
        Sound.play("thud", 0.6) self.quake = 0.18
        local x = self:middle() + self.dir * T.foot
        for d = -1, 1, 2 do self.waves[#self.waves + 1] = { x = clamp(x + d * 40, a.x0, a.x1), dir = d } end
      elseif move == "other" then self.count = 0
      else Sound.play("whip", move == "kick" and 1 or 0.7) end
      self:go(move)
    end
  elseif st == "stab" then
    if t > T.stabTime then
      if self.after then self:breakGlass(self.aim, T.hole) end
      self:finish(player)
    end
  elseif st == "stomp" then if t > T.stompTime * pace then self:finish(player) end
  elseif st == "gate" then if t > T.gateTime * pace then self:finish(player) end
  elseif st == "kick" then if t > T.kickTime then self:finish(player) end
  elseif st == "other" then
    local n = T.spears
    if self.count < n and t >= self.count * T.spearEvery * pace then
      self.count = self.count + 1
      self.marks[#self.marks + 1] = { x = clamp(px, a.x0 + 24, a.x1 - 24), t = 0, wait = T.spearWait * pace }
    elseif self.count == n and #self.marks == 0 then self:finish(player) end
  elseif st == "fly" then
    if t < T.leave then self.lift, self.way = T.away * (t / T.leave) ^ 2, px < (a.x0 + a.x1) / 2 and -1 or 1
    elseif t < T.passAt then self.lift, self.dir = T.away, self.way
    else
      local x0, x1 = a.x0 - 230, a.x1 + 230
      local x = (t - T.passAt) * T.pass
      if x < x1 - x0 then self.passing, self.lift = self.way > 0 and x0 + x or x1 - x, T.clawLow else self.lift = T.away end
      if t > T.finAt then -- and back, under the glass
        local y = (t - T.finAt) * T.fin
        self.fin = y < a.x1 - a.x0 and (self.way > 0 and a.x1 - y or a.x0 + y) or nil
      end
      if t > T.back - 0.5 and not self.passing then
        if not self.landing then self.landing = true self.x = self:within(self:off(px, T.likes) - W / 2) end
        self:face(player)
        self.lift = 560 * math.max(0, (T.back - t) / 0.5) ^ 1.5
      end
      if t >= T.back then self.lift, self.fin, self.landing, self.quake = 0, nil, nil, 0.08 self:finish(player) end
    end
  elseif st == "dive" then
    if t < T.leave then self.lift = T.away * (t / T.leave) ^ 2
    elseif t < T.hangs then self.lift, self.aim = T.away, clamp(px, a.x0 + 50, a.x1 - 50) self:placeAt(self.aim)
    elseif t >= T.falls then self.lift = T.away * math.max(0, 1 - (t - T.falls) / 0.09) end
    if t >= T.falls + 0.08 and not self.landed then self.landed, self.quake = true, 0.25 Sound.play("crack", 0.6) Sound.play("thud", 0.6) end
    if t > T.struck then self.lift, self.landed = 0, nil self:finish(player) end
  elseif st == "rise" then
    self.lift = 60 * math.sin(math.pi * math.min(1, t / 0.45))
    if t > 0.45 then self.lift = 0 self:go("gap") end
  elseif st == "open" then
    if t > self:openFor() then
      if self.move == "stab" then self:breakGlass(self.aim, T.hole) elseif self.move == "dive" then self:breakGlass(self.aim, T.bigHole) end
      if self.move == "dive" then self:placeAt(self.aim - self.dir * 90) self:go("rise") else self:crowded(player, "kick") end
    end
  end
  if st == "flip" or st == "down" then self.lift = 0 end
  if self.state ~= "fly" then self.landing, self.fin, self.passing = nil, nil, nil end

  for i = #self.waves, 1, -1 do
    local w = self.waves[i]
    w.x = w.x + w.dir * T.wave * dt
    if w.x < a.x0 or w.x > a.x1 then table.remove(self.waves, i) end
  end
  for i = #self.marks, 1, -1 do
    local m = self.marks[i]
    if m.t < m.wait and m.t + dt >= m.wait then Sound.play("splash", 0.8) m.up = true end
    m.t = m.t + dt
    if m.t > m.wait + T.spearTime + 0.2 then table.remove(self.marks, i) end
  end
  for i = #self.holes, 1, -1 do
    local o = self.holes[i]
    if o.t < T.crackTime and o.t + dt >= T.crackTime then Sound.play("crack", 1.2) o.gave = true end
    o.t = o.t + dt
    if o.t > T.crackTime + T.holeTime + 0.6 then table.remove(self.holes, i) end
  end
  local bx, high = self:browAt()
  if bx then self.brow.x, self.brow.y, self.brow.h = bx - 36, f - high, high end
  self.y = f - H
  self:flourish(dt)
  self:done(solids, dt, player)
end

---------------------------------------------------------------- how she looks

local function hump(t, rate) return 0.5 - 0.5 * math.cos(t * rate) end -- out and in again, 0..1
function Heron:pose()
  local st, t, pace = self.state, self.t, self:pace()
  if st == "sleep" then return K.asleep + around(t, 0.5, 2)
  elseif st == "wake" then return (t < 0.8 and not self.met) and K.calm + around(t, 0.8, 2) or K.wide + hump(t, 7)
  elseif st == "night" then return K.wide + hump(t, 5)
  elseif st == "stabTell" then return K.fold + 2 * math.min(1, t / (T.stab.tell * pace * 0.75))
  elseif st == "stab" or st == "open" and self.move == "stab" then
    local pull = st == "open" and t > 0.5 and math.max(0, math.sin(t * 16)) * 0.16 or 0 -- she tugs at it
    return K.struck + clamp(((self.aim - self:middle()) * self.dir - T.near) / 85 - pull, 0, 2)
  elseif st == "stompTell" then return K.lift + through(t, 0.5, 3)
  elseif st == "stomp" then return K.slam + math.max(0, t - 0.2) / 0.3
  elseif st == "gateTell" then return K.raise + through(t, 0.6, 3)
  elseif st == "gate" then return K.sweep + 3 * math.min(1, t / (T.gateTime * pace))
  elseif st == "kickTell" then return K["draw up"] + through(t, 0.35, 2)
  elseif st == "kick" then return K.kick
  elseif st == "open" and self.move == "kick" and t < 0.3 then return K.kick + 2 * t / 0.3
  elseif st == "otherTell" or st == "other" then return K.still + around(t, 0.4, 2)
  elseif st == "flyTell" or st == "diveTell" then return K.crouch + through(t, 0.6, 2)
  elseif st == "fly" or st == "rise" then return K.fly + around(t, 9, 6)
  elseif st == "dive" then return t < T.leave and K.fly + around(t, 12, 6) or t < T.falls + 0.08 and K.fall + around(t, 12, 2) or K.pierced
  elseif st == "open" and self.move == "dive" then return K.pierced + hump(t, 6)
  elseif st == "flip" or st == "down" then return K.limp + around(t, 1.4, 2)
  elseif st == "dying" then return K.bow + through(math.max(0, t - 0.8), 1.4, 2)
  elseif st == "dead" then return t < 0.7 and K.crouch + through(t, 0.6, 2) or K.fly + around(t, 7, 6) end
  if self.wading then return K.step + self.step % 4 end
  return K.calm + around(t, 0.9, 2)
end

function Heron:drawnAt() return self.passing or self:middle() end
function Heron:heart() return self:drawnAt() + self.dir * 105, self.arena.floor - 175 - self.lift end
function Heron:reach() return 230 end
function Heron:eye()
  local s = self.shown
  if not s then return self:heart() end
  local m = self.figure.marks[s.i]
  return self:drawnAt() + self.dir * m[1], self.arena.floor - self.lift + m[2]
end

function Heron:flourish(dt)
  local fx, st, f, d, m = self.fx, self.state, self.arena.floor, self.dir, self:middle()
  if st ~= self.lastState then
    if st == "stab" then
      self:shards(self.aim, f, 16, 420, { 0.7, 0.85, 0.95 })
      fx:ring(self.aim, f - 2, 110, 0.14, 0, 0.5) fx:burst(self.aim, f - 8, 16, 520, -math.pi / 2, 1.2)
      fx:arc(self.aim - d * 150, f - 40, 190, d > 0 and -1.5 or math.pi + 1.5, d > 0 and 0.1 or math.pi - 0.1, 34)
    elseif st == "stomp" then
      local x = m + d * T.foot
      self:shards(x, f, 20, 460, { 0.6, 0.78, 0.9 })
      for i = 0, 2 do fx:ring(x, f - 2, 110 + 60 * i, 0.12, i * 0.08, 0.55) end
    elseif st == "kick" then fx:arc(m, f - 60, T.kickReach + 24, d > 0 and 1.7 or math.pi - 1.7, d > 0 and -0.5 or math.pi + 0.5, 40) fx:ring(m, f - 4, T.kickReach, 0.14, 0, 0.35)
    elseif st == "gate" then fx:arc(m + d * 70, f - 210, 250, d > 0 and -0.5 or math.pi + 0.5, d > 0 and 1.9 or math.pi - 1.9, 60, 0.4)
    elseif st == "night" then for i = 0, 3 do fx:ring(m, f - 260, 200 + 110 * i, 1, i * 0.12, 0.8) end
    elseif st == "open" and self.move == "dive" then self:shards(self.aim, f, 34, 640, { 0.7, 0.85, 0.95 }) for i = 0, 2 do fx:ring(self.aim, f - 2, 140 + 70 * i, 0.13, i * 0.07, 0.6) end end
    self.lastState = st
  end
  if st == "gate" then local x = self:gateX() if fx:random(0, 1) < dt * 70 then self:shards(x, f, 1, 300, { 0.7, 0.85, 0.95 }) fx:burst(x, f - fx:random(6, 60), 1, 260, d > 0 and math.pi or 0, 0.5) end end
  if self.fin and fx:random(0, 1) < dt * 60 then self:shards(self.fin, f, 1, 320, { 0.6, 0.8, 1 }) end
  for _, w in ipairs(self.waves) do if fx:random(0, 1) < dt * 26 then self:shards(w.x, f - 14, 1, 240, { 0.75, 0.9, 0.98 }) end end
  for _, k in ipairs(self.marks) do
    if k.up then k.up = nil self:shards(k.x, f, 14, 520, { 0.62, 0.8, 1 }) fx:ring(k.x, f - 2, 90, 0.14, 0, 0.4)
    elseif k.t < k.wait and fx:random(0, 1) < dt * 40 then fx:ember(k.x + fx:random(-18, 18), f - 2, 60) end
  end
  for _, o in ipairs(self.holes) do if o.gave then o.gave = nil self:shards(o.x, f, 14, 300, { 0.7, 0.85, 0.95 }) end end
  if self.passing and fx:random(0, 1) < dt * 40 then fx:burst(self.passing - d * 90, f - fx:random(90, 300), 1, 320, d > 0 and math.pi or 0, 0.2) end

  -- the reflection is always a little behind her
  local past = self.past
  past[#past + 1] = { key = self:pose(), x = self:drawnAt(), dir = d, lift = self.lift }
  if #past > 18 then table.remove(past, 1) end
  local alive = st == "otherTell" or st == "other" or st == "fly" and self.fin
  self.twinK = clamp(self.twinK + (alive and 2.6 or self:fast() and self.twinK < 0.3 and st ~= "dead" and 1 or -1.4) * dt, (self:fast() and not alive and st ~= "dead" and self.twinK >= 0.29) and 0.3 or 0, 1)
end

function Heron:drawBody()
  if self:isGone() then return end
  local tug = self.state == "open" and (self.move == "stab" or self.move == "dive") and self.t > 0.5 and math.sin(self.t * 32) * 1.5 or 0
  self:put(self:pose(), math.floor(self:drawnAt() + tug + 0.5), math.floor(self.arena.floor - self.lift + 0.5), 0, (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn)), 1)
end

-- a hole, and the cracks before it: jagged, and the same every time it is looked at
function Heron:drawHole(o)
  local lg, f = love.graphics, self.arena.floor
  local k = clamp(o.t / T.crackTime, 0, 1)
  local healed = clamp((o.t - T.crackTime - T.holeTime) / 0.6, 0, 1)
  local function r(i) return love.math.noise(i * 3.7, o.seed * 1.3) end
  if k >= 1 then
    lg.setColor(0.01, 0.02, 0.06, 0.92 * (1 - healed))
    lg.rectangle("fill", math.floor(o.x - o.wide), f - 1, o.wide * 2, 9)
    for i = -3, 3 do -- what still stands of it
      local x, high = o.x + i / 3 * (o.wide - 4), (6 + 11 * r(i + 9)) * (1 - healed)
      lg.setColor(0.75, 0.9, 1, 0.9)
      lg.polygon("fill", x - 5, f + 2, x + (r(i) - 0.5) * 12, f - high, x + 5, f + 2)
    end
  end
  lg.setColor(0.85, 0.95, 1, 0.9 * (1 - healed))
  lg.setLineWidth(1)
  for i = -4, 4 do
    local x, y = o.x, f + 1
    for j = 1, 4 do
      local nx, ny = x + i * o.wide * 0.11 * k * (0.5 + r(i * 5 + j)), y + (2 + 9 * r(i + j * 7)) * k
      lg.line(x, y, nx, ny)
      x, y = nx, ny
    end
  end
end

function Heron:draw()
  local lg, a, f = love.graphics, self.arena, self.arena.floor
  if self.dusk > 0 then
    lg.setColor(0.015, 0.02, 0.1, 0.55 * self.dusk)
    lg.rectangle("fill", a.x0 - 64, 0, a.x1 - a.x0 + 128, f)
  end
  self:drawDoors(Decor.roots)
  self:indoors(function()
    lg.setColor(1, 1, 1)
    self:drawBody()
    for _, m in ipairs(self.marks) do -- the other one's bill
      local u = m.t - m.wait
      if u > 0 then
        local up = u < 0.05 and u / 0.05 or 1 - math.max(0, u - T.spearTime) / 0.2
        lg.setColor(0.62, 0.8, 1)
        self.figure:draw(self.figure:frame({}, K.spear + math.min(1, u / T.spearTime), 0), math.floor(m.x), math.floor(f + 40 + (1 - up) * 210), 0, self.dir, 1)
      end
    end
  end)
  for _, w in ipairs(self.waves) do
    for i = -2, 2 do -- it leans the way it goes
      local high = T.waveHigh * (1 - math.abs(i) * 0.28)
      lg.setColor(0.3 + 0.12 * i * w.dir, 0.52 + 0.1 * i * w.dir, 0.72, 0.95)
      lg.polygon("fill", w.x + i * 8 - 9, f, w.x + i * 8 + w.dir * 9, f - high, w.x + i * 8 + 9, f)
    end
    lg.setColor(0.9, 0.97, 1) lg.setLineWidth(2)
    lg.line(w.x - w.dir * 6, f - T.waveHigh + 7, w.x + w.dir * 9, f - T.waveHigh, w.x + w.dir * 15, f - T.waveHigh + 9)
  end
  lg.setLineWidth(1)
  if self.fin then -- the tips of a wing
    local d = -self.way
    for i = 4, 0, -1 do
      local x, high = self.fin - d * i * 9 + d * 14, T.finHigh + 4 - i * 6
      lg.setColor(0.09, 0.1, 0.3) lg.polygon("fill", x - 8, f + 1, x - d * 8, f - high, x + 8, f + 1)
      lg.setColor(0.62, 0.76, 1) lg.line(x + d * 7, f, x - d * 8, f - high)
    end
  end
  for _, o in ipairs(self.holes) do self:drawHole(o) end
  lg.setColor(1, 1, 1)
  self:drawBits()
end

function Heron:drawGlow(lighting, ox, oy)
  local lg, st, a, t = love.graphics, self.state, self.arena, self.t
  local f = a.floor
  local k = self.move and T[self.move] and math.min(1, t / (T[self.move].tell * self:pace())) or 0

  if self.dusk > 0 then -- the sky from under her wings
    for i = 1, 70 do
      local x, y = a.x0 + (i * 197.3) % (a.x1 - a.x0), (i * 83.7) % (f - 60)
      local b = self.dusk * (0.35 + 0.3 * math.sin(self.clock * (1 + i % 5 * 0.4) + i))
      lg.setColor(0.7, 0.8, 1, b)
      lg.rectangle("fill", math.floor(x + ox), math.floor(y + oy), i % 9 == 0 and 3 or 2, i % 9 == 0 and 3 or 2)
    end
  end

  -- the one below. While she stands still it bends down to look at you
  if self.twinK > 0 and self.past[1] then
    local cx, cy, cw, ch = lg.getScissor()
    lg.setScissor(math.max(0, a.x0 + ox), math.max(0, f + 2 + oy), a.x1 - a.x0, 200)
    local w, looking = self.past[1], st == "otherTell" or st == "other"
    local key, x, dir, lift = w.key, w.x, w.dir, w.lift
    if looking then key = K.limp + around(self.clock, 1.2, 2)
    elseif st == "fly" and self.fin then key, x, dir, lift = K.fly + around(self.clock, 7, 6), self.fin + self.way * 20, -self.way, 0 end
    if lift < 180 then
      lg.setColor(0.35, 0.6, 1, 0.75 * self.twinK)
      self.figure:draw(self.figure:frame(self.twinShows, key, self.clock), math.floor(x + ox), f + lift + 4 + oy, 0, dir, -1)
      if looking then lighting:glowAt(x + dir * 196 + ox, f + 92 + oy, 26 + 6 * k, 0.5, 0.8, 1, 0.9 * self.twinK) end
    end
    if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
  end

  -- where it will be
  if st == "stabTell" and self.aim then
    lg.setLineWidth(2) lg.setColor(1, 0.86, 0.5, 0.25 + 0.6 * k) lg.ellipse("line", self.aim + ox, f + 1 + oy, 46 - 22 * k, 6)
  elseif st == "stompTell" then lighting:glowAt(self:middle() + self.dir * T.foot + ox, f - 6 + oy, 40 * k, 0.6, 0.85, 1, 0.6)
  elseif st == "gateTell" then
    local x0, x1 = self:middle() + self.dir * T.gateTo, self:middle() + self.dir * (T.gateFrom + 30)
    x0, x1 = clamp(math.min(x0, x1), a.x0, a.x1), clamp(math.max(x0, x1), a.x0, a.x1)
    Boss.band(x0 + ox, f - 30 + oy, x1 - x0, 28, 0.45, 0.55, 1, 0.05 + 0.15 * k)
  elseif st == "kickTell" then lg.setLineWidth(2) lg.setColor(1, 0.7, 0.5, 0.2 + 0.5 * k) lg.ellipse("line", self:middle() + ox, f + 1 + oy, T.kickReach, 8)
  elseif st == "fly" and t > 0.3 and t < T.passAt + 0.6 then
    local u = math.min(1, (t - 0.3) / 0.5)
    Boss.band(a.x0 + ox, f - T.clawHigh + 30 + oy, a.x1 - a.x0, T.clawHigh - T.clawLow - 30, 0.6, 0.7, 1, 0.13 * u)
    local edge = self.way > 0 and a.x0 or a.x1
    lighting:glowAt(edge + ox, f - 120 + oy, 90 * u, 0.7, 0.8, 1, 0.6)
  elseif st == "dive" and t > T.leave and t < T.falls then -- her shadow, and the light in her breast coming down
    local u = clamp((t - T.leave) / (T.falls - T.leave), 0, 1)
    lg.setLineWidth(2) lg.setColor(1, 0.86, 0.5, 0.35 + 0.6 * u) lg.ellipse("line", self.aim + ox, f + 1 + oy, 120 - 74 * u, 14 - 6 * u)
    Boss.band(self.aim - 22 + ox, oy, 44, f, 1, 0.9, 0.6, (t > T.hangs and 0.2 or 0.05))
  end
  if st == "fly" and t > T.finAt - 0.5 and t < T.finAt + 0.15 then lighting:glowAt((self.way > 0 and a.x1 or a.x0) + ox, f + oy, 80 * clamp((t - T.finAt + 0.5) * 2.5, 0, 1), 0.4, 0.7, 1, 0.9) end
  for _, m in ipairs(self.marks) do
    if m.t < m.wait then
      local u = m.t / m.wait
      lg.setLineWidth(2) lg.setColor(0.5, 0.8, 1, 0.4 + 0.6 * u) lg.ellipse("line", m.x + ox, f + 1 + oy, 52 - 26 * u, 7)
      lighting:glowAt(m.x + ox, f + 30 * (1 - u) + oy, 14 + 26 * u, 0.4, 0.75, 1, 0.8)
    end
  end
  if self.fin then lighting:glowAt(self.fin + ox, f - 12 + oy, 46, 0.4, 0.6, 1, 0.6) end
  for _, w in ipairs(self.waves) do lighting:glowAt(w.x + ox, f - 12 + oy, 34, 0.5, 0.75, 1, 0.5) end
  lg.setLineWidth(1)

  if not self:isGone() then
    local hx, hy = self:heart()
    local warm = st == "dead" and 0.3 or 0.42 + 0.06 * math.sin(self.clock * 2)
    if st ~= "dive" and not (st == "open" and self.move == "dive") and not self:beaten() then lighting:glowAt(hx + ox, hy + oy, 74, 1, 0.8, 0.42, warm * 0.6) end
    if st:sub(-4) == "Tell" and st ~= "otherTell" then local ex, ey = self:eye() lighting:glowAt(ex + ox, ey + oy, 16 + 10 * k, 1, 0.8, 0.4, 0.7 * k) end
    if self:browAt() and not self.DOWN[st] then local x = self:browAt() lighting:glowAt(x + ox, f - 120 + oy, 46, 0.8, 0.9, 1, 0.3 + 0.12 * math.sin(t * 9)) end
  end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 0.8, 0.88, 1)
  self:drawLight(lighting, ox, oy)
end

function Heron:addLights(list)
  local a, dim = self.arena, 1 - 0.25 * self.dusk
  if not self:isGone() then
    local x, y = self:heart()
    list[#list + 1] = { x = x, y = y, radius = 330, color = { 0.6, 0.52, 0.36 } }
    list[#list + 1] = { x = x - self.dir * 190, y = y, radius = 260, color = { 0.42, 0.47, 0.62 } }
  end
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.floor - 60, radius = 260, color = { 0.34 * dim, 0.42 * dim, 0.58 * dim } } end
end

function Heron:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  for _, o in ipairs(self.holes) do love.graphics.rectangle("line", o.x - o.wide + 8, self.arena.floor - 5, 2 * o.wide - 16, 5) end
  love.graphics.setColor(1, 1, 1)
end

return Heron

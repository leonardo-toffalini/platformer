local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")

-- Dirge: a star-nosed mole, blind, who leads the singing down here. He doesn't walk: the ground carries him, and it stands up when he lifts
-- his hands, like the pipes of an organ. What he sings can be seen coming, high or low, one note after another. The question is the tune:
-- read all of it, and go to him when he draws breath. Designed in concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: with his light the frog's pokes count twice for a while after a hurt (encoreTime in libs/player.lua).
local Dirge = Boss:extend()
Dirge.gives, Dirge.learn = "encore", "Hurt, you hit harder for a little while now"

local T = {
  wakeTime = 2.8, metTime = 0.6,
  health = 54, breakEvery = 8, halfway = 2, faster = 0.85,
  tune = { tell = 0.85, open = 1.05, from = -200, to = 1000 },
  pipes = { tell = 1.0, open = 1.0, from = -200, to = 1000 },
  breath = { tell = 1.35, open = 1.15, from = -200, to = 1000 },
  toll = { tell = 0.85, open = 1.0, from = -200, to = 1000 },
  swat = { tell = 0.6, open = 0.8, from = -200, to = 1000 },
  notes = 3, notesFast = 4, noteEvery = 0.82, noteSpeed = 430, lowHigh = 24, highFrom = 46, highTo = 104, noteWide = 26,
  pipeWide = 64, pipeHigh = 170, pipeTime = 0.3, pipeThen = 0.85,
  breathFar = 235, near = 128, breathTime = 0.4,                 -- whoever is this near to his middle is out of it
  tollHigh = 310, tollSpeed = 1050, rollSpeed = 400, rollHigh = 24, rollWide = 34,
  swatTime = 0.15, swatReach = 82, swatHigh = 92,
}
Dirge.T = T
Dirge.CHAIN = { tune = "toll", toll = "pipes", pipes = "tune", breath = "swat" }
Dirge:states({ "tune", "pipes", "breath", "toll", "swat" }, "toll swat", "pipes")
local W, H = 82, 68
local K -- the keys of the sheet (tools/spriteGen/dirge.js)
local through, around = Boss.through, Boss.around
Dirge.LIGHT, Dirge.DUST = { 1, 0.74, 0.42 }, { 0.5, 0.4, 0.34 }
local function load()
  if K then return end
  Dirge.figure = Figure.load("dirge")
  K = Dirge.figure.keys
end

function Dirge:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end
function Dirge:reset()
  self:fresh(self.home.x - W / 2, self.arena.floor - H, 1)
  self.song, self.rolls, self.lastState, self.lastTurn = {}, nil, nil, nil
end

function Dirge:fast() return self.breaks >= T.halfway end
function Dirge:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
function Dirge:woken(player) return player.y > self.arena.floor - 170 end
local touching = Boss.touching
function Dirge:hurts(p) return Boss.hurts(self, p) or self.state == "swat" and touching(p, self:strikeBox(T.swatReach, T.swatHigh)) end

-- the pipes that are up now, or will be next (turn 0 or 1): their left edges
function Dirge:pipesAt(turn)
  local l, a = {}, self.arena
  local under = math.floor((self.aim - a.x0) / T.pipeWide)
  for i = 0, math.floor((a.x1 - a.x0) / T.pipeWide + 0.5) - 1 do if (i + under + turn) % 2 == 0 then l[#l + 1] = a.x0 + i * T.pipeWide end end
  return l
end
function Dirge:pipeTurn() -- which are up, and how far into it
  if self.state ~= "pipes" then return end
  local later = self.t - T.pipeThen * self:pace()
  if self.t < T.pipeTime then return 0, self.t elseif later >= 0 and later < T.pipeTime then return 1, later end
end

function Dirge:cageHits(x, y, w, h)
  local p, a, st = { x = x, y = y, w = w, h = h }, self.arena, self.state
  if st == "tune" then
    for _, n in ipairs(self.song) do
      if n.x and touching(p, n.x - T.noteWide / 2, a.floor - (n.high and T.highTo or T.lowHigh), T.noteWide, n.high and T.highTo - T.highFrom or T.lowHigh) then return { x = n.x, what = n.high and "high" or "low" } end
    end
  elseif st == "pipes" then
    local turn = self:pipeTurn()
    if turn then for _, px in ipairs(self:pipesAt(turn)) do if touching(p, px + 6, a.floor - T.pipeHigh, T.pipeWide - 12, T.pipeHigh) then return { x = px + T.pipeWide / 2 } end end end
  elseif st == "breath" and self.t < T.breathTime then
    if math.abs(x + w / 2 - self:middle()) > T.near then return { x = self:middle() } end
  elseif self.rolls then
    for _, r in ipairs(self.rolls) do if touching(p, r.x - T.rollWide / 2, a.floor - T.rollHigh, T.rollWide, T.rollHigh) then return { x = r.x, what = "roll" } end end
  end
end

function Dirge:turnOver(player)
  self.song, self.rolls = {}, nil
  self:shards(self:middle(), self.y + H / 2, 22, 360, { 0.4, 0.3, 0.28 })
  self:knock(player)
end
function Dirge:fits(move, player, chained)
  if move == "swat" then return self:roomBehind(player, 200) end
  return chained or Boss.fits(self, move, player)
end

function Dirge:update(solids, dt, player)
  self:before(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, mid = player.x + player.w / 2, (a.x0 + a.x1) / 2
  if self.freed then self.freed = self.freed + dt end

  if self:shared(solids, dt, player) then
  elseif st == "gap" then
    self:face(player)
    self:fly(px + self:sideOf(px, 200) * 200, a.floor - 22 * math.min(1, t * 6), 330, dt)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy = false self:start(self:choose(player, self.MOVES)) end

  elseif st:sub(-4) == "Tell" then
    local move, first = self.move, t < T[self.move].tell * pace * Boss.R.aimed
    if t < 0.03 then
      self.side = move == "tune" and (px < mid and 1 or -1) or self:sideOf(px, move == "swat" and 100 or T.breathFar)
      if move == "tune" then -- the whole tune is there from the start, over his head
        self.song = {}
        for i = 1, self:fast() and T.notesFast or T.notes do self.song[i] = { high = love.math.random() < 0.5 } end
        local all = true
        for i = 2, #self.song do all = all and self.song[i].high == self.song[1].high end
        if all then self.song[2].high = not self.song[2].high end
      end
    end
    if move == "tune" then self:fly(self.side > 0 and a.x1 or a.x0, a.floor, 1000, dt)
    elseif move == "toll" then self:fly(first and px or self.aim, a.floor - T.tollHigh, 1400, dt)
    elseif move == "swat" then if first then self:fly(px + self.side * 100, a.floor, 800, dt) end
    elseif t < 0.4 then self:fly(px + self.side * T.breathFar, a.floor, 900, dt)
    else self:fly(self:middle(), a.floor, 900, dt) end
    if self:tell(player, T[move].tell) then
      if move == "tune" then self.dir = -self.side end
      Sound.play(move == "swat" and "whip" or "thud", move == "breath" and 0.6 or 0.9)
      self.quake = (move == "pipes" or move == "breath") and 0.14 or nil
      self:go(move)
    end
  elseif st == "tune" then
    local going
    for i, n in ipairs(self.song) do
      if not n.x and not n.gone and t > (i - 1) * T.noteEvery * (0.5 + 0.5 * pace) then n.x = self:middle() + self.dir * 30 Sound.play("thud", n.high and 1.7 or 1.1) n.new = true end
      if n.x then n.x = n.x + self.dir * T.noteSpeed * dt if n.x < a.x0 - 20 or n.x > a.x1 + 20 then n.x, n.gone = nil, true end end
      going = going or not n.gone
    end
    if not going then self.song = {} self:finish(player) end
  elseif st == "pipes" then
    local later = T.pipeThen * pace
    if t >= later and t - dt < later then Sound.play("thud", 1.15) self.quake = 0.14 end
    if t > later + T.pipeTime then self:finish(player) end
  elseif st == "breath" then
    if t > T.breathTime then self:finish(player) end
  elseif st == "toll" then
    if not self.rolls then
      self.y = math.min(a.floor - H, self.y + T.tollSpeed / pace * dt)
      if self.y >= a.floor - H then
        Sound.play("thud", 0.7)
        self.quake = 0.2
        self:shards(self:middle(), a.floor - 4, 14, 280, { 0.5, 0.4, 0.3 })
        self.rolls = { { x = self:middle() - 30, dir = -1 }, { x = self:middle() + 30, dir = 1 } }
      end
    end
    local going = not self.rolls
    for _, r in ipairs(self.rolls or {}) do r.x = r.x + r.dir * T.rollSpeed / pace * dt going = going or r.x > a.x0 and r.x < a.x1 end
    if not going then self.rolls = nil self:finish(player) end
  elseif st == "swat" then
    if t > T.swatTime then self:finish(player) end
  elseif st == "open" then
    self:fall(dt)
    if t > self:openFor() then self:crowded(player, "swat") end
  end
  self:flourish(dt)
  self:done(solids, dt, player)
end

local function beat(t, rate) return 0.5 - 0.5 * math.cos(t * rate) end -- up and down again, 0..1
function Dirge:pose()
  local st, t = self.state, self.t
  if st == "sleep" then return K.asleep + around(t, 0.7, 2)
  elseif st == "wake" then return t < 1.2 and not self.met and K.stand + around(t, 2, 2) or K.raise + beat(t, 14)
  elseif st == "tuneTell" then return K.raise + beat(t, 14) -- he counts it in
  elseif st == "tune" then return K.sing + around(t, 5, 3)
  elseif st == "pipesTell" then return K.raise + through(t - 0.15, 0.6, 2)
  elseif st == "pipes" then
    local later = T.pipeThen * self:pace()
    return self:pipeTurn() and K.raise + 1 or K.raise + 0.5 + 0.5 * math.cos((t - T.pipeTime) / math.max(0.05, later - T.pipeTime) * 2 * math.pi)
  elseif st == "breathTell" then return K.inhale + through(t, T.breath.tell * self:pace(), 2)
  elseif st == "breath" then return K.roar + around(t, 14, 2)
  elseif st == "tollTell" or st == "toll" then return self.rolls and K.swat + 1 or K.drop
  elseif st == "swatTell" then return K.swat
  elseif st == "swat" then return K.swat + math.min(1, t / 0.09)
  elseif st == "open" and self.move == "swat" and t < 0.12 then return K.swat + 1
  elseif st == "open" or st == "down" and t > 1.7 then return K.pant + around(t, 5, 4)
  elseif st == "flip" or st == "down" then return K.limp + around(t, 2, 2)
  elseif st == "dying" then return t < 1.4 and K.sing + around(t, 2, 3) or K.limp + 1
  elseif st == "dead" then return K.limp + 1 end
  return K.stand + around(t, 4, 2)
end
function Dirge:eye() return self:middle() + self.dir * 48, self.y + H - (self.state == "tollTell" and 24 or 58) end

function Dirge:flourish(dt)
  local fx, st, a, d, t = self.fx, self.state, self.arena, self.dir, self.t
  local x, feet = self:middle(), self.y + H
  local mx, my = self:eye()
  if st ~= self.lastState then
    if st == "swat" then fx:arc(x + d * 10, a.floor - 44, T.swatReach + 16, d > 0 and -1.8 or math.pi + 1.8, d > 0 and 0.6 or math.pi - 0.6, 34)
    elseif st == "breath" then
      for i = 0, 3 do fx:ring(mx, my, 150 + 90 * i, 1, i * 0.07, 0.5) end
      for s = -1, 1, 2 do fx:puffs(x + s * 60, a.floor, 14, 620, s) end
      fx:burst(mx, my, 26, 820)
    end
    self.lastState = st
  end
  local turn = self:pipeTurn()
  if turn and turn ~= self.lastTurn then
    for _, px in ipairs(self:pipesAt(turn)) do
      local cx = px + T.pipeWide / 2
      fx:chips(cx, a.floor, 6, 330) fx:puffs(cx, a.floor, 5, 170) fx:burst(cx, a.floor - T.pipeHigh, 7, 460, -math.pi / 2, 0.5)
    end
  end
  self.lastTurn = turn
  if (st == "pipesTell" and self.aim or st == "pipes" and not turn) and fx:random(0, 1) < dt * 40 then -- the ground is moving there
    local l = self:pipesAt(st == "pipes" and 1 or 0)
    local px = l[math.floor(fx:random(1, #l + 0.99))]
    if px then fx:chips(px + fx:random(10, T.pipeWide - 10), a.floor, 1, 170) end
  end
  for _, n in ipairs(self.song) do
    if n.new then n.new = nil fx:ring(mx, my, 54, 1, 0, 0.35) fx:burst(mx, my, 8, 380, d > 0 and 0 or math.pi, 0.6) end
    if n.x and fx:random(0, 1) < dt * 30 then fx:burst(n.x - d * 14, a.floor - (n.high and (T.highTo + T.highFrom) / 2 or T.lowHigh / 2) + fx:random(-10, 10), 1, 90) end
  end
  for _, r in ipairs(self.rolls or {}) do
    if fx:random(0, 1) < dt * 45 then fx:chips(r.x, a.floor, 1, 260) end
    if fx:random(0, 1) < dt * 45 then fx:puffs(r.x, a.floor, 1, 80, -r.dir) end
    if fx:random(0, 1) < dt * 40 then fx:burst(r.x, a.floor - 10, 1, 300, -math.pi / 2, 0.7) end
  end
  if st == "breathTell" and fx:random(0, 1) < dt * 30 then local s = fx:random(0, 1) < 0.5 and -1 or 1 fx:puffs(x + s * fx:random(90, 260), a.floor, 1, 160, -s) end
end

-- a pipe of earth, up this far: rings of root and soil, with a dark mouth
local function pipe(x, floor, w, high)
  local lg = love.graphics
  local top = math.floor(floor - high)
  lg.setColor(0.07, 0.045, 0.06) lg.rectangle("fill", x, top, w, high)
  lg.setColor(0.3, 0.2, 0.17) lg.rectangle("fill", x + 2, top + 2, w - 4, high)
  lg.setColor(0.42, 0.29, 0.21) lg.rectangle("fill", x + 4, top + 2, 12, high)
  lg.setColor(0.56, 0.41, 0.28) lg.rectangle("fill", x + 6, top + 2, 4, high)
  lg.setColor(0.2, 0.13, 0.13) lg.rectangle("fill", x + w - 14, top + 2, 12, high)
  for y = top + 22, floor, 26 do
    lg.setColor(0.12, 0.08, 0.09) lg.rectangle("fill", x + 2, y, w - 4, 2)
    lg.setColor(0.5, 0.36, 0.25) lg.rectangle("fill", x + 4, y + 2, w - 22, 2)
  end
  lg.setColor(0.07, 0.045, 0.06) lg.rectangle("fill", x - 4, top - 6, w + 8, 14)
  lg.setColor(0.6, 0.45, 0.3) lg.rectangle("fill", x - 2, top - 4, w + 4, 4)
  lg.setColor(0.36, 0.25, 0.19) lg.rectangle("fill", x - 2, top, w + 4, 6)
  lg.setColor(0.04, 0.02, 0.04) lg.ellipse("fill", x + w / 2, top + 26, 9, 5)
  lg.setColor(1, 1, 1)
end

function Dirge:drawBody()
  local spins = self.state == "flip" and 34 or 0
  self:put(self:pose(), math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - spins, spins > 0 and -self.dir * self.t * 6 or 0,
    (self.turn < 0 and -1 or 1) * math.max(0.55, math.abs(self.turn)), 1, 120, 158 - spins, nil, spins)
end

function Dirge:draw()
  local lg, a, st = love.graphics, self.arena, self.state
  self:drawDoors(Decor.roots)
  local x, feet = math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5)
  self:indoors(function()
    local turn, into = self:pipeTurn()
    if turn then
      local up = math.sin(math.min(1, into / T.pipeTime) * math.pi) ^ 0.4
      for _, px in ipairs(self:pipesAt(turn)) do pipe(px + 6, a.floor, T.pipeWide - 12, math.max(8, T.pipeHigh * up)) end
    elseif st == "pipesTell" and self.aim or st == "pipes" and self.t < T.pipeThen * self:pace() then
      for _, px in ipairs(self:pipesAt(st == "pipes" and 1 or 0)) do pipe(px + 6, a.floor, T.pipeWide - 12, 8 + 3 * math.sin(self.t * 40)) end
    end
    local high = a.floor - feet
    if high > 3 and st ~= "flip" and st ~= "toll" then -- the ground under him, wherever he goes
      if high > 60 then pipe(x - 34, a.floor, 68, high)
      else for i = -4, 4 do local r = math.cos(i / 5 * math.pi / 2) * (high + 4) lg.setColor(0.07, 0.045, 0.06) lg.rectangle("fill", x + i * 13 - 8, a.floor - r - 2, 16, r + 2) lg.setColor(0.36, 0.25, 0.19) lg.rectangle("fill", x + i * 13 - 7, a.floor - r, 14, r) lg.setColor(0.56, 0.41, 0.28) lg.rectangle("fill", x + i * 13 - 7, a.floor - r, 14, 2) end end
    end
    lg.setColor(1, 1, 1)
    self:drawBody()
  end)
  self:drawBits()
end

-- a note: a ring with a tail, bright
local function note(lighting, x, y, r, high, alpha)
  local lg = love.graphics
  local c = high and { 0.62, 0.8, 1 } or { 1, 0.7, 0.36 }
  lighting:glowAt(x, y, r * 2, c[1], c[2], c[3], 0.5 * alpha)
  lg.setLineWidth(3)
  lg.setColor(c[1], c[2], c[3], 0.95 * alpha)
  lg.ellipse("line", x, y, r, r * 0.8)
  lg.line(x + (high and -r or r), y, x + (high and -r or r), y + (high and r * 2 or -r * 2))
  lg.setLineWidth(1)
  lg.setColor(1, 1, 1)
end

function Dirge:drawGlow(lighting, ox, oy)
  local lg, st, a, t = love.graphics, self.state, self.arena, self.t
  local k = self.move and math.min(1, t / (T[self.move].tell * self:pace())) or 0
  local x = self:middle() + ox
  if st ~= "dead" and st ~= "sleep" then lighting:glowAt(x + self.dir * 40, self.y + 26 + oy, 24, 1, 0.55, 0.5, 0.3) end
  if st == "tuneTell" then -- the tune, written over his head: low ones low
    for i, n in ipairs(self.song) do if k > i / (#self.song + 2) then note(lighting, x - self.side * (20 + i * 30), self.y - (n.high and 62 or 26) + oy, 7, n.high, 1) end end
  elseif st == "tune" then
    for _, n in ipairs(self.song) do
      if n.x then
        local top, bottom = n.high and T.highTo or T.lowHigh + 4, n.high and T.highFrom or 0
        note(lighting, n.x + ox, a.floor - (top + bottom) / 2 + oy, 13, n.high, 1)
        for i = 1, 5 do lighting:glowAt(n.x - self.dir * i * 14 + ox, a.floor - (top + bottom) / 2 + math.sin(t * 20 + i) * 4 + oy, 12, n.high and 0.6 or 1, 0.75, n.high and 1 or 0.4, 0.3 - i * 0.05) end
      end
    end
  elseif st == "pipesTell" and self.aim or st == "pipes" and not self:pipeTurn() and t < T.pipeThen then
    for _, px in ipairs(self:pipesAt(st == "pipes" and 1 or 0)) do Boss.band(px + 6 + ox, a.floor - T.pipeHigh + oy, T.pipeWide - 12, T.pipeHigh, 1, 0.7, 0.36, 0.05 + 0.16 * k) end
  elseif st == "breathTell" or st == "breath" then
    local out = st == "breath"
    local alpha = out and 0.5 * (1 - t / T.breathTime) or 0.03 + 0.13 * k
    local l, r = math.max(a.x0, self:middle() - T.near), math.min(a.x1, self:middle() + T.near)
    lg.setColor(1, 0.5, 0.4, alpha)
    lg.rectangle("fill", a.x0 + ox, a.top + oy, l - a.x0, a.floor - a.top)
    lg.rectangle("fill", r + ox, a.top + oy, a.x1 - r, a.floor - a.top)
    lg.setColor(1, 0.85, 0.6, out and 0.9 * (1 - t / T.breathTime) or 0.2 + 0.6 * k)
    lg.rectangle("fill", l + ox, a.top + oy, 2, a.floor - a.top) lg.rectangle("fill", r - 2 + ox, a.top + oy, 2, a.floor - a.top)
    for i = 0, 26 do -- everything that isn't tied down goes to him, and then away
      local u = (t * (out and 2.4 or 1.1) + i * 0.137) % 1
      local far = (out and u or 1 - u) * 420
      local s = i % 2 * 2 - 1
      local dx = self:middle() + s * (far + 30)
      if dx > a.x0 and dx < a.x1 then lg.setColor(1, 0.8, 0.6, 0.6 * (1 - far / 440)) lg.rectangle("fill", dx + ox, a.floor - 20 - (i * 37) % 150 + oy, out and 18 or 8, 2) end
    end
  elseif st == "tollTell" and self.aim then lg.setColor(1, 0.7, 0.36, 0.2 + 0.5 * k) lg.ellipse("line", self.aim + ox, a.floor - 2 + oy, 74 - 30 * k, 7)
  elseif st == "swatTell" then lighting:glowAt(x + self.dir * 64, a.floor - 40 + oy, 44, 1, 0.7, 0.4, 0.45 * k) end
  for _, r in ipairs(self.rolls or {}) do for i = 0, 3 do lighting:glowAt(r.x - r.dir * i * 12 + ox, a.floor - 12 + oy, 20 - i * 3, 1, 0.7, 0.36, 0.7 - i * 0.15) end end
  lg.setColor(1, 1, 1)
  self:drawFreed(lighting, ox, oy, 1, 0.75, 0.5)
  self:drawLight(lighting, ox, oy)
end

function Dirge:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.4 or self.state == "sleep" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 20, radius = 220, color = { 0.78 * k, 0.66 * k, 0.6 * k } }
  for i = 1, 3 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 3, y = a.top + 120 + (i % 2) * 130, radius = 250, color = { 0.36, 0.28, 0.32 } } end
end

function Dirge:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "swat" then love.graphics.rectangle("line", self:strikeBox(T.swatReach, T.swatHigh)) end
  love.graphics.setColor(1, 1, 1)
end

return Dirge

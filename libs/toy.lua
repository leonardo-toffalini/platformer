local Breeze = require("libs.breeze")
local Nudge = require("libs.nudge")
local Decor = require("libs.decor")
local Sound = require("libs.sound")

-- What the frog can play with. It gives nothing, hurts nothing and is in nobody's way: reeds that the tongue cuts where it hits them,
-- seed clocks, puffballs, swept leaves, shy ferns, bells of light that answer each other, and chimes. A letter of the layout each
-- (KINDS); everything is as it was when the frog comes back to the pane: somebody sweeps, and the rest grows.
-- A pane's toys are one thing, in the pane's own pixels. The art is tools/spriteGen/toys.js, whose frames are counted here.
local spring, pressed, struckBy = Decor.spring, Decor.pressed, Decor.struck
local Toy = {}
Toy.__index = Toy

local KINDS = { ["0"] = "reeds", ["1"] = "clock", ["2"] = "puff", ["3"] = "heap", ["4"] = "fern", [";"] = "bells", ["!"] = "chime" }
local CELL, W, H, OX, OY, WIDE = 32, 80, 96, 40, 72, 15
local POSES = #Decor.LEANS -- what stands has so many pictures for each of its states, one for each way it leans
local REED, CLOCK, BARE, PUFF, HEAP, LEAF, FERN, BELLS, BAR, HUSK, SEED = 0, 45, 60, 75, 88, 91, 99, 279, 384, 389, 434
local FOLDS = 11 -- the last picture of a shy fern rolling up, from 0
local TALL, STEM = { 74, 60, 56 }, { 62, 52, 44 } -- each kind of reed with its head, and its stem alone
-- the pieces that a reed is cut into: from where to where, as a part of its height. The next that comes close is what falls
local PIECES = { { 0.1, 1 }, { 0.3, 1 }, { 0.5, 1 }, { 0.72, 1 }, { 0.1, 0.7 }, { 0.4, 0.7 }, { 0.1, 0.4 } }
-- how a chime's twig is tipped and what hangs from it is turned in each of their pictures
local TIPS = { -0.08, -0.04, 0, 0.04, 0.08 }
local SWINGS = { -1.3, -0.9, -0.6, -0.42, -0.28, -0.17, -0.08, 0, 0.08, 0.17, 0.28, 0.42, 0.6, 0.9, 1.3 }

local T = {
  gravity = 620, lies = 9, fade = 1.2,    -- what was cut or kicked up: how long it stays, and then goes
  lit = 2.6, tired = 1.4, light = 330,    -- a bell shines this long, can't be rung again for so long, and the next hears it at this many pixels a second
  shut = 5, waits = 1.7, opens = 0.7,     -- a shy fern: how fast it rolls up, how long it stays so, how fast it dares again
}

local function rnd(a, b) return a + (b - a) * love.math.random() end

---------------------------------------------------------------- finding and making them

-- nudges: how far off its cell each is (libs/nudge.lua)
function Toy.find(cells, nudges)
  local list = {}
  for r = 0, 19 do for c = 0, 29 do
    local kind = KINDS[cells[r][c]]
    if kind then
      local dx, dy = Nudge.at(cells, nudges, c, r)
      local s = { kind = kind, x = (c + 0.5) * CELL + dx, y = (r + 1) * CELL + dy }
      if kind == "chime" then -- from the ceiling or the shelf above it
        local up = r - 1
        while up >= 0 and cells[up][c] ~= "#" and cells[up][c] ~= "=" do up = up - 1 end
        s.top = up * CELL + (cells[up] and cells[up][c] == "=" and 8 + select(2, Nudge.at(cells, nudges, c, up)) or CELL - 4)
      end
      list[#list + 1] = s
    end
  end end
  return list
end

function Toy.new(spots, wx)
  local self = setmetatable({ list = {}, bits = {}, wx = wx }, Toy)
  for _, s in ipairs(spots) do
    local o = { kind = s.kind, x = s.x, y = s.y, top = s.top, push = 0, v = 0, t = 99, stage = 0, seed = (wx + s.x) * 0.013 }
    if s.kind == "reeds" then
      o.stalks = {}
      for i = 1, 6 do -- the last two stand before the frog
        o.stalks[i] = { x = s.x + ({ -25, -11, 4, 19, -18, 12 })[i] + rnd(-3, 3), kind = math.floor(rnd(0, 2.99)), push = 0, v = 0, front = i > 4 }
        o.stalks[i].h = TALL[o.stalks[i].kind + 1]
      end
    elseif s.kind == "chime" then
      o.husks = {}
      for i = 1, 3 do o.husks[i] = { a = 0, v = 0, len = ({ 15, 25, 19 })[i], at = (i - 2) * 16 } end
    elseif s.kind == "heap" then o.flip = math.floor(o.seed * 7) % 2 == 1 end
    self.list[#self.list + 1] = o
  end
  return self
end

---------------------------------------------------------------- what flies about

local function bit(self, b) b.t, b.a, b.va = 0, b.a or 0, b.va or 0 self.bits[#self.bits + 1] = b return b end

local function leaves(self, o, n, dir)
  for _ = 1, n do
    bit(self, { kind = "leaf", x = o.x + rnd(-20, 20), y = o.y - rnd(2, 14), vx = dir * rnd(20, 190) + rnd(-60, 60), vy = -rnd(90, 270), floor = o.y - 1,
      frame = LEAF + (love.math.random() < 0.7 and 0 or 4), turn = rnd(5, 11), life = T.lies + rnd(0, 3) })
  end
end

local function seeds(self, x, y, n, dir)
  for _ = 1, n do
    bit(self, { kind = "seed", x = x + rnd(-9, 9), y = y + rnd(-9, 9), vx = dir * rnd(20, 110), vy = -rnd(10, 60), turn = rnd(1, 3), life = rnd(4, 8) })
  end
end

local function updateBit(self, b, dt)
  b.t = b.t + dt
  if b.kind == "seed" or b.kind == "spore" then -- light enough for the breeze to have them
    local wind = Breeze.at(self.wx + b.x)
    b.vx = b.vx + ((b.kind == "seed" and 34 or 12) * wind - b.vx) * math.min(1, 1.6 * dt)
    b.vy = b.vy + ((b.kind == "seed" and 9 or -13) - 14 * math.max(0, wind) - b.vy) * math.min(1, 1.6 * dt)
    b.x, b.y = b.x + (b.vx + math.sin(b.t * b.turn * 2 + b.life) * 9) * dt, b.y + b.vy * dt
  elseif not b.down then
    b.vy = b.vy + (b.kind == "leaf" and 260 or T.gravity) * dt
    if b.kind == "leaf" then -- it sails from side to side as it sinks
      b.vy = math.min(b.vy, 46)
      b.vx = b.vx * (1 - 2 * dt)
      b.x = b.x + math.cos(b.t * b.turn) * 26 * dt
    end
    b.x, b.y, b.a = b.x + b.vx * dt, b.y + b.vy * dt, b.a + b.va * dt
    if b.vy > 0 and b.y >= b.floor then
      b.y = b.floor
      if b.kind == "reed" and b.vy > 120 then b.vx, b.vy, b.va = b.vx * 0.4, -b.vy * 0.25, b.va * 0.5 Sound.play("tap", 1.5)
      else b.down = true end
    end
  elseif b.kind == "reed" then b.a = b.a + ((b.a < 0 and -1 or 1) * math.pi / 2 - b.a) * math.min(1, 14 * dt) end
  return b.t < b.life
end

---------------------------------------------------------------- what they do

-- a bell, and through it all the others here, each once for each time that one was struck (wave)
local function ring(self, o, wave)
  if o.t < T.tired or wave and o.wave == wave then return end
  local first = not wave
  wave = wave or {}
  o.t, o.wave = 0, wave
  Sound.play("lanternPulse", first and 1.5 or 1.5 + 0.25 * (math.floor(o.seed * 5) % 3))
  if not first then return end
  for _, p in ipairs(self.list) do
    if p.kind == "bells" and p ~= o then p.wait, p.next = math.sqrt((p.x - o.x) ^ 2 + (p.y - o.y) ^ 2) / T.light, wave end
  end
end

local touched = {} -- by kind: the frog or its tongue has come at o, going dir. struck: it was the tongue. hard: at a run, or from a height
function touched.clock(self, o, dir, struck, hard)
  if o.stage > 0 or not (struck or hard) then return end
  o.stage = 1
  seeds(self, o.x + o.push * 36, o.y - 38, 18, dir)
  Sound.play("puff", 1.5)
end
function touched.puff(self, o, _, struck, _, fell)
  if o.t < 4.6 or not (struck or fell) then return end
  o.t = 0
  for i = 1, 26 do
    bit(self, { kind = "spore", x = o.x + rnd(-5, 5), y = o.y - 8, vx = rnd(-75, 75), vy = -rnd(30, 170), turn = rnd(1, 3), life = rnd(1.5, 4.5), size = i % 4 == 0 and 4 or 2 })
  end
  Sound.play("puff", 0.75)
end
function touched.heap(self, o, dir, struck, hard, fell)
  if o.stage > 1 or o.t < 0.3 or not (struck or hard or fell) then return end
  o.stage, o.t = fell and 2 or o.stage + 1, 0
  leaves(self, o, fell and 22 or 13, fell and 0 or dir)
  Sound.play("rustle", rnd(0.85, 1.1))
end
function touched.fern(_, o)
  if (o.shy or 0) <= 0 and (o.shut or 0) < 0.2 then Sound.play("leafFold", 1.4) end
  o.shy = T.waits
end
function touched.bells(self, o, _, struck, hard, fell) if struck or hard or fell then ring(self, o) end end

local REACH = { clock = { 9, 48 }, puff = { 13, 22 }, heap = { 24, 16 }, fern = { 28, 30 }, bells = { 18, 38 } } -- half as wide, and how tall

local function cut(self, s, floor, at, dir)
  local long, tall, piece, off = s.h - at, TALL[s.kind + 1], 1, 9
  for i, p in ipairs(PIECES) do
    local d = math.abs(p[1] - at / tall) + math.abs(p[2] - s.h / tall)
    if d < off then piece, off = i, d end
  end
  bit(self, { kind = "reed", reed = s, frame = (s.kind * #PIECES + piece - 1) * 16, from = at, x = s.x, y = floor - at - long / 2, floor = floor - 3, long = long,
    vx = dir * rnd(25, 80), vy = -rnd(60, 130), va = dir * rnd(2.5, 5), a = 0, life = T.lies + rnd(0, 2) })
  if s.h > 40 and s.kind ~= 1 then seeds(self, s.x, floor - s.h + 6, 2, dir) end
  s.h, s.v = at, s.v + dir * 5
end

local update = {}
function update.reeds(self, o, dt, player)
  local rustled
  for _, s in ipairs(o.stalks) do
    local by = pressed(player, s.x, o.y, 3, s.h)
    if by and not s.by and math.abs(by) > 0.4 then rustled = true end
    s.by = by
    spring(s, by and by * 0.42 or 0, dt)
    local _, ty, _, th = struckBy(s, player, s.x - 2, o.y - s.h, 4, s.h)
    if ty then
      local at = math.floor(math.max(9, math.min(s.h, o.y - ty - th / 2 + rnd(-3, 3))))
      if s.h - at > 7 then cut(self, s, o.y, at, player.facing) o.fell = true else s.v = s.v + player.facing * 5 rustled = true end
    end
  end
  if o.fell then Sound.play("shellTick", rnd(1.1, 1.3)) Sound.play("rustle", 1.3) o.fell = nil elseif rustled and o.t > 0.25 then o.t = 0 Sound.play("rustle", rnd(0.9, 1.2)) end
end

function update.chime(self, o, dt, player)
  local y0 = o.y - 40
  for i, h in ipairs(o.husks) do
    local x, y = o.x + h.at + math.sin(h.a) * h.len, y0 + math.cos(h.a) * h.len
    h.v = (h.v - 260 / h.len * math.sin(h.a) * dt * 4 + Breeze.at(self.wx + x) * 0.25 * dt) * (1 - 0.7 * dt)
    if struckBy(h, player, x - 7, y0 - 4, 14, h.len + 18) then h.v = player.facing * rnd(6, 9) Sound.play("nutLand", 1.2 + 0.22 * i) end
    local by = pressed(player, x, y + 16, 5, 34)
    if by and not h.by then h.v = h.v + by * 5 end
    h.by = by
    h.a = h.a + h.v * dt
    if math.abs(h.a) > 1.3 then h.a, h.v = 1.3 * (h.a < 0 and -1 or 1), -h.v * 0.5 end
    local before = o.husks[i - 1]
    if before then -- two of them knock together, and each gives the other its swing
      local gap = (h.at + math.sin(h.a) * h.len) - (before.at + math.sin(before.a) * before.len)
      if gap < 10 and before.v * before.len > h.v * h.len then
        if before.v - h.v > 1.2 then Sound.play("nutLand", 1.2 + 0.22 * i) end
        h.v, before.v = before.v * 0.85, h.v * 0.85
      end
    end
  end
  o.push = o.push + (o.husks[2].a * 0.06 - o.push) * math.min(1, 6 * dt)
end

-- player: nil while the frog is being put back on safe ground, when it touches nothing
function Toy:update(dt, player)
  for _, o in ipairs(self.list) do
    o.t = o.t + dt
    if o.wait then o.wait = o.wait - dt if o.wait <= 0 then o.wait = nil ring(self, o, o.next) end end
    if update[o.kind] then update[o.kind](self, o, dt, player)
    else
      local half, tall = unpack(REACH[o.kind])
      local by, struck = pressed(player, o.x, o.y, half, tall), struckBy(o, player, o.x - half, o.y - tall, 2 * half, tall)
      if struck then o.v = o.v + player.facing * 4 touched[o.kind](self, o, player.facing, true)
      elseif by and (not o.by or o.kind == "heap" or o.kind == "fern") then
        touched[o.kind](self, o, by < 0 and -1 or 1, false, math.abs(by) > 0.5, not o.by and (o.falling or 0) > 200)
      end
      o.by = by
      spring(o, by and by * 0.3 or 0, dt)
      o.falling = player and player.vy -- how fast it came down, before it landed
      if o.kind == "fern" then
        o.shy = math.max(0, (o.shy or 0) - dt)
        o.shut = math.max(0, math.min(1, (o.shut or 0) + (o.shy > 0 and T.shut or -T.opens) * dt))
      end
    end
  end
  for i = #self.bits, 1, -1 do if not updateBit(self, self.bits[i], dt) then table.remove(self.bits, i) end end
end

---------------------------------------------------------------- drawing

local image, quad
-- a frame with its origin at x, y; from, to: only its rows from `from` above the origin down to `to`
local function sprite(frame, x, y, flip, from, to)
  if not image then
    image = love.graphics.newImage("sprites/places/toys.png")
    image:setFilter("nearest", "nearest")
    quad = love.graphics.newQuad(0, 0, W, H, image:getDimensions())
    Decor.load("cutreeds") -- now, not in the middle of a swipe
  end
  local y0, y1 = OY - (from or OY), OY - (to or OY - H)
  quad:setViewport(frame % WIDE * W, math.floor(frame / WIDE) * H + y0, W, y1 - y0)
  love.graphics.draw(image, quad, math.floor(x + 0.5), math.floor(y + 0.5), 0, flip and -1 or 1, 1, OX, OY - y0)
end

-- how far a reed's stem is off to the side at a height h up it, and how high that is, when it leans so far (Decor.LEANS): as reed() in
-- tools/spriteGen/toys.js draws it
local function stemAt(kind, h, lean)
  local breeze = math.max(-1, math.min(1, lean))
  local bend, x = (lean - breeze) * 0.3 / 80, breeze * 7 * (h / STEM[kind + 1]) ^ 2
  if bend == 0 then return x, h end
  local a = bend * h
  return (1 - math.cos(a)) / bend + x * math.cos(a), math.sin(a) / bend - x * math.sin(a)
end

local draw = {}
function draw.reeds(self, o, front)
  for _, s in ipairs(o.stalks) do if s.front == front then
    local pose, lean = Decor.pose(self.wx + s.x, s.x, s.push)
    local frame, to = REED + s.kind * POSES + pose, front and 0 or -4
    if s.h == TALL[s.kind + 1] then sprite(frame, s.x, o.y, false, nil, to)
    else -- the cut, still wet
      local x, h = stemAt(s.kind, s.h, lean)
      h = math.floor(h + 0.5)
      sprite(frame, s.x, o.y, false, h, to)
      love.graphics.setColor(0.98, 0.96, 0.76)
      love.graphics.rectangle("fill", math.floor(s.x + x + 0.5) - 2, o.y - h, 4, 2)
      love.graphics.setColor(1, 1, 1)
    end
  end end
end
function draw.clock(self, o) sprite((o.stage > 0 and BARE or CLOCK) + Decor.pose(self.wx + o.x, o.seed, o.push), o.x, o.y) end
-- a puffball: pressed, blowing, empty, and filling again
function draw.puff(_, o)
  local t = o.t
  sprite(PUFF + (t < 0.05 and 1 or t < 0.1 and 2 or t < 0.4 and 3 + math.floor((t - 0.1) * 10) or t < 3 and 6 or t < 4.6 and 7 + math.floor((t - 3) / 1.6 * 6) or 0), o.x, o.y)
end
function draw.heap(_, o) sprite(HEAP + o.stage, o.x, o.y, o.flip) end
function draw.fern(self, o)
  sprite(FERN + math.floor((o.shut or 0) * FOLDS + 0.5) * POSES + Decor.pose(self.wx + o.x, o.seed, o.push), o.x, o.y)
end
-- its states in the sheet: asleep, going out, lit, struck, and three in which it springs back
function draw.bells(self, o)
  local t = o.t
  local state = t < 0.08 and 3 or t < 0.29 and 4 + math.floor((t - 0.08) / 0.07) or t < T.lit - 0.3 and 2 or t < T.lit and 1 or 0
  sprite(BELLS + math.min(6, state) * POSES + Decor.pose(self.wx + o.x, o.seed, o.push), o.x, o.y)
end
function draw.chime(_, o)
  local y = o.y - 40
  for d = -1, 1, 2 do Decor.vine(o.x, o.top, o.x + d * 18, y) end
  for i, h in ipairs(o.husks) do
    local x0, x1, y1 = o.x + h.at, o.x + h.at + math.sin(h.a) * h.len, y + math.cos(h.a) * h.len
    Decor.vine(x0, y, x1, y1, { 0.8, 0.76, 0.66 })
    sprite(HUSK + (i - 1) * #SWINGS + Decor.nearest(SWINGS, -h.a), x1, y1)
  end
  sprite(BAR + Decor.nearest(TIPS, o.push), o.x, y)
end

-- front: what stands before the frog
function Toy:draw(front)
  local lg = love.graphics
  for _, o in ipairs(self.list) do if not front or o.kind == "reeds" then draw[o.kind](self, o, front or false) end end
  if front then return end
  for _, b in ipairs(self.bits) do
    local k = math.min(1, (b.life - b.t) / T.fade)
    lg.setColor(1, 1, 1, k)
    if b.kind == "reed" then Decor.sprite("cutreeds", b.frame + math.floor(b.a / math.pi * 8 + 0.5) % 16, b.x, b.y)
    elseif b.kind == "leaf" then sprite(b.frame + (b.down and 0 or math.floor(b.t * b.turn) % 4), b.x, b.y)
    elseif b.kind == "seed" then sprite(SEED + math.floor(b.t * b.turn) % 2, b.x, b.y)
    else
      lg.setColor(1, 0.93, 0.66, 0.85 * k)
      lg.rectangle("fill", math.floor(b.x / 2) * 2, math.floor(b.y / 2) * 2, b.size, b.size)
    end
  end
  lg.setColor(1, 1, 1)
end

function Toy:addLights(list)
  for _, o in ipairs(self.list) do
    if o.kind == "bells" then
      local k = math.max(0, 1 - o.t / T.lit)
      list[#list + 1] = { x = o.x, y = o.y - 28, radius = 62 + 120 * k, color = { 0.3 + 0.5 * k, 0.55 + 0.75 * k, 0.5 + 0.6 * k } }
    else list[#list + 1] = { x = o.x, y = o.y - 24, radius = 58, color = { 0.42, 0.42, 0.36 } } end -- seen, but no brighter than the way on
  end
end

return Toy

local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Figure = require("libs.figure")

-- Latch, the other doorkeeper: a house centipede in a room full of doors. His own leads nowhere, so he opens the others: two in
-- each side wall, two in the ceiling and two in the floor. He goes in at one and pours out of another, and his body follows, so that he can be
-- in two places at once. The one low on the left is the way in: it falls shut behind the frog. A door
-- shines before he comes out of it: the fight asks where that is, and which way he will go from there. What is seen of him is what can be hit,
-- and what hurts while he attacks (Latch:pieces). Every ring has a lock of its own: break one in the middle, and there are two of him.
-- The fight is designed in concept/bosses/hollow.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: his light makes the frog's pokes come back faster (quickCooldown in libs/player.lua).
local Latch = Boss:extend()
Latch.gives, Latch.learn = "quick", "Your tongue is quicker now"
Latch.theme = "latch"
Latch.MAGIC = "latch-magic"

local T = {
  wakeTime = 2.4, metTime = 0.7,
  health = 76, breakEvery = 10,
  halfway = 2,
  ring = 6, least = 3, worth = 12,         -- what a ring's lock takes; how many pieces each half has to have; and he doesn't split with less health than that
  quicker = 0.05, most = 3,                -- each break takes this share off the time of tells and attacks, up to so many. From the first on he joins his moves in twos
  gap = 0.2,                               -- between moves: shorter than the others' (Boss.R.gap)
  hall = { tell = 0.65, open = 0.8, from = -200, to = 1000 },
  lintel = { tell = 0.65, open = 0.85, from = -200, to = 1000 },
  hatch = { tell = 0.7, open = 0.95, from = -200, to = 1000 },
  traps = { tell = 0.55, open = 1.0, from = -200, to = 1000 },
  snap = { tell = 0.6, open = 0.75, from = -200, to = 100 },
  walk = 150, near = 90, nearest = 40,
  hallSpeed = 620, past = 170,
  lintelSpeed = 740, lintelPast = 190,
  fall = 950,                              -- the hatch
  lead = 0.7, leadEase = 12,              -- the hatch is this far ahead of the frog, and how quickly it follows when the frog turns
  trapEvery = 0.65, trapWarn = 0.45, trapOut = 0.35, trapBack = 0.25, trapHigh = 190, -- each comes down where the frog was when it began to shine...
  trapLead = 0.75,                         -- ...but the last where it will be this much later
  snapTime = 0.14, snapReach = 58, snapHigh = 90,
  walkIn = 800, through = 900,             -- how fast he makes for a door, and the rest of him after his head
  gravity = 2300,
}
Latch.T = T
Latch.CHAIN = { hall = "lintel", lintel = "hatch", hatch = "hall", snap = "hall" }

local W, H = 60, 46
local UP = 24                              -- his middle over the floor
local GAP, SEGMENTS = 24, 11               -- his body: rings this far apart, and a tail
local LOW, HIGH = 48, 262                  -- the middle of the doors in the walls, over the floor
local INSET, DEEP = 192, 30                -- the trapdoors: how far from the walls. And how far behind a door his head is when he is gone
local OUT = { left = { 1, 0 }, right = { -1, 0 }, ceiling = { 0, 1 }, floor = { 0, -1 } } -- which way each door opens
local TURN = { left = math.pi / 2, right = -math.pi / 2, ceiling = math.pi, floor = 0 }
local HALF = { "x", "y", "dir", "vx", "vy", "trail", "length", "n", "hidden", "lift", "loop", "faced", "rearing", "lunging", "links", "life", "wait", "looks", "into" } -- what each half of him has of its own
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
  self.doors, self.bits, self.freed = {}, {}, {}
  self.hidden, self.lift, self.loop, self.faced, self.close = false, 0, nil, -1, nil
  self.n, self.links, self.life, self.looks, self.wait = SEGMENTS, {}, T.health, {}, 0
  for i = 1, SEGMENTS do self.links[i] = T.ring end
  self.other, self.husks, self.found, self.spot = nil, {}, nil, nil
  local a = self.arena
  self.gates = {} -- his doors: side, whether he leaves by it (low), the middle of it x, y and where his head is behind it, ix, iy
  for i, g in ipairs({ { "left", a.x0, a.floor - LOW, true }, { "left", a.x0, a.floor - HIGH }, { "ceiling", a.x0 + INSET, a.top }, { "ceiling", a.x1 - INSET, a.top },
    { "right", a.x1, a.floor - HIGH }, { "right", a.x1, a.floor - LOW, true }, { "floor", a.x1 - INSET, a.floor, true }, { "floor", a.x0 + INSET, a.floor, true } }) do
    local out = OUT[g[1]]
    self.gates[i] = { side = g[1], x = g[2], y = g[3], low = g[4], ix = g[2] - out[1] * DEEP, iy = (g[4] and out[1] ~= 0 and a.floor - UP or g[3]) - out[2] * DEEP }
  end
  self.rearing, self.lunging, self.lastState = 0, 0, nil -- how far his front is raised, and thrown forward
  self.trail, self.length = {}, 0          -- where his head has been: { x, y, s, hidden, side }, the last one last
  for i = 0, 30 do self:push(self.home.x + (30 - i) * 9, self.arena.floor - UP) end
  self:go("sleep")
end

function Latch:fast() return self.breaks >= T.halfway end
function Latch:worn() return math.min(T.most, self.breaks) end

Latch.SOFT = { gap = true, hallTell = true, lintelTell = true, hatchTell = true, trapsTell = true, snapTell = true, sleep = true, wake = true, open = true, flip = true, down = true, flop = true, dying = true, dead = true }
Latch.ATTACK = { hall = true, lintel = true, hatch = true, traps = true, snap = true }
Latch.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Latch.DOWN = { flip = true, down = true }
function Latch:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
local touching = Boss.touching
function Latch:isHarmless() return Boss.isHarmless(self) or self.back end -- back: being drawn in again

-- the pieces of him that can be seen, from the tail to the head, each where it is drawn: { i, x, y, flip, angle, port }, and a box round it.
-- of: this half of him or the other
function Latch:pieces(of)
  local a, st = self.arena, self.state
  local over = self.DOWN[st] or st == "dying" or st == "dead" and self:beaten()
  local rear, lunge = of.rearing, of.lunging
  if rear < 0.01 then rear = 0 end
  if lunge < 0.01 then lunge = 0 end
  local list = {}
  local rootX, rootY, rootHidden, rootAngle = of:ringAt(5)
  local headX, headY = of:ringAt(0)
  for i = of.n, 0, -1 do
    local x, y, hidden, angle, side, port = of:ringAt(i)
    if not hidden then
      local k = math.max(0, 1 - i / 5)
      if rear > 0 and i < 5 then
        local u, toX, toY = k, x - of.dir * 26 * k, y - 54 * k ^ 1.3
        if i > 0 and not rootHidden then -- one curve, from where his body lies still up to his head, also when he has just turned round over himself
          local a, b, c, d = 2 * u ^ 3 - 3 * u ^ 2 + 1, u ^ 3 - 2 * u ^ 2 + u, 3 * u ^ 2 - 2 * u ^ 3, u ^ 3 - u ^ 2
          toX = a * rootX + b * 85 * math.cos(rootAngle) + c * (headX - of.dir * 26) + d * 85 * of.dir
          toY = a * rootY + b * 85 * math.sin(rootAngle) + c * (headY - 54)
        end
        x, y = x + (toX - x) * rear, y + (toY - y) * rear
      end
      if lunge > 0 then x, y = x + of.dir * 62 * k, y - 30 * k * (1 - k) * 2 end
      if i == 0 and (rear > 0.3 or lunge > 0.3 or of:height() >= a.floor - UP - 1 and not of.loop) then angle = of.dir > 0 and 0 or math.pi side = of.dir end
      list[#list + 1] = { i = i, x = x, y = y, flip = (side < 0 and -1 or 1) * (over and -1 or 1), angle = angle, port = port }
    end
  end
  for n, p in ipairs(list) do -- raised or thrown forward he bends: each ring points at the one before it
    local ahead = list[n + 1]
    if ahead and p.i < 6 and (rear > 0 or lunge > 0) and (ahead.x ~= p.x or ahead.y ~= p.y) then p.angle = math.atan2(ahead.y - p.y, ahead.x - p.x) end
    local along, across = p.i == 0 and 48 or GAP + 2, p.i == 0 and 38 or p.i == of.n and 18 or 34
    local c, s = math.abs(math.cos(p.angle)), math.abs(math.sin(p.angle))
    p.w, p.h = math.max(along * c, across * s), math.max(along * s, across * c)
    p.bx, p.by = p.x - p.w / 2 + (p.i == 0 and 8 * math.cos(p.angle) or 0), p.y - p.h / 2 + (p.i == 0 and 8 * math.sin(p.angle) or 0)
  end
  return list
end
function Latch:boxes()
  local l = {}
  for _, b in ipairs({ self, self.other }) do for _, p in ipairs(self:pieces(b)) do l[#l + 1] = { x = p.bx, y = p.by, w = p.w, h = p.h } end end
  return l
end

function Latch:snapBox()
  local long = W / 2 + T.snapReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.arena.floor - T.snapHigh, long, T.snapHigh
end

-- which of his pieces hurt when he does: all, but in a snap only his front
function Latch:burns(i) return self.state ~= "snap" and self.state ~= "snapTell" or i < 5 end
-- the frog against any piece of the half that attacks
function Latch:hurts(p)
  self.touchX = nil
  if self.state == "snap" and touching(p, self:snapBox()) then return true end
  for _, r in ipairs(self:pieces(self)) do if self:burns(r.i) and touching(p, r.bx, r.by, r.w, r.h) then self.touchX = r.x return true end end
end
-- the tongue against any piece of either (main.lua): the one it hits squarest
function Latch:hitAt(x, y, w, h)
  local near
  self.found = nil
  for _, b in ipairs({ self, self.other }) do
    for _, r in ipairs(self:pieces(b)) do
      local d = math.abs(r.x - x - w / 2) + math.abs(r.y - y - h / 2)
      if touching({ x = x, y = y, w = w, h = h }, r.bx, r.by, r.w, r.h) and (not near or d < near) then near, self.found = d, { of = b, i = r.i, x = r.bx, y = r.by, w = r.w, h = r.h } end
    end
  end
  return self.found
end

---------------------------------------------------------------- two of him

-- the other half is the one that acts from now on; this one lies there for a while, and then finds itself a door
function Latch:swap(wait)
  local o = self.other
  for _, k in ipairs(HALF) do self[k], o[k] = o[k], self[k] end
  o.wait = wait or 0.35
end

-- the ring i of this half breaks, and what was behind it looks up and is another one
function Latch:split(of, i)
  local x, y, hidden, _, side = of:ringAt(i + 1)
  local o = setmetatable({ arena = self.arena, w = W, h = H, dir = side, vx = 0, vy = 0, trail = {}, length = of.length - (i + 1) * GAP, n = of.n - i - 1,
    hidden = hidden, lift = 0, faced = side, rearing = 0, lunging = 0, links = {}, wait = 1, looks = {} }, { __index = Latch })
  o.x, o.y = x - W / 2, y - H / 2
  for _, q in ipairs(of.trail) do if q.s < o.length then local c = {} for k, v in pairs(q) do c[k] = v end o.trail[#o.trail + 1] = c end end
  o.trail[#o.trail + 1] = { x = x, y = y, s = o.length, hidden = hidden, side = side }
  for k = 1, o.n do o.links[k] = of.links[i + 1 + k] end
  local all = of.life
  of.n, o.life = i - 1, math.max(1, math.floor(all * (o.n + 1) / (i + o.n + 1) + 0.5))
  of.life = all - o.life
  self.other = o
  local bx, by = of:ringAt(i)
  self:shards(bx, by, 26, 520)
  self.fx:ring(bx, by, 110) self.fx:burst(bx, by, 24, 560)
  Sound.play("crack", 0.6)
end

function Latch:hit(player)
  if self.UNHURT[self.state] or self:beaten() then return false end
  local found, damage = self.found or { of = self, i = 0 }, player:attackDamage()
  local b, i = found.of, found.i
  damage = math.min(damage, b.life)
  self.pressV = self.pressV + 2.5
  self.hp, b.life = self.hp - damage, b.life - damage
  if not self.DOWN[self.state] then self.toBreak = self.toBreak - damage end
  if b.life <= 0 and self.other then -- this half of him is done, and the other goes on alone
    self:shed(b)
    return "heavy"
  end
  local broken
  if i > 0 then
    b.links[i] = b.links[i] - damage
    broken = b.links[i] <= 0 and not self.other and i >= T.least and b.n - i >= T.least and self.hp >= T.worth
    if broken then self:split(b, i) end
  end
  if self.DOWN[self.state] then if self.hp > 0 then return broken and "heavy" or true end end -- a break doesn't lead to the next
  if self.toBreak > 0 and self.hp > 0 and not broken then return true end
  self.toBreak = T.breakEvery
  self.after, self.light = nil, nil
  if b ~= self then self:swap() end
  self.into = nil
  if self.other then self.other.wait, self.other.into = 2.4, nil end
  self:turnOver(player)
  return "heavy"
end

function Latch:shed(b)
  local list = self:pieces(b)
  self.husks[#self.husks + 1] = { t = 0, n = b.n, list = list }
  for _, r in ipairs(list) do self:shards(r.x, r.y, 3, 260) end
  Sound.play("creak", 0.6)
  self.breaks, self.toBreak = self.breaks + 1, T.breakEvery
  if b == self then
    self:swap()
    self.other, self.after, self.doors, self.light = nil, nil, {}, nil
    if self.hidden then self:start("hall") self.after = nil else self:go("gap") end
  else self.other = nil end
end

---------------------------------------------------------------- his body

-- jump: he was somewhere else before, and nothing lies between
function Latch:push(x, y, jump)
  local list, last = self.trail, self.trail[#self.trail]
  local step = last and not jump and math.sqrt((x - last.x) ^ 2 + (y - last.y) ^ 2) or 0
  if last and not jump and step < 0.5 and last.hidden == self.hidden then return end
  self.length = self.length + step
  list[#list + 1] = { x = x, y = y, s = self.length, hidden = self.hidden, side = self.dir, jump = jump, port = jump or last and last.hidden ~= self.hidden }
  while #list > 2 and self.state ~= "traps" and list[2].s < self.length - (self.n + 2) * GAP do table.remove(list, 1) end
end

-- where a ring of his is, whether a door hides it, which way it goes, which side its legs are on, and how far from the nearest door it is
function Latch:ringAt(i)
  local list, at, port = self.trail, self.length - i * GAP, 99
  for _, p in ipairs(list) do if p.port then port = math.min(port, math.abs(p.s - at)) end end
  for n = #list, 2, -1 do
    local a, b = list[n - 1], list[n]
    if a.s <= at and not b.jump then
      local k = b.s > a.s and math.max(0, math.min(1, (at - a.s) / (b.s - a.s))) or 1
      return a.x + (b.x - a.x) * k, a.y + (b.y - a.y) * k, a.hidden or b.hidden, math.atan2(b.y - a.y, b.x - a.x), b.side, port
    end
  end
  local a = list[1]
  return a.x, a.y, true, 0, a.side, port
end

function Latch:place(cx, cy) self.x, self.y = cx - W / 2, cy - H / 2 end
function Latch:height() return self.y + H / 2 end

-- one of his doors: it shines, and swings open
function Latch:openDoor(gate, wait)
  local d = { gate = gate, x = gate.x, y = gate.y, t = 0, wait = wait, life = wait + 0.6 }
  self.doors[#self.doors + 1] = d
  Sound.play("scrape", 1.5)
  return d
end
-- of these doors ("low": all he can leave by) the one nearest to x, or farthest from it
function Latch:gateAt(x, which, far)
  local best
  for _, g in ipairs(self.gates) do
    if (g.side == which or which == "low" and g.low) and (not best or (math.abs(g.x - x) < math.abs(best.x - x)) ~= (far or false)) then best = g end
  end
  return best
end
-- the door in the wall that is farther from x, low or high
function Latch:sideGate(x, high) return self.gates[x < (self.arena.x0 + self.arena.x1) / 2 and (high and 5 or 6) or (high and 2 or 1)] end

-- all of him is behind a door
function Latch:inside(gate)
  self.hidden, self.trail, self.length = true, {}, 0
  self:push(gate.ix, gate.iy)
end
-- back the way he came, until only so much of it is left
function Latch:drawIn(left)
  local list = self.trail
  while #list > 2 and list[#list].s > left do table.remove(list) end
  self.length = list[#list].s
end

-- a half of him goes in at the nearest door. boss: whose doors they are
function Latch:leave(dt, boss)
  local a = self.arena
  if self.hidden then -- his body follows his head in
    local last = self.trail[#self.trail]
    if #self.trail > 2 or not last.hidden then self:push(last.x, last.y + T.through * dt) end
    return
  end
  local g = boss:gateAt(self:middle(), "low")
  if not self.into then self.into = g boss:openDoor(g, 0) end
  g = self.into
  local dx, dy = g.ix - self:middle(), g.iy - self:height()
  local d, step = math.sqrt(dx * dx + dy * dy), T.walkIn * dt
  if math.abs(dx) > 40 then dy = 0 end
  if d <= step then self.hidden, self.into, self.lift, self.loop = true, nil, 0, nil self:push(g.ix, g.iy) return end
  if math.abs(dx) > 1 then self.dir = dx > 0 and 1 or -1 end
  local l = math.max(1, math.sqrt(dx * dx + dy * dy))
  self.x, self.y = self.x + dx / l * step, self.y + dy / l * step
end

-- out of a door: his head is there now, and the rest still comes from where he was
function Latch:comeOut(gate)
  local cx, cy = gate.ix, gate.iy
  self.hidden = false
  self:place(cx, cy)
  self:push(cx, cy, true)
  self.lift, self.loop, self.faced, self.into = 0, nil, self.dir, nil
end

function Latch:shards(x, y, n, speed)
  for i = 1, n do
    self.bits[#self.bits + 1] = { x = x, y = y, t = 0, life = 0.4 + love.math.random() * 0.5, size = i % 3 == 0 and 4 or 2, lit = i % 2 == 0,
      vx = (love.math.random() - 0.5) * speed, vy = -love.math.random() * speed * 0.8 }
  end
end

function Latch:turnOver(player)
  if self.hidden then self:comeOut(self:gateAt(self:middle(), "low")) end -- his head was behind a door already: out of it again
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

function Latch:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  local px, a = player.x + player.w / 2, self.arena
  if move == "snap" then return not self.hidden and (px >= self:middle() and px < a.x1 - 120 or px < self:middle() and px > a.x0 + 120) end -- room to step back
  if move ~= "lintel" then return true end -- and to land behind the frog
  local land = px + (px < (a.x0 + a.x1) / 2 and -1 or 1) * T.lintelPast
  return land > a.x0 + 45 and land < a.x1 - 45
end

-- two of him take turns, and whoever has just been at it lies there
function Latch:start(move, chained)
  if self.other and move ~= "snap" then self:swap(chained and T[self.move].open or 0.35) end
  Boss.start(self, move, chained)
end
function Latch:begin(move) self.count, self.gate, self.spot = 0, nil, nil self:go(move .. "Tell") end

local MOVES = { "hall", "lintel", "hatch", "traps", "snap" }
function Latch:update(solids, dt, player)
  self.t, self.back = self.t + dt, false
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - UP - H / 2
  local function within(cx) return math.max(a.x0 + 45, math.min(a.x1 - 45, cx)) end
  self.close = (self.SOFT[st] or self.close) and self:hurts(player)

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
    local up = st == "lintelTell"
    self:leave(dt, self)
    if not self.gate and t > 0.2 * pace then self.gate = self:openDoor(self:sideGate(px, up), (T[self.move].tell - 0.2) * pace) end
    if t >= T[self.move].tell * pace then
      self.dir = px > self.gate.x and 1 or -1
      self:comeOut(self.gate.gate)
      self.fromX = self:middle()
      self.goal = within(px + self.dir * (up and T.lintelPast or T.past))
      Sound.play("whip", 0.6)
      self:go(self.move)
    end
  elseif st == "hall" then
    self.x, self.y = self.x + self.dir * T.hallSpeed / pace * dt, math.min(ground, self.y + 420 * dt)
    if (self:middle() - self.goal) * self.dir >= 0 then self.x, self.y = self.goal - W / 2, ground self:finish(player) end
  elseif st == "lintel" then -- out over the frog, and down behind it
    local u = math.min(1, t / (math.abs(self.goal - self.fromX) / T.lintelSpeed * pace))
    self:place(self.fromX + (self.goal - self.fromX) * u, a.floor - UP - (HIGH - UP) * (1 - u ^ 1.7))
    if u >= 1 then self:land(0.12) self:finish(player) end

  elseif st == "hatchTell" then
    self:leave(dt, self)
    if t > 0.2 * pace and (not self.spot or t < T.hatch.tell * pace * Boss.R.aimed) then -- it runs ahead of the frog, and from one trapdoor to the other, until it is settled
      local want = within(px + player.vx * T.lead)
      self.spot = self.spot and self.spot + (want - self.spot) * (1 - math.exp(-T.leadEase * dt)) or within(px)
      local g = self:gateAt(self.spot, "ceiling")
      if not self.gate or self.gate.gate ~= g then
        if self.gate then self.gate.life = self.gate.t end
        self.gate = self:openDoor(g, T.hatch.tell * pace - t)
      end
    end
    if t >= T.hatch.tell * pace then
      self.dir = px >= self.spot and 1 or -1
      self:comeOut(self.gate.gate)
      Sound.play("whip", 0.6)
      self:go("hatch")
    end
  elseif st == "hatch" then
    self.y = math.min(ground, self.y + T.fall / pace * dt)
    local u = math.min(1, 2 * (1 - (ground - self.y) / (a.floor - UP - self.gate.gate.iy)))
    self.x = self.gate.x + (self.spot - self.gate.x) * u - W / 2
    if self.y >= ground then self:land(0.2) self:finish(player) end

  elseif st == "trapsTell" then
    self:leave(dt, self)
    if t >= T.traps.tell * pace then self.spots = {} self:go("traps") end
  elseif st == "traps" then -- three times out of a trapdoor in a high arch, down where the frog was when it began to shine, and the last where it is going
    if self.count < 3 and t >= self.count * T.trapEvery * pace then
      self.count = self.count + 1
      local last = self.count == 3
      local g = self:gateAt(px + player.vx * T.trapWarn * pace, "floor", true) -- not the one it runs over meanwhile
      if last and math.abs(player.vx) > 60 then -- and the last, if it can, ahead of it: so that turning back is right
        for _, o in ipairs(self.gates) do if o.side == "floor" and (o.x - px) * player.vx > 0 and (g.x - px) * player.vx < 0 then g = o end end
      end
      self.spots[self.count] = { x = within(px + (last and player.vx * T.trapLead * pace or 0)), gate = g }
      self:openDoor(g, T.trapWarn * pace)
    end
    for i, s in ipairs(self.spots) do
      local since, out = t - ((i - 1) * T.trapEvery + T.trapWarn) * pace, T.trapOut * pace
      if since >= 0 and since - dt < 0 then
        self.dir = s.x >= s.gate.x and 1 or -1
        self:inside(s.gate)
        self:comeOut(s.gate)
        Sound.play("whip", 0.9 + 0.1 * i)
      end
      if since >= 0 and since < out then
        local u = since / out
        self:place(s.gate.ix + (s.x - s.gate.ix) * (1 - math.cos(math.pi * u)) / 2, s.gate.iy + (a.floor - UP - s.gate.iy) * u - T.trapHigh * math.sin(math.pi * u))
        self.far = self.length
      elseif since >= out and i == 3 then self.vy = -200 self:go("flop") break
      elseif since >= out and not self.hidden and i == self.count - (t < ((self.count - 1) * T.trapEvery + T.trapWarn) * pace and 1 or 0) then -- back in the way he came
        self.back = true
        local u = (since - out) / (T.trapBack * pace)
        if u < 1 then self:drawIn(self.far * (1 - u)) else self:inside(s.gate) end
      end
    end
    if self.hidden and self.count == 0 then self:leave(dt, self) end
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

  if not self.hidden and not self.back then self:follow(dt) end
  local o = self.other
  if o then
    if not o.hidden and o.y < ground and not o.into then o.y = math.min(ground, o.y + T.fall * dt) end
    if not self.DOWN[self.state] and self.state ~= "dying" then o.wait = o.wait - dt end
    if o.wait <= 0 or o.hidden then o:leave(dt, self) end
    if not o.hidden then o:follow(dt) end
  end
  if self.DOWN[self.state] or self.state == "dying" then -- what hangs out of a ceiling comes down, and lies along the floor
    for _, of in ipairs({ self, o }) do for _, p in ipairs(of.trail) do
      if not p.hidden and p.y < a.floor - UP - 1 then p.y = math.min(a.floor - UP, p.y + 800 * dt) p.x = math.max(a.x0 + 10, math.min(a.x1 - 10, p.x - of.dir * 420 * dt)) end
    end end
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
  for i = #self.husks, 1, -1 do local h = self.husks[i] h.t = h.t + dt if h.t > 1.6 then table.remove(self.husks, i) end end
  self:flourish(dt)
  self:live(dt)
end

function Latch:isGone() return self.hidden end
function Latch:heart() return self:ringAt(0) end
function Latch:eye()
  local x, y = self:ringAt(0)
  return x + self.dir * (16 - 26 * self.rearing), y - 5 - 54 * self.rearing
end

function Latch:flourish(dt)
  local fx, st, a = self.fx, self.state, self.arena
  local want = (st == "snapTell" or st == "wake" and self.t < (self.met and T.metTime or T.wakeTime) - 0.3) and 1 or 0
  self.rearing = self.rearing + (want - self.rearing) * (1 - math.exp((want == 1 and -11 or -20) * dt))
  self.lunging = self.lunging + ((st == "snap" and 1 or 0) - self.lunging) * (1 - math.exp((st == "snap" and -45 or -9) * dt))
  for _, d in ipairs(self.doors) do
    local out = OUT[d.gate.side]
    local way = math.atan2(out[2], out[1])
    if d.t < d.wait then
      if fx:random(0, 1) < dt * 30 then -- light leaks out of the crack
        local along = fx:random(-40, 40) * math.min(1, d.t / d.wait + 0.3)
        fx:burst(d.x + along * math.abs(out[2]), d.y + along * math.abs(out[1]), 1, 200, way, 0.3)
      end
    elseif not d.burst then
      d.burst = true
      if d.wait > 0 then fx:burst(d.x, d.y, 16, 560, way, 0.7) fx:ring(d.x + out[1] * 8, d.y + out[2] * 8, 62, 1, 0, 0.35) end
      if d.gate.side == "floor" then fx:puffs(d.x, a.floor, 6, 200) elseif d.gate.low then fx:puffs(d.x + out[1] * 12, a.floor, 5, 220, out[1]) end
    end
  end
  if st ~= self.lastState then
    if st == "snap" then
      local x, d = self:middle(), self.dir
      fx:arc(x + d * 10, a.floor - 40, T.snapReach + 28, d > 0 and -1.5 or math.pi + 1.5, d > 0 and 0.55 or math.pi - 0.55, 26)
    end
    self.lastState = st
  end
  if self.ATTACK[st] and not self:isHarmless() and fx:random(0, 1) < dt * 26 then -- his feet, and what falls from his locks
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

-- his doors. They rattle one after another as he wakes; after that one is open only when he goes in, or is about to come out
function Latch:drawGates()
  for i, g in ipairs(self.gates) do
    local open, rattle = 0, 0
    if self.state == "wake" and not self.met then
      local u = self.t - 0.3 - (i - 1) * 0.18
      if u > 0 and u < 0.5 then open, rattle = 1.6 * math.sin(u / 0.5 * math.pi), math.sin(u * 80) end
    end
    for _, d in ipairs(self.doors) do
      if d.gate == g then
        local u = (d.t - d.wait) / 0.16
        local swing = u < 0 and 0 or 3 * math.min(1, 1 - (1 - math.min(1, u)) ^ 2) + 0.35 * math.sin(math.min(1, u / 2) * math.pi * 2) * math.max(0, 1 - u / 2)
        open = math.max(open, math.min(3, swing, (d.life - d.t) / 0.16 * 3))
        if u < 0 then rattle = math.sin(d.t * 80) * 1.4 * math.min(1, d.t / d.wait) end
      end
    end
    if i == 1 then open = math.max(open, 3 * (1 - self.shut)) end -- the way in
    if i > 1 or self.shut > 0 then
      local out, n = OUT[g.side], self.figure:frame({}, K.door + math.max(0, math.min(3, open)), self.clock)
      self.figure:draw(n, math.floor(g.x + rattle * out[2] + 0.5), math.floor(g.y + rattle * out[1] + 0.5), TURN[g.side], 1, 1, nil, nil, 2)
    end
  end
end

function Latch:draw()
  local a = self.arena
  self:drawGates()
  self.fx:draw(a.x0, a.x1)
  self:drawBody()
  for _, h in ipairs(self.husks) do self:drawPieces(h.list, h.n, { alpha = math.min(1, (1.6 - h.t) * 1.5), limp = true, looks = {} }) end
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
  if self.other then self:drawHalf(self.other) end
  self:drawHalf(self)
end

function Latch:drawHalf(of)
  local st, t = self.state, self.t
  self:drawPieces(self:pieces(of), of.n, { limp = st == "dead" or st == "sleep" or st == "dying" and t > 1.6, over = self.DOWN[st] or st == "dying" or st == "dead" and self:beaten(),
    acts = of == self, looks = of == self and self.shows or of.looks, length = of.length })
end

-- how: limp, over (on his back), acts (the half that does something), looks (what remembers the last picture of the head)
function Latch:drawPieces(pieces, last, how)
  local st, t = self.state, self.t
  local over, limp = how.over, how.limp
  -- nothing of him shows past the walls
  local lg, a = love.graphics, self.arena
  local cx, cy, cw, ch = lg.getScissor()
  local x0, y0 = lg.transformPoint(a.x0 - 6, a.top - 6)
  local x1, y1 = lg.transformPoint(a.x1 + 6, a.floor + 1)
  lg.intersectScissor(x0, y0, math.max(0, x1 - x0), math.max(0, y1 - y0))
  -- every piece of him is drawn for the way it points, so nothing is turned or stretched here; first all the legs behind, then one dark
  -- edge round the whole of him, then the body in it: so he is one long animal, and no row of beads
  for _, p in ipairs(pieces) do
    p.y = p.y + math.sin(self.clock * 6 - p.i * 0.7) * ((over or limp) and 0 or 0.8) -- a ripple down his back
    p.x, p.y, p.way = math.floor(p.x + 0.5), math.floor(p.y + 0.5), Latch.way(p.angle, p.flip)
    if p.i == 0 then
      local key = how.acts and self:headPose() or limp and K.limp or over and K.dazed + Boss.around(t, 5, 2) or K.calm + Boss.around(self.clock, 4, 2)
      if p.way > 0 then key = (key >= K.dazed and key < K.limp + 1 and K.falling or how.acts and self.ATTACK[st] and K.lunging or K.turning) + p.way end
      p.n = self.figure:frame(how.looks, key, self.clock)
      if how.acts and not self.outlined then self.shown = { figure = self.figure, i = p.n, x = p.x, y = p.y, r = 0, sx = p.flip, sy = 1, row = 2 } end
    else
      p.n = self.figure:frame({}, p.i == last and K.tail + p.way * 4 + math.floor(Boss.around(t, 6, 4)) or limp and K["ring limp"] + p.way
        or K.ring + p.way * 8 + math.floor(Boss.around((over and t * 60 or how.length) / 7 + p.i * 2.6, 1, 8)), self.clock)
    end
  end
  for row = 0, 2 do
    for _, p in ipairs(pieces) do
      if row > 0 or p.i > 0 and p.i < last then
        local lit = 0.25 + 0.75 * math.min(1, (p.port or 99) / 40) -- it is dark behind a door
        lg.setColor(lit, lit, lit, how.alpha or 1)
        self.figure:draw(p.n, p.x, p.y, 0, p.flip, 1, nil, nil, row)
      end
    end
  end
  lg.setColor(1, 1, 1)
  if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
end

function Latch:drawGlow(lighting, ox, oy)
  local lg, a = love.graphics, self.arena
  for _, d in ipairs(self.doors) do
    if d.wait > 0 then
      local k = d.t < d.wait and d.t / d.wait or math.max(0, 1 - (d.t - d.wait) / 0.6)
      local x, y, out, u = d.x + ox, d.y + oy, OUT[d.gate.side], d.t - d.wait
      for i = 0, 5 do lighting:glowAt(x + out[1] * i * 16, y + out[2] * i * 16, 40 + 5 * i, 1, 0.75, 0.35, (u < 0 and 0.2 + 0.6 * k or 0.3 * k) * (1 - i / 6)) end
      if u < 0 then -- light through the crack, a line as long as he is wide
        self.fx:stamp("crack", math.floor(k * 4 + 0.5) * 2 + (math.sin(d.t * 40) < 0 and 1 or 0), x, y, 1, TURN[d.gate.side])
      elseif u < 0.45 then self.fx:play("beam", u / 0.45, x, y, 1, TURN[d.gate.side]) end -- what falls out of an open one
    end
  end
  local function mark(x, u) -- where he will come down
    lg.setLineWidth(2) lg.setColor(1, 0.8, 0.42, 0.2 + 0.7 * u) lg.ellipse("line", x + ox, a.floor + oy, 44 * (1.6 - 0.6 * u), 6) lg.setLineWidth(1) lg.setColor(1, 1, 1)
  end
  if self.state == "hatchTell" and self.spot then mark(self.spot, math.min(1, self.t / (T.hatch.tell * self:pace()))) end
  if self.state == "traps" and self.count > 0 then
    local u = (self.t - (self.count - 1) * T.trapEvery * self:pace()) / (T.trapWarn * self:pace())
    if u <= 1 then mark(self.spots[self.count].x, u) end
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
  for _, of in ipairs({ self, self.other }) do
    for _, r in ipairs(self:pieces(of)) do
      if r.i > 0 and r.i < of.n then
        if of == self and self.ATTACK[self.state] and not self:isHarmless() and self:burns(r.i) then lighting:glowAt(r.x + ox, r.y - 4 + oy, 13, 1, 0.75, 0.35, 0.45 + 0.3 * math.sin(self.clock * 12 - r.i)) end -- his keyholes burn: now he hurts
        local worn = 1 - math.max(0, of.links[r.i]) / T.ring -- a lock that is giving way
        if worn > 0 and self.state ~= "dead" then lighting:glowAt(r.x + ox, r.y + oy, 8 + 10 * worn, 1, 0.45, 0.2, 0.75 * worn * (0.8 + 0.2 * math.sin(self.clock * 20))) end
      end
    end
    if of ~= self and not of.hidden then local x, y = of:ringAt(0) lighting:glowAt(x + of.dir * 16 + ox, y - 5 + oy, 12, 1, 0.75, 0.3, 0.4) end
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
  for _, b in ipairs(self:boxes()) do love.graphics.rectangle("line", b.x, b.y, b.w, b.h) end
  if self.state == "snap" then love.graphics.rectangle("line", self:snapBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Latch

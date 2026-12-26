local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Figure = require("libs.figure")

-- Latch, the other doorkeeper: a house centipede in a room full of doors. His own leads nowhere, so he opens the others: two in
-- each side wall, two in the ceiling and two in the floor. He goes in at one and pours out of another, and his body follows, so that he can be
-- in two places at once. The one low on the left is the way in: it falls shut behind the frog. A door
-- shines before he comes out of it, and the next one while he is still on his way to the last: he goes through several before he rests, so
-- the fight asks for one answer after another, and to see the next one coming. Before the first break the next door waits until he is past the
-- frog. A drift of light runs from a shining door roughly along the way he will take, so a run can be told from a vault wherever the frog is. What is seen of him is what can be hit,
-- and what hurts while he attacks (Latch:pieces). Every ring has a lock of its own: break one in the middle, and there are two of him.
-- The fight is designed in concept/bosses/hollow.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: his light makes the frog's pokes come back faster (quickCooldown in libs/player.lua).
local Latch = Boss:extend()
Latch.gives, Latch.learn = "quick", "Your tongue is quicker now"
Latch.theme = "latch"
Latch.MAGIC = "latch-magic"

local T = {
  wakeTime = 2.4, metTime = 0.7,
  health = 46, breakEvery = 10,
  halfway = 2,
  ring = 6, least = 3, worth = 12,         -- what a ring's lock takes; how many pieces each half has to have; and he doesn't split with less health than that
  quicker = 0.05, most = 3,                -- each break takes this share off the time of all he does, up to so many
  gap = 0.2,                               -- between moves: shorter than the others' (Boss.R.gap)
  weave = { tell = 0.3, from = -1000, to = 1000 },     -- through one door after another, without a rest until the last (Latch:thread)
  snap = { tell = 0.6, open = 1.1, from = -200, to = 110 },
  passes = { 4, 5, 6 },                    -- so many before the last, by breaks
  every = 3, all = 7, long = 1.8,          -- from the second break on, each so many-th time he goes through all his doors, and lies there longer after it
  warn = 0.5, first = 0.7,                 -- how long a door shines before he comes out, and the first of them
  landing = 0.2,                           -- one along the floor right after another: so much longer, for the frog to come down from the first jump
  alone = 1,                               -- until so many breaks the next door waits until all of him is past the frog: one question at a time
  hold = 0.3,                              -- and now and then he waits behind it
  canon = 0.65,                            -- two of him: the second sets out this long after the first
  open = 1.15,
  speed = { run = 1450, vault = 1250, leap = 1400, plunge = 1400, column = 1350, cross = 1350, arch = 1800, drop = 1300, skid = 1450 },
  after = 1200,                            -- an arch, once it is down
  rush = 2000,                             -- and any other, once all of him is past the frog: the next one comes sooner
  past = 170, over = 190, before = 270,    -- how far beyond the frog a skid ends and a leap lands, and how far in front of it a plunge does
  rise = 210, high = 95, archHigh = 215,
  clear = 320, beyond = 260,               -- he comes out of a door at least this far from the frog, and goes in at one at least so far past it
  lead = 0.7, leadEase = 12,               -- a drop comes down this far ahead of the frog, and how quickly the ring follows when it turns
  trap = 140,                              -- he only bothers with a trapdoor that the frog is this near to
  settled = 0.65,                          -- of the warning: then the ring stays where it is
  again = 0.36, lunge = 230,               -- the second bite, and how fast he comes after the frog for it
  burst = 0.55,                            -- and how long he crouches before he runs
  walk = 150, near = 90, nearest = 40,
  snapTime = 0.14, snapReach = 58, snapHigh = 90,
  walkIn = 800, through = 900,             -- how fast he makes for a door, and the rest of him after his head
  gravity = 2300, fall = 950,
}
Latch.T = T
Latch.CHAIN = {}

local W, H = 60, 46
local UP = 24                              -- his middle over the floor
local GAP, SEGMENTS = 24, 11               -- his body: rings this far apart, and a tail
local LOW, HIGH = 48, 303                  -- the middle of the doors in the walls, over the floor
local INSET, DEEP = 316, 30                -- the trapdoors: how far from the walls. And how far behind a door his head is when he is gone
local OUT = { left = { 1, 0 }, right = { -1, 0 }, ceiling = { 0, 1 }, floor = { 0, -1 } } -- which way each door opens
local TURN = { left = math.pi / 2, right = -math.pi / 2, ceiling = math.pi, floor = 0 }
local HALF = { "hot", "pass", "x", "y", "dir", "vx", "vy", "trail", "length", "n", "hidden", "lift", "loop", "faced", "rearing", "lunging", "links", "life", "wait", "looks", "into" } -- what each half of him has of its own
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
  self.passes, self.times, self.openTime, self.before, self.whole, self.hot, self.pass = {}, 0, T.open, nil, false, false, nil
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

Latch.SOFT = { gap = true, weaveTell = true, snapTell = true, sleep = true, wake = true, open = true, flip = true, down = true, dying = true, dead = true }
Latch.ATTACK = { snap = true }
function Latch:burning(of) return of.hot or of == self and self.ATTACK[self.state] end -- this half of him hurts now
Latch.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Latch.DOWN = { flip = true, down = true }
function Latch:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
local touching = Boss.touching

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

-- the frog against any piece of whichever of him is on his way through the room; in a snap, against his front
function Latch:hurts(p)
  self.touchX = nil
  local st = self.state
  if st == "snap" and touching(p, self:snapBox()) then return true end
  for _, b in ipairs({ self, self.other }) do
    if b.hot or b == self and st ~= "weave" then
      for _, r in ipairs(self:pieces(b)) do
        if (st ~= "snap" and st ~= "snapTell" or r.i < 5) and touching(p, r.bx, r.by, r.w, r.h) then self.touchX = r.x return true end
      end
    end
  end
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
  self.after = nil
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
  if b == self then self:swap() end
  self.other = nil
  if b == self or self.state == "weave" then
    self:still()
    if self.hidden then self:start("weave") else self.openTime = 0.4 self:go("open") end
  end
end

---------------------------------------------------------------- his body

-- jump: he was somewhere else before, and nothing lies between
function Latch:push(x, y, jump)
  local list, last = self.trail, self.trail[#self.trail]
  local step = last and not jump and math.sqrt((x - last.x) ^ 2 + (y - last.y) ^ 2) or 0
  if last and not jump and step < 0.5 and last.hidden == self.hidden then return end
  self.length = self.length + step
  list[#list + 1] = { x = x, y = y, s = self.length, hidden = self.hidden, side = self.dir, jump = jump, port = jump or last and last.hidden ~= self.hidden }
  while #list > 2 and list[2].s < self.length - (self.n + 2) * GAP do table.remove(list, 1) end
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

-- one of his doors: it shines, and swings open. exit: he will go in there, and it shines less
function Latch:openDoor(gate, wait, exit)
  local d = { gate = gate, x = gate.x, y = gate.y, t = 0, wait = wait, life = wait + 0.6, exit = exit }
  self.doors[#self.doors + 1] = d
  if not exit then Sound.play("scrape", 1.5) end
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
  self:still()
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

-- One way through the room: out of a door, along these points and in at another, or, for the last, to where he stops and lies open.
-- Both doors shine, so it can be told from where he is going what he will do. px, vx: the frog; ring: where he touches the ground
--   run     low to low, trapdoors too, along the floor      jump
--   vault   low to high, over the frog       don't
--   leap    high to low, down behind it      don't
--   plunge  high to low, down before it      jump
--   column, cross   between the ceiling and the floor      off the trapdoor
--   arch    out of the floor onto the ring, and on along the floor      back under him, or jump
--   drop, skid      the last: onto the ring, or past the frog
function Latch:route(r, px, vx)
  local a, G, side = self.arena, self.arena.floor - UP, r.side
  local gates, kind = self.gates, r.kind
  local pts, len = {}, 0
  local function to(x, y)
    local q = pts[#pts]
    len = len + (q and math.sqrt((x - q.x) ^ 2 + (y - q.y) ^ 2) or 0)
    pts[#pts + 1] = { x = x, y = y, s = len }
  end
  local function smooth(u) u = math.max(0, math.min(1, u)) return u * u * (3 - 2 * u) end
  local function within(x) return math.max(a.x0 + 45, math.min(a.x1 - 45, x)) end
  r.fast, r.rush = nil, nil
  local from, top = r.from or r.out.ix, HIGH - UP
  if kind == "column" or kind == "cross" then
    for u = 0, 1.001, 0.05 do to(r.out.ix + (r.into.ix - r.out.ix) * u, r.out.iy + (r.into.iy - r.out.iy) * u) end
  elseif kind == "arch" or kind == "drop" then
    local g = r.out
    if kind == "arch" then
      for u = 0, 1.001, 0.04 do to(g.ix + (r.ring - g.ix) * (1 - math.cos(math.pi * u)) / 2, g.iy + (G - g.iy) * u - T.archHigh * math.sin(math.pi * u)) end
      r.fast = len
      to(r.into.ix, G)
      if r.into.side == "floor" then to(r.into.ix, r.into.iy) end
    else for u = 0, 1.001, 0.04 do to(g.ix + (r.ring - g.ix) * math.min(1, 2 * u), g.iy + (G - g.iy) * u) end end
  else
    local ends = kind == "skid" and within(px + side * T.past) or r.into.ix
    local wide = (ends - from) * side
    if kind == "leap" then r.ring = px + side * T.over elseif kind == "plunge" then r.ring = px - side * T.before end
    if r.out and r.out.side == "floor" then to(from, r.out.iy) end
    for i = 0, math.ceil(wide / 12) do
      local x = from + side * math.min(wide, i * 12)
      local high = 0
      if kind == "vault" then
        local up = (x - px) * side + T.rise
        high = T.high * smooth(up / 150) + (top - T.high) * smooth((up - 150) / math.max(60, (ends - px) * side + T.rise - 150))
      elseif r.ring then high = top * (1 - math.min(1, (x - from) / (r.ring - from)) ^ (kind == "leap" and 2.2 or 1.5)) end
      to(x, G - high)
    end
    if r.into and r.into.side == "floor" then to(r.into.ix, r.into.iy) end
  end
  r.pts, r.len, r.speed = pts, len, T.speed[kind]
end
-- how far along it his head is after so long, and where that is
function Latch.along(r, t)
  if r.fast and t * r.speed > r.fast then return r.fast + (t - r.fast / r.speed) * (r.rush or T.after) end
  return t * r.speed
end
function Latch.point(r, s)
  local pts = r.pts
  for i = 2, #pts do
    if pts[i].s >= s or i == #pts then
      local p, q = pts[i - 1], pts[i]
      local u = math.min(1, (s - p.s) / math.max(0.01, q.s - p.s))
      return p.x + (q.x - p.x) * u, p.y + (q.y - p.y) * u, q.x - p.x
    end
  end
end

-- which way next. Never the same twice, and none that the room is too small for from here
function Latch:pick(px, vx, last)
  local a, g = self.arena, self.gates
  local side = px < (a.x0 + a.x1) / 2 and -1 or 1 -- which way he goes: out of the farther wall, or of either, if the frog is far from both
  if math.min(px - a.x0, a.x1 - px) > T.clear and love.math.random() < 0.5 then side = -side end
  local low, high, highOn = self:wayIn(px, side), g[side < 0 and 5 or 2], g[side < 0 and 2 or 5]
  local r = { side = side }
  if last then
    r.kind = love.math.random() < 0.6 and "drop" or "skid"
    if r.kind == "skid" then r.out = low end
    return r
  end
  local kinds = { "run", "vault", "plunge", "arch" }
  if (px + side * T.over - (side < 0 and a.x0 or a.x1)) * side < -20 then kinds[#kinds + 1] = "leap" end
  if math.abs(math.abs(px + vx * 0.4 - (a.x0 + a.x1) / 2) - (a.x1 - a.x0) / 2 + INSET) < T.trap then -- the frog is near a trapdoor
    kinds[#kinds + 1] = "column"
    if self.breaks > 0 then kinds[#kinds + 1] = "cross" end
  end
  repeat r.kind = kinds[love.math.random(#kinds)] until r.kind ~= self.before
  self.before = r.kind
  if r.kind == "run" then r.out, r.into = low, self:wayOut(px, side)
  elseif r.kind == "vault" then r.out, r.into = low, highOn
  elseif r.kind == "leap" or r.kind == "plunge" then r.out, r.into = high, self:wayOut(px + (r.kind == "leap" and side * T.over or 0), side)
  elseif r.kind == "column" or r.kind == "cross" then
    local left = px + vx * 0.4 < (a.x0 + a.x1) / 2
    local up, down = g[left and 3 or 4], g[left and 8 or 7]
    if r.kind == "cross" then up = g[left and 4 or 3] end
    if love.math.random() < 0.5 then r.out, r.into = up, down else r.out, r.into = down, up end
  else
    r.out = self:gateAt(px + vx * T.warn, "floor")
    if math.abs(r.out.x - px) < T.beyond then r.out = self:gateAt(px + vx * T.warn, "floor", true) end
  end
  return r
end
-- the low door or trapdoor nearest to x that he can come out of, to run that way at it from far enough
function Latch:wayIn(x, side)
  local best
  for _, g in ipairs(self.gates) do
    if g.low and OUT[g.side][1] ~= -side and ((x - g.x) * side > T.clear or g.side ~= "floor") and (not best or (g.x - best.x) * side > 0) then best = g end
  end
  return best
end
-- the first low door past x that way, trapdoors too, with room between
function Latch:wayOut(x, side)
  local best
  for _, g in ipairs(self.gates) do
    if g.low and OUT[g.side][1] ~= side and ((g.x - x) * side > T.beyond or g.side ~= "floor") and (not best or (g.x - best.x) * side < 0) then best = g end
  end
  return best
end

-- his way through the doors: the next one shines while he is still on this one. passes: those that shine or are under way
local FLOOR = { run = true, plunge = true, skid = true } -- they are jumped over
function Latch:thread(dt, player, pace)
  local px, vx, a = player.x + player.w / 2, player.vx, self.arena
  local function within(x) return math.max(a.x0 + 45, math.min(a.x1 - 45, x)) end
  self.now = self.now + dt / pace
  for _, b in ipairs({ self, self.other }) do if b.hidden and not b.pass then b:leave(dt, self) end end -- the rest of him goes in
  local now = self.now
  if self.next and now >= self.next then
    local r = self:pick(px, vx, self.left == 0)
    local warn = (self.passes[1] and T.warn or T.first) + (self.breaks > 0 and not self.whole and love.math.random() < 0.3 and T.hold or 0)
    local before = self.passes[#self.passes]
    if before and FLOOR[before.kind] and FLOOR[r.kind] then warn = warn + T.landing end
    r.began, r.launch = now, now + warn
    r.body = self.other and self.turn == self and self.other or self
    self.turn = r.body
    self.passes[#self.passes + 1] = r
    self.next, self.left = nil, self.left - 1
  end
  for i = #self.passes, 1, -1 do
    local r = self.passes[i]
    local b = r.body
    if now < r.launch then -- it shines, and what has a ring keeps it under the frog, or ahead of it
      local since = (now - r.began) / (r.launch - r.began)
      if r.kind == "arch" or r.kind == "drop" then
        if since < T.settled or not r.ring then
          local want = within(px + vx * (r.kind == "drop" and T.lead or 0.25))
          r.ring = r.ring and r.ring + (want - r.ring) * (1 - math.exp(-T.leadEase * dt)) or within(px)
        end
        if r.kind == "arch" then r.side = r.ring > r.out.ix and 1 or -1 r.into = self:wayOut(r.ring, r.side)
        else
          local g = self:gateAt(r.ring, "ceiling")
          if r.out ~= g then if r.shine then r.shine.life = r.shine.t end r.out, r.shine = g, nil end
        end
      end
      if r.crouch and since < T.settled then self:face(player) r.side, r.into = self.dir, self:wayOut(px, self.dir) end
      if since < T.settled or not r.pts then self:route(r, px, vx) end
      if r.out and not r.shine then r.shine = self:openDoor(r.out, (r.launch - now) * pace) end
      if r.into and r.end_ ~= r.into then
        if r.leads then r.leads.life = r.leads.t end
        r.end_, r.leads = r.into, self:openDoor(r.into, (r.launch - now + r.len / r.speed) * pace, true)
      end
    else
      if not r.away then -- out he comes
        r.away = true
        if r.crouch then b.hidden = false else b.dir = r.side b:comeOut(r.out) end
        b.hot, b.pass, b.faced = true, r, b.dir
        Sound.play("whip", 0.6 + 0.1 * #self.passes)
        local lasts = r.len / r.speed
        if r.fast then lasts = r.fast / r.speed + (r.len - r.fast) / T.after end
        if self.left >= 0 and self.breaks >= T.alone then self.next = math.max(now, r.launch + (self.other and math.min(lasts, T.canon) or lasts) - T.warn) end
      end
      local s = Latch.along(r, now - r.launch)
      if s < r.len then
        local x, y, dx = Latch.point(r, s)
        if not r.fast and r.into and r.kind ~= "column" and r.kind ~= "cross" and (x - px) * r.side > b.n * GAP + 30 then
          local sooner = (r.len - s) * (1 / r.speed - 1 / T.rush)
          r.fast, r.rush = s, T.rush
          if self.next and not self.other then self.next = math.max(now, self.next - sooner) end
          if r.leads then r.leads.wait, r.leads.life = r.leads.wait - sooner * pace, r.leads.life - sooner * pace end
        end
        if math.abs(dx) > 1 then b.dir = dx > 0 and 1 or -1 b.faced = b.dir end
        b:place(x, y) b:push(x, y)
        if r.kind == "skid" and (x - px) * r.side > 60 then b.hot = false end -- past the frog he only brakes
        if (x - px) * r.side > b.n * GAP + 30 and r.kind ~= "column" and r.kind ~= "cross" then self:followUp(r) end
        if r.ring and not r.landed and s > 60 and y > a.floor - UP - 2 then r.landed = true self:land(0.12, x) end
      elseif not r.into then -- the last: here he lies
        local x, y = Latch.point(r, r.len)
        b:place(x, y) b:push(x, y)
        if b ~= self then self:swap() end
        self:still(true)
        if r.kind == "drop" then self:land(0.2) end
        self.openTime = self.whole and T.long or T.open
        self:go("open")
        return
      else -- behind the other door, and the rest of him after his head
        if not b.hidden and b.pass == r then b.hidden, b.lift, b.loop = true, 0, nil b:push(r.into.ix, r.into.iy) end
        if b.pass == r then local l = b.trail[#b.trail] b:push(l.x, l.y + (r.rush or r.fast and T.after or r.speed) / pace * dt) end
        if s > r.len + b.n * GAP then self:followUp(r) end
        if s > r.len + (b.n + 2) * GAP then if b.pass == r then b.pass, b.hot = nil, false end table.remove(self.passes, i) end
      end
    end
  end
end
-- all of him is past the frog on this way: before the first breaks (T.alone) only now does the next door shine
function Latch:followUp(r)
  if r.followed then return end
  r.followed = true
  if self.breaks < T.alone and self.left >= 0 and not self.next then self.next = self.now end
end
-- nothing of his is on its way any more. keep: the doors stay open for what still hangs out of them
function Latch:still(keep)
  self.passes, self.next = {}, nil
  if not keep then self.doors = {} else for _, d in ipairs(self.doors) do if d.t < d.wait then d.life = d.t end end end
  for _, b in ipairs({ self, self.other }) do b.hot, b.pass, b.into = false, nil, nil end
end

function Latch:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  local px, a = player.x + player.w / 2, self.arena
  return move ~= "snap" or not self.hidden and (px >= self:middle() and px < a.x1 - 230 or px < self:middle() and px > a.x0 + 230) -- room to step back twice
end
function Latch:openFor() return self.openTime end
function Latch:begin(move)
  self.bites, self.passes, self.next, self.now = 0, {}, nil, 0
  if move == "weave" then
    self.times = self.times + 1
    self.whole = self:fast() and self.times % T.every == 0
    self.left = self.whole and T.all or T.passes[math.min(#T.passes, self.breaks + 1)]
  end
  self:go(move .. "Tell")
end

local MOVES = { "snap", "weave" } -- the last is what is left when nothing else fits (Boss:choose)
function Latch:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - UP - H / 2
  local function within(cx) return math.max(a.x0 + 45, math.min(a.x1 - 45, cx)) end
  self.close = (self.SOFT[st] or self.close) and st ~= "weave" and self:hurts(player)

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
  elseif st == "snapTell" then -- twice, coming after the frog, and then he runs
    local tell = self.bites == 0 and T.snap.tell or T.again
    if self:gapTo(player) > 45 and t < tell * pace * Boss.R.aimed then self.x = within(self:middle() + self.dir * T.lunge * dt) - W / 2 end
    if self:tell(player, tell) then Sound.play("whip", 0.8) self.bites = self.bites + 1 self:go("snap") end
  elseif st == "snap" then
    if t > T.snapTime then
      self.aim = nil
      if self.bites < 2 then self:go("snapTell")
      else
        self:face(player)
        self.left, self.whole, self.turn = 0, false, self
        self.passes[1] = { kind = "run", crouch = true, from = self:middle(), side = self.dir, into = self:wayOut(px, self.dir), body = self, began = 0, launch = T.burst }
        self:route(self.passes[1], px, 0)
        self:go("weave")
      end
    end

  elseif st == "weaveTell" then -- away through the nearest door, both of him
    self:leave(dt, self)
    if self.other then self.other.wait = 0 end
    if self.whole and math.floor(t / 0.08) ~= math.floor((t - dt) / 0.08) then Sound.play("tap", 0.8 + t * 0.3) end
    if t > (self.whole and 0.8 or 0.3) * pace and self.hidden and (not self.other or self.other.hidden) then self.next, self.turn = 0, nil self:go("weave") end
  elseif st == "weave" then self:thread(dt, player, pace)

  elseif st == "open" then
    self.y = math.min(ground, self.y + T.fall * dt)
    if t > self:openFor() then self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.x, self.y = within(self:middle() + self.vx * dt) - W / 2, math.min(ground, self.y + self.vy * dt)
    if t > 0.3 and self.y >= ground then
      self:land(0.08)
      if self:beaten() then self:go("dying") else self:go("down") end
    end
  elseif st == "down" then
    if t > Boss.R.broken then self:start("weave") end -- away through a door
  elseif st == "dying" then
    if t > 3 then self:go("dead") self.justDied = true end
  end

  if not self.hidden and not self.pass and self.state ~= "weave" then self:follow(dt) end
  local o = self.other
  if o and self.state ~= "weave" then
    if not o.hidden and o.y < ground and not o.into then o.y = math.min(ground, o.y + T.fall * dt) end
    if not self.DOWN[self.state] and self.state ~= "dying" then o.wait = o.wait - dt end
    if o.wait <= 0 or o.hidden then o:leave(dt, self) end
    if not o.hidden then o:follow(dt) end
  end
  if self.DOWN[self.state] or self.state == "dying" or self.state == "gap" or self.state == "snapTell" or self.state == "snap" then -- what hangs out of a ceiling comes down, and lies along the floor
    for _, of in ipairs({ self, o }) do for _, p in ipairs(of.trail) do
      if not p.hidden and not of.hidden and p.y < a.floor - UP - 1 then p.y = math.min(a.floor - UP, p.y + 800 * dt) p.x = math.max(a.x0 + 10, math.min(a.x1 - 10, p.x - of.dir * 420 * dt)) end
    end end
  end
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
      if not d.exit and fx:random(0, 1) < dt * 30 then -- light leaks out of the crack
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
  for _, b in ipairs({ self, self.other }) do if self:burning(b) and fx:random(0, 1) < dt * 26 then -- his feet, and what falls from his locks
    local x, y = b:ringAt(1 + math.floor(fx:random(0, 4.9)))
    fx:burst(x, y + 14, 1, 160)
  end end
end

function Latch:land(quake, x)
  self.quake = quake
  Sound.play("thud", 1.3)
  self:shards(x or self:middle(), self.arena.floor - 4, 6, 200)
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

-- the head of him doesn't jump from one direction to another, as the path does: it swings there, over the top if it can choose. Drawn only
local SWING = 32 -- radians a second
function Latch.swing(looks, angle, flip, clock)
  local dt = clock - (looks.at or -1)
  if dt < 0 or dt > 0.1 then looks.angle = nil end -- it was out of sight
  if looks.angle then
    local off = (angle - looks.angle + math.pi) % (2 * math.pi) - math.pi
    if math.abs(off) > math.pi - 0.1 then off = math.abs(off) * (math.cos(looks.angle) > 0 and -1 or 1) end
    local step = math.max(-SWING * dt, math.min(SWING * dt, off))
    if math.abs(off - step) > math.pi / 2 + 1e-3 then flip = looks.flip end -- mirrored halfway
    angle = looks.angle + step
  end
  looks.at, looks.angle, looks.flip = clock, angle, flip
  return angle, flip
end

function Latch:headPose()
  local st, t = self.state, self.t
  if st == "dead" or st == "sleep" or st == "dying" and t > 1.6 then return K.limp end
  if st == "down" or st == "flip" or st == "open" and (self.last[1] ~= "snap" or t > 0.15) or st == "dying" then return K.dazed + Boss.around(t, 5, 2) end
  if st == "snapTell" then return K.jaws + Boss.through(t, T.snap.tell * self:pace() * 0.7, 3) end
  if st == "snap" then return K.bite + math.min(2, t / T.snapTime * 2) end
  if st == "open" then return K.bite + 2 end
  return K.calm + Boss.around(t, 4, 2)
end

function Latch:drawBody()
  if self.other then self:drawHalf(self.other) end
  self:drawHalf(self)
end

function Latch:drawHalf(of)
  local st, t = self.state, self.t
  self:drawPieces(self:pieces(of), of.n, { limp = st == "dead" or st == "sleep" or st == "dying" and t > 1.6, over = self.DOWN[st] or st == "dying" or st == "dead" and self:beaten(),
    acts = of == self, hot = of.hot, looks = of == self and self.shows or of.looks, length = of.length })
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
  -- every piece of him is drawn for the way it points, so nothing is turned or stretched here; first the dark line round
  -- each, then all the legs behind, all the hide, and his plates and legs: only the line round the whole of him is left, so he is one
  -- long animal, and no row of beads
  for _, p in ipairs(pieces) do
    p.y = p.y + math.sin(self.clock * 6 - p.i * 0.7) * ((over or limp) and 0 or 0.8) -- a ripple down his back
    if p.i == 0 then p.angle, p.flip = Latch.swing(how.looks, p.angle, p.flip, self.clock) end
    p.x, p.y, p.way = math.floor(p.x + 0.5), math.floor(p.y + 0.5), Latch.way(p.angle, p.flip)
    if p.i == 0 then
      local key = how.hot and K.jaws + 2 or how.acts and self:headPose() or limp and K.limp or over and K.dazed + Boss.around(t, 5, 2) or K.calm + Boss.around(self.clock, 4, 2)
      if p.way > 0 then key = (key >= K.dazed and key < K.limp + 1 and K.falling or (how.hot or how.acts and self.ATTACK[st]) and K.lunging or K.turning) + p.way end
      p.n = self.figure:frame(how.looks, key, self.clock)
      if how.acts and not self.outlined then self.shown = { figure = self.figure, i = p.n, x = p.x, y = p.y, r = 0, sx = p.flip, sy = 1, row = 3 } end
    else
      p.n = self.figure:frame({}, p.i == last and K.tail + p.way * 4 + math.floor(Boss.around(t, 6, 4)) or limp and K["ring limp"] + p.way
        or K.ring + p.way * 8 + math.floor(Boss.around((over and t * 60 or how.length) / 7 + p.i * 2.6, 1, 8)), self.clock)
    end
  end
  for row = 0, 3 do
    for _, p in ipairs(pieces) do
      if row ~= 1 or p.i > 0 and p.i < last then
        local lit = 0.25 + 0.75 * math.min(1, (p.port or 99) / 40) -- it is dark behind a door
        lg.setColor(lit, lit, lit, how.alpha or 1)
        self.figure:draw(p.n, p.x, p.y, 0, p.flip, 1, nil, nil, row)
      end
    end
  end
  lg.setColor(1, 1, 1)
  if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
end

-- roughly the way he will take, while his door shines: a faint drift of light out of it. It tells low from high and where he is
-- bound, but it strays from his path, each time otherwise, so that it doesn't say where to stand to reach him on his way
local MOTE, STRAY, SCATTER = 24, 55, 26 -- how far apart its lights are, how far the whole of it is off to a side, and each of them
function Latch:drawThread(r, lighting, ox, oy)
  if not r.pts then return end
  local since, fx = self.now - r.began, self.fx
  local k = math.min(1, since / 0.12) * math.min(1, 1 - (self.now - r.launch) / 0.12) -- it goes out as he comes
  if k <= 0 then return end
  if not r.stray then r.stray, r.motes = fx:random(-STRAY, STRAY), {} end
  local a, reach = self.arena, r.len * math.min(1, since / 0.18)
  for i = 1, math.floor(reach / MOTE) do
    local m = r.motes[i]
    if not m then m = { fx:random(-1, 1), fx:random(-1, 1), fx:random(14, 26), fx:random(0.4, 1) } r.motes[i] = m end
    local x, y = Latch.point(r, i * MOTE)
    x = x + r.stray + m[1] * SCATTER
    y = math.min(a.floor - 12, y + m[2] * SCATTER + 5 * math.sin(self.clock * 3 + i * 1.7))
    if x > a.x0 and x < a.x1 and y > a.top then lighting:glowAt(x + ox, y + oy, m[3], 1, 0.8, 0.45, 0.42 * k * m[4]) end
  end
end

function Latch:drawGlow(lighting, ox, oy)
  local lg, a = love.graphics, self.arena
  for _, d in ipairs(self.doors) do
    if d.exit then
      if d.t < d.wait then lighting:glowAt(d.x + ox, d.y + oy, 26, 0.6, 0.75, 1, 0.45) end -- where he will go in: a cold light, and small
    elseif d.wait > 0 then
      local k = d.t < d.wait and d.t / d.wait or math.max(0, 1 - (d.t - d.wait) / 0.6)
      local x, y, out, u = d.x + ox, d.y + oy, OUT[d.gate.side], d.t - d.wait
      local seen = math.max(0, math.min(960, x))
      if u < 0 and math.abs(seen - x) > 20 then -- out of view: its light comes in at the edge of the screen, at its height
        for i = 0, 3 do lighting:glowAt(seen, y, 34 + 26 * i, 1, 0.75, 0.35, (0.35 + 0.65 * k) * (1 - i / 5)) end
      end
      for i = 0, 5 do lighting:glowAt(x + out[1] * i * 16, y + out[2] * i * 16, 40 + 5 * i, 1, 0.75, 0.35, (u < 0 and 0.2 + 0.6 * k or 0.3 * k) * (1 - i / 6)) end
      if u < 0 then -- light through the crack, a line as long as he is wide
        self.fx:stamp("crack", math.floor(k * 4 + 0.5) * 2 + (math.sin(d.t * 40) < 0 and 1 or 0), x, y, 1, TURN[d.gate.side])
      elseif u < 0.45 then self.fx:play("beam", u / 0.45, x, y, 1, TURN[d.gate.side]) end -- what falls out of an open one
    end
  end
  for _, r in ipairs(self.passes) do self:drawThread(r, lighting, ox, oy) end
  local function mark(x, u) -- where he will come down
    lg.setLineWidth(2) lg.setColor(1, 0.8, 0.42, 0.2 + 0.7 * u) lg.ellipse("line", x + ox, a.floor + oy, 44 * (1.6 - 0.6 * u), 6) lg.setLineWidth(1) lg.setColor(1, 1, 1)
  end
  for _, r in ipairs(self.passes) do if r.ring and not r.landed then mark(r.ring, math.min(1, (self.now - r.began) / (r.launch - r.began))) end end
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
        if self:burning(of) then lighting:glowAt(r.x + ox, r.y - 4 + oy, 13, 1, 0.75, 0.35, 0.45 + 0.3 * math.sin(self.clock * 12 - r.i)) end -- his keyholes burn: now he hurts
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
  for i = 1, 5 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 5, y = a.floor - 110, radius = 260, color = { 0.8 * k, 0.64 * k, 0.42 * k } } end
end

function Latch:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  for _, b in ipairs(self:boxes()) do love.graphics.rectangle("line", b.x, b.y, b.w, b.h) end
  if self.state == "snap" then love.graphics.rectangle("line", self:snapBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Latch

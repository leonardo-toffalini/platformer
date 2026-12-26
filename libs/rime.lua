local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Decor = require("libs.decor")
local Figure = require("libs.figure")
local smear = require("libs.smear")

-- Rime: a moth who hung herself up to sleep through one winter, and is still waiting to be told it is over. Four summers have gone by
-- above her since, and each ran down on her as resin: she wears it. Her call can be seen, and brings the amber down; where she falls, dust
-- off her wings runs along the floor. She fights in the air, and only an opening brings her to the ground: whoever has the double jump
-- needn't wait for one. She doesn't rest between one attack and the next, and the summers that are knocked off her don't lie down: they are
-- made of dust, look like her, and fly in between (Rime:summer). The fight is designed in concept/bosses/hollow.md, on the rules all bosses share (libs/boss.lua).
-- An optional boss: her light keeps the frog safe a little longer after it is hurt (warmTime in libs/player.lua).
local Rime = Boss:extend()
Rime.gives, Rime.learn = "warm", "After a hurt, you are safe for longer now"
Rime.theme = "rime"
Rime.MAGIC = "rime-magic"

local T = {
  wakeTime = 2.6, metTime = 0.8,
  health = 44, breakEvery = 8, coats = 3,  -- a coat of amber comes off with each break, and flies on its own from then on
  quicker = 0.05,                          -- each coat gone takes this share off the time of all she does
  gap = 0.25,                              -- between moves: shorter than the others' (Boss.R.gap)
  swoop = { tell = 0.74, from = 20, to = 480 },
  glide = { tell = 0.76, from = 20, to = 480 },
  hail = { tell = 0.6, from = -200, to = 1000 },
  drop = { tell = 0.74, from = -200, to = 1000 },
  wrap = { tell = 0.55, from = -200, to = 150 },
  links = { 4, 5, 6, 6 },                  -- so many attacks before she rests, by breaks
  beat = { swoop = 1.08, glide = 0.6, hail = 0.85, drop = 1, wrap = 0.55 }, -- after each of them the next begins this much later, if anybody is free to do it
  open = 1.2, long = 1.8,                  -- she is out of breath; and longer after all four summers
  every = 3, falls = 0.8,                  -- from the second break on, each so many-th time all four summers drop on the frog, this far apart
  summerFar = 300, summerFade = 0.3,       -- one of them gathers this far beside the frog
  stands = 7, riseSpeed = 1500, riseHigh = 300, riseFirst = 0.5, -- amber that fell stays in the floor so long, and at her next call shoots up again, that much before the new falls
  hoverHigh = 105, hoverFar = 230, hoverSpeed = 620, -- between moves: her feet over the frog's, and how far beside it
  swoopTime = 0.48, swoopPast = 270, wings = 26,      -- wings: they stand this far over her back
  glideHigh = 50, glideTime = 0.48, glidePast = 290,
  amberApart = 112, amberEach = 0.07, amberFall = 2600, amberWide = 22, amberHigh = 44, hailTime = 0.86,
  lead = 0.35,                             -- she hangs over where the frog will be this much later, and drops there
  dropFrom = 270, dropSpeed = 1700, waveSpeed = 620, waveLife = 0.53, waveHigh = 34, waveWide = 44,
  wrapTime = 0.16, wrapReach = 78, wrapHigh = 100, wrapFrom = 42,
  stepBack = 180,                          -- she only does it where the frog has so much room to a wall
  gravity = 1700,
}
Rime.T = T
Rime.CHAIN = {}
-- what may come after what. Not a swoop after a swoop: nobody is down again from the double jump by then
local NEXT = { swoop = { "glide", "hail", "drop" }, glide = { "swoop", "drop", "hail", "wrap" }, hail = { "swoop", "glide", "drop" }, drop = { "drop", "glide", "swoop", "wrap" }, wrap = { "swoop", "drop", "glide" } }
local ALONE = { swoop = true, glide = true, drop = true } -- what a summer can do

local W, H = 84, 58
local BODY = 32                            -- her middle above her feet
local K, amber -- the keys of her sheet (tools/spriteGen/rime.js), a set of rows for each coat; and her amber (rime-amber.js)
Rime.LIGHT, Rime.DUST = { 0.5, 1, 0.82 }, { 0.9, 0.72, 0.4 }

local function load()
  if amber then return end
  Rime.figure, amber = Figure.load("rime"), Figure.load("rime-amber")
  K = Rime.figure.keys
end

function Rime:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena, self.w, self.h = home, door, arena, W, H
  self:reset()
end

function Rime:reset()
  self:resetRules()
  self.x, self.y, self.dir, self.vx, self.vy = self.home.x - W / 2, self.arena.top + 40, -1, 0, 0
  self.coats, self.base, self.turn, self.tilt = T.coats, self.arena.floor, -1, 0
  self.shut, self.wall, self.opening, self.close = 0, nil, false, nil
  self.amber, self.waves, self.rings, self.bits, self.freed = {}, {}, {}, {}, {}
  self.wasX, self.wasY, self.goX, self.goY = self.x, self.y, 0, 0
  self.summers, self.left, self.due, self.times, self.falling, self.openTime, self.found = {}, 0, 0, 0, false, T.open, nil
  self:go("sleep")
end

function Rime:fast() return self.coats == 0 end
function Rime:worn() return T.coats - self.coats end

Rime.SOFT = { sleep = true, wake = true, gap = true, open = true, flip = true, down = true, hail = true, dying = true, dead = true }
Rime.ATTACK = { swoop = true, glide = true, drop = true, wrap = true }
Rime.UNHURT = { sleep = true, wake = true, dying = true, dead = true }
Rime.DOWN = { flip = true, down = true }
for _, m in ipairs({ "swoop", "glide", "hail", "drop", "wrap" }) do Rime.SOFT[m .. "Tell"] = true end -- she flies into place past the frog
function Rime:isSolidToPlayer() return self.state ~= "dead" and self.state ~= "sleep" end
local touching = Boss.touching

function Rime:wrapBox()
  local long = W / 2 + T.wrapReach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + H - T.wrapHigh, long, T.wrapHigh
end

function Rime:hurts(p)
  if self.state == "swoop" then return touching(p, self.x, self.y - T.wings, W, H + T.wings) end
  return Boss.hurts(self, p) or self.state == "wrap" and touching(p, self:wrapBox())
end

-- the amber, and the dust along the floor
function Rime:cageHits(x, y, w, h)
  local box = { x = x, y = y, w = w, h = h }
  for _, w in ipairs(self.summers) do if self.ATTACK[w.state] and not w.gone and w:hurts(box) then return { x = w:middle(), what = "summer " .. w.state } end end
  for _, i in ipairs(self.amber) do if i.vy and touching(box, i.x - T.amberWide / 2, i.y, T.amberWide, T.amberHigh) then return i end end
  for _, v in ipairs(self.waves) do if touching(box, v.x - T.waveWide / 2, self.arena.floor - T.waveHigh, T.waveWide, T.waveHigh) then return v end end
end

function Rime:shards(x, y, n, speed)
  for i = 1, n do
    self.bits[#self.bits + 1] = { x = x + (love.math.random() - 0.5) * 30, y = y, t = 0, life = 0.4 + love.math.random() * 0.6, size = 2 + 2 * (i % 2),
      vx = (love.math.random() - 0.5) * speed, vy = -love.math.random() * speed }
  end
end

function Rime:turnOver(player)
  self.amber, self.waves, self.rings, self.left, self.falling = {}, {}, {}, 0, false
  for _, w in ipairs(self.summers) do w.gone = w.gone or 0 end
  self.coats = math.max(0, self.coats - 1)
  Sound.play("crack", 1.3)
  self:shards(self:middle(), self.y + H / 2, 26, 460)
  self.vx, self.vy, self.quake = self:thrown(player) * 140, -300, 0.12
  self:go("flip")
end

function Rime:soulAt() return self:middle(), self.arena.floor - 60 end
function Rime:release() -- the summers go up as dust, and the way out opens
  self.opening = true
  for i = 1, 40 do self.freed[i] = { x = self.arena.x0 + (self.arena.x1 - self.arena.x0) * ((i * 0.618) % 1), t = -(i % 7) * 0.2, seed = i * 1.3 } end
end

---------------------------------------------------------------- one attack after another

function Rime:begin(move) self.goal = nil self:go(move .. "Tell") end

-- so many attacks from now on, before she rests. first: the one it starts with
function Rime:string(first)
  self.times = self.times + 1
  self.falling = self:worn() >= 2 and self.times % T.every == 0
  self.left, self.due, self.first = self.falling and 4 or T.links[math.min(#T.links, self:worn() + 1)], 0, first
  self.openTime = self.falling and T.long or T.open
end
-- what comes next, by her or by a summer
function Rime:pick(player, who)
  local px = player.x + player.w / 2
  if self.falling then return "drop" end
  if self.first then return self.first end
  local fit = {}
  for _, m in ipairs(self.before and NEXT[self.before] or { "swoop", "glide", "hail", "drop", "wrap" }) do
    if (who == self or ALONE[m]) and who:fits(m, player) and (m ~= "wrap" or px > self.arena.x0 + T.stepBack and px < self.arena.x1 - T.stepBack) and not (m == self.before and m == self.earlier) then fit[#fit + 1] = m end
  end
  return fit[1] and fit[love.math.random(#fit)] or "drop"
end
-- the next one begins as soon as it is due and somebody is free. The last is always her own
function Rime:link(dt, player)
  self.due = self.due - dt
  if self.left < 1 or self.due > 0 then return end
  local last, who = self.left == 1, nil
  local flying = 0
  for _, w in ipairs(self.summers) do if not w.gone then flying = flying + 1 end end
  if self.state == "gap" and (last or not self.falling) then who = self
  elseif not last and flying < self:worn() then who = self:summer(player) end
  if not who then return end
  local move = self:pick(player, who)
  self.earlier, self.before, self.first = self.before, move, nil
  self.left, self.due = self.left - 1, (self.falling and T.falls or T.beat[move]) * self:pace()
  if who == self then self:start(move) else self.summers[#self.summers + 1] = who who.move = move who:begin(move) end
end
function Rime:finish() -- of an attack
  self.vy = 0
  if self.left > 0 then self:go("gap") else self:go("open") end
end
function Rime:openFor() return self.openTime end

-- so far beside the frog, on her side of it (or the other), if the room reaches that far there
function Rime:beside(px, far, other)
  local side = (self:middle() < px) == not other and -1 or 1
  local x = px + side * far
  if x < self.arena.x0 + W / 2 or x > self.arena.x1 - W / 2 then x = px - side * far end
  return x
end

-- a summer that was knocked off her: it does what she does, once, and is dust again. A poke is enough for it
function Rime:summer(player)
  local px = player.x + player.w / 2
  local x = self:beside(px, T.summerFar, true) -- over there, where she isn't
  local dir = x < px and 1 or -1
  local w = setmetatable({ of = self, coats = T.coats, base = self.base, x = x - W / 2, y = self.base - 150 - H, dir = dir, turn = dir, tilt = 0, vx = 0, vy = 0,
    goX = 0, goY = 0, shows = {}, age = 0, pace = function() return self:pace() end, finish = function(w) w.gone = 0 end }, { __index = self })
  w.wasX, w.wasY = w.x, w.y
  Sound.play("shiver", 1.4)
  self.fx:ring(w:middle(), w.y + H / 2, 70)
  return w
end

-- the tongue: against her, or against one of the summers (main.lua)
function Rime:hitAt(x, y, w, h)
  local tongue = { x = x, y = y, w = w, h = h }
  self.found = nil
  if touching(tongue, self.x, self.y, W, H) then return self end
  for _, o in ipairs(self.summers) do if not o.gone and touching(tongue, o.x, o.y, W, H) then self.found = o return o end end
end
function Rime:hit(player)
  local o = self.found
  self.found = nil
  if not o then return Boss.hit(self, player) end
  o.gone = 0
  self:shards(o:middle(), o.y + H / 2, 16, 380)
  self.fx:burst(o:middle(), o.y + H / 2, 16, 420)
  Sound.play("crack", 1.7)
  return "bounced" -- she feels nothing of it
end

-- what she does in an attack, and what a summer does (self: either)
function Rime:act(dt, player)
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - H
  local function within(x) return math.max(a.x0, math.min(a.x1 - W, x)) end
  local settled = self.move and st == self.move .. "Tell" and t >= T[self.move].tell * pace * Boss.R.aimed
  if player.grounded and not settled and not self.ATTACK[st] then self.base = math.min(a.floor, player.y + player.h) end -- to where the frog stands, shelves too
  local base = self.base
  if st == "swoopTell" or st == "glideTell" then
    local low = st == "glideTell"
    if not settled then self.stand = self:beside(px, T.hoverFar) end -- a run-up away from the frog
    self:fly(self.stand, base - (low and T.glideHigh or 150), 760, dt) -- up for one, and level with a jump for the other
    if self:tell(player, T[self.move].tell) then
      self.fromX, self.fromY = self.x, self.y
      self.goal = within(self.aim + self.dir * (low and T.glidePast or T.swoopPast) - W / 2)
      Sound.play("whip", low and 0.8 or 0.6)
      self:go(self.move)
    end
  elseif st == "swoop" then
    local u = math.min(1, t / (T.swoopTime * pace))
    self.x = self.fromX + (self.goal - self.fromX) * u
    local k = math.min(1, u / 0.36)
    self.y = self.fromY + (base - H - self.fromY) * math.sin(k * math.pi / 2)
    if u >= 1 then self:finish() end
  elseif st == "glide" then
    local u = math.min(1, t / (T.glideTime * pace))
    self.x, self.y = self.fromX + (self.goal - self.fromX) * u, base - T.glideHigh - H
    if u >= 1 then self:finish() end

  elseif st == "hailTell" then
    self:fly(self:middle(), base - 170, 300, dt)
    if self:tell(player, T.hail.tell) then
      Sound.play("whip", 1.6)
      for i = 0, 2 do self.rings[#self.rings + 1] = { x = self:middle(), y = self.y + 20, t = -0.09 * i } end
      local up = false
      for _, i in ipairs(self.amber) do if i.stood then i.stood, i.up, i.wait, up = nil, true, 0.05, true end end -- first what stands in the floor goes up again
      for _, i in ipairs(self.amber) do if not i.up then i.wait = (up and T.riseFirst or 0.08) + math.abs(i.n) * T.amberEach end end
      self.calls = (up and T.riseFirst or 0) + (self.left > 0 and 0.2 or T.hailTime * pace)
      self.quake = 0.1
      self:go("hail")
    elseif not settled then -- it grows over the frog, and to both sides of it
      for n = #self.amber, 1, -1 do if not self.amber[n].stood and not self.amber[n].wait then table.remove(self.amber, n) end end
      for n = -6, 6 do
        local x = self.aim + n * T.amberApart
        if x > a.x0 + 8 and x < a.x1 - 8 then self.amber[#self.amber + 1] = { x = x, y = x > self.door.x and x < self.door.x + self.door.w and self.door.y + self.door.h or a.top, n = n } end -- also from the roots over the way in
      end
    end
  elseif st == "hail" then
    if t > self.calls then self:finish() end

  elseif st == "dropTell" then
    if not settled then self.over = within(px + player.vx * T.lead - W / 2) + W / 2 end
    self:fly(self.over, math.min(base - T.dropFrom, a.floor - T.dropFrom), 1100, dt)
    if self:tell(player, T.drop.tell) then self:go("drop") end
  elseif st == "drop" then
    local down = self.y >= ground -- for one step she still hurts where she fell: she is too quick to be seen in the frog otherwise
    self.y = math.min(ground, self.y + T.dropSpeed / pace * dt)
    if down then
      Sound.play("thud", 0.9)
      if self.of then self.of.quake = 0.08 else self.quake = 0.2 end
      self:shards(self:middle(), a.floor - 4, 14, 300)
      if not self.of then for d = -1, 1, 2 do self.waves[#self.waves + 1] = { x = self:middle(), dir = d, t = 0 } end end -- only she sends the dust
      self:finish()
    end

  elseif st == "wrapTell" then
    if not settled then self:face(player) self:fly(px - self.dir * (W / 2 + 13 + T.wrapFrom), base, 520, dt) end
    if self:tell(player, T.wrap.tell) then Sound.play("whip", 0.7) self:go("wrap") end
  elseif st == "wrap" then
    if t > T.wrapTime then self:finish() end
  end
end

function Rime:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, pace, a = self.state, self.t, self:pace(), self.arena
  local px, ground = player.x + player.w / 2, a.floor - H
  local function within(x) return math.max(a.x0, math.min(a.x1 - W, x)) end
  self.close = (self.SOFT[st] or self.close) and touching(player, self.x, self.y, W, H)
  self:act(dt, player)
  local base = self.base

  if st == "sleep" then
    if player.y > a.top + 200 then
      self:go("wake")
      self:shutDoor(solids)
    end
  elseif st == "wake" then
    if not self.met and t > 1.2 and t - dt <= 1.2 then Sound.play("crack", 1.5) self:shards(self:middle(), self.y + 20, 14, 200) end
    if t > (self.met and 0.3 or 1.5) then self:face(player) self:fly(self:middle(), a.floor - T.hoverHigh - 120, 260, dt) end
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    self:fly(self:beside(px, T.hoverFar), base - T.hoverHigh + math.sin(t * 6) * 8, T.hoverSpeed, dt)
    if self.left < 1 and t > T.gap + (self.mercy and Boss.R.mercy or 0) then self.mercy, self.before = false, nil self:string() end

  elseif st == "open" then
    self.vy = self.vy + T.gravity * dt
    self.y = math.min(ground, self.y + self.vy * dt)
    if t > self:openFor() then self.vy = 0 self:go("gap") end
  elseif st == "flip" then
    self.vy = self.vy + T.gravity * dt
    self.x, self.y = within(self.x + self.vx * dt), math.min(ground, self.y + self.vy * dt)
    if t > 0.3 and self.y >= ground then
      Sound.play("thud", 1.2)
      self.quake = 0.08
      if self:beaten() then self:go("dying") else self:go("down") end
    end
  elseif st == "down" then
    if t > Boss.R.broken then self:string("drop") self:go("gap") end
  elseif st == "dying" then
    if t > 3 then self:go("dead") self.justDied = true end
  end

  if not self.DOWN[self.state] and not self.UNHURT[self.state] then self:link(dt, player) end
  for i = #self.summers, 1, -1 do
    local w = self.summers[i]
    w.t, w.age = w.t + dt, w.age + dt
    if w.gone then w.gone = w.gone + dt if w.gone > T.summerFade then table.remove(self.summers, i) end
    else w:act(dt, player) w:sway(dt) end
  end

  for i = #self.amber, 1, -1 do
    local c = self.amber[i]
    if c.wait then
      c.wait = c.wait - dt
      if c.wait <= 0 and c.up then
        c.vy = -T.riseSpeed
        c.y = c.y + c.vy * dt
        if c.y < a.floor - T.riseHigh then self:shards(c.x, c.y, 3, 160) table.remove(self.amber, i) end
      elseif c.wait <= 0 then
        c.vy = (c.vy or 0) + T.amberFall * dt
        c.y = c.y + c.vy * dt
        if c.y + T.amberHigh > a.floor then
          self:shards(c.x, a.floor - 6, 5, 200)
          if math.abs(c.n) < 2 then Sound.play("tap", 1.6) end
          if self:worn() > 0 then c.wait, c.vy, c.y, c.stood = nil, nil, a.floor - T.amberHigh, 0 else table.remove(self.amber, i) end
        end
      end
    elseif c.stood then
      c.stood = c.stood + dt
      if c.stood > T.stands then table.remove(self.amber, i) end
    end
  end
  for i = #self.waves, 1, -1 do
    local w = self.waves[i]
    w.t, w.x = w.t + dt, w.x + w.dir * T.waveSpeed / pace * dt
    if w.t > T.waveLife or w.x < a.x0 or w.x > a.x1 then table.remove(self.waves, i) end
  end
  for i = #self.rings, 1, -1 do self.rings[i].t = self.rings[i].t + dt if self.rings[i].t > 0.7 then table.remove(self.rings, i) end end
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t, b.vy = b.t + dt, b.vy + 1000 * dt
    b.x, b.y = b.x + b.vx * dt, math.min(a.floor - 2, b.y + b.vy * dt)
    if b.t > b.life then table.remove(self.bits, i) end
  end
  for _, f in ipairs(self.freed) do f.t = f.t + dt end

  self:sway(dt)
  self:updateDoor(solids, dt)
  self:flourish(dt)
  self:live(dt)
end

-- how she leans and turns as she flies
function Rime:sway(dt)
  self.goX, self.goY = (self.x - self.wasX) / dt, (self.y - self.wasY) / dt
  self.wasX, self.wasY = self.x, self.y
  if not self.shows.from then self.turn = math.max(-1, math.min(1, self.turn + self.dir * 12 * dt)) end -- only drawn; not in the middle of getting into another pose
  local lean = (self.state == "gap" or self.state:sub(-4) == "Tell") and math.max(-0.25, math.min(0.25, self.goX * 0.0009)) or self.state == "swoop" and self.dir * math.max(0, math.min(0.6, self.goY / 700)) or 0
  self.tilt = self.tilt + (lean - self.tilt) * (1 - math.exp(-12 * dt))
end

function Rime:heart() return self:middle(), self.y + H - BODY end
function Rime:eye() return self:middle() + self.dir * 10, self.y + ((self.state == "drop" or self.state == "dropTell" and self.t > 0.36) and -42 or 0) end -- higher once she has folded up to drop (Rime:pose)

function Rime:flourish(dt)
  local fx, st, a, d = self.fx, self.state, self.arena, self.dir
  local x, y = self:middle(), self.y + H - BODY
  if st ~= self.lastState then
    if st == "wrap" then
      fx:arc(x, self.y + H - 44, T.wrapReach + 34, d > 0 and -1.8 or math.pi + 1.8, d > 0 and 0.7 or math.pi - 0.7, 36)
      fx:puffs(x + d * 50, self.y + H, 8, 260, d)
    elseif st == "flip" then
      for i = 1, 12 do fx:ember(x + fx:random(-50, 50), y + fx:random(-40, 30), 60) end
    elseif st == "hail" then fx:burst(x + d * 8, self.y + 10, 18, 520, d > 0 and 0 or math.pi, 0.6) end
    self.lastState = st
  end
  if (st == "swoop" or st == "glide" or st == "drop") and fx:random(0, 1) < dt * 40 then -- dust off her wings
    fx:add({ kind = "puff", x = x + fx:random(-60, 60), y = y + fx:random(-20, 24), vx = -self.goX * 0.1, vy = fx:random(-20, 40), drag = 1.5, life = fx:random(0.4, 0.9), size = fx:random(3, 8) })
  end
  for _, w in ipairs(self.summers) do -- they come out of dust, are dust, and go as dust
    if fx:random(0, 1) < dt * (w.gone and 90 or 45) then fx:add({ kind = "puff", x = w:middle() + fx:random(-50, 50), y = w.y + fx:random(-10, H), vx = -w.goX * 0.12, vy = fx:random(-20, 50), drag = 1.5, life = fx:random(0.3, 0.8), size = fx:random(3, 8) }) end
  end
  for _, c in ipairs(self.amber) do
    if c.vy and fx:random(0, 1) < dt * 30 then fx:burst(c.x, c.y, 1, 70) end
    if c.vy and c.vy > 0 and c.y + T.amberHigh + c.vy * dt * 1.2 > a.floor then fx:burst(c.x, a.floor - 6, 5, 320, -math.pi / 2, 1) fx:puffs(c.x, a.floor, 3, 130) end
  end
  for _, w in ipairs(self.waves) do
    if fx:random(0, 1) < dt * 40 then fx:burst(w.x, a.floor - 14, 1, 240, -math.pi / 2, 0.8) end
    if fx:random(0, 1) < dt * 26 then fx:puffs(w.x - w.dir * 20, a.floor, 1, 50, -w.dir) end
  end
end

---------------------------------------------------------------- drawing

function Rime:pose()
  local st, t, pace, through, around = self.state, self.t, self:pace(), Boss.through, Boss.around
  local function flap(rate) return K.flap + around(t, rate, 6) end
  if st == "sleep" then return K.hang + around(t, 0.7, 2)
  elseif st == "wake" then
    if self.met or t > 1.5 then return flap(14) end
    return K.stir + (t < 0.6 and t / 0.6 or 1 + through(t - 0.6, 0.8, 3))
  elseif st == "swoopTell" then return t < 0.16 and flap(16) or K.rear + through(t - 0.16, 0.35, 3)
  elseif st == "swoop" then return K.plunge + 2 * math.max(0, math.min(1, self.tilt * self.dir / 0.6)) -- as steep as she falls
  elseif st == "glideTell" then return t < 0.22 and flap(16) or K.glide + around(t, 8, 2)
  elseif st == "glide" then return K.glide + around(t, 8, 2)
  elseif st == "hailTell" then return t < 0.3 and flap(16) or K.breath + through(t - 0.3, T.hail.tell * pace - 0.4, 2)
  elseif st == "hail" then return K.call + around(t, 14, 2)
  elseif st == "dropTell" then return t < 0.36 and flap(18) or K.bell + through(t - 0.36, 0.3, 2)
  elseif st == "drop" then return K.bell + 1
  elseif st == "wrapTell" then return t < 0.1 and flap(16) or K.spread + through(t - 0.1, 0.38, 3)
  elseif st == "wrap" then return K.wrap + math.min(1, t / 0.1)
  elseif st == "open" then
    if self.move == "drop" then return K.stuck + around(t, 6, 2) end
    if self.y + H < self.arena.floor - 2 then return flap(10) end
    return K.pant + around(t, 5, 4)
  elseif st == "flip" then return K.tumble + t * 7 / (2 * math.pi) * 12 % 12
  elseif st == "down" then return t < 1.8 and K.limp + around(t, 2, 2) or K.pant + around(t, 8, 4)
  elseif st == "dying" then return t < 1.4 and K.pant + around(t, 4, 4) or K.limp + 1
  elseif st == "dead" then return K.limp + 1 end
  return flap(13)
end

function Rime:drawBody()
  local st, t, key, K = self.state, self.t, self:pose(), self.figure.keys
  local x, y, face = math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5), self.turn < 0 and -1 or 1
  if st == "wake" and t > 0.3 and t < 1.5 and not self.met then x = x + math.floor(math.sin(t * 75) * 1.6 + 0.5) end
  if st == "dropTell" and t > 0.4 then x = x + math.floor(math.sin(t * 95) * 1.6 + 0.5) end
  if key >= K.flap and key < K.flap + 6 then -- turning round and leaning are pictures of their own
    local lean = self.tilt * face
    if math.abs(self.turn) < 0.85 then key = K.turn + 2 * (1 - math.abs(self.turn))
    elseif lean > 0.11 then key = key - K.flap + K.forth elseif lean < -0.11 then key = key - K.flap + K.back end
  end
  self:put(key, x, y, 0, face, 1, nil, nil, self.coats)
end

function Rime:draw()
  local lg, a = love.graphics, self.arena
  if self.shut > 0 then Decor.roots(self.door, self.shut) end
  if self:isSolidToPlayer() and self.y + H < a.floor - 4 then -- how high she is
    lg.setColor(1, 1, 1)
    self.fx:play("shadow", math.min(1, 0.4 + (a.floor - self.y - H) / 400), self:middle(), a.floor - 1)
  end
  self.fx:draw(a.x0, a.x1)
  lg.setColor(1, 1, 1)
  local calling = self.state == "hailTell"
  local growing = calling and math.min(1, self.t / (T.hail.tell * self:pace()) * 1.1) or 1
  for _, c in ipairs(self.amber) do
    if c.stood or c.up then -- a stump in the floor, until she calls it
      local tall = c.up and 1 or 0.4 + (calling and 0.25 * math.min(1, self.t / 0.4) or 0)
      lg.setColor(1, 1, 1, c.stood and math.min(1, (T.stands - c.stood) * 2) or 1)
      amber:sunk(amber.tags[1][5], math.floor(c.x + (calling and c.stood and math.sin(self.t * 90 + c.x) * 1.4 or 0)), math.floor(c.y + T.amberHigh), (1 - tall) * T.amberHigh)
    else
    local shake = c.wait and not c.vy and math.sin(self.t * 90 + c.n) * 1.4 or 0
    for j = c.vy and 3 or 0, 1, -1 do lg.setColor(1, 0.8, 0.4, 0.34 - 0.08 * j) amber:draw(amber.tags[1][5], math.floor(c.x), math.floor(c.y - c.vy * 0.016 * j)) end
    lg.setColor(1, 1, 1)
    amber:draw(1 + math.floor(growing * (amber.tags[1][5] - 1) + 0.5), math.floor(c.x + shake), math.floor(c.y))
    end
  end
  for _, w in ipairs(self.waves) do
    lg.setColor(1, 1, 1, math.min(1, (T.waveLife - w.t) * 6))
    amber:draw(amber.tags[2][4] + math.floor(w.t * 30) % amber.tags[2][5], math.floor(w.x), a.floor, 0, w.dir, math.min(1, w.t * 8, (T.waveLife - w.t) * 6), 32, 72)
  end
  lg.setColor(1, 1, 1)
  for _, w in ipairs(self.summers) do self:drawSummer(w) end
  local speed = math.sqrt(self.goX ^ 2 + self.goY ^ 2)
  local long = self.ATTACK[self.state] and self.state ~= "wrap" and math.min(44, (speed - 220) * 0.06) or 0
  if long > 3 then smear(math.floor(self:middle() + 0.5), math.floor(self.y + H + 0.5) - BODY, self.goX / speed * long, self.goY / speed * long, math.floor(self.t * 20), function() self:drawBody() end, self.LIGHT)
  else -- her wings don't reach into the floor
    self:indoors(function() self:drawBody() end)
  end
  for _, b in ipairs(self.bits) do
    lg.setColor(1, 0.8, 0.4, math.min(1, (b.life - b.t) * 4))
    lg.rectangle("fill", math.floor(b.x), math.floor(b.y), b.size, b.size)
  end
  lg.setColor(1, 1, 1)
end

-- one of the summers: her shape in dust, without her colors
local dust
function Rime:drawSummer(w)
  local lg = love.graphics
  dust = dust or lg.newShader("vec4 effect(vec4 c, Image t, vec2 p, vec2 s) { vec4 q = Texel(t, p); float l = dot(q.rgb, vec3(0.3, 0.5, 0.2)); return vec4(mix(vec3(0.5, 0.27, 0.08), vec3(1.0, 0.9, 0.62), smoothstep(0.08, 0.6, l)), q.a) * c; }")
  local k = math.min(1, w.age / 0.25) * (w.gone and math.max(0, 1 - w.gone / T.summerFade) or 1)
  local speed = math.sqrt(w.goX ^ 2 + w.goY ^ 2)
  local x, y = w.x, w.y
  self:indoors(function()
    lg.setShader(dust)
    for i = speed > 260 and 2 or 0, 0, -1 do
      w.x, w.y = x - w.goX * 0.03 * i, y - w.goY * 0.03 * i
      lg.setColor(1, 1, 1, k * (i == 0 and 0.85 or 0.3 - 0.1 * i))
      w:drawBody()
    end
    lg.setShader()
  end)
  w.x, w.y = x, y
  lg.setColor(1, 1, 1)
end

function Rime:drawGlow(lighting, ox, oy)
  local lg, st, a = love.graphics, self.state, self.arena
  for _, r in ipairs(self.rings) do -- her call
    if r.t > 0 then
      local u = r.t / 0.7
      lg.setColor(1, 1, 1)
      self.fx:circle(r.x + ox, r.y + oy, 16 + 560 * u, u)
    end
  end
  if st == "hailTell" then
    local k = math.min(1, self.t / 0.5)
    for i = 1, 6 do -- breath drawn in
      local far, w = 1 - (self.t * 1.8 + i * 0.31) % 1, i * 2.2
      lg.setColor(1, 1, 1, k)
      self.fx:stamp("spark", self.fx.way(w + math.pi) * 3 + (far > 0.6 and 2 or 1), self:middle() + self.dir * 8 + math.cos(w) * 100 * far + ox, self.y + 10 + math.sin(w) * 70 * far + oy)
    end
    for _, c in ipairs(self.amber) do lighting:glowAt(c.x + ox, c.y + 30 + oy, 22, 1, 0.72, 0.3, 0.5 * k) end
  elseif st == "dropTell" or st == "drop" then
    local k = st == "drop" and 1 or math.min(1, self.t / (T.drop.tell * self:pace()))
    lg.setColor(1, 1, 1)
    self.fx:play("target", k, self:middle() + ox, a.floor - 2 + oy)
  end
  for _, w in ipairs(self.summers) do if not w.gone then
    local drop = w.move == "drop"
    lighting:glowAt(w:middle() + ox, w.y + H / 2 + oy, 80, 1, 0.72, 0.3, 0.5 * math.min(1, w.age * 4))
    local ex, ey = w:eye()
    lighting:glowAt(ex + ox, ey + oy, 18, 0.4, 1, 0.8, 0.75 * math.min(1, w.t * 3))
    if drop then lg.setColor(1, 1, 1) self.fx:play("target", w.state == "drop" and 1 or math.min(1, w.t / (T.drop.tell * self:pace())), w:middle() + ox, a.floor - 2 + oy) end
  end end
  if st == "hailTell" then for _, c in ipairs(self.amber) do if c.stood then lighting:glowAt(c.x + ox, a.floor - 12 + oy, 26, 1, 0.72, 0.3, 0.8 * math.min(1, self.t * 3)) end end end
  if st:sub(-4) == "Tell" then -- her eyes warn
    local ex, ey = self:eye()
    lighting:glowAt(ex + ox, ey + oy, 18, 0.4, 1, 0.8, 0.75 * math.min(1, self.t * 3))
  end
  for _, c in ipairs(self.amber) do if c.vy then lighting:glowAt(c.x + ox, c.y + 26 + oy, 16, 1, 0.72, 0.3, 0.45) end end
  for _, w in ipairs(self.waves) do lighting:glowAt(w.x + ox, a.floor - 12 + oy, 34, 1, 0.72, 0.3, 0.5 * math.min(1, (T.waveLife - w.t) * 6)) end
  for _, f in ipairs(self.freed) do
    if f.t > 0 and f.t < 7 then lighting:glowAt(f.x + math.sin(f.t * 1.4 + f.seed) * 22 + ox, a.floor - 10 - f.t * (50 + f.seed % 3 * 16) + oy, 7, 1, 0.72, 0.3, 0.8 * math.min(1, f.t, 7 - f.t)) end
  end
  self:drawLight(lighting, ox, oy)
end

function Rime:addLights(list)
  local a, k = self.arena, self.state == "dead" and 0.5 or 1
  list[#list + 1] = { x = self:middle(), y = self.y + 20, radius = 230, color = { 0.5 * k, 0.46 * k, 0.4 * k } }
  for i = 1, 5 do list[#list + 1] = { x = a.x0 + (a.x1 - a.x0) * (i - 0.5) / 5, y = a.top + 150 + (i % 2) * 130, radius = 260, color = { 0.46, 0.4, 0.34 } } end
  for _, w in ipairs(self.waves) do list[#list + 1] = { x = w.x, y = a.floor - 16, radius = 90, color = { 0.8, 0.6, 0.3 } } end
  for i = 1, #self.amber, 2 do list[#list + 1] = { x = self.amber[i].x, y = self.amber[i].y + 24, radius = 90, color = { 0.7, 0.52, 0.26 } } end
end

function Rime:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, W, H)
  if self.state == "wrap" then love.graphics.rectangle("line", self:wrapBox()) end
  love.graphics.setColor(1, 1, 1)
end

return Rime

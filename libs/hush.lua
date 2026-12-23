local Boss = require("libs.boss")
local Sound = require("libs.sound")
local Figure = require("libs.figure")

-- Hush, the Keeper: a bullfrog as big as a room, who holds the stray lights in his throat and hums with his mouth shut. The fight is
-- designed in concept/bosses/cradlewood.md, on the rules all bosses share (libs/boss.lua). He has the frog's own moves, each ten
-- times as large: the poke, the swipe, the jump, the swallow. He never walks. The room is wherever he isn't.
-- While his throat is swollen it counts twice. From his second break on he is faster, joins his moves in twos, swallows, and lands
-- so hard that the floor runs away from him in waves. Beaten, he opens his mouth and lets them all go.
local Hush = Boss:extend()
Hush.flash = 0.45 -- how white a hit turns him (libs/impact.lua): all white, a body this big would dazzle
Hush.gives, Hush.learn = "wall", "Hold toward a wall to cling, and jump off it"

local T = {
  wakeTime = 2.6, metTime = 0.8,        -- the greeting, and how long he takes once he knows you
  health = 60, breakEvery = 10,
  faster = 0.85,                        -- from the second break on, tells and attacks take this much of their time
  -- each move: how long its tell and its opening are, and the distances between the two bodies it starts from
  lash = { tell = 0.7, open = 0.9, from = 20, to = 430 },
  swipe = { tell = 0.9, open = 0.85, from = -300, to = 70 },
  leap = { tell = 0.7, open = 1.1, from = -300, to = 1000 },
  bellow = { tell = 1.0, open = 2.7, from = -300, to = 1000 },
  swallow = { tell = 0.7, open = 1.3, from = 90, to = 1000 },
  lashReach = 480, lashHigh = 24, lashOut = 0.18, lashBack = 0.16,
  swipeTime = 0.22, swipeReach = 80, swipeHigh = 150, room = 150,
  leapTime = 0.95, leapHigh = 270, pocket = 40, -- he never lands closer to a wall than this: a frog fits in there
  waveSpeed = 340, waveHigh = 26, waveLife = 1.1,
  lights = 4, every = 0.6, warn = 0.6, fall = 0.22, lightWide = 34,
  pull = 190, pullTime = 1.2, bite = 50, biteTime = 0.12,
  throat = 2,                           -- a hit on it counts this often
}
Hush.T = T
Hush.CHAIN = { lash = "leap", leap = "swipe", swipe = "lash" }
local FIRST, SECOND = { "lash", "swipe", "bellow", "leap" }, { "lash", "swipe", "bellow", "swallow", "leap" }

Hush.SOFT = { sleep = true, wake = true, open = true, back = true, let = true, dead = true }
Hush.ATTACK = { lash = true, swipe = true, leap = true, swallow = true, bite = true }
Hush.UNHURT = { sleep = true, wake = true, let = true, dead = true }
Hush.DOWN = { back = true }

local W, H = 230, 170                   -- his body; the feet, the nose and the lily don't count
local CEILING = 32
local figure, K                         -- his pictures, and the first key of each animation

Hush.LIGHT, Hush.DUST = { 1, 0.82, 0.4 }, { 0.5, 0.54, 0.42 }

local function load()
  figure = Figure.load("hush")
  K = figure.keys
end

function Hush:new(home, _, door, arena)
  load()
  self.figure = figure
  self.home, self.door, self.arena = home, door, arena
  self.w, self.h = W, H
  self:reset()
end

function Hush:reset()
  self:resetRules()
  self.breaks, self.lights, self.waves, self.freed = 0, {}, {}, {}
  self.dir, self.turn, self.cx, self.by = -1, -1, self.home.x, self.home.y
  self.shut, self.wall, self.opening = 0, nil, false
  self:place()
  self:go("sleep")
end

function Hush:place() self.x, self.y = self.cx - W / 2, self.by - H end
function Hush:within(x) return math.max(self.arena.x0 + W / 2, math.min(self.arena.x1 - W / 2, x)) end
function Hush:fast() return self.breaks >= 2 end
function Hush:isSolidToPlayer() return not (self.state == "sleep" or self.state == "let" or self.state == "dead") end

-- a chain leaves the frog no opening to get clear of him in, so his body doesn't hurt while he winds up the second move
function Hush:isHarmless() return Boss.isHarmless(self) or self.chained and self.state:find("Tell") ~= nil end

-- what is in front of him: long and high, from his middle on
function Hush:ahead(long, high)
  long = long + W / 2
  return self.dir > 0 and self.cx or self.cx - long, self.by - high, long, high
end

-- how far out the tongue is
function Hush:tongueOut()
  local t, pace = self.t, self:pace()
  if t < T.lashOut * pace then return T.lashReach * t / (T.lashOut * pace) end
  return T.lashReach * math.max(0, 1 - (t - T.lashOut * pace) / (T.lashBack * pace))
end

function Hush:hurts(p)
  local st = self.state
  return Boss.hurts(self, p) or st == "lash" and Boss.touching(p, self:ahead(self:tongueOut(), T.lashHigh))
    or st == "swipe" and Boss.touching(p, self:ahead(T.swipeReach, T.swipeHigh))
    or st == "bite" and Boss.touching(p, self:ahead(T.bite, H)) or false
end

-- the lights that come down and the waves in the floor
function Hush:cageHits(x, y, w, h)
  local p, floor = { x = x, y = y, w = w, h = h }, self.arena.floor
  for _, l in ipairs(self.lights) do
    if l.y and Boss.touching(p, l.x - T.lightWide / 2, l.y - T.lightWide / 2, T.lightWide, T.lightWide) then return l end
  end
  for _, v in ipairs(self.waves) do if Boss.touching(p, v.x - 18, floor - T.waveHigh, 36, T.waveHigh) then return v end end
end

function Hush:swollen() return self.state == "bellowTell" and self.t > 0.2 end
function Hush:hit(player)
  if self:swollen() and (player.x + player.w / 2 - self.cx) * self.dir > 0 then
    local more = player:attackDamage() * (T.throat - 1)
    self.hp, self.toBreak = math.max(1, self.hp - more), self.toBreak - more
  end
  return Boss.hit(self, player)
end

function Hush:turnOver(player)
  self.breaks, self.quake = self.breaks + 1, 0.15
  self.lights, self.waves = {}, {}
  if self.breaks == 2 then self.unseen.swallow = 9 end -- he opens the second phase with it
  self.by = self.arena.floor
  Sound.play("thud", 0.7)
  if self:beaten() then self:go("let") return end
  self:go("back")
  self:loosenLight(player)
end

---------------------------------------------------------------- the fight

-- the swipe and the swallow need the frog to have somewhere to go, or there would be no answer to them
function Hush:fits(move, player)
  if not Boss.fits(self, move, player) then return false end
  if move ~= "swipe" then return true end
  local px = player.x + player.w / 2
  local back = px + (px >= self.cx and 1 or -1) * T.room
  return back > self.arena.x0 and back < self.arena.x1
end

function Hush:begin(move) self:go(move .. "Tell") end

-- the lights he let out come down again, each where the frog is as it starts to glimmer
function Hush:rain(dt, px)
  for i = #self.lights, 1, -1 do
    local l = self.lights[i]
    l.t = l.t + dt
    if l.t >= 0 and not l.x then l.x = px end
    if l.t > T.warn then l.y = CEILING + (self.arena.floor - 12 - CEILING) * math.min(1, (l.t - T.warn) / T.fall) end
    if l.t > T.warn + T.fall then
      Sound.play("tap", 1.2)
      self.fx:burst(l.x, self.arena.floor - 6, 12, 420, -math.pi / 2, 1.3)
      self.fx:ring(l.x, self.arena.floor - 2, 60, 0.2)
      self.fx:puffs(l.x, self.arena.floor, 4, 110)
      table.remove(self.lights, i)
    end
  end
end

function Hush:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, a, pace = self.state, self.t, self.arena, self:pace()
  local px = player.x + player.w / 2
  local on = Boss.touching(player, self.x, self.y, self.w, self.h)
  self.close = on and (self.SOFT[st] or self.close)

  if st == "sleep" then
    if px > a.wake then self:go("wake") self:shutDoor(solids) end
  elseif st == "wake" then
    self:face(player)
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "gap" then
    self:face(player)
    if t > Boss.R.gap + (self.mercy and Boss.R.mercy or 0) then
      self.mercy = false
      -- whoever is still inside him when he is ready again gets jumped on: he is harmless until then, and that must not be a place to stay
      self:start(on and "leap" or self:choose(player, self:fast() and SECOND or FIRST))
    end

  elseif st == "lashTell" then
    if self:tell(player, T.lash.tell) then Sound.play("whip", 0.8) self:go("lash") end
  elseif st == "lash" then
    if t > (T.lashOut + T.lashBack) * pace then self:finish(player) end
  elseif st == "swipeTell" then
    if self:tell(player, T.swipe.tell) then Sound.play("whip", 0.6) self:go("swipe") end
  elseif st == "swipe" then
    if t > T.swipeTime * pace then self.quake = 0.08 self:finish(player) end

  elseif st == "leapTell" then
    if self:tell(player, T.leap.tell) then self.from, self.aim = self.cx, math.max(a.x0 + W / 2 + T.pocket, math.min(a.x1 - W / 2 - T.pocket, self.aim)) Sound.play("whip", 0.5) self:go("leap") end
  elseif st == "leap" then
    local u = math.min(1, t / (T.leapTime * pace))
    self.cx, self.by = self.from + (self.aim - self.from) * u, a.floor - 4 * T.leapHigh * u * (1 - u)
    if u == 1 then
      self.quake = 0.2
      Sound.play("thud", 0.8)
      if self:fast() then for d = -1, 1, 2 do self.waves[#self.waves + 1] = { x = self.cx + d * W / 2, dir = d, t = 0 } end end
      self:finish(player)
    end

  elseif st == "bellowTell" then
    if self:tell(player, T.bellow.tell) then
      for i = 1, T.lights do self.lights[i] = { t = -(i - 1) * T.every } end
      self.quake = 0.12
      Sound.play("thud", 0.5)
      local mx, my = self:mouth()
      for i = 0, 2 do self.fx:ring(mx, my, 130 + 70 * i, 1, i * 0.08, 0.6) end
      self.fx:burst(mx, my, 18, 620, -math.pi / 2, 0.8)
      self:finish(player)
    end

  elseif st == "swallowTell" then
    if self:tell(player, T.swallow.tell) then self:go("swallow") end
  elseif st == "swallow" then -- the air goes in, and the frog with it
    if not on then player.x = player.x - self.dir * T.pull * dt end
    local far, fx = self.fx:random(120, 460), self.fx
    if fx:random(0, 1) < 0.5 then fx:add({ kind = "puff", x = self.cx + self.dir * far, y = a.floor - fx:random(2, 14), vx = -self.dir * 520, vy = -fx:random(10, 90), life = math.min(0.6, (far - 60) / 520), size = fx:random(3, 8) }) end
    if t > T.pullTime * pace then Sound.play("crack", 0.6) self.quake = 0.08 self:go("bite") end
  elseif st == "bite" then
    if t > T.biteTime then self:finish(player) end

  elseif st == "open" then
    if t > self:openFor() then self:go("gap") end
  elseif st == "back" then
    if t > Boss.R.broken then self:go("gap") end
  elseif st == "let" then -- he swells, and doesn't stop, and opens his mouth
    if t > 1.2 and #self.freed == 0 then
      Sound.play("thud", 0.4)
      for i = 1, 16 do self.freed[i] = { x = self.cx + self.dir * 130, y = a.floor - 100, vx = self.dir * (20 + i * 37 % 90), wait = i * 0.07, t = 0, seed = i * 2.4 } end
    end
    if t > 3 then self:go("dead") self.justDied = true end
  end
  self:place()

  self:rain(dt, px)
  for i = #self.waves, 1, -1 do
    local v = self.waves[i]
    v.t, v.x = v.t + dt, v.x + v.dir * T.waveSpeed * dt
    if self.fx:random(0, 1) < 0.35 then self.fx:puffs(v.x, a.floor - 8, 1, 60, -v.dir) end
    if v.t > T.waveLife or v.x < a.x0 or v.x > a.x1 then table.remove(self.waves, i) end
  end
  for _, l in ipairs(self.freed) do
    l.t = l.t + dt
    if l.t > l.wait then l.x, l.y = l.x + (l.vx + math.sin(l.t * 3 + l.seed) * 40) * dt, l.y - 130 * dt end
  end
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
  self.turn = math.max(-1, math.min(1, self.turn + self.dir * 12 * dt))
  self:live(dt)
end

function Hush:soulAt() return math.max(self.arena.x0 + 40, math.min(self.arena.x1 - 40, self.cx + self.dir * 160)), self.arena.floor - 60 end
function Hush:release() self.opening = true end -- his own light has been swallowed

---------------------------------------------------------------- drawing

-- the key, and how far he leans forward
function Hush:pose()
  local st, t, pace = self.state, self.t, self:pace()
  local through, loop = Boss.through, Boss.around
  if st == "sleep" then return K.afloat + loop(t, 1.3, 4), 0
  elseif st == "wake" then
    if self.met then return K.rise + through(t, 0.55, 3), 0 end
    if t < 1.3 then return K.afloat + math.min(2, t / 0.4), 0 end
    return K.rise + through(t - 1.3, 0.8, 3), 0
  elseif st == "lashTell" then return K["draw in"] + through(t, T.lash.tell * pace * 0.7, 2), 0
  elseif st == "lash" then return K.lash + through(t, (T.lashOut + T.lashBack) * pace, 2), 0
  elseif st == "swipeTell" then return K.rear + through(t, T.swipe.tell * pace * 0.6, 2), 0
  elseif st == "swipe" then return K.swipe + math.min(2, t / (T.swipeTime * pace) * 2.6), 0
  elseif st == "leapTell" then return K.crouch + through(t, T.leap.tell * pace * 0.7, 2), 0
  elseif st == "leap" then local u = math.min(1, t / (T.leapTime * pace)) return K.leap + u * 2, (u - 0.5) * 0.35
  elseif st == "bellowTell" then return K.swell + through(t, T.bellow.tell * pace, 4), 0
  elseif st == "swallowTell" then return K.wide + through(t, T.swallow.tell * pace * 0.8, 2), 0
  elseif st == "swallow" then return K.suck + loop(t, 11, 2), 0
  elseif st == "bite" then return K.bite + math.min(1, t / T.biteTime), 0
  elseif st == "open" then
    if self.move == "leap" and t < 0.4 then return K.land + through(t, 0.4, 2), 0 end
    if self.move == "bellow" and t < 0.6 then return K.let + math.min(1, t / 0.12) + 0.4 * math.max(0, t - 0.2), 0 end
    if self.move == "swipe" and t < 0.12 then return K.swipe + 2, 0 end
    return K.pant + loop(t, 6, 4), 0
  elseif st == "back" then return K.dazed + loop(t, 4.5, 4), 0
  elseif st == "let" then
    if t < 1.1 then return K.swell + math.min(3, t / 0.3), 0 end
    return K.let + math.min(1, (t - 1.1) / 0.22) + math.max(0, math.min(1, (t - 2.3) / 0.6)), 0
  elseif st == "dead" then return K.rest + loop(t, 2.2, 4), 0 end
  return K.sit + loop(t, 4.5, 6), 0
end

-- where his mouth is, whatever he does with his head
function Hush:mouth()
  local st, x, y = self.state, 140, -95
  if st == "lash" then x, y = 148, -48
  elseif st == "swipe" then
    local k = math.min(2, self.t / (T.swipeTime * self:pace()) * 2.6)
    if k < 1 then x, y = 112 + 28 * k, -164 + 62 * k else x, y = 130 + 10 * k, -102 + 54 * (k - 1) end
  elseif st == "swallow" or st == "swallowTell" then x, y = 145, -98
  elseif st == "let" or st == "bellowTell" or st == "open" then x, y = 122, -128 end
  return math.floor(self.cx + self.dir * x + 0.5), math.floor(self.by + y + 0.5)
end
local EYE = { swipeTell = 238, leapTell = 111, lashTell = 138, bellowTell = 196, swallowTell = 178 }
function Hush:eye() return self.cx + self.dir * (self.state == "swipeTell" and 40 or 84), self.by - (EYE[self.state] or 165) end
function Hush:heart() return self.cx + self.dir * 20, self.by - 90 end

-- the tongue along a smooth line through these points: thin at the root and thick at the tip, with its shine. a: how solid it is
local function tongue(q, a)
  local lg, way = love.graphics, {}
  local n = #q / 2
  local function at(i, k) i = math.max(1, math.min(n, i)) return q[i * 2 - 2 + k] end
  for i = 1, n - 1 do
    local long = math.max(1, math.floor(math.sqrt((at(i + 1, 1) - at(i, 1)) ^ 2 + (at(i + 1, 2) - at(i, 2)) ^ 2) / 4))
    for j = 0, long - (i == n - 1 and 0 or 1) do
      local u, p = j / long, {}
      for k = 1, 2 do
        local p0, p1, p2, p3 = at(i - 1, k), at(i, k), at(i + 1, k), at(i + 2, k)
        p[k] = 0.5 * (2 * p1 + (p2 - p0) * u + (2 * p0 - 5 * p1 + 4 * p2 - p3) * u * u + (3 * p1 - p0 - 3 * p2 + p3) * u * u * u)
      end
      way[#way + 1] = p
    end
  end
  local function r(i) local u = i / #way return 5 + 1.5 * u + 6 * math.max(0, u - 1 + 26 / #way) * #way / 26 end
  for _, c in ipairs({ { 0.2, 0.05, 0.12, 2, 0 }, { 0.72, 0.18, 0.3, 0, 0 }, { 0.93, 0.36, 0.44, -2, -1 }, { 1, 0.7, 0.68, -4.2, -2.4 } }) do
    lg.setColor(c[1], c[2], c[3], a or 1)
    for i, p in ipairs(way) do
      local w = r(i) + c[4]
      if w > 0 and (c[4] > -4 or i % 14 > 3) then lg.circle("fill", p[1], p[2] + c[5], w, 10) end
    end
    if a then return end -- only what it leaves behind
  end
end

-- on its own for the flash of a hit
function Hush:drawBody()
  local key, lean = self:pose()
  local face = (self.turn < 0 and -1 or 1) * math.max(0.5, math.abs(self.turn))
  local shake = self.state == "bellowTell" and math.sin(self.t * 90) * math.min(2, self.t * 2.5) or 0
  self:put(key, math.floor(self.cx + shake + 0.5), math.floor(self.by + 0.5), lean * self.dir, face, 1)
end

function Hush:draw()
  local lg, a, d, st = love.graphics, self.arena, self.dir, self.state
  if self.shut > 0 then
    lg.setColor(0.88, 0.9, 0.82, 0.55)
    for i = 0, 8 do -- the threads that shut the door
      local x = self.door.x + 2 + i * 3.5
      lg.line(x, self.door.y, x, self.door.y + self.door.h * self.shut)
    end
  end
  lg.setColor(0, 0, 0, 0.32) -- his shadow, smaller the higher he is
  lg.ellipse("fill", self.cx, a.floor, 130 * (1 - math.min(0.6, (a.floor - self.by) / 500)), 6)
  lg.setColor(1, 1, 1)
  self.fx:draw(a.x0, a.x1)
  self:drawBody()
  local mx, my = self:mouth()
  local x = self.cx
  if st == "lash" then -- out of the mouth, down, and along the floor
    local out = W / 2 + self:tongueOut()
    local tip = x + d * math.max(150, out)
    local down = x + d * math.min(215, out)
    local ripple = math.sin(self.t * 60) * 3
    tongue({ mx, my, (mx + down) / 2, my + 16, down, a.floor - 15, (down + tip) / 2, a.floor - 14 + ripple, tip, a.floor - 13 })
  elseif st == "swipe" then -- over his head, and down in front of him; the tip comes last
    local u = math.min(1, self.t / (T.swipeTime * self:pace() * 0.8))
    for back = 4, 0, -1 do
      local v, points = math.max(0, u - back * 0.07), {}
      for i = 0, 6 do
        local angle = -math.pi * 0.66 + math.pi * 0.89 * math.max(0, v - (i / 6) * 0.3 * (1 - v))
        points[#points + 1] = mx + d * math.cos(angle) * i * 18
        points[#points + 1] = math.min(a.floor - 10, my + math.sin(angle) * i * 18)
      end
      tongue(points, back > 0 and 0.2 - back * 0.035 or nil)
    end
  elseif st == "swallow" or st == "swallowTell" then -- the air on its way in, turning
    local strong = st == "swallow" and 0.5 or 0.25
    for i = 0, 17 do
      local far = 1 - (self.t * 1.5 + i * 0.137) % 1
      local side = (i % 7 - 3) * 24
      local function at(f) return mx + d * (f * 400 - 14), my + side * f ^ 0.7 + math.sin(f * 5 + i) * 14 * f end
      local x1, y1 = at(far)
      local x2, y2 = at(math.min(1, far + 0.1))
      lg.setColor(0.85, 0.95, 0.9, strong * math.min(1, (1 - far) * 4))
      lg.setLineWidth(1 + 2 * far)
      if y1 < a.floor and y2 < a.floor then lg.line(x1, y1, x2, y2) end
    end
    lg.setLineWidth(1)
  end

  for _, v in ipairs(self.waves) do -- the floor rears up, and curls over
    local k = math.min(1, (T.waveLife - v.t) / 0.2, v.t / 0.08)
    local high = (T.waveHigh + 6) * k
    lg.setColor(0.32, 0.34, 0.28)
    lg.polygon("fill", v.x - v.dir * 34, a.floor, v.x + v.dir * 4, a.floor - high, v.x + v.dir * 18, a.floor)
    lg.setColor(0.56, 0.58, 0.46)
    lg.polygon("fill", v.x - v.dir * 26, a.floor, v.x + v.dir * 4, a.floor - high, v.x + v.dir * 4, a.floor)
    lg.setColor(0.86, 0.9, 0.7)
    lg.polygon("fill", v.x - v.dir * 8, a.floor - high * 0.62, v.x + v.dir * 16, a.floor - high * 0.72, v.x + v.dir * 3, a.floor - high)
  end
  for _, l in ipairs(self.lights) do
    if l.x then
      if l.y then lg.setColor(1, 0.9, 0.5) lg.circle("fill", l.x, l.y, T.lightWide / 2 - 3)
      else -- where it is about to come down
        local k = l.t / T.warn
        lg.setColor(1, 0.85, 0.35, 0.9)
        lg.circle("fill", l.x, CEILING + 6, 3 + 9 * k)
        lg.setColor(1, 0.85, 0.35, 0.25 + 0.4 * k)
        lg.ellipse("fill", l.x, a.floor - 2, 22, 4)
        lg.setColor(1, 0.85, 0.35, 0.7 * k)
        lg.ellipse("line", l.x, a.floor - 2, 22 + 26 * (1 - k), 4 + 5 * (1 - k))
      end
    end
  end
  lg.setColor(1, 1, 1)
end

function Hush:drawGlow(lighting, ox, oy)
  self:drawLight(lighting, ox, oy)
  local st = self.state
  local full = st == "bellowTell" and math.min(1, self.t / (T.bellow.tell * self:pace())) or st == "let" and self.t < 1.15 and math.min(1, self.t) or 0
  if full > 0 then lighting:glowAt(self.cx + self.dir * 112 + ox, self.by - 74 + oy, 110 * full + 8 * math.sin(self.t * 24) * full, 1, 0.72, 0.3, 0.55 * full) end
  if st == "swallow" or st == "swallowTell" then local mx, my = self:mouth() lighting:glowAt(mx - self.dir * 50 + ox, my + 4 + oy, 60, 1, 0.6, 0.25, 0.45) end
  for _, l in ipairs(self.lights) do if l.x and l.y then -- its tail
    for i = 1, 7 do if l.y - i * 26 > CEILING then lighting:glowAt(l.x + math.sin(l.y * 0.05 + i) * 2 + ox, l.y - i * 26 + oy, 34 - i * 3.6, 1, 0.75, 0.3, 0.5 - i * 0.06) end end
  end end
  for _, l in ipairs(self.lights) do if l.x then lighting:glowAt(l.x + ox, (l.y or CEILING + 6) + oy, l.y and 44 or 26, 1, 0.8, 0.35, 0.8) end end
  for _, l in ipairs(self.freed) do if l.t > l.wait and l.y > -60 then lighting:glowAt(l.x + ox, l.y + oy, 22, 1, 0.9, 0.45, 0.8) lighting:glowAt(l.x + ox, l.y + oy, 7, 1, 1, 0.8, 1) end end
end

function Hush:addLights(list)
  local st = self.state
  local full = st == "bellowTell" and math.min(1, self.t) or st == "let" and self.t < 1.2 and 1 or 0
  list[#list + 1] = { x = self.cx + self.dir * 90, y = self.by - 80, radius = 230 + 170 * full, color = { 0.95, 0.85, 0.6 } }
end

function Hush:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

return Hush

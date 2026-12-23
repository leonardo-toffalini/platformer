local Boss = require("libs.boss")
local Platform = require("libs.platform")
local Sound = require("libs.sound")
local smear = require("libs.smear")

-- The Weaver and the Suitor: two spiders on the two ends of one golden thread, over the frog's head. The fight is designed in
-- concept/bosses/tangle.md, on the rules all bosses share (libs/boss.lua). The soul in his present lifts him, she holds him down, and
-- between attacks they turn round each other: how the thread hangs says what can come. This is the two of them; what the tongue
-- meets are its parts: his body, hers, her thorn where it comes out, and at the end the thread that ties them.
-- Heights (u) are of the underside of a body over the net. When one is beaten the other fights on alone, and the house with it:
-- without him it comes down, without her it goes up (the chairs and lamps, libs/obstacle.lua).
local Spiders = Boss:extend()
Spiders.gives, Spiders.learn = "dash", "Press dash to dash, also in the air. It tears silk"

local T = {
  wakeTime = 2.4, metTime = 0.8,
  him = 24, her = 32, breakEvery = 8, atLeast = 16, -- atLeast: the health of whoever is left alone
  faster = 0.85,                        -- one alone takes this much of the time for its tells and attacks
  -- each move: how long its tell and its opening are
  dive = { tell = 0.65, open = 0.9 }, present = { tell = 1.0, open = 1.4 }, throw = { tell = 0.7, open = 0.9 },
  needle = { tell = 0.75, open = 1.2 }, hem = { tell = 0.75, open = 0.8 }, embrace = { tell = 0.65, open = 1.2 },
  rope = { tell = 1.0, open = 1.4 }, tear = { tell = 0.7, open = 1.0 }, bounce = { tell = 0.6, open = 0.9 },
  turn = 6, drift = 70,                 -- once round, and how fast the middle of the thread comes after the frog
  hisArm = 100, herArm = 60, hisMiddle = 305, herMiddle = 265,
  fly = 520, swoop = 700,               -- how fast they get to a place, and to where an attack starts
  diveSpeed = 900, diveFrom = 300,
  burst = 50, burstHigh = 150, burstTime = 0.2, delighted = 0.3,
  throwSpeed = 620, throwFrom = 300, throwPast = 170,
  needleWide = 30, needleHigh = 180, needleTime = 0.25, stuck = 2, -- stuck: hits on her body count this often until the thorn is out
  hemSpeed = 480, hemFrom = 220, hemTime = 0.7, hemWide = 50, hemHigh = 60,
  hug = 75, hugNear = 130, hugTime = 0.2,
  ropeEvery = 0.9, ropeTimes = 3, ropeOn = 0.1, ropeHigh = 24,
  tearSpeed = 420, tearPast = 130, tearWide = 130, tearHigh = 90, walk = 90,
  bounceSpeed = 300, bounceHigh = 260, bounceEvery = 0.6, bounceTime = 0.9, alone = 340, -- alone: how high he hangs without her
  shown = 0.4,                          -- he shows her that he hit you, for this much longer than the usual mercy
  griefTime = 1.8, untieTime = 2.6,
}
Spiders.T = T
local BOTH = { "dive", "needle", "hem", "embrace", "present", "throw", "rope" }
local HER, HIM = { "needle", "hem", "embrace", "tear" }, { "dive", "present", "bounce" }
Spiders.CHAIN = {} -- what follows what depends on who is left: Spiders:start
local CHAIN = { throw = "needle", hem = "dive" }
local HER_CHAIN, HIS_CHAIN = { needle = "needle", hem = "tear" }, { dive = "dive", present = "bounce" }

Spiders.UNHURT = { sleep = true, wake = true, grief = true, let = true, untied = true, dead = true }
Spiders.DOWN = { broken = true }

-- the sheets, as tools/spriteGen/build.py makes them: the cell, its origin, frames across, and each animation's first frame, how
-- many it has, and how many a second. The origin is the middle of the box a body is hit in
local SHEETS = {
  her = { "weaver", 420, 380, 210, 180, 10, frames = 96, knit = { 1, 8, 8 }, stand = { 9, 4, 5 }, walk = { 13, 8, 11 }, raise = { 21, 4 }, pierce = { 25, 2, 16 }, stuck = { 27, 4, 8 },
    hem = { 31, 3 }, stitch = { 34, 4, 22 }, wide = { 38, 4 }, hug = { 42, 2 }, rope = { 44, 6, 7 }, yank = { 50, 4 }, tear = { 54, 6, 20 }, dazed = { 60, 4, 6 }, limp = { 64, 2, 1.5 }, hold = { 66, 4, 3.5 },
    low = { raise = { 70, 4 }, pierce = { 74, 2, 16 }, stuck = { 76, 4, 8 }, hem = { 80, 3 }, stitch = { 83, 4, 22 }, wide = { 87, 4 }, hug = { 91, 2 }, dazed = { 93, 4, 6 } } }, -- with her feet on the net
  him = { "suitor", 260, 240, 130, 135, 11, frames = 92, gift = 46, -- gift: from here on he has his present
    hover = { 1, 8, 9 }, show = { 9, 4, 8 }, aim = { 13, 4 }, dive = { 17, 2, 24 }, offer = { 19, 4 }, reel = { 23, 4, 16 }, skid = { 27, 2, 20 }, cling = { 29, 2, 8 }, ball = { 31, 2, 20 },
    stuck = { 33, 4, 8 }, grief = { 37, 4, 4 }, limp = { 41, 2, 1.5 }, hold = { 43, 4, 3.5 } },
  house = { "spider-house", 160, 280, 80, 180, 9, frames = 31, needle = { 11, 3 }, slit = { 14, 3 }, stitch = { 17, 2 }, burst = { 19, 4 }, present = { 23, 4, 8 }, knot = { 27, 2, 3 }, net = { 29, 2 }, shutter = { 31, 1 } },
}
local SHUTTER = 96 -- how long the web is that shuts a door, before it repeats
local rag
local function load()
  if rag then return end
  for _, s in pairs(SHEETS) do
    s.img, s.quads = love.graphics.newImage("sprites/enemies/" .. s[1] .. ".png"), {}
    for i = 0, s.frames - 1 do s.quads[i + 1] = love.graphics.newQuad(i % s[6] * s[2], math.floor(i / s[6]) * s[3], s[2], s[3], s.img:getDimensions()) end
  end
  rag = love.graphics.newQuad(0, 0, 1, 1, SHEETS.house.img:getDimensions())
end
local function put(sheet, frame, x, y, rot, sx, sy)
  love.graphics.draw(sheet.img, sheet.quads[frame], math.floor(x + 0.5), math.floor(y + 0.5), rot or 0, sx or 1, sy or 1, sheet[4], sheet[5])
end
local function loop(tag, t) return tag[1] + math.floor(t * tag[3]) % tag[2] end -- round and round
local function once(tag, k) return tag[1] + math.max(0, math.min(tag[2] - 1, math.floor(k * tag[2]))) end -- k: 0..1, from its first frame to its last

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

---------------------------------------------------------------- the parts

local Part = {}
Part.__index = Part
Part.elite = true
function Part.new(pair, name, w, h) return setmetatable({ pair = pair, name = name, w = w, h = h, cx = 0, u = 0, x = 0, y = 0 }, Part) end
function Part:place() self.x, self.y = self.cx - self.w / 2, self.pair.arena.floor - self.u - self.h end
-- there in a straight line, true once it is
function Part:to(cx, u, speed, dt)
  local dx, dy = cx - self.cx, u - self.u
  local d, step = math.sqrt(dx * dx + dy * dy), speed * dt
  if d <= step then self.cx, self.u = cx, u return true end
  self.cx, self.u = self.cx + dx / d * step, self.u + dy / d * step
  return false
end
function Part:isSolidToPlayer() return self.pair:isThere(self) end
function Part:isHarmless() return not self.pair:isDangerous(self) end
function Part:hit(player) return self.pair:struck(self, player) end
function Part:stung() self.pair:stung(self) end
function Part:update() end
function Part:draw() self.pair:drawPart(self) end
function Part:drawGlow() end
function Part:addLights() end
function Part:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

function Spiders:new(home, _, door, arena)
  load()
  self.home, self.door, self.arena = home, door, arena
  self.middleX = (arena.x0 + arena.x1) / 2
  self.him, self.her = Part.new(self, "him", 70, 40), Part.new(self, "her", 90, 120)
  self.thorn, self.knot = Part.new(self, "thorn", 24, T.needleHigh), Part.new(self, "knot", 70, 70)
  self.parts = { self.her, self.him, self.thorn, self.knot }
  self:reset()
end

function Spiders:reset()
  self:resetRules()
  local him, her = self.him, self.her
  him.hp, her.hp, self.thorn.hp = T.him, T.her, T.her
  self.x, self.y, self.w, self.h = self.middleX, 0, 0, 0
  self.angle, self.mid, self.settled, self.dir = 0.6, self.middleX, false, 1
  self.alone, self.down, self.gift, self.forced, self.breaks, self.count = nil, nil, nil, false, 0, 0
  self.shut, self.wall, self.otherWall, self.opening, self.freed = 0, nil, nil, false, {}
  for _, b in ipairs({ him, her }) do b.toBreak, b.gone = T.breakEvery, false end
  him.cx, him.u, her.cx, her.u = self.middleX + 90, 360, self.middleX, 300
  self:sum()
  for _, p in ipairs(self.parts) do p:place() end
  self:go("sleep")
end

function Spiders:sum() self.hp = self.him.hp + self.her.hp end
function Spiders:fast() return self.alone ~= nil end
function Spiders:isSolidToPlayer() return false end -- its parts are
function Spiders:cx(part, x) return clamp(x, self.arena.x0 + part.w / 2, self.arena.x1 - part.w / 2) end

function Spiders:isThere(part)
  local st = self.state
  if part == self.thorn then return st == "open" and self.move == "needle" end
  if part == self.knot then return st == "let" and self.t > 1 end
  return not part.gone and not (st == "sleep" or st == "let" or st == "untied" or st == "dead")
end

-- a body hurts while they turn, once it is back in its place, and while it is what the attack is
function Spiders:isDangerous(part)
  local st = self.state
  if part == self.thorn or part == self.knot then return false end
  if st == "turn" then return self.settled and not part.close end
  return part == self.him and (st == "dive" or st == "throw" or st == "bounce")
end

function Spiders:stung(part)
  Boss.stung(self)
  self.showing = part == self.him
end

-- one of them was hit
function Spiders:struck(part, player)
  local st = self.state
  if part == self.knot then
    if st ~= "let" then return false end
    Sound.play("crack", 1.4)
    self:go("untied")
    self:letGo()
    return "heavy"
  end
  local body = part == self.thorn and self.her or part
  if self.UNHURT[st] or body.gone then return false end
  local damage = player:attackDamage()
  if part == self.her and st == "open" and self.move == "needle" and not self.alone then damage = damage * T.stuck end
  body.hp = math.max(0, body.hp - damage)
  self.thorn.hp = self.her.hp
  self:sum()
  if not self.DOWN[st] then
    body.toBreak = body.toBreak - damage
    if not self.alone and body == self.her then self.forced = true end -- he forgets everything
    if st == "open" and body == self.him then self.count = self.count + 1 end
  end
  if body.hp <= 0 then self:lose(body) return "heavy" end
  if body.toBreak <= 0 then
    body.toBreak = T.breakEvery
    self.breaks, self.down, self.after, self.gift, self.light, self.quake = self.breaks + 1, body, nil, nil, nil, 0.12
    self.forced = false
    Sound.play("thud", 0.8)
    self:go("broken")
    self.x, self.dir = body.cx, 1
    self:loosenLight(player)
    return "heavy"
  end
  if self.count >= 3 and not self.alone then self.count = 0 Sound.play("whip", 1.2) self:toTurn() end -- she reels him in
  return true
end

-- one of them is beaten
function Spiders:lose(body)
  body.gone, self.gift, self.after, self.light, self.forced, self.quake = true, nil, nil, nil, false, 0.2
  Sound.play("thud", 0.5)
  if self.alone then
    self:setHouse(nil)
    self:go("let")
    return
  end
  local left = body == self.him and self.her or self.him
  left.hp, left.toBreak = math.max(left.hp, T.atLeast), T.breakEvery
  self.thorn.hp = self.her.hp
  self:sum()
  self.alone, self.last, self.unseen = left, {}, { [left == self.her and "tear" or "bounce"] = 9 } -- what is new comes first
  self:setHouse(left == self.her and "down" or "up")
  self:go("grief")
end

function Spiders:setHouse(how) for _, m in ipairs(self.movers or {}) do if m.o.tie then m.o.tie.house = how end end end

function Spiders:letGo()
  for i = 1, 14 do
    self.freed[i] = { x = self.middleX, y = self.arena.floor - 110, vx = (i % 2 * 2 - 1) * (15 + i * 31 % 70), wait = i * 0.08, t = 0, seed = i * 2.4 }
  end
end

-- both doors at once: the one the room knows, and its mirror image
function Spiders:shutDoor(solids)
  local a, d = self.arena, self.door
  self.wall = Platform(d.x, d.y, d.w, d.h, { 255, 0, 0 })
  self.otherWall = Platform(a.x0 - d.w, d.y, d.w, d.h, { 255, 0, 0 })
  table.insert(solids, self.wall)
  table.insert(solids, self.otherWall)
end
function Spiders:updateDoor(solids, dt)
  Boss.updateDoor(self, solids, dt)
  if self.wall or not self.otherWall then return end
  for i, s in ipairs(solids) do if s == self.otherWall then table.remove(solids, i) break end end
  self.otherWall = nil
end

---------------------------------------------------------------- the fight

function Spiders:toTurn() self:go("turn") self.settled, self.gift, self.count = false, nil, 0 end

-- which moves suit how the thread hangs, or who is left. chained: the thread doesn't matter
function Spiders:fits(move, player, chained)
  local px, her = player.x + player.w / 2, self.her
  local s, away = math.sin(self.angle), math.abs(px - her.cx)
  local near = away < T.hugNear and math.abs(player.y + player.h / 2 - her.y - her.h / 2) < T.hugNear + 20
  if chained then return true end
  if self.alone then return not (move == "embrace" and not near or (move == "hem" or move == "tear") and away < 110) end
  if move == "dive" or move == "needle" then return s < -0.5
  elseif move == "hem" then return s < -0.5
  elseif move == "embrace" then return s > 0.5 and near
  elseif move == "present" then return s > 0.5 end
  return math.abs(s) < 0.5
end

-- as all bosses choose, but if nothing suits it turns on
function Spiders:pick(player)
  local moves = self.alone == self.her and HER or self.alone and HIM or BOTH
  for _, m in ipairs(moves) do if self:fits(m, player) and not (self.last[1] == m and self.last[2] == m) then return self:choose(player, moves) end end
end

function Spiders:start(move, chained)
  Boss.start(self, move, chained)
  local chain = self.alone == self.her and HER_CHAIN or self.alone and HIS_CHAIN or self.breaks > 0 and CHAIN or {}
  if not chained then self.links = 1 self.after = chain[move]
  elseif self.alone == self.him and move == "dive" and self.links < 2 then self.links = 2 self.after = "dive" end
end

function Spiders:begin(move)
  self.returned, self.count, self.ran = false, 0, 0
  self.aimU = nil
  if move == "dive" then self.forced = false end
  if move == "present" then self.gift = { x = self.him.cx, u = self.him.u } end
  self:go(move .. "Tell")
end

function Spiders:finish(player)
  self.rest = clamp(player.x + player.w / 2, self.arena.x0 + 130, self.arena.x1 - 130)
  Boss.finish(self, player)
end

function Spiders:openFor() return Boss.openFor(self) + (self.returned and T.delighted or 0) end

-- winding up. Where the frog is, and how high, is settled at the same moment
function Spiders:tell(player, time)
  local settled = self.aim and self.t >= time * self:pace() * Boss.R.aimed
  if not settled then self.aimU = math.max(0, self.arena.floor - player.y - player.h) end
  self.x = self.alone and self.alone.cx or self.mid
  return Boss.tell(self, player, time)
end

-- the side an attack of a certain run-up comes from: hers or his if there is room there, else the other
function Spiders:from(part, far)
  local dir = part.cx <= self.aim and 1 or -1
  local x = self.aim - dir * far
  if x < self.arena.x0 + 35 or x > self.arena.x1 - 35 then dir = -dir end
  return dir, self.aim - dir * far
end

-- what hurts besides their bodies: { middle, half its width, from this height, to that }
function Spiders:danger()
  local st, t, pace = self.state, self.t, self:pace()
  if st == "present" then return self.aim, T.burst, self.aimU - 20, self.aimU + T.burstHigh
  elseif st == "needle" then return self.aim, T.needleWide, self.thorn.u, self.thorn.u + T.needleHigh
  elseif st == "hem" then return self.hemX, T.hemWide / 2, 0, T.hemHigh
  elseif st == "embrace" then local h = self.her return h.cx, h.w / 2 + T.hug, h.u - T.hug, h.u + h.h + T.hug
  elseif st == "tear" then return self.her.cx, T.tearWide / 2, 0, T.tearHigh
  elseif st == "rope" and t / pace % T.ropeEvery < T.ropeOn then return self.middleX, 1000, 0, T.ropeHigh end
end
function Spiders:cageHits(x, y, w, h)
  local cx, half, lo, hi = self:danger()
  if cx and Boss.touching({ x = x, y = y, w = w, h = h }, cx - half, self.arena.floor - hi, 2 * half, hi - lo) then return { x = half > 500 and x + w / 2 or cx } end
end

-- where the two of them are while they turn
function Spiders:orbit()
  local c, s = math.cos(self.angle), math.sin(self.angle)
  return self.mid + T.hisArm * c, T.hisMiddle + T.hisArm * s, self.mid - T.herArm * c, T.herMiddle - T.herArm * s
end

function Spiders:turning(dt, px)
  local a, him, her = self.arena, self.him, self.her
  if self.alone == her then
    local far = px - her.cx
    local down = her.u <= 0
    if math.abs(far) > 90 then her.cx = self:cx(her, her.cx + (far > 0 and 1 or -1) * T.walk * dt) end
    her.u = math.max(0, her.u - T.fly * dt)
    self.settled = down
  elseif self.alone then
    him.cx = him.cx + clamp(px - him.cx, -T.walk * dt, T.walk * dt)
    self.settled = him:to(him.cx, T.alone + math.sin(self.t * 3) * 10, T.fly, dt) or math.abs(him.u - T.alone) < 14
  else
    self.mid = clamp(self.mid + clamp(px - self.mid, -T.drift * dt, T.drift * dt), a.x0 + 150, a.x1 - 150)
    self.angle = self.angle + dt * 2 * math.pi / T.turn
    local x1, u1, x2, u2 = self:orbit()
    local one, two = him:to(x1, u1, T.fly, dt), her:to(x2, u2, T.fly, dt)
    self.settled = self.settled or one and two
  end
end

function Spiders:update(solids, dt, player)
  self.t = self.t + dt
  local st, t, a, pace = self.state, self.t, self.arena, self:pace()
  local him, her, thorn = self.him, self.her, self.thorn
  local px, ph = player.x + player.w / 2, a.floor - player.y - player.h
  local together = not self.alone

  if st == "sleep" then
    if px > a.x0 + 40 and px < a.x1 - 40 then self:go("wake") self:shutDoor(solids) end
  elseif st == "wake" then
    self:turning(dt * 0.6, px)
    if t > (self.met and T.metTime or T.wakeTime) then self.met = true self:go("turn") end
  elseif st == "turn" then
    self:turning(dt, px)
    if self.settled and t > Boss.R.gap + (self.mercy and Boss.R.mercy + (self.showing and T.shown or 0) or 0) then
      local move = self.forced and together and "dive" or self:pick(player)
      if move then self.mercy, self.showing = false, false self:start(move) end
    end

  elseif st == "diveTell" then -- over the frog, hugging the present
    local ready = self:tell(player, T.dive.tell)
    him:to(self:cx(him, self.aim), clamp(self.aimU + 150, T.diveFrom, 405), T.swoop, dt)
    if ready then Sound.play("whip", 0.8) self:go("dive") end
  elseif st == "dive" then
    him.u = math.max(0, him.u - T.diveSpeed / pace * dt)
    if him.u == 0 then self.quake = 0.08 Sound.play("thud", 1.2) self:finish(player) end

  elseif st == "presentTell" then
    local ready, g = self:tell(player, T.present.tell), self.gift
    local k = math.min(1, dt * 7)
    g.x, g.u = g.x + (self.aim - g.x) * k, g.u + (self.aimU + 16 - g.u) * k
    him:to(him.cx, 100, 200, dt)
    local tx, ty, tw, th = player:getTongueHitbox()
    if t > 0.25 and tx and Boss.touching({ x = tx, y = ty, w = tw, h = th }, g.x - 18, a.floor - g.u - 18, 36, 36) then -- given back
      Sound.play("tap", 1.5)
      self.returned = true
      self:finish(player)
    elseif ready then Sound.play("crack", 1.2) self:go("present") end
  elseif st == "present" then
    if t > T.burstTime * pace then self:finish(player) end

  elseif st == "throwTell" then -- once round her head, and down to where he is let go
    local ready = self:tell(player, T.throw.tell)
    local dir, x = self:from(him, T.throwFrom)
    if t < T.throw.tell * pace * Boss.R.aimed then self.way = dir else x = self.aim - self.way * T.throwFrom end
    him:to(self:cx(him, x), 0, T.swoop * 1.2, dt)
    if ready then Sound.play("whip", 0.7) self:go("throw") end
  elseif st == "throw" then
    him.cx = self:cx(him, him.cx + self.way * T.throwSpeed / pace * dt)
    local past = (him.cx - self.aim) * self.way
    if past >= T.throwPast or t > 0.1 and him.cx == self:cx(him, him.cx + self.way) then self:finish(player) end

  elseif st == "needleTell" then
    if self:tell(player, T.needle.tell) then
      thorn.cx, thorn.u = self.aim, self.aimU < 60 and 0 or self.aimU - 40
      Sound.play("crack", 1)
      self:go("needle")
    end
  elseif st == "needle" then
    if t > T.needleTime * pace then self:finish(player) end

  elseif st == "hemTell" then
    local ready = self:tell(player, T.hem.tell)
    if t < T.hem.tell * pace * Boss.R.aimed or not self.hemX then self.way, self.hemX = self:from(her, T.hemFrom) end
    if ready then Sound.play("whip", 1.1) self:go("hem") end
  elseif st == "hem" then
    self.hemX = self.hemX + self.way * T.hemSpeed / pace * dt
    if t > T.hemTime * pace or self.hemX < a.x0 or self.hemX > a.x1 then self:finish(player) end

  elseif st == "embraceTell" then
    if self:tell(player, T.embrace.tell) then Sound.play("whip", 0.6) self:go("embrace") end
  elseif st == "embrace" then
    if t > T.hugTime * pace then self:finish(player) end

  elseif st == "ropeTell" then
    local ready = self:tell(player, T.rope.tell)
    him:to(a.x0 + 60, 130, T.swoop, dt)
    her:to(a.x1 - 70, 130, T.swoop, dt)
    if ready then self:go("rope") end
  elseif st == "rope" then
    local n = math.floor(t / pace / T.ropeEvery)
    if n >= self.ran and n < T.ropeTimes then self.ran = n + 1 Sound.play("whip", 1.3) end
    if t > ((T.ropeTimes - 1) * T.ropeEvery + 0.2) * pace then self:finish(player) end

  elseif st == "tearTell" then
    if self:tell(player, T.tear.tell) then self.way = self.aim > her.cx and 1 or -1 Sound.play("thud", 0.9) self:go("tear") end
  elseif st == "tear" then
    her.cx = self:cx(her, her.cx + self.way * T.tearSpeed / pace * dt)
    if (her.cx - self.aim) * self.way > T.tearPast or t > 0.1 and her.cx == self:cx(her, her.cx + self.way) then self.quake = 0.1 self:finish(player) end

  elseif st == "bounceTell" then
    local ready = self:tell(player, T.bounce.tell)
    local dir, x = self:from(him, T.throwFrom - 40)
    if t < T.bounce.tell * pace * Boss.R.aimed then self.way = dir else x = self.aim - self.way * (T.throwFrom - 40) end
    him:to(self:cx(him, x), T.bounceHigh, T.swoop, dt)
    if ready then self:go("bounce") end
  elseif st == "bounce" then
    local at = t / pace
    local u = (at / T.bounceEvery + 0.5) % 1
    him.cx = self:cx(him, him.cx + self.way * T.bounceSpeed / pace * dt)
    him.u = 4 * T.bounceHigh * u * (1 - u)
    if at > T.bounceTime then him.u = 0 self.quake = 0.08 Sound.play("thud", 1.2) self:finish(player) end

  elseif st == "open" then
    local m = self.move
    if m == "dive" or m == "throw" or m == "bounce" then him:to(him.cx, 40, 160, dt)
    elseif m == "present" then him:to(him.cx, 100, 400, dt)
    elseif m == "hem" then her:to(self:cx(her, self.hemX), together and 130 or 0, T.fly, dt)
    elseif m == "embrace" and together then her:to(her.cx, 205, 100, dt)
    elseif m == "rope" then her:to(self.rest + 60, 130, T.swoop, dt) him:to(self.rest - 60, 130, T.swoop, dt) end
    if m == "needle" and self.alone then her:to(her.cx, 0, T.fly, dt) end
    if t > self:openFor() then self.hemX = nil self:toTurn() end
  elseif st == "broken" then
    local down = self.down
    if down == him then him:to(him.cx, 40, 600, dt)
    else -- he can't carry her, and is dragged down with her
      her:to(her.cx, together and 100 or 0, 400, dt)
      if together then him:to(self:cx(him, her.cx + (her.cx > self.middleX and -95 or 95)), 205, 400, dt) end
    end
    if t > Boss.R.broken then self:toTurn() end

  elseif st == "grief" then -- the one who is beaten is hung up in the middle, and the house goes with him or her
    local lost = self.alone == him and her or him
    lost:to(self.middleX, lost == him and 390 or 325, 300, dt)
    if t > 0.7 then self.alone:to(self.alone.cx, self.alone == her and 0 or T.alone, 400, dt) end
    if t > T.griefTime then self.hemX = nil self:toTurn() end
  elseif st == "let" or st == "untied" then -- back to the other, and holds on
    her:to(self.middleX - 45, 60, 260, dt)
    him:to(self.middleX + 55, 80, 260, dt)
    self.knot.cx, self.knot.u = self.middleX, 60
    if st == "untied" and t > T.untieTime then self:go("dead") self.justDied = true end
  end
  for _, b in ipairs({ him, her }) do -- an opening doesn't end on top of the frog: harmless until it is clear of them
    b.close = Boss.touching(player, b.x, b.y, b.w, b.h) and (b.close or st ~= "turn" or not self.settled)
  end
  if st ~= "open" and st ~= "hem" and st ~= "hemTell" then self.hemX = nil end
  for _, b in ipairs({ him, her }) do -- how fast they are carried along, for how they lean
    local vx, vu = (b.cx - (b.wasX or b.cx)) / dt, (b.u - (b.wasU or b.u)) / dt
    if b.vu and b.vu < -300 and vu > -60 and b.u < 60 then b.squash = 1 end
    b.vx, b.vu, b.wasX, b.wasU = (b.vx or 0) + (vx - (b.vx or 0)) * math.min(1, dt * 8), vu, b.cx, b.u
    b.squash = math.max(0, (b.squash or 0) - dt * 5)
  end
  for _, p in ipairs(self.parts) do p:place() end
  if self.down then self.x = self.down.cx end -- the loose light goes back into whoever lies there

  for _, l in ipairs(self.freed) do
    l.t = l.t + dt
    if l.t > l.wait then l.x, l.y = l.x + (l.vx + math.sin(l.t * 3 + l.seed) * 40) * dt, l.y - 130 * dt end
  end
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
end

function Spiders:soulAt() return self.middleX, self.arena.floor - 60 end
function Spiders:release() self.opening = true end

---------------------------------------------------------------- drawing

local GOLD = { 1, 0.82, 0.42 }

-- how far a tell or an attack of this length is, 0..1
function Spiders:far(time) return math.min(1, self.t / (time * self:pace())) end

-- her frame, whether she is turned round (1 or -1), and how she leans
function Spiders:herPose()
  local st, t, m, S, her = self.state, self.t, self.move, SHEETS.her, self.her
  local low = her.u < 40
  local G = low and S.low or S
  local lean = clamp((her.vx or 0) * 0.0004, -0.09, 0.09)
  local toAim = (self.aim or her.cx) >= her.cx and 1 or -1
  if st == "let" or st == "untied" or st == "dead" then return loop(S.hold, t), 1, 0 end
  if her.gone then return loop(S.limp, t), 1, 0.04 * math.sin(t * 1.3) end
  if st == "grief" then return loop(low and S.low.dazed or S.hold, t), 1, 0 end
  if st == "broken" and (self.down == her or not self.alone) then
    if self.down == her then return loop(G.dazed, t), 1, 0 end
  elseif st == "needleTell" then return once(G.raise, self:far(T.needle.tell) * 1.6), toAim, 0
  elseif st == "needle" then return loop(G.pierce, t), toAim, 0
  elseif st == "hemTell" then return once(G.hem, self:far(T.hem.tell) * 1.8), 1, 0
  elseif st == "hem" then return loop(G.stitch, t), 1, 0
  elseif st == "embraceTell" then return once(G.wide, self:far(T.embrace.tell) * 2), 1, 0
  elseif st == "embrace" then return once(G.hug, t / 0.08), 1, 0
  elseif st == "ropeTell" or st == "rope" then return loop(S.rope, t), 1, 0
  elseif st == "throwTell" then return S.yank[1] + math.min(2, math.floor(self:far(T.throw.tell) * 3.5)), self.him.cx > her.cx and 1 or -1, 0
  elseif st == "throw" then return S.yank[1] + 3, self.him.cx > her.cx and 1 or -1, 0
  elseif st == "tearTell" then return S.tear[1] + math.floor(t * 9) % 2 * 3, 1, 0
  elseif st == "tear" then return loop(S.tear, t), 1, self.way * 0.06
  elseif st == "open" and m == "needle" then return loop(G.stuck, t), toAim, 0
  elseif st == "open" and m == "hem" then return loop(G.stitch, t * 0.25), 1, 0
  elseif st == "open" and m == "embrace" then return t < 0.35 and G.hug[1] + 1 or loop(G.dazed, t), 1, 0
  elseif st == "open" and m == "tear" then return loop(S.low.dazed, t), 1, 0 end
  if low then return loop(math.abs(her.vx or 0) > 30 and S.walk or S.stand, t), 1, 0 end
  return loop(S.knit, t), 1, lean
end

-- the same for him. He looks at her, or if she is gone at the frog
function Spiders:hisPose()
  local st, t, m, S, him = self.state, self.t, self.move, SHEETS.him, self.him
  local face = self.alone and (self.dir or 1) or (self.her.cx >= him.cx and 1 or -1)
  local lean = clamp((him.vx or 0) * 0.0009, -0.35, 0.35)
  if st == "let" or st == "untied" or st == "dead" then return loop(S.hold, t), -1, 0 end
  if him.gone then return loop(S.limp, t), 1, 0.09 * math.sin(t * 1.7) end
  if st == "grief" then return loop(S.grief, t), face, 0 end
  if st == "broken" then return loop(S.stuck, t), face, 0 end
  if st == "wake" and not self.met and t > 0.7 and t < 1.9 or st == "turn" and self.showing then return loop(S.show, t), face, 0
  elseif st == "diveTell" then return once(S.aim, self:far(T.dive.tell) * 1.5), face, lean
  elseif st == "dive" then return loop(S.dive, t), face, 0
  elseif st == "presentTell" then return S.offer[1] + math.min(3, math.floor(t * 9)), (self.aim or 0) >= him.cx and 1 or -1, 0
  elseif st == "present" then return S.offer[1] + 3, (self.aim or 0) >= him.cx and 1 or -1, 0
  elseif st == "throwTell" then return loop(S.reel, t), face, 0
  elseif st == "throw" then return loop(S.skid, t), self.way, 0
  elseif st == "ropeTell" or st == "rope" then return loop(S.show, t), 1, 0
  elseif st == "bounceTell" then return loop(S.cling, t), 1, 0
  elseif st == "bounce" then return loop(S.ball, t), 1, self.way * t * 9
  elseif st == "open" and (m == "dive" or m == "throw" or m == "bounce" or m == "present" or m == "rope") then return loop(S.stuck, t), face, 0 end
  return loop(self.alone and S.grief or S.hover, t), face, lean
end

function Spiders:hasPresent()
  local st = self.state
  return not (self.gift or st == "present" or st == "open" and self.move == "present" or st == "untied" or st == "dead")
end

function Spiders:drawPart(part)
  local lg, floor, t = love.graphics, self.arena.floor, self.t
  if part == self.knot then
    if self:isThere(part) then put(SHEETS.house, loop(SHEETS.house.knot, t), part.cx, part.y + 35) end
    return
  elseif part == self.thorn then
    if self.state == "needle" then put(SHEETS.house, once(SHEETS.house.needle, t / 0.09), part.cx, floor - part.u)
    elseif self:isThere(part) then put(SHEETS.house, SHEETS.house.needle[1] + 2, part.cx + math.floor(math.sin(t * 22) + 0.5), floor - part.u) end
    return
  end
  local his = part == self.him
  local frame, flip, lean
  if his then frame, flip, lean = self:hisPose() if self:hasPresent() then frame = frame + SHEETS.him.gift end else frame, flip, lean = self:herPose() end
  local shade = part.gone and self.state ~= "let" and self.state ~= "untied" and self.state ~= "dead" and 0.6 or 1
  local squash = 0.22 * (part.squash or 0)
  local x, y = part.cx, part.y + part.h / 2 + (his and 20 or 60) * squash
  local function body() lg.setColor(shade, shade, shade) put(his and SHEETS.him or SHEETS.her, frame, x, y, lean, flip * (1 + squash), 1 - squash) end
  if his and (self.state == "dive" or self.state == "throw") then
    local dive = self.state == "dive"
    smear(math.floor(x), math.floor(y), dive and 0 or self.way * 40, dive and 46 or 0, math.floor(t * 20), body)
  else body() end
  lg.setColor(1, 1, 1)
end

local HAND = { { 48, -13 }, { 58, -66 }, { 78, -6 }, { 98, 54 } } -- in each drawing of `yank` (tools/spriteGen/weaver.js)
-- where she holds the thread: her hand while she pulls or turns it, else her spool if it comes from over her
function Spiders:herEnd()
  local st, her = self.state, self.her
  local x, y = her.cx, her.y + her.h / 2
  if st == "ropeTell" or st == "rope" then local a = (loop(SHEETS.her.rope, self.t) - SHEETS.her.rope[1]) / 6 * 2 * math.pi return x - 88 - 14 * math.cos(a), y - 4 + 20 * math.sin(a) end
  if st == "throwTell" or st == "throw" then
    local hand = HAND[self:herPose() - SHEETS.her.yank[1] + 1]
    return x + hand[1] * (self.him.cx > x and 1 or -1), y + hand[2]
  end
  return x, y + clamp((self.him.y - her.y) * 0.5, -86, 50)
end

-- the thread from one to the other. sag: how far its middle hangs under (or over) the straight line. flat: most of it does, not only the middle
function Spiders:thread(sag, width, bright, flat)
  local lg, him, points = love.graphics, self.him, {}
  local x0, y0, x1, y1 = him.cx, him.y + him.h / 2, self:herEnd()
  for i = 0, 40 do
    local u = i / 40
    points[#points + 1], points[#points + 2] = x0 + (x1 - x0) * u, y0 + (y1 - y0) * u + sag * (1 - math.abs(2 * u - 1) ^ (flat and 8 or 2))
  end
  lg.setColor(0.42, 0.19, 0.09, bright) -- twisted: dark under it, light running along it
  lg.setLineWidth(width + 2)
  lg.line(points)
  lg.setColor(GOLD[1], GOLD[2], GOLD[3], bright)
  lg.setLineWidth(width)
  lg.line(points)
  lg.setLineWidth(1)
  lg.setColor(1, 1, 0.85, bright)
  for i = math.floor(self.t * 14) % 4, 40, 4 do lg.rectangle("fill", math.floor(points[i * 2 + 1]) - 1, math.floor(points[i * 2 + 2]) - 1, 2, 2) end
end

function Spiders:draw()
  local lg, a, st, t, pace, house = love.graphics, self.arena, self.state, self.t, self:pace(), SHEETS.house
  lg.setColor(1, 1, 1)
  for i = 0, math.floor((a.x1 - a.x0) / 32) - 1 do put(house, house.net[1] + i % 2, a.x0 + 16 + i * 32, a.floor) end
  if self.shut > 0 then -- the doors
    local d, k = self.door, house.shutter[1] - 1
    for _, x in ipairs({ d.x, a.x0 - d.w }) do for off = 0, d.h - 1, SHUTTER do
      local high = math.min(SHUTTER, d.h * self.shut - off)
      if high > 0 then
        rag:setViewport(k % house[6] * house[2] + house[4] - 16, math.floor(k / house[6]) * house[3] + house[5], 32, high)
        lg.draw(house.img, rag, x + d.w / 2 - 16, d.y + off)
      end
    end end
  end

  if st == "rope" then
    local k = t / pace / T.ropeEvery % 1
    local low = (1 + math.cos(k * 2 * math.pi)) / 2 -- 1 as it comes by the net
    local _, y = self:herEnd()
    local middle = (self.him.y + 20 + y) / 2
    self:thread((a.floor - 8 - middle) * low - 190 * (1 - low), 2 + 3 * low, 0.45 + 0.55 * low, true)
  elseif st == "ropeTell" then self:thread(-190 * self:far(T.rope.tell), 3, 0.9, true)
  elseif self.alone and st ~= "let" then -- an end that nobody holds
    local b = self.alone
    local up = b == self.him and 1 or -1
    lg.setColor(GOLD[1], GOLD[2], GOLD[3], 0.8)
    lg.setLineWidth(2)
    local points = {}
    for i = 0, 16 do points[i * 2 + 1], points[i * 2 + 2] = b.cx + i * 1.8 * math.sin(t * 3 + i * 0.16), math.min(a.floor - 1, b.y + b.h / 2 + 8 * i * up) end
    lg.line(points)
    lg.setLineWidth(1)
  elseif st ~= "untied" and st ~= "dead" then
    local taut = st:find("^throw") or st == "turn"
    self:thread(taut and 0 or 24, 2, 0.95)
  end

  lg.setColor(1, 1, 1)
  local cx, _, lo, hi = self:danger()
  if st == "needleTell" and self.aim then -- the slit
    put(house, once(house.slit, self:far(T.needle.tell) * 1.3), self.aim, a.floor - (self.aimU < 60 and 0 or self.aimU - 40) - 2)
  elseif st == "hemTell" and self.hemX then -- a ripple in the net, where the stitches will run
    local run = T.hemSpeed * T.hemTime * self:far(T.hem.tell)
    for d = 0, run, 24 do put(house, house.slit[1], self.hemX + self.way * d, a.floor - 1 - 2 * math.abs(math.sin(t * 14 + d))) end
  elseif st == "hem" then
    for i = 5, 0, -1 do put(house, house.stitch[1] + i % 2, self.hemX - self.way * i * 28, a.floor, 0, self.way, i < 3 and 1 or 1 - (i - 2) * 0.28) end
  elseif st == "embraceTell" or st == "embrace" then -- as far as her arms reach: a web that closes with them
    local h, shut = self.her, st == "embrace" and math.min(0.45, t / T.hugTime * 0.45) or 0
    local grow = st == "embrace" and 1 or self:far(T.embrace.tell * 0.6)
    local mx, my, rx, ry = h.cx, h.y + h.h / 2, (h.w / 2 + T.hug) * grow, (h.h / 2 + T.hug) * grow
    lg.setColor(0.98, 0.93, 0.82, st == "embrace" and 0.95 or 0.2 + 0.4 * grow)
    lg.setLineWidth(st == "embrace" and 3 or 2)
    for ring = 1, 3 do
      local points, k = {}, (1 - (ring - 1) * 0.16) * (1 - shut)
      for i = 0, 48 do
        local ang = i / 48 * 2 * math.pi
        local s, c, z = k * (0.95 + 0.05 * math.abs(math.cos(ang * 6))), math.cos(ang), math.sin(ang)
        s = s / math.max(math.abs(c), math.abs(z)) ^ 0.75 -- nearly a square, as what it reaches is
        points[#points + 1], points[#points + 2] = mx + c * rx * s, math.min(a.floor, my + z * ry * s)
      end
      lg.line(points)
    end
    for i = 0, 11 do local ang = (i + 0.5) / 12 * 2 * math.pi local c, s = math.cos(ang) * (1 - shut), math.sin(ang) * (1 - shut) lg.line(mx + c * rx * 0.68, math.min(a.floor, my + s * ry * 0.68), mx + c * rx, math.min(a.floor, my + s * ry)) end
    lg.setLineWidth(1)
  elseif st == "present" then put(house, once(house.burst, t / (T.burstTime * pace)), cx, a.floor - (lo + hi) / 2) end
  lg.setColor(1, 1, 1)
  if self.gift and st == "presentTell" then -- it swells as it is about to go
    local s = 1 + 0.35 * self:far(T.present.tell) ^ 3 + 0.05 * math.sin(t * (10 + 20 * t))
    put(house, loop(house.present, t * (1 + t)), self.gift.x, a.floor - self.gift.u, 0.2 * math.sin(t * 6), s, s)
  end
  lg.setColor(1, 1, 1)
end

function Spiders:drawGlow(lighting, ox, oy)
  local floor, st = self.arena.floor, self.state
  self:drawLight(lighting, ox, oy)
  if self.gift and st == "presentTell" then lighting:glowAt(self.gift.x + ox, floor - self.gift.u + oy, 40 + 30 * self.t, 1, 0.85, 0.45, 0.8) end
  if st == "present" then lighting:glowAt(self.aim + ox, floor - self.aimU - 60 + oy, 150, 1, 0.85, 0.45, 0.8) end
  if st == "needleTell" and self.aim then lighting:glowAt(self.aim + ox, floor - (self.aimU < 60 and 0 or self.aimU - 40) + oy, 34, 1, 0.95, 0.7, 0.8) end
  if st == "let" then lighting:glowAt(self.knot.cx + ox, self.knot.y + 35 + oy, 40 + 6 * math.sin(self.t * 4), 1, 0.8, 0.4, 0.9) end
  for _, l in ipairs(self.freed) do if l.t > l.wait and l.y > -60 then lighting:glowAt(l.x + ox, l.y + oy, 22, 1, 0.9, 0.45, 0.8) lighting:glowAt(l.x + ox, l.y + oy, 7, 1, 1, 0.8, 1) end end
end

function Spiders:addLights(list)
  local him, her = self.him, self.her
  if not him.gone or self.state == "let" or self.state == "untied" then list[#list + 1] = { x = him.cx, y = him.y + 20, radius = 190, color = { 1, 0.86, 0.52 } } end
  list[#list + 1] = { x = her.cx, y = her.y + 60, radius = her.gone and 120 or 190, color = { 0.8, 0.74, 0.64 } }
  if self.state == "hem" then list[#list + 1] = { x = self.hemX - self.way * 40, y = self.arena.floor - 30, radius = 130, color = { 1, 0.9, 0.62 } } end -- her stitches
  if self:isThere(self.thorn) then list[#list + 1] = { x = self.thorn.cx, y = self.thorn.y + 90, radius = 110, color = { 0.8, 0.78, 0.65 } } end
end

function Spiders:drawDebug() end

return Spiders

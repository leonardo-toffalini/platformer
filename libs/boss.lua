local Object = require("libs.classic")
local Platform = require("libs.platform")
local Sound = require("libs.sound")
local Figure, Flourish = require("libs.figure"), require("libs.flourish")

-- What all bosses share (concept/bosses/README.md): hidden health, the break, the loose light, mercy, choosing moves,
-- chains, openings. A boss (libs/tock.lua, libs/hush.lua) extends this and has:
--   T        its numbers: health, breakEvery, faster, and for each move { tell, open, from, to }: how long its tell and its
--            opening are, and the distances between the two bodies it starts from
--   SOFT, ATTACK, UNHURT, DOWN   sets of its states: harmless; its attacks; not to be hit; a break
--   x, y, w, h, dir, arena, state, and turnOver(player), which begins a break
--   MAGIC    the sheet its effects are drawn from (tools/spriteGen/magic.js), for one that is pixel art through and through: then its
--            pictures aren't squeezed either, as every way it bends is drawn
--   gives, learn   the move its light gives, and the words that say how it is used
local Boss = Object:extend()
Boss.elite = true -- the blow that finishes it gets the big effect (libs/impact.lua)

local R = {
  aimed = 0.6,                      -- where an attack goes is settled after this much of its tell
  chained = 0.3,                    -- the opening after a chain is this much longer
  gap = 0.35,                       -- between moves
  mercy = 0.6,                      -- after hurting the frog it waits this much longer
  broken = 2.2,
  lightAway = 150, lightBack = 0.3, -- the loose light: how far from the boss, and how long it takes to go back in
}
Boss.R = R

function Boss:resetRules()
  self.hp, self.toBreak = self.T.health, self.T.breakEvery
  self.last, self.unseen = {}, {}
  self.after, self.chained, self.mercy, self.light, self.quake = nil, false, false, nil, nil
  self.clock, self.shows, self.fx, self.felt = 0, {}, Flourish.new(self.LIGHT, self.DUST), nil
  self.press, self.pressV, self.nudge = 0, 0, 0
  self.fx.sheet = self.MAGIC and Figure.load(self.MAGIC)
end

function Boss:go(state) self.state, self.t = state, 0 end
function Boss:fast() return false end -- in its second phase
function Boss:worn() return 0 end -- how many breaks count so far, for one with T.quicker: each makes it that much faster, and after the first it joins its moves
function Boss:pace() return self.T.quicker and 1 - self.T.quicker * self:worn() or self:fast() and self.T.faster or 1 end
function Boss:beaten() return self.hp <= 0 end
function Boss:isDead() return self.state == "dead" end
-- its music (libs/score.lua), until it falls: what comes then is heard in silence
function Boss:music() return self.state ~= "dying" and self.state ~= "dead" and self.theme or nil end
function Boss:middle() return self.x + self.w / 2 end
function Boss:face(player) self.dir = player.x + player.w / 2 >= self:middle() and 1 or -1 end
-- between the two bodies
function Boss:gapTo(player) return math.abs(player.x + player.w / 2 - self:middle()) - self.w / 2 - player.w / 2 end

function Boss.touching(p, x, y, w, h) return p.x < x + w and p.x + p.w > x and p.y < y + h and p.y + p.h > y end
local touching = Boss.touching

-- an opening doesn't end on top of the frog: the boss stays harmless until it is clear of it or attacks
function Boss:isHarmless() return self.SOFT[self.state] or (self.close and not self.ATTACK[self.state]) end
function Boss:hurts(p) return touching(p, self.x, self.y, self.w, self.h) end
function Boss:cageHits() end                  -- something else of its that hurts the frog: { x } if it does

-- it hurt the frog: it ends what it is doing, and then lets it get up
function Boss:stung() self.mercy, self.after = true, nil end

-- "heavy" for the blow that breaks it. The last one is seen by its health (main.lua)
function Boss:hit(player)
  if self.UNHURT[self.state] or self:beaten() then return false end
  local damage = player:attackDamage()
  self.nudge, self.pressV = player.x + player.w / 2 < self:middle() and 6 or -6, self.pressV + 2.5
  self.hp = math.max(0, self.hp - damage)
  if not self.DOWN[self.state] then self.toBreak = self.toBreak - damage end -- a break doesn't lead to the next
  if self.toBreak > 0 and self.hp > 0 then return true end
  self.toBreak = self.T.breakEvery
  self.after, self.light = nil, nil
  self:turnOver(player)
  return "heavy"
end

-- which way a break throws it: away from the frog, but not into a wall
function Boss:thrown(player)
  if self:middle() < self.arena.x0 + 110 then return 1 elseif self:middle() > self.arena.x1 - 110 then return -1 end
  return self:middle() >= player.x + player.w / 2 and 1 or -1
end

-- broken: a light comes out of it if the frog is hurt, on its far side unless the wall is there
function Boss:loosenLight(player)
  if player.hp >= player.maxHp then return end
  local a, side = self.arena, self:middle() >= player.x + player.w / 2 and 1 or -1
  local x = self:middle() + side * R.lightAway
  if x < a.x0 + 20 or x > a.x1 - 20 then x = self:middle() - side * R.lightAway end
  self.light = { x = x, y = a.floor - 34, homeX = x, t = 0 }
end

function Boss:updateLight(dt, player)
  local l = self.light
  if not l then return end
  l.t = l.t + dt
  local back = (l.t - R.broken + R.lightBack) / R.lightBack
  if back >= 1 or not self.DOWN[self.state] then self.light = nil return end
  l.x = l.homeX + (self:middle() - l.homeX) * math.max(0, back)
  local x, y, w, h = player:getTongueHitbox()
  if touching(player, l.x - 15, l.y - 15, 30, 30) or x and touching({ x = x, y = y, w = w, h = h }, l.x - 15, l.y - 15, 30, 30) then
    self.light = nil
    player.hp = math.min(player.maxHp, player.hp + 1)
    player:gulp()
  end
end

function Boss:drawLight(lighting, ox, oy) -- and all the rest that shines
  self.fx:glow(lighting, ox, oy)
  local l = self.light
  if not l then return end
  lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 26, 0.75, 1, 0.4, 0.8)
  lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 9, 1, 1, 0.8, 1)
end

-- the way in, shut while the fight lasts (door, shut: how far, 0..1) and opened again once self.opening is set
function Boss:shutDoor(solids)
  self.wall = Platform(self.door.x, self.door.y, self.door.w, self.door.h, { 255, 0, 0 })
  table.insert(solids, self.wall)
  local o = self.arena.other -- a second way out, that shuts with it
  self.wall2 = o and Platform(o.x, o.y, o.w, o.h, { 255, 0, 0 })
  if o then table.insert(solids, self.wall2) end
end

function Boss:updateDoor(solids, dt)
  self.shut = math.max(0, math.min(1, self.shut + ((self.wall and not self.opening) and 2.5 or -1) * dt))
  if self.opening and self.wall and self.shut == 0 then
    for i = #solids, 1, -1 do if solids[i] == self.wall or solids[i] == self.wall2 then table.remove(solids, i) end end
    self.wall, self.wall2 = nil, nil
  end
end

---------------------------------------------------------------- what most of them do alike (libs/briar.lua, vesper.lua, molt.lua, stilt.lua)

function Boss:fresh(x, y, dir)
  self:resetRules()
  self.x, self.y, self.dir, self.vx, self.vy, self.turn = x, y, dir, 0, 0, dir
  self.breaks, self.bits, self.shut, self.wall, self.wall2, self.opening, self.close = 0, {}, 0, nil, nil, false, nil
  self:go("sleep")
end

-- a kind of boss's sets of states, from its moves. attacks: those of them in which its body hurts. first: what it does when it is up from a break
function Boss:states(moves, attacks, first)
  local function set(names) local s = {} for n in names:gmatch("%S+") do s[n] = true end return s end
  self.MOVES, self.FIRST, self.ATTACK = moves, first, set(attacks)
  self.UNHURT, self.DOWN = set("sleep wake dying dead"), set("flip down")
  self.SOFT = set("sleep wake gap open flip down dying dead")
  for _, m in ipairs(moves) do self.SOFT[m .. "Tell"], self.SOFT[m] = true, not self.ATTACK[m] or nil end
end
function Boss:begin(move) self:go(move .. "Tell") end
function Boss:again() self:start(self.FIRST) self.after = nil end
function Boss:soulAt() return self:middle(), self.arena.floor - 60 end
function Boss:release() self.opening, self.freed = true, 0 end
-- room to step back from a strike
function Boss:roomBehind(player, far) local px = player.x + player.w / 2 return px > self.arena.x0 + far and px < self.arena.x1 - far end
-- another size, in the same place
function Boss:shape(w, h) self.x, self.y, self.w, self.h = self:middle() - w / 2, self.y + self.h - h, w, h end
-- a strike forward from its middle: x, y, w, h
function Boss:strikeBox(reach, high)
  local long = self.w / 2 + reach
  return self.dir > 0 and self:middle() or self:middle() - long, self.y + self.h - high, long, high
end

function Boss:within(x) return math.max(self.arena.x0, math.min(self.arena.x1 - self.w, x)) end
-- the side of x (1 right, -1 left) with room for something this far from it: the one it is on, if that will do
function Boss:sideOf(x, far)
  local side = self:middle() < x and -1 or 1
  if x + side * far < self.arena.x0 + self.w / 2 or x + side * far > self.arena.x1 - self.w / 2 then side = -side end
  return side
end

-- flies toward a point (its middle, and its feet), easing in
function Boss:fly(cx, feet, speed, dt)
  local a, w, h = self.arena, self.w, self.h
  cx, feet = math.max(a.x0 + w / 2, math.min(a.x1 - w / 2, cx)), math.max(a.top + h, math.min(a.floor, feet))
  local dx, dy = cx - self:middle(), feet - self.y - h
  local d = math.sqrt(dx * dx + dy * dy)
  local step = math.min(d, math.min(speed, d * 9) * dt)
  if d > 0.01 then self.x, self.y = self.x + dx / d * step, self.y + dy / d * step end
end

function Boss:fall(dt)
  self.vy = self.vy + 1700 * dt
  self.y = math.min(self.arena.floor - self.h, self.y + self.vy * dt)
  if self.y >= self.arena.floor - self.h then self.vy = 0 return true end
end

function Boss:knock(player)
  self.breaks = self.breaks + 1
  Sound.play("crack", 1.3)
  self.vx, self.vy, self.quake = self:thrown(player) * 140, -300, 0.12
  self:go("flip")
end

function Boss:shards(x, y, n, speed, color)
  local r = love.math.random
  for i = 1, n do self.bits[#self.bits + 1] = { x = x + (r() - 0.5) * 30, y = y, t = 0, life = 0.4 + r() * 0.6, size = 2 + 2 * (i % 2), vx = (r() - 0.5) * speed, vy = -r() * speed, color = color } end
end

function Boss:drawBits()
  if self.outlined then return end
  self.fx:draw(self.arena.x0, self.arena.x1)
  for _, b in ipairs(self.bits) do
    love.graphics.setColor(b.color[1], b.color[2], b.color[3], math.min(1, (b.life - b.t) * 4))
    love.graphics.rectangle("fill", math.floor(b.x), math.floor(b.y), b.size, b.size)
  end
  love.graphics.setColor(1, 1, 1)
end

-- an opening is over. near: the strike for whoever is still that close to it, but not twice running
function Boss:crowded(player, near) if self.last[1] ~= near and self:gapTo(player) < 30 and self:fits(near, player) then self:start(near) else self:go("gap") end end

-- the pictures of a sheet: n of them, so many side by side, w x h each
function Boss.cut(image, n, wide, w, h)
  local l = {}
  for i = 0, n - 1 do l[i + 1] = love.graphics.newQuad(i % wide * w, math.floor(i / wide) * h, w, h, image:getDimensions()) end
  return l
end
function Boss.around(t, rate, n) return math.min(t * rate % n, n - 1e-3) end -- round and round n keys, and anywhere between two of them

-- draws it, but nothing past the walls or in the floor
function Boss:indoors(draw)
  local lg, a = love.graphics, self.arena
  local cx, cy, cw, ch = lg.getScissor()
  local x0, y0 = lg.transformPoint(a.x0 - 32, (a.top or 0) - 400)
  local x1, y1 = lg.transformPoint(a.x1 + 32, a.floor + 1)
  lg.intersectScissor(x0, y0, math.max(0, x1 - x0), math.max(0, y1 - y0))
  draw()
  if cx then lg.setScissor(cx, cy, cw, ch) else lg.setScissor() end
end

-- a place that hurts, or is about to: a strip of light, soft along its long edges
function Boss.band(x, y, w, h, r, g, b, alpha)
  local lg, across = love.graphics, math.min(w, h)
  for i = 0, across - 1, 4 do
    lg.setColor(r, g, b, alpha * math.sqrt(math.sin(math.pi * (i + 2) / (across + 4))) * (i % 8 == 0 and 1 or 0.82))
    if w > h then lg.rectangle("fill", x, y + i, w, math.min(4, across - i)) else lg.rectangle("fill", x + i, y, math.min(4, across - i), h) end
  end
end

-- what it held goes up in lights. self.freed: seconds since then
function Boss:drawFreed(lighting, ox, oy, r, g, b)
  for i = 1, 14 do
    local t = (self.freed or 0) - i * 0.22
    if t > 0 and t < 6 then lighting:glowAt(self:middle() + math.sin(i * 2.4) * 60 + math.sin(t * 1.4 + i) * 20 + ox, self.arena.floor - 14 - t * (48 + i % 3 * 16) + oy, 7, r, g, b, 0.8 * math.min(1, t, 6 - t)) end
  end
end

function Boss:drawDoors(roots)
  if self.shut <= 0 or self.outlined then return end
  roots(self.door, self.shut)
  if self.arena.other then roots(self.arena.other, self.shut) end
end

-- the states all of them have: sleep and wake (woken(player): it has come far enough in), flip, down and dying. True if it was one of
-- these. again(player): what it does when it is up from a break
function Boss:shared(solids, dt, player)
  local st, t = self.state, self.t
  if st == "sleep" then
    if self:woken(player) then self:go("wake") self:face(player) self:shutDoor(solids) end
  elseif st == "wake" then
    if t > (self.met and self.T.metTime or self.T.wakeTime) then self.met = true self:go("gap") end
  elseif st == "flip" then
    self.x = self:within(self.x + self.vx * dt)
    if self:fall(dt) and t > 0.3 then
      Sound.play("thud", 1.2)
      self.quake = 0.08
      if self:beaten() then self:go("dying") else self:go("down") self:loosenLight(player) end
    end
  elseif st == "down" then
    if t > R.broken then self:again(player) end
  elseif st == "dying" then
    if t > 3 then self:go("dead") self.justDied = true end
  else return st == "dead" end
  return true
end

function Boss:before(dt, player)
  self.t = self.t + dt
  self.close = (self.SOFT[self.state] or self.close) and touching(player, self.x, self.y, self.w, self.h)
end

function Boss:done(solids, dt, player)
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t, b.vy = b.t + dt, b.vy + 1000 * dt
    b.x, b.y = b.x + b.vx * dt, math.min(self.arena.floor - 2, b.y + b.vy * dt)
    if b.t > b.life then table.remove(self.bits, i) end
  end
  self.turn = math.max(-1, math.min(1, self.turn + self.dir * 12 * dt))
  self:updateLight(dt, player)
  self:updateDoor(solids, dt)
  self:live(dt)
end

---------------------------------------------------------------- how it moves, to look at

Boss.LIGHT, Boss.DUST = { 1, 0.8, 0.45 }, { 0.6, 0.52, 0.44 } -- its light, and what its floor is made of
function Boss:heart() return self:middle(), self.y + self.h * 0.45 end  -- the middle of what is drawn
function Boss:eye() return self:middle() + self.dir * self.w * 0.4, self.y + self.h * 0.2 end
function Boss:isGone() return self.hidden end -- there is nothing of it to see

-- the last thing in its update. It sees by its state what it is doing: draws light in while it winds up, a star when it is about to
-- go, dust where it lands, its own picture behind it when it is fast. And it gives: pressed flat by a landing, long in a leap
function Boss:live(dt)
  local fx, st, a = self.fx, self.state, self.arena
  self.clock = self.clock + dt
  local was = self.felt or { state = st, x = self:middle(), feet = self.y + self.h, vy = 0, beat = 0 }
  local x, feet = self:middle(), self.y + self.h
  local vx, vy = (x - was.x) / dt, (feet - was.feet) / dt
  local hx, hy = self:heart()
  local onFloor, tell, attack = feet > a.floor - 4, st:sub(-4) == "Tell", self.ATTACK[st] or false
  local gone = self:isGone()
  if math.abs(vx) + math.abs(vy) > 4000 then vx, vy = 0, 0 end -- it was put there
  local speed = math.sqrt(vx * vx + vy * vy)

  -- its body is a spring
  local want = 0
  local length = tell and self.move and self.T[self.move] and self.T[self.move].tell * self:pace()
  if length then
    local k = math.min(1, self.t / length)
    want = 0.07 * k
    if k < 0.85 and not gone then was.beat = was.beat + dt * (14 + 30 * k) while was.beat > 1 do was.beat = was.beat - 1 fx:inward(self.reach and self:reach() or 60 + math.max(self.w, self.h)) end end
    if not gone and self.t >= length - 0.14 and not was.starred then was.starred = true local ex, ey = self:eye() fx:star(ex, ey, 26) end
  elseif st == "open" or self.DOWN[st] then want = 0.03 * math.sin(self.clock * 7)
  elseif attack then want = -0.05 end
  self.pressV = self.pressV + ((want - self.press) * 460 - 21 * self.pressV) * dt
  self.press = math.max(-0.22, math.min(0.26, self.press + self.pressV * dt))
  self.nudge = self.nudge * math.exp(-16 * dt)

  if st ~= was.state then
    was.starred, was.beat = false, 0
    if attack and not gone then -- it goes
      self.pressV = self.pressV - 2.4
      fx:burst(hx - self.dir * self.w * 0.3, hy, 7, 380, self.dir > 0 and math.pi or 0, 0.7)
      if onFloor then fx:puffs(x - self.dir * self.w * 0.3, feet, 6, 190, -self.dir) end
    end
    if self.DOWN[st] and not self.DOWN[was.state] then -- broken
      fx:ring(hx, hy, 130) fx:ring(hx, hy, 80, 1, 0.07)
      fx:burst(hx, hy, 22, 620)
      self.pressV = self.pressV + 4
    end
    if was.state == "wake" and not was.up then was.up = true fx:ring(hx, hy, 170, 1, 0, 0.6) if onFloor then fx:puffs(x, feet, 10, 200) end end
    if st == "dying" or st == "let" then fx:ring(hx, hy, 220, 1, 0, 0.9) end
    if st == "dead" and was.state ~= "dead" and self.justDied then
      fx:ring(hx, hy, 300, 1, 0, 1.1) fx:ring(hx, hy, 190, 1, 0.15, 1)
      for _ = 1, 30 do fx:ember(x + fx:random(-0.6, 0.6) * self.w, feet - fx:random(0, self.h), 150) end
    end
  end
  if self:fast() and not was.fast and not self.DOWN[st] and not self.UNHURT[st] then -- the second half begins
    was.fast = true
    for i = 0, 2 do fx:ring(hx, hy, 120 + 60 * i, 1, i * 0.09, 0.55) end
    fx:burst(hx, hy, 26, 520)
  end

  if was.vy > 260 and vy < 40 and onFloor then -- lands
    self.pressV = self.pressV + math.min(5, was.vy * 0.005)
    fx:puffs(x, feet, 6 + math.floor(math.min(10, was.vy / 90)), 90 + was.vy * 0.2)
  end
  if self.quake and not gone then
    local n = self.quake * 60
    fx:puffs(x, a.floor, math.floor(6 + n), 180 + self.quake * 900)
    fx:chips(x, a.floor, math.floor(3 + n * 0.8), 200 + self.quake * 900)
    fx:ring(x, a.floor - 2, 60 + self.quake * 500, 0.14, 0, 0.45)
  end
  was.soon = (was.soon or 0) - dt
  if was.soon < 0 then
    was.soon = 0.03
    if attack and speed > 220 and not gone and self.shown then local g = self.shown g.t, g.hx, g.hy = 0, hx, hy fx.ghosts[#fx.ghosts + 1] = g end
    if onFloor and speed > 300 and not gone then fx:puffs(x - self.dir * self.w * 0.3, feet, 1, 70, vx > 0 and -1 or 1) end
    local r = fx:random(0, 1)
    if gone then -- nothing
    elseif st == "dying" or st == "let" then if r < 0.8 then fx:ember(x + fx:random(-0.5, 0.5) * self.w, feet - fx:random(0, self.h), 170) end
    elseif self.DOWN[st] then if r < 0.4 then fx:ember(x + fx:random(-0.5, 0.5) * self.w, feet - fx:random(0, self.h), 90) end
    elseif was.fast and st ~= "dead" and r < 0.2 then fx:ember(x + fx:random(-0.5, 0.5) * self.w, feet - fx:random(0.2, 1) * self.h, 80) end
  end
  was.state, was.x, was.feet, was.vy = st, x, feet, vy
  self.felt = was
  fx:update(dt, hx, hy, a.floor)
end

-- draws a picture of its sheet (self.figure) as love.graphics.draw would, and gives with the spring. feet: how far below y they are.
-- shows: what remembers the last picture, if it isn't the boss itself
function Boss:put(key, x, y, r, sx, sy, ox, oy, row, feet, shows)
  local s = (shows or self.MAGIC) and 0 or self.press
  sx, sy = (sx or 1) * (1 + s * 0.7), (sy or 1) * (1 - s)
  y = y + (feet or 0) * s
  if not shows then x = x + math.floor(self.nudge + 0.5) end
  local i = self.figure:frame(shows or self.shows, key, self.clock)
  if not shows and not self.outlined then self.shown = { figure = self.figure, i = i, x = x, y = y, r = r or 0, sx = sx, sy = sy, ox = ox, oy = oy, row = row } end
  self.figure:draw(i, x, y, r, sx, sy, ox, oy, row)
end
-- a one-off through n keys in that many seconds: quick at first
function Boss.through(t, time, n) return (1 - (1 - math.max(0, math.min(1, t / time))) ^ 1.7) * (n - 1) end

---------------------------------------------------------------- choosing what to do

-- can this move start from here? chained: as part of a chain
function Boss:fits(move, player)
  local gap = self:gapTo(player)
  return gap >= self.T[move].from and gap <= self.T[move].to
end

-- at random among the moves that fit: never the same three times running, and one unseen for five turns goes first
function Boss:choose(player, moves)
  local fit, best = {}, nil
  for _, m in ipairs(moves) do self.unseen[m] = self.unseen[m] or 0 end
  for _, m in ipairs(moves) do
    if self:fits(m, player) and not (self.last[1] == m and self.last[2] == m) then
      fit[#fit + 1] = m
      if self.unseen[m] >= 5 and (not best or self.unseen[m] > self.unseen[best]) then best = m end
    end
  end
  return best or fit[1] and fit[love.math.random(#fit)] or moves[#moves]
end

-- chain: what follows what in the second phase, or once it is worn
function Boss:start(move, chained)
  for m, n in pairs(self.unseen) do self.unseen[m] = m == move and 0 or n + 1 end
  self.last = { move, self.last[1] }
  self.move, self.chained = move, chained
  self.after = (self:fast() or self:worn() > 0) and not chained and self.CHAIN[move] or nil
  self.aim = nil
  self:begin(move)
end

-- an attack is over: the next one of a chain, or the opening
function Boss:finish(player, open)
  local nextMove = self.after
  self.after = nil
  if nextMove and self:fits(nextMove, player, true) then self:start(nextMove, true) return end
  self:go(open or "open")
end

function Boss:openFor() return self.T[self.move].open + (self.chained and R.chained or 0) end

-- winding up: it turns with the frog until the spot is settled. True when it is time
function Boss:tell(player, time)
  time = time * self:pace()
  if self.t < time * R.aimed or not self.aim then self:face(player) self.aim = player.x + player.w / 2 end
  return self.t >= time
end

return Boss

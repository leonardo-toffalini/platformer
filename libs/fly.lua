local Object = require("libs.classic")
local Room = require("libs.room")

-- A bog fly: buzzes erratically around its home spot. When the frog comes close it hovers just out of reach, pulls
-- back buzzing hard (the warning), darts at where the frog was and past it, then hangs tired for a moment. A tongue
-- attack that misses close by makes it dart aside. Now and then, left alone, it sits down on a dead bough near home; the
-- frog can creep up on it there, a few steps at a time, but hurrying or missing startles it.
-- It sees everything many times over, and frightened, by a miss, by being startled or after a dart, it makes the frog see
-- that way too: for a while there are three of it, turning round each other. Only the real one glows, and only that one
-- can be hurt or hurts. (Not in the Hollow: plain, set in main.lua.) Touching it hurts the frog. It has 1 health: the tongue catches it and reels it into the frog's mouth (a hit that
-- left some would knock it away instead); it comes back to its home spot after a while. It never leaves the screen, nor chases a frog that has.
-- A steady one (steady in a pane of the layout) keeps to its place over a gap and leaves the frog alone: it is there to be bounced off, across.
-- It still stings when touched, glows brighter so that it can be told from the others, and is back sooner.
local Fly = Object:extend()

local T = {
  aggroRange = 190,     -- goes for the frog inside this distance
  hoverX = 105, hoverY = 45, -- hovers this far to the side of the frog and above it
  noticeTime = 0.5,     -- hovers at least this long before its first dart
  dartRange = 170,
  aimTime = 0.4,        -- pulling back, before it darts
  pullBack = 45,
  dartSpeed = 420,
  overshoot = 55,       -- darts this far past where the frog was
  dartStop = 3200,
  tiredTime = 1,        -- hangs still after a dart
  restTime = 2,       -- then only hovers for at least this long
  dodgeRange = 130,     -- an attack that hits nothing, this near, makes it dart aside...
  dodgeSpeed = 320, dodgeTime = 0.18,
  shyTime = 1.5,        -- ...but not again for this long
  landFar = 280,        -- settles only while the frog is further off than this...
  flyTime = { 9, 18 },  -- ...and it has flown about for this long, at random between the two
  sitTime = { 5, 9 },   -- then it sits for this long
  landReach = 200,      -- on a dead bough this near its home
  landTry = 5,          -- gives up on a spot it can't get to
  feet = 12,            -- from its middle to its feet (tools/spriteGen)
  nerveRange = 170,     -- settled, the frog moving this near takes its nerve...
  nerve = 85,           -- ...and this many pixels take all of it
  calmTime = 1.2,       -- it gets it all back in this long while the frog is still
  leash = 260,          -- never strays further than this from home
  speed = 85,           -- top speed while chasing
  homeSpeed = 70,
  screenEdge = 16,      -- stays this far inside the screen
  accel = 260,
  manyTime = 3.6, manyRest = 5, -- there are three of it this long, and not again for this long after
  spread = 0.18, turn = 0.9,    -- seconds to part, and turns per second
  buzz = 3,             -- screen pixels of high-frequency jitter (drawn only)
  backoffTime = 0.9,    -- after stinging the frog it flies off for this long
  reelTime = 0.13,      -- caught: pulled into the mouth over this long
  respawnTime = 5,
  steadyBack = 2,       -- the same for a steady one
  steadyLoop = 0.35,    -- how much of the loop around its home a steady one flies
  appearTime = 0.5,
  health = 1,
}

-- the sheet (tools/spriteGen): 1 art pixel is 1 screen pixel, twice the map's density
local CELL, BODY_X, BODY_Y = 44, 22, 25 -- the body's middle in its cell
local BEATS = 4                         -- wing positions, in each of the first three
-- the first frame of each. AIM and TIRED have EASE steps of the four wing positions, further into it with each
local FLY, AIM, TIRED, CAUGHT, DART, SETTLED, RUB, LEGS, WARY, FOLD = 1, 5, 21, 37, 38, 42, 50, 58, 61, 65
local FRAMES, WIDE, EASE = 67, 8, 4
local INTO = 0.12 -- seconds to get into another pose, as it is drawn: what it does doesn't wait for that

local function dist(x, y) return math.sqrt(x * x + y * y) end
local function between(t) return t[1] + (t[2] - t[1]) * love.math.random() end

local image, quads

function Fly:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/enemies/fly.png")
    quads = {}
    for i = 0, FRAMES - 1 do quads[i + 1] = love.graphics.newQuad(i % WIDE * CELL, math.floor(i / WIDE) * CELL, CELL, CELL, image:getDimensions()) end
  end
  self.w, self.h = 22, 16
  self.homeX, self.homeY = x, y -- centre of its hover area, as placed in Tiled
  self.seed = love.math.random() * 100
  self:respawn()
end

function Fly:respawn()
  self.x, self.y = self.homeX - self.w / 2, self.homeY - self.h / 2
  self.vx, self.vy = 0, 0
  self.dir = 1
  self.state = "fly"
  self.t = self.seed
  self.timer = 0
  self.appear = T.appearTime
  self.hp = T.health
  self.many, self.whole = 0, 0
  self.bow, self.droop, self.sat, self.raised = 0, 0, 0, 0
  self.rested, self.shy, self.bored, self.spot, self.watched = T.noticeTime, 0, 0, nil, nil
  self.patience = love.math.random() * T.flyTime[2] -- so they don't all sit down together
end

function Fly:isSolidToPlayer()
  return self.state ~= "backoff" and self.state ~= "caught" and self.state ~= "gone" and self.appear <= 0
end
function Fly:isHarmless() return self.state == "landed" end

-- three of it, for a while
function Fly:split()
  if self.plain or self.many > 0 or self.whole > 0 then return end
  self.many, self.whole, self.parted, self.round = T.manyTime, T.manyTime + T.manyRest, 0, 0
end

-- where the kth of the three is from the middle of them; the first is the real one
local PLACES = { { 0, -26 }, { -46, 14 }, { 46, 14 } }
function Fly:place(k)
  if self.many <= 0 then return 0, 0 end
  local a, apart, p = self.round * 2 * math.pi, math.min(1, self.parted / T.spread, self.many / T.spread), PLACES[k]
  local c, s = math.cos(a), math.sin(a)
  return (p[1] * c - p[2] * 1.6 * s) * apart, (p[1] / 1.6 * s + p[2] * c) * apart
end


local function overlaps(x, y, w, h, s)
  return x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y
end
local function blocked(solids, x, y, w, h)
  for _, s in ipairs(solids) do
    if overlaps(x, y, w, h, s) then return true end
  end
  return false
end

-- moving further out past the screen's edge on one axis
local function leaving(from, to, size, limit)
  return to < from and to < T.screenEdge or to > from and to + size > limit - T.screenEdge
end

-- caught by the tongue
function Fly:hit(player)
  if not self:isSolidToPlayer() then return false end
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then self:stung(player) return true end
  self.state, self.many = "caught", 0
  self.player = player
  self.timer = T.reelTime
  self.fromX, self.fromY = self.x, self.y
  return true
end

-- by a water shrew (libs/shrew.lua)
function Fly:eaten() self.many = 0 self.state, self.timer = "gone", T.respawnTime end

-- stung the frog: back off for a moment so it doesn't sting again straight away
function Fly:stung(player)
  self.state = "backoff"
  self.timer = T.backoffTime
  local away = (self.x + self.w / 2 >= player.x + player.w / 2) and 1 or -1
  self.vx, self.vy = away * 160, -140
end

local function steer(v, target, a, dt)
  if v < target then return math.min(v + a * dt, target) end
  return math.max(v - a * dt, target)
end

-- how far it is into each pose, 0..1: bow, nose down before it darts; droop, hanging tired; sat, its wings folded and its legs on the
-- bough; raised, its wings up again as it loses its nerve
function Fly:ease(dt)
  local function to(v, on, time) return on and math.min(1, v + dt / time) or math.max(0, v - dt / time) end
  self.bow = self.state == "dart" and 0 or to(self.bow, self.state == "aim", INTO)
  self.droop = to(self.droop, self.state == "tired", 2 * INTO)
  self.sat = self.state == "landed" and to(self.sat, true, INTO) or 0
  self.raised = to(self.raised, self.state == "landed" and self.nerve < 0.6, INTO)
end

function Fly:update(solids, dt, player, perches)
  self.t = self.t + dt
  self:ease(dt)
  self.appear = math.max(self.appear - dt, 0)
  local cx, cy = self.x + self.w / 2, self.y + self.h / 2

  self.whole = math.max(0, self.whole - dt)
  if self.state == "caught" then
    -- reeled into the frog's mouth
    self.timer = self.timer - dt
    local k = 1 - math.max(self.timer, 0) / T.reelTime
    local mx, my = self.player:mouthPosition()
    self.x = self.fromX + (mx - self.w / 2 - self.fromX) * k
    self.y = self.fromY + (my - self.h / 2 - self.fromY) * k
    if self.timer <= 0 then
      self.state = "gone"
      self.timer = self.steady and T.steadyBack or T.respawnTime
      self.player:gulp()
    end
    return
  elseif self.state == "gone" then
    self.timer = self.timer - dt
    if self.timer <= 0 then self:respawn() end
    return
  end

  self:watch(player)
  local ox, oy = self:place(1)
  if self.many > 0 then self.many, self.parted, self.round = math.max(0, self.many - dt), self.parted + dt, self.round + T.turn * dt end
  local sx, sy = self:place(1)
  sx, sy = sx - ox, sy - oy -- the real one turns with them
  self.rested = math.max(self.rested - dt, 0)
  self.shy = math.max(self.shy - dt, 0)
  self.timer = self.timer - dt
  if self.state == "landed" then self:sit(dt, player) return end

  local px, py, away -- the frog's middle and how far off it is, while it is on this pane's screen
  if player and player.y + player.h > 0 then
    px, py = player.x + player.w / 2, player.y + player.h / 2
    away = dist(px - cx, py - cy)
  end
  local chasing = not self.steady and away and away < T.aggroRange and dist(px - self.homeX, py - self.homeY) < T.leash

  -- where to go, by default a lazy loop around home
  local loop = self.steady and T.steadyLoop or 1
  local tx = self.homeX + (math.sin(self.t * 1.1) * 34 + math.sin(self.t * 2.7) * 10) * loop
  local ty = self.homeY + math.sin(self.t * 1.7) * 16 * loop
  local speed, accel = T.homeSpeed, T.accel
  if self.state == "backoff" then
    if self.timer <= 0 then self:calm() end
    tx, ty = cx + self.vx, cy + self.vy
  elseif self.state == "aim" then -- pulls back from the frog, buzzing hard, then darts at where it is now
    if not away then self:calm()
    else
      self.dir = px >= cx and 1 or -1
      if self.timer <= 0 then
        local d = math.max(1, away)
        self.state, self.timer = "dart", (d + T.overshoot) / T.dartSpeed
        self.vx, self.vy = (px - cx) / d * T.dartSpeed, (py - cy) / d * T.dartSpeed
      else tx, ty, speed = cx - (px - cx), cy - (py - cy), T.pullBack end
    end
  elseif self.state == "tired" then
    tx, ty = cx, cy + math.sin(self.t * 5) * 4
    if self.timer <= 0 then self:calm() self:split() end
  elseif self.state == "fly" then
    if chasing then -- hovers just out of the tongue's reach, on the side it is on, until it is ready to dart
      self.bored, self.spot = 0, nil
      tx = px + (cx >= px and 1 or -1) * T.hoverX + math.sin(self.t * 2.3) * 12
      ty = py - T.hoverY + math.sin(self.t * 3.1) * 10
      speed = T.speed
      if self.rested <= 0 and away < T.dartRange and self:clearTo(solids, px, py) then
        self.state, self.timer = "aim", T.aimTime
      end
    else
      self.rested = math.max(self.rested, T.noticeTime)
      if not self.steady and (not away or away > T.landFar) then self:lookToLand(solids, dt, perches) else self.bored, self.spot = 0, nil end
      if self.state == "landed" then return end
      if self.spot then tx, ty = self.spot.x, self.spot.y end
    end
  end

  if self.state == "dart" or self.state == "dodge" then
    if self.timer <= 0 then self:slow() end
  else
    local dx, dy = tx - cx, ty - cy
    local d = math.max(1, dist(dx, dy))
    local want = math.min(speed, d * 3)
    if self.state == "tired" then accel = T.dartStop end
    self.vx = steer(self.vx, dx / d * want, accel, dt)
    self.vy = steer(self.vy, dy / d * want, accel, dt)
    if self.state ~= "aim" and math.abs(self.vx) > 5 then self.dir = self.vx > 0 and 1 or -1 end
  end

  -- slides along the level instead of flying through it; a dart ends there
  local nx, bumped = self.x + self.vx * dt + sx, false
  if blocked(solids, nx, self.y, self.w, self.h) or leaving(self.x, nx, self.w, Room.paneW) then self.vx, bumped = -self.vx * 0.3, true else self.x = nx end
  local ny = self.y + self.vy * dt + sy
  if blocked(solids, self.x, ny, self.w, self.h) or leaving(self.y, ny, self.h, Room.paneH) then self.vy, bumped = -self.vy * 0.3, true else self.y = ny end
  if bumped and self.state == "dart" then self:slow() end
end

-- back to flying about
function Fly:calm() self.state, self.rested = "fly", T.restTime end

-- the end of a dart: it hangs tired for a moment. The end of a dodge: it just flies on
function Fly:slow()
  if self.state == "dart" then self.state, self.timer = "tired", T.tiredTime else self.state = "fly" end
end

-- a tongue attack that hit nothing, near it: it darts aside, once in a while. Not from downward ones, so it can still
-- be bounced on in a chain
function Fly:watch(player)
  if not player then return end
  if self.watched and (not player.attacking or player.swipeId ~= self.watched) then
    local missed = player.hitSwipe ~= self.watched
    self.watched = nil
    local dx, dy = self.x + self.w / 2 - player.x - player.w / 2, self.y + self.h / 2 - player.y - player.h / 2
    if missed and dist(dx, dy) < T.dodgeRange then
      if self.state == "landed" then self:startle()
      elseif not self.steady and self.shy <= 0 and (self.state == "fly" or self.state == "aim") then
        self.state, self.timer, self.shy = "dodge", T.dodgeTime, T.shyTime
        self:split()
        self.vx, self.vy = (dx >= 0 and 0.6 or -0.6) * T.dodgeSpeed, -0.8 * T.dodgeSpeed
      end
    end
  end
  if player.attacking and player.attackDir ~= "down" and player.attackDir ~= "downForward" then self.watched = player.swipeId end
end

-- can it dart at x, y without running into the level on the way?
function Fly:clearTo(solids, x, y)
  local cx, cy = self.x + self.w / 2, self.y + self.h / 2
  local n = math.ceil(dist(x - cx, y - cy) / 10)
  for k = 1, n - 1 do
    if blocked(solids, cx + (x - cx) * k / n - 5, cy + (y - cy) * k / n - 5, 10, 10) then return false end
  end
  return true
end

---------------------------------------------------------------- settling on a dead bough

-- the nearest dead bough (i in the layout) near home with no other fly on it, that it can fly straight to
function Fly:findSpot(solids, perches)
  local best, bestD
  for _, p in ipairs(perches or {}) do
    local d = dist(p.x - self.homeX, p.y - T.feet - self.homeY)
    if d < (bestD or T.landReach) and not (p.by and p.by ~= self and p.by.spot and p.by.spot.perch == p)
      and self:clearTo(solids, p.x, p.y - T.feet) then best, bestD = p, d end
  end
  if best then
    best.by = self
    return { x = best.x, y = best.y - T.feet, perch = best }
  end
end

-- left alone, it goes and sits down once in a while
function Fly:lookToLand(solids, dt, perches)
  self.bored = self.bored + dt
  if not self.spot then
    if self.bored < self.patience then return end
    self.bored = 0
    self.spot = self:findSpot(solids, perches)
    if not self.spot then self:getUp() end
  elseif self.bored > T.landTry then self:getUp()
  else
    local dx, dy = self.spot.x - self.x - self.w / 2, self.spot.y - self.y - self.h / 2
    if dist(dx, dy) < 4 then
      self.state, self.nerve, self.vx, self.vy = "landed", 1, 0, 0
      self.timer = between(T.sitTime)
      self.x, self.y = self.spot.x - self.w / 2, self.spot.y - self.h / 2
    end
  end
end

-- off its bough again, to fly about for a good while
function Fly:getUp()
  self.state, self.spot, self.bored, self.patience = "fly", nil, 0, between(T.flyTime)
end

-- settled: every bit the frog moves near it takes some of its nerve, and it calms while the frog is still
function Fly:sit(dt, player)
  local s = self.spot
  local near = player and dist(player.x + player.w / 2 - s.x, player.y + player.h / 2 - s.y) < T.nerveRange
  local moving = near and dist(player.vx, player.grounded and 0 or player.vy) or 0
  if moving > 20 then self.nerve = self.nerve - moving * dt / T.nerve
  else self.nerve = math.min(1, self.nerve + dt / T.calmTime) end
  if self.nerve <= 0 then self:startle()
  elseif self.timer <= 0 and not near then self:getUp() end
end

-- up off its bough, angry: it goes for the frog at once
function Fly:startle()
  self:getUp()
  self:split()
  self.rested, self.vx, self.vy = 0, 0, -160
end

function Fly:draw()
  if self.state == "gone" then return end
  local alpha = 1 - self.appear / T.appearTime
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end
  local quad
  local jitter = T.buzz
  if self.state == "caught" then quad, jitter = quads[CAUGHT], 0
  elseif self.state == "landed" then
    -- still, then a bout of rubbing its legs; wings up when it is losing its nerve
    quad, jitter = quads[SETTLED + math.floor(self.t * 10) % 8], 0
    local rub = self.t % 4 - 3 -- the last second of every four
    if self.sat < 1 then quad = quads[FOLD + math.min(2, math.floor(self.sat * 3))]
    elseif self.raised >= 1 then quad = quads[WARY + 2 + math.floor(self.t * 11) % 2]
    elseif self.raised > 0 then quad = quads[WARY + math.floor(self.raised * 3)]
    elseif rub > 0 then
      local up = math.min(rub, 1 - rub) / INTO
      quad = up < 1 and quads[LEGS + math.floor(up * 3)] or quads[RUB + math.floor(self.t * 28) % 8]
    end
  elseif self.state == "dart" then quad, jitter = quads[DART + math.floor(self.t * 50) % 4], 0
  else -- fast wing beat
    local first = FLY
    if self.bow > 0 then first = AIM + (math.ceil(self.bow * EASE) - 1) * BEATS
    elseif self.droop > 0 then first = TIRED + (math.ceil(self.droop * EASE) - 1) * BEATS end
    quad = quads[first + math.floor(self.t * 45) % BEATS]
  end
  -- buzzing jitter, drawn only, so the hitbox stays steady
  if self.state == "aim" then jitter = T.buzz * 2 end
  local jx = (love.math.noise(self.t * 14, self.seed) - 0.5) * 2 * jitter
  local jy = (love.math.noise(self.seed, self.t * 17) - 0.5) * 2 * jitter
  local x, y = self.x + self.w / 2 + jx, self.y + self.h / 2 + jy
  if self.many > 0 then -- the false ones are grey
    local ox, oy = self:place(1)
    love.graphics.setColor(0.6, 0.62, 0.8, alpha * 0.75)
    for k = 2, 3 do
      local kx, ky = self:place(k)
      love.graphics.draw(image, quad, math.floor(x + kx - ox + 0.5), math.floor(y + ky - oy + 0.5), 0, self.dir, 1, BODY_X, BODY_Y)
    end
  end
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.draw(image, quad, math.floor(x + 0.5), math.floor(y + 0.5), 0, self.dir, 1, BODY_X, BODY_Y)
  love.graphics.setColor(1, 1, 1)
end

-- a faint amber glint from the eyes, drawn additively after lighting
function Fly:drawGlow(lighting, ox, oy)
  if self.state == "gone" or self.state == "caught" then return end
  local a = (self.state == "aim" and 0.6 or 0.28) * (1 - self.appear / T.appearTime)
  lighting:glowAt(self.x + self.w / 2 + self.dir * 10 + ox, self.y + self.h / 2 + oy, 12, 1, 0.7, 0.25, a)
  if self.steady then lighting:glowAt(self.x + self.w / 2 + ox, self.y + self.h / 2 + oy, 44, 1, 0.72, 0.28, 0.7 * (1 - self.appear / T.appearTime)) end
  if self.many > 0 then lighting:glowAt(self.x + self.w / 2 - self.dir * 8 + ox, self.y + self.h / 2 + 3 + oy, 30, 1, 0.85, 0.4, 0.8) end -- the light only the real one has
end

function Fly:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(0.6, 0.6, 1, 0.5)
  love.graphics.circle("line", self.x + self.w / 2, self.y + self.h / 2, T.aggroRange)
  love.graphics.setColor(1, 1, 1)
end

Fly.T = T -- for libs/debugpanel.lua
return Fly

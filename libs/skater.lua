local Object = require("libs.classic")
local Room = require("libs.room")
local Sound = require("libs.sound")

-- A reed skater: guards its stretch of water. It glides back and forth with a thorn held out in front; when the frog
-- comes over its water it stops, turns to face it, crouches with the thorn drawn back and aimed up at it (the
-- warning), then lunges along the surface, stabbing up, and rests a moment before gliding on. So lingering just above
-- its water is dangerous. Touching it hurts, and in a lunge so does the thorn. Hit from above it dips under for a moment while the frog bounces off; from the side it is pushed back. It
-- has health like the other mobs. Every other time, with open water before it, it picks the water up instead: it gathers
-- a fold (the warning), stitches it, and rides it at the frog, high enough to reach a log. A poke at the stitches lets it
-- down, skater and all, and the back of the wave throws up a frog that lands on it. Its health, as for the others: killed, it sinks, and a while later a new one glides out where it lived.
local Skater = Object:extend()

local T = {
  speed = 62,
  range = 80,        -- strays this far from where it was placed while gliding
  dip = 0.45,        -- pushed under, and harmless, this long
  shove = 150, shoveDecel = 320,
  screenEdge = 30,
  health = 2,
  notice = 190,      -- lunges at a frog this far to either side of its middle...
  noticeHigh = 130,  -- ...from the water up to this high above it
  aimLow = 0.12, aimHigh = 1.2, -- radians above the water it can stab at
  windup = 0.45,     -- crouched, thorn drawn back, before it lunges
  lungeDecel = 760,
  lungeFar = 120,    -- dashes at most this far, stopping with the frog about stand off past its middle
  standOff = 110,    -- (the grip is 52 px in front of its middle)
  backOff = 60,      -- in the windup it backs away this fast from a frog nearer than that
  lance = 78,        -- how far the thorn reaches past where it is held...
  thrust = 26,       -- ...and how much further, pushed out along its aim, in a lunge
  rest = 0.8,        -- after a lunge, still, before it can lunge again
  liftTime = 0.5,    -- the water draws up under it...
  rideTime = 2.2, rideSpeed = 165, waveHigh = 66, -- ...and it rides that high
  fallTime = 0.4, fellRest = 1.5, -- let down, and how long it rests then
  room = 150,        -- only with this much open water before it
  crest = { 38, 98 }, up = 760, -- the back of the wave, behind its middle, and how hard it throws
  sinkTime = 0.8,
  respawnTime = 6,
  appearTime = 0.5,  -- fades back in, harmless, for this long
}
local CELL_W, CELL_H, OX, OY = 260, 90, 120, 70
local GLIDE, REST, DIP, WINDUP, LUNGE, LANCE = 8, 9, 11, 12, 14, 15 -- GLIDE: how many; REST and WINDUP: two frames each
local HELD = { [WINDUP] = { 8, -7 }, [WINDUP + 1] = { 8, -7 }, [LUNGE] = { 52, -14 } } -- where the lance is held in those frames (tools/spriteGen)
Skater.HOLD = { lift = true, ["break"] = true }
local WAVE = { lift = "lift", ride = "ride", fall = "break" } -- the states with a wave under it, and their pictures
local image, quads, clip

-- x: its middle; y: the water's surface
function Skater:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/cradlewood/skater.png")
    quads = {}
    for i = 1, LANCE do quads[i] = love.graphics.newQuad((i - 1) * CELL_W, 0, CELL_W, CELL_H, image:getDimensions()) end
    clip = love.graphics.newQuad(0, 0, CELL_W, CELL_H, image:getDimensions()) -- the part of it still above the water
  end
  self.homeX, self.water = x, y
  self:respawn()
  self.appear = 0
end

function Skater:respawn()
  self.w, self.h, self.waves = 76, 26, false
  self.x, self.y = self.homeX - self.w / 2, self.water - 30
  self.dir = (math.floor(self.homeX / 32) % 2 == 0) and 1 or -1
  self.time, self.dipT, self.shove, self.vx = self.homeX * 0.013, 0, 0, 0
  self.state, self.timer, self.aim = "glide", 0, 0
  self.hp = T.health
  self.appear = T.appearTime
end

function Skater:alive() return self.state ~= "sink" and self.state ~= "gone" end
function Skater:isSolidToPlayer() return self:alive() and self.dipT <= 0 and self.appear <= 0 end

-- where the lance is held right now, and where its point is
function Skater:lance()
  local held = HELD[self.state == "lunge" and LUNGE or WINDUP]
  local hx, hy = self.x + self.w / 2 + self.dir * held[1], self.water + 1 + held[2]
  local reach = T.lance + (self.state == "lunge" and T.thrust or 0)
  return hx, hy, hx + self.dir * math.cos(self.aim) * reach, hy - math.sin(self.aim) * reach
end

-- does it hurt a frog (x, y, w, h) touching it: its body, and in a lunge the thorn along its length too
function Skater:hurts(p)
  if self.state == "ride" then return p.x < self.x + self.w and p.x + p.w > self.x and p.y < self.y + 26 and p.y + p.h > self.y end -- the water itself doesn't hurt
  if WAVE[self.state] then return false end
  if p.x < self.x + self.w and p.x + p.w > self.x and p.y < self.y + self.h and p.y + p.h > self.y then return true end
  if self.state ~= "lunge" then return false end
  local hx, hy, tx, ty = self:lance()
  for k = 0, 12 do
    local x, y = hx + (tx - hx) * k / 12, hy + (ty - hy) * k / 12
    if x > p.x and x < p.x + p.w and y > p.y and y < p.y + p.h then return true end
  end
  return false
end

function Skater:hit(player)
  if not self:isSolidToPlayer() then return false end
  if self.state == "ride" and player.attackDir ~= "down" and player.attackDir ~= "downForward" and player.y + player.h / 2 > self.y + 32 then
    self:letDown() -- the stitches
    return "bounced"
  end
  self:settle()
  self.hp = self.hp - player:attackDamage()
  if self.hp <= 0 then
    self.state, self.timer, self.vx, self.shove = "sink", T.sinkTime, 0, 0
    return true
  end
  -- a hit breaks off whatever it was doing; it rests before it can lunge again
  self.state, self.timer, self.vx = "rest", T.rest, 0
  if player.attackDir == "down" or player.attackDir == "downForward" then self.dipT = T.dip
  else self.shove = (self.x + self.w / 2 >= player.x + player.w / 2 and 1 or -1) * T.shove end
  return true
end

-- how high the wave under it stands
function Skater:raise(k) self.h = 26 + T.waveHigh * k self.y = self.water - 30 - T.waveHigh * k end
function Skater:settle() if WAVE[self.state] then self.h, self.y = 26, self.water - 30 end end
function Skater:letDown() self:settle() self.state, self.timer = "fall", T.fallTime Sound.play("tap", 0.4) end

-- open water before it?
function Skater:open(solids, dir)
  for d = 20, T.room, 20 do
    local x = self.x + dir * d
    if x < T.screenEdge or x + self.w > Room.paneW - T.screenEdge then return false end
    for _, s in ipairs(solids) do
      if not s.oneway and x < s.x + s.w and x + self.w > s.x and self.water - 90 < s.y + s.h and self.water > s.y then return false end
    end
  end
  return true
end

-- the back of the wave throws up a frog that comes down on it
function Skater:carry(player)
  if not player or player.vy <= 0 then return end
  local d, feet = -self.dir * (player.x + player.w / 2 - self.x - self.w / 2), player.y + player.h
  if d > T.crest[1] and d < T.crest[2] and feet > self.water - T.waveHigh - 6 and feet < self.water - T.waveHigh + 24 then player:spring(T.up) end
end

-- moves it by v * dt unless something is in the way; true if it moved
function Skater:move(solids, v, dt)
  local nx = self.x + v * dt
  if nx < T.screenEdge or nx + self.w > Room.paneW - T.screenEdge then return false end
  for _, s in ipairs(solids) do
    if not s.oneway and nx < s.x + s.w and nx + self.w > s.x and self.y < s.y + s.h and self.y + self.h > s.y then return false end
  end
  self.x = nx
  return true
end

-- the frog over its water, near enough to lunge at: which way it is, or nil
function Skater:sees(player)
  if not player or player.y + player.h <= 0 then return nil end
  local dx = player.x + player.w / 2 - (self.x + self.w / 2)
  local feet = player.y + player.h
  if math.abs(dx) < T.notice and feet > self.water - T.noticeHigh and feet < self.water + 10 then return dx >= 0 and 1 or -1 end
end

function Skater:update(solids, dt, player)
  self.time = self.time + dt
  self.dipT = math.max(0, self.dipT - dt)
  self.appear = math.max(0, self.appear - dt)
  self.timer = self.timer - dt
  if self.state == "sink" then
    if self.timer <= 0 then self.state, self.timer = "gone", T.respawnTime end
    return
  elseif self.state == "gone" then
    if self.timer <= 0 then self:respawn() end
    return
  end

  if self.shove ~= 0 then -- pushed back by a hit from the side
    if not self:move(solids, self.shove, dt) then self.shove = 0 end
    self.shove = self.shove > 0 and math.max(0, self.shove - T.shoveDecel * dt) or math.min(0, self.shove + T.shoveDecel * dt)
  end

  if (self.state == "windup" or self.state == "lunge") and player and player.y + player.h > 0 then -- the thorn follows the frog
    local hx, hy = self:lance()
    local up = math.atan2(hy - (player.y + player.h / 2), math.max(1, self.dir * (player.x + player.w / 2 - hx)))
    self.aim = math.max(T.aimLow, math.min(T.aimHigh, up))
  end
  if self.state == "windup" then
    if player and self.dir * (player.x + player.w / 2 - (self.x + self.w / 2)) < T.standOff then
      self:move(solids, -self.dir * T.backOff, dt) -- room to stab
    end
    if self.timer <= 0 then -- dash at the frog, to stop with it just past the thorn's grip
      local gap = player and self.dir * (player.x + player.w / 2 - (self.x + self.w / 2)) - T.standOff or T.lungeFar
      local far = math.max(10, math.min(T.lungeFar, gap))
      self.state, self.vx = "lunge", self.dir * math.sqrt(2 * T.lungeDecel * far)
    end
  elseif self.state == "lunge" then
    local slower = math.max(0, math.abs(self.vx) - T.lungeDecel * dt)
    self.vx = self.dir * slower
    if slower <= 0 or not self:move(solids, self.vx, dt) then self.state, self.timer, self.vx = "rest", T.rest, 0 end
  elseif self.state == "lift" then
    self:raise(1 - math.max(0, self.timer) / T.liftTime)
    if self.timer <= 0 then self.state, self.timer = "ride", T.rideTime end
  elseif self.state == "ride" then
    self:carry(player)
    if self.timer <= 0 or not self:move(solids, self.dir * T.rideSpeed, dt) then self:letDown() end
  elseif self.state == "fall" then
    if self.timer <= 0 then self.state, self.timer = "rest", T.fellRest end
  elseif self.state == "rest" then
    if self.timer <= 0 then self.state = "glide" end
  elseif self.dipT <= 0 and self.shove == 0 then -- gliding
    local seen = self.appear <= 0 and self:sees(player)
    if seen then
      self.waves = not self.waves -- by turns: first the lunge
      if not self.waves and self:open(solids, seen) then
        self.state, self.timer, self.dir = "lift", T.liftTime, seen
        Sound.play("scratch", 0.5)
        return
      end
      self.state, self.timer, self.dir, self.aim = "windup", T.windup, seen, T.aimLow
      return
    end
    local v = self.dir * T.speed * (0.75 + 0.5 * math.max(0, math.sin(self.time * 5))) -- a pull, then a glide
    if not self:move(solids, v, dt) then self.dir = -self.dir
    else
      local mid = self.x + self.w / 2
      if mid > self.homeX + T.range then self.dir = -1 elseif mid < self.homeX - T.range then self.dir = 1 end
    end
  end
end

function Skater:draw()
  if self.state == "gone" then return end
  if WAVE[self.state] then
    local all = self.state == "lift" and T.liftTime or self.state == "ride" and T.rideTime or T.fallTime
    love.graphics.setColor(1, 1, 1)
    require("libs.mob").drawFrame(self, WAVE[self.state], all - self.timer, self.x + self.w / 2, self.water + 1, 0, nil, nil, "skater-wave")
    return
  end
  local frame = math.floor(self.time * 10) % GLIDE + 1
  local x, sink = math.floor(self.x + self.w / 2 + 0.5), 0
  if self.dipT > 0 then frame = DIP
  elseif self.state == "windup" then frame, x = WINDUP + math.floor(self.time * 15) % 2, x + (math.floor(self.time * 30) % 2) * 2 - 1 -- trembling, ready
  elseif self.state == "lunge" then frame = LUNGE
  elseif self.state == "rest" then frame = REST + math.floor(self.time * 2.5) % 2
  elseif self.state == "sink" then frame, sink = DIP, math.floor((1 - self.timer / T.sinkTime) * 40) end
  local quad = quads[frame]
  if sink > 0 then -- going under: only what is still above the water shows
    clip:setViewport((frame - 1) * CELL_W, 0, CELL_W, math.max(1, OY - sink + 1))
    quad = clip
  end
  love.graphics.setColor(1, 1, 1, 1 - self.appear / T.appearTime)
  love.graphics.draw(image, quad, x, self.water + 1 + sink, 0, self.dir, 1, OX, OY)
  if HELD[frame] then -- the lance, aimed, and in a lunge pushed out along its aim
    local held, push = HELD[frame], frame == LUNGE and T.thrust or 0
    local lx = x + self.dir * (held[1] + math.cos(self.aim) * push)
    local ly = self.water + 1 + held[2] - math.sin(self.aim) * push
    love.graphics.draw(image, quads[LANCE], math.floor(lx + 0.5), math.floor(ly + 0.5), -self.dir * self.aim, self.dir, 1, OX, OY)
  end
  love.graphics.setColor(1, 1, 1)
end

function Skater:drawGlow(lighting, ox, oy)
  if not self:alive() then return end
  local k = (1 - self.appear / T.appearTime) * (self.state == "windup" and 1.8 or 1) -- its eye flares as it gets ready
  lighting:glowAt(self.x + self.w / 2 + self.dir * 31 + ox, self.y + 8 + oy, 13, 1, 0.6, 0.2, 0.35 * k)
end

function Skater:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  if self.state == "lunge" then love.graphics.line(self:lance()) end
  love.graphics.setColor(1, 1, 1)
end

return Skater

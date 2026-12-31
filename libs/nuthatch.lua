local Mob = require("libs.mob")
local Object = require("libs.classic")
local Sound = require("libs.sound")

-- The nuthatch, an elite: rare, and it hangs on walls. It walks up and down the wood head first until it is a little above the frog, taps twice
-- (the warning; with the second tap its aim is fixed) and lunges in a straight line. Its beak sticks in whatever wood it hits: hit it
-- then, as the weevil has taught (libs/weevil.lua). It pulls loose and flies to a wall again, harmless until it sits.
-- A hit while it hangs on the wall hurts it too, but it hops up out of reach. From half its health on it first raps a seed loose that it has hidden
-- in the ceiling over the frog: the spot swells, the seed falls, and the lunge comes right after.
-- Beaten, it stays away until its pane comes to life again. It needs wood to hang on, best on both sides of a room.
local Nuthatch = Mob:extend()
Nuthatch.elite, Nuthatch.flies = true, true
Nuthatch.first, Nuthatch.health = "settle", 6
Nuthatch.respawnTime = false
Nuthatch.sheet = "nuthatch"
Nuthatch.w, Nuthatch.h = 32, 32
local BEAK = 40 -- from its middle to a little before the tip

local T = {
  climb = 120,         -- along the wall
  above = 44,          -- it wants to hang this far above the frog's middle
  see = 760,           -- how far away it goes for the frog
  restTime = 0.9,      -- on a wall at least this long before it taps...
  hurryTime = 0.5,     -- ...and from half its health on
  tapTime = 0.5,       -- the two taps, and then it lunges
  lungeSpeed = 560,
  stuckTime = 1.2,     -- its beak in the wood
  flySpeed = 330,      -- to a wall again
  hopHigh = 110, hopTime = 0.35, -- hit on the wall, it hops up this far
  rapTime = 0.45,      -- rapping a seed loose, before the taps
  swellTime = 0.6,     -- the spot in the ceiling swells, then the seed falls
  gravity = 1500, maxFall = 600,
  half = 3,            -- from this much health on
}
local TAPS = { 0.12, 0.38 } -- when in the tapping; with the second its aim is fixed

local function middleOf(p) return p.x + p.w / 2, p.y + p.h / 2 end

local function wood(solids, x, y, w, h)
  for _, s in ipairs(solids) do
    if not s.oneway and x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y then return s end
  end
end

---------------------------------------------------------------- the seed, a thing of its own in the pane

-- state: nil (none), swell, fall, split
local Seed = Object:extend()
function Seed:new() self.w, self.h, self.x, self.y, self.t = 18, 18, 0, 0, 0 end
function Seed:isSolidToPlayer() return self.state == "fall" end
function Seed:isHarmless() return self.state ~= "fall" end
function Seed:hit() self.state, self.t = "split", 0 return "bounced" end
function Seed:begin(x, y) self.state, self.t, self.x, self.y, self.vy = "swell", 0, x - self.w / 2, y - 6, 0 end
function Seed:update(solids, dt)
  if not self.state then return end
  self.t = self.t + dt
  if self.state == "swell" then if self.t >= T.swellTime then self.state, self.t = "fall", 0 end
  elseif self.state == "split" then if self.t >= 0.35 then self.state = nil end
  else
    self.vy = math.min(self.vy + T.gravity * dt, T.maxFall)
    self.y = self.y + self.vy * dt
    local s = self.t > 0.05 and wood(solids, self.x + 4, self.y + self.h - 4, self.w - 8, 4)
    if s and s.y > self.y - 8 or self.y > 700 then Sound.play("nutLand") self.state, self.t = "split", 0 end
  end
end
function Seed:draw()
  if not self.state then return end
  local x, y = self.x + self.w / 2, self.y + self.h / 2
  local function show(tag, i, dx, a) Mob.drawPicture(self, tag, i, x + (dx or 0), y, 1, a, "seed") end
  if self.state == "swell" then show("swell", math.min(3, math.floor(self.t / T.swellTime * 5)), self.t > T.swellTime * 0.5 and math.sin(self.t * 70) * 1.5 or 0)
  elseif self.state == "fall" then show("fall", math.floor(self.t * 14))
  else
    local i, a = math.min(2, math.floor(self.t / 0.09)), 1 - self.t / 0.35
    show("left", i, -5 - 40 * self.t, a) show("right", i, 5 + 40 * self.t, a)
  end
end
Seed.drawFrame, Seed.SHEETS, Seed.HOLD = Mob.drawFrame, {}, {}
function Seed:addLights() end
function Seed:drawGlow() end
function Seed:drawDebug() if self.state == "fall" then love.graphics.rectangle("line", self.x, self.y, self.w, self.h) end end

---------------------------------------------------------------- finding its way

function Nuthatch:respawn()
  Mob.respawn(self)
  self.side, self.rest, self.gone, self.pitch = -1, T.restTime, 0, 0 -- gone: how far it has climbed; pitch: how steeply it lunges, a picture for every 15 degrees
end

function Nuthatch:center() return self.x + self.w / 2, self.y + self.h / 2 end

-- could it hang with its top at y, on wood to that side of x?
function Nuthatch:holds(solids, side, x, y)
  if y < 4 or y + self.h > 636 or wood(solids, x, y, self.w, self.h) then return false end
  local edge = side > 0 and x + self.w or x - 3
  return wood(solids, edge, y + 2, 3, 2) ~= nil and wood(solids, edge, y + self.h - 4, 3, 2) ~= nil
end

-- the first wood to that side at the height of its box: where it would hang there
function Nuthatch:reach(solids, side, y)
  local x = self.x
  while x > 0 and x + self.w < 960 do
    if self:holds(solids, side, x, y) then return x end
    local s = wood(solids, x + side * 4, y, self.w, self.h)
    if s then
      x = side > 0 and s.x - self.w or s.x + s.w
      return self:holds(solids, side, x, y) and x or nil
    end
    x = x + side * 4
  end
end

-- the nearest place to hang, looked for at its own height and then above and below; on: the side to try first
function Nuthatch:perch(solids, on)
  for d = 0, 320, 16 do
    for _, y in ipairs(d == 0 and { self.y } or { self.y - d, self.y + d }) do
      if not wood(solids, self.x, math.min(y, self.y), self.w, self.h + math.abs(y - self.y)) then
        for _, side in ipairs({ on, -on }) do
          local x = self:reach(solids, side, y)
          if x then return { x = x, y = y, side = side } end
        end
      end
    end
  end
end

-- the frog, if it can see it from here: its middle
function Nuthatch:sees(solids, player)
  if not player then return nil end
  local cx, cy = self:center()
  local px, py = middleOf(player)
  if px < 0 or px > 960 or py < 0 or py > 640 then return nil end
  local dx, dy = px - cx, py - cy
  local d = math.sqrt(dx * dx + dy * dy)
  if d > T.see then return nil end
  for i = 1, math.floor(d / 10) do if wood(solids, cx + dx * i * 10 / d, cy + dy * i * 10 / d, 1, 1) then return nil end end
  return px, py
end

-- up or down the wall toward y, if the wood goes on
function Nuthatch:creep(solids, y, dt, speed)
  local d = y - self.y
  if math.abs(d) < 3 then return false end
  local step = math.max(-math.abs(d), math.min(math.abs(d), (d > 0 and 1 or -1) * speed * dt))
  if not self:holds(solids, self.side, self.x, self.y + step) then return false end
  self.y, self.gone = self.y + step, self.gone + step
  return true
end

-- the picture that fits the way it flies. least: at least so steep, down or up
function Nuthatch:aim(least)
  local a = math.deg(math.atan2(self.vy, math.abs(self.vx)))
  if least and math.abs(a) < least then a = a < 0 and -least or least end
  self.pitch = math.max(-60, math.min(90, math.floor(a / 15 + 0.5) * 15))
end

-- its beak goes into the wood. Almost level over the ground, it dips for that
function Nuthatch:stick(solids)
  local cx, cy = self:center()
  local side = wood(solids, cx + self.dir * (BEAK + 4), cy, 1, 1)
  if not side then self:aim(30) end
  -- the picture is up to 7 degrees off: it goes on until its beak is 4 pixels in, or its breast is on the wood
  local p = math.rad(self.pitch)
  local tx, ty = self.dir * (42 * math.cos(p) + 3.7 * math.sin(p)), 42 * math.sin(p) - 3.7 * math.cos(p)
  for _ = 1, 12 do
    local x, y = self.x + self.vx / T.lungeSpeed, self.y + self.vy / T.lungeSpeed
    cx, cy = self:center()
    if wood(solids, cx + tx, cy + ty, 1, 1) or wood(solids, x, y, self.w, self.h) then break end
    self.x, self.y = x, y
  end
  self:go("stuck")
end

---------------------------------------------------------------- what it does

function Nuthatch:onWall() return self.mode == "climb" or self.mode == "rap" or self.mode == "tap" end
function Nuthatch:isHarmless() return self.mode == "fly" or self.mode == "hop" or self.mode == "settle" end
-- on its way it can't be caught, so that one opening is one opening
function Nuthatch:isSolidToPlayer() return Mob.isSolidToPlayer(self) and not self:isHarmless() end

function Nuthatch:wounded()
  if self:onWall() then self:go("hop") self.rest, self.rapped = T.restTime, nil end
end

function Nuthatch:beaten(away)
  Mob.beaten(self, away)
  if self.seed and self.seed.state then self.seed.state, self.seed.t = "split", 0 end
end

-- off to a wall. If there is none it flies back to where it lives
function Nuthatch:leave(solids, on)
  self.to = self:perch(solids, on) or { x = self.spawnX, y = self.spawnY, side = self.side }
  self:go("fly")
end

Nuthatch.DO = {
  -- when its pane wakes it is on the nearest wood at once
  settle = function(self, solids)
    local a, b = self:reach(solids, -1, self.y), self:reach(solids, 1, self.y)
    if a and (not b or self.x - a <= b - self.x) then self.x, self.side = a, -1 elseif b then self.x, self.side = b, 1
    else
      local p = self:perch(solids, 1)
      if not p then return end
      self.x, self.y, self.side = p.x, p.y, p.side
    end
    self.dir = -self.side
    self:go("climb")
  end,
  climb = function(self, solids, dt, player)
    self.rest = math.max(0, self.rest - dt)
    local px, py = self:sees(solids, player)
    if not px then self:creep(solids, self.spawnY + math.sin(self.clock * 0.8) * 60, dt, T.climb * 0.4) return end
    local moving = self:creep(solids, py - T.above - self.h / 2, dt, T.climb)
    if self.rest > 0 or moving and self.since < 2.5 then return end -- it doesn't follow a hopping frog up and down for ever
    self:go(self.hp <= T.half and "rap" or "tap")
    self.tapped = 0
  end,
  rap = function(self, solids, _, player, others)
    if not self.rapped then
      self.rapped = true
      Sound.play("shellTick")
      if player and others then
        if not self.seed then self.seed = Seed() others[#others + 1] = self.seed end
        local px, y = middleOf(player)
        while y > 0 and not wood(solids, px, y, 1, 1) do y = y - 4 end
        if not self.seed.state then self.seed:begin(px, math.max(0, y) + self.seed.h / 2 + 4) end
      end
    end
    if self.since >= T.rapTime then self.rapped = nil self:go("tap") self.tapped = 0 end
  end,
  tap = function(self, solids, _, player)
    local at = TAPS[self.tapped + 1]
    if at and self.since >= at * T.tapTime / 0.5 then
      self.tapped = self.tapped + 1
      Sound.play("shellTick", self.tapped == 1 and 0.8 or 1)
      if self.tapped == 2 then
        local px, py = self:sees(solids, player)
        if not px then self:go("climb") self.rest = 0.3 return end -- it is behind something
        self.aimX, self.aimY = px, py
      end
    end
    if self.since < T.tapTime or not self.aimX then return end
    local cx, cy = self:center()
    local dx, dy = self.aimX - cx, self.aimY - cy
    local d = math.max(1, math.sqrt(dx * dx + dy * dy))
    if dx * self.side > 0 then dx = 0 d = math.max(1, math.abs(dy)) end -- never into its own wall
    self.vx, self.vy, self.aimX = dx / d * T.lungeSpeed, dy / d * T.lungeSpeed, nil
    if self.vx ~= 0 then self.dir = self.vx > 0 and 1 or -1 end
    self:aim()
    self:go("lunge")
  end,
  lunge = function(self, solids, dt)
    local n = math.max(1, math.ceil(T.lungeSpeed * dt / 4))
    for _ = 1, n do
      local nx, ny = self.x + self.vx * dt / n, self.y + self.vy * dt / n
      local bx, by = nx + self.w / 2 + self.vx / T.lungeSpeed * BEAK, ny + self.h / 2 + self.vy / T.lungeSpeed * BEAK
      if wood(solids, nx, ny, self.w, self.h) or self.since > 0.05 and wood(solids, bx, by, 1, 1) then self:stick(solids) return end
      self.x, self.y = nx, ny
    end
    if self.x < 8 or self.x + self.w > 952 or self.y < 4 or self.y + self.h > 640 then self:leave(solids, self.dir) end -- no wood that way: it turns round
  end,
  stuck = function(self, solids) if self.since >= T.stuckTime then self:leave(solids, self.dir) end end,
  fly = function(self, _, dt)
    local dx, dy = self.to.x - self.x, self.to.y - self.y
    local d, step = math.sqrt(dx * dx + dy * dy), T.flySpeed * dt
    if d <= step then
      self.x, self.y, self.side = self.to.x, self.to.y, self.to.side
      self.dir, self.rest = -self.side, self.hp <= T.half and T.hurryTime or T.restTime
      self:go("climb")
      return
    end
    self.x, self.y = self.x + dx / d * step, self.y + dy / d * step
    if math.abs(dx) > 4 then self.dir = dx > 0 and 1 or -1 end
  end,
  hop = function(self, solids, dt)
    self:creep(solids, self.y - T.hopHigh, dt, T.hopHigh / T.hopTime)
    if self.since >= T.hopTime then self:go("climb") end
  end,
}

---------------------------------------------------------------- how it looks (tools/platelet draws it: a bird of bark and moss)

-- the pictures of the two taps, and from when on each is shown
local TAPPING = { { 0, 0 }, { 0.05, 1 }, { 0.09, 2 }, { TAPS[1], 3 }, { 0.18, 4 }, { 0.24, 0 }, { 0.30, 1 }, { 0.35, 2 }, { TAPS[2], 3 }, { 0.44, 4 } }
local STEP = 4 -- of the way along the wall, for each picture of its climbing

function Nuthatch:pose()
  local m, t = self.mode, self.since
  if self.state == "tumble" then return "tumble", math.floor(self.rot * self.dir / (2 * math.pi) * 12 + 0.5)
  elseif m == "tap" then
    local at = 0
    for _, p in ipairs(TAPPING) do if t * 0.5 / T.tapTime >= p[1] then at = p[2] end end
    return "tap", at
  elseif m == "rap" then return "rap", math.floor(t * 20)
  elseif m == "lunge" then return "lunge" .. self.pitch, math.floor(t * 24)
  elseif m == "stuck" then return "stuck" .. self.pitch, math.floor(t * 16)
  elseif m == "fly" then return "fly", math.floor(t * 16)
  elseif m == "hop" then return "hop", math.floor(t * 20) end
  return "climb", math.floor(self.gone / STEP)
end

function Nuthatch:draw()
  if self.state == "tumble" and self.y > 800 then return end
  if self.state ~= "tumble" and self.mode == "settle" then return end
  local tag, i = self:pose()
  local x, y = self:center()
  self:drawPicture(tag, i, x, y, self.state ~= "tumble" and self:onWall() and -self.side or self.dir)
end

Nuthatch.T, Nuthatch.Seed = T, Seed -- for libs/debugpanel.lua and the tests
return Nuthatch

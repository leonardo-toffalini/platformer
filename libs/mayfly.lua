local Mob = require("libs.mob")

-- Mayflies don't fight: a swarm rises, hangs in the air for a few seconds as a stair, and drifts down again. Each throws
-- up whoever lands on it, or pokes down at it, once; then it folds up. Each carries its one day in its wings: rose at dawn,
-- pale blue at noon, orange at dusk. Landed on, it spends what is left of it at once, and for that long everything but
-- the frog is slow (pace, below). A faint light shows where the next will rise.
local Mayfly = Mob:extend()
Mayfly.sheet, Mayfly.w, Mayfly.h, Mayfly.first, Mayfly.flies = "mayfly", 56, 18, "rise", true
Mayfly.HOLD = { ["spend the day"] = true }
Mayfly.SHEETS = { rise = "mayfly-day", hang = "mayfly-day", bounced = "mayfly-day", drift = "mayfly-day" }
Mayfly.slow = 0 -- seconds left of a day being spent: one for the whole world

local AGES = { "dawn", "noon", "dusk" }
local LEFT = { dawn = 2.4, noon = 1.3, dusk = 0.4 } -- how long everything is slow
local LIGHT = { dawn = { 1, 0.62, 0.66 }, noon = { 0.7, 0.9, 1 }, dusk = { 1, 0.55, 0.25 } }
local PACE = 0.35

-- how much time passes for everything but the frog
function Mayfly.pace(dt)
  if Mayfly.slow <= 0 then return dt end
  Mayfly.slow = Mayfly.slow - dt
  return dt * PACE
end

local T = {
  riseTime = 0.9, from = 100, -- comes up from this far below
  hangTime = 5.5,
  foldTime = 0.78, driftTime = 1.2, driftSpeed = 90,
  signTime = 1.8,             -- how long only its light shows
  up = 680,                   -- how fast it throws the frog up: a little less than a jump
}
-- the whole swarm keeps one beat, whatever happened to each of them
local BEAT = T.riseTime + T.hangTime + T.driftTime + T.signTime

function Mayfly:isSolidToPlayer() return self.mode == "rise" or self.mode == "hang" end
function Mayfly:isHarmless() return true end
function Mayfly:hit() self:spend() return "bounced" end
function Mayfly:respawn() self.swarm = 0 Mob.respawn(self) end

-- no two next to each other are as old, and the next swarm is another day
function Mayfly:age() return AGES[(math.floor(self.spawnX / 32) + self.swarm) % 3 + 1] end
function Mayfly:spend()
  Mayfly.slow = math.max(Mayfly.slow, LEFT[self:age()])
  self:go("bounced")
end

Mayfly.DO = {
  rise = function(self, _, _, player)
    self.y = self.spawnY + T.from * (1 - math.min(1, self.since / T.riseTime)) ^ 2
    if self.since >= T.riseTime then self:go("hang") end
    self:carry(player)
  end,
  hang = function(self, _, _, player)
    self.y = self.spawnY + math.sin(self.clock * 2.5 + self.spawnX) * 3
    if self.since >= T.hangTime then self:go("drift") end
    self:carry(player)
  end,
  bounced = function(self) if self.since >= T.foldTime then self:go("drift") end end,
  drift = function(self, _, dt)
    self.y = self.y + T.driftSpeed * dt
    if self.since >= T.driftTime then self:go("sign") end
  end,
  sign = function(self)
    self.y = self.spawnY + T.from
    if self.clock >= BEAT then self.clock, self.swarm = 0, self.swarm + 1 self:go("rise") end
  end,
}

-- throws up a frog that comes down on it
function Mayfly:carry(player)
  if not player or player.vy <= 0 or player.grounded or not self:isSolidToPlayer() then return end
  local feet = player.y + player.h
  if player.x < self.x + self.w and player.x + player.w > self.x and feet > self.y and feet < self.y + self.h + 8 then
    player:spring(T.up)
    self:spend()
  end
end

function Mayfly:draw()
  if self.mode == "sign" then return end
  self.alpha = self.mode == "rise" and math.min(1, self.since / T.riseTime) or self.mode == "drift" and 1 - math.min(1, self.since / T.driftTime) or 1
  love.graphics.setColor(1, 1, 1, self.alpha)
  local up = self.mode == "rise" or self.mode == "hang"
  self:drawFrame(up and self:age() or self.mode == "bounced" and "spend the day" or "night", self.since, self:middle(), self.y + self.h / 2)
  love.graphics.setColor(1, 1, 1)
end

function Mayfly:addLights(lights)
  if self:isSolidToPlayer() then lights[1] = { x = self:middle(), y = self.y, radius = 60, color = LIGHT[self:age()] } end
end

function Mayfly:drawGlow(lighting, ox, oy)
  local a = self.mode == "sign" and 0.35 * math.min(1, self.since / T.signTime) or self:isSolidToPlayer() and 0.22 or 0
  if a > 0 then
    local c = LIGHT[self:age()]
    lighting:glowAt(self:middle() + ox, self.spawnY + self.h / 2 + oy, self.mode == "sign" and 14 or 34, c[1], c[2], c[3], a)
  end
end

return Mayfly

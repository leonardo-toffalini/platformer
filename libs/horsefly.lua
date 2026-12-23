local Mob = require("libs.mob")
local Room = require("libs.room")
local Sound = require("libs.sound")

-- The horsefly sees only what moves. A frog that runs or jumps near it is dived at in a straight line, to where it was
-- heading, after the hum rises to a whine (the warning). For one that stands still it circles lower and lower, looking,
-- until the tongue reaches it. A dive that meets the ground leaves its thorn stuck there for a while, harmless.
-- It doesn't drink blood but movement. What it stings stops dead: a swinging log, a leaf or rollers hang still, to stand
-- on; from a frog it takes the dash. Full of it, it flies low and dives faster, until it is poked or has digested it.
-- Then everything it took starts again at once.
local Horsefly = Mob:extend()
Horsefly.sheet, Horsefly.w, Horsefly.h, Horsefly.first, Horsefly.flies = "horsefly", 44, 32, "circle", true
Horsefly.SHOW = { tumble = "circle" }
Horsefly.HOLD = { ["let go"] = true }
local FULL = { circle = "full", look = "full", whine = "full", dive = "full", stuck = "drink" } -- and its picture then

local T = {
  notice = 330,
  moves = 30,          -- a frog slower than this can't be seen...
  alarm = 0.35,        -- ...and one that has moved for this long is dived at
  speed = 170,
  high = 125, wide = 95, -- how far over the frog and to its sides it circles...
  low = 42, near = 52,   -- ...and once it hasn't moved for lowerTime
  lowerTime = 2.2,
  whineTime = 0.5,
  lead = 0.3,          -- dives at where the frog will be this much later
  dive = 480, past = 80, -- how fast, and how far past that
  thorn = 20,          -- its thorn reaches this far under its box
  tiredTime = 0.7,     -- after a dive through the air
  stuckTime = 1.6,
  wary = 1.1,
  fullTime = 9, fullHigh = 80, fullDive = 1.2, -- how long it keeps what it took, how high it circles then, how much faster it dives
  backTime = 0.36,
  edge = 18,
}

function Horsefly:respawn()
  Mob.respawn(self)
  self.alarm, self.still = 0, 0
  self:letGo()
end

-- it has the going of something: a mover of the pane (libs/obstacle.lua), or the frog's dash
function Horsefly:take(what)
  self:letGo()
  self.took, self.full, self.back = what, T.fullTime, nil
  if what.solid then what.stopped = true end
end

function Horsefly:letGo()
  if self.took and self.took.solid then self.took.stopped = nil end
  if self.took then self.back = 0 end
  self.took, self.full = nil, 0
end

function Horsefly:beaten(away) self:letGo() Mob.beaten(self, away) end

function Horsefly:update(solids, dt, ...)
  if self.back then self.back = self.back + dt if self.back > T.backTime then self.back = nil end end
  if self.took then
    self.full = self.full - dt
    if not self.took.solid then self.took.canDash = false end
    if self.full <= 0 then self:letGo() end
  end
  Mob.update(self, solids, dt, ...)
end

function Horsefly:draw()
  if self.state ~= "crawl" or not self.took and not self.back then Mob.draw(self) return end
  love.graphics.setColor(1, 1, 1)
  self:drawFrame(self.took and FULL[self.mode] or "let go", self.took and self.clock or self.back, self:middle(), self.y + self.h / 2, 0, nil, nil, "horsefly-thief")
end

function Horsefly:isHarmless() return self.mode == "stuck" end
function Horsefly:calm() self:go("circle") self.wary, self.alarm = T.wary, 0 end
function Horsefly:wounded(_, away) self:letGo() self:calm() self.vx, self.vy = away * 260, -160 end
function Horsefly:stung(player) self:take(player) self:calm() self.vx, self.vy = self:gap(player) <= 0 and 200 or -200, -200 end

-- moves it by its speed; whether something was in the way, whether that was the ground, and what it was
function Horsefly:drift(solids, dt)
  local nx, ny = self.x + self.vx * dt, self.y + self.vy * dt
  local reach = self.mode == "dive" and self.h + T.thorn or self.h
  local met, ground = false, false
  local side = self.solidAt(solids, nx, self.y, self.w, self.h)
  if side or nx < T.edge and self.vx < 0 or nx + self.w > Room.paneW - T.edge and self.vx > 0 then met, self.vx = true, 0
  else self.x = nx end
  local s = self.solidAt(solids, self.x, ny, self.w, reach)
  if s and s.oneway and self.vy <= 0 then s = nil end
  if s or ny < T.edge and self.vy < 0 or ny + reach > Room.paneH - T.edge and self.vy > 0 then met, ground, self.vy = true, s and self.vy > 0, 0
  else self.y = ny end
  return met, ground, s or side
end

Horsefly.DO = {
  circle = function(self, solids, dt, player)
    local x, y = self:middle(), self.y + self.h / 2
    local tx, ty = self.spawnX + self.w / 2 + math.sin(self.clock * 1.3) * 50, self.spawnY + self.h / 2 + math.sin(self.clock * 2.1) * 12
    local px, py = player and player.x + player.w / 2, player and player.y + player.h / 2
    if player and player.y + player.h > 0 and (px - x) ^ 2 + (py - y) ^ 2 < T.notice ^ 2 then
      local moves = math.abs(player.vx) > T.moves or math.abs(player.vy) > T.moves
      self.alarm = moves and self.alarm + dt or math.max(0, self.alarm - dt)
      self.still = moves and 0 or self.still + dt
      if self.alarm > T.alarm and self.wary <= 0 and self.appear <= 0 then self.vx, self.vy = 0, 0 self:go("whine") Sound.play("scratch", 2.4) return end
      local k = math.min(1, self.still / T.lowerTime)
      tx = px + math.sin(self.clock * 1.6) * (T.wide + (T.near - T.wide) * k)
      local high = self.took and T.fullHigh or T.high
      ty = py - (high + (T.low - high) * k) + math.sin(self.clock * 3.1) * 8
    else self.alarm, self.still = 0, 0 end
    local dx, dy = tx - x, ty - y
    local d = math.max(1, math.sqrt(dx * dx + dy * dy))
    local v, ease = math.min(T.speed, d * 3), math.min(1, 4 * dt)
    self.vx, self.vy = self.vx + (dx / d * v - self.vx) * ease, self.vy + (dy / d * v - self.vy) * ease
    if player and self.still > 0 then self:face(player) elseif math.abs(self.vx) > 15 then self.dir = self.vx > 0 and 1 or -1 end
    self:drift(solids, dt)
  end,
  whine = function(self, _, _, player)
    if not player then self:calm() return end
    self:face(player)
    if self.since < T.whineTime then return end
    local dx, dy = self:gap(player) + player.vx * T.lead, player.y + player.h / 2 - self.y - self.h / 2
    local d = math.max(1, math.sqrt(dx * dx + dy * dy))
    local v = T.dive * (self.took and T.fullDive or 1)
    self.vx, self.vy, self.timer = dx / d * v, dy / d * v, (d + T.past) / v
    self.dir = dx >= 0 and 1 or -1
    self:go("dive")
    Sound.play("whip", 1.3)
  end,
  dive = function(self, solids, dt, _, _, movers)
    local met, ground, what = self:drift(solids, dt)
    for _, m in ipairs(what and movers or {}) do if m.solid == what then self:take(m) break end end
    if ground then self:go("stuck") Sound.play("tap", 0.8)
    elseif met or self.since >= self.timer then self:go("look") end
  end,
  look = function(self, solids, dt) -- where did it go?
    self.vx, self.vy = self.vx * (1 - 6 * dt), self.vy * (1 - 6 * dt)
    self:drift(solids, dt)
    if self.since >= T.tiredTime then self:calm() end
  end,
  stuck = function(self) if self.since >= T.stuckTime then self:calm() self.vy = -160 end end,
}

function Horsefly:drawGlow(lighting, ox, oy)
  if self.state == "crawl" and self.took then lighting:glowAt(self:middle() - self.dir * 24 + ox, self.y + self.h / 2 + oy, 40, 0.3, 0.9, 0.9, 0.5) end -- what it took, in its belly
  if self.state ~= "crawl" or self.mode ~= "whine" and self.mode ~= "dive" then return end
  lighting:glowAt(self:middle() + self.dir * 23 + ox, self.y + 14 + oy, 24, 0.5, 1, 0.75, 0.6) -- its eye
end

return Horsefly

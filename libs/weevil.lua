local Mob = require("libs.mob")

-- The acorn weevil: walks upside down along the ceiling, slowly, around the spot where it lives. When the frog comes near below, it stops
-- and wiggles (the warning), lets go and drops straight down, snout first, from where it hangs: whoever runs on gets past, whoever stops
-- short sees it miss, and whoever dawdles under it is hit. Its snout sticks in the ground for a while: hit it then. It pulls
-- free and stays down, a slow walker that only hurts to touch. Poked off the ceiling it falls on its back, harmless until it is up again.
-- It has 2 health and stays beaten until its pane comes to life again.
-- It has no art yet: plain shapes stand in for it.
local Weevil = Mob:extend()
Weevil.first, Weevil.health = "walk", 2
Weevil.respawnTime = false -- not until its pane wakes again; nil would be that of Mob
Weevil.w, Weevil.h = 30, 24

local T = {
  speed = 38,          -- along the ceiling
  range = 96,          -- how far from its spot it goes there, to each side
  see = 128,           -- the frog's middle this near to being under it: 4 squares
  warnTime = 0.4,      -- it wiggles, and hangs still
  gravity = 2000, maxFall = 620,
  stuckTime = 1.2,     -- its snout in the ground
  freeTime = 0.3,      -- pulling it out
  groundSpeed = 45,    -- then it walks
  dazeTime = 1.6,      -- on its back, knocked off the ceiling
  flinchTime = 0.35,   -- hit on the ground, it stops this long
}

local function middleOf(p) return p.x + p.w / 2, p.y + p.h / 2 end

-- top: the ceiling over the cell it is placed in
function Weevil:new(x, y, top)
  self.spawnX, self.spawnY = x - self.w / 2, top or y - self.h
  self.startDir = 1
  self:respawn()
  self.appear = 0
end

-- what it could walk on under a ceiling, or wood it could land on
local function wood(solids, x, y, w, h, ledges)
  for _, s in ipairs(solids) do
    if x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y and (ledges or not s.oneway) then return s end
  end
end

function Weevil:overhead() return self.mode == "walk" or self.mode == "warn" end

-- the way along the ceiling is free, the ceiling goes on there, and it is not too far from its spot
function Weevil:clear(solids, step)
  local x = self.x + step
  if (x - self.spawnX) * step > 0 and math.abs(x - self.spawnX) > T.range then return false end
  if x < 18 or x + self.w > 960 - 18 then return false end
  return not wood(solids, x, self.y + 1, self.w, self.h) and wood(solids, step > 0 and x + self.w - 1 or x, self.y - 3, 1, 2) ~= nil
end

-- the frog is close to being under it, with ground to land on and nothing in between
function Weevil:feels(solids, player)
  if not player then return false end
  local mx, my = middleOf(player)
  if math.abs(mx - self:middle()) > T.see or my < self.y + self.h then return false end
  local y = self.y + self.h
  while not wood(solids, self.x, y, self.w, 8, true) do
    y = y + 8
    if y > 640 then return false end -- nothing below: it stays where it is
  end
  if player.y > y + 8 then return false end -- the frog is under the ground there
  local n = math.ceil(math.abs(mx - self:middle()) / 10)
  for i = 0, n do if wood(solids, self:middle() + (mx - self:middle()) * i / math.max(1, n), my, 1, 1) then return false end end
  return true
end

function Weevil:isHarmless() return self.mode == "knocked" or self.mode == "daze" end

function Weevil:wounded(player)
  if self:overhead() or self.mode == "drop" then
    self:go("knocked")
    self.vy = 0
  elseif self.mode == "trudge" then
    self:face(player)
    self:go("flinch")
  end -- stuck, or on its back: it stays so
end

Weevil.DO = {
  walk = function(self, solids, dt, player)
    if self:feels(solids, player) then self:go("warn") return end
    local step = self.dir * T.speed * dt
    if self:clear(solids, step) then self.x = self.x + step
    elseif self:clear(solids, -step) then self.dir = -self.dir end
  end,
  warn = function(self) if self.since >= T.warnTime then self:go("drop") self.vy = 0 end end,
  drop = function(self, solids, dt) if self:sink(solids, dt) then self:go("stuck") end end,
  stuck = function(self, solids, dt) self:sink(solids, dt) if self.since >= T.stuckTime then self:go("free") end end,
  free = function(self, solids, dt, player)
    self:sink(solids, dt)
    if self.since >= T.freeTime then if player then self:face(player) end self:go("trudge") end
  end,
  knocked = function(self, solids, dt) if self:sink(solids, dt) then self:go("daze") end end,
  daze = function(self, solids, dt, player)
    self:sink(solids, dt)
    if self.since >= T.dazeTime then if player then self:face(player) end self:go("trudge") end
  end,
  flinch = function(self, solids, dt) self:sink(solids, dt) if self.since >= T.flinchTime then self:go("trudge") end end,
  trudge = function(self, solids, dt)
    if not self:sink(solids, dt) then return end
    local step = self.dir * T.groundSpeed * dt
    if not self:ahead(solids, step) then self.x = self.x + step
    elseif not self:ahead(solids, -step) then self.dir = -self.dir end
  end,
}

-- falls; whether it is on the ground
function Weevil:sink(solids, dt)
  self.vy = math.min(self.vy + T.gravity * dt, T.maxFall)
  local ny, feet = self.y + self.vy * dt, self.y + self.h
  for _, s in ipairs(solids) do
    if self.x < s.x + s.w and self.x + self.w > s.x and feet <= s.y + 1 and ny + self.h >= s.y then
      self.y, self.vy = s.y - self.h, 0
      return true
    end
  end
  self.y = ny
  return false
end

---------------------------------------------------------------- a stand-in for its art

local SHELL, DARK, SNOUT, EYE = { 0.62, 0.38, 0.2 }, { 0.36, 0.21, 0.13 }, { 0.78, 0.62, 0.42 }, { 0.08, 0.06, 0.06 }

function Weevil:draw()
  if self.state == "tumble" and self.y > 800 then return end
  local lg, m, t = love.graphics, self.state == "tumble" and "tumble" or self.mode, self.since
  local x, y = self:middle(), self.y + self.h / 2
  -- a: how it is turned, with its snout ahead (0) and its feet down; flip: its feet up
  local a, up = 0, 1
  if self:overhead() then up = -1 if m == "warn" then a = math.sin(t * 60) * 0.22 end
  elseif m == "drop" or m == "stuck" then a = self.dir * math.pi / 2 if m == "stuck" then a = a + math.sin(t * 22) * 0.1 end
  elseif m == "free" then a = self.dir * math.pi / 2 * (1 - t / T.freeTime)
  elseif m == "knocked" or m == "daze" then up = -1 a = math.sin(t * 16) * 0.12
  elseif m == "tumble" then a = self.rot end
  lg.push()
  lg.translate(math.floor(x + 0.5), math.floor(y + 0.5) + ((m == "drop" or m == "stuck") and -8 or 0))
  lg.rotate(a)
  lg.scale(self.dir, up)
  local step = (m == "walk" or m == "trudge") and math.sin(self.clock * 14) * 3 or (m == "daze" or m == "stuck") and math.sin(self.clock * 40) * 3 or 0
  lg.setColor(DARK)
  lg.setLineWidth(3)
  for i = -1, 1 do lg.line(i * 7, 4, i * 8 + (i == 0 and -step or step), 12) end
  lg.setColor(SHELL) lg.ellipse("fill", -3, -1, 14, 10)
  lg.setColor(DARK) lg.ellipse("fill", 9, 1, 6, 6)
  lg.setColor(SNOUT) lg.line(13, 2, 21, 3, 28, 6)
  lg.setColor(1, 0.95, 0.8) lg.circle("fill", 11, -1, 2.5)
  lg.setColor(EYE) lg.circle("fill", 11.5, -1, 1.5)
  lg.pop()
  lg.setLineWidth(1)
  lg.setColor(1, 1, 1)
end

Weevil.T = T -- for libs/debugpanel.lua
return Weevil

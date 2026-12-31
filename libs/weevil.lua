local Mob = require("libs.mob")

-- The acorn weevil: walks upside down along the ceiling, slowly, around the spot where it lives. When the frog comes near below, it stops
-- and wiggles (the warning), lets go and drops straight down, snout first, from where it hangs: whoever runs on gets past, whoever stops
-- short sees it miss, and whoever dawdles under it is hit. Its snout sticks in the ground for a while: hit it then. It pulls
-- free and stays down, a slow walker that only hurts to touch. Poked off the ceiling it falls on its back, harmless until it is up again.
-- It has 2 health and stays beaten until its pane comes to life again.
local Weevil = Mob:extend()
Weevil.first, Weevil.health = "walk", 2
Weevil.respawnTime = false -- not until its pane wakes again; nil would be that of Mob
Weevil.sheet = "weevil"
Weevil.w, Weevil.h = 30, 24
local TALL = 54 -- nose down it is this high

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

function Weevil:respawn()
  self.h, self.gone = Weevil.h, 0 -- gone: how far it has walked
  Mob.respawn(self)
end

-- how far it has turned nose down, 0 to 1
function Weevil:upright()
  if self.mode == "drop" then return math.min(1, self.since / 0.12) elseif self.mode == "stuck" then return 1
  elseif self.mode == "free" then return 1 - math.min(1, self.since / T.freeTime) end
  return 0
end

-- its box is as high as it is then. Its feet stay where they are, but as it lets go it stretches down
function Weevil:fit()
  local h = Weevil.h + (TALL - Weevil.h) * self:upright()
  if self.mode ~= "drop" then self.y = self.y + self.h - h end
  self.h = h
end

function Weevil:beaten(away)
  local mid = self.y + self.h / 2
  self.h = Weevil.h
  self.y = mid - self.h / 2
  Mob.beaten(self, away)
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
    self.h, self.vy = Weevil.h, 0
  elseif self.mode == "trudge" then
    self:face(player)
    self:go("flinch")
  end -- stuck, or on its back: it stays so
end

Weevil.DO = {
  walk = function(self, solids, dt, player)
    if self:feels(solids, player) then self:go("warn") return end
    local step = self.dir * T.speed * dt
    if self:clear(solids, step) then self.x, self.gone = self.x + step, self.gone + math.abs(step)
    elseif self:clear(solids, -step) then self.dir = -self.dir end
  end,
  warn = function(self) if self.since >= T.warnTime then self:go("drop") self.vy = 0 end end,
  drop = function(self, solids, dt) self:fit() if self:sink(solids, dt) then self:go("stuck") end end,
  stuck = function(self, solids, dt) self:fit() self:sink(solids, dt) if self.since >= T.stuckTime then self:go("free") end end,
  free = function(self, solids, dt, player)
    self:fit()
    self:sink(solids, dt)
    if self.since >= T.freeTime then self:go("trudge") self:fit() end
  end,
  knocked = function(self, solids, dt) if self:sink(solids, dt) then self:go("daze") end end,
  daze = function(self, solids, dt, player)
    self:sink(solids, dt)
    if self.since >= T.dazeTime then self:go("trudge") end
  end,
  flinch = function(self, solids, dt) self:sink(solids, dt) if self.since >= T.flinchTime then self:go("trudge") end end,
  trudge = function(self, solids, dt)
    if not self:sink(solids, dt) then return end
    local step = self.dir * T.groundSpeed * dt
    if not self:ahead(solids, step) then self.x, self.gone = self.x + step, self.gone + math.abs(step)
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

---------------------------------------------------------------- how it looks (tools/platelet draws it: a living acorn)

-- It turns about the middle of its body: how far that is over its feet when it stands or lies, and when it hangs on its snout
local LOW, HIGH = 15.5, 34
local STEP = 2.4 -- of the way it goes, for each of the 8 pictures of its walk: so its feet stay where they stand

-- the tag, the picture in it, and how upright it is, 0 to 1
function Weevil:pose()
  local m, t = self.mode, self.since
  if self.state == "tumble" then return "tumble", math.floor(self.rot * self.dir / (2 * math.pi) * 12 + 0.5), 0
  elseif m == "walk" then return "crawl", math.floor(self.gone / STEP), 0
  elseif m == "warn" then return "warn", math.floor(t * 16), 0
  elseif m == "drop" then return "drop", math.min(2, math.floor(t / 0.05)), self:upright()
  elseif m == "stuck" then return "stuck", math.floor(t * 14), 1
  elseif m == "free" then return "free", math.min(5, math.floor(t / T.freeTime * 6)), self:upright()
  elseif m == "daze" then
    local left = T.dazeTime - t
    if left < 0.24 then return "up", math.max(0, math.min(3, 3 - math.floor(left / 0.06))), 0 end
    return "daze", math.floor(t * 14), 0
  elseif m == "knocked" then return "daze", 0, 0
  elseif m == "flinch" then return "flinch", math.min(2, math.floor(t / T.flinchTime * 3)), 0 end
  return "trudge", math.floor(self.gone / STEP), 0
end

function Weevil:draw()
  if self.state == "tumble" and self.y > 800 then return end
  local tag, i, up = self:pose()
  local y = self.state == "tumble" and self.y + self.h / 2 or self:overhead() and self.y + LOW or self:feet() - LOW - (HIGH - LOW) * up
  if self.mode == "drop" and self.state ~= "tumble" then y = self.y + LOW + (self.h - HIGH - LOW) * up end
  self:drawPicture(tag, i, self:middle() + self.dir * 5 * (1 - up), y)
end

Weevil.T = T -- for libs/debugpanel.lua
return Weevil

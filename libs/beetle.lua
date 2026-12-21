local Object = require("libs.classic")
local anim8 = require("libs.anim8")
local Room = require("libs.room")

-- A glowing swamp beetle: crawls back and forth along its ledge, turning at walls, at edges and before
-- the side of the screen.
-- Touching it hurts the frog. It has 2 health: a hit that leaves some shoves it back and dazes it, and one that
-- takes the last knocks it off its feet, and it crawls back later. A poke takes 1 and a swipe 2 (Player:attackDamage).
local Beetle = Object:extend()

local T = {
  speed = 55,
  gravity = 2300,
  screenEdge = 18,     -- stays this far inside the screen, so all of it is always in view
  maxFall = 680,
  hitFlash = 0.1,
  shove = 36,          -- a poke slides it back about this far, slowing to a stop...
  shoveMin = 4,
  shoveTo = 84,        -- ...but not past this far from the frog's middle: a swipe held from the same
                       -- press still reaches it
  shoveDecel = 950,
  health = 2,
  dazeTime = 1.5,      -- dazed, standing still, after a hit that did not knock it over
  knockVX = 260,       -- tumble away from the frog when hit
  knockVY = -520,
  spin = 9,            -- radians per second while tumbling
  respawnTime = 4,
  appearTime = 0.5,    -- fades back in, harmless, for this long
}

-- the sheet (tools/beetleGen): 1 art pixel is 1 screen pixel, twice the map's density
local CELL_W, CELL_H = 64, 44
local FOOT_X, FOOT_Y = 32, 40 -- the middle of the beetle, on the ground
local BODY_Y = 25             -- the middle of the body on its back, which it spins around
local FLAIL = 0.07            -- seconds per flailing frame

local image, crawlQuads, dazedQuad, flippedQuads

function Beetle:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/enemies/beetle.png")
    local g = anim8.newGrid(CELL_W, CELL_H, image:getWidth(), image:getHeight())
    crawlQuads = g("1-8", 1)
    dazedQuad = g(9, 1)[1]
    flippedQuads = g("10-11", 1)
  end
  self.crawl = anim8.newAnimation(crawlQuads, 0.045)
  self.w, self.h = 30, 20
  -- x, y is the bottom centre of the beetle, as placed in Tiled
  self.spawnX, self.spawnY = x - self.w / 2, y - self.h
  self.startDir = 1
  self:respawn()
  self.appear = 0
end

function Beetle:respawn()
  self.x, self.y = self.spawnX, self.spawnY
  self.vx, self.vy = 0, 0
  self.dir = self.startDir
  self.state = "crawl"
  self.flash = 0
  self.rot = 0
  self.appear = T.appearTime
  self.daze, self.shove = 0, 0
  self.hp = T.health
end

function Beetle:isAlive() return self.state == "crawl" end
-- harmless and untouchable while fading back in
function Beetle:isSolidToPlayer() return self.state == "crawl" and self.appear <= 0 end

local function overlaps(x, y, w, h, s)
  return x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y
end

local function solidAt(solids, x, y, w, h)
  for _, s in ipairs(solids) do
    if overlaps(x, y, w, h, s) then return s end
  end
end

-- poked: shoved away from the frog. Swiped, or poked while dazed: knocked out and flung away
function Beetle:hit(player)
  if self.state ~= "crawl" then return false end
  local fromX = player.x + player.w / 2
  local away = (self.x + self.w / 2 >= fromX) and 1 or -1
  self.flash = T.hitFlash
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then
    local gap = math.abs(self.x + self.w / 2 - fromX)
    local far = math.max(T.shoveMin, math.min(T.shove, T.shoveTo - gap))
    self.daze, self.shove = T.dazeTime, away * math.sqrt(2 * T.shoveDecel * far)
    return true
  end
  self.state = "tumble"
  self.vx, self.vy = away * T.knockVX, T.knockVY
  self.spinDir = away
  self.timer = T.respawnTime
  return true
end

function Beetle:update(solids, dt)
  self.flash = math.max(self.flash - dt, 0)
  self.appear = math.max(self.appear - dt, 0)
  self.daze = math.max(self.daze - dt, 0)

  if self.state == "tumble" then
    -- falls through everything, spinning, then comes back after a while
    self.vy = math.min(self.vy + T.gravity * dt, T.maxFall * 1.5)
    self.x, self.y = self.x + self.vx * dt, self.y + self.vy * dt
    self.rot = self.rot + self.spinDir * T.spin * dt
    self.timer = self.timer - dt
    if self.timer <= 0 then self:respawn() end
    return
  end

  -- gravity, one axis at a time
  self.vy = math.min(self.vy + T.gravity * dt, T.maxFall)
  local ny = self.y + self.vy * dt
  local s = solidAt(solids, self.x, ny, self.w, self.h)
  if s then
    if self.vy > 0 then ny = s.y - self.h else ny = s.y + s.h end
    self.vy = 0
  end
  self.y = ny
  local grounded = solidAt(solids, self.x, self.y + 1, self.w, self.h) ~= nil

  if grounded then
    -- turn at walls and at the edge of the ledge
    local dazed = self.daze > 0
    local step = (dazed and self.shove or self.dir * T.speed) * dt
    if self.shove > 0 then self.shove = math.max(self.shove - T.shoveDecel * dt, 0)
    else self.shove = math.min(self.shove + T.shoveDecel * dt, 0) end
    local aheadX = step > 0 and self.x + self.w + step or self.x + step - 1
    local wall = solidAt(solids, self.x + step, self.y - 1, self.w, self.h)
    local floorAhead = solidAt(solids, aheadX, self.y + self.h + 1, 1, 2)
    local offScreen = step < 0 and self.x + step < T.screenEdge
      or step > 0 and self.x + self.w + step > Room.paneW - T.screenEdge
    if wall or not floorAhead or offScreen then
      -- a shove stops there too: pokes never push it off its ledge
      if dazed then self.shove = 0 else self.dir = -self.dir end
    else
      self.x = self.x + step
    end
  end
  if self.daze <= 0 then self.crawl:update(dt) end
end

function Beetle:draw()
  if self.state == "tumble" and self.y > 800 then return end
  local tumbling = self.state == "tumble"
  local quad = self.crawl.frames[self.crawl.position]
  if tumbling then quad = flippedQuads[math.floor(self.timer / FLAIL) % 2 + 1]
  elseif self.daze > 0 then quad = dazedQuad end
  local alpha = 1 - self.appear / T.appearTime
  -- blink while fading back in so it reads as "not dangerous yet"
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end
  local cx = math.floor(self.x + self.w / 2 + 0.5)
  -- dazed: rocks on the spot, slower as it recovers
  local rock = self.daze > 0 and math.sin(self.daze * self.daze * 14) * 0.16 * math.min(1, self.daze) or 0
  local cy = math.floor(self.y + (tumbling and self.h / 2 or self.h) + 0.5)
  local function sprite()
    love.graphics.draw(image, quad, cx, cy, tumbling and self.rot or rock, self.dir, 1, FOOT_X,
      tumbling and BODY_Y or FOOT_Y)
  end
  love.graphics.setColor(1, 1, 1, alpha)
  sprite()
  if self.flash > 0 then
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, self.flash / T.hitFlash)
    sprite()
    love.graphics.setBlendMode("alpha")
  end
  love.graphics.setColor(1, 1, 1)
end

-- the glowing spots, drawn additively after lighting so the beetle shows in the dark
function Beetle:drawGlow(lighting, ox, oy)
  if self.state == "tumble" and self.y > 800 then return end
  local a = (self.state == "crawl" and 0.35 or 0.2) * (1 - self.appear / T.appearTime)
  lighting:glowAt(self.x + self.w / 2 + ox, self.y + self.h * 0.35 + oy, 22, 0.85, 0.95, 0.35, a)
end

function Beetle:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

return Beetle

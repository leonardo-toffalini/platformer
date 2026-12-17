local Object = require("libs.classic")
local anim8 = require("libs.anim8")

-- A glowing swamp beetle: crawls back and forth along its ledge, turning at walls and edges.
-- Touching it hurts the frog; one tongue hit knocks it off its feet, and it crawls back later.
local Beetle = Object:extend()

local T = {
  speed = 55,
  gravity = 2300,
  maxFall = 680,
  hitFlash = 0.1,
  knockVX = 260,       -- tumble away from the frog when hit
  knockVY = -520,
  spin = 9,            -- radians per second while tumbling
  respawnTime = 4,
  appearTime = 0.5,    -- fades back in, harmless, for this long
}

local image, crawlQuads, flippedQuad
local spriteScale = 2

function Beetle:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/enemies/beetle.png")
    local g = anim8.newGrid(24, 16, image:getWidth(), image:getHeight())
    crawlQuads = g("1-4", 1)
    flippedQuad = g(5, 1)[1]
  end
  self.crawl = anim8.newAnimation(crawlQuads, 0.12)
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

-- knocked out by the tongue, flung away from the frog
function Beetle:hit(player)
  if self.state ~= "crawl" then return false end
  local fromX = player.x + player.w / 2
  local away = (self.x + self.w / 2 >= fromX) and 1 or -1
  self.state = "tumble"
  self.vx, self.vy = away * T.knockVX, T.knockVY
  self.spinDir = away
  self.flash = T.hitFlash
  self.timer = T.respawnTime
  return true
end

function Beetle:update(solids, dt)
  self.flash = math.max(self.flash - dt, 0)
  self.appear = math.max(self.appear - dt, 0)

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
    local step = self.dir * T.speed * dt
    local aheadX = self.dir > 0 and self.x + self.w + step or self.x + step - 1
    local wall = solidAt(solids, self.x + step, self.y - 1, self.w, self.h)
    local floorAhead = solidAt(solids, aheadX, self.y + self.h + 1, 1, 2)
    if wall or not floorAhead then
      self.dir = -self.dir
    else
      self.x = self.x + step
    end
  end
  self.crawl:update(dt)
end

function Beetle:draw()
  if self.state == "tumble" and self.y > 800 then return end
  local quad = self.state == "tumble" and flippedQuad or self.crawl.frames[self.crawl.position]
  local alpha = 1 - self.appear / T.appearTime
  -- blink while fading back in so it reads as "not dangerous yet"
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end
  local cx = math.floor(self.x + self.w / 2 + 0.5)
  love.graphics.setColor(1, 1, 1, alpha)
  if self.state == "tumble" then
    local cy = math.floor(self.y + self.h / 2 + 0.5)
    love.graphics.draw(image, quad, cx, cy, self.rot, self.dir * spriteScale, spriteScale, 12, 9)
  else
    love.graphics.draw(image, quad, cx, math.floor(self.y + self.h + 0.5), 0,
      self.dir * spriteScale, spriteScale, 12, 16)
  end
  if self.flash > 0 then
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, self.flash / T.hitFlash)
    if self.state == "tumble" then
      love.graphics.draw(image, quad, cx, math.floor(self.y + self.h / 2 + 0.5), self.rot,
        self.dir * spriteScale, spriteScale, 12, 9)
    end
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

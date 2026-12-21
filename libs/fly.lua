local Object = require("libs.classic")
local Room = require("libs.room")

-- A bog fly: buzzes erratically around its home spot and drifts toward the frog when it comes close.
-- Touching it hurts the frog. It has 1 health: the tongue catches it and reels it into the frog's mouth (a hit that
-- left some would knock it away instead); it comes back to its home spot after a while. It never leaves the screen, nor chases a frog that has.
local Fly = Object:extend()

local T = {
  aggroRange = 190,     -- starts drifting toward the frog inside this distance
  leash = 260,          -- never strays further than this from home
  speed = 85,           -- top speed while chasing
  homeSpeed = 70,
  screenEdge = 16,      -- stays this far inside the screen
  accel = 260,
  buzz = 3,             -- screen pixels of high-frequency jitter (drawn only)
  backoffTime = 0.9,    -- after stinging the frog it flies off for this long
  reelTime = 0.13,      -- caught: pulled into the mouth over this long
  respawnTime = 5,
  appearTime = 0.5,
  health = 1,
}

-- the sheet (tools/flyGen): 1 art pixel is 1 screen pixel, twice the map's density
local CELL, BODY_X, BODY_Y = 44, 22, 25 -- the body's middle in its cell
local BEATS = 4                         -- wing positions; the frame after them is the caught fly

local image, quads

function Fly:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/enemies/fly.png")
    quads = {}
    for i = 0, BEATS do quads[i + 1] = love.graphics.newQuad(i * CELL, 0, CELL, CELL, image:getDimensions()) end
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
end

function Fly:isSolidToPlayer() return self.state == "fly" and self.appear <= 0 end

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
  if self.state ~= "fly" then return false end
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then self:stung(player) return true end
  self.state = "caught"
  self.player = player
  self.timer = T.reelTime
  self.fromX, self.fromY = self.x, self.y
  return true
end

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

function Fly:update(solids, dt, player)
  self.t = self.t + dt
  self.appear = math.max(self.appear - dt, 0)
  local cx, cy = self.x + self.w / 2, self.y + self.h / 2

  if self.state == "caught" then
    -- reeled into the frog's mouth
    self.timer = self.timer - dt
    local k = 1 - math.max(self.timer, 0) / T.reelTime
    local mx, my = self.player:mouthPosition()
    self.x = self.fromX + (mx - self.w / 2 - self.fromX) * k
    self.y = self.fromY + (my - self.h / 2 - self.fromY) * k
    if self.timer <= 0 then
      self.state = "gone"
      self.timer = T.respawnTime
      self.player:gulp()
    end
    return
  elseif self.state == "gone" then
    self.timer = self.timer - dt
    if self.timer <= 0 then self:respawn() end
    return
  end

  -- where to go: a lazy loop around home, or toward the frog (hovering a little above it)
  local tx = self.homeX + math.sin(self.t * 1.1) * 34 + math.sin(self.t * 2.7) * 10
  local ty = self.homeY + math.sin(self.t * 1.7) * 16
  local speed = T.homeSpeed
  if self.state == "backoff" then
    self.timer = self.timer - dt
    if self.timer <= 0 then self.state = "fly" end
    tx, ty = cx + self.vx, cy + self.vy
  elseif player and player.y + player.h > 0 then
    local px, py = player.x + player.w / 2, player.y + player.h / 2 - 10
    local dx, dy = px - cx, py - cy
    local fromHome = math.sqrt((px - self.homeX) ^ 2 + (py - self.homeY) ^ 2)
    if dx * dx + dy * dy < T.aggroRange ^ 2 and fromHome < T.leash then
      tx, ty = px + math.sin(self.t * 2.3) * 20, py + math.sin(self.t * 3.1) * 12
      speed = T.speed
    end
  end

  local dx, dy = tx - cx, ty - cy
  local d = math.max(1, math.sqrt(dx * dx + dy * dy))
  local want = math.min(speed, d * 3)
  self.vx = steer(self.vx, dx / d * want, T.accel, dt)
  self.vy = steer(self.vy, dy / d * want, T.accel, dt)
  if math.abs(self.vx) > 5 then self.dir = self.vx > 0 and 1 or -1 end

  -- slides along the level instead of flying through it
  local nx = self.x + self.vx * dt
  if blocked(solids, nx, self.y, self.w, self.h) or leaving(self.x, nx, self.w, Room.paneW) then self.vx = -self.vx * 0.3 else self.x = nx end
  local ny = self.y + self.vy * dt
  if blocked(solids, self.x, ny, self.w, self.h) or leaving(self.y, ny, self.h, Room.paneH) then self.vy = -self.vy * 0.3 else self.y = ny end
end

function Fly:draw()
  if self.state == "gone" then return end
  local alpha = 1 - self.appear / T.appearTime
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end
  local quad
  if self.state == "caught" then quad = quads[BEATS + 1]
  else quad = quads[math.floor(self.t * 45) % BEATS + 1] end -- fast wing beat
  -- buzzing jitter, drawn only, so the hitbox stays steady
  local jx, jy = 0, 0
  if self.state ~= "caught" then
    jx = (love.math.noise(self.t * 14, self.seed) - 0.5) * 2 * T.buzz
    jy = (love.math.noise(self.seed, self.t * 17) - 0.5) * 2 * T.buzz
  end
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.draw(image, quad, math.floor(self.x + self.w / 2 + jx + 0.5), math.floor(self.y + self.h / 2 + jy + 0.5),
    0, self.dir, 1, BODY_X, BODY_Y)
  love.graphics.setColor(1, 1, 1)
end

-- a faint amber glint from the eyes, drawn additively after lighting
function Fly:drawGlow(lighting, ox, oy)
  if self.state == "gone" or self.state == "caught" then return end
  local a = 0.28 * (1 - self.appear / T.appearTime)
  lighting:glowAt(self.x + self.w / 2 + self.dir * 10 + ox, self.y + self.h / 2 + oy, 12, 1, 0.7, 0.25, a)
end

function Fly:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(0.6, 0.6, 1, 0.5)
  love.graphics.circle("line", self.x + self.w / 2, self.y + self.h / 2, T.aggroRange)
  love.graphics.setColor(1, 1, 1)
end

return Fly

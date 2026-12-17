local Object = require("libs.classic")
local anim8 = require("libs.anim8")
local Input = require("libs.input")

local Player = Object:extend()

-- All distances are in screen pixels, times in seconds.
-- Everything that shapes how the movement feels lives in this table.
local T = {
  -- running
  runSpeed = 260,
  runAccel = 2600,       -- ground, holding a direction
  runDecel = 3400,       -- ground, no input
  airAccel = 1900,
  airDecel = 900,
  turnMult = 1.8,        -- extra accel when reversing direction
  overspeedDecel = 500,  -- bleeds off speed above runSpeed (after dash-jumps)

  -- gravity
  gravity = 2300,        -- while rising
  fallGravity = 3600,    -- while falling: snappier arcs
  apexThreshold = 70,    -- |vy| below this counts as the top of the jump
  apexMult = 0.5,        -- gravity multiplier at the apex while jump is held
  maxFall = 680,
  fastFall = 900,        -- holding down in the air

  -- jumping
  jumpVel = 720,         -- ~110 px full jump
  airJumpVel = 620,      -- double jump
  airJumps = 1,
  jumpCut = 0.45,        -- vy multiplier when jump is released early
  coyoteTime = 0.1,      -- jump still allowed this long after leaving a ledge
  jumpBuffer = 0.12,     -- jump pressed this early before landing still counts

  -- walls
  wallSlideSpeed = 150,
  wallJumpX = 330,       -- push away from the wall
  wallClimbX = 190,      -- smaller push when holding toward the wall, to scale a single wall
  wallJumpVel = 680,
  wallJumpLock = 0.16,   -- input toward the wall is faded back in over this time
  wallCoyoteTime = 0.09,

  -- dashing
  dashSpeed = 760,
  dashTime = 0.14,       -- ~105 px
  dashCooldown = 0.22,
  dashEndSpeed = 300,    -- speed kept along the dash direction when it ends
  dashJumpCarry = 0.72,  -- fraction of dash speed kept when jumping out of a ground dash

  -- corrections
  cornerNudge = 8,       -- head bumps on ledge corners slide around them
  stepUp = 8,            -- dashes/runs into a ledge this low pop onto it
}

local function sign(v) return v > 0 and 1 or (v < 0 and -1 or 0) end

local function approach(v, target, delta)
  if v < target then return math.min(v + delta, target) end
  return math.max(v - delta, target)
end

function Player:new(x, y)
  self.spawnX, self.spawnY = x, y
  self.w, self.h = 24, 36

  self.sprite = love.graphics.newImage("sprites/player_walk.png")
  local grid = anim8.newGrid(32, 32, self.sprite:getWidth(), self.sprite:getHeight())
  self.anim = anim8.newAnimation(grid("1-6", 1), 0.08)

  self.particles = {}
  self.ghosts = {}
  self.showHitbox = false
  self:respawn()
end

function Player:respawn()
  self.x, self.y = self.spawnX, self.spawnY
  self.vx, self.vy = 0, 0
  self.facing = 1
  self.grounded = true
  self.coyote, self.jumpBuffer = 0, 0
  self.airJumps = T.airJumps
  self.canDash = true
  self.dashTimer, self.dashCooldown = 0, 0
  self.dashDirX, self.dashDirY = 0, 0
  self.ghostTimer = 0
  self.wallDir, self.lastWallDir = 0, 0
  self.wallCoyote, self.wallJumpLock = 0, 0
  self.wallSliding = false
  self.canCutJump = false
  self.scaleX, self.scaleY = 1, 1
  self.shake = 0
  self.flash = 0
  self.dustTimer = 0
end

---------------------------------------------------------------- collisions

local function overlaps(x, y, w, h, s)
  return x + w > s.x and x < s.x + s.w and y + h > s.y and y < s.y + s.h
end

function Player:solidAt(solids, x, y)
  for _, s in ipairs(solids) do
    if overlaps(x, y, self.w, self.h, s) then return s end
  end
  return nil
end

-- moves along x and resolves; returns true if blocked
function Player:moveX(solids, amount)
  local nx = self.x + amount
  local s = self:solidAt(solids, nx, self.y)
  if not s then self.x = nx return false end

  -- step up onto low ledges instead of stopping dead
  if self.vy >= 0 or self.dashTimer > 0 then
    for up = 1, T.stepUp do
      if not self:solidAt(solids, nx, self.y - up) then
        self.x, self.y = nx, self.y - up
        return false
      end
    end
  end

  -- snap flush against what we hit (and anything that position still overlaps)
  for _ = 1, 4 do
    if amount > 0 then nx = s.x - self.w else nx = s.x + s.w end
    s = self:solidAt(solids, nx, self.y)
    if not s then self.x = nx return true end
  end
  return true -- wedged between solids: stay put
end

function Player:moveY(solids, amount)
  local ny = self.y + amount
  local s = self:solidAt(solids, self.x, ny)
  if not s then self.y = ny return false end

  -- clipped a corner with our head: slide around it
  if amount < 0 then
    for nudge = 1, T.cornerNudge do
      for _, dir in ipairs({ -1, 1 }) do
        if not self:solidAt(solids, self.x + dir * nudge, ny) then
          self.x, self.y = self.x + dir * nudge, ny
          return false
        end
      end
    end
  end

  if amount > 0 then ny = s.y - self.h else ny = s.y + s.h end
  if not self:solidAt(solids, self.x, ny) then self.y = ny end
  return true
end

---------------------------------------------------------------- effects

function Player:addParticle(x, y, vx, vy, life, size, color, gravity)
  table.insert(self.particles, {
    x = x, y = y, vx = vx, vy = vy, life = life, maxLife = life,
    size = size, color = color, gravity = gravity or 0,
  })
end

local dustColor = { 0.85, 0.8, 0.72 }
local dashColor = { 0.55, 0.9, 1 }
local jumpColor = { 1, 1, 1 }

function Player:dust(x, y, count, spreadX, upward)
  for _ = 1, count do
    self:addParticle(
      x + (love.math.random() - 0.5) * 10, y,
      (love.math.random() - 0.5) * spreadX, -love.math.random() * upward,
      0.25 + love.math.random() * 0.2, 2 + love.math.random(3), dustColor, 300)
  end
end

function Player:ring(x, y, count, speed, color)
  for i = 1, count do
    local a = (i / count) * math.pi * 2
    self:addParticle(x, y, math.cos(a) * speed, math.sin(a) * speed * 0.6, 0.25, 3, color, 0)
  end
end

function Player:squash(sx, sy)
  self.scaleX, self.scaleY = sx, sy
end

---------------------------------------------------------------- actions

function Player:groundJump()
  local fromDash = self.dashTimer > 0 and self.dashDirX ~= 0
  self:endDash()
  self.vy = -T.jumpVel
  if fromDash then
    -- jumping out of a ground dash keeps a burst of its speed
    self.vx = self.dashDirX * T.dashSpeed * T.dashJumpCarry
    self.canDash = true
  end
  self.coyote, self.jumpBuffer = 0, 0
  self.grounded = false
  self.canCutJump = true
  self:squash(0.7, 1.35)
  self:dust(self.x + self.w / 2, self.y + self.h, 6, 160, 60)
end

function Player:wallJump(dir)
  self:endDash()
  local climbing = Input.axisX() == dir
  self.vx = -dir * (climbing and T.wallClimbX or T.wallJumpX)
  self.vy = -T.wallJumpVel
  self.facing = -dir
  self.wallJumpLock = climbing and T.wallJumpLock * 0.7 or T.wallJumpLock
  self.wallCoyote, self.jumpBuffer = 0, 0
  self.canCutJump = true
  self:squash(0.75, 1.3)
  local wx = dir > 0 and self.x + self.w or self.x
  for _ = 1, 6 do
    self:addParticle(wx, self.y + self.h * (0.3 + love.math.random() * 0.6),
      -dir * (60 + love.math.random() * 80), -love.math.random() * 80,
      0.3, 2 + love.math.random(2), dustColor, 200)
  end
end

function Player:airJump()
  self:endDash()
  self.vy = -T.airJumpVel
  local ix = Input.axisX()
  if ix ~= 0 and sign(self.vx) ~= ix then
    self.vx = ix * T.runSpeed * 0.8 -- instant air turn
  end
  self.airJumps = self.airJumps - 1
  self.jumpBuffer = 0
  self.canCutJump = true
  self:squash(0.75, 1.3)
  self:ring(self.x + self.w / 2, self.y + self.h, 10, 140, jumpColor)
end

function Player:startDash(ix, iy)
  local dx, dy = ix, iy
  if dx == 0 and dy == 0 then dx = self.facing end
  if self.grounded and dy > 0 then dy = 0 end -- down-dash on the ground: go sideways
  if dx == 0 and dy == 0 then dx = self.facing end
  local len = math.sqrt(dx * dx + dy * dy)
  dx, dy = dx / len, dy / len

  self.dashDirX, self.dashDirY = dx, dy
  self.dashTimer = T.dashTime
  self.dashCooldown = T.dashCooldown
  self.canDash = false
  self.canCutJump = false
  self.wallJumpLock = 0
  self.vx, self.vy = dx * T.dashSpeed, dy * T.dashSpeed
  if dx ~= 0 then self.facing = sign(dx) end
  if math.abs(dx) >= math.abs(dy) then self:squash(1.4, 0.7) else self:squash(0.7, 1.4) end
  self.shake = 0.1
  self.ghostTimer = 0
  self:ring(self.x + self.w / 2, self.y + self.h / 2, 8, 120, dashColor)
end

function Player:endDash()
  if self.dashTimer <= 0 then return end
  self.dashTimer = 0
  self.vx = self.dashDirX * math.max(T.dashEndSpeed, T.runSpeed * math.abs(self.dashDirX))
  self.vy = self.dashDirY * T.dashEndSpeed
  if self.vy < 0 then self.vy = self.vy * 0.8 end
end

---------------------------------------------------------------- update

function Player:update(solids, dt)
  local ix, iy = Input.axisX(), Input.axisY()

  -- timers
  self.coyote = math.max(self.coyote - dt, 0)
  self.jumpBuffer = math.max(self.jumpBuffer - dt, 0)
  self.wallCoyote = math.max(self.wallCoyote - dt, 0)
  self.wallJumpLock = math.max(self.wallJumpLock - dt, 0)
  self.dashCooldown = math.max(self.dashCooldown - dt, 0)
  self.shake = math.max(self.shake - dt, 0)
  self.flash = math.max(self.flash - dt, 0)
  if Input.pressed("jump") then self.jumpBuffer = T.jumpBuffer end

  -- senses
  local wasGrounded = self.grounded
  self.grounded = self.vy >= 0 and self:solidAt(solids, self.x, self.y + 1) ~= nil
  self.wallDir = 0
  if not self.grounded then
    if self:solidAt(solids, self.x + 1, self.y) then self.wallDir = 1
    elseif self:solidAt(solids, self.x - 1, self.y) then self.wallDir = -1 end
  end

  -- refills
  local hadDash = self.canDash
  if self.grounded then
    self.coyote = T.coyoteTime
    self.airJumps = T.airJumps
    if self.dashTimer <= 0 then self.canDash = true end
  end
  if self.wallDir ~= 0 then
    self.wallCoyote = T.wallCoyoteTime
    self.lastWallDir = self.wallDir
    self.airJumps = T.airJumps
    if self.dashTimer <= 0 then self.canDash = true end
  end
  if self.canDash and not hadDash then self.flash = 0.12 end

  -- dash
  if Input.pressed("dash") and self.canDash and self.dashCooldown <= 0 then
    self:startDash(ix, iy)
  end

  -- jump (also cancels a dash)
  if self.jumpBuffer > 0 then
    if self.coyote > 0 then self:groundJump()
    elseif self.wallCoyote > 0 then self:wallJump(self.lastWallDir)
    elseif self.airJumps > 0 and Input.pressed("jump") then self:airJump()
    end
  end

  -- short hop: releasing jump early cuts the rise
  if self.canCutJump and not Input.down("jump") and self.vy < 0 then
    self.vy = self.vy * T.jumpCut
    self.canCutJump = false
  end
  if self.vy >= 0 then self.canCutJump = false end

  self.wallSliding = false
  if self.dashTimer > 0 then
    self.dashTimer = self.dashTimer - dt
    self.vx, self.vy = self.dashDirX * T.dashSpeed, self.dashDirY * T.dashSpeed
    self.ghostTimer = self.ghostTimer - dt
    if self.ghostTimer <= 0 then
      self.ghostTimer = 0.025
      table.insert(self.ghosts, {
        x = self.x, y = self.y, frame = self.anim.position, facing = self.facing, life = 0.22, maxLife = 0.22,
      })
    end
    if self.dashTimer <= 0 then self.dashTimer = 0.0001 self:endDash() end
  else
    -- horizontal control
    local target = ix * T.runSpeed
    local accel
    if self.grounded then accel = (ix ~= 0) and T.runAccel or T.runDecel
    else accel = (ix ~= 0) and T.airAccel or T.airDecel end
    if ix ~= 0 and self.vx ~= 0 and sign(self.vx) ~= ix then accel = accel * T.turnMult end
    if math.abs(self.vx) > T.runSpeed and (ix == sign(self.vx) or not self.grounded) then
      accel = T.overspeedDecel
    end
    if self.wallJumpLock > 0 then
      accel = accel * (1 - self.wallJumpLock / T.wallJumpLock)
    end
    self.vx = approach(self.vx, target, accel * dt)
    if ix ~= 0 and self.wallJumpLock <= 0 then self.facing = ix end

    -- gravity
    local g = T.gravity
    if self.vy > 0 then g = T.fallGravity
    elseif Input.down("jump") and math.abs(self.vy) < T.apexThreshold then g = g * T.apexMult end
    self.vy = self.vy + g * dt

    local maxFall = (iy > 0) and T.fastFall or T.maxFall
    if self.wallDir ~= 0 and ix == self.wallDir and self.vy > 0 then
      self.wallSliding = true
      maxFall = T.wallSlideSpeed
      self.facing = self.wallDir
      if self.vy > maxFall then self.vy = approach(self.vy, maxFall, 5000 * dt) end
    else
      self.vy = math.min(self.vy, maxFall)
    end
  end

  -- integrate in small steps so fast dashes never tunnel
  local fallSpeed = self.vy
  local dist = math.max(math.abs(self.vx), math.abs(self.vy)) * dt
  local steps = math.max(1, math.ceil(dist / 4))
  local hitX, hitY = false, false
  for _ = 1, steps do
    if not hitX and self:moveX(solids, self.vx * dt / steps) then hitX = true end
    if not hitY and self:moveY(solids, self.vy * dt / steps) then hitY = true end
  end
  if hitX then
    if self.dashTimer > 0 and self.dashDirY == 0 then self.dashTimer = 0.0001 self:endDash() end
    self.vx = 0
  end
  if hitY then
    if self.vy > 0 and not wasGrounded then
      -- landing: squash harder the faster we fell
      local k = math.min(fallSpeed / T.maxFall, 1)
      self:squash(1 + 0.35 * k, 1 - 0.3 * k)
      if k > 0.3 then self:dust(self.x + self.w / 2, self.y + self.h, math.floor(4 + 6 * k), 220, 40) end
    end
    if self.dashTimer > 0 and self.dashDirX == 0 then self.dashTimer = 0.0001 self:endDash() end
    self.vy = 0
  end

  -- ambient dust while running fast or wall sliding
  self.dustTimer = self.dustTimer - dt
  if self.dustTimer <= 0 then
    if self.wallSliding then
      local wx = self.wallDir > 0 and self.x + self.w or self.x
      self:addParticle(wx, self.y + self.h * 0.4, -self.wallDir * 20, -30, 0.3, 2, dustColor, 0)
      self.dustTimer = 0.05
    elseif self.grounded and math.abs(self.vx) > T.runSpeed * 0.9 and ix ~= 0 and sign(self.vx) ~= ix then
      self:dust(self.x + self.w / 2, self.y + self.h, 2, 80, 30) -- skid
      self.dustTimer = 0.04
    end
  end

  -- squash & stretch springs back
  local k = math.min(1, 14 * dt)
  self.scaleX = self.scaleX + (1 - self.scaleX) * k
  self.scaleY = self.scaleY + (1 - self.scaleY) * k

  -- animation
  if self.grounded and math.abs(self.vx) > 10 then
    self.anim:update(dt * math.max(0.5, math.abs(self.vx) / T.runSpeed))
  elseif self.grounded then
    self.anim:gotoFrame(6)
  else
    self.anim:gotoFrame(self.vy < 0 and 3 or 2)
  end

  for i = #self.particles, 1, -1 do
    local p = self.particles[i]
    p.life = p.life - dt
    if p.life <= 0 then table.remove(self.particles, i)
    else
      p.vy = p.vy + p.gravity * dt
      p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
    end
  end
  for i = #self.ghosts, 1, -1 do
    local g = self.ghosts[i]
    g.life = g.life - dt
    if g.life <= 0 then table.remove(self.ghosts, i) end
  end

  if self.y > 640 + 100 then self:respawn() end
end

-- camera offset for screen shake
function Player:getShake()
  if self.shake <= 0 then return 0, 0 end
  local m = 4 * self.shake / 0.1
  return (love.math.random() - 0.5) * m, (love.math.random() - 0.5) * m
end

---------------------------------------------------------------- draw

local spriteScale = 1.5
local originX, originY = 13.5, 32 -- bottom centre of the character in the sprite frame

function Player:drawFrame(frame, x, y, facing, sx, sy)
  love.graphics.draw(self.sprite, self.anim.frames[frame],
    x + self.w / 2, y + self.h, 0,
    facing * spriteScale * sx, spriteScale * sy, originX, originY)
end

function Player:draw()
  for _, g in ipairs(self.ghosts) do
    love.graphics.setColor(dashColor[1], dashColor[2], dashColor[3], 0.5 * g.life / g.maxLife)
    self:drawFrame(g.frame, g.x, g.y, g.facing, 1, 1)
  end

  for _, p in ipairs(self.particles) do
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.life / p.maxLife)
    love.graphics.rectangle("fill", math.floor(p.x), math.floor(p.y), p.size, p.size)
  end

  -- tint shows the dash state: blue when the dash is spent, white flash on refill
  if self.canDash then love.graphics.setColor(1, 1, 1) else love.graphics.setColor(0.6, 0.75, 1) end
  self:drawFrame(self.anim.position, self.x, self.y, self.facing, self.scaleX, self.scaleY)
  if self.flash > 0 then
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, self.flash / 0.12)
    self:drawFrame(self.anim.position, self.x, self.y, self.facing, self.scaleX, self.scaleY)
    love.graphics.setBlendMode("alpha")
  end

  if self.showHitbox then
    love.graphics.setColor(1, 0, 0)
    love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  end
  love.graphics.setColor(1, 1, 1)
end

return Player

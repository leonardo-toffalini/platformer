local Object = require("libs.classic")
local anim8 = require("libs.anim8")
local Undertow = require("libs.undertow")
local Input = require("libs.input")
local Sound = require("libs.sound")

local Player = Object:extend()

-- All distances are in screen pixels, times in seconds.
-- Everything that shapes how the movement feels lives in this table.
local T = {
  -- running
  runSpeed = 260,
  runAccel = 2600,       -- ground, holding a direction
  runDecel = 3400,       -- ground, no input
  airAccel = 1900,
  airDecel = 1800,       -- in the air, no input: stops a run or jump soon, to land where one wants
  driftDecel = 900,      -- the same for speed it was given (a wall jump, a dash, a dive, a flip, a hurt), until it is steered or lands
  turnMult = 1.8,        -- extra accel when reversing direction
  overspeedDecel = 500,  -- bleeds off speed above runSpeed (after dash-jumps)

  -- gravity
  gravity = 2300,        -- while rising
  fallGravity = 3600,    -- while falling: snappier arcs
  apexThreshold = 70,    -- |vy| below this counts as the top of the jump
  apexMult = 0.5,        -- gravity multiplier at the apex while jump is held
  apexSteer = 1.5,       -- airAccel multiplier there: a last correction before coming down. No faster than runSpeed
  maxFall = 680,
  fastFall = 900,        -- holding down in the air

  -- under water, in the pool of the snail's shop (libs/shop.lua)
  swimGravity = 0.3,     -- of the above
  swimFall = 95,         -- how fast it sinks
  swimSpeed = 0.6,       -- of runSpeed
  strokeVel = 330,       -- up, with every jump
  shallow = 34,          -- its feet no deeper than this: it jumps out as from the ground

  -- jumping
  jumpVel = 720,         -- ~110 px full jump
  airJumpVel = 620,      -- double jump
  airJumps = 1,
  jumpCut = 0.45,        -- vy multiplier when jump is released early
  coyoteTime = 0.1,      -- jump still allowed this long after leaving a ledge
  jumpBuffer = 0.12,     -- jump pressed this early before landing still counts
  landSave = 0.08,       -- with a double jump left: pressed this early it waits for the landing, and the double jump is kept

  -- walls
  wallSlideSpeed = 150,
  gripSpeed = 80,        -- with Stilt's light (libs/stilt.lua)
  wallJumpX = 330,       -- push away from the wall
  wallClimbX = 190,      -- smaller push when holding toward the wall, to scale a single wall
  wallJumpVel = 680,
  wallJumpLock = 0.16,   -- input toward the wall is faded back in over this time
  wallCoyoteTime = 0.09,

  -- dashing
  dashSpeed = 760,
  dashTime = 0.14,       -- ~105 px
  dashCooldown = 0.22,
  keenCooldown = 0.08,   -- with Cleave's light (libs/cleave.lua)
  dashEndSpeed = 300,    -- speed kept along the dash direction when it ends
  dashJumpCarry = 0.72,  -- fraction of dash speed kept when jumping out of a ground dash

  landSoft = 60,         -- falls shorter than this many px sound like a small hop
  landHard = 240,        -- and longer than this, more than a double jump, like a long fall
  landTime = 0.16,       -- the landing crouch shows this long; moving or jumping cuts it short

  -- corrections
  cornerNudge = 8,       -- head bumps on ledge corners slide around them
  stepUp = 8,            -- dashes/runs into a ledge this low pop onto it

  -- tongue
  -- pressing attack pokes at once; holding it puffs the throat up, and letting go then swipes
  pokeCooldown = 0.2,    -- after the poke ends: a mistimed poke costs time, so mashing attack doesn't pay
  quickCooldown = 0.12,  -- with Latch's light (libs/latch.lua)
  swallowCooldown = 0.3, -- instead, after one that finished off a mob: the frog swallows it
  sharpEvery = 5,        -- with Briar's light (libs/briar.lua) every so many pokes that hit, one counts twice
  pokePad = 8,           -- the poke hits this far around the drawn tongue, so near misses count
  longPad = 16,          -- pokePad with Withy's light (libs/withy.lua)
  hoardEvery = 10,       -- with Snarl's light (libs/snarl.lua) every so many mobs finished off give a firefly back
  gulpCooldown = 0.12,   -- swallowCooldown with Eddy's light (libs/eddy.lua)
  swiftTime = 0.6,       -- with Fleet's light (libs/fleet.lua) the first poke this soon after a dash began counts twice
  encoreTime = 4,        -- with Dirge's light (libs/dirge.lua) pokes count twice for so long after a hurt
  attackBuffer = 0.45,   -- attack pressed while the tongue is busy waits up to this long for it: longer than any poke, its rest and a flip
  aimLate = 0.05,        -- a poke forward still turns to a direction pressed this soon after attack, unless it has hit
  chargeTime = 0.2,      -- hold this long to ready a swipe
  swipeCooldown = 0.35,  -- after a swipe ends, before the next can be ready (pokes still work)
  hitHop = 260,          -- a tongue hit in the air gives a little lift (and refills dash + double jump)
  recoilSpeed = 120,     -- on the ground, a hit straight ahead pushes the frog back this fast...
  recoilTime = 0.07,     -- ...for this long: ~8 px, never off a ledge or into thorns. Then it runs on as before
  blockedPush = 240,     -- pushed back this fast by a shield that turned the tongue away
  pogoVel = 640,         -- a downward hit in the air bounces the frog off its target

  -- a poke aimed diagonally down throws the frog along with its tongue; what it hits it flips off, forwards
  diveSpeed = 420,       -- sideways and down alike; a faster fall stays as fast
  diveTime = 0.13,       -- ~55 px each way, over when the tongue starts home
  diveEndSpeed = 340,    -- speed kept sideways after a dive that hit nothing
  flipCarry = 110,       -- drifts on over what it hit; steering counts at once
  flipRest = 0.1,        -- the flip lasts this much longer than the cooldown, and the next poke is ready as it ends

  -- getting hurt
  hurtKnockX = 300,
  hurtKnockY = 430,
  hurtStun = 0.22,       -- no control for this long after a hit
  invulnTime = 1.1,      -- blinking, can't be hurt again
  warmTime = 1.6,        -- with Rime's light (libs/rime.lua)
  steadyStun = 0.1,      -- hurtStun with Molt's light (libs/molt.lua)

  -- health: fireflies in the HUD. Each enemy touch or thorn/water fall costs one
  startHealth = 3,
  maxHealth = 5,         -- the most extra-health pickups can raise it to
}

-- the small gifts of optional bosses: they go along into the next level (main.lua)
Player.GIFTS = { quick = true, warm = true, sharp = true, farsight = true, steady = true, grip = true, long = true, hoard = true, gulp = true, encore = true, keen = true, swift = true }

local function sign(v) return v > 0 and 1 or (v < 0 and -1 or 0) end

local function approach(v, target, delta)
  if v < target then return math.min(v + delta, target) end
  return math.max(v - delta, target)
end

function Player:new(x, y)
  self.spawnX, self.spawnY = x, y
  self.w, self.h = 26, 28
  self.landed = 0 -- pokes that hit
  -- moves it has: doubleJump, wall, dash, swipe. The single jump and the poke are always there
  self.can = { doubleJump = true, wall = true, dash = true, swipe = true }

  -- frog sprites, drawn by tools/spriteGen
  self.sheet = love.graphics.newImage("sprites/player/frog.png")
  self.art = love.filesystem.load("sprites/player/frog.lua")()
  local art = self.art
  local g = anim8.newGrid(art.cellW, art.cellH, self.sheet:getWidth(), self.sheet:getHeight())
  local quads = g("1-" .. g.width, "1-" .. g.height)
  local function frames(first, count) return { unpack(quads, first, first + count - 1) } end
  local function hold(anim) anim:pauseAtEnd() end -- stay on the last frame instead of looping
  local function anim(name, durations, onEnd)
    local a = art.anims[name]
    return anim8.newAnimation(frames(a.first, a.frames), durations, onEnd)
  end
  self.anims = {
    idle = anim("idle", { 0.3, 0.12, 0.28, 0.12, 0.35, 0.15, 0.04, 0.08, 0.04, 0.12, 0.1 }),
    run = anim("run", { 0.025, 0.025, 0.03, 0.03, 0.04, 0.04, 0.04, 0.04,
      0.035, 0.035, 0.03, 0.03, 0.025, 0.025, 0.025, 0.025 }),
    rise = anim("rise", { 0.05, 0.04, 0.04, 0.04, 0.1 }, hold), -- legs fire straight, trail, then fold
    apex = anim("apex", { 0.04, 0.04, 0.09 }, hold),
    fall = anim("fall", { 0.03, 0.03, 0.03, 0.03, 0.055, 0.055, 0.055, 0.055 }, function(a) a:gotoFrame(5) end), -- opens once, then flutters
    land = anim("land", { 0.03, 0.03, 0.03, 0.03, 0.04 }, hold),
    wall = anim("wall", 0.06),
    dead = anim("dead", 1),
  }
  for _, name in ipairs({ "dash", "dashUpForward", "dashUp", "dashDownForward", "dashDown" }) do
    self.anims[name] = anim(name, { 0.018, 0.025, 0.05, 0.05 }, hold) -- coil, snap straight
  end
  self.anims.flip = anim("flip", 1) -- its picture is picked by how much of the flip is left
  self.anims.flip:pause()
  -- tongue attacks in five directions, mirrored for left
  local times = { swipe = { 0.04, 0.04, 0.035, 0.035, 0.06, 0.05, 0.04 }, poke = { 0.02, 0.05, 0.03, 0.02 } }
  for kind, durations in pairs(times) do
    for dir, at in pairs(art[kind]) do
      -- downward pokes stay out longer, so bouncing off things isn't a matter of perfect timing
      if kind == "poke" then durations[2] = dir:find("^down") and 0.11 or 0.05 end
      self.anims[kind .. "_" .. dir] = anim8.newAnimation(frames(at.first, #durations), durations, function(a)
        a:pauseAtEnd() -- hold the last frame, don't wrap to 1
        self.attacking = false
        Sound.play(kind .. "Home")
        if kind == "swipe" then self.swipeCooldown = T.swipeCooldown
        else self:restTongue() end
      end)
    end
  end
  self.puffQuad = love.graphics.newQuad(0, 0, art.cellW, art.cellH, self.sheet:getDimensions())
  self.animName = "idle"
  self.anim = self.anims.idle
  self.flankShader = love.graphics.newShader([[
    extern number spent;
    vec4 effect(vec4 color, Image tex, vec2 tc, vec2 sc) {
      vec4 p = Texel(tex, tc);
      // the blue flanks fade to grey while the dash is used up
      if (spent > 0.5 && p.b > p.r + 0.25 && p.b > p.g + 0.2) {
        p.rgb = vec3(0.5, 0.5, 0.55) * (p.b + 0.1);
      }
      return p * color;
    }
  ]])

  self.particles = {}
  self.ghosts = {}
  self.showHitbox = false
  self.swipeId = 0 -- never reset: thorns remember the last attack that hit them
  self.damage = 1 -- what a poke takes off a mob's health; a swipe takes twice that. Upgrades raise it
  self.maxHp = T.startHealth -- kept across respawns: only shrines and death refill it
  self.hp = self.maxHp
  Sound.prepareFrog()
  self:respawn()
end

function Player:respawn()
  self.x, self.y = self.spawnX, self.spawnY
  self.vx, self.vy = 0, 0
  self.facing = 1
  self.grounded = true
  self.coyote, self.jumpBuffer = 0, 0
  self.jumpWaits = false -- a press that waits for the landing (landSave)
  self.drifting = false  -- carried by speed it was given, not by running (driftDecel)
  self.airJumps = T.airJumps
  self.canDash = true
  self.dashTimer, self.dashCooldown = 0, 0
  self.dashDirX, self.dashDirY = 0, 0
  self.ghostTimer = 0
  self.wallDir, self.lastWallDir = 0, 0
  self.wallCoyote, self.wallJumpLock = 0, 0
  self.wallSliding = false
  self.canCutJump = false
  self.shake = 0
  self.flash = 0
  self.dustTimer = 0
  self.landTimer, self.lastVy = 0, 0
  self.fellFrom = self.y  -- the top of the fall under way
  self.attacking = false
  self.attackDir = "forward"
  self.attackKind = "poke"
  self.attackBuffer, self.pokeCooldown, self.swipeCooldown = 0, 0, 0
  self.dive = 0           -- how much is left of a diagonal poke's dive
  self.aiming = 0         -- how much longer the poke under way can still be turned
  self.recoil, self.recoilFrom = 0, nil -- how much is left of the push back from a hit, and how fast the frog ran before it: nil when there is none
  self.flip, self.flipTime, self.flipNext = 0, 1, false -- the same of the flip, how long all of it is, and whether one is due
  self.charge = nil       -- how long attack has been held, nil when it isn't
  self.swipeReady = false -- throat puffed up: letting go swipes
  self.sinceHurt = 0
  self.sinceDash = 99
  self.stun, self.invuln = 0, 0
  self.dropTimer = 0
end

-- loses one health; returns true when that was the last
function Player:loseHealth()
  if self.unhurt then return false end -- the debug panel's
  self.hp = math.max(self.hp - 1, 0)
  return self.hp == 0
end

-- from now on the frog has exactly these moves
function Player:setAbilities(list)
  self.can = {}
  for _, name in ipairs(list) do self.can[name] = true end
end

function Player:restoreHealth() self.hp = self.maxHp end

-- an extra-health pickup: one more slot, up to T.maxHealth, and it comes filled
function Player:addMaxHealth()
  if self.maxHp < T.maxHealth then self.maxHp, self.hp = self.maxHp + 1, self.hp + 1 end
end

-- moves the frog and everything trailing it, when it walks into the next pane
function Player:shift(dx, dy)
  self.x, self.y, self.fellFrom = self.x + dx, self.y + dy, self.fellFrom + dy
  for _, p in ipairs(self.particles) do p.x, p.y = p.x + dx, p.y + dy end
  for _, g in ipairs(self.ghosts) do g.x, g.y = g.x + dx, g.y + dy end
end

-- puts the frog back down at x, y (feet), facing the same way, after falling into thorns or water
function Player:placeAt(x, y)
  local facing = self.facing
  self.spawnX, self.spawnY = x - self.w / 2, y - self.h
  self:respawn()
  self.facing = facing
  self.particles, self.ghosts = {}, {}
end

---------------------------------------------------------------- collisions

local function overlaps(x, y, w, h, s)
  return x + w > s.x and x < s.x + s.w and y + h > s.y and y < s.y + s.h
end

-- One-way logs (s.oneway) only catch the frog from above: they count only when it moves down and its
-- feet are at or above the log's top now and would go below it. Down + jump drops through them.
-- Sideways and upward moves ignore them, or feet a hair into a log while rising would snap the frog.
function Player:solidAt(solids, x, y)
  for _, s in ipairs(solids) do
    if overlaps(x, y, self.w, self.h, s) then
      if not s.oneway then return s end
      if self.dropTimer <= 0 and y > self.y and self.y + self.h <= s.y + 0.5 and y + self.h > s.y then return s end
    end
  end
  return nil
end

-- a wall to cling to: not the invisible walls above a pane with an open top
function Player:clingAt(solids, x)
  for _, s in ipairs(solids) do
    if not s.oneway and not s.slick and overlaps(x, self.y, self.w, self.h, s) then return true end
  end
  return false
end

-- whether it comes down on something within so many seconds, going on as it does. Not if anything that hurts is in the way: then a
-- jump can't wait. self.danger(x, y, w, h), if the game gives one, tells that
function Player:aboutToLand(solids, seconds)
  if self.vy <= 0 or self.dashTimer > 0 then return false end
  local x, y, vy, dt = self.x, self.y, self.vy, 1 / 120
  for _ = 1, math.floor(seconds / dt + 0.5) do
    vy = math.min(vy + T.fallGravity * dt, math.max(T.maxFall, self.vy))
    local nx, ny = x + self.vx * dt, y + vy * dt
    if self:solidAt(solids, nx, y) then nx = x end -- a wall beside it is no ground
    if self.danger and self.danger(nx, ny, self.w, self.h) then return false end
    local ground = self:solidAt(solids, nx, ny)
    if ground then return true end
    x, y = nx, ny
  end
  return false
end

-- standing only on one-way logs (so down + jump can drop through)
function Player:onOneWayOnly(solids)
  local any = false
  for _, s in ipairs(solids) do
    if overlaps(self.x, self.y + 1, self.w, self.h, s) then
      if not s.oneway then return false end
      any = true
    end
  end
  return any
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

local dustColor = { 0.55, 0.5, 0.38 }
local dashColor = { 0.55, 0.95, 0.75 }
local bubbleColor = { 0.7, 0.95, 0.85 }
local jumpColor = { 0.75, 0.95, 0.65 }
local hurtColor = { 1, 0.45, 0.35 }
local hitColor = { 0.95, 1, 0.55 }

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

---------------------------------------------------------------- actions

-- up through the water, as often as it likes
function Player:stroke()
  Sound.play("jump", 0.8)
  self:endDash()
  self.vy = -T.strokeVel
  self.coyote, self.jumpBuffer = 0, 0
  self.grounded, self.canCutJump = false, false
  for i = -1, 1 do self:addParticle(self.x + self.w / 2 + i * 7, self.y + self.h - 4, i * 12, -34 - 10 * math.abs(i), 0.5, 2, bubbleColor, 0) end
end

function Player:groundJump()
  Sound.play("jump")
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
  self:dust(self.x + self.w / 2, self.y + self.h, 6, 160, 60)
end

-- thrown up by what it landed on (libs/obstacle.lua): always the full height, and the double jump and dash are back
function Player:spring(v)
  Sound.play("jump")
  self:endDash()
  self.vy = -v
  self.grounded, self.canCutJump = false, false
  self.coyote, self.jumpBuffer = 0, 0
  self.airJumps, self.canDash = T.airJumps, true
  self:dust(self.x + self.w / 2, self.y + self.h, 6, 160, 60)
end

function Player:wallJump(dir)
  Sound.play("jump")
  self:endDash()
  local climbing = Input.axisX() == dir
  self.vx = -dir * (climbing and T.wallClimbX or T.wallJumpX)
  self.vy = -T.wallJumpVel
  self.facing = -dir
  self.wallJumpLock = climbing and T.wallJumpLock * 0.7 or T.wallJumpLock
  self.drifting = true
  self.wallCoyote, self.jumpBuffer = 0, 0
  self.canCutJump = true
  local wx = dir > 0 and self.x + self.w or self.x
  for _ = 1, 6 do
    self:addParticle(wx, self.y + self.h * (0.3 + love.math.random() * 0.6),
      -dir * (60 + love.math.random() * 80), -love.math.random() * 80,
      0.3, 2 + love.math.random(2), dustColor, 200)
  end
end

function Player:airJump()
  Sound.play("airJump")
  self:endDash()
  self.vy = -T.airJumpVel
  local ix = Input.axisX()
  if ix ~= 0 and sign(self.vx) ~= ix then
    self.vx = ix * T.runSpeed * 0.8 -- instant air turn
  end
  self.airJumps = self.airJumps - 1
  self.jumpBuffer = 0
  self.canCutJump = true
  self:ring(self.x + self.w / 2, self.y + self.h, 10, 140, jumpColor)
end

function Player:startDash(ix, iy)
  Sound.play("dash")
  local dx, dy = ix, iy
  if dx == 0 and dy == 0 then dx = self.facing end
  if self.grounded and dy > 0 then dy = 0 end -- down-dash on the ground: go sideways
  if dx == 0 and dy == 0 then dx = self.facing end
  local len = math.sqrt(dx * dx + dy * dy)
  dx, dy = dx / len, dy / len

  self.dive, self.flip = 0, 0
  self.dashDirX, self.dashDirY = dx, dy
  self.dashTimer = T.dashTime
  self.sinceDash = 0
  self.dashCooldown = self.can.keen and T.keenCooldown or T.dashCooldown
  self.canDash = false
  self.canCutJump = false
  self.wallJumpLock = 0
  self.vx, self.vy = dx * T.dashSpeed, dy * T.dashSpeed
  if dx ~= 0 then self.facing = sign(dx) end
  self.shake = 0.1
  self.ghostTimer = 0
  self:ring(self.x + self.w / 2, self.y + self.h / 2, 8, 120, dashColor)
end

function Player:endDash()
  self.dive, self.flip = 0, 0 -- whatever ends a dash ends these too
  if self.dashTimer <= 0 then return end
  self.dashTimer = 0
  self.vx = self.dashDirX * math.max(T.dashEndSpeed, T.runSpeed * math.abs(self.dashDirX))
  self.drifting = true
  self.vy = self.dashDirY * T.dashEndSpeed
  if self.vy < 0 then self.vy = self.vy * 0.8 end
end

---------------------------------------------------------------- combat

-- touched an enemy: knocked away from it, briefly stunned, then invulnerable for a while.
-- Returns true if it hurt (health is taken by the caller)
function Player:hurt(fromX)
  if self.invuln > 0 or self.unhurt then return false end
  Sound.play("hurt")
  local away = (self.x + self.w / 2 >= fromX) and 1 or -1
  if self.dashTimer > 0 then self.dashTimer = 0 end
  self.attacking = false
  self.attackBuffer, self.aiming, self.recoilFrom = 0, 0, nil
  self.dive, self.flip = 0, 0
  self.charge, self.swipeReady = nil, false
  self.vx, self.vy = away * T.hurtKnockX, -T.hurtKnockY
  self.drifting = true
  self.facing = -away
  self.canCutJump = false
  self.stun, self.invuln = self.can.steady and T.steadyStun or T.hurtStun, self.can.warm and T.warmTime or T.invulnTime
  self.shake = 0.14
  self:ring(self.x + self.w / 2, self.y + self.h / 2, 10, 160, hurtColor)
  return true
end

-- a tongue attack, aimed with the direction held: 8 ways, downward only in the air
function Player:startAttack(kind, ix, iy)
  Sound.play(kind)
  self.attacking, self.attackKind, self.swallowing = true, kind, false
  self.swipeId = self.swipeId + 1
  self.attackBuffer = 0
  self.flip = 0
  local a = self:aim(ix, iy)
  a:gotoFrame(1)
  a:resume()
  self.aiming = kind == "poke" and self.attackDir == "forward" and not self.wallSliding and T.aimLate or 0
end

-- points the attack under way; returns its pictures
function Player:aim(ix, iy)
  local dirY = iy
  if dirY > 0 and self.grounded then dirY = 0 end
  if ix ~= 0 then self.facing = ix end
  -- clinging to a wall: attack away from it
  if self.wallSliding then self.facing = -self.wallDir end
  if dirY < 0 then self.attackDir = (ix ~= 0) and "upForward" or "up"
  elseif dirY > 0 then self.attackDir = (ix ~= 0) and "downForward" or "down"
  else self.attackDir = "forward" end
  if self.attackKind == "poke" and self.attackDir == "downForward" and self.dashTimer <= 0 then self:startDive() end
  return self.anims[self.attackKind .. "_" .. self.attackDir]
end

-- the direction came a moment after attack: the same poke goes on, that way
function Player:aimAgain(ix, iy)
  local old = self.anims[self.attackKind .. "_" .. self.attackDir]
  local position, timer = old.position, old.timer
  self.aiming = 0
  local a = self:aim(ix, iy)
  a:gotoFrame(position)
  a.timer = timer
  a:resume()
end

-- the frog goes after its tongue, diagonally down
function Player:startDive()
  self.dive = T.diveTime
  self.vx, self.vy = self.facing * T.diveSpeed, math.max(self.vy, T.diveSpeed)
  self.drifting = true
  self.canCutJump = false
  self.wallJumpLock, self.ghostTimer = 0, 0
end

-- a poke is over: how long until the next
function Player:restTongue()
  self.pokeCooldown = self.swallowing and (self.can.gulp and T.gulpCooldown or T.swallowCooldown) or self.can.quick and T.quickCooldown or T.pokeCooldown
  self.swallowing = false
end

-- a diagonal poke hit: its tongue snaps home and the frog turns over once, for as long as it can't poke
function Player:startFlip()
  self.attacking, self.flipNext = false, false
  self:restTongue()
  self.pokeCooldown = self.pokeCooldown + T.flipRest
  self.flip, self.flipTime = self.pokeCooldown, self.pokeCooldown
  Sound.play("pokeHome")
end

-- the tongue connected: refills dash and double jump. A downward hit in the air bounces the frog
-- off its target (a pogo); other hits in the air give a little lift.
-- bounced off thorns on a wall: pushed away from it (dir) like a wall jump, with the same moment before input
-- toward the wall counts again
function Player:kickOff(dir)
  self.vx = dir * T.wallJumpX
  self.wallJumpLock = T.wallJumpLock
  self.drifting = true
end

-- an attack turned away by a shield: shoved back from it
function Player:pushBack()
  self.dive, self.aiming, self.recoilFrom = 0, 0, nil
  self.vx = -self.facing * T.blockedPush
  self.wallJumpLock = T.wallJumpLock
  self.drifting = true
end

-- the attack under way finished off a mob: a poke swallows it, and the next poke waits longer
function Player:killed()
  self.swallowing = self.attackKind == "poke"
  if not (self.can and self.can.hoard) then return end
  self.hoarded = (self.hoarded or 0) + 1
  if self.hoarded >= T.hoardEvery and self.hp < self.maxHp then self.hoarded, self.hp = 0, self.hp + 1 self:gulp() end
end

-- how much health the attack under way takes off a mob
function Player:attackDamage()
  local sharp = self.can and self.can.sharp and self.attackKind == "poke" and self.landed % T.sharpEvery == T.sharpEvery - 1
  local encore = self.can and self.can.encore and (self.sinceHurt or 99) < T.encoreTime
  local swift = self.can and self.can.swift and (self.sinceDash or 99) < T.swiftTime
  return self.damage * ((self.attackKind == "swipe" or sharp or encore or swift) and 2 or 1)
end

-- light: it hit something alive with a poke, whose light shows the hit instead of the ring (libs/undertow.lua)
function Player:tongueHit(x, y, light)
  self.hitSwipe = self.swipeId -- this attack hit something
  if self.attackKind == "poke" then self.landed = self.landed + 1 end
  self.sinceDash = 99
  self.canDash = true
  self.airJumps = T.airJumps
  self.flash = light and 0.03 or 0.12 -- fainter, or it would bleach the swollen tongue
  self.shake = math.max(self.shake, self.attackKind == "swipe" and 0.08 or 0.04)
  local down = self.attackDir == "down" or self.attackDir == "downForward"
  if down and not self.grounded then
    if self.dashTimer > 0 then self.dashTimer = 0 end
    self.vy = -T.pogoVel
    if self.attackDir == "downForward" and self.attackKind == "poke" then
      self.dive = 0
      self.vx = self.facing * T.flipCarry
      self.drifting = true
      self.flipNext = true -- once the game moves again: until then the tongue stays on what it hit
    end
    self.canCutJump = false
    self:dust(x, y, 6, 160, 80)
  elseif not self.grounded and self.vy > -T.hitHop then
    self.vy = -T.hitHop
  elseif self.grounded and self.attackDir == "forward" and not self.deep and self.dashTimer <= 0 then
    self.recoilFrom = self.recoilFrom or self.vx
    self.recoil = T.recoilTime
  end
  if not light then self:ring(x, y, 10, 200, hitColor) end
end

-- the push back from a hit, a step of it. False once it is over, or there is no safe ground behind
function Player:recoils(solids, dt)
  local dir = -self.facing
  local x = self.x + dir * T.recoilSpeed * dt
  local heel = dir > 0 and x + self.w - 1 or x
  local ground = false
  for _, s in ipairs(solids) do
    if overlaps(heel, self.y + self.h, 1, 2, s) then ground = true break end
  end
  if self.recoil <= 0 or self.vy < 0 or not self.grounded or not ground or self.danger and self.danger(x, self.y, self.w, self.h, true) then return false end
  self.recoil = self.recoil - dt
  self.vx = dir * T.recoilSpeed
  return true
end

-- where the mouth is, in world space (prey caught on the tongue is pulled here)
function Player:mouthPosition()
  local m = self.art[self.attackKind][self.attackDir].mouth
  return self.x + self.w / 2 + self.facing * m[1], self.y + self.h + m[2]
end

-- where the lips are whatever the frog is doing, roughly: what a poke took runs in there even after it has ended
function Player:lips()
  if self.attacking then return self:mouthPosition() end
  local x, y = 18, -25
  if (self.flip or 0) > 0 then x, y = 0, -17
  elseif not self.grounded then if self.vy < -150 then x, y = 13, -39 else x, y = 24, -23 end end
  return self.x + self.w / 2 + self.facing * x, self.y + self.h + y
end

-- the direction a poke points in, from the mouth: they all end 64 px from the body's middle (tools/spriteGen/frog.js)
local POKE = { forward = 0, upForward = -45, up = -68, downForward = 45, down = 90 }
function Player:pokeDirection()
  local a, m = math.rad(POKE[self.attackDir]), self.art.poke[self.attackDir].mouth
  local dx, dy = math.cos(a) * 64 - m[1], -14 + math.sin(a) * 64 - m[2]
  local d = math.sqrt(dx * dx + dy * dy)
  return self.facing * dx / d, dy / d
end

-- the light on a poke's tongue, over the lit scene. ox, oy: where the world is on screen
function Player:drawPokeLight(ox, oy)
  if not self.attacking or self.attackKind ~= "poke" then return end
  local a = self.anim
  local i = a.position
  local k = i - 1 + math.min(1, (a.timer - a.intervals[i]) / a.durations[i])
  local x, y = self:mouthPosition()
  local dx, dy = self:pokeDirection()
  Undertow.crests(x + ox, y + oy, dx, dy, k)
end

-- swallowed something: a happy throat bulge. sound: if it has one of its own
function Player:gulp(sound)
  Sound.play(sound or "gulp")
  local mx, my = self:mouthPosition()
  self:ring(mx, my, 6, 70, hitColor)
end

---------------------------------------------------------------- update

-- the dash pose for a direction (the game mirrors it for left)
local function dashAnim(dx, dy)
  if dy == 0 then return "dash" end
  return (dy < 0 and "dashUp" or "dashDown") .. (dx ~= 0 and "Forward" or "")
end

local HANDS_DOWN = 11 -- the frame of the run where the hands touch the ground; the feet follow

function Player:update(solids, dt)
  self.stun = math.max(self.stun - dt, 0)
  self.invuln = math.max(self.invuln - dt, 0)
  -- knocked back: no control for a moment
  local control = self.stun <= 0
  local ix, iy = Input.axisX(), Input.axisY()
  if not control then ix, iy = 0, 0 end
  local function pressed(action) return control and Input.pressed(action) end

  -- timers
  self.coyote = math.max(self.coyote - dt, 0)
  self.jumpBuffer = math.max(self.jumpBuffer - dt, 0)
  self.wallCoyote = math.max(self.wallCoyote - dt, 0)
  self.wallJumpLock = math.max(self.wallJumpLock - dt, 0)
  self.sinceHurt = (self.sinceHurt or 99) + dt
  self.sinceDash = (self.sinceDash or 99) + dt
  self.dashCooldown = math.max(self.dashCooldown - dt, 0)
  self.shake = math.max(self.shake - dt, 0)
  self.flash = math.max(self.flash - dt, 0)
  self.dropTimer = math.max(self.dropTimer - dt, 0)
  if pressed("jump") then self.jumpBuffer = T.jumpBuffer end
  -- down + jump on a log: drop through it
  if self.jumpBuffer > 0 and iy > 0 and self.grounded and self:onOneWayOnly(solids) then
    self.dropTimer = 0.2
    self.jumpBuffer, self.coyote = 0, 0
    self.y = self.y + 1
  end

  -- senses
  local wasGrounded = self.grounded
  self.grounded = self.vy >= 0 and self:solidAt(solids, self.x, self.y + 1) ~= nil
  self.wallDir = 0
  if not self.grounded and self.can.wall then
    if self:clingAt(solids, self.x + 1) then self.wallDir = 1
    elseif self:clingAt(solids, self.x - 1) then self.wallDir = -1 end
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
  if pressed("dash") and self.can.dash and self.canDash and self.dashCooldown <= 0 then
    self:startDash(ix, iy)
  end

  -- tongue attacks: getTongueHitbox() reports their reach; swipeId tells one attack from the next
  self.pokeCooldown = math.max(self.pokeCooldown - dt, 0)
  self.flip = math.max(self.flip - dt, 0)
  if self.flipNext then
    if self.attacking then self:startFlip() end
    self.flipNext = false
  end
  self.swipeCooldown = math.max(self.swipeCooldown - dt, 0)
  self.attackBuffer = math.max(self.attackBuffer - dt, 0)
  if pressed("attack") then
    self.attackBuffer = T.attackBuffer
    self.charge = 0
  elseif self.charge then
    if control and not Input.down("attack") then
      if self.swipeReady then self:startAttack("swipe", ix, iy) end
      self.charge, self.swipeReady = nil, false
    else
      self.charge = self.charge + dt
      if self.can.swipe and not self.swipeReady and self.charge >= T.chargeTime and self.swipeCooldown <= 0 and not self.attacking then
        self.swipeReady = true
        Sound.play("puff")
        local dir = self.wallSliding and -self.wallDir or self.facing
        self:ring(self.x + self.w / 2 + dir * 14, self.y + 4, 6, 60, hitColor)
      end
    end
  end
  self.aiming = math.max(self.aiming - dt, 0)
  if self.aiming > 0 and self.attacking and self.hitSwipe ~= self.swipeId
    and (ix == -self.facing or iy < 0 or iy > 0 and not self.grounded) then self:aimAgain(ix, iy) end
  if self.attackBuffer > 0 and not self.attacking and self.pokeCooldown <= 0 then self:startAttack("poke", ix, iy) end

  -- jump (also cancels a dash)
  if self.jumpBuffer > 0 then
    if self.deep and self.deep > T.shallow then self:stroke()
    elseif self.deep or self.coyote > 0 then self:groundJump()
    elseif self.wallCoyote > 0 then self:wallJump(self.lastWallDir)
    elseif self.can.doubleJump and self.airJumps > 0 then
      if pressed("jump") then self.jumpWaits = true
      elseif self.vy <= 0 or self.dashTimer > 0 then self.jumpWaits = false end -- something else came of it: a pogo, a hurt, a dash
      if self.jumpWaits and (iy > 0 or not self:aboutToLand(solids, math.min(T.landSave, self.jumpBuffer))) then
        self.jumpWaits = false
        self:airJump()
      end
    end
  end

  -- short hop: releasing jump early cuts the rise
  if self.canCutJump and not (control and Input.down("jump")) and self.vy < 0 then
    self.vy = self.vy * T.jumpCut
    self.canCutJump = false
  end
  if self.vy >= 0 then self.canCutJump = false end

  self.wallSliding = false
  local recoiling = self.recoilFrom ~= nil
  if recoiling and (self.dashTimer > 0 or self.dive > 0 or not self:recoils(solids, dt)) then
    if self.dashTimer <= 0 and self.dive <= 0 then self.vx = ix ~= 0 and ix == sign(self.recoilFrom) and self.recoilFrom or 0 end
    recoiling, self.recoilFrom = false, nil
  end
  if self.dashTimer > 0 then
    self.dashTimer = self.dashTimer - dt
    self.vx, self.vy = self.dashDirX * T.dashSpeed, self.dashDirY * T.dashSpeed
    self.ghostTimer = self.ghostTimer - dt
    if self.ghostTimer <= 0 then
      self.ghostTimer = 0.025
      table.insert(self.ghosts, {
        x = self.x, y = self.y, quad = self.anim.frames[self.anim.position],
        facing = self.facing, life = 0.22, maxLife = 0.22,
      })
    end
    if self.dashTimer <= 0 then self.dashTimer = 0.0001 self:endDash() end
  elseif self.dive > 0 then
    self.dive = self.dive - dt
    if self.dive <= 0 then self.dive, self.vx = 0, self.facing * T.diveEndSpeed end
  else
    -- horizontal control
    local target = ix * T.runSpeed * (self.deep and T.swimSpeed or 1)
    local accel
    if self.grounded then accel = (ix ~= 0) and T.runAccel or T.runDecel
    elseif ix ~= 0 then
      accel = T.airAccel
      if Input.down("jump") and math.abs(self.vy) < T.apexThreshold then accel = accel * T.apexSteer end
    else accel = self.drifting and T.driftDecel or T.airDecel end
    if self.grounded or ix ~= 0 and self.wallJumpLock <= 0 then self.drifting = false end
    if ix ~= 0 and self.vx ~= 0 and sign(self.vx) ~= ix then accel = accel * T.turnMult end
    if math.abs(self.vx) > T.runSpeed and (ix == sign(self.vx) or not self.grounded) then
      accel = T.overspeedDecel
    end
    if self.wallJumpLock > 0 then
      accel = accel * (1 - self.wallJumpLock / T.wallJumpLock)
    end
    if not recoiling then self.vx = approach(self.vx, target, accel * dt) end
    -- a tongue attack keeps its side until it ends, and so does a flip
    if ix ~= 0 and self.wallJumpLock <= 0 and not self.attacking and self.flip <= 0 then self.facing = ix end

    -- gravity
    local g = T.gravity
    if self.vy > 0 then g = T.fallGravity
    elseif Input.down("jump") and math.abs(self.vy) < T.apexThreshold then g = g * T.apexMult end
    if self.deep then g = g * T.swimGravity end
    self.vy = self.vy + g * dt

    local maxFall = (iy > 0) and T.fastFall or T.maxFall
    if self.deep then maxFall = math.max(T.swimFall * (iy > 0 and 1.6 or 1), self.vy - 6000 * dt) end -- the water stops a fall, but not at once
    if self.wallDir ~= 0 and ix == self.wallDir and self.vy > 0 then
      self.wallSliding, self.flip = true, 0
      Sound.hold("slide", 1)
      maxFall = self.can.grip and T.gripSpeed or T.wallSlideSpeed
      self.facing = self.wallDir
      if self.vy > maxFall then self.vy = approach(self.vy, maxFall, 5000 * dt) end
    else
      self.vy = math.min(self.vy, maxFall)
    end
  end

  -- integrate in small steps so fast dashes never tunnel
  local fallSpeed = self.vy
  -- wasGrounded too: a hair above the ground counts as grounded, a step before it lands
  if self.wallSliding then self.fellFrom = self.y - 5 -- comes down softly, but is heard
  elseif self.vy <= 0 or self.grounded and wasGrounded then self.fellFrom = self.y end
  local landed = false
  local dist = math.max(math.abs(self.vx), math.abs(self.vy)) * dt
  local steps = math.max(1, math.ceil(dist / 4))
  local hitX, hitY = false, false
  for _ = 1, steps do
    if not hitX and self:moveX(solids, self.vx * dt / steps) then hitX = true end
    if not hitY and self:moveY(solids, self.vy * dt / steps) then hitY = true end
  end
  if hitX then
    if self.dashTimer > 0 and self.dashDirY == 0 then self.dashTimer = 0.0001 self:endDash() end
    self.vx, self.dive = 0, 0
  end
  if hitY then
    landed = self.vy > 0
    if landed and self.dive > 0 then self.dive, self.vx = 0, self.facing * T.diveEndSpeed end -- slides on
    if landed then self.flip = 0 end
    if landed and not wasGrounded then
      local fell = self.y - self.fellFrom
      if fell > 4 then Sound.play(fell < T.landSoft and "landSoft" or fell < T.landHard and "land" or "landHard") end -- less is a log moving under it
      self.fellFrom = self.y -- heard once: this runs again on the next step
      -- a landing from high up shows, and throws up dust: more the faster it fell
      local k = math.min(fallSpeed / T.maxFall, 1)
      if k > 0.3 then self.landTimer = T.landTime end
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

  -- animation
  local name, speed = "idle", 1
  if self.attacking then name = self.attackKind .. "_" .. self.attackDir
  elseif self.dashTimer > 0 then name = dashAnim(self.dashDirX, self.dashDirY)
  elseif self.wallSliding then name = "wall"
  elseif self.flip > 0 then name = "flip"
  elseif not self.grounded and not landed then -- grounded only catches up on the next step
    if self.vy < -120 then name = "rise" elseif self.vy < 120 then name = "apex" else name = "fall" end
  elseif math.abs(self.vx) > 10 then
    name, speed = "run", math.max(0.5, math.abs(self.vx) / T.runSpeed)
  elseif self.landTimer > 0 then name = "land"
  end
  self.landTimer = self.grounded and math.max(self.landTimer - dt, 0) or self.landTimer
  -- a new jump in mid-air kicks the legs out again
  local kicked = name == "rise" and self.vy < self.lastVy - 200
  self.lastVy = self.vy
  if name ~= self.animName or kicked then
    self.animName = name
    self.anim = self.anims[name]
    if not self.attacking then
      self.anim:gotoFrame(1)
      if name ~= "flip" then self.anim:resume() end
    end
  end
  if name == "flip" then
    local n = self.art.anims.flip.frames
    self.anim:gotoFrame(math.min(n, 1 + math.floor(n * (1 - self.flip / self.flipTime))))
  end
  local was = self.anim.position
  self.anim:update(dt * speed)
  if name == "run" and was < HANDS_DOWN and self.anim.position >= HANDS_DOWN then Sound.play("step") end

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
end

-- camera offset for screen shake
function Player:getShake()
  if self.shake <= 0 then return 0, 0 end
  local m = 4 * self.shake / 0.1
  return (love.math.random() - 0.5) * m, (love.math.random() - 0.5) * m
end

---------------------------------------------------------------- draw

-- never scaled or turned: how it stretches off the ground and gives on landing is drawn (tools/spriteGen/frog.js)
function Player:drawFrame(quad, x, y, facing)
  love.graphics.draw(self.sheet, quad,
    math.floor(x + self.w / 2 + 0.5), math.floor(y + self.h + 0.5), 0,
    facing, 1, self.art.originX, self.art.originY)
end

-- world-space rectangle covered by the tongue this frame, or nil
function Player:getTongueHitbox()
  if not self.attacking then return nil end
  local box = self.art[self.attackKind][self.attackDir].boxes[self.anim.position]
  if not box then return nil end
  local cx, feet = self.x + self.w / 2, self.y + self.h
  local x = (self.facing > 0) and (cx + box[1]) or (cx - box[1] - box[3])
  local pad = self.attackKind == "poke" and (self.can.long and T.longPad or T.pokePad) or 0
  return x - pad, feet + box[2] - pad, box[3] + 2 * pad, box[4] + 2 * pad
end

function Player:draw()
  for _, g in ipairs(self.ghosts) do
    love.graphics.setColor(dashColor[1], dashColor[2], dashColor[3], 0.5 * g.life / g.maxLife)
    self:drawFrame(g.quad, g.x, g.y, g.facing)
  end

  for _, p in ipairs(self.particles) do
    love.graphics.setColor(p.color[1], p.color[2], p.color[3], p.life / p.maxLife)
    love.graphics.rectangle("fill", math.floor(p.x), math.floor(p.y), p.size, p.size)
  end

  -- blink while invulnerable after a hit
  local alpha = (self.invuln > 0 and math.floor(self.invuln * 16) % 2 == 1) and 0.3 or 1

  -- the flanks show the dash state: grey while it is used up, white flash on refill
  local quad = self.anim.frames[self.anim.position]
  if self.swipeReady and not self.attacking then
    -- a swipe is ready: the same frame with the throat puffed up
    local x, y, w, h = quad:getViewport()
    self.puffQuad:setViewport(x, y + self.art.puff * h, w, h)
    quad = self.puffQuad
  end
  love.graphics.setColor(1, 1, 1, alpha)
  love.graphics.setShader(self.flankShader)
  self.flankShader:send("spent", self.canDash and 0 or 1)
  self:drawFrame(quad, self.x, self.y, self.facing)
  love.graphics.setShader()
  if self.flash > 0 then
    love.graphics.setBlendMode("add")
    love.graphics.setColor(1, 1, 1, 0.8 * self.flash / 0.12)
    self:drawFrame(quad, self.x, self.y, self.facing)
    love.graphics.setBlendMode("alpha")
  end
  love.graphics.setColor(1, 1, 1)
end

-- dead: a limp frog turning over (angle: math.pi = belly up), lifted by lift pixels. Until it starts to turn it stays frozen as it was
function Player:drawDead(angle, lift)
  if angle == 0 then return self:drawFrame(self.anim.frames[self.anim.position], self.x, self.y, self.facing) end
  local over = self.anims.dead.frames
  self:drawFrame(over[math.max(1, math.min(#over, math.floor(angle / math.pi * #over + 0.5)))], self.x, self.y - lift, self.facing)
end

function Player:drawDebug()
  love.graphics.setColor(1, 0, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  local tx, ty, tw, th = self:getTongueHitbox()
  if tx then
    love.graphics.setColor(1, 0.4, 0.8)
    love.graphics.rectangle("line", tx, ty, tw, th)
  end
  love.graphics.setColor(1, 1, 1)
end

Player.T = T -- for libs/debugpanel.lua
return Player

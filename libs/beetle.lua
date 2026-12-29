local Object = require("libs.classic")
local anim8 = require("libs.anim8")
local Room = require("libs.room")
local Sound = require("libs.sound")

-- A glowing swamp beetle: crawls back and forth along its ledge, turning at walls, at edges and before
-- the side of the screen. When it sees the frog on its ledge (turning round first if it is close behind) it swings its wing cases up as a shield,
-- scrapes the ground (the warning) and charges in a straight line. The shield turns away anything from the front; its
-- back and top are soft. The shield keeps every blow it turns away: each lights one of its three spots, and with all three
-- lit it lifts the shield high (the warning) and gives them back in a wave of light, straight ahead, through whatever
-- else stands there. That leaves it dark and tired. (Not in the Hollow: plain, set in main.lua.) It skids to a stop at an edge, but a wall stuns it.
-- Touching it hurts the frog. It has 2 health: a hit that leaves some shoves it back and dazes it, and one that
-- takes the last knocks it off its feet, and it crawls back later. A poke takes 1 and a swipe 2 (Player:attackDamage).
local Beetle = Object:extend()

local T = {
  speed = 55,
  gravity = 2300,
  screenEdge = 18,     -- stays this far inside the screen, so all of it is always in view
  maxFall = 680,
  shove = 36,          -- a poke slides it back about this far, slowing to a stop...
  shoveMin = 4,
  shoveTo = 84,        -- ...but not past this far from the frog's middle: a swipe held from the same
                       -- press still reaches it
  shoveDecel = 950,
  health = 2,
  blows = 3,           -- the shield keeps this many...
  fullTime = 0.5,      -- ...lifts high...
  waveTime = 0.4,      -- ...and gives them back,
  waveFar = 108, waveHigh = 78, -- this far in front of its middle and this high
  spentTime = 1.8,
  seeFar = 230,        -- notices a frog this far in front of it...
  seeBehind = 150,     -- ...or this far behind it, and then turns round...
  turnTime = 0.25,     -- ...after stopping this long, its back still open
  seeHigh = 60,        -- ...with its feet at most this far above the beetle's
  raiseTime = 0.12,    -- swinging its wing cases up...
  scrapeTime = 0.6,    -- ...then scraping the ground, before it charges
  chargeSpeed = 250,   -- a little slower than the frog runs
  chargeTime = 1.3,    -- at most this long
  skidTime = 0.5,      -- stopped, still behind its shield
  stunTime = 2,        -- dazed after running into a wall...
  bounce = 130,        -- ...and knocked back off it at this speed
  waryTime = 1.2,      -- crawls at least this long before it charges again
  dazeTime = 1.5,      -- dazed, standing still, after a hit that did not knock it over
  knockVX = 390,       -- tumble away from the frog when hit
  knockVY = -520,
  spin = 9,            -- radians per second while tumbling
  respawnTime = 4,
  appearTime = 0.5,    -- fades back in, harmless, for this long
}

-- the sheet (tools/spriteGen): 1 art pixel is 1 screen pixel, twice the map's density
local CELL_W, CELL_H = 80, 60
local FOOT_X, FOOT_Y = 40, 54 -- the middle of the beetle, on the ground
local BODY_Y = 40             -- the middle of the body, which it turns over around when it is flung
-- the sheet of what rocks and tumbles: seven tilts of its dazed body, four pictures each, then once round in the air
local TURNS_H, TILTS, TILT, OVER, ROUND = 80, 7, 0.055, 28, 24
-- after those: its shield going up, and nodding as it stops short
local SHIELD, UP, NOD, NODS = 52, 7, 59, 4
local LOWER = 0.13            -- seconds that the shield takes to come down again, only as it is drawn: it is soft at once

local SWAY = 0.15             -- seconds per dazed frame
local SCRAPE = 0.075          -- seconds per frame of scraping its foot
local STRIDE = 0.05           -- seconds per charging frame

Beetle.HOLD = { ["give back"] = true }
local BLOWS = { full = true, ["give back"] = true } -- the modes drawn from the sheet of that power

local image, turns, turnQuads, crawlQuads, scrapeQuads, chargeQuads

function Beetle:new(x, y)
  if not image then
    image = love.graphics.newImage("sprites/enemies/beetle.png")
    local g = anim8.newGrid(CELL_W, CELL_H, image:getWidth(), image:getHeight())
    crawlQuads = g("1-8", 1)
    scrapeQuads = g("20-23", 1)
    chargeQuads = g("24-29", 1)
    turns, turnQuads = love.graphics.newImage("sprites/enemies/beetle-turns.png"), {}
    for i = 0, NOD + NODS - 1 do turnQuads[i] = love.graphics.newQuad(i % 8 * CELL_W, math.floor(i / 8) * TURNS_H, CELL_W, TURNS_H, turns:getDimensions()) end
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
  self.mode, self.timer, self.wary = "crawl", 0, 0
  self.turns = false
  -- mode: crawl, turn, raise, scrape, charge, skid
  self.rot = 0
  self.appear = T.appearTime
  self.daze, self.shove, self.lower = 0, 0, 0
  self.hp = T.health
  self.lit = 0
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

Beetle.solidAt = solidAt

-- what stops a step along its ledge: "wall", "edge" (of the ledge or the screen), or nil
function Beetle:ahead(solids, step)
  if solidAt(solids, self.x + step, self.y - 1, self.w, self.h) then return "wall" end
  local aheadX = step > 0 and self.x + self.w + step or self.x + step - 1
  if not solidAt(solids, aheadX, self.y + self.h + 1, 1, 2) or step < 0 and self.x + step < T.screenEdge
    or step > 0 and self.x + self.w + step > Room.paneW - T.screenEdge then return "edge" end
end

-- the frog is within far of it on the side dir, on its ledge or hopping over it, with nothing in between
function Beetle:sees(solids, player, dir, far)
  if not player then return false end
  local mid, feet = self.x + self.w / 2, self.y + self.h
  local gap = dir * (player.x + player.w / 2 - mid)
  local up = feet - (player.y + player.h)
  if gap < 0 or gap > far or up < -4 or up > T.seeHigh then return false end
  for d = 0, gap, 12 do
    local x = mid + dir * d
    if solidAt(solids, x, self.y, 1, self.h - 2) or not solidAt(solids, x, feet + 1, 1, 2) then return false end
  end
  return true
end

-- behind its raised wing cases, against a frog in front of it that isn't striking down from above
function Beetle:shields(player)
  if self.mode == "crawl" or self.mode == "turn" or self.daze > 0 then return false end
  local down = player.attackDir == "down" or player.attackDir == "downForward"
  return not down and self.dir * (player.x + player.w / 2 - self.x - self.w / 2) > 0
end

-- poked: shoved away from the frog. Swiped, or poked while dazed: knocked out and flung away. "blocked" off its shield
function Beetle:hit(player)
  if self.state ~= "crawl" then return false end
  if self:shields(player) then self:keep() return "blocked" end
  local fromX = player.x + player.w / 2
  self.mode, self.wary, self.turns = "crawl", 0, false
  local away = (self.x + self.w / 2 >= fromX) and 1 or -1
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then
    local gap = math.abs(self.x + self.w / 2 - fromX)
    local far = math.max(T.shoveMin, math.min(T.shove, T.shoveTo - gap))
    self.daze, self.shove = T.dazeTime, away * math.sqrt(2 * T.shoveDecel * far)
    self.dir = -away -- it comes round facing whoever hit it
    return true
  end
  self:flung(away)
  self.timer = T.respawnTime
  return true
end

-- another blow for the shield
function Beetle:keep()
  if self.plain or BLOWS[self.mode] then return end
  self.lit = self.lit + 1
  if self.lit == T.blows then self.mode, self.timer, self.turns = "full", T.fullTime, false end
end

-- how far in front of it the wave has got, or nil
function Beetle:wave()
  return self.mode == "give back" and 20 + (T.waveFar - 20) * (1 - math.max(0, self.timer) / T.waveTime) or nil
end

-- is that box in the wave?
function Beetle:inWave(p)
  local far, feet = self:wave(), self.y + self.h
  local d = self.dir * (p.x + p.w / 2 - self.x - self.w / 2)
  return far ~= nil and d > 0 and d - p.w / 2 < far and p.y + p.h > feet - T.waveHigh and p.y < feet + 4
end

function Beetle:hurts(p) return overlaps(p.x, p.y, p.w, p.h, self) or self:inWave(p) end

-- the wave takes whatever else it meets, but not what is bigger than it (the elites and guardians)
function Beetle:sweep(others)
  for _, o in ipairs(others or {}) do
    if o ~= self and not o.elite and not (o.isHarmless and o:isHarmless()) and o:isSolidToPlayer() and self:inWave(o) then
      o.swept = true -- it leaves its money all the same (libs/pearls.lua)
      if o.eaten then o:eaten()
      elseif o.flung then o:flung(self.dir) o.timer = o.respawnTime or T.respawnTime end
    end
  end
end

-- knocked off its feet, to the side away
function Beetle:flung(away)
  self.state = "tumble"
  self.vx, self.vy = away * T.knockVX, T.knockVY
  self.spinDir = away
end

-- falls through everything, spinning
function Beetle:tumble(dt)
  self.vy = math.min(self.vy + T.gravity * dt, T.maxFall * 1.5)
  self.x, self.y = self.x + self.vx * dt, self.y + self.vy * dt
  self.rot = self.rot + self.spinDir * T.spin * dt
end

-- gravity; whether it stands on something
function Beetle:fall(solids, dt)
  self.vy = math.min(self.vy + T.gravity * dt, T.maxFall)
  local ny = self.y + self.vy * dt
  local s = solidAt(solids, self.x, ny, self.w, self.h)
  if s then
    if self.vy > 0 then ny = s.y - self.h else ny = s.y + s.h end
    self.vy = 0
  end
  self.y = ny
  return solidAt(solids, self.x, self.y + 1, self.w, self.h) ~= nil
end

-- its charge hit the frog: it stops, then turns away, so it never pins the frog against a wall
function Beetle:stung()
  if self.mode == "charge" then self.mode, self.timer, self.turns = "skid", T.skidTime, true end
end

function Beetle:update(solids, dt, player, _, others)
  self.appear = math.max(self.appear - dt, 0)
  self.daze = math.max(self.daze - dt, 0)
  self.lower = math.max(self.lower - dt, 0)

  if self.state == "tumble" then
    self:tumble(dt) -- and comes back after a while
    self.timer = self.timer - dt
    if self.timer <= 0 then self:respawn() end
    return
  end

  local grounded = self:fall(solids, dt)

  local shoved = self.shove
  self.shove = shoved > 0 and math.max(shoved - T.shoveDecel * dt, 0) or math.min(shoved + T.shoveDecel * dt, 0)
  if not grounded then return end

  if self.daze > 0 then
    -- a shove stops at walls and edges: pokes never push it off its ledge
    if self:ahead(solids, shoved * dt) then self.shove = 0 else self.x = self.x + shoved * dt end
  elseif self.mode == "turn" or self.mode == "raise" or self.mode == "scrape" or self.mode == "skid" or BLOWS[self.mode] then
    self.timer = self.timer - dt
    if self.mode == "give back" then self:sweep(others) end
    if self.timer <= 0 then
      if self.mode == "turn" then self.dir, self.mode, self.timer = -self.dir, "raise", T.raiseTime
      elseif self.mode == "raise" then self.mode, self.timer = "scrape", T.scrapeTime
      elseif self.mode == "scrape" then self.mode, self.timer = "charge", T.chargeTime
      elseif self.mode == "full" then self.mode, self.timer, self.lit = "give back", T.waveTime, 0
      elseif self.mode == "give back" then self.mode, self.daze, self.wary = "crawl", T.spentTime, T.waryTime
      else
        self.mode, self.wary, self.lower = "crawl", T.waryTime, LOWER
        if self.turns then self.dir, self.turns = -self.dir, false end
      end
    end
  elseif self.mode == "charge" then
    self.timer = self.timer - dt
    local what = self:ahead(solids, self.dir * T.chargeSpeed * dt)
    if what == "wall" then -- ran into it: stunned, its wing cases fallen shut
      self.mode, self.daze, self.wary = "crawl", T.stunTime, T.waryTime
      self.shove = -self.dir * T.bounce
      Sound.play("bonk")
    elseif what or self.timer <= 0 then self.mode, self.timer = "skid", T.skidTime
    else self.x = self.x + self.dir * T.chargeSpeed * dt end
  else
    self.wary = math.max(self.wary - dt, 0)
    if self.appear <= 0 and self.wary <= 0 then
      if self:sees(solids, player, self.dir, T.seeFar) then self.mode, self.timer = "raise", T.raiseTime return end
      if self:sees(solids, player, -self.dir, T.seeBehind) then self.mode, self.timer = "turn", T.turnTime return end
    end
    local step = self.dir * T.speed * dt
    if self:ahead(solids, step) then self.dir = -self.dir else self.x = self.x + step end
  end
  if self.daze <= 0 and self.mode == "crawl" then self.crawl:update(dt) end
end

function Beetle:draw()
  if self.state == "tumble" and self.y > 800 then return end
  local tumbling = self.state == "tumble"
  local sheet, quad = image, self.crawl.frames[self.crawl.position]
  if tumbling then sheet, quad = turns, turnQuads[OVER + math.floor(-self.rot * self.dir / (2 * math.pi) * ROUND + 0.5) % ROUND] -- they go round to the left
  elseif self.daze > 0 then -- rocks on the spot, slower as it recovers
    local rock = math.sin(self.daze * self.daze * 14) * 0.16 * math.min(1, self.daze) * self.dir
    sheet, quad = turns, turnQuads[(math.floor(rock / TILT + 0.5) + (TILTS - 1) / 2) * 4 + math.floor(self.daze / SWAY) % 4]
  elseif self.mode == "raise" then sheet, quad = turns, turnQuads[SHIELD + math.max(0, math.min(UP - 1, math.floor((1 - self.timer / T.raiseTime) * UP)))]
  elseif self.mode == "crawl" and self.lower > 0 then sheet, quad = turns, turnQuads[SHIELD + math.min(UP - 1, math.floor(self.lower / LOWER * (UP - 2)))]
  elseif self.mode == "scrape" then quad = scrapeQuads[3 - math.floor(self.timer / SCRAPE) % 4 + 1]
  elseif self.mode == "charge" then quad = chargeQuads[5 - math.floor(self.timer / STRIDE) % 6 + 1]
  elseif self.mode == "skid" then sheet, quad = turns, turnQuads[NOD + math.min(NODS - 1, math.floor((T.skidTime - self.timer) / 0.05))] end
  local alpha = 1 - self.appear / T.appearTime
  -- blink while fading back in so it reads as "not dangerous yet"
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end
  local cx = math.floor(self.x + self.w / 2 + 0.5)
  local cy = math.floor(self.y + (tumbling and self.h / 2 or self.h) + 0.5)
  love.graphics.setColor(1, 1, 1, alpha)
  if not tumbling and BLOWS[self.mode] then
    require("libs.mob").drawFrame(self, self.mode, (self.mode == "full" and T.fullTime or T.waveTime) - self.timer, cx, cy, 0, nil, nil, "beetle-blows")
    love.graphics.setColor(1, 1, 1)
    return
  end
  love.graphics.draw(sheet, quad, cx, cy, 0, self.dir, 1, FOOT_X, tumbling and BODY_Y or FOOT_Y)
  love.graphics.setColor(1, 1, 1)
end

-- where its spots are, over its feet, with the shield down and up (tools/spriteGen/powers/beetle.js)
local SPOTS, RAISED = { { 6, -11 }, { -2, -14 }, { -11, -11 } }, { { 10, -12 }, { 8, -20 }, { 1, -26 } }

-- the glowing spots, drawn additively after lighting so the beetle shows in the dark
function Beetle:drawGlow(lighting, ox, oy)
  if self.state == "tumble" and self.y > 800 then return end
  local a = (self.state == "crawl" and 0.35 or 0.2) * (1 - self.appear / T.appearTime)
  lighting:glowAt(self.x + self.w / 2 + ox, self.y + self.h * 0.35 + oy, 22, 0.85, 0.95, 0.35, a)
  if self.state ~= "crawl" then return end
  local cx, feet = self.x + self.w / 2 + ox, self.y + self.h + oy
  local spots = (self.mode == "crawl" or self.mode == "turn") and SPOTS or RAISED
  for i = 1, self.lit do lighting:glowAt(cx + self.dir * spots[i][1], feet + spots[i][2], 9, 0.8, 1, 0.4, 1) end
  local far = self:wave()
  if far then lighting:glowAt(cx + self.dir * far, feet - 30, 70, 0.8, 1, 0.4, 0.7) end
end

function Beetle:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

Beetle.T = T -- for libs/debugpanel.lua
return Beetle

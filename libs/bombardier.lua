local Beetle = require("libs.beetle")
local Sound = require("libs.sound")

-- The bombardier beetle, an elite: rare, big, and three times as tough as a swamp beetle (libs/beetle.lua). When it sees
-- the frog it turns its back on it, and two lights brighten in its belly (the warning) while the cannon on its tail
-- follows the frog: level, or up or down at a slant. It holds still just before it fires its boiling jet, so move then,
-- or be on the side of its face. It can't aim straight up: from under a frog right over it, it scurries off to where it can.
-- Its shell turns away what comes from behind, and a downward poke only bounces off it. Its face is always soft, and all
-- of it is while it gets its breath back after a shot. Hits never stop it or shove it. Beaten, it stays away until its
-- pane is left and entered again.
local Bombardier = Beetle:extend()
Bombardier.elite = true -- the blow that finishes it gets the big effect (libs/impact.lua)

local T = {
  speed = 40,
  health = 6,
  see = 235,           -- notices a frog this far from its middle, all round: about as far as its jet goes
  margin = 24,         -- turns this far before a wall, as its tail and feelers reach past its box...
  edge = 8,            -- ...and this far before an edge, so that it can fire down past it
  steep = 58,          -- degrees: aims no further up or down than that
  overSpeed = 130, overTime = 1.3, overHigh = 150, -- scurrying out from under a frog no higher than that
  turnTime = 0.25,     -- stops before it turns its back
  aimTime = 0.75,      -- its lights brightening...
  lockTime = 0.2,      -- ...and this long before the shot the cannon stops following the frog
  fireTime = 0.35,     -- the jet hurts...
  growTime = 0.08,     -- ...only half as far at first
  spentTime = 1.4,     -- then it stands out of breath
  waryTime = 1,        -- walks away at least this long before the next shot
}

-- the sheet (tools/spriteGen): 1 art pixel is 1 screen pixel
local CELL_W, CELL_H, WIDE = 336, 360, 6
local FOOT_X, FOOT_Y = 256, 216
local BODY_Y = 195       -- the middle of its body, which it spins around
local SPENT = 57         -- its first frame
-- the ways to aim: degrees, where the jet leaves the pod, behind the beetle's middle and over the ground, and the first of
-- the 5 frames of aiming, which the 5 of firing follow
local AIMS = { { 0, 58, 26, 7 }, { 22.5, 52, 41, 17 }, { 45, 43, 59, 27 }, { -22.5, 54, 15, 37 }, { -45, 50, 8, 47 } }
for _, a in ipairs(AIMS) do a.cos, a.sin = math.cos(math.rad(a[1])), math.sin(math.rad(a[1])) end
local REACH = 170        -- how far the jet goes
local HINGE_X, HINGE_Y = 42, 22 -- what the cannon turns about

local image

function Bombardier:new(x, y)
  image = image or love.graphics.newImage("sprites/enemies/bombardier.png")
  self.quad = love.graphics.newQuad(0, 0, CELL_W, CELL_H, image:getWidth(), image:getHeight())
  self.w, self.h = 80, 34
  self.spawnX, self.spawnY = x - self.w / 2, y - self.h
  self.startDir = 1
  self:respawn()
end

function Bombardier:respawn()
  Beetle.respawn(self) -- mode: crawl, turn, aim, fire, spent
  self.appear, self.hp = 0, T.health
  self.stride, self.reach, self.aim = 0, REACH, AIMS[1]
end

function Bombardier:hit(player)
  if self.state ~= "crawl" then return false end
  local mid, fromX = self.x + self.w / 2, player.x + player.w / 2
  if self.mode ~= "spent" then
    if player.attackDir == "down" or player.attackDir == "downForward" then return "bounced" end
    if self.dir * (fromX - mid) < 0 then return "blocked" end
  end
  self.wary = 0
  self.hp = self.hp - player:attackDamage()
  if self.hp <= 0 then self:flung(mid >= fromX and 1 or -1) end
  return true
end

local function overlaps(x, y, w, h, s) return x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y end

-- the frog's angle over the level of the cannon, in degrees, if it can see it from there, for a cannon on that side (-1, 1)
function Bombardier:angle(solids, player, side)
  if not player then return nil end
  local hx, hy = self.x + self.w / 2 + side * HINGE_X, self.y + self.h - HINGE_Y
  local px, py = player.x + player.w / 2, player.y + player.h / 2
  if (px - self.x - self.w / 2) ^ 2 + (py - hy) ^ 2 > T.see ^ 2 then return nil end
  local n = math.max(1, math.ceil(math.max(math.abs(px - hx), math.abs(py - hy)) / 10))
  for i = 0, n do
    local s = self.solidAt(solids, hx + (px - hx) * i / n, hy + (py - hy) * i / n, 1, 1)
    if s and not s.oneway then return nil end
  end
  if math.abs(py - hy) < 26 then return 0 end -- beside it
  return math.deg(math.atan2(hy - py, math.max(1, side * (px - hx))))
end

-- a point of the jet, d from the pod: it sinks a little
function Bombardier:along(d)
  local a = self.aim
  return self.x + self.w / 2 - self.dir * (a[2] + d * a.cos), self.y + self.h - a[3] - d * a.sin + (a[1] == 0 and 14 or 5) * d / REACH
end

-- points the cannon so that its jet passes the frog's middle as closely as it can
function Bombardier:point(player)
  local px, py = player.x + player.w / 2, player.y + player.h / 2
  local best, nearest = nil, 1e9
  for _, a in ipairs(AIMS) do
    self.aim = a
    for d = 0, REACH, 10 do
      local x, y = self:along(d)
      local off = (x - px) ^ 2 + (y - py) ^ 2
      if off < nearest then best, nearest = a, off end
    end
  end
  self.aim = best
end

-- how far the jet gets before a wall or the ground
function Bombardier:clear(solids)
  for d = 0, REACH, 6 do
    local x, y = self:along(d)
    local s = self.solidAt(solids, x, y, 1, 1)
    if s and not s.oneway then return d end
  end
  return REACH
end

-- whether a shot down would get past its own ledge to the frog
function Bombardier:gets(solids, player, side)
  local dir = self.dir
  self.dir = -side
  self:point(player)
  local ok = self:clear(solids) + 20 >= math.min(REACH, (side * (player.x + player.w / 2 - self.x - self.w / 2) - self.aim[2]) / self.aim.cos)
  self.dir = dir
  return ok
end

-- how far the jet reaches now, nil if it isn't firing
function Bombardier:jet()
  if self.mode ~= "fire" or self.state ~= "crawl" then return nil end
  return math.min(self.reach, self.timer > T.fireTime - T.growTime and REACH * 0.45 or REACH)
end

function Bombardier:hurts(p)
  if overlaps(p.x, p.y, p.w, p.h, self) then return true end
  for d = 0, self:jet() or -1, 8 do -- wider as it goes
    local r = 3 + 7 * d / REACH
    local x, y = self:along(d)
    if overlaps(x - r, y - r, 2 * r, 2 * r, p) then return true end
  end
  return false
end

-- no room to go on by step
function Bombardier:stopped(solids, step)
  return self:ahead(solids, self.dir * (T.edge + step)) or self:ahead(solids, self.dir * (T.margin + step)) == "wall"
end

function Bombardier:update(solids, dt, player)
  if self.state == "tumble" then self:tumble(dt) return end
  if not self:fall(solids, dt) then return end
  self.timer = self.timer - dt
  if self.mode == "crawl" then
    self.wary = math.max(self.wary - dt, 0)
    if self.wary <= 0 then
      local side = player and player.x + player.w / 2 < self.x + self.w / 2 and -1 or 1
      local angle = self:angle(solids, player, side)
      if angle and angle > T.steep and self.y + self.h - HINGE_Y - player.y - player.h / 2 > T.overHigh then angle = nil end -- its jet doesn't go that high
      if angle and angle < 0 and not self:gets(solids, player, side) then angle = nil end
      if angle and angle > T.steep then -- right over it: off, with its back to the frog, unless there is no room
        self.dir = -side
        if self:stopped(solids, 40) then self.dir = side end
        self.mode, self.timer = "over", T.overTime
        return
      elseif angle and angle > -T.steep then
        if side == -self.dir then self.mode, self.timer = "aim", T.aimTime else self.mode, self.timer = "turn", T.turnTime end
        return
      end
    end
    if self:stopped(solids, T.speed * dt) then self.dir = -self.dir
    else self.x = self.x + self.dir * T.speed * dt end
    self.stride = self.stride + dt
  elseif self.mode == "over" then
    local angle = self:angle(solids, player, -self.dir)
    if angle and math.abs(angle) <= T.steep - 8 then self.mode, self.timer = "aim", T.aimTime return end
    if self.timer <= 0 or self:stopped(solids, T.overSpeed * dt) then self.mode, self.wary = "crawl", 0.25 return end
    self.x = self.x + self.dir * T.overSpeed * dt
    self.stride = self.stride + 2.5 * dt
  elseif self.mode == "aim" and self.timer > T.lockTime then
    if self:angle(solids, player, -self.dir) then self:point(player) end
  elseif self.timer <= 0 then
    if self.mode == "turn" then self.dir, self.mode, self.timer = -self.dir, "aim", T.aimTime
    elseif self.mode == "aim" then
      self.mode, self.timer, self.reach = "fire", T.fireTime, self:clear(solids)
      Sound.play("crack", 1.3)
      Sound.play("whip", 0.6)
    elseif self.mode == "fire" then self.mode, self.timer = "spent", T.spentTime
    else self.mode, self.wary = "crawl", T.waryTime end
  end
end

function Bombardier:frame()
  local since = (T[self.mode .. "Time"] or 0) - self.timer
  if self.state == "tumble" or self.mode == "crawl" or self.mode == "over" then return 1 + math.floor(self.stride / 0.09) % 6 end
  if self.mode == "aim" then return self.aim[4] + math.min(4, math.floor(since / T.aimTime * 5)) end
  if self.mode == "fire" then return self.aim[4] + (since < T.growTime and 5 or 6 + math.floor(since / 0.07) % 2) end
  if self.mode == "spent" then return since < 0.2 and self.aim[4] + 8 + math.floor(since / 0.1) or SPENT + math.floor(since / 0.13) % 4 end
  return 1
end

function Bombardier:draw()
  local tumbling = self.state == "tumble"
  if tumbling and self.y > 800 then return end
  local f = self:frame() - 1
  local a = self.aim
  local fires = self.mode == "fire" or self.mode == "spent"
  local cut = not tumbling and fires and self.reach < REACH and math.max(0, math.floor(FOOT_X - a[2] - self.reach * a.cos)) or 0 -- the jet ends at a wall
  self.quad:setViewport(f % WIDE * CELL_W + cut, math.floor(f / WIDE) * CELL_H, CELL_W - cut, CELL_H)
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(image, self.quad, math.floor(self.x + self.w / 2 + 0.5), math.floor(self.y + (tumbling and self.h / 2 or self.h) + 0.5),
    tumbling and self.rot or 0, self.dir, 1, FOOT_X - cut, tumbling and BODY_Y or FOOT_Y)
end

-- how hot it is, 0 to 1
function Bombardier:heat()
  if self.state ~= "crawl" then return 0 end
  return self.mode == "fire" and 1 or self.mode == "aim" and 1 - self.timer / T.aimTime or 0
end

function Bombardier:addLights(lights)
  if self.state ~= "crawl" then return end
  local x, y, jet = self.x + self.w / 2, self.y + self.h, self:jet()
  lights[1] = { x = x, y = y - 20, radius = 90, color = { 0.68, 0.66, 0.6 } }
  if jet then
    local jx, jy = self:along(jet / 2)
    lights[2] = { x = jx, y = jy, radius = 150, color = { 1.2, 0.85, 0.5 } }
  end
end

-- the two lights in its belly, and the jet
function Bombardier:drawGlow(lighting, ox, oy)
  local heat, jet = self:heat(), self:jet()
  if heat <= 0 then return end
  local x, y = self.x + self.w / 2 + ox, self.y + self.h + oy
  lighting:glowAt(x - self.dir * 28, y - 16, 14 + 16 * heat, 1, 0.65, 0.2, 0.6 * heat)
  lighting:glowAt(x - self.dir * 12, y - 13, 12 + 14 * heat, 1, 0.65, 0.2, 0.6 * heat)
  if jet then
    local jx, jy = self:along(jet * 0.35)
    lighting:glowAt(jx + ox, jy + oy, 60, 1, 0.6, 0.2, 0.5)
  end
end

return Bombardier

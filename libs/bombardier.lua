local Beetle = require("libs.beetle")
local Sound = require("libs.sound")

-- The bombardier beetle, an elite: rare, big, and three times as tough as a swamp beetle (libs/beetle.lua). When it sees
-- the frog on its ledge it turns its back on it, lifts its tail while two lights brighten in its belly (the warning), and
-- fires a boiling jet along the ground. Jump over the jet, or be on the side of its face.
-- Its shell turns away what comes from behind, and a downward poke only bounces off it. Its face is always soft, and all
-- of it is while it gets its breath back after a shot. Hits never stop it or shove it. Beaten, it stays away until its
-- pane is left and entered again.
local Bombardier = Beetle:extend()
Bombardier.elite = true -- the blow that finishes it gets the big effect (libs/impact.lua)

local T = {
  speed = 40,
  health = 6,
  see = 230,           -- notices a frog this far from its middle, on either side: about as far as its jet goes
  margin = 24,         -- turns this far before a wall or an edge, as its tail and feelers reach past its box
  turnTime = 0.25,     -- stops before it turns its back
  aimTime = 0.75,      -- its tail up, its lights brightening
  fireTime = 0.35,     -- the jet hurts...
  growTime = 0.08,     -- ...only half as far at first
  spentTime = 1.4,     -- then it stands out of breath
  waryTime = 1,        -- walks away at least this long before the next shot
}

-- the sheet (tools/spriteGen): 1 art pixel is 1 screen pixel
local CELL_W, CELL_H, WIDE = 336, 100, 4
local FOOT_X, FOOT_Y = 256, 88
local BODY_Y = 67        -- the middle of its body, which it spins around
local AIM, FIRE, FADE, SPENT = 7, 12, 15, 17 -- the first frame of each
-- the jet, from the beetle's middle and the ground: where it leaves the pod, and how far it goes
local MOUTH_X, MOUTH_Y, REACH, DROP = 64, 27, 165, 14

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
  self.stride, self.reach = 0, REACH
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

-- how far the jet gets before a wall
function Bombardier:clear(solids)
  for d = 0, REACH, 6 do
    local x = self.x + self.w / 2 - self.dir * (MOUTH_X + d)
    for _, s in ipairs(solids) do if overlaps(x, self.y + self.h - MOUTH_Y, 1, 1, s) then return d end end
  end
  return REACH
end

-- how far the jet reaches now, nil if it isn't firing
function Bombardier:jet()
  if self.mode ~= "fire" or self.state ~= "crawl" then return nil end
  return math.min(self.reach, self.timer > T.fireTime - T.growTime and REACH * 0.45 or REACH)
end

function Bombardier:hurts(p)
  if overlaps(p.x, p.y, p.w, p.h, self) then return true end
  for d = 0, self:jet() or -1, 8 do -- wider as it goes, and sinking a little
    local k = d / REACH
    local r = 3 + 7 * k
    if overlaps(self.x + self.w / 2 - self.dir * (MOUTH_X + d) - r, self.y + self.h - MOUTH_Y + DROP * k - r, 2 * r, 2 * r, p) then return true end
  end
  return false
end

function Bombardier:update(solids, dt, player)
  if self.state == "tumble" then self:tumble(dt) return end
  if not self:fall(solids, dt) then return end
  self.timer = self.timer - dt
  if self.mode == "crawl" then
    self.wary = math.max(self.wary - dt, 0)
    if self.wary <= 0 then
      if self:sees(solids, player, -self.dir, T.see) then self.mode, self.timer = "aim", T.aimTime return end
      if self:sees(solids, player, self.dir, T.see) then self.mode, self.timer = "turn", T.turnTime return end
    end
    if self:ahead(solids, self.dir * (T.margin + T.speed * dt)) then self.dir = -self.dir
    else self.x = self.x + self.dir * T.speed * dt end
    self.stride = self.stride + dt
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
  if self.state == "tumble" or self.mode == "crawl" then return 1 + math.floor(self.stride / 0.09) % 6 end
  if self.mode == "aim" then return AIM + math.min(4, math.floor(since / T.aimTime * 5)) end
  if self.mode == "fire" then return since < T.growTime and FIRE or FIRE + 1 + math.floor(since / 0.07) % 2 end
  if self.mode == "spent" then return since < 0.2 and FADE + math.floor(since / 0.1) or SPENT + math.floor(since / 0.13) % 4 end
  return 1
end

function Bombardier:draw()
  local tumbling = self.state == "tumble"
  if tumbling and self.y > 800 then return end
  local f = self:frame() - 1
  local cut = not tumbling and self.reach < REACH and FOOT_X - MOUTH_X - self.reach or 0 -- the jet ends at a wall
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
  if jet then lights[2] = { x = x - self.dir * (MOUTH_X + jet / 2), y = y - 20, radius = 150, color = { 1.2, 0.85, 0.5 } } end
end

-- the two lights in its belly, and the jet
function Bombardier:drawGlow(lighting, ox, oy)
  local heat, jet = self:heat(), self:jet()
  if heat <= 0 then return end
  local x, y = self.x + self.w / 2 + ox, self.y + self.h + oy
  lighting:glowAt(x - self.dir * 28, y - 16, 14 + 16 * heat, 1, 0.65, 0.2, 0.6 * heat)
  lighting:glowAt(x - self.dir * 12, y - 13, 12 + 14 * heat, 1, 0.65, 0.2, 0.6 * heat)
  if jet then lighting:glowAt(x - self.dir * (MOUTH_X + jet * 0.35), y - 24, 60, 1, 0.6, 0.2, 0.5) end
end

return Bombardier

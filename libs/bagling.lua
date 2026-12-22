local Object = require("libs.classic")
local Sound = require("libs.sound")

-- A bagling: a small bagworm asleep on a thread. It drops when the frog walks under it, sits dazed with its head out,
-- then climbs back up. The tongue does nothing to the shut bag; while the head is out it has 1 health, so one poke and
-- it is gone for a while.
local Bagling = Object:extend()

local T = {
  sense = 46,          -- the frog's middle this close to being right under it wakes it
  shiver = 0.28,       -- it shakes this long before it drops
  gravity = 2000, maxFall = 620,
  thread = 9 * 32,     -- as far down as it can go
  dazed = 1.5,
  climb = 70,
  rest = 0.8,          -- back at the top, before it can drop again
  gone = 6, appearTime = 0.5,
  health = 1,
}
local CELL_W, CELL_H, OX, OY = 120, 130, 60, 40
-- the first frame of each (tools/spriteGen): breathing in its bag, falling, dazed
local HANG, DROP, DAZED, FRAMES = 1, 5, 6, 11
local image, quads

-- x: its middle, y: its neck while it hangs; threadY: what it hangs from
function Bagling:new(x, y, threadY)
  if not image then
    image = love.graphics.newImage("sprites/cradlewood/bagling.png")
    quads = {}
    for i = 1, FRAMES do quads[i] = love.graphics.newQuad((i - 1) * CELL_W, 0, CELL_W, CELL_H, image:getDimensions()) end
  end
  self.w, self.h = 34, 56
  self.cx, self.homeY, self.threadY = x, y, threadY
  self.time = x * 0.01
  self:respawn()
end

function Bagling:respawn()
  self.state, self.t = "hang", 0
  self.x, self.y = self.cx - self.w / 2, self.homeY
  self.vx, self.vy, self.rot = 0, 0, 0
  self.knock = 0
  self.appear = T.appearTime
  self.hp = T.health
end

function Bagling:isSolidToPlayer() return self.state ~= "gone" and self.appear <= 0 end

function Bagling:hit(player)
  if self.state ~= "dazed" then -- sticks: the tongue glances off
    self.knock = 0.3 * (self.cx >= player.x + player.w / 2 and 1 or -1)
    Sound.play("tap", 1.3)
    return false
  end
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then
    self.knock = 0.3 * (self.cx >= player.x + player.w / 2 and 1 or -1)
    return true
  end
  self.state, self.t = "gone", T.gone
  local away = self.cx >= player.x + player.w / 2 and 1 or -1
  self.vx, self.vy, self.spin = away * 240, -480, away * 8
  return true
end

local function floorAt(solids, x, y, w, h)
  for _, s in ipairs(solids) do
    if x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y then return s end
  end
end

function Bagling:update(solids, dt, player)
  self.time = self.time + dt
  self.appear = math.max(0, self.appear - dt)
  self.knock = self.knock * (1 - 4 * dt)
  self.t = self.t - dt
  local s = self.state
  if s == "hang" then
    local dx, below = player.x + player.w / 2 - self.cx, player.y > self.y
    if self.t <= 0 and self.appear <= 0 and below and math.abs(dx) < T.sense and player.y < self.homeY + T.thread + 40 then
      self.state, self.t = "shiver", T.shiver
      Sound.play("scratch", 1.6)
    end
  elseif s == "shiver" then
    if self.t <= 0 then self.state, self.vy = "drop", 0 end
  elseif s == "drop" then
    self.vy = math.min(T.maxFall, self.vy + T.gravity * dt)
    local ny = self.y + self.vy * dt
    local hit = floorAt(solids, self.x, ny, self.w, self.h)
    if hit and self.y + self.h <= hit.y + 1 then ny = hit.y - self.h else hit = nil end
    if ny > self.homeY + T.thread then ny, hit = self.homeY + T.thread, true end
    self.y = ny
    if hit then self.state, self.t = "dazed", T.dazed Sound.play("tap", 0.6) end
  elseif s == "dazed" then
    if self.t <= 0 then self.state = "climb" end
  elseif s == "climb" then
    self.y = math.max(self.homeY, self.y - T.climb * dt)
    if self.y == self.homeY then self.state, self.t = "hang", T.rest end
  else -- poked out of its wits: tumbles off, and another crawls out later
    self.vy = self.vy + T.gravity * dt
    self.x, self.y, self.rot = self.x + self.vx * dt, self.y + self.vy * dt, self.rot + self.spin * dt
    if self.t <= 0 then self:respawn() end
  end
end

function Bagling:draw()
  local lg = love.graphics
  local s = self.state
  if s == "gone" and self.y > 800 then return end
  local x, y = self.x + self.w / 2, self.y
  if s ~= "gone" then
    lg.setColor(0.85, 0.86, 0.8, 0.55)
    lg.setLineWidth(1)
    lg.line(math.floor(x) + 0.5, self.threadY, math.floor(x) + 0.5, y - 4)
  end
  local frame = (s == "dazed" or s == "gone") and DAZED + math.floor(self.time * 8) % 6 or s == "drop" and DROP or HANG + math.floor(self.time * 3) % 4
  local rot = self.rot + self.knock * math.cos(self.time * 14) + math.sin(self.time * 1.3) * 0.03
  if s == "shiver" then x = x + math.sin(self.time * 70) * 2 end
  lg.setColor(1, 1, 1, 1 - self.appear / T.appearTime)
  lg.draw(image, quads[frame], math.floor(x + 0.5), math.floor(y + 0.5), rot, 1, 1, OX, OY)
  lg.setColor(1, 1, 1)
end

function Bagling:drawGlow(lighting, ox, oy)
  if self.state ~= "dazed" then return end
  for i = 0, 2 do -- specks circling its head
    local a = self.time * 5 + i * 2.1
    lighting:glowAt(self.cx + math.cos(a) * 17 + ox, self.y - 26 + math.sin(a) * 5 + oy, 6, 1, 0.95, 0.6, 0.8)
  end
end

function Bagling:drawDebug()
  love.graphics.setColor(1, 0.6, 0)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

return Bagling

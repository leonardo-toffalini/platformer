local Beetle = require("libs.beetle")
local cells = require("sprites.enemies.cells")
for sheet, c in pairs(require("sprites.platelet-cells")) do cells[sheet] = c end -- drawn by tools/platelet/build.py

-- What the later mobs share. As with the beetle, state is "crawl" while it lives and "tumble" once it is beaten; mode is
-- what it is doing. A mob has a function for each mode in DO, and shows the animation of that name, or the one SHOW gives.
-- On its class: sheet, w, h, health, first (its first mode), respawnTime (nil: not until its pane wakes again),
-- flies (it is placed by its middle, not its feet), HOLD (animations that stop at their last frame), SHEETS (the modes
-- that are drawn from another sheet).
local Mob = Beetle:extend()
Mob.DO, Mob.SHOW, Mob.HOLD, Mob.SHEETS = {}, {}, {}, {}
Mob.health, Mob.respawnTime = 2, 6

local sheets = {} -- made when first drawn: tests load this without graphics

function Mob:new(x, y)
  self.spawnX, self.spawnY = x - self.w / 2, self.flies and y - self.h / 2 or y - self.h
  self.startDir = 1
  self:respawn()
  self.appear = 0
end

function Mob:respawn()
  Beetle.respawn(self)
  self.hp, self.clock = self.health, 0
  self:go(self.first)
end

function Mob:go(mode) self.mode, self.since = mode, 0 end
function Mob:middle() return self.x + self.w / 2 end
function Mob:feet() return self.y + self.h end
-- how far to the right of its middle the frog's is
function Mob:gap(player) return player.x + player.w / 2 - self:middle() end
function Mob:face(player) self.dir = self:gap(player) >= 0 and 1 or -1 end
-- the frog's feet are on the ground it stands on
function Mob:shares(player) return math.abs(player.y + player.h - self:feet()) <= 4 end

function Mob.isDown(player) return player.attackDir == "down" or player.attackDir == "downForward" end

-- the tongue hits it. guard(player) can turn it away ("blocked", "bounced"); wounded(player, away) is what a hit that leaves some health does
function Mob:hit(player)
  if not self:isSolidToPlayer() then return false end
  local what = self.guard and self:guard(player)
  if what then return what end
  local away = self:gap(player) <= 0 and 1 or -1
  self.hp = self.hp - player:attackDamage()
  if self.hp <= 0 then self:beaten(away) elseif self.wounded then self:wounded(player, away) end
  return true
end

function Mob:beaten(away)
  self:flung(away)
  self.timer = self.respawnTime
end

function Mob:stung() end

function Mob:update(solids, dt, player, perches, others, movers)
  self.clock, self.since = self.clock + dt, self.since + dt
  self.appear = math.max(self.appear - dt, 0)
  self.wary = math.max(self.wary - dt, 0)
  if self.state == "tumble" then
    self:tumble(dt)
    self.timer = self.timer and self.timer - dt
    if self.timer and self.timer <= 0 then self:respawn() end
    return
  end
  if self.y > 900 then self:beaten(1) return end -- fell out of its pane
  self.DO[self.mode](self, solids, dt, player, others, movers)
end

local function open(sheet)
  local s, c = sheets[sheet], cells[sheet]
  if not s then
    s = { image = love.graphics.newImage("sprites/enemies/" .. sheet .. ".png") }
    s.quad = love.graphics.newQuad(0, 0, c.w, c.h, s.image:getDimensions())
    sheets[sheet] = s
  end
  return s
end
function Mob:image() return open(self.sheet).image end

-- one frame of its sheet, or of the one named, with the sheet's origin at x, y
function Mob:drawFrame(tag, time, x, y, rot, dir, middle, sheet)
  sheet = sheet or self.state ~= "tumble" and self.SHEETS[self.mode] or self.sheet
  local c = cells[sheet]
  local s = open(sheet)
  local t = c.tags[tag]
  local i = math.floor(time / t[3])
  local f = t[1] - 1 + (self.HOLD[tag] and math.min(i, t[2] - 1) or i % t[2])
  local tall = self.cut and math.min(c.h, math.floor(self.cut - y + c.oy)) or c.h -- cut: the ground it is half in; nothing shows below that
  if tall <= 0 then return end
  s.quad:setViewport(f % c.wide * c.w, math.floor(f / c.wide) * c.h, c.w, tall)
  love.graphics.draw(s.image, s.quad, math.floor(x + 0.5), math.floor(y + 0.5), rot or 0, dir or self.dir, 1, c.ox, c.oy - (middle or 0))
end

function Mob:draw()
  local tumbling = self.state == "tumble"
  if tumbling and self.y > 800 then return end
  local tag = tumbling and self.SHOW.tumble or self.SHOW[self.mode] or self.mode
  local alpha = 1 - self.appear / 0.5
  if self.appear > 0 and math.floor(self.appear * 20) % 2 == 0 then alpha = alpha * 0.4 end -- not dangerous yet
  love.graphics.setColor(1, 1, 1, alpha * (self.alpha or 1))
  if self.flies then self:drawFrame(tag, self.since, self:middle(), self.y + self.h / 2, tumbling and self.rot)
  elseif tumbling then self:drawFrame(tag, self.clock, self:middle(), self.y + self.h / 2, self.rot, self.dir, self.h / 2)
  else self:drawFrame(tag, self.since, self:middle(), self:feet()) end
  love.graphics.setColor(1, 1, 1)
end

-- one picture of a tag of those sheets, counted from 0 and round again; a: see-through
function Mob:drawPicture(tag, i, x, y, dir, a, sheet)
  love.graphics.setColor(1, 1, 1, (a or 1) * (self.alpha or 1))
  self:drawFrame(tag, i % cells[sheet or self.sheet].tags[tag][2] + 0.5, x, y, 0, dir, nil, sheet)
  love.graphics.setColor(1, 1, 1)
end

function Mob:drawGlow() end

return Mob

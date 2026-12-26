local Mob = require("libs.mob")
local cells = require("sprites.enemies.cells")
local Smooth = require("libs.smooth")

-- The spiky caterpillar: the first mob anybody meets. It inches back and forth around the spot where it lives, whatever the frog
-- does: no attacks and no wits, it only hurts to touch. One poke is enough for it: it is
-- pressed flat where it lies and fades away, and it stays away until its pane comes to life again.
local Caterpillar = Mob:extend()
Caterpillar.sheet, Caterpillar.first, Caterpillar.health = "caterpillar", "inch", 1
Caterpillar.respawnTime = false -- not until its pane wakes again; nil would be that of Mob
Caterpillar.stays = true -- beaten, it stays on the ground (libs/impact.lua)

local T = {
  pictureTime = 0.08, -- each of the 16 pictures of a step: a grub takes its time
  range = 42,         -- how far from its spot it goes, to each side: three steps
  -- beaten: the blow presses it down by so much of its height, then it sinks to this, lies there for a moment and fades
  pressed = 0.2, flat = 0.4, wider = 0.12,
  flatTime = 0.14, lieTime = 0.2, fadeTime = 0.5,
}
-- One step (tools/spriteGen/caterpillar.js draws it): its front holds on while it pulls its tail up, then its tail holds on while
-- its front reaches out. How far each has come at each picture, in pixels, so that what holds on stays where it is on the ground.
local FAR = 14
local PULL = { 0, 0, 1, 4, 7, 10, 13, 14 }
local TAIL, FRONT = {}, {}
for i, d in ipairs(PULL) do TAIL[i], TAIL[i + 8], FRONT[i], FRONT[i + 8] = d, FAR, 0, d end
local HALF = 24               -- half of it as it lies flat, without the point of its pincer
local OFF = 4                 -- the sheet's origin is this far ahead of its middle then
local LOW, HIGH = 18, 26      -- how high it is flat, and with its back arched
Caterpillar.w, Caterpillar.h = HALF * 2, LOW

function Caterpillar:respawn()
  self.w, self.h = HALF * 2, LOW
  self.last = nil
  self.mid, self.begun = self.spawnX + HALF, false -- its middle, where it lay flat last; whether it has set out on a step from there
  Mob.respawn(self)
end

function Caterpillar:picture() return math.min(math.floor(self.since / T.pictureTime), #TAIL - 1) + 1 end

-- its box goes from its tail to its head, and up over its back
function Caterpillar:fit()
  local i, feet = self:picture(), self:feet()
  local tail, front = self.mid + self.dir * (TAIL[i] - HALF), self.mid + self.dir * (FRONT[i] + HALF)
  self.x, self.w = math.min(tail, front), math.abs(front - tail)
  self.h = LOW + (HIGH - LOW) * (TAIL[i] - FRONT[i]) / FAR
  self.y = feet - self.h
end

-- whether there is room for another step that way: ground, no wall, and not too far from its spot
function Caterpillar:clear(solids, dir)
  local home = self.spawnX + HALF
  return dir * (self.mid - home) + FAR <= T.range and not self:ahead(solids, dir * FAR)
end

-- beaten: not flung away as the others are
function Caterpillar:beaten()
  self.last = self.last or self:picture() -- as it was when it was hit
  self.state = "gone"
  self:go("flat")
end

Caterpillar.DO = {
  flat = function(self, solids, dt) self:fall(solids, dt) end,
  inch = function(self, solids, dt)
    if not self:fall(solids, dt) then self.since = 0 return end
    local whole = T.pictureTime * #TAIL
    if self.since >= whole then self.mid, self.since, self.begun = self.mid + self.dir * FAR, self.since % whole, false end
    self:fit()
    if not self.begun then -- flat again: it turns around here, or takes the next step
      if not self:clear(solids, self.dir) then
        if self:clear(solids, -self.dir) then self.dir = -self.dir else self.since = 0 return end -- no room at all: it lies still
      end
      self.begun = true
    end
  end,
}

function Caterpillar:draw()
  local i = self.last or self:picture()
  local time, x, feet = (i - 0.5) * cells.caterpillar.tags.inch[3], self.mid + self.dir * (OFF + FRONT[i]), self:feet()
  if not self.last then return self:drawFrame("inch", time, x, feet) end
  local alpha = 1 - math.max(0, self.since - T.flatTime - T.lieTime) / T.fadeTime
  if alpha <= 0 then return end
  local k = 1 - (1 - math.min(1, self.since / T.flatTime)) ^ 2 -- quickly at first
  local down, middle = T.pressed + (T.flat - T.pressed) * k, math.floor(self:middle() + 0.5)
  love.graphics.push()
  love.graphics.translate(middle, math.floor(feet + 0.5))
  local wide, tall = 1 + T.wider * down / T.flat, 1 - down
  love.graphics.scale(wide, tall)
  love.graphics.setColor(1, 1, 1, alpha)
  Smooth.draw(self:image(), wide, tall, self.drawFrame, self, "inch", time, x - middle, 0)
  love.graphics.setColor(1, 1, 1)
  love.graphics.pop()
end

Caterpillar.T = T -- for libs/debugpanel.lua
return Caterpillar

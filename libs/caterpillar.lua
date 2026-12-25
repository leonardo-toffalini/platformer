local Mob = require("libs.mob")
local cells = require("sprites.enemies.cells")

-- The spiky caterpillar: the first mob anybody meets. It inches back and forth around the spot where it lives, whatever the frog
-- does: no attacks and no wits, it only hurts to touch. One poke is enough for it, and it stays away until its pane comes to life again.
local Caterpillar = Mob:extend()
Caterpillar.sheet, Caterpillar.first, Caterpillar.health = "caterpillar", "inch", 1
Caterpillar.respawnTime = false -- not until its pane wakes again; nil would be that of Mob
Caterpillar.SHOW = { tumble = "inch" }

local T = {
  pictureTime = 0.08, -- each of the 16 pictures of a step: a grub takes its time
  range = 42,         -- how far from its spot it goes, to each side: three steps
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

Caterpillar.DO = {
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
  if self.state == "tumble" then return Mob.draw(self) end
  local i = self:picture()
  self:drawFrame("inch", (i - 0.5) * cells.caterpillar.tags.inch[3], self.mid + self.dir * (OFF + FRONT[i]), self:feet())
end

Caterpillar.T = T -- for libs/debugpanel.lua
return Caterpillar

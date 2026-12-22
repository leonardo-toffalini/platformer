local Mob = require("libs.mob")

-- A ring of whirligig beetles on the water, turning where the frog wants to land, and faster the nearer it is. One alone
-- does little harm. A poke from above bounces off one and pushes it under for a moment, so the ring can be crossed from
-- back to back; one hit from the side is flung out of the ring and takes a while to find the others again.
local Whirligig = Mob:extend()
Whirligig.sheet, Whirligig.w, Whirligig.h, Whirligig.first, Whirligig.health = "whirligig-beetle", 44, 18, "circle", 1
Whirligig.SHOW = { tumble = "scattered", under = "fast" }
Whirligig.COUNT = 6 -- in a ring (libs/room.lua)

local T = {
  across = 84, deep = 5,    -- half the ring, seen from the side
  slow = 1.1, fast = 2.6,   -- radians per second, with the frog far away and right over it
  near = 260,
  underTime = 0.55,
}

-- x: the middle of the ring; water: its surface; place: where in the ring it goes, 0 to 1
function Whirligig:new(x, water, place)
  self.ringX, self.water, self.angle = x, water, place * 2 * math.pi
  Mob.new(self, x, water + 4)
  self:swim()
end

function Whirligig:swim()
  self.x = self.ringX + math.cos(self.angle) * T.across - self.w / 2
  self.y = self.water + 4 - self.h + math.sin(self.angle) * T.deep
  self.dir = math.sin(self.angle) > 0 and -1 or 1
end

function Whirligig:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode ~= "under" end
function Whirligig:guard(player) if self.isDown(player) then self:go("under") return "bounced" end end

function Whirligig:update(solids, dt, player)
  local d = T.near -- all of them reckon with the middle of the ring, so that it keeps its shape
  if player and player.y + player.h > 0 then
    d = math.min(d, math.sqrt((player.x + player.w / 2 - self.ringX) ^ 2 + (player.y + player.h - self.water) ^ 2))
  end
  self.hurry = 1 - d / T.near
  self.angle = self.angle + (T.slow + (T.fast - T.slow) * self.hurry) * dt
  Mob.update(self, solids, dt, player)
end

Whirligig.DO = {
  circle = function(self) self:swim() if self.hurry > 0.35 then self:go("fast") end end,
  fast = function(self) self:swim() if self.hurry < 0.3 then self:go("circle") end end,
  under = function(self) self:swim() if self.since >= T.underTime then self:go("circle") end end,
}

function Whirligig:draw()
  self.alpha = self.mode == "under" and self.state == "crawl" and 0.3 or 1
  Mob.draw(self)
end

function Whirligig:addLights(lights)
  if self:isSolidToPlayer() then lights[1] = { x = self:middle(), y = self.y, radius = 46, color = { 0.42, 0.46, 0.46 } } end
end

function Whirligig:drawGlow(lighting, ox, oy) -- the sky in its shell
  if self:isSolidToPlayer() then lighting:glowAt(self:middle() + ox, self.y + 3 + oy, 14, 0.7, 0.9, 1, 0.25) end
end

return Whirligig

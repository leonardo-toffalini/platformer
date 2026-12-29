-- The stand-in: a boss for a place where the real one isn't designed yet, for a sketch (libs/sketch.lua). A big grub that crawls from
-- wall to wall under the words BIG BOSS and hurts to touch, no more. What it does have is what the level needs of a boss: its room is shut until it is
-- beaten, and it leaves a light that gives a move. In a layout: K where it lies, and on the pane boss = "standin" and fight (libs/room.lua).
local Boss = require("libs.boss")
local cells = require("sprites.enemies.cells")

local StandIn = Boss:extend()
StandIn.gives, StandIn.learn = "doubleJump", "You can jump once more in the air"

local T = {
  health = 8, breakEvery = 99, -- nothing breaks it
  wakeTime = 0.6, metTime = 0.6,
  size = 3,                    -- times as big as the caterpillar it is drawn as
  speed = 80, angry = 1.5,     -- and that much faster once half its health is gone
  fadeTime = 1,
}
StandIn.T = T
StandIn:states({}, "crawl", nil)

function StandIn:new(spot, _, door, arena)
  self.spot, self.door, self.arena = spot, door, arena
  self.w, self.h = 48 * T.size, 20 * T.size
  self:reset()
end

function StandIn:reset() self:fresh(self.spot.x - self.w / 2, self.arena.floor - self.h, -1) end
-- once it is well inside, whichever side it came in by: the room shuts behind it
function StandIn:woken(player) return player.y > self.arena.top + 64 and player.x > self.arena.x0 + 40 and player.x + player.w < self.arena.x1 - 40 end
function StandIn:fast() return self.hp <= T.health / 2 end
function StandIn:isSolidToPlayer() return not self.UNHURT[self.state] end
function StandIn:turnOver() self:go("dying") end

function StandIn:update(solids, dt, player)
  self:before(dt, player)
  self.close = nil -- it hurts whenever it is awake
  if not self:shared(solids, dt, player) then
    if self.state == "gap" then self:go("crawl") end
    self.x = self.x + self.dir * T.speed * (self:fast() and T.angry or 1) * dt
    if self.x <= self.arena.x0 then self.dir = 1 elseif self.x + self.w >= self.arena.x1 then self.dir = -1 end
    self.x = self:within(self.x)
  end
  self:done(solids, dt, player)
end

local image, quad, font
function StandIn:draw()
  local lg, c = love.graphics, cells.caterpillar
  if not image then
    image = lg.newImage("sprites/enemies/caterpillar.png")
    quad = lg.newQuad(0, 0, c.w, c.h, image:getDimensions())
    font = lg.newFont(28)
  end
  lg.setColor(0.5, 0.45, 0.32) -- what shuts the room
  if self.wall then for _, d in ipairs({ self.door, self.arena.other }) do lg.rectangle("fill", d.x, d.y, d.w, d.h) end end
  local alpha = self.state == "dead" and 0 or self.state == "dying" and math.max(0, 1 - self.t / T.fadeTime) or 1
  if alpha > 0 then
    local f = math.floor(self.clock / c.tags.inch[3]) % c.tags.inch[2]
    quad:setViewport(f % c.wide * c.w, math.floor(f / c.wide) * c.h, c.w, c.h)
    lg.setColor(1, 1, 1, alpha)
    lg.draw(image, quad, math.floor(self:middle()), self.arena.floor, 0, self.dir * T.size, T.size, c.ox, c.oy)
    local was = lg.getFont()
    lg.setFont(font)
    lg.printf("BIG BOSS", math.floor(self:middle()) - 150, math.floor(self.y) - 62, 300, "center")
    lg.setFont(was)
  end
  lg.setColor(1, 1, 1)
end
function StandIn:drawGlow() end

return StandIn

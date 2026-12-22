local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The mole cricket hunts from below. A ridge of earth follows the frog's steps; under it, it stops, its lamp shines up
-- through the soil (the warning), and it bursts out, hands first. Then it stands dazzled, harmless and open to the
-- tongue, before it digs in again. It feels only a frog that stands on its own ground: it can't dig through wood or
-- roots, so a root to stand on is safe, and so is the air.
local Cricket = Mob:extend()
Cricket.sheet, Cricket.w, Cricket.h, Cricket.first = "mole-cricket", 90, 34, "ridge"
Cricket.SHOW = { tumble = "walk" }
Cricket.HOLD = { burst = true, dig = true }

local T = {
  feel = 280,       -- feels steps this far off
  speed = 170, homeSpeed = 60, -- the frog runs at 260
  under = 16,       -- close enough to being under the frog
  lampTime = 0.5,
  burstTime = 0.32, burstW = 48, burstH = 88, -- how wide and high it reaches as it comes out
  dazzledTime = 1.5,
  digTime = 0.33,
  rest = 0.8,       -- moves under the ground at least this long before it comes out again
}

function Cricket:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode ~= "ridge" and self.mode ~= "lamp" end
function Cricket:isHarmless() return self.mode ~= "burst" end

function Cricket:hurts(p)
  return math.abs(self:gap(p)) < (T.burstW + p.w) / 2 and p.y + p.h > self:feet() - T.burstH and p.y < self:feet()
end

Cricket.DO = {
  ridge = function(self, solids, dt, player)
    if not self:fall(solids, dt) then return end
    local gap = player and self:gap(player)
    local feels = player and player.grounded and self:shares(player) and self:sees(solids, player, gap >= 0 and 1 or -1, T.feel)
    local to = feels and gap or self.spawnX - self.x
    local step = math.min(math.abs(to), (feels and T.speed or T.homeSpeed) * dt)
    local stopped = self:ahead(solids, (to > 0 and 1 or -1) * step)
    -- it is wider than the frog: near the end of its ground it comes out as close as it can get
    if feels and math.abs(gap) < (stopped and (T.burstW + player.w) / 2 - 2 or T.under) and self.since > T.rest then self:go("lamp") Sound.play("scratch", 0.6) return end
    if step < 0.1 then return end
    self.dir = to > 0 and 1 or -1
    if not stopped then self.x = self.x + self.dir * step end
  end,
  lamp = function(self) if self.since >= T.lampTime then self:go("burst") Sound.play("crack", 0.7) end end,
  burst = function(self) if self.since >= T.burstTime then self:go("dazzled") end end,
  dazzled = function(self) if self.since >= T.dazzledTime then self:go("dig") Sound.play("scratch", 0.8) end end,
  dig = function(self) if self.since >= T.digTime then self:go("ridge") end end,
}

function Cricket:addLights(lights)
  if self.state ~= "crawl" then return end
  lights[1] = { x = self:middle(), y = self:feet() - 12, radius = 72, color = { 0.6, 0.56, 0.46 } }
end

-- its lamp: through the soil, then on its brim
function Cricket:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" or self.mode == "ridge" then return end
  local x, y, r, a = self:middle(), self:feet() - 14, 18, 0.5
  if self.mode == "lamp" then r, a = 16 + 26 * self.since / T.lampTime, 0.4 + 0.5 * self.since / T.lampTime
  elseif self.mode == "dazzled" then x, y = x + self.dir * 37, y - 10 end
  lighting:glowAt(x + ox, y + oy, r, 1, 0.65, 0.2, a)
end

return Cricket

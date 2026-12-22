local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The leech feels the frog's steps and loops toward it. Near it, it stands up and sways (the warning), then reaches. Whoever
-- it touches it drinks a light from; full, it drops off and rolls away, glowing. It only borrows: poked while it is full,
-- it gives the light back.
local Leech = Mob:extend()
Leech.sheet, Leech.w, Leech.h, Leech.first, Leech.health = "leech", 34, 22, "loop", 1
Leech.HOLD = { reach = true }
Leech.SHOW = { tumble = "roll" }

local T = {
  speed = 48,
  see = 260,
  near = 66,          -- as far as it can reach
  feelTime = 0.64,
  reachTime = 0.3, reach = 42, -- how far past its box
  wary = 1,
  drinkTime = 0.8,
  rollSpeed = 95, fullTime = 7, -- after that long the light is its own
}

function Leech:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode ~= "drink" end
function Leech:isHarmless() return self.mode == "roll" end

function Leech:hurts(p)
  local x0, x1 = self.x, self.x + self.w
  if self.mode == "reach" then if self.dir > 0 then x1 = x1 + T.reach else x0 = x0 - T.reach end end
  return p.x < x1 and p.x + p.w > x0 and p.y < self:feet() and p.y + p.h > self.y - (self.mode == "reach" and 14 or 0)
end

-- it touched the frog, which costs a light (main.lua): it holds on and drinks it
function Leech:stung() self:go("drink") Sound.play("tap", 0.5) end

function Leech:beaten(away)
  if self.mode == "roll" and self.player then self.player.hp = math.min(self.player.maxHp, self.player.hp + 1) end
  Mob.beaten(self, away)
end

Leech.DO = {
  loop = function(self, solids, dt, player)
    if not self:fall(solids, dt) then return end
    if self.appear <= 0 then
      for _, dir in ipairs({ self.dir, -self.dir }) do
        if self:sees(solids, player, dir, T.see) then
          self.dir = dir
          if self.wary <= 0 and math.abs(self:gap(player)) < T.near then self:go("feel") return end
          break
        end
      end
    end
    local step = self.dir * T.speed * dt
    if self:ahead(solids, step) then self.dir = -self.dir else self.x = self.x + step end
  end,
  feel = function(self, _, _, player)
    if player then self:face(player) end
    if self.since >= T.feelTime then self:go("reach") Sound.play("whip", 1.8) end
  end,
  reach = function(self) if self.since >= T.reachTime then self:go("loop") self.wary = T.wary end end,
  drink = function(self, _, _, player) -- on the frog's back, wherever that goes
    if player then
      self.player = player
      self.x, self.y, self.vy = player.x + player.w / 2 - self.w / 2, player.y + 6 - self.h / 2, 0
    end
    if self.since >= T.drinkTime then
      if player then self.dir = -(player.facing or 1) end
      self:go("roll")
    end
  end,
  roll = function(self, solids, dt)
    if self:fall(solids, dt) and not self:ahead(solids, self.dir * T.rollSpeed * dt) then self.x = self.x + self.dir * T.rollSpeed * dt end
    if self.since >= T.fullTime then self:go("loop") self.wary = T.wary end
  end,
}

function Leech:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" or self.mode ~= "drink" and self.mode ~= "roll" then return end
  local k = self.mode == "drink" and self.since / T.drinkTime or math.min(1, T.fullTime - self.since)
  lighting:glowAt(self:middle() + ox, self.y + self.h / 2 + oy, 34, 1, 0.85, 0.4, 0.6 * k)
end

return Leech

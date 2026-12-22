local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The water shrew never stops. It runs to and fro; when it sees the frog its nose points at it (the warning), and it
-- rushes past, biting. It has to eat all the time, and a fly will do as well: one that comes low enough over its nose is
-- eaten, and while it eats it is harmless and stands still. So lead it to a fly. The snail shell on its back turns away
-- a poke from above.
local Shrew = Mob:extend()
Shrew.sheet, Shrew.w, Shrew.h, Shrew.first = "water-shrew", 84, 32, "run"
Shrew.SHOW = { tumble = "run" }

local T = {
  speed = 190,
  margin = 26,        -- its nose and tail reach past its box
  see = 250,
  sniffTime = 0.4,
  rush = 370, rushTime = 0.75, -- faster than the frog runs
  wary = 1.1,         -- runs on at least this long before the next rush
  eatTime = 2.4,
  reachX = 60, reachUp = 90, -- how near its middle and how high over the ground a fly has to be
}

function Shrew:isHarmless() return self.mode == "eat" end
function Shrew:guard(player) if self.isDown(player) then return "bounced" end end
function Shrew:wounded() if self.mode ~= "eat" then self:go("run") self.wary = T.wary end end

function Shrew:snack(others)
  for _, e in ipairs(others or {}) do
    if e.eaten and e:isSolidToPlayer() and math.abs(e.x + e.w / 2 - self:middle()) < T.reachX and e.y + e.h > self:feet() - T.reachUp and e.y < self:feet() then return e end
  end
end

-- runs on; true if there was no more way
function Shrew:dash(solids, v, dt)
  if self:ahead(solids, self.dir * (T.margin + v * dt)) then return true end
  self.x = self.x + self.dir * v * dt
end

function Shrew:hunts(solids, dt, others)
  if not self:fall(solids, dt) then return true end
  local fly = self:snack(others)
  if fly then
    self.dir = fly.x + fly.w / 2 >= self:middle() and 1 or -1
    fly:eaten()
    self:go("eat")
    Sound.play("tap", 0.8)
    return true
  end
end

Shrew.DO = {
  run = function(self, solids, dt, player, others)
    if self:hunts(solids, dt, others) then return end
    if self.appear <= 0 and self.wary <= 0 then
      for _, dir in ipairs({ self.dir, -self.dir }) do
        if self:sees(solids, player, dir, T.see) then self.dir = dir self:go("sniff") Sound.play("scratch", 1.9) return end
      end
    end
    if self:dash(solids, T.speed, dt) then self.dir = -self.dir end
  end,
  sniff = function(self, solids, dt, _, others)
    if not self:hunts(solids, dt, others) and self.since >= T.sniffTime then self:go("bite") end
  end,
  bite = function(self, solids, dt, _, others)
    if self:hunts(solids, dt, others) then return end
    if self:dash(solids, T.rush, dt) or self.since >= T.rushTime then self:go("run") self.wary = T.wary end
  end,
  eat = function(self) if self.since >= T.eatTime then self:go("run") self.wary = T.wary end end,
}

return Shrew

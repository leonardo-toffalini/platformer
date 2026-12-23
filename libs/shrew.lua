local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The water shrew never stops. It runs to and fro; when it sees the frog its nose points at it (the warning), and it
-- rushes past, biting. Its snail shell is bigger inside than out: next it is sucked in, all of it, and the shell whirls
-- off, hopping along the ground, off walls and back at the frog. Nothing hurts it in there; a poke sends the shell the
-- other way. Then it falls out, dizzy: the time to hit it. Hit at any other time it is gone into its shell at once.
-- It has to eat all the time, and a fly will do as well: one that comes low enough over its nose is eaten, and while it
-- eats it is harmless and stands still. So lead it to a fly.
local Shrew = Mob:extend()
Shrew.sheet, Shrew.w, Shrew.h, Shrew.first, Shrew.health = "water-shrew", 84, 32, "run", 3
Shrew.SHOW = { tumble = "run" }
Shrew.HOLD = { tuck = true }

local T = {
  speed = 190,
  margin = 26,        -- its nose and tail reach past its box
  see = 250,
  sniffTime = 0.4,
  rush = 370, rushTime = 0.75, -- faster than the frog runs
  wary = 0.8,         -- runs on at least this long before the next attack
  eatTime = 2.4,
  reachX = 60, reachUp = 90, -- how near its middle and how high over the ground a fly has to be
  tuckTime = 0.42, hurtTuckTime = 0.2, -- going into its shell: the warning, and when it was hit
  whirlTime = 2.3, whirl = 310,
  hop = 480, gravity = 1500, -- the shell's hops: high enough to run under
  turns = 70,         -- where it lands, it turns back to a frog it has passed by more than this
  shellW = 32, shellH = 32,
  dizzyTime = 1.6,
}

function Shrew:respawn()
  self.w, self.h = nil, nil -- the class's
  Mob.respawn(self)
  self.lift, self.hopping, self.trick, self.short = 0, 0, false, false
end

function Shrew:isHarmless() return self.mode == "eat" or self.mode == "dizzy" or self.mode == "tuck" end
function Shrew:open() return self.mode == "eat" or self.mode == "dizzy" end

function Shrew:guard(player)
  if self.mode == "tuck" or self.mode == "whirl" then
    if self.isDown(player) then return "bounced" end
    self.dir = self:gap(player) <= 0 and 1 or -1
    return "blocked"
  end
  if self.isDown(player) and not self:open() then return "bounced" end
end

function Shrew:wounded() if not self:open() then self:tuck(true) end end

function Shrew:tuck(short)
  self.short = short
  self:go("tuck")
  Sound.play("whip", 0.6)
end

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
        if self:sees(solids, player, dir, T.see) then
          self.dir = dir
          if self.trick then self:tuck() else self:go("sniff") Sound.play("scratch", 1.9) end
          self.trick = not self.trick
          return
        end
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
  tuck = function(self, _, _, player)
    if self.since < (self.short and T.hurtTuckTime or T.tuckTime) then return end
    if player then self:face(player) end
    self.hopping, self.lift = T.hop, 0
    self:go("whirl")
    Sound.play("whip", 1.1)
  end,
  whirl = function(self, solids, dt, player)
    local lift = self.lift
    local mid, floor = self:middle(), self:feet() + lift
    self.w, self.h = nil, nil -- it needs the room of the whole shrew, to fall out in
    self.x, self.y = mid - self.w / 2, floor - self.h
    if self:dash(solids, T.whirl, dt) then self.dir = -self.dir Sound.play("tap", 1.4) end
    self.hopping = self.hopping - T.gravity * dt
    lift = lift + self.hopping * dt
    local roof = self.solidAt(solids, self:middle() - T.shellW / 2, self:feet() - lift - T.shellH, T.shellW, T.shellH)
    if roof and not roof.oneway and lift > 0 then lift, self.hopping = math.max(0, self.lift), math.min(0, self.hopping) end
    if lift <= 0 then
      lift = 0
      if self.since >= T.whirlTime then self.lift = 0 self:go("dizzy") Sound.play("thud", 1.5) return end
      self.hopping = T.hop
      if player and self:gap(player) * self.dir < -T.turns then self.dir = -self.dir end
      Sound.play("tap", 1)
    end
    mid = self:middle()
    self.w, self.h, self.lift = T.shellW, T.shellH, lift
    self.x, self.y = mid - self.w / 2, floor - self.h - lift
  end,
  dizzy = function(self, solids, dt)
    if self:fall(solids, dt) and self.since >= T.dizzyTime then self:go("run") self.wary = T.wary end
  end,
}

function Shrew:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" or self.mode ~= "tuck" and self.mode ~= "whirl" then return end
  local k = self.mode == "whirl" and 1 or math.min(1, self.since / T.hurtTuckTime)
  lighting:glowAt(self:middle() + ox, self:feet() - 17 + oy, 20 + 26 * k, 0.5, 1, 0.95, 0.6 * k)
end

return Shrew

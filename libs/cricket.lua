local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The mole cricket hunts like a shark, and the earth is its sea. Its cap and its lamp cut through the soil after the
-- frog's steps; near it, it stops, the lamp shines up through the earth (the warning), and it leaps: out of the ground,
-- in an arc to where the frog is heading, hands first, and back in. It mostly leaps twice. It is only open to the tongue in the air.
-- It feels a frog that stands on its own ground, and can't dig through wood or roots, so a root to stand on is safe:
-- there it swims to and fro below, waiting.
local Cricket = Mob:extend()
Cricket.sheet, Cricket.w, Cricket.h, Cricket.first, Cricket.health = "mole-cricket", 70, 34, "ridge", 3
Cricket.SHOW = { tumble = "walk", ridge = "swim" }

local T = {
  feel = 320,       -- feels steps this far off
  speed = 215, homeSpeed = 70, -- the frog runs at 260
  near = 80, far = 200, -- how far off the frog it likes to leap from; nearer, it swims on past first
  patience = 0.9,   -- after this long it leaps from wherever it got to
  lampTime = 0.42, againTime = 0.28, -- the warning, and for the second leap of two
  leapTime = 0.72, high = 92, deep = 45, -- how high over the ground its middle goes, and from how far below
  lands = 0.86,     -- how much of the leap is over when it comes down on the frog
  lead = 0.25,      -- leaps at where the frog will be this much later
  leapMax = 240,
  rest = 1, again = 0.12, -- swims at least this long before it leaps again: after two leaps, and after one
  boxW = 56, boxH = 44, -- in the air
  splashTime = 0.32,
}

function Cricket:respawn()
  self.w, self.h, self.cut = nil, nil, nil -- the class's
  Mob.respawn(self)
  self.rest, self.leaps, self.splashes = T.rest, 0, {}
end

function Cricket:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode == "leap" and self.y + self.h / 2 < self.floor end

function Cricket:hurts(p)
  return p.x < self.x + self.w - 6 and p.x + p.w > self.x + 6 and p.y < self.y + self.h - 6 and p.y + p.h > self.y + 6
end

function Cricket:splash() self.splashes[#self.splashes + 1] = { x = self:middle(), y = self.floor or self:feet(), t = 0 } end

-- how far it can go that way under its own ground, up to far
function Cricket:reach(solids, far)
  local dir = far >= 0 and 1 or -1
  for d = 8, math.abs(far), 8 do if self:ahead(solids, dir * d) then return dir * (d - 8) end end
  return far
end

function Cricket:jump(solids, player)
  local to = player and self:gap(player) + player.vx * T.lead or self.dir * 100
  self.floor, self.fromX = self:feet(), self:middle()
  self.far = self:reach(solids, math.max(-T.leapMax, math.min(T.leapMax, to / T.lands)))
  if self.far ~= 0 then self.dir = self.far > 0 and 1 or -1 end
  self.high = T.high
  for _, k in ipairs({ 0.3, 0.5, 0.7 }) do -- under a low roof it leaps lower
    for up = 40, T.high + 20, 8 do
      local s = self.solidAt(solids, self.fromX + self.far * k, self.floor - up, 1, 1)
      if s and not s.oneway then self.high = math.min(self.high, up - 24) break end
    end
  end
  self:splash()
  self:go("leap")
  self:fly()
  Sound.play("crack", 0.7)
end

-- puts it where it is in its leap; its box is around its middle
function Cricket:fly()
  local k = math.min(1, self.since / T.leapTime)
  self.w, self.h = T.boxW, T.boxH
  self.x = self.fromX + self.far * k - self.w / 2
  self.y = self.floor + T.deep - (self.high + T.deep) * 4 * k * (1 - k) - self.h / 2
end

function Cricket:update(solids, dt, ...)
  for i = #self.splashes, 1, -1 do
    local s = self.splashes[i]
    s.t = s.t + dt
    if s.t >= T.splashTime then table.remove(self.splashes, i) end
  end
  Mob.update(self, solids, dt, ...)
end

Cricket.DO = {
  ridge = function(self, solids, dt, player)
    if not self:fall(solids, dt) then return end
    local gap = player and self:gap(player)
    local feels = player and player.grounded and self:shares(player) and self:sees(solids, player, gap >= 0 and 1 or -1, T.feel)
    local far = gap and math.abs(gap) or 1e9
    if feels and self.appear <= 0 and self.since > self.rest and far < T.far and (far > T.near or self.since > self.rest + T.patience) then
      self:face(player)
      self:go("lamp")
      Sound.play("scratch", 0.6)
      return
    end
    local step
    if feels then
      if far > T.near then self:face(player) end -- else on past it, to turn
      step = self.dir * T.speed * dt
      if self:ahead(solids, step) then self.dir = -self.dir return end
    else -- under a frog it can't get at it goes to and fro; else home
      local waits = gap and far < T.feel and math.abs(player.y + player.h - self:feet()) < 150
      local to = waits and gap + math.sin(self.clock * 3) * 70 or self.spawnX - self.x
      step = (to > 0 and 1 or -1) * math.min(math.abs(to), (waits and T.speed * 0.6 or T.homeSpeed) * dt)
      if math.abs(step) < 0.1 or self:ahead(solids, step) then return end
      self.dir = step > 0 and 1 or -1
    end
    self.x = self.x + step
  end,
  lamp = function(self, solids, _, player)
    if self.since >= (self.leaps % 2 == 1 and T.againTime or T.lampTime) then self:jump(solids, player) end
  end,
  leap = function(self)
    self:fly()
    if self.since < T.leapTime then return end
    local x = self:middle()
    self.w, self.h = nil, nil
    self.x, self.y, self.vy = x - self.w / 2, self.floor - self.h, 0
    self.leaps = self.leaps + 1
    self.rest = self.leaps % 2 == 1 and T.again or T.rest
    self:splash()
    self:go("ridge")
    Sound.play("scratch", 0.8)
  end,
}

function Cricket:draw()
  love.graphics.setColor(1, 1, 1)
  for _, s in ipairs(self.splashes) do self:drawFrame("splash", math.min(s.t, T.splashTime - 0.01), s.x, s.y, 0, 1) end
  if self.state ~= "crawl" or self.mode ~= "leap" then Mob.draw(self) return end
  local k = self.since / T.leapTime
  local a = math.atan2(-(self.high + T.deep) * 4 * (1 - 2 * k), math.max(40, math.abs(self.far)))
  local i = math.max(0, math.min(10, math.floor(a / 0.27 + 5.5))) -- the sheet has it turned in steps of that
  self.cut = self.floor
  self:drawFrame("leap", (i + 0.5) * 0.06, self:middle(), self.y + self.h / 2 + 16)
  self.cut = nil
end

function Cricket:addLights(lights)
  if self.state ~= "crawl" then return end
  lights[1] = { x = self:middle(), y = self.mode == "leap" and self.y + self.h / 2 or self:feet() - 12, radius = self.mode == "leap" and 100 or 72, color = { 0.6, 0.56, 0.46 } }
end

-- its lamp: over the soil, through it as a warning, and in the air
function Cricket:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" then return end
  local x, y, r, a = self:middle() + self.dir * 22, self:feet() - 14, 16, 0.5
  if self.mode == "lamp" then x, r, a = self:middle(), 20 + 70 * self.since, 0.9
  elseif self.mode == "leap" then
    if self.y + self.h / 2 > self.floor then return end
    x, y, r = self:middle(), self.y + self.h / 2, 34
  end
  lighting:glowAt(x + ox, y + oy, r, 1, 0.65, 0.2, a)
end

return Cricket

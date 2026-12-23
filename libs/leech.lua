local Mob = require("libs.mob")
local Room = require("libs.room")
local Sound = require("libs.sound")

-- The leech feels the frog's steps and loops toward it. Near it, it stands up and sways (the warning), then reaches. Whoever
-- it touches it drinks a light from; full, it drops off and swells into a frog of its own, which hops away, up onto
-- ledges if it can. It has the double jump as long as it has the light. It only borrows: poked, it gives both back, and
-- left alone it forgets the shape after a while and lets them go by itself.
local Leech = Mob:extend()
Leech.sheet, Leech.w, Leech.h, Leech.first, Leech.health = "leech", 34, 22, "loop", 1
Leech.HOLD = { reach = true, ["take shape"] = true, ["give back"] = true }
local FROG = { full = true, ["take shape"] = true, sit = true, hop = true } -- it has the light
Leech.SHEETS = { full = "leech-frog", ["take shape"] = "leech-frog", sit = "leech-frog", hop = "leech-frog", ["give back"] = "leech-frog" }
Leech.SHOW = { tumble = "roll" }

local T = {
  speed = 48,
  see = 260,
  near = 66,          -- as far as it can reach
  feelTime = 0.64,
  reachTime = 0.3, reach = 42, -- how far past its box
  wary = 1,
  drinkTime = 0.8,
  fullTime = 0.36, shapeTime = 0.55,
  sitTime = 0.4,
  hopSpeed = 190, gravity = 2000, HOPS = { 780, 580, 400 }, -- how hard it can jump: the first is higher than the frog's own
  keepTime = 9,       -- then it forgets the shape
  backTime = 0.52,
}

function Leech:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode ~= "drink" end
function Leech:isHarmless() return FROG[self.mode] or self.mode == "give back" end

function Leech:hurts(p)
  local x0, x1 = self.x, self.x + self.w
  if self.mode == "reach" then if self.dir > 0 then x1 = x1 + T.reach else x0 = x0 - T.reach end end
  return p.x < x1 and p.x + p.w > x0 and p.y < self:feet() and p.y + p.h > self.y - (self.mode == "reach" and 14 or 0)
end

-- it touched the frog, which costs a light (main.lua): it holds on and drinks it
function Leech:stung() self:go("drink") Sound.play("tap", 0.5) end

function Leech:beaten(away)
  self:giveBack()
  Mob.beaten(self, away)
end

function Leech:giveBack()
  if FROG[self.mode] and self.player then self.player.hp = math.min(self.player.maxHp, self.player.hp + 1) end
end

function Leech:update(solids, dt, player, ...)
  Mob.update(self, solids, dt, player, ...)
  if self.state ~= "crawl" or not FROG[self.mode] then return end
  if player then player.airJumps = 0 end -- the leech has it
  self.kept = self.kept + dt
  if self.kept > T.keepTime and self.mode == "sit" then self:giveBack() self:go("give back") end
end

-- moves b (x, y, vx, vy) on through one moment of a hop; whether it came down on something
local function fly(b, solids, w, h, dt)
  b.vy = b.vy + T.gravity * dt
  local nx, ny = b.x + b.vx * dt, b.y + b.vy * dt
  if nx < 18 or nx + w > Room.paneW - 18 then b.vx, nx = 0, b.x end
  for _, s in ipairs(solids) do
    if not s.oneway and nx < s.x + s.w and nx + w > s.x and b.y < s.y + s.h and b.y + h > s.y then b.vx, nx = 0, b.x end
  end
  b.x = nx
  for _, s in ipairs(solids) do
    if b.x < s.x + s.w and b.x + w > s.x and ny < s.y + s.h and ny + h > s.y then
      if b.vy > 0 and b.y + h <= s.y + 1 then b.y = s.y - h return true end
      if not s.oneway then b.vy, ny = math.max(0, b.vy), b.y end
    end
  end
  b.y = ny
  return false
end

-- the hop that gets it highest, rather away from the frog, and never one that ends in a hole
function Leech:pick(solids, player)
  local best, score
  local away = player and self:gap(player) > 0 and -1 or 1
  for _, dir in ipairs({ away, -away }) do
    for _, up in ipairs(T.HOPS) do
      local b, down = { x = self.x, y = self.y, vx = dir * T.hopSpeed, vy = -up }, false
      for _ = 1, 90 do down = fly(b, solids, self.w, self.h, 1 / 60) if down or b.y > Room.paneH then break end end
      local s = self.y - b.y + (dir == away and 60 or 0)
      if down and math.abs(b.x - self.x) > 20 and (not score or s > score) then best, score = { dir, up }, s end
    end
  end
  return best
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
      self.kept = 0
      self:go("full")
    end
  end,
  full = function(self, solids, dt)
    if self:fall(solids, dt) and self.since >= T.fullTime then self:go("take shape") Sound.play("tap", 0.4) end
  end,
  ["take shape"] = function(self) if self.since >= T.shapeTime then self:go("sit") end end,
  sit = function(self, solids, dt, player)
    if not self:fall(solids, dt) or self.since < T.sitTime then return end
    local hop = self:pick(solids, player)
    if not hop then self.since = 0 return end
    self.dir, self.vx, self.vy = hop[1], hop[1] * T.hopSpeed, -hop[2]
    self:go("hop")
  end,
  hop = function(self, solids, dt)
    if fly(self, solids, self.w, self.h, dt) then self.vx, self.vy = 0, 0 self:go("sit") Sound.play("tap", 0.5) end
  end,
  ["give back"] = function(self) if self.since >= T.backTime then self:go("loop") self.wary = T.wary end end,
}

-- the hop is drawn off the ground in the sheet; here the leech itself is
local OFF, FRAME = { 0, 14, 30, 36, 24, 0 }, 0.075
function Leech:draw()
  if self.state ~= "crawl" or self.mode ~= "hop" then Mob.draw(self) return end
  local i = math.max(0, math.min(4, math.floor((self.vy + 780) / 1560 * 5)))
  love.graphics.setColor(1, 1, 1)
  self:drawFrame("hop", (i + 0.5) * FRAME, self:middle(), self:feet() + OFF[i + 1])
end

function Leech:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" or self.mode ~= "drink" and not FROG[self.mode] then return end
  local k = self.mode == "drink" and self.since / T.drinkTime or math.min(1, T.keepTime + 1 - self.kept)
  lighting:glowAt(self:middle() + ox, self.y + self.h / 2 + oy, 34, 1, 0.85, 0.4, 0.6 * k)
end

return Leech

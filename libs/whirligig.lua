local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- A ring of whirligig beetles on the water, turning where the frog wants to land, and faster the nearer it is. One alone
-- does little harm. A poke from above bounces off one and pushes it under for a moment, so the ring can be crossed from
-- back to back; one hit from the side is flung out of the ring and takes a while to find the others again.
-- Two whole rings in a pane are a pair. Kept hurrying for a while, by a frog that hangs about over one of them, they wear
-- the water through, and the same other sky shows in both: whoever drops into one comes up out of the other, thrown high.
-- The first of each ring sees to that, and draws it.
local Whirligig = Mob:extend()
Whirligig.sheet, Whirligig.w, Whirligig.h, Whirligig.first, Whirligig.health = "whirligig-beetle", 44, 18, "circle", 1
Whirligig.SHOW = { tumble = "scattered", under = "fast" }
Whirligig.COUNT = 6 -- in a ring (libs/room.lua)

local T = {
  across = 84, deep = 5,    -- half the ring, seen from the side
  slow = 1.1, fast = 2.6,   -- radians per second, with the frog far away and right over it
  near = 260,
  underTime = 0.55,
  hurries = 0.3,            -- hurrying this much...
  wears = 1.2, stays = 2.4, -- ...for this long opens the well; then it takes at most this long to close
  wide = 58,                -- its middle, to either side of the ring's
  catch = 40,               -- catches feet this far over the water, before the beetles touch them
  up = 1040,                -- how hard it throws
  openTime = 0.36, closeTime = 0.3,
}
Whirligig.HOLD = { open = true, close = true }

-- x: the middle of the ring; water: its surface; place: where in the ring it goes, 0 to 1
function Whirligig:new(x, water, place)
  self.ringX, self.water, self.angle = x, water, place * 2 * math.pi
  self.leads, self.worn, self.well, self.shut = place == 0, 0, nil, nil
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

-- the first of a ring: is the ring whole?
function Whirligig:isWhole(others)
  local n = 0
  for _, o in ipairs(others) do if o.ringX == self.ringX and o.state == "crawl" then n = n + 1 end end
  return n == Whirligig.COUNT
end

function Whirligig:wear(dt, player, others)
  if self.pair == nil then
    self.pair = false
    for _, o in ipairs(others) do if o.leads and o ~= self then self.pair = o end end
  end
  if not self.pair then return end
  local whole = self:isWhole(others) and self.pair:isWhole(others)
  self.worn = not whole and 0 or self.hurry > T.hurries and math.min(T.stays, self.worn + dt) or math.max(0, self.worn - dt)
  local open = whole and (self.worn >= T.wears or self.pair.worn >= T.wears or self.well and self.worn + self.pair.worn > 0)
  if open then self.well, self.shut = (self.well or 0) + dt, nil
  elseif self.well then self.well, self.shut = nil, 0
  elseif self.shut then self.shut = self.shut + dt if self.shut > T.closeTime then self.shut = nil end end
  if not self.well or self.well < T.openTime or not player or player.vy <= 0 then return end
  local feet = player.y + player.h
  if math.abs(player.x + player.w / 2 - self.ringX) < T.wide and feet > self.water - T.catch and feet < self.water + 10 then
    player.x, player.y = self.pair.ringX - player.w / 2, self.water - T.catch - 4 - player.h
    player:spring(T.up)
    for _, r in ipairs({ self, self.pair }) do r.worn, r.well, r.shut = 0, nil, 0 end
    Sound.play("wellThrow")
  end
end

function Whirligig:update(solids, dt, player, _, others)
  local d = T.near -- all of them reckon with the middle of the ring, so that it keeps its shape
  if player and player.y + player.h > 0 then
    d = math.min(d, math.sqrt((player.x + player.w / 2 - self.ringX) ^ 2 + (player.y + player.h - self.water) ^ 2))
  end
  self.hurry = 1 - d / T.near
  self.angle = self.angle + (T.slow + (T.fast - T.slow) * self.hurry) * dt
  if self.leads then self:wear(dt, player, others or {}) end
  Mob.update(self, solids, dt, player)
end

Whirligig.DO = {
  circle = function(self) self:swim() if self.hurry > 0.35 then self:go("fast") end end,
  fast = function(self) self:swim() if self.hurry < 0.3 then self:go("circle") end end,
  under = function(self) self:swim() if self.since >= T.underTime then self:go("circle") end end,
}

function Whirligig:draw()
  if self.well or self.shut then
    love.graphics.setColor(1, 1, 1)
    local tag = self.shut and "close" or self.well < T.openTime and "open" or "well"
    self:drawFrame(tag, self.shut or self.well, self.ringX, self.water + 1, 0, 1, nil, "sky-well")
  end
  self.alpha = self.mode == "under" and self.state == "crawl" and 0.3 or 1
  Mob.draw(self)
end

function Whirligig:addLights(lights)
  if self:isSolidToPlayer() then lights[1] = { x = self:middle(), y = self.y, radius = 46, color = { 0.42, 0.46, 0.46 } } end
end

function Whirligig:drawGlow(lighting, ox, oy) -- the sky in its shell
  if self.well then lighting:glowAt(self.ringX + ox, self.water - 12 + oy, 110, 0.4, 0.6, 1, 0.6 * math.min(1, self.well / T.openTime)) end
  if self:isSolidToPlayer() then lighting:glowAt(self:middle() + ox, self.y + 3 + oy, 14, 0.7, 0.9, 1, 0.25) end
end

return Whirligig

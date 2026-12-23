local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The crested newt can't be hurried. He struts up and down; when the frog is close he rears up, his orange belly showing
-- (the warning), and sways, and where the frog stood a patch of poison wells up for a few seconds. Only the belly is
-- soft, so he can be hurt while he is up; the rest of the time the tongue glances off, and the crest stings.
-- Where there is room for her, his partner rises out of the poison in green flame and dances with him, the frog between
-- them. At the end they shut their eyes, and their crests join in an arch of fire: stay low. She can't be hurt, but a
-- poke in his belly breaks the dance.
local Newt = Mob:extend()
Newt.sheet, Newt.w, Newt.h, Newt.first, Newt.health, Newt.respawnTime = "crested-newt", 96, 36, "strut", 3, 8
Newt.SHOW = { tumble = "strut" }
Newt.HOLD = { rear = true, call = true, ["she rises"] = true, join = true, alone = true }
Newt.SHEETS = { call = "newt-partner", ["she rises"] = "newt-partner", dance = "newt-partner", join = "newt-partner", alone = "newt-partner" }

local T = {
  speed = 36,
  margin = 26,
  see = 170,
  rearTime = 0.45,
  swayTime = 1.3,
  far = 150,         -- how far in front of him she rises (tools/spriteGen/powers/newt.js)
  callTime = 0.36, riseTime = 0.48, danceTime = 1.56, aloneTime = 0.6,
  joinTime = 0.7, shutTime = 0.25, -- their eyes are shut this long before the arch burns
  arch = { 26, 124, 74, 136 }, -- from and to in front of him, and how low and high over the ground
  wary = 1.4,
  patchW = 84, patchH = 9,
  patchTime = 4, fadeTime = 0.32, -- of that, how long it still shows when it no longer hurts
}

function Newt:respawn()
  Mob.respawn(self)
  self.patch = nil
end

function Newt:open() return self.mode ~= "strut" end
function Newt:guard(player) if not self:open() or self.isDown(player) or self.dir * self:gap(player) < 0 then return "blocked" end end

function Newt:hurts(p)
  if p.x < self.x + self.w and p.x + p.w > self.x and p.y < self:feet() and p.y + p.h > self.y then return true end
  if self.mode == "join" and self.since > T.shutTime then
    local d, a = self.dir * (p.x + p.w / 2 - self:middle()), T.arch
    if d > a[1] and d < a[2] and p.y < self:feet() - a[3] and p.y + p.h > self:feet() - a[4] then return true end
  end
  local k = self.patch
  return k ~= nil and k.t > T.fadeTime and math.abs(p.x + p.w / 2 - k.x) < (T.patchW + p.w) / 2 - 6 and p.y + p.h > k.y - T.patchH and p.y < k.y
end

function Newt:update(solids, dt, ...)
  local k = self.patch
  if k then k.t = k.t - dt if k.t <= 0 then self.patch = nil end end
  Mob.update(self, solids, dt, ...)
end

-- is there ground for her to stand on, and room over it?
function Newt:roomForHer(solids)
  local x, feet = self:middle() + self.dir * T.far, self:feet()
  return self.solidAt(solids, x - 20, feet + 1, 1, 2) and self.solidAt(solids, x + 20, feet + 1, 1, 2) and not self.solidAt(solids, x - 20, feet - 100, 40, 98)
end

function Newt:wounded()
  if self.SHEETS[self.mode] then self:go("alone") Sound.play("snuff", 1.4) end
end

local function after(time, mode, sound)
  return function(self) if self.since >= time then self:go(mode) if sound then Sound.play(sound, 0.7) end if mode == "strut" then self.wary = T.wary end end end
end

Newt.DO = {
  strut = function(self, solids, dt, player)
    if not self:fall(solids, dt) then return end
    if self.wary <= 0 and self.appear <= 0 then
      for _, dir in ipairs({ self.dir, -self.dir }) do
        if self:sees(solids, player, dir, T.see) then
          self.dir, self.spot = dir, player.x + player.w / 2
          self:go("rear")
          Sound.play("scratch", 0.9)
          return
        end
      end
    end
    if self:ahead(solids, self.dir * (T.margin + T.speed * dt)) then self.dir = -self.dir else self.x = self.x + self.dir * T.speed * dt end
  end,
  rear = function(self, solids)
    if self.since < T.rearTime then return end
    self.patch = { x = self.spot, y = self:feet(), t = T.patchTime }
    self:go(self:roomForHer(solids) and "call" or "sway")
    Sound.play("tap", 0.5)
  end,
  sway = after(T.swayTime, "strut"),
  call = after(T.callTime, "she rises"),
  ["she rises"] = after(T.riseTime, "dance"),
  dance = after(T.danceTime, "join", "whip"),
  join = after(T.joinTime, "strut"),
  alone = after(T.aloneTime, "strut"),
}

function Newt:draw()
  local k = self.patch
  if k and self.state == "crawl" then -- its last two frames are it drying up
    love.graphics.setColor(1, 1, 1)
    self:drawFrame("poison", k.t > T.fadeTime and (T.patchTime - k.t) % 0.64 or 0.64 + T.fadeTime - k.t, k.x, k.y, 0, 1, nil, "crested-newt")
  end
  Mob.draw(self)
end

function Newt:drawGlow(lighting, ox, oy)
  if self.state ~= "crawl" then return end
  if self:open() then lighting:glowAt(self:middle() + self.dir * 22 + ox, self:feet() - 34 + oy, 40, 1, 0.55, 0.1, 0.35) end
  if self.SHEETS[self.mode] and self.mode ~= "call" then
    lighting:glowAt(self:middle() + self.dir * T.far + ox, self:feet() - 50 + oy, 70, 0.5, 1, 0.3, 0.35)
    if self.mode == "join" then lighting:glowAt(self:middle() + self.dir * T.far / 2 + ox, self:feet() - 105 + oy, 80, 0.7, 1, 0.3, 0.5) end
  end
  if self.patch then lighting:glowAt(self.patch.x + ox, self.patch.y - 6 + oy, 46, 0.6, 1, 0.2, 0.3 * math.min(1, self.patch.t)) end
end

return Newt

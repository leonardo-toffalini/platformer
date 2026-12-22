local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The grass snake, an elite: there is one, and it plays dead. It lies on its back with its tongue out until the frog comes
-- close or has walked past it; then it rears up, draws its neck back into an S (the warning), and strikes in a long
-- straight line. Its scales turn the tongue away: only the head is soft, stretched out after a strike. Nearly beaten it
-- plays dead again. One more poke and it gives up and slides away; wait, and it strikes again.
local Snake = Mob:extend()
Snake.sheet, Snake.first, Snake.health, Snake.respawnTime, Snake.elite = "grass-snake", "play dead", 5, nil, true
Snake.w, Snake.h = 150, 26
Snake.SHOW = { sway = "sway", spent = "strike", tumble = "slide" }
Snake.HOLD = { ["draw back"] = true, strike = true }

-- its box in each mode: from and to, in front of its middle, and how high
local BOX = {
  ["play dead"] = { -95, 85, 26 }, sway = { -65, 62, 78 }, ["draw back"] = { -65, 62, 78 }, strike = { -65, 62, 78 }, spent = { -65, 145, 92 },
}
local T = {
  wakes = 105,        -- the frog this near its middle wakes it
  strikes = 250,      -- it strikes at a frog this near; further away it only watches
  forget = 420,       -- and lies down again when it is further than this
  swayTime = 0.7,
  drawTime = 0.45,
  strikeTime = 0.2, reach = 172, high = 80, low = 12, -- how far in front of its middle, and between which heights
  spentTime = 1.1,
  deadTime = 3,       -- lies beaten this long before it tries again
  slideSpeed = 130, slideTime = 1.6,
}

function Snake:new(x, y)
  self.cx, self.floor = x, y
  Mob.new(self, x, y)
end

function Snake:respawn()
  Mob.respawn(self)
  self.passed = false
end

-- it stays where it lies, so its box is only what can be hit and touched
function Snake:go(mode)
  Mob.go(self, mode)
  local b = BOX[mode]
  self.w, self.h = b[2] - b[1], b[3]
  self.x, self.y = self.cx + (self.dir > 0 and b[1] or -b[2]), self.floor - self.h
end

function Snake:isHarmless() return self.mode == "play dead" or self.mode == "spent" end
function Snake:turn(player) self.dir = player.x + player.w / 2 >= self.cx and 1 or -1 end

function Snake:guard()
  if self.mode ~= "play dead" and self.mode ~= "spent" then return "blocked" end
end

function Snake:wounded(player)
  if self.hp == 1 then self:go("play dead") Sound.play("thud", 1.3)
  elseif self.mode == "play dead" then self:turn(player) self:go("sway") end
end

function Snake:beaten(away) -- it leaves rather than dies
  self.state, self.since, self.dir = "tumble", 0, away
end

function Snake:hurts(p)
  if self.mode == "strike" then
    local d = self.dir * (p.x + p.w / 2 - self.cx)
    if d > 0 and d - p.w / 2 < T.reach and p.y + p.h > self.floor - T.high and p.y < self.floor - T.low then return true end
  end
  return p.x < self.x + self.w and p.x + p.w > self.x and p.y < self.floor and p.y + p.h > self.y
end

function Snake:update(solids, dt, player)
  if self.state ~= "tumble" then Mob.update(self, solids, dt, player) return end
  self.since, self.clock = self.since + dt, self.clock + dt
  if self.since < T.slideTime then self.cx = self.cx + self.dir * T.slideSpeed * dt self.x = self.cx - self.w / 2 end
end

-- how far off a frog on its mat is, nil for one that is above or below it
function Snake:far(player)
  if not player or math.abs(player.y + player.h - self.floor) > 130 then return nil end
  return math.abs(player.x + player.w / 2 - self.cx)
end

Snake.DO = {
  ["play dead"] = function(self, _, _, player)
    local far = self:far(player)
    if self.hp == 1 and self.since < T.deadTime then return end
    if far and far < T.wakes and self.since > 0.3 then self:turn(player) self:go("sway") Sound.play("whip", 0.5) end
  end,
  sway = function(self, _, _, player)
    local far = self:far(player)
    if far and far >= 20 and (player.x + player.w / 2 - self.cx) * self.dir < 0 then self:turn(player) self:go("sway") return end
    if self.since < T.swayTime then return end
    if far and far < T.strikes then self:go("draw back") Sound.play("scratch", 0.7)
    elseif not far and self.since > 3 or far and far > T.forget then self:go("play dead") end
  end,
  ["draw back"] = function(self) if self.since >= T.drawTime then self:go("strike") Sound.play("whip", 0.8) end end,
  strike = function(self) if self.since >= T.strikeTime then self:go("spent") end end,
  spent = function(self) if self.since >= T.spentTime then self:go("sway") end end,
}

function Snake:draw()
  if self.state == "tumble" and self.since > T.slideTime then return end
  local tag = self.state == "tumble" and "slide" or self.SHOW[self.mode] or self.mode
  love.graphics.setColor(1, 1, 1, self.state == "tumble" and math.min(1, (T.slideTime - self.since) * 2.5) or 1)
  self:drawFrame(tag, self.mode == "spent" and self.state ~= "tumble" and 1 or self.since, self.cx, self.floor)
  love.graphics.setColor(1, 1, 1)
end

function Snake:addLights(lights)
  if self.state == "crawl" then lights[1] = { x = self.cx, y = self.floor - 40, radius = 130, color = { 0.62, 0.62, 0.52 } } end
end

function Snake:drawGlow(lighting, ox, oy) -- its marigolds never close, not even when it is dead
  if self.state ~= "crawl" then return end
  local up = self.mode == "sway" or self.mode == "draw back"
  lighting:glowAt(self.cx + self.dir * (up and 32 or self.mode == "play dead" and 62 or 100) + ox, self.floor - (up and 128 or self.mode == "play dead" and 14 or 76) + oy, 26, 1, 0.75, 0.2, 0.3)
end

return Snake

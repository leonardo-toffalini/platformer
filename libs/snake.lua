local Mob = require("libs.mob")
local Sound = require("libs.sound")

-- The grass snake, an elite: there is one, and it plays dead. It lies on its back with its tongue out until the frog comes
-- close or has walked past it; then it rears up, draws its neck back into an S (the warning), and strikes in a long
-- straight line. Its scales turn the tongue away: only the head is soft, stretched out after a strike.
-- Hurt, it plays dead again, twice in the fight, and that is a trick: it slides out of its skin into the reeds, and the
-- empty skin, pale and full of holes, gets up and fights without it. One hit after its strike and the skin falls to
-- flakes; but only the snake itself can be hurt, where its yellow flowers show low at the other end of the mat.
local Snake = Mob:extend()
Snake.sheet, Snake.first, Snake.health, Snake.respawnTime, Snake.elite = "grass-snake", "play dead", 5, nil, true
Snake.w, Snake.h = 150, 26
Snake.SHOW = { sway = "sway", spent = "strike", tumble = "slide" }
Snake.HOLD = { ["draw back"] = true, strike = true, ["slip out"] = true, ["get up"] = true, crumple = true }

-- its box in each mode: from and to, in front of its middle, and how high
local BOX = {
  ["play dead"] = { -95, 85, 26 }, sway = { -65, 62, 78 }, ["draw back"] = { -65, 62, 78 }, strike = { -65, 62, 78 }, spent = { -65, 145, 92 },
  ["slip out"] = { -95, 85, 26 }, ["get up"] = { -65, 62, 78 }, crumple = { -65, 62, 78 },
}
local T = {
  wakes = 105,        -- the frog this near its middle wakes it
  strikes = 250,      -- it strikes at a frog this near; further away it only watches
  forget = 420,       -- and lies down again when it is further than this
  swayTime = 0.7,
  drawTime = 0.45,
  strikeTime = 0.2, reach = 172, high = 80, low = 12, -- how far in front of its middle, and between which heights
  spentTime = 1.1,
  deadTime = 0.9,     -- plays dead this long before it slips out of its skin: until then it is still in there
  slipTime = 0.65, getUpTime = 0.26, crumpleTime = 0.52,
  hides = 125,        -- how far from the middle of its mat it hides, on the side away from its skin
  slideSpeed = 130, slideTime = 1.6,
}

-- the snake itself while its skin fights: only its flowers show. A poke there hurts it
local Hidden = Mob:extend()
Hidden.sheet, Hidden.elite, Hidden.w, Hidden.h = "grass-snake", true, 90, 30
function Hidden:new(snake) self.snake, self.hp, self.dir, self.clock = snake, snake.hp, 1, 0 self:place() end
function Hidden:place()
  local s = self.snake
  local k = s.husk and math.min(1, s.slid / T.slipTime) or 1
  self.cx = s.from + (s.hideX - s.from) * k
  self.x, self.y, self.dir, self.there = self.cx - self.w / 2, s.floor - self.h, s.hideX >= s.from and 1 or -1, k >= 1
end
function Hidden:isSolidToPlayer() return self.snake.husk and self.there and self.snake.mode ~= "crumple" end
function Hidden:isHarmless() return true end
function Hidden:hit(player)
  if not self:isSolidToPlayer() then return false end
  self.snake:found(player)
  self.hp = self.snake.hp
  return true
end
function Hidden:update(_, dt) self.clock = self.clock + dt if self.snake.husk then self:place() end end
function Hidden:draw()
  if not self.snake.husk then return end
  love.graphics.setColor(0.6, 0.62, 0.62, self.there and 0.55 or 1) -- low in the reeds, in the dark
  self:drawFrame("slide", self.there and 0 or self.clock, self.cx, self.snake.floor)
  love.graphics.setColor(1, 1, 1)
end
function Hidden:addLights() end
function Hidden:drawGlow(lighting, ox, oy)
  if self.snake.husk then lighting:glowAt(self.cx + self.dir * 45 + ox, self.snake.floor - 14 + oy, 24, 1, 0.78, 0.2, 0.55 + 0.15 * math.sin(self.clock * 3)) end
end

function Snake:new(x, y)
  self.cx, self.homeX, self.floor = x, x, y
  Mob.new(self, x, y)
end

function Snake:respawn()
  self.husk, self.sheds = false, 0
  Mob.respawn(self)
end

-- it stays where it lies, so its box is only what can be hit and touched
function Snake:go(mode)
  Mob.go(self, mode)
  local b = BOX[mode]
  self.w, self.h = b[2] - b[1], b[3]
  self.x, self.y = self.cx + (self.dir > 0 and b[1] or -b[2]), self.floor - self.h
end

local TAME = { ["play dead"] = true, spent = true, ["slip out"] = true, ["get up"] = true, crumple = true }
function Snake:isHarmless() return TAME[self.mode] or false end
function Snake:isSolidToPlayer() return Mob.isSolidToPlayer(self) and self.mode ~= "crumple" end
function Snake:turn(player) self.dir = player.x + player.w / 2 >= self.cx and 1 or -1 end

function Snake:guard()
  if not TAME[self.mode] then return "blocked" end
  if self.husk then self:crumple() return "bounced" end
end

function Snake:crumple() self:go("crumple") Sound.play("crack", 1.6) end

-- poked where it hides: the skin falls, and it has to come out
function Snake:found(player)
  self.hp = self.hp - player:attackDamage()
  if self.hp > 0 then self:crumple() return end
  self.husk, self.cx = false, self.hideX
  self:beaten(player.x + player.w / 2 <= self.cx and 1 or -1)
end

function Snake:wounded(player)
  if self.sheds == 0 and self.hp <= 3 or self.sheds == 1 and self.hp == 1 then
    self.sheds = self.sheds + 1
    self.shedding = true
    self:go("play dead")
    Sound.play("thud", 1.3)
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

function Snake:update(solids, dt, player, perches, others)
  if self.husk then self.slid = self.slid + dt end
  if self.state ~= "tumble" then Mob.update(self, solids, dt, player, perches, others) return end
  self.since, self.clock = self.since + dt, self.clock + dt
  if self.since < T.slideTime then self.cx = self.cx + self.dir * T.slideSpeed * dt self.x = self.cx - self.w / 2 end
end

-- how far off a frog on its mat is, nil for one that is above or below it
function Snake:far(player)
  if not player or math.abs(player.y + player.h - self.floor) > 130 then return nil end
  return math.abs(player.x + player.w / 2 - self.cx)
end

Snake.DO = {
  ["play dead"] = function(self, _, _, player, others)
    local far = self:far(player)
    if self.shedding then
      if self.since < T.deadTime then return end
      self.shedding, self.husk, self.slid, self.from = false, true, 0, self.cx
      self.hideX = self.homeX + (self.cx > self.homeX and -1 or self.cx < self.homeX and 1 or -self.dir) * T.hides
      if not self.hidden then self.hidden = Hidden(self) others[#others + 1] = self.hidden end
      self:go("slip out")
      Sound.play("scratch", 0.6)
      return
    end
    if far and far < T.wakes and self.since > 0.3 then self:turn(player) self:go("sway") Sound.play("whip", 0.5) end
  end,
  ["slip out"] = function(self) if self.since >= T.slipTime then self:go("get up") end end,
  ["get up"] = function(self, _, _, player) if self.since >= T.getUpTime then if player then self:turn(player) end self:go("sway") Sound.play("whip", 0.5) end end,
  crumple = function(self, _, _, player) -- and the snake itself rises where it hid
    if self.since < T.crumpleTime then return end
    self.husk, self.cx = false, self.hideX
    if player then self:turn(player) end
    self:go("sway")
    Sound.play("whip", 0.5)
  end,
  sway = function(self, _, _, player)
    local far = self:far(player)
    if far and far >= 20 and (player.x + player.w / 2 - self.cx) * self.dir < 0 then self:turn(player) self:go("sway") return end
    if self.since < T.swayTime then return end
    if far and far < T.strikes then self:go("draw back") Sound.play("scratch", 0.7)
    elseif not far and self.since > 3 or far and far > T.forget and not self.husk then self:go("play dead") end
  end,
  ["draw back"] = function(self) if self.since >= T.drawTime then self:go("strike") Sound.play("whip", 0.8) end end,
  strike = function(self) if self.since >= T.strikeTime then self:go("spent") end end,
  spent = function(self) if self.since >= T.spentTime then self:go("sway") end end,
}

function Snake:draw()
  if self.state == "tumble" and self.since > T.slideTime then return end
  local tag = self.state == "tumble" and "slide" or self.SHOW[self.mode] or self.mode
  if self.husk then
    love.graphics.setColor(1, 1, 1)
    self:drawFrame(self.mode == "draw back" and "get up" or tag, tag == "draw back" and 0 or self.since, self.cx, self.floor, nil, nil, nil, "snake-husk")
    return
  end
  love.graphics.setColor(1, 1, 1, self.state == "tumble" and math.min(1, (T.slideTime - self.since) * 2.5) or 1)
  self:drawFrame(tag, self.mode == "spent" and self.state ~= "tumble" and 1 or self.since, self.cx, self.floor)
  love.graphics.setColor(1, 1, 1)
end

function Snake:addLights(lights)
  if self.state == "crawl" then lights[1] = { x = self.cx, y = self.floor - 40, radius = 130, color = { 0.62, 0.62, 0.52 } } end
end

function Snake:drawGlow(lighting, ox, oy) -- its marigolds never close, not even when it is dead
  if self.state ~= "crawl" or self.husk then return end -- dry on the skin
  local up = self.mode == "sway" or self.mode == "draw back"
  lighting:glowAt(self.cx + self.dir * (up and 32 or self.mode == "play dead" and 62 or 100) + ox, self.floor - (up and 128 or self.mode == "play dead" and 14 or 76) + oy, 26, 1, 0.75, 0.2, 0.3)
end

return Snake

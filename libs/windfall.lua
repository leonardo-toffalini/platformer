local Object = require("libs.classic")
local Decor = require("libs.decor")
local Sound = require("libs.sound")

-- Windfall ($ in a layout): what has fallen across a way and shuts it, until the tongue has hit it a few times, from whichever side. Each hit
-- shakes it and breaks pieces off; the last one bursts it. Then the way is open for good, with a little of it left lying there, until the
-- game is started again. Nothing is said about it: it is dry, splintered wood that fills its whole opening, unlike the felled logs of
-- libs/obstacle.lua, which stay. The art is tools/spriteGen/windfall.js, whose pictures are counted here.
local Windfall = Object:extend()

local CELL, COLS, ROWS = 32, 30, 20
local SIZES = { ["2x3"] = 0 } -- the sizes there is art for, in cells: a trunk, which reaches a little past them on both sides
local ASIDE = 10 -- and further to the right
local OPEN, LUMP, BARK, TWIG, SPLINTER, LEAF = 3, 4, 7, 9, 11, 12
local FLAT = { [LUMP] = 18, [LUMP + 1] = 15, [LUMP + 2] = 9 } -- how high the middle of a piece lies over the ground; the others 4
local DUST = { 0.72, 0.62, 0.48 }
local T = {
  hits = 3,                              -- pokes until it is open; a swipe counts as two
  shake = 0.26, far = 7,                 -- how long it shakes after a hit, and how far it is knocked at first
  freeze = 0.06, burst = 0.11,           -- the game stands still this long at a hit, and at the last
  quake = 0.18,                          -- how long the screen shakes at the last
  gravity = 1300, lies = 2.5, fade = 0.8, -- the pieces: how long they lie there, and then go
}
Windfall.T = T

local function rnd(a, b) return a + (b - a) * love.math.random() end

-- where they are in a pane's cells: { x, y, w, h } in its pixels
function Windfall.find(cells)
  local list = {}
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    if cells[r][c] == "$" and cells[r][c - 1] ~= "$" and (r == 0 or cells[r - 1][c] ~= "$") then
      local w, h = 1, 1
      while cells[r][c + w] == "$" do w = w + 1 end
      while cells[r + h] and cells[r + h][c] == "$" do h = h + 1 end
      assert(SIZES[w .. "x" .. h], ("no windfall of %dx%d cells (column %d, row %d)"):format(w, h, c, r))
      list[#list + 1] = { x = c * CELL, y = r * CELL, w = w * CELL, h = h * CELL, frame = SIZES[w .. "x" .. h] }
    end
  end end
  return list
end

-- block: what the frog collides with while it is shut (main.lua puts it into the pane's collision, and takes it out)
function Windfall:new(o, block)
  self.x, self.y, self.w, self.h, self.frame, self.block = o.x, o.y, o.w, o.h, o.frame, block
  self:reset()
end

function Windfall:reset() self.taken, self.open, self.t, self.dir, self.bits, self.dust = 0, false, 99, 1, {}, {} end

-- for combatIn() in main.lua: the tongue can hit it while it is shut, and it never hurts
function Windfall:isSolidToPlayer() return not self.open end
function Windfall:isHarmless() return true end

function Windfall:throw(frame, x, y, speed, up)
  self.bits[#self.bits + 1] = { frame = frame, x = x, y = y, vx = self.dir * speed, vy = -up, a = rnd(-0.5, 0.5), va = self.dir * rnd(3, 9), t = 0, flat = FLAT[frame] or 4 }
end
function Windfall:puff(x, y, n, wide, high)
  for _ = 1, n do
    self.dust[#self.dust + 1] = { x = x + rnd(-wide, wide), y = y + rnd(-high, high), vx = self.dir * rnd(-20, 90), vy = rnd(-60, 10), t = 0, life = rnd(0.35, 0.9), size = rnd(0, 1) < 0.3 and 6 or 4 }
  end
end

-- "wood": hit; "open": that was the last one it took
function Windfall:hit(player)
  local px, py = player.x + player.w / 2, player.y + player.h / 2
  self.dir = px < self.x + self.w / 2 and 1 or -1 -- the way it is knocked
  self.taken, self.t = self.taken + player:attackDamage(), 0
  local x, y = self.dir > 0 and self.x + 14 or self.x + self.w - 14, math.max(self.y + 16, math.min(py, self.y + self.h - 16))
  if self.taken < T.hits then -- what comes off flies back past the frog, and up
    for _ = 1, 5 do self:throw(SPLINTER, x, y, rnd(-240, 40), rnd(80, 330)) end
    for _ = 1, 3 do self:throw(LEAF, x + rnd(-10, 30), y - 20, rnd(-120, 90), rnd(40, 220)) end
    self:throw(TWIG + self.taken % 2, x, y - 16, rnd(-190, -90), rnd(200, 300))
    self:throw(BARK + self.taken % 2, x, y, rnd(-150, -60), rnd(150, 260))
    self:puff(x, y, 9, 12, 14)
    Sound.play("crack", 0.72 + 0.12 * self.taken)
    return "wood"
  end
  self.open = true
  local mx, my = self.x + self.w / 2, self.y + self.h / 2
  self:throw(LUMP, mx + self.dir * 14, my - 10, rnd(150, 210), rnd(170, 230)) -- away from the frog
  self:throw(LUMP + 1, mx, my + 12, rnd(230, 300), rnd(230, 300))
  self:throw(LUMP + 2, mx - self.dir * 16, my, rnd(60, 110), rnd(280, 350))
  for i = 1, 4 do self:throw(BARK + i % 2, mx + rnd(-36, 36), my + rnd(-34, 20), rnd(-120, 330), rnd(100, 380)) end
  for i = 1, 5 do self:throw(TWIG + i % 2, mx + rnd(-36, 36), my + rnd(-40, 20), rnd(-140, 320), rnd(100, 380)) end
  for _ = 1, 12 do self:throw(SPLINTER, mx + rnd(-30, 30), my + rnd(-34, 34), rnd(-220, 420), rnd(60, 440)) end
  for _ = 1, 7 do self:throw(LEAF, mx + rnd(-40, 40), my - rnd(0, 40), rnd(-120, 200), rnd(40, 260)) end
  self:puff(mx, my, 34, 44, 42)
  Sound.play("crack", 0.6)
  Sound.play("thud", 0.9)
  Sound.play("rustle", 0.8)
  return "open"
end

-- the top of the ground a piece at x, coming down from y0 to y, lands on. Past the pane's sides it goes on as it is at the foot
local function ground(self, solids, x, y0, y)
  if x < 0 or x > COLS * CELL then local foot = self.y + self.h return y0 <= foot and y >= foot and foot or nil end
  for _, s in ipairs(solids) do
    if s ~= self.block and x >= s.x and x <= s.x + s.w and y0 <= s.y + 1 and y >= s.y then return s.y end
  end
end

function Windfall:update(solids, dt)
  self.t = self.t + dt
  for i = #self.bits, 1, -1 do
    local b = self.bits[i]
    b.t = b.t + dt
    if not b.down then
      if b.frame == LEAF then b.vx, b.vy = b.vx * (1 - 2 * dt) + math.cos(b.t * 7) * 5, math.min(b.vy + 500 * dt, 60)
      else b.vy = b.vy + T.gravity * dt end
      local under = b.y + b.flat
      b.x, b.y, b.a = b.x + b.vx * dt, b.y + b.vy * dt, b.a + b.va * dt
      local top = b.vy > 0 and ground(self, solids, b.x, under, b.y + b.flat)
      if top then
        b.y = top - b.flat
        if b.vy > 170 and b.frame ~= LEAF then
          if b.flat > 4 then Sound.play("tap", b.flat > 10 and 0.6 or 0.8) self:puff(b.x, top - 4, 4, 14, 2) end
          b.vx, b.vy, b.va = b.vx * 0.5, -b.vy * 0.3, b.va * 0.4
        else b.down, b.a = true, math.floor(b.a / math.pi + 0.5) * math.pi end -- it comes to lie on its side
      end
    end
    if b.t > T.lies + T.fade then table.remove(self.bits, i) end
  end
  for i = #self.dust, 1, -1 do
    local d = self.dust[i]
    d.t = d.t + dt
    d.x, d.y, d.vx, d.vy = d.x + d.vx * dt, d.y + d.vy * dt, d.vx * (1 - 3 * dt), d.vy * (1 - 3 * dt)
    if d.t > d.life then table.remove(self.dust, i) end
  end
end

function Windfall:draw()
  local lg = love.graphics
  local x, foot = self.x + self.w / 2 + ASIDE, self.y + self.h
  lg.setColor(1, 1, 1)
  if self.open then Decor.sprite("windfall", self.frame + OPEN, x, foot)
  else
    local k = math.max(0, 1 - self.t / T.shake)
    local hits = math.min(OPEN - 1, math.ceil(self.taken * OPEN / T.hits)) -- which picture, however many hits it takes
    Decor.sprite("windfall", self.frame + hits, x + self.dir * T.far * k * k * math.cos(self.t * 48), foot)
  end
  for _, b in ipairs(self.bits) do
    lg.setColor(1, 1, 1, math.min(1, (T.lies + T.fade - b.t) / T.fade))
    Decor.sprite("windfall", b.frame, b.x, b.y, false, b.a)
  end
  for _, d in ipairs(self.dust) do
    lg.setColor(DUST[1], DUST[2], DUST[3], 0.55 * (1 - d.t / d.life))
    lg.rectangle("fill", math.floor(d.x / 2) * 2, math.floor(d.y / 2) * 2, d.size, d.size)
  end
  lg.setColor(1, 1, 1)
end

-- a faint light on it while it is shut, so that it is seen in the dark
function Windfall:addLights(list)
  if not self.open then list[#list + 1] = { x = self.x + self.w / 2, y = self.y + self.h * 0.6, radius = 130, color = { 0.62, 0.57, 0.46 } } end
end
function Windfall:drawGlow() end

function Windfall:drawDebug()
  if self.open then return end
  love.graphics.setColor(0, 1, 1)
  love.graphics.rectangle("line", self.x, self.y, self.w, self.h)
  love.graphics.setColor(1, 1, 1)
end

return Windfall

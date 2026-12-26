-- A firefly lantern shrine: the checkpoint. Its lantern hangs from a carved post (sprites/shrine,
-- tools/spriteGen) and sways a little. It is empty until the frog first reaches it; then fireflies
-- spiral up out of the reeds into it and it lights up. Only the current checkpoint stays lit: one
-- visited before glows dimly.
local Shrine = {}
Shrine.__index = Shrine

local CELL_W, CELL_H = 96, 128
local PIVOT_X, PIVOT_Y = 68, 20 -- the rope's top in the lantern cells, where it sways from
local LANTERN_Y = 40           -- the lantern's middle, below the pivot
local FILL_FLIES = 9           -- fireflies that fly in when it lights up
local ORBIT_FLIES = 5          -- fireflies circling a lit lantern
local DIM = 0.1                -- how much a visited lantern still glows
local SOUL, SOUL_FLIES = 0.3, 5 -- what each knot's freed lights add to that, and how many of them circle it

local sheet, quads
local function load()
  if sheet then return end
  sheet = love.graphics.newImage("sprites/shrine/lantern.png")
  quads = {}
  for i = 0, 54 do quads[i] = love.graphics.newQuad(i % 9 * CELL_W, math.floor(i / 9) * CELL_H, CELL_W, CELL_H, sheet:getDimensions()) end
end
-- the post, then the lantern, nine pictures of each kind: hanging SWING radians further over in each. lit has 4 kinds: its lights turn
local POST, EMPTY, DIMMED, LIT, SWING = 0, 1, 10, 19, 0.02
-- one of them, with its rope's top at x, y and turned by a
local function hang(kind, x, y, a)
  love.graphics.draw(sheet, quads[kind + math.max(0, math.min(8, math.floor(a / SWING + 4.5)))], x, y, 0, 1, 1, PIVOT_X, PIVOT_Y)
end

-- x, y: the middle of the shrine's tile and the ground under it
function Shrine.new(x, y)
  load()
  local self = setmetatable({}, Shrine)
  self.x, self.y = x, y
  self.state = "empty"
  self.time = love.math.random() * 10
  self.fill = nil  -- while lighting up: the fireflies flying in
  self.glow = 0    -- 0 dark .. 1 fully lit (eases toward the state)
  self.souls = 0   -- how many knots' lights have come to it (libs/freed.lua)
  self.flare = 0   -- a burst of light when it lights up or heals the frog
  return self
end

-- the sprite's top-left on screen
function Shrine:origin() return self.x - CELL_W / 2, self.y - CELL_H end

-- what counts as touching it: the post and the ground under the lantern
function Shrine:rect()
  local ox, oy = self:origin()
  return { x = ox + 16, y = oy + 24, w = 68, h = 104 }
end

-- the lantern's middle on screen, swaying
function Shrine:lanternPos()
  local ox, oy = self:origin()
  local a = self:swing()
  local px, py = ox + PIVOT_X, oy + PIVOT_Y
  return px - math.sin(a) * LANTERN_Y, py + math.cos(a) * LANTERN_Y
end
function Shrine:swing() return math.sin(self.time * 1.3) * 0.05 + math.sin(self.time * 0.47) * 0.03 end

-- becomes the checkpoint: fireflies rise out of the reeds and fill the lantern
function Shrine:light()
  self.state = "lit"
  self.flare = 0
  self.fill = {}
  for i = 1, FILL_FLIES do
    local side = (i % 2 == 0) and 1 or -1
    self.fill[i] = {
      x0 = self.x + side * (20 + love.math.random() * 60), y0 = self.y - 4 - love.math.random() * 20,
      delay = (i - 1) * 0.09, t = 0, time = 0.8 + love.math.random() * 0.4, turns = 0.6 + love.math.random() * 0.5,
      side = side,
    }
  end
end

-- another shrine became the checkpoint
function Shrine:dim() if self.state == "lit" then self.state, self.fill = "dim", nil end end

-- the game starts over: as if the frog had never been there
function Shrine:reset() self.state, self.fill, self.glow, self.flare, self.souls = "empty", nil, 0, 0, 0 end

-- the lights of a knot have come: it burns brighter for each, also while it isn't the checkpoint
function Shrine:welcome() self.souls, self.flare = self.souls + 1, 1 end

-- the frog has lit it at some time: the map can take it there
function Shrine:known() return self.state ~= "empty" end

-- resting at the lit lantern again: a pulse of light
function Shrine:pulse() self.flare = 1 end

function Shrine:update(dt)
  self.time = self.time + dt
  self.flare = math.max(0, self.flare - dt * 1.6)
  local target = (self.state == "lit") and 1 or (self.state == "dim" and DIM or 0)
  target = target + SOUL * self.souls
  if self.fill then
    -- it lights up as the fireflies arrive
    local arrived = 0
    for _, f in ipairs(self.fill) do
      if f.delay > 0 then f.delay = f.delay - dt else f.t = math.min(f.time, f.t + dt) end
      if f.t >= f.time then arrived = arrived + 1 end
    end
    target = DIM + (1 - DIM) * arrived / #self.fill
    if arrived == #self.fill then self.fill, self.flare = nil, 1 end
  end
  self.glow = self.glow + (target - self.glow) * math.min(1, dt * 8)
end

-- a light for the lighting pass (the lantern's warm pool), or nil while it is dark
function Shrine:lightSource()
  if self.glow <= 0.01 then return nil end
  local x, y = self:lanternPos()
  local flicker = 1 + math.sin(self.time * 7.3) * 0.03 + math.sin(self.time * 2.1) * 0.04
  local k = self.glow * flicker + self.flare * 0.35
  return { x = x, y = y, radius = 60 + 170 * k, color = { 1.5 * k, 0.95 * k, 0.45 * k } }
end

function Shrine:draw()
  local lg = love.graphics
  local ox, oy = self:origin()
  lg.setColor(1, 1, 1)
  lg.draw(sheet, quads[POST], ox, oy)
  -- the lantern hangs from the pivot; it blends from its dim to its lit look as it fills
  local px, py = ox + PIVOT_X, oy + PIVOT_Y
  local a = self:swing()
  hang(self.state == "empty" and EMPTY or DIMMED, px, py, a)
  local lit = (self.state == "lit" or self.fill or self.souls > 0) and math.min(1, (self.glow - DIM) / (1 - DIM)) or 0
  if lit > 0 then
    lg.setColor(1, 1, 1, lit)
    hang(LIT + math.floor(self.time * 6) % 4 * 9, px, py, a)
  end
  lg.setColor(1, 1, 1)
end

-- the lantern the frog wakes beside: it never lights, only glows for a moment when the frog comes back
function Shrine.drawDead(at, glow)
  load()
  local lg = love.graphics
  local ox, oy = at.x - CELL_W / 2, at.y - CELL_H
  local px, py = ox + PIVOT_X, oy + PIVOT_Y
  lg.setColor(0.8, 0.85, 0.95)
  lg.draw(sheet, quads[POST], ox, oy)
  hang(EMPTY, px, py, 0.05)
  lg.setColor(1, 1, 1, math.max(0, glow))
  hang(LIT, px, py, 0.05)
  lg.setColor(1, 1, 1)
end

-- glow, fireflies circling it, and fireflies flying in; drawn after the lighting pass
function Shrine:drawGlow(lighting, ox, oy)
  local lg = love.graphics
  local lx, ly = self:lanternPos()
  lx, ly = lx + ox, ly + oy
  lg.setBlendMode("add")
  if self.glow > 0.01 then
    lighting:glowAt(lx, ly, 18 + 16 * self.flare, 1, 0.8, 0.4, 0.45 * self.glow + 0.4 * self.flare)
  end
  local function fly(x, y, a, size)
    size = size or 2
    lighting:glowAt(x, y, 5 * size, 0.7, 1, 0.35, 0.55 * a)
    lg.setColor(0.97, 1, 0.6, a)
    lg.rectangle("fill", math.floor(x - size / 2), math.floor(y - size / 2), size, size)
  end
  if self.state == "lit" and not self.fill then
    for i = 1, ORBIT_FLIES do
      local t = self.time * (0.5 + i * 0.07) + i * 1.9
      local r = 30 + 10 * math.sin(t * 1.7 + i)
      local a = 0.5 + 0.5 * math.sin(self.time * 2.2 + i * 2.1)
      fly(lx + math.cos(t) * r, ly + math.sin(t) * r * 0.7 + 6, a * a)
    end
  end
  for i = 1, self.souls * SOUL_FLIES do -- wider, and the other way round
    local t = -self.time * (0.35 + (i % 5) * 0.05) + i * 2.4
    local r = 44 + 14 * math.sin(self.time * 0.6 + i * 1.3) + 9 * math.floor((i - 1) / SOUL_FLIES)
    fly(lx + math.cos(t) * r, ly + math.sin(t) * r * 0.6, 0.7 + 0.3 * math.sin(self.time * 1.7 + i), 3)
  end
  for _, f in ipairs(self.fill or {}) do
    if f.delay <= 0 and f.t < f.time then
      -- spiral in: the radius around the lantern shrinks as it turns
      local p = f.t / f.time
      local e = p * p * (3 - 2 * p)
      local sx, sy = f.x0 + ox - lx, f.y0 + oy - ly
      local r0, a0 = math.sqrt(sx * sx + sy * sy), math.atan2(sy, sx)
      local ang = a0 + f.side * f.turns * math.pi * 2 * e
      local r = r0 * (1 - e)
      fly(lx + math.cos(ang) * r, ly + math.sin(ang) * r, math.min(1, f.t / 0.15), 3)
    end
  end
  lg.setBlendMode("alpha")
  lg.setColor(1, 1, 1)
end

return Shrine

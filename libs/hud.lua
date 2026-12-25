-- Health as a row of fireflies in the top-left corner, one per health slot. A lost health is the
-- rightmost lit firefly flickering out; it stays in the row, dark, until a shrine relights it.
local Sound = require("libs.sound")
local HUD = {}
HUD.__index = HUD

local X, Y, GAP = 32, 32, 44 -- first firefly's centre, and the spacing, in screen pixels

-- the sheet (tools/fireflyGen): 1 art pixel is 1 screen pixel, like the frog. Columns are wing
-- positions; rows are the body and, over it, the lit lantern, then the same two small
local CELL_W, CELL_H, BODY_X, BODY_Y = 44, 36, 21, 20
local BEATS = 4
local SIZES = {
  large = { row = 0, scale = 1 },
  small = { row = 2, scale = 0.62 },
}
local COME = 1.5 -- a light that joins them takes this long to get to its place
local LANTERN_X, LANTERN_Y = 8, 2.6 -- the lantern's middle from the body's, at full size
local sheet, quads

local OUT_FLICKER, OUT_FADE = 0.4, 0.3 -- going out: a stutter, then the glow dies
local IN_TIME, IN_STAGGER = 0.18, 0.12 -- relighting, one after another from the left

function HUD.new(lighting)
  local self = setmetatable({}, HUD)
  if not sheet then
    sheet = love.graphics.newImage("sprites/hud/firefly.png")
    quads = {}
    for r = 0, 3 do
      quads[r] = {}
      for c = 0, BEATS - 1 do
        quads[r][c] = love.graphics.newQuad(c * CELL_W, r * CELL_H, CELL_W, CELL_H, sheet:getDimensions())
      end
    end
  end
  self.lighting = lighting
  self.slots = {}
  self.time = 0
  return self
end

-- light: 0 dark .. 1 lit; mode "out"/"in" while changing, t its time so far
local function newSlot(lit, i) return { lit = lit, light = lit and 1 or 0, t = 0, phase = i * 1.7 } end

function HUD:update(dt, hp, maxHp)
  self.time = self.time + dt
  local c = self.coming
  if c then
    c.t = c.t + dt
    if c.t < COME then hp, maxHp = math.min(hp, maxHp - 1), maxHp - 1 -- not there yet
    else
      self.coming, self.slots[maxHp] = nil, newSlot(true, maxHp)
      self.slots[maxHp].mode, self.slots[maxHp].delay = "in", 0 -- it flares up as it takes its place
    end
  end
  for i = #self.slots + 1, maxHp do self.slots[i] = newSlot(i <= hp, i) end
  for i = #self.slots, maxHp + 1, -1 do self.slots[i] = nil end
  local relit = 0
  for i, s in ipairs(self.slots) do
    local lit = i <= hp
    if lit ~= s.lit then
      s.lit, s.t = lit, 0
      s.mode = lit and "in" or "out"
      if not lit then Sound.play("lightOut") end
      if lit then s.delay, relit = relit * IN_STAGGER, relit + 1 end
    end
    if s.mode == "out" then
      s.t = s.t + dt
      if s.t < OUT_FLICKER then
        -- stutters, each blink dimmer than the last
        local on = math.floor(s.t * 28) % 3 ~= 0
        s.light = on and (1 - s.t / OUT_FLICKER * 0.6) or 0.1
      else
        s.light = math.max(0, 0.4 * (1 - (s.t - OUT_FLICKER) / OUT_FADE))
        if s.light == 0 then s.mode = nil end
      end
    elseif s.mode == "in" then
      s.delay = s.delay - dt
      if s.delay <= 0 then
        if s.t == 0 then Sound.play("lightIn", 1 + 0.05 * i) end
        s.t = s.t + dt
        s.light = math.min(1, s.t / IN_TIME)
        if s.t > IN_TIME + 0.35 then s.mode = nil end
      end
    end
  end
end

-- one firefly: centre x, y, size "large" or "small", light 0..1, flare 0..1 (a brighter burst of glow),
-- t and phase drive the wing flutter. Also used for the fireflies leaving a dead frog
function HUD.drawFirefly(lighting, x, y, size, light, flare, alpha, t, phase)
  local lg = love.graphics
  local look = SIZES[size]
  local beat = math.floor(t * 18 + phase * 3) % BEATS
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  -- glow first, behind the body, on the lantern
  if light > 0 then
    local breath = 0.85 + 0.15 * math.sin(t * 3 + phase)
    lg.setBlendMode("add")
    lighting:glowAt(x + LANTERN_X * look.scale, y + LANTERN_Y * look.scale, (24 + 14 * flare) * look.scale,
      0.7, 1, 0.35, (0.6 * breath + 0.6 * flare) * light * alpha)
    lg.setBlendMode("alpha")
  end
  lg.setColor(1, 1, 1, alpha)
  lg.draw(sheet, quads[look.row][beat], x, y, 0, 1, 1, BODY_X, BODY_Y)
  lg.setColor(1, 1, 1, alpha * light)
  lg.draw(sheet, quads[look.row + 1][beat], x, y, 0, 1, 1, BODY_X, BODY_Y)
  lg.setColor(1, 1, 1, 1)
end

-- one more joins them (libs/stray.lua), from x, y on the screen. The frog has it already, the row only when it has got there
function HUD:welcome(x, y) self.coming = { x = x, y = y, t = 0 } end

-- where the row ends
function HUD:right() return X + (#self.slots - 1) * GAP + CELL_W / 2 end

-- visit: { slot, x, y, k }: that firefly, if it is lit, has left the row for x, y, k of the way (0..1)
function HUD:draw(alpha, visit)
  alpha = alpha or 1
  for i, s in ipairs(self.slots) do
    local bob = math.floor(math.sin(self.time * 2.1 + s.phase) * 1.6 + 0.5) -- hovering
    local flare = (s.mode == "in" and s.t > 0) and math.max(0, 1 - s.t / (IN_TIME + 0.35)) or 0
    local x, y = X + (i - 1) * GAP, Y + bob
    if visit and visit.slot == i and s.lit then
      local k = visit.k * visit.k * (3 - 2 * visit.k)
      x = x + (visit.x + math.sin(self.time * 1.3) * 9 - x) * k
      y = y + (visit.y + math.cos(self.time * 1.9) * 6 - y) * k
    end
    HUD.drawFirefly(self.lighting, x, y, "large", s.light, flare, alpha, self.time, s.phase)
  end
  local c = self.coming
  if c then
    local k = c.t / COME
    k = k * k * (3 - 2 * k)
    local x, y = c.x + (X + #self.slots * GAP - c.x) * k, c.y + (Y - c.y) * k
    x = x + math.sin(c.t * 7) * 26 * (1 - k) * math.min(1, c.t * 3)
    HUD.drawFirefly(self.lighting, x, y, "large", 1, 0.6 * (1 - k), alpha, self.time, 0.7)
  end
end

return HUD

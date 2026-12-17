-- Health as a row of fireflies in the top-left corner, one per health slot. A lost health is the
-- rightmost lit firefly flickering out; it stays in the row, dark, until a shrine relights it.
local HUD = {}
HUD.__index = HUD

local X, Y, GAP = 28, 28, 38 -- first firefly's centre, and the spacing, in screen pixels
local PX = 3                 -- one art pixel on screen

-- a side-on firefly, 9x5 art pixels, two wing frames: w wing, h head, p orange shield behind the
-- head, b body, l legs, a abdomen (the part that lights up)
local FRAMES = {
  {
    "...ww.ww.",
    "..wwwwww.",
    ".ppbbbaa.",
    "hppbbbaaa",
    ".l.l.aaa.",
  },
  {
    ".........",
    "...wwwwww",
    ".ppbwwwa.",
    "hppbbbaaa",
    ".l.l.aaa.",
  },
}
local W, H = 9, 5
local COLORS = {
  w = { 0.7, 0.76, 0.8, 0.6 },
  h = { 0.12, 0.09, 0.1, 1 },
  p = { 0.78, 0.4, 0.22, 1 },
  b = { 0.26, 0.2, 0.2, 1 },
  l = { 0.12, 0.09, 0.1, 1 },
}
local ABDOMEN_DARK = { 0.4, 0.38, 0.28 }
local ABDOMEN_LIT = { 0.97, 1, 0.55 }

local OUT_FLICKER, OUT_FADE = 0.4, 0.3 -- going out: a stutter, then the glow dies
local IN_TIME, IN_STAGGER = 0.18, 0.12 -- relighting, one after another from the left

function HUD.new(lighting)
  local self = setmetatable({}, HUD)
  self.lighting = lighting
  self.slots = {}
  self.time = 0
  return self
end

-- light: 0 dark .. 1 lit; mode "out"/"in" while changing, t its time so far
local function newSlot(lit, i) return { lit = lit, light = lit and 1 or 0, t = 0, phase = i * 1.7 } end

function HUD:update(dt, hp, maxHp)
  self.time = self.time + dt
  for i = #self.slots + 1, maxHp do self.slots[i] = newSlot(i <= hp, i) end
  for i = #self.slots, maxHp + 1, -1 do self.slots[i] = nil end
  local relit = 0
  for i, s in ipairs(self.slots) do
    local lit = i <= hp
    if lit ~= s.lit then
      s.lit, s.t = lit, 0
      s.mode = lit and "in" or "out"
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
        s.t = s.t + dt
        s.light = math.min(1, s.t / IN_TIME)
        if s.t > IN_TIME + 0.35 then s.mode = nil end
      end
    end
  end
end

-- one firefly: centre x, y, art pixel size px, light 0..1, flare 0..1 (a brighter burst of glow),
-- t and phase drive the wing flutter. Also used for the fireflies leaving a dead frog
function HUD.drawFirefly(lighting, x, y, px, light, flare, alpha, t, phase)
  local lg = love.graphics
  local ox, oy = x - math.floor(W / 2) * px, y - math.floor(H / 2) * px
  local art = FRAMES[math.floor(t * 9 + phase * 3) % 2 + 1] -- wings flutter
  -- glow first, behind the body, on the abdomen
  if light > 0 then
    local breath = 0.85 + 0.15 * math.sin(t * 3 + phase)
    lg.setBlendMode("add")
    lighting:glowAt(ox + 6.5 * px, oy + 3.5 * px, (22 + 14 * flare) * px / 3, 0.7, 1, 0.35,
      (0.6 * breath + 0.6 * flare) * light * alpha)
    lg.setBlendMode("alpha")
  end
  for r, row in ipairs(art) do
    for c = 1, #row do
      local ch = row:sub(c, c)
      if ch ~= "." then
        if ch == "a" then
          lg.setColor(ABDOMEN_DARK[1] + (ABDOMEN_LIT[1] - ABDOMEN_DARK[1]) * light,
            ABDOMEN_DARK[2] + (ABDOMEN_LIT[2] - ABDOMEN_DARK[2]) * light,
            ABDOMEN_DARK[3] + (ABDOMEN_LIT[3] - ABDOMEN_DARK[3]) * light, alpha)
        else
          local col = COLORS[ch]
          lg.setColor(col[1], col[2], col[3], col[4] * alpha)
        end
        lg.rectangle("fill", ox + (c - 1) * px, oy + (r - 1) * px, px, px)
      end
    end
  end
  lg.setColor(1, 1, 1, 1)
end

function HUD:draw(alpha)
  alpha = alpha or 1
  for i, s in ipairs(self.slots) do
    local bob = math.floor(math.sin(self.time * 2.1 + s.phase) * 1.6 + 0.5) -- hovering
    local flare = (s.mode == "in" and s.t > 0) and math.max(0, 1 - s.t / (IN_TIME + 0.35)) or 0
    HUD.drawFirefly(self.lighting, X + (i - 1) * GAP, Y + bob, PX, s.light, flare, alpha, self.time, s.phase)
  end
end

return HUD

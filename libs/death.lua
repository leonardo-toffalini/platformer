-- Dying: the game freezes for a beat, the frog flips belly up, the light fades to black while a
-- few fireflies drift up and away from it, then the death screen waits for a press to try again.
local Input = require("libs.input")
local HUD = require("libs.hud")

local Death = {}
Death.__index = Death

local FREEZE = 0.45     -- the frozen beat
local FLIP = 0.5        -- the hop and turn onto its back
local FADE = 1.7        -- the light dying out
local SCREEN = FREEZE + FLIP + FADE
local ACCEPT = SCREEN + 0.6 -- presses count from here, so a held or mashed button doesn't skip it
local FIREFLIES = 3

local function clamp01(v) return math.max(0, math.min(1, v)) end
local function smooth(v) v = clamp01(v) return v * v * (3 - 2 * v) end

-- x, y: the frog's body on screen; deaths counts this one
function Death.new(x, y, deaths, lighting, fonts)
  local self = setmetatable({}, Death)
  self.t = 0
  self.x, self.y = x, y
  self.deaths = deaths
  self.lighting = lighting
  self.font, self.titleFont = fonts.text, fonts.title
  self.fireflies = {}
  -- the dark closes in everywhere but a pool of light on the frog, which shrinks and goes out last
  self.shade = love.graphics.newShader([[
    uniform vec2 center;
    uniform float radius;
    uniform float outer;
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {
      float d = distance(sc, center);
      float a = outer * smoothstep(radius * 0.35, radius, d);
      return vec4(color.rgb, a);
    }
  ]])
  for i = 1, FIREFLIES do
    self.fireflies[i] = {
      start = FREEZE + FLIP + 0.1 + (i - 1) * 0.35, -- leave the body one after another
      x = x, y = y, vx = (i - (FIREFLIES + 1) / 2) * 14, vy = -32 - i * 7,
      phase = i * 2.3, life = 0,
    }
  end
  return self
end

-- returns true once the player asks to try again
function Death:update(dt)
  self.t = self.t + dt
  for _, f in ipairs(self.fireflies) do
    if self.t >= f.start then
      f.life = f.life + dt
      local sway = math.sin(f.life * 2.4 + f.phase) * 22
      f.x = f.x + (f.vx + sway) * dt
      f.y = f.y + f.vy * dt
    end
  end
  return self.t >= ACCEPT and (Input.pressed("jump") or Input.pressed("attack"))
end

-- the frog: angle (math.pi = belly up) and lift in pixels for Player:drawDead
function Death:pose()
  local p = clamp01((self.t - FREEZE) / FLIP)
  return math.pi * smooth(p), math.sin(p * math.pi) * 26
end

-- how much light is gone: 0 normal .. 1 black
function Death:darkness() return smooth((self.t - FREEZE - FLIP * 0.6) / FADE) end

-- the fade, the escaping fireflies over it, and the death screen; drawn over everything
function Death:draw(w, h)
  local lg = love.graphics
  local k = self:darkness()
  if k > 0 then
    local dpi = love.window.getDPIScale()
    self.shade:send("center", { self.x * dpi, self.y * dpi })
    self.shade:send("radius", 120 * (1 - k) ^ 0.8 * dpi + 0.01)
    self.shade:send("outer", math.min(1, k * 1.8))
    lg.setShader(self.shade)
    lg.setColor(0.01, 0.02, 0.03, 1)
    lg.rectangle("fill", 0, 0, w, h)
    lg.setShader()
  end

  for _, f in ipairs(self.fireflies) do
    if f.life > 0 then
      -- they light up as they leave the body, then fade out high up
      local a = math.min(1, f.life / 0.3) * clamp01((5 - f.life) / 1.5)
      HUD.drawFirefly(self.lighting, math.floor(f.x), math.floor(f.y), 2, math.min(1, f.life / 0.5), 0, a,
        f.life, f.phase)
    end
  end

  local s = self.t - SCREEN
  if s > 0 then
    local a = smooth(s / 0.8)
    lg.setFont(self.titleFont)
    lg.setColor(0.98, 0.86, 0.6, a)
    lg.printf("The bog takes you", 0, h * 0.36, w, "center")
    lg.setFont(self.font)
    lg.setColor(0.75, 0.72, 0.62, a * 0.8)
    lg.printf(self.deaths == 1 and "1 death" or (self.deaths .. " deaths"), 0, h * 0.36 + 48, w, "center")
    if self.t >= ACCEPT then
      local blink = 0.55 + 0.45 * math.sin((self.t - ACCEPT) * 3)
      lg.setColor(0.93, 0.95, 0.88, smooth((self.t - ACCEPT) / 0.4) * blink)
      lg.printf("Press jump to try again", 0, h * 0.62, w, "center")
    end
  end
  lg.setColor(1, 1, 1, 1)
end

return Death

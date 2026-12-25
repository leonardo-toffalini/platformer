-- The title, over the place where the game goes on: the frog sleeps there until something is chosen. With no game to go on with
-- there is nothing to choose, only a button to press.
local Input = require("libs.input")
local Sound = require("libs.sound")
local Letters = require("libs.letters")

local Title = {}
Title.__index = Title

local WARM, PALE, DIM = { 0.98, 0.86, 0.6 }, { 0.93, 0.95, 0.88 }, { 0.62, 0.64, 0.6 }

-- kept: there is a game to go on with
function Title.new(kept) return setmetatable({ open = true, k = 1, t = 0, row = 1, kept = kept, sure = false }, Title) end

-- returns "go" or "begin" once that is chosen
function Title:update(dt)
  self.t = self.t + dt
  local pick = Input.pressed("jump") or Input.pressed("attack")
  if not self.kept then
    if not pick then return end
    self.open = false
    Sound.play("lanternLit")
    return "go"
  end
  if Input.pressed("up") or Input.pressed("down") then self.row, self.sure = 3 - self.row, false Sound.play("uiMove") end
  if not pick then return end
  if self.row == 2 and not self.sure then self.sure = true Sound.play("uiPick") return end -- asks once more: it can't be undone
  self.open = false
  Sound.play("lanternLit")
  return self.row == 1 and "go" or "begin"
end

-- it fades once the game goes on
function Title:fade(dt) if not self.open then self.k = math.max(0, self.k - dt / 0.9) end end

function Title:draw(w, h, lighting)
  if self.k <= 0 then return end
  local a = self.k * math.min(1, self.t / 1.2)
  local rise = (1 - self.k) * 24 -- it goes up, as every light does that is let go
  local s, y = 8, h * 0.21 - rise
  Letters.draw("the last", w / 2, y - 56, 5, WARM, a)
  local x, m = Letters.draw("lamplighter", w / 2, y, s, WARM, a, true)
  love.graphics.setBlendMode("add")
  for _, d in ipairs(m.dots) do -- a light for the dot of the i
    local dx, dy = math.sin(self.t * 1.7) * 3, math.sin(self.t * 2.3) * 3 - (1 - self.k) * 160
    local k = 0.85 + 0.15 * math.sin(self.t * 3.1)
    lighting:glowAt(x + d[1] * s + dx, y + d[2] * s + dy, 44, 0.7, 1, 0.35, 0.7 * k * a)
    lighting:glowAt(x + d[1] * s + dx, y + d[2] * s + dy, 13, 1, 1, 0.8, a)
  end
  love.graphics.setBlendMode("alpha")
  if not self.kept then
    local blink = 0.7 + 0.3 * math.sin(self.t * 3)
    Letters.draw(Input.pad and "press a" or "press space", w / 2, h * 0.84, 3, PALE, a * blink)
    return
  end
  local rows = { "go on", self.sure and "begin again, and forget all this" or "begin again" }
  for i, text in ipairs(rows) do
    local on = i == self.row
    local ry = h * 0.8 + (i - 1) * 38
    local left = Letters.draw(text, w / 2, ry, 3, on and PALE or DIM, a * (on and 1 or 0.6))
    if on then -- a light beside the chosen one
      love.graphics.setBlendMode("add")
      lighting:glowAt(left - 20, ry + 16 + math.sin(self.t * 2.3) * 3, 18, 0.7, 1, 0.35, 0.8 * a)
      lighting:glowAt(left - 20, ry + 16 + math.sin(self.t * 2.3) * 3, 5, 1, 1, 0.8, a)
      love.graphics.setBlendMode("alpha")
    end
  end
end

return Title

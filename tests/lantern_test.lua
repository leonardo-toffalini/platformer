-- A lantern swings in the breeze but never builds up: over a few minutes it stays within a gentle arc
local Lantern = require("libs.lantern")
local Breeze = require("libs.breeze")

for _, len in ipairs({ 40, 80, 160, 300 }) do
  local l = setmetatable({ x = 0, y = len + 24, top = 0, wx = len * 7, len = len, angle = 0, dx = 0, dy = 0 }, { __index = Lantern })
  local most = 0
  for _ = 1, 60 * 240 do
    Breeze.update(1 / 60)
    l:update(1 / 60)
    most = math.max(most, math.abs(l.angle))
  end
  assert(most < 0.11, ("a %d px vine swung to %.2f rad"):format(len, most))
  assert(most > 0.03, ("a %d px vine hardly moved (%.3f rad)"):format(len, most))
end

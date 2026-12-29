-- A study: how the layers of Silksong's Moss Grotto lie before and behind each other, copied from one screenshot (maps/grotto, "just grotto").
-- Every layer is one whole picture, painted by tools/spriteGen/grotto.py from the rows of the layout, and slides at a speed of its own. Nothing
-- is lit by the game: the light is in the pictures. The level is a sketch (libs/sketch.lua) but for how it's drawn.
local Grotto = {}

local W, H = 960, 640
-- lag: how much slower than the ground it goes by (below 0: faster, as it's nearer to the eye). The same numbers as in grotto.py
local BEHIND = { { "far", 0.78 }, { "blur", 0.6 }, { "back", 0.36 }, { "near", 0.18 }, { "plants", 0 }, { "ground", 0 } }
local BEFORE = { { "lip", -0.05 }, { "lip2", -0.12 }, { "black", -0.34 }, { "close", -0.75 } } -- each blurred more than the last (LENS in grotto.py)
local MOTES = 46

local images = {}
local function layers(list, x)
  love.graphics.setColor(1, 1, 1)
  for _, l in ipairs(list) do
    images[l[1]] = images[l[1]] or love.graphics.newImage("sprites/grotto/" .. l[1] .. ".png")
    love.graphics.draw(images[l[1]], -math.floor(x * (1 - l[2]) + 0.5), 0)
  end
end

local function hash(a, b)
  local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return v - math.floor(v)
end

-- specks that drift in the air: pale dust, and a few that glow green. x: where the view is; near: those before the frog
local function motes(x, time, near)
  for i = near and 1 or 2, MOTES, 2 do
    local lag = 0.5 * hash(i, 1) * (near and -0.5 or 1)
    local u = (hash(i, 2) * 1400 + time * (4 + 9 * hash(i, 3)) + 26 * math.sin(time * 0.4 + i) - x * (1 - lag)) % (W + 40) - 20
    local v = (hash(i, 4) * H - time * (3 + 7 * hash(i, 5)) + 14 * math.sin(time * 0.6 + i * 2)) % H
    local k = 0.45 + 0.4 * math.sin(time * (0.7 + hash(i, 6)) + i)
    local r = 1.2 + 1.3 * hash(i, 7)
    if hash(i, 8) < 0.4 then
      love.graphics.setColor(0.5, 0.95, 0.2, 0.14 * k) love.graphics.circle("fill", u, v, r * 3.4)
      love.graphics.setColor(0.68, 1, 0.3, k)
    else love.graphics.setColor(0.55, 0.75, 0.72, 0.6 * k) end
    love.graphics.circle("fill", u, v, r)
  end
  love.graphics.setColor(1, 1, 1)
end

-- x, y: where the view is in the level; drawn to the whole view, before and after what lives in it
function Grotto.behind(x, y, time)
  love.graphics.push()
  love.graphics.translate(0, -math.floor(y + 0.5))
  layers(BEHIND, x)
  love.graphics.pop()
  motes(x, time)
end
function Grotto.before(x, y, time)
  love.graphics.push()
  love.graphics.translate(0, -math.floor(y + 0.5))
  layers(BEFORE, x)
  love.graphics.pop()
  motes(x, time, true)
end

Grotto.LAYERS = { BEHIND, BEFORE }
return Grotto

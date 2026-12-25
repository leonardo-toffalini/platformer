local Decor = require("libs.decor")

-- How somebody has kept the place of a caged light (kept in the roots of a layout). "tended": a green leaf tied over the cage against the
-- wind, and on the wall beside it a stroke for every day, all in order. "left": the same, but nobody has come for long: the leaf has
-- withered, moss has the cage, and the strokes stop in the middle of a row. Only to look at.
local Kept = {}

local STROKES = { { 0.80, 0.64, 0.42 }, { 0.98, 0.80, 0.54 } } -- about as on the wall of Tock's room (paintTallies in libs/terrain.lua)
local WORN = { { 0.62, 0.53, 0.42 }, { 0.74, 0.64, 0.50 } }
local LEAF = { { 0.07, 0.14, 0.11 }, { 0.17, 0.38, 0.22 }, { 0.29, 0.55, 0.28 }, { 0.52, 0.74, 0.36 } }  -- its edge, shade, itself, light
local WITHERED = { { 0.11, 0.08, 0.07 }, { 0.30, 0.21, 0.13 }, { 0.42, 0.31, 0.17 }, { 0.56, 0.44, 0.24 } }
local CORD = { 0.78, 0.68, 0.45 }
local MOSS = { { 0.09, 0.14, 0.10 }, { 0.17, 0.27, 0.15 }, { 0.30, 0.42, 0.20 } }

local function hash(a, b) local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453 return v - math.floor(v) end
local function px(color, x, y, w, h, a)
  love.graphics.setColor(color[1], color[2], color[3], a or 1)
  love.graphics.rectangle("fill", math.floor(x / 2 + 0.5) * 2, math.floor(y / 2 + 0.5) * 2, w or 2, h or 2)
end

-- the strokes: bundles of four with a fifth across. x, y: the upper left corner; across, down: how many bundles; last: how many strokes the last
-- row has, if it isn't full
function Kept.tally(x, y, across, down, last, worn)
  local c = worn and WORN or STROKES
  local left = last and (down - 1) * across * 5 + last or down * across * 5
  for row = 0, down - 1 do for k = 0, across - 1 do
    local bx, by = x + k * 32 + (hash(k, row) - 0.5) * 6, y + row * 32 + (hash(row, k + 9) - 0.5) * 6
    for m = 1, 4 do if left >= m then
      for q = 0, 9 do px(c[1 + (m + k) % 2], bx + m * 5 + q * 0.2, by + q * 2) end
    end end
    if left >= 5 then for q = 0, 13 do px(c[2], bx + q * 2, by + 15 - q) end end
    left = left - 5
  end end
end

-- the leaf over a cage that hangs from x, y
function Kept.leaf(kind, x, y)
  local c, old = kind == "left" and WITHERED or LEAF, kind == "left"
  for i = -18, 18 do
    local u = i / 18
    local lean = old and u * 7 or u * -2                                        -- the old one has slipped to one side
    local top = y - 4 + 14 * u * u + lean
    local deep = (1 - math.abs(u) ^ 2.2) * 9 + 3
    if old then deep = deep * (0.75 + 0.5 * hash(i, 3)) else deep = deep + (i % 5 == 0 and 3 or 0) end
    px(c[1], x + i * 2, top - 2, 2, deep + 4)
    px(c[2], x + i * 2, top, 2, deep)
    px(c[3], x + i * 2, top, 2, deep * 0.62)
    px(c[4], x + i * 2, top, 2, 2)
    if i % 5 == 2 then px(c[2], x + i * 2, top + 2, 2, deep * 0.55) end         -- its veins
    if old and hash(i, 8) < 0.16 then px(c[1], x + i * 2, top + 2, 2, 4) end    -- and holes
  end
  if old then
    px(CORD, x - 8, y - 2, 14, 2, 0.6) px(CORD, x + 6, y, 2, 24, 0.6)        -- the cord has come undone
  else
    for i = -4, 4 do px(CORD, x + i * 2, y - 1 + math.abs(i) * 0.4) px(CORD, x + i * 2, y + 3 + math.abs(i) * 0.4) end
    px(CORD, x - 10, y + 4, 2, 6) px(CORD, x + 10, y + 4, 2, 4)
  end
  love.graphics.setColor(1, 1, 1)
end

-- moss on a cage that hangs from x, y: cushions on it, and beards from them
function Kept.moss(x, y)
  for _, m in ipairs({ { -16, 24, 6 }, { -9, 42, 8 }, { 13, 40, 7 }, { 17, 23, 5 }, { 3, 56, 4 } }) do
    for i = -m[3], m[3], 2 do
      local h = math.sqrt(math.max(0, 1 - (i / m[3]) ^ 2)) * 8
      local beard = hash(i, m[1]) * 14
      px(MOSS[1], x + m[1] + i, y + m[2] - h - 2, 2, h + beard + 4)
      px(MOSS[2], x + m[1] + i, y + m[2] - h, 2, h + beard)
      px(MOSS[3], x + m[1] + i, y + m[2] - h, 2, hash(m[1], i) < 0.5 and 2 or 4)
    end
  end
  love.graphics.setColor(1, 1, 1)
end

-- the cage after it was opened: it has split down the middle, and swings. t: how long ago
function Kept.opened(x, y, t)
  local out = 0.5 * (1 - math.exp(-t * 7) * math.cos(t * 13))
  local sway = 0.12 * math.exp(-t * 0.9) * math.sin(t * 5)
  love.graphics.setColor(0.62, 0.6, 0.64)
  Decor.cageHalf(-1, x, y, out + sway)
  Decor.cageHalf(1, x, y, -out + sway)
  love.graphics.setColor(1, 1, 1)
end

return Kept

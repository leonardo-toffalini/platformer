-- The undergrowth of the first level: ferns, foxgloves, saplings and tall mushrooms right behind the frog, that stand out of the moss
-- (libs/moss.lua). They drift against the ground by a few pixels as the eye goes by. Sprites from tools/spriteGen/grove.js.
local Decor = require("libs.decor")
local Thorns = require("libs.thorns")

local Grove = {}
Grove.__index = Grove

local CELL, COLS, ROWS = 32, 30, 20
local LAG = { behind = 0.05 } -- how far it stays behind the eye, as in libs/terrain.lua
local DRIFT = 26    -- pixels it can be off its place while it is in view (Air.depth in libs/air.lua)
local TINT = { 0.6, 0.68, 0.76 } -- duller than what the frog can use
-- first: which plant of the sheet, whose pictures each show it leaning another way. many: its variants. half: how far it reaches to the sides. high: how many cells of air it needs.
local KINDS = {
  ferns = { first = 0, many = 2, half = 68, high = 3 }, spires = { first = 2, many = 1, half = 46, high = 3 },
  sapling = { first = 3, many = 1, half = 55, high = 4 }, tallcaps = { first = 4, many = 2, half = 63, high = 3 },
}
-- what grows where, by look; one named twice comes twice as often. What doesn't fit gives way to the next. gap: cells from one to the next, at least and at most
local WOOD = { behind = { "ferns", "ferns", "spires", "sapling" }, gap = { 6, 11 } }
local HOLLOW = { behind = { "tallcaps" }, gap = { 6, 11 } }
local OF = { canopy = WOOD, boughs = WOOD, trunk = HOLLOW }
-- what has to stay easy to make out, so nothing stands right behind it
local CLEAR = {}
for ch in ("VHjIEsSDc67qCX5J"):gmatch(".") do CLEAR[ch] = true end

local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - math.floor(v)
end

-- at(c, r): the letter in a cell of the pane, also past its edges. hidden(c, r): whether it is part of a secret not found yet
function Grove.new(p, at, hidden)
  local self = setmetatable({ behind = {}, x = p.gx * COLS * CELL }, Grove)
  local of = OF[p.look]
  if not of or p.boss then return self end -- a fight needs a clear view
  hidden = hidden or function() return false end
  local function solid(c, r) return at(c, r) == "#" and not hidden(c, r) end
  local function rnd(c, r, s) return hash(c + p.gx * COLS, r + p.gy * ROWS, s) end
  -- whether fn is true of every cell a plant of this kind reaches over from x, wherever it drifts
  local function along(kind, x, fn)
    local w = KINDS[kind].half + DRIFT
    for c = math.floor((x - w) / CELL), math.floor((x + w) / CELL) do if not fn(c) then return false end end
    return true
  end
  local function air(c, r, d, n) -- n cells of it from r on, up or down
    for k = 0, n - 1 do
      local ch = at(c, r + d * k)
      if ch == "#" or CLEAR[ch] or Thorns.is(ch) or hidden(c, r + d * k) then return false end
    end
    return true
  end
  local function add(list, kind, c, r, x, y)
    local k = KINDS[kind]
    list[#list + 1] = { kind = kind, sheet = "grove", sway = true, x = x, y = y, frame = (k.first + math.floor(rnd(c, r, 22) * k.many)) * Decor.poses("grove"),
      flip = rnd(c, r, 23) > 0.5, seed = (x + self.x) * 0.013 + y * 0.007 }
  end
  -- goes along row r and puts what fits, the next at least gap cells after it. fits(kind, x)
  local function row(list, kinds, gap, r, y, seed, fits)
    local c = math.floor(rnd(0, r, seed) * gap[2])
    while c < COLS do
      local x, first, put = (c + rnd(c, r, seed + 1)) * CELL, math.floor(rnd(c, r, seed + 2) * #kinds), false
      for i = 0, #kinds - 1 do
        local kind = kinds[(first + i) % #kinds + 1]
        if not put and fits(kind, x) then add(list, kind, c, r, x, y) put = true end
      end
      c = c + (put and gap[1] + math.floor(rnd(c, r, seed + 3) * (gap[2] - gap[1] + 1)) or 1)
    end
  end
  for r = 0, ROWS - 1 do
    row(self.behind, of.behind, of.gap, r, r * CELL, 30, function(kind, x)
      return along(kind, x, function(c) return solid(c, r) and air(c, r - 1, -1, 1) end) and air(math.floor(x / CELL), r - 1, -1, KINDS[kind].high)
    end)
  end
  return self
end

-- they give way to the frog and its tongue, like the other plants
function Grove:update(dt, player) Decor.update({ under = self.behind, over = {} }, dt, player) end

-- ex: how far the eye is from where the pane fills the view
function Grove:draw(ex)
  love.graphics.setColor(TINT)
  for _, it in ipairs(self.behind) do
    Decor.sprite(it.sheet, it.frame + Decor.pose(it.x + self.x, it.seed, (it.push or 0) * 0.5, it.flip), it.x + math.max(-DRIFT, math.min(DRIFT, math.floor(LAG.behind * (ex + COLS * CELL / 2 - it.x) + 0.5))), it.y, it.flip)
  end
  love.graphics.setColor(1, 1, 1)
end

Grove.KINDS, Grove.DRIFT, Grove.LAG, Grove.TINT = KINDS, DRIFT, LAG, TINT
return Grove

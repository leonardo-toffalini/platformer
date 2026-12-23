-- What passes close before the eye: dark leaves, roots and grass at the top and foot of a pane, moving faster than the
-- world as the camera and the frog go, the other way round from the depths of the distance (libs/terrain.lua). Only where
-- there is thick wood behind it, reaching a little out of it, and it clears away from the frog, so it hides nothing.
local Decor = require("libs.decor")
local Breeze = require("libs.breeze")

local Veil = {}
Veil.__index = Veil

local TS, COLS, ROWS = 32, 30, 20
local LAG = -0.3             -- how much faster than the world it goes by; RISE of that up and down
local RISE = 0.25
local STEP, WIDE = 5, 4      -- a place for one every so many cells, with wood this many cells to both sides of it
local THICK = 3              -- cells of wood it needs
local OVER = { hang = 50, stand = -6 } -- how far it comes out of the wood: not at all from below, where things walk
local TALL = { hang = 150, stand = 156 }
local CLEAR, GONE = 230, 110 -- pixels from the frog where it begins to fade, and where nothing is left of it
local KINDS = { oak = 0, willow = 4, roots = 8, bramble = 12, grass = 16 } -- first frames: two that hang, two that stand
local OF = { canopy = "oak", boughs = "oak", willows = "willow", tops = "bramble", thicket = "bramble", flags = "grass", ditch = "grass", bank = "grass",
  heads = "grass", stand = "grass", straw = "grass" } -- by look; the rest have roots

local function hash(a, b)
  local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return v - math.floor(v)
end

function Veil.new(p)
  local self, cells, gx, gy = setmetatable({}, Veil), p.cells, p.gx, p.gy
  if p.boss then return self end -- a fight needs a clear view
  local first = KINDS[OF[p.look] or "roots"]
  for _, side in ipairs({ "hang", "stand" }) do
    local seed, last = gx * 13 + gy * 7 + (side == "stand" and 50 or 0), false
    for c = WIDE, COLS - 1 - WIDE, STEP do
      local solid = true
      for q = c - WIDE, c + WIDE do for r = 0, THICK - 1 do
        if cells[side == "hang" and r or ROWS - 1 - r][q] ~= "#" then solid = false end
      end end
      last = solid and not last and hash(seed, c) < 0.75 -- never two side by side
      if last then
        local out = THICK * TS + OVER[side] - TALL[side]
        self[#self + 1] = { x = (c + hash(c, seed)) * TS, y = side == "hang" and out + 96 or ROWS * TS - out - 96, tip = side == "hang" and THICK * TS or (ROWS - THICK) * TS,
          frame = first + (side == "stand" and 2 or 0) + math.floor(hash(seed, c + 90) * 2), flip = hash(c, seed + 3) > 0.5, up = side == "stand" and -1 or 1 }
      end
    end
  end
  return self
end

-- ex, ey: how far the eye is from where the pane fills the view. px, py: the frog, in the pane. off: how far the pane is up or down out of
-- view: what stands on its edge would show that it ends there
function Veil:draw(ex, ey, px, py, off)
  for _, v in ipairs(self) do
    local x, y = v.x + LAG * ex, v.y + LAG * RISE * ey
    local d = math.sqrt((x - px) ^ 2 + (v.tip - py) ^ 2)
    local a = math.max(0, math.min(1, (d - GONE) / (CLEAR - GONE))) * math.max(0, 1 - math.abs(off) / 70)
    if a > 0 then
      love.graphics.setColor(0.1, 0.13, 0.17, a)
      Decor.sprite("veil", v.frame, x, y, v.flip, 0, Breeze.at(x) * 0.05 * v.up, 2)
    end
  end
  love.graphics.setColor(1, 1, 1)
end

return Veil

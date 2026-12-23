-- What passes close before the eye: dark leaves, roots and grass at the top and foot of a pane, moving faster than the
-- world as the camera and the frog go, the other way round from the depths of the distance (libs/terrain.lua). Only where
-- there is thick wood behind it, reaching a little out of it, and it clears away from the frog, so it hides nothing.
local Decor = require("libs.decor")
local Breeze = require("libs.breeze")
local Thorns = require("libs.thorns")

local Veil = {}
Veil.__index = Veil

local TS, COLS, ROWS = 32, 30, 20
-- lag: how much faster than the world it goes by; RISE of that up and down. out: how much further out of the wood it comes
local ROW = { lag = -0.3, out = 0, seed = 0, chance = 0.75, c = { 0.1, 0.13, 0.17 } }
-- the first level has a row behind that one, and one right before the eye
local ROWS_OF = {
  { lag = -0.14, out = 8, seed = 200, chance = 0.6, c = { 0.2, 0.25, 0.29 } },
  ROW,
  { lag = -0.5, out = -14, seed = 400, chance = 0.4, c = { 0.03, 0.04, 0.06 } },
}
local DEEP = { canopy = true, boughs = true, trunk = true }
local RISE = 0.25
local STEP, WIDE = 5, 4      -- a place for one every so many cells, with wood this many cells to both sides of it
local THICK = 3              -- cells of wood it needs
local OVER = { hang = 50, stand = -6 } -- how far it comes out of the wood: not at all from below, where things walk
local TALL = { hang = 150, stand = 156 }
local HALF, FADE = 90, 40     -- half as wide as one is, and the pixels over which it goes as it drifts to the end of its wood
local CLEAR, GONE = 230, 110 -- pixels from the frog where it begins to fade, and where nothing is left of it
local KINDS = { oak = 0, willow = 4, roots = 8, bramble = 12, grass = 16 } -- first frames: two that hang, two that stand
local OF = { canopy = "oak", boughs = "oak", willows = "willow", tops = "bramble", thicket = "bramble", flags = "grass", ditch = "grass", bank = "grass",
  heads = "grass", stand = "grass", straw = "grass" } -- by look; the rest have roots

local function hash(a, b)
  local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return v - math.floor(v)
end

-- whether there is thick wood at column c, with nothing that hurts just under it
local function thick(cells, side, c)
  for r = 0, THICK - 1 do if cells[side == "hang" and r or ROWS - 1 - r][c] ~= "#" then return false end end
  for r = THICK, side == "hang" and THICK + 1 or 0 do
    local ch = cells[r][c]
    if Thorns.is(ch) or ch == "H" or ch == "I" or ch == "j" then return false end
  end
  return true
end

-- The first level's great black shapes, nearest of all (tools/spriteGen/front.js). They do pass over the frog, and may hide it for a
-- moment, but never what hurts, moves or is to be landed on. half: how far to each side they hide things. n: how many at most, gap: how
-- far apart; first, kinds: their frames
local FRONTS = {
  trunk = { lag = -0.7, half = 66, n = 1, gap = 0, chance = 0.7, first = 4, kinds = 3 },
  stand = { lag = -0.55, half = 150, n = 2, gap = 12, chance = 0.9, first = 0, kinds = 4 },
  hang = { lag = -0.6, half = 200, n = 2, gap = 13, chance = 0.8, first = 7, kinds = 3 },
}
local KEEP = "=HIjVEltub" .. "BQGR%~&@W" .. "sSDCKZXJyY6iP" -- platforms and blades, those that walk, and what is to be read or used
local MOVES = "apdeOnNM89"                                  -- these come this many cells to either side
local FAR = 4
local function plain(cells, c, r0, r1)
  for r = r0, r1 do
    if Thorns.is(cells[r][c]) or KEEP:find(cells[r][c], 1, true) then return false end
    for q = math.max(0, c - FAR), math.min(COLS - 1, c + FAR) do if MOVES:find(cells[r][q], 1, true) then return false end end
  end
  return true
end
-- the highest ground in column c that is solid from there down out of the view
local function ground(cells, c)
  local r = ROWS
  while r > 0 and cells[r - 1][c] == "#" do r = r - 1 end
  return r
end
local function airy(cells, c)
  local n = 0
  for r = 0, ROWS - 1 do if cells[r][c] ~= "#" then n = n + 1 end end
  return n >= 6
end
local function fronts(list, p)
  local cells, trunk = p.cells, nil
  for i, kind in ipairs({ "trunk", "hang", "stand" }) do
    local f, seed, last, n = FRONTS[kind], p.gx * 31 + p.gy * 17 + (i + 1) % 3 * 100, -99, 0
    local function ok(c, at)
      if kind == "trunk" then return plain(cells, c, 0, ROWS - 1) end
      if kind == "hang" then return plain(cells, c, 0, 7) end
      return ground(cells, c) <= math.max(at + 2, ROWS - 2) and plain(cells, c, at - 4, ROWS - 1) -- nor over a way through below
    end
    for k = 0, COLS - 1 do
      local c = (k * 7 + math.floor(hash(seed, 1) * COLS)) % COLS -- all of them, from here and there
      local at, lo, hi = math.max(11, math.min(ROWS - 2, ground(cells, c))), c, c
      if n < f.n and math.abs(c - last) >= f.gap and (kind ~= "stand" or not trunk or math.abs(c - trunk) > 8) and ok(c, at) then
        while lo > 0 and ok(lo - 1, at) do lo = lo - 1 end
        while hi < COLS - 1 and ok(hi + 1, at) do hi = hi + 1 end
        lo, hi = lo * TS + f.half, (hi + 1) * TS - f.half
        local x = (c + 0.5) * TS
        if x - lo > FADE and (kind ~= "trunk" or airy(cells, c)) and hi - x > FADE and hash(seed, c) < f.chance then
          n, last, trunk = n + 1, c, kind == "trunk" and c or trunk
          list[#list + 1] = { front = true, row = f, lo = lo, hi = hi, x = x, y = kind == "stand" and at * TS or ROWS * TS / 2, kind = kind,
            frame = f.first + math.floor(hash(seed, c + 90) * f.kinds), flip = hash(c, seed + 3) > 0.5, up = -1 }
        end
      end
    end
  end
end

function Veil.new(p)
  local self, cells, gx, gy = setmetatable({}, Veil), p.cells, p.gx, p.gy
  if p.boss then return self end -- a fight needs a clear view
  local first = KINDS[OF[p.look] or "roots"]
  for i, row in ipairs(DEEP[p.look] and ROWS_OF or { ROW }) do for _, side in ipairs({ "hang", "stand" }) do
    local seed, last = gx * 13 + gy * 7 + (side == "stand" and 50 or 0) + row.seed, false
    for c = WIDE + (row == ROW and 0 or i), COLS - 1 - WIDE, STEP do
      local solid = true
      for q = c - WIDE, c + WIDE do solid = solid and thick(cells, side, q) end
      last = solid and not last and hash(seed, c) < row.chance -- never two side by side
      if last then
        local out = THICK * TS + OVER[side] + (side == "hang" and row.out or math.min(0, row.out)) - TALL[side]
        local lo, hi = c, c -- as far as its wood goes
        while lo > 0 and thick(cells, side, lo - 1) do lo = lo - 1 end
        while hi < COLS - 1 and thick(cells, side, hi + 1) do hi = hi + 1 end
        self[#self + 1] = { row = row, lo = lo * TS + HALF, hi = (hi + 1) * TS - HALF, x = (c + hash(c, seed)) * TS, y = side == "hang" and out + 96 or ROWS * TS - out - 96, tip = side == "hang" and THICK * TS or (ROWS - THICK) * TS,
          frame = first + (side == "stand" and 2 or 0) + math.floor(hash(seed, c + 90) * 2), flip = hash(c, seed + 3) > 0.5, up = side == "stand" and -1 or 1 }
      end
    end
  end end
  if DEEP[p.look] then fronts(self, p) end
  return self
end

-- ex, ey: how far the eye is from where the pane fills the view. px, py: the frog, in the pane. off: how far the pane is up or down out of
-- view: what stands on its edge would show that it ends there
function Veil:draw(ex, ey, px, py, off)
  for _, v in ipairs(self) do if v.front then
    -- black through and through, so they don't fade: they slow down toward the ends of where they may go, and slip out over
    -- the edge of the view that they come in from
    local mid, wide = (v.lo + v.hi) / 2, (v.hi - v.lo) / 2
    local d = (v.x + v.row.lag * ex - mid) / wide
    local x, y = mid + wide * d / math.sqrt(1 + d * d), v.y + v.row.lag * RISE * ey
    if v.kind == "trunk" then y = y - off -- from the top of the view to its foot, until much of the next pane shows
    elseif v.kind == "hang" then y = y - math.max(0, off) * 2.5 elseif v.kind == "stand" then y = y + math.max(0, -off) * 2.5 end
    love.graphics.setColor(0.02, 0.02, 0.04, v.kind == "trunk" and math.max(0, math.min(1, (70 - math.abs(off)) / 30)) or 1)
    Decor.sprite("front", v.frame, x, y, v.flip, 0, v.kind == "hang" and Breeze.at(x) * 0.015 or 0, 2)
  else
    local x, y = v.x + v.row.lag * ex, v.y + v.row.lag * RISE * ey
    local d = math.sqrt((x - px) ^ 2 + (v.tip - py) ^ 2)
    local a = math.max(0, math.min(1, (d - GONE) / (CLEAR - GONE))) * math.max(0, 1 - math.abs(off) / 70)
      * math.max(0, math.min(1, (x - v.lo) / FADE, (v.hi - x) / FADE))
    if a > 0 then
      love.graphics.setColor(v.row.c[1], v.row.c[2], v.row.c[3], a)
      Decor.sprite("veil", v.frame, x, y, v.flip, 0, Breeze.at(x) * 0.05 * v.up, 2)
    end
  end end
  love.graphics.setColor(1, 1, 1)
end

return Veil

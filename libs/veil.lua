-- What passes close before the eye: dark leaves, roots and grass at the top and foot of a pane, moving faster than the
-- world as the camera and the frog go, the other way round from the depths of the distance (libs/terrain.lua). Only where
-- there is thick wood behind it, reaching a little out of it. None of it ever fades: what turns transparent before the eye spoils it.
local Decor = require("libs.decor")
local Breeze = require("libs.breeze")
local Thorns = require("libs.thorns")
local SPANS = { veil = require("sprites.places.veil-spans"), front = require("sprites.places.front-spans") }

local Veil = {}
Veil.__index = Veil

local TS, COLS, ROWS = 32, 30, 20
-- lag: how much faster than the world it goes by; RISE of that up and down. out: how much further out of the wood it comes
local ROW = { lag = -0.3, out = 0, seed = 0, chance = 0.75, c = { 0.1, 0.13, 0.17 } }
-- the first level has a row behind that one, and one right before the eye
local ROWS_OF = {
  { lag = -0.14, out = 4, seed = 200, chance = 0.45, c = { 0.2, 0.25, 0.29 } },
  { lag = -0.3, out = 0, seed = 0, chance = 0.55, c = ROW.c },
  { lag = -0.5, out = -14, seed = 400, chance = 0.3, c = { 0.03, 0.04, 0.06 } },
}
local DEEP = { canopy = true, boughs = true, trunk = true }
local RISE = 0.25
local STEP, WIDE = 5, 4      -- a place for one every so many cells, with wood this many cells to both sides of it
local THICK = 3              -- cells of wood it needs
local OVER = { hang = 42, stand = -6 } -- how far it comes out of the wood: not at all from below, where things walk
local TALL = { hang = 150, stand = 156 }
local ROOM = 96               -- how many pixels wide the place it drifts in is at least
local KINDS = { oak = 0, willow = 4, roots = 8, bramble = 12, grass = 16 } -- first frames: two that hang, two that stand
local OF = { canopy = "oak", boughs = "oak", willows = "willow", tops = "bramble", thicket = "bramble", flags = "grass", ditch = "grass", bank = "grass",
  heads = "grass", stand = "grass", straw = "grass" } -- by look; the rest have roots

local function hash(a, b)
  local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return v - math.floor(v)
end

-- A black shape (FRONTS) holds still at its edge of the view while the camera only glances past the pane, up to GLANCE pixels, as it does at
-- every jump beside a gap in the floor. Only when the view really goes does it slip out, LEAVE pixels, and is gone GONE pixels away
local GLANCE, GONE, LEAVE = 260, 580, 520
-- where one is drawn, up and down. It slips out over the edge of the view that it came in from
local function height(v, lag, ey, off)
  local slip = v.side == "hang" and -math.max(0, off) or math.max(0, -off)
  local y = v.y + lag * RISE * ey
  -- the front sheet's cells are 680 pixels tall: no foot comes up into view, and no top comes down into it
  if v.front and v.kind ~= "hang" then y = math.max(y, ROWS * TS - 330) end
  if v.kind == "hang" then y = math.min(y, 330) end
  if not v.front then return y + slip * 2.5 end
  local t = math.max(0, math.min(1, (math.abs(off) - GLANCE) / (GONE - GLANCE)))
  return y - off + (v.side == "hang" and -1 or 1) * LEAVE * t * t * (3 - 2 * t)
end

-- What has to stay in sight: all that hurts, moves, walks, carries the frog or is to be read or used. How many cells to the sides, up and
-- down of its letter it may be; "ground": down to the ground
local KEEP = {}
for ch in ("=EltbUBzQGRFrh%~&@W*sSDCKZXJyYiPnNMA6|5+$:/"):gmatch(".") do KEEP[ch] = { 0, 0, 0 } end
for ch in ("ape"):gmatch(".") do KEEP[ch] = { 4, 1, 1 } end
KEEP.d, KEEP.H, KEEP.j, KEEP.V, KEEP.E = { 5, 1, 1 }, { 3, 3, 3 }, { 4, 1, 5 }, { 1, 2, 1 }, { 1, 2, 1 }
KEEP.O, KEEP["8"], KEEP["9"] = { 4, 3, 3 }, { 1, 3, 3 }, { 1, 3, 3 }
KEEP.I, KEEP.u = { 1, 1, "ground" }, { 1, 1, "ground" }
-- the cells that have to stay in sight, in a pane and all around it. at(c, r): the letter there, also past the edges of the pane
local function keepClear(at)
  local shut = {}
  for r = -ROWS, 2 * ROWS - 1 do shut[r] = {} end
  for r = -ROWS, 2 * ROWS - 1 do for c = -COLS, 2 * COLS - 1 do
    local ch = at(c, r)
    local k = Thorns.is(ch) and KEEP["="] or KEEP[ch]
    if k then
      local down = k[3]
      if down == "ground" then down = 1 while r + down < 2 * ROWS and at(c, r + down) ~= "#" do down = down + 1 end end
      for y = math.max(-ROWS, r - k[2]), math.min(2 * ROWS - 1, r + down) do for x = c - k[1], c + k[1] do shut[y][x] = true end end
    end
  end end
  return shut
end
-- how far to the sides of its middle v can hide something, by the row of the pane, wherever the view is while it shows. Kept in reaches,
-- as it is slow to work out without the compiler and many are tried in every pane: it only depends on what is in the key
local reaches = {}
local function reach(v, lag)
  local key = (v.front and "front" or "veil") .. v.side .. v.frame .. "," .. v.y .. "," .. lag
  if reaches[key] then return reaches[key] end
  local spans, far = SPANS[v.front and "front" or "veil"][v.frame + 1], {}
  local tall = v.front and 340 or 96
  for t = -ROWS * TS, ROWS * TS, 8 do for lean = -90, 90, 90 do -- the view is t lower than the pane, and the eye a little off from it
    local top = height(v, lag, t + lean, -t) - tall
    for i, w in ipairs(spans) do
      local y0, y1 = top + (i - 1) * TS - 8, top + i * TS + 8
      if w >= 0 and y1 > t and y0 < t + ROWS * TS then
        for r = math.max(-ROWS, math.floor(y0 / TS)), math.min(2 * ROWS - 1, math.floor(y1 / TS)) do far[r] = math.max(far[r] or 0, w * 2 + 8) end -- 8: it sways
      end
    end
  end end
  reaches[key] = far
  return far
end
-- the columns from c to both sides over which v can go without hiding anything, or nil. more(c): what else a column has to be
local function room(shut, v, lag, c, more)
  local far = reach(v, lag)
  local function ok(q)
    if q < 0 or q >= COLS or more and not more(q) then return false end
    for r, w in pairs(far) do
      for x = math.floor((q * TS - w) / TS), math.floor((q * TS + TS + w) / TS) do if shut[r][x] then return false end end
    end
    return true
  end
  if not ok(c) then return end
  local lo, hi = c, c
  while ok(lo - 1) do lo = lo - 1 end
  while ok(hi + 1) do hi = hi + 1 end
  lo, hi = lo * TS, (hi + 1) * TS
  if hi - lo >= ROOM then return lo, hi end
end

-- whether there is thick wood at column c
local function thick(cells, side, c)
  if c < 0 or c >= COLS then return false end
  for r = 0, THICK - 1 do if cells[side == "hang" and r or ROWS - 1 - r][c] ~= "#" then return false end end
  return true
end

-- The first level's black shapes, nearest of all (tools/spriteGen/front.js, whose broken trunks are not used: they stood in front of the
-- action). They hide nothing in KEEP and no place where the frog can stand. n: how many at most. seed: where they fall. first, kinds: their frames. down: how
-- many cells further out of the view they are moved, one after the other, where they would hide something
local FRONTS = {
  hang = { n = 1, seed = 200, chance = 0.15, first = 4, kinds = 3, down = { 0, -1, -2 } },
  stand = { n = 1, seed = 300, chance = 0.8, first = 0, kinds = 4, down = { 0, 1, 2, 3, 4, 5 } },
}
-- They stand at three distances, with few in each: the nearer the faster and the blacker. Drawn over the light, so no lamp flickers on them
local LAYERS = { { lag = -0.35, c = { 0.035, 0.05, 0.07 } }, { lag = -0.6, c = { 0.016, 0.022, 0.034 } }, { lag = -0.95, c = { 0.004, 0.005, 0.01 } } }
local APART = 9 -- columns between two of a pane, but for one that hangs over one that stands
-- the highest ground in column c that is solid from there down out of the view
local function ground(cells, c)
  local r = ROWS
  while r > 0 and cells[r - 1][c] == "#" do r = r - 1 end
  return r
end
local HEAD = 3 -- so many cells over any ground stay clear, for the frog
-- shut, and wherever the frog can stand
local function standClear(shut, at)
  local out = {}
  for r = -ROWS, 2 * ROWS - 1 do
    out[r] = {}
    for c in pairs(shut[r]) do out[r][c] = true end
  end
  for r = -ROWS + 1, 2 * ROWS - 1 do for c = -COLS, 2 * COLS - 1 do
    local g = at(c, r)
    if (g == "#" or g == "=") and at(c, r - 1) ~= "#" then
      for y = math.max(-ROWS, r - HEAD), r - 1 do out[y][c] = true end
    end
  end end
  return out
end
local function fronts(list, p, shut)
  local cells, put = p.cells, {}
  for _, kind in ipairs({ "hang", "stand" }) do
    local f, seed, n = FRONTS[kind], p.gx * 31 + p.gy * 17 + FRONTS[kind].seed, 0
    local function apart(c)
      for _, q in ipairs(put) do if math.abs(q.c - c) < APART and not (q.kind == "hang" and kind == "stand") then return false end end
      return true
    end
    for k = 0, COLS - 1 do
      local c = (k * 7 + math.floor(hash(seed, 1) * COLS)) % COLS -- all of them, from here and there
      if n < f.n and apart(c) and hash(seed, c) < f.chance then
        for _, down in ipairs(f.down) do
          local v = { front = true, kind = kind, side = kind == "hang" and "hang" or "stand", x = (c + 0.5) * TS,
            y = (kind == "stand" and math.max(13, math.min(ROWS - 2, ground(cells, c))) or ROWS / 2) * TS + down * TS,
            layer = (#put + math.floor(hash(p.gx * 5 + p.gy, 7) * 3)) % 3 + 1,
            frame = f.first + math.floor(hash(seed, c + 90) * f.kinds), flip = hash(c, seed + 3) > 0.5 }
          v.lo, v.hi = room(shut, v, LAYERS[v.layer].lag, c)
          if v.lo then
            n = n + 1
            put[#put + 1] = { kind = kind, c = c }
            list[#list + 1] = v
            break
          end
        end
      end
    end
  end
end

-- at(c, r): the letter in a cell, also past the edges of the pane
function Veil.none() return setmetatable({}, Veil) end -- where other things frame the view (libs/heap.lua)
function Veil.new(p, at)
  local self, cells, gx, gy = setmetatable({}, Veil), p.cells, p.gx, p.gy
  if p.boss then return self end -- a fight needs a clear view
  local first = KINDS[OF[p.look] or "roots"]
  at = at or function(c, r) return cells[r] and cells[r][c] or "#" end
  local shut = keepClear(at)
  for i, row in ipairs(DEEP[p.look] and ROWS_OF or { ROW }) do for _, side in ipairs({ "hang", "stand" }) do
    local seed, last = gx * 13 + gy * 7 + (side == "stand" and 50 or 0) + row.seed, false
    for c = WIDE + (row.seed == 0 and 0 or i), COLS - 1 - WIDE, STEP do
      local solid = true
      for q = c - WIDE, c + WIDE do solid = solid and thick(cells, side, q) end
      last = solid and not last and hash(seed, c) < row.chance -- never two side by side
      if last then
        local out = THICK * TS + OVER[side] + (side == "hang" and row.out or math.min(0, row.out)) - TALL[side]
        local v = { row = row, side = side, x = (c + hash(c, seed)) * TS, y = side == "hang" and out + 96 or ROWS * TS - out - 96,
          frame = first + (side == "stand" and 2 or 0) + math.floor(hash(seed, c + 90) * 2), flip = hash(c, seed + 3) > 0.5 }
        v.lo, v.hi = room(shut, v, row.lag, c, function(q) return thick(cells, side, q - 2) and thick(cells, side, q + 2) end) -- as far as its wood goes
        if v.lo then self[#self + 1] = v end
      end
    end
  end end
  if DEEP[p.look] then fronts(self, p, standClear(shut, at)) end
  return self
end

-- ex, ey: how far the eye is from where the pane fills the view. off: how far the pane is up or down out of view. fx, fy: the part of a
-- pixel the camera is at, so that one that moves with it doesn't tremble
local function place(v, lag, ex, ey, off, fx, fy)
  -- it goes by at one speed, as anything at its distance from the eye does (libs/air.lua). Where it has little room it stands closer to the
  -- ground, so that it is still within lo and hi when it leaves the view
  local half = COLS * TS / 2
  local wide = (v.hi - v.lo) * 0.42
  local x = math.max(v.lo + wide, math.min(v.hi - wide, v.x))
  lag = math.max(lag, -wide / math.max(1, half - wide))
  return math.floor(math.max(v.lo, math.min(v.hi, x + lag * (ex + half - x))) - fx + 0.5), math.floor(height(v, lag, ey, off) - fy + 0.5)
end

-- the dark leaves, in the world's light
function Veil:draw(ex, ey, off, fx, fy)
  for _, v in ipairs(self) do if not v.front then
    local x, y = place(v, v.row.lag, ex, ey, off, fx, fy)
    love.graphics.setColor(v.row.c)
    Decor.sprite("veil", v.frame, x, y, v.flip, 0, Breeze.at(x) * 0.05 * (v.side == "stand" and -1 or 1), 2)
  end end
  love.graphics.setColor(1, 1, 1)
end

-- the black shapes of one of the LAYERS
function Veil:drawFront(n, ex, ey, off, fx, fy)
  love.graphics.setColor(LAYERS[n].c)
  for _, v in ipairs(self) do if v.layer == n then
    local x, y = place(v, LAYERS[n].lag, ex, ey, off, fx, fy)
    Decor.sprite("front", v.frame, x, y, v.flip, 0, v.kind == "hang" and Breeze.at(x) * 0.015 or 0, 2)
  end end
  love.graphics.setColor(1, 1, 1)
end
Veil.LAYERS, Veil.FRONT, Veil.LEAVES = #LAYERS, LAYERS, ROWS_OF

return Veil

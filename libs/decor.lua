-- What grows, hangs and stands in the places: leafy shelves, thorns, plants, boughs, doors. Sprites from sprites/places
-- (tools/spriteGen), put where the layout has them, and a scatter of moss, shoots and hanging twigs of its own where it
-- has nothing. Most are drawn before the ground, which hides their roots, so they grow out of it. Plants lean with the breeze.
local Thorns = require("libs.thorns")
local Breeze = require("libs.breeze")

local Decor = {}

local CELL, COLS, ROWS = 32, 30, 20

-- the sheets, as in build.py: the size of a cell and its origin
local SHEETS = {
  flora = { w = 96, h = 96, ox = 48, oy = 72 }, shelf = { w = 64, h = 56, ox = 16, oy = 10 },
  trail = { w = 72, h = 112, ox = 36, oy = 6 }, thorns = { w = 200, h = 200, ox = 100, oy = 100 }, blades = { w = 232, h = 232, ox = 116, oy = 116 },
  hanging = { w = 64, h = 72, ox = 32, oy = 10 }, bough = { w = 152, h = 112, ox = 76, oy = 22 },
  gates = { w = 144, h = 144, ox = 72, oy = 132 }, obstacles = { w = 176, h = 160, ox = 88, oy = 40 },
}
-- plants: the first of their variants in the sheet (each has four frames, leaning more and more), and how many there are
local FLORA = {
  T = { 0, 2 }, m = { 2, 2 }, o = { 4, 2 }, r = { 6, 2 }, f = { 8, 3 }, w = { 11, 3 }, g = { 14, 3 }, k = { 17, 2 }, h = { 19, 2 },
  edge = { 21, 2 }, cover = { 23, 3 },
}
local WILLOW = { f = { 26, 2 }, g = { 28, 3 }, edge = { 31, 2 }, cover = { 33, 3 } } -- the same, as they look in the Cradlewood
local TRAIL = { oak = { 3, 2 }, willow = { 0, 3 } }
local GATES = { Z = 0, X = 1, x = 1, J = 2, q = 3 }
local BOARD, THREADS = 4, 5
local POD, CAGE = 0, 4
local LEAF = { canopy = "oak", boughs = "oak", willows = "willow" } -- in the hollow trunks nothing grows by itself
local SHELF = { oak = 0, willow = 5 }
local BARE = 10

local function load(name)
  local s = SHEETS[name]
  if not s.image then
    s.image, s.quads = love.graphics.newImage("sprites/places/" .. name .. ".png"), {}
    s.image:setFilter("nearest", "nearest")
    local w, h = s.image:getDimensions()
    for i = 0, w / s.w * h / s.h - 1 do s.quads[i] = love.graphics.newQuad(i * s.w % w, math.floor(i * s.w / w) * s.h, s.w, s.h, w, h) end
  end
  return s
end

local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - math.floor(v)
end

-- what the thorn cells of a pane are, by its spikes: emberthorn if it doesn't say
local SPIKES = { splinters = 27, cutgrass = 54 }

-- what a pane holds: under is drawn before the ground, over after it. at(c, r) gives a cell, looking into the panes around;
-- nil past the edge of the world
function Decor.place(p, at)
  local under, over = {}, {}
  local leaf = LEAF[p.place]
  local wc, wr = p.gx * COLS, p.gy * ROWS
  local function put(list, sheet, frame, x, y, more)
    local it = more or {}
    it.sheet, it.frame, it.x, it.y, it.seed = sheet, frame, x, y, (x + p.gx * COLS * CELL) * 0.013 + y * 0.007
    list[#list + 1] = it
  end
  local function rnd(c, r, s) return hash(c + wc, r + wr, s) end
  local function plant(list, kind, c, r, x, y, flip)
    local k = leaf == "willow" and WILLOW[kind] or FLORA[kind]
    put(list, "flora", (k[1] + math.floor(rnd(c, r, 1) * k[2])) * 4, x, y, { sway = true, flip = flip })
  end
  local function solid(c, r) local ch = at(c, r) return ch == nil or ch == "#" end
  local function thorny(c, r) for d = -1, 1 do if (Thorns.is(at(c + d, r) or "") or at(c + d, r) == "V") then return true end end end
  local function eachCell(fn) for r = 0, ROWS - 1 do for c = 0, COLS - 1 do fn(p.cells[r][c], c, r, (c + 0.5) * CELL, (r + 1) * CELL) end end end

  if leaf then eachCell(function(ch, c, r, x) -- hanging from the undersides, where there is room
    if ch == "#" and not solid(c, r + 1) and rnd(c, r, 2) < (leaf == "willow" and 0.42 or 0.2) then
      for d = 1, 4 do if (at(c, r + d) or "#") ~= "." then return end end
      local k = TRAIL[leaf]
      put(under, "trail", (k[1] + math.floor(rnd(c, r, 3) * k[2])) * 4, x, (r + 1) * CELL - 4, { sway = true, flip = rnd(c, r, 4) > 0.5 })
    end
  end) end
  eachCell(function(ch, c, r, x, y)
    if GATES[ch] then put(under, "gates", GATES[ch], x, y)
    elseif ch == "|" then put(under, "gates", THREADS + (c + wc) % 2, x, y)
    elseif ch == "s" and type(p.signTexts[1]) == "string" then put(under, "gates", BOARD, x, y) -- not carved: the training room
    elseif ch == "c" then
      local top = r
      while not solid(c, top - 1) do top = top - 1 end
      put(under, "hanging", CAGE, x, y - 48, { alive = true, top = top * CELL - 8 })
    elseif ch == "i" then -- from the ground below, else out of a wall beside it (Room:build puts a fly's feet on it)
      local tip = y - 10
      for k = 1, 3 do if solid(c, r + k) then put(under, "bough", k - 1, x, tip, { flip = rnd(c, r, 5) > 0.5 }) return end end
      for k = 1, 3 do for _, d in ipairs({ -1, 1 }) do
        if solid(c + d * k, r) then put(under, "bough", 2 + k, x, tip, { flip = d > 0 }) return end
      end end
    end
  end)
  if leaf then eachCell(function(ch, c, r, x) -- on the ground: moss, now and then a shoot, and leaves over the corners
    if ch ~= "#" or solid(c, r - 1) or thorny(c, r - 1) then return end
    local y, above = r * CELL, at(c, r - 1)
    if rnd(c, r, 6) < 0.5 and solid(c - 1, r) and solid(c + 1, r) then plant(under, "cover", c, r, x, y, rnd(c, r, 7) > 0.5) end
    if above == "." and rnd(c, r, 8) < 0.12 and solid(c - 1, r) and solid(c + 1, r) then plant(under, "g", c, r, x, y, rnd(c, r, 9) > 0.5) end
    for d = -1, 1, 2 do
      if not solid(c + d, r) and not solid(c + d, r - 1) then plant(over, "edge", c, r, x + d * CELL / 2, y, d < 0) end
    end
  end) end
  eachCell(function(ch, c, r, x, y)
    if FLORA[ch] then plant(under, ch, c, r, x, y, ch ~= "T" and rnd(c, r, 10) > 0.5) end
  end)
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do if p.cells[r][c] == "=" then
      local piece = at(c - 1, r) ~= "=" and 0 or at(c + 1, r) ~= "=" and 4 or 1 + math.floor(rnd(c, r, 11) * 3)
      put(under, "shelf", (SHELF[leaf] or BARE) + piece, c * CELL, r * CELL)
    end end
  end
  for _, b in ipairs(Thorns.find(function(c, r) return p.cells[r] and p.cells[r][c] end, 0, COLS - 1, 0, ROWS - 1)) do
    -- shortcut: drawn up to three cells tall, like the tallest there are; draw a taller one if a layout ever has it
    local tall = (math.min(3, b.n) - 1) * 3 + (SPIKES[p.spikes] or 0)
    for i = 0, b.len - 1 do
      local variant = math.floor(rnd(b.c + i, b.r + i, 12) * 3)
      local along = (i + 0.5) * CELL
      if b.ch == "^" then put(under, "thorns", tall + variant, b.c * CELL + along, (b.r + 1) * CELL, { flip = rnd(i, b.c, 13) > 0.5 })
      elseif b.ch == "v" then put(under, "thorns", 9 + tall + variant, b.c * CELL + along, b.r * CELL, { flip = rnd(i, b.c, 13) > 0.5 })
      elseif b.ch == ">" then put(under, "thorns", 18 + tall + variant, b.c * CELL, b.r * CELL + along)
      else put(under, "thorns", 18 + tall + variant, (b.c + 1) * CELL, b.r * CELL + along, { flip = true }) end
    end
  end
  for _, o in ipairs(p.obstacles or {}) do put(under, "obstacles", o.frame, o.x + o.w / 2, o.y) end -- the moving ones: libs/obstacle.lua
  return { under = under, over = over, wx = p.gx * COLS * CELL }
end

-- how far a plant leans, 0..3: the breeze as it passes, and a flutter of its own
function Decor.lean(wx, seed)
  return math.max(0, math.min(3, math.floor((Breeze.at(wx) * 0.8 + 0.12 + 0.14 * math.sin(Breeze.t * 3.1 + seed * 40)) * 4)))
end

-- from where it is tied to where it hangs
-- fade: "top" or "foot", the end that thins out over nothing, where there is nothing to hold it
function Decor.vine(x0, y0, x1, y1, color, fade)
  local c = color or { 0.36, 0.27, 0.22 }
  for y = y0, y1, 2 do
    love.graphics.setColor(c[1], c[2], c[3], fade and math.min(1, (fade == "top" and y - y0 or y1 - y) / 160) or 1)
    love.graphics.rectangle("fill", math.floor(x0 + (x1 - x0) * (y - y0) / math.max(1, y1 - y0)) - 1, y, 2, 2)
  end
  love.graphics.setColor(1, 1, 1)
end

-- roots grown across a door d (x, y, w, h), from above and below by turns. shut: how far, 0..1
function Decor.roots(d, shut)
  local lg, S = love.graphics, 2
  for i = 0, math.floor(d.w / 5) - 1 do
    local x = d.x + 1 + i * 5
    local len = d.h * math.min(1, shut * 1.25 - (i % 3) * 0.12)
    for k = 0, math.max(0, len), S do
      local y = i % 2 == 0 and d.y + k or d.y + d.h - k - S
      local xx = x + math.floor(math.sin(k * 0.07 + i * 1.8) * 3) * S
      lg.setColor(0.07, 0.05, 0.04) lg.rectangle("fill", xx - S, y, 5 * S, S)
      lg.setColor(0.36, 0.25, 0.16) lg.rectangle("fill", xx, y, 3 * S, S)
      lg.setColor(0.56, 0.41, 0.26) lg.rectangle("fill", xx, y, S, S)
    end
  end
  lg.setColor(1, 1, 1)
end

-- a branch of the wheel (libs/obstacle.lua), from its hub to a log
function Decor.spoke(x0, y0, x1, y1)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) / 2
  for pass = 1, 2 do
    if pass == 1 then love.graphics.setColor(0.12, 0.07, 0.125) else love.graphics.setColor(0.4, 0.27, 0.2) end
    for i = 0, n do love.graphics.rectangle("fill", math.floor(x0 + (x1 - x0) * i / n) - 4 + pass, math.floor(y0 + (y1 - y0) * i / n) - 4 + pass, 8 - 2 * pass, 8 - 2 * pass) end
  end
  love.graphics.setColor(1, 1, 1)
end

-- one frame of a sheet, its origin at x, y
function Decor.sprite(sheet, frame, x, y, flip, angle)
  local s = load(sheet)
  love.graphics.draw(s.image, s.quads[frame], math.floor(x + 0.5), math.floor(y + 0.5), angle or 0, flip and -1 or 1, 1, s.ox, s.oy)
end

-- the lit pod (libs/lantern.lua) and the cage of roots (also libs/tock.lua), hanging from x, y; their lights move with time
function Decor.pod(x, y, seed, angle) Decor.sprite("hanging", POD + math.floor(Breeze.t * 5 + seed) % 4, x, y, false, angle) end
function Decor.cage(x, y, seed, top)
  if top then Decor.vine(x, top, x, y) end
  Decor.sprite("hanging", CAGE + math.floor(Breeze.t * 5 + seed) % 4, x, y)
end

-- list: a pane's under or over
function Decor.draw(decor, list)
  love.graphics.setColor(1, 1, 1)
  for _, it in ipairs(decor[list]) do
    if it.alive then Decor.cage(it.x, it.y, it.seed, it.top)
    else Decor.sprite(it.sheet, it.frame + (it.sway and Decor.lean(it.x + decor.wx, it.seed) or 0), it.x, it.y, it.flip) end
  end
end

return Decor

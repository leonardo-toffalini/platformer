-- The new first level's scenery: the ground as a heap of moss, leaves, logs, roots and stones, the same heaps dimmer in the fog behind, trunks far off,
-- and a few black limbs and leaves out of focus right before the eye, as in the study of libs/grotto.lua. Nothing of it is placed by hand: libs/heap.lua lays it
-- all from the rows of the level, so whatever is changed in the layout, in the level editor or in the file, the scenery is another one with it.
-- It dresses sketches (libs/sketch.lua) that have more than a screen or two; the editor keeps showing the plain shapes,
-- and with `scene = "plain"` beside `sketch = true` in the layout they are all there is. The pieces are drawn with
-- Platelet, light and all: tools/plateletGen.
local Air = require("libs.air")
local Heap = require("libs.heap")
local Sheet = require("libs.underwoodsheet")

local Underwood = {}

local CELL, COLS, ROWS = 32, 30, 20
local W, H = COLS * CELL, ROWS * CELL
local floor, max, min = math.floor, math.max, math.min
local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - floor(v)
end

-- as in libs/heap.lua. The pictures have their light in them, so nothing is lit. Where the frog is, is the brightest and the only sharp layer: the further
-- another is from it, to the back or to the front, the dimmer it is and the more out of focus. dim: how light the fog before it is, that it fades into
local LAYERS = {
  far = { lag = 0.46, up = 0.2, fog = 0.74, dim = 0.6, c = 0.62, bright = 1 }, back = { lag = 0.3, up = 0.12, fog = 0.52, dim = 0.75, c = 0.7, bright = 1 },
  near = { lag = 0.15, up = 0.05, fog = 0.28, dim = 1.05, c = 0.8, bright = 1 },
  ground = { c = 1.42, bright = 1 },
  lip = { lag = -0.06, up = -0.01, c = 0.5, bright = 1, down = 46 }, lip2 = { lag = -0.14, up = -0.02, c = 0.24, bright = 1, down = 92 },
  black = { lag = -0.34, up = -0.05, bright = 1, front = true }, close = { lag = -0.7, up = -0.08, bright = 1, front = true },
}
for _, l in pairs(LAYERS) do if l.lag then Air.depth(l) end end
Underwood.BEHIND, Underwood.BEFORE = { "far", "back", "near" }, { "lip", "lip2", "black", "close" }

-- what grows where: leafy at the top of the level, mossy in the middle, dry leaves at the bottom and in hollow trunks. mass: what a place is all of,
-- one going over into the next; accent: what stands in it in small groups
local OF = {
  crown = { mass = { "oak", "moss", "oak" }, accent = { "fern", "log", "bloom", "roots", "rock" }, back = { "oak", "moss" }, hang = { "drape", "vine", "drape" }, tint = { 1, 1, 0.96 }, fog = { 0.17, 0.4, 0.24 } },
  middle = { mass = { "moss", "olive", "moss" }, accent = { "rock", "roots", "fern", "husk", "log", "rock" }, back = { "moss", "olive" }, hang = { "drape", "drape", "vine" }, tint = { 1, 1, 1 }, fog = { 0.12, 0.35, 0.25 } },
  bottom = { mass = { "olive", "dry", "olive" }, accent = { "roots", "caps", "rock", "log", "stump", "roots" }, back = { "olive", "dry" }, hang = { "tail", "tail", "drape" }, tint = { 0.9, 0.96, 1 }, fog = { 0.12, 0.27, 0.25 } },
}
-- bare: what lies under thorns, dark: it is a sign of danger
local KIT = { sheet = Sheet, layers = LAYERS, of = OF, painted = "sprites/places/underwood.png", front = "sprites/places/underwoodfront.png",
  rare = { stump = 560, husk = 480, fern = 60 }, large = { husk = true, stump = true },
  post = { "moss", "olive", "oak" }, bare = { "roots", "rock", "roots" }, swags = 0.45, tufts = 0.6, lens = 14 } -- lens: as LENS in libs/heap.lua; tools/plateletGen/build.py blurs the black ones by it
Underwood.KIT = KIT

-- whether a level is dressed in this
function Underwood.dresses(layout) return layout.sketch and not layout.scene and #layout.panes > 2 or false end

-- what a pane is made of. top, bottom: the highest and lowest row of panes in the level
function Underwood.lookOf(p, top, bottom)
  if p.place == "trunk" then return "bottom" end
  local k = (p.gy - top + 0.5) / (bottom - top + 1)
  return k < 0.28 and "crown" or k < 0.7 and "middle" or "bottom"
end

-- where everything of a pane goes. p: gx, gy, look, boss, shop. The rest as for Heap.plan
function Underwood.plan(p, at, hidden, shown, rest)
  local out, open = Heap.plan(p, at, hidden, shown, rest, KIT), false
  for a in pairs(out) do open = open or type(a) == "table" end
  -- there is a secret: what lies over it is a list of its own, and under that the wood is as it is seen once the way in is found
  if open then out.ground = Heap.plan(p, at, nil, shown, rest, KIT).ground end
  return out
end

---------------------------------------------------------------- the dress of a pane

local Dress = {}
Dress.__index = Dress

-- p: the pane, at, hidden, shown: as for Heap.plan
function Underwood.new(p, look, at, hidden, shown)
  return setmetatable({ about = { gx = p.gx, gy = p.gy, look = look, boss = p.boss, shop = p.shop }, pane = p, look = look, at = at, hidden = hidden, shown = shown }, Dress)
end

-- lays it, for budget seconds, or all of it. Returns whether there was anything left to do
function Dress:grow(budget)
  if self.batches then return false end
  local till, n = budget and love.timer.getTime() + budget, 0
  self.work = self.work or coroutine.create(function(rest)
    local out = {}
    Heap.lay(out, Underwood.plan(self.about, self.at, self.hidden, self.shown, rest), self.look, rest, KIT)
    out.wood, out.shelves = self:body(rest)
    self.batches = out
  end)
  self.till = till
  repeat
    local ok, err = coroutine.resume(self.work, function(now)
      n = n + 1
      if self.till and (now or n % 8 == 0) and love.timer.getTime() > self.till then coroutine.yield() end
    end)
    if not ok then error(err, 0) end
  until budget or self.batches
  if self.batches then self.work = nil end
  return true
end

-- what lies under the heap of the ground, a little in from the edge of the wood, where there is only its scenery; and the platforms, each a row of cushions
local dot
function Dress:body(rest)
  dot = dot or love.graphics.newImage(love.image.newImageData(1, 1, "rgba8", "\255\255\255\255"))
  local wood = love.graphics.newSpriteBatch(dot, 600, "static")
  wood:setColor(0.06, 0.1, 0.06)
  local function solid(c, r) return self.at(c, r) == "#" end
  for r = 0, ROWS - 1 do rest() for c = 0, COLS - 1 do if solid(c, r) then
    local a, b, t, d = solid(c - 1, r), solid(c + 1, r), solid(c, r - 1), solid(c, r + 1)
    local side, high = (t and d) and 9 or 22, (a and b) and 9 or 22 -- further in at the corners
    local x0, x1, y0, y1 = a and 0 or side, b and CELL or CELL - side, t and 0 or high, d and CELL or CELL - high
    if x1 > x0 and y1 > y0 then wood:add(c * CELL + x0, r * CELL + y0, 0, x1 - x0, y1 - y0) end
  end end end
  local shelves = love.graphics.newSpriteBatch(KIT.sheets.ground, 64, "static")
  for _, s in ipairs(self.pane.oneways) do
    rest()
    local n = max(1, floor(s.w / 34 + 0.5))
    for _, back in ipairs({ true, false }) do for i = 1, n do
      local h = hash(floor(s.x / 8) + self.pane.gx * 97 + i, floor(s.y / 8) + self.pane.gy * 61, back and 82 or 81)
      local kind = OF[self.look].back[1 + floor(hash(floor(s.x / 8), floor(s.y / 8), 83) * #OF[self.look].back)]
      if back then kind = OF[self.look].hang[1 + floor(h * #OF[self.look].hang)] end
      local which = 1 + floor(h * 977 % 1 * #Sheet.heap[kind])
      local f = Sheet.heap[kind][which]
      local wide = s.w / n + 14
      local k, x = min(back and 0.4 or 1, wide / (f[3] - 24)), s.x + (i - 0.5) * s.w / n
      if back then shelves:setColor(0.7, 0.7, 0.7) else shelves:setColor(1.15, 1.15, 1.15) end
      if not back or h < 0.6 then shelves:add(KIT.quads[kind][which], floor(x), floor(s.y + (back and 6 or -4)), 0, h * 31 % 1 > 0.5 and k or -k, back and k or min(k, 24 / (f[4] - 24)), f[5] + 3, back and f[6] + 3 or 15) end
    end end
  end
  return wood, shelves
end
function Dress:drawBody()
  if not self.batches then return end
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(self.batches.wood)
  love.graphics.draw(self.batches.shelves)
end

function Dress:draw(layer, ex, ey, fog)
  local b, l = self.batches and self.batches["heap " .. layer], LAYERS[layer]
  if not b or l.lag and not Air.reaches(l, ex, ey) then return end
  if l.fog then Air.begin({ fog[1] * l.dim, fog[2] * l.dim, fog[3] * l.dim }, l.fog) end
  love.graphics.setColor(l.bright, l.bright, l.bright)
  if l.lag then love.graphics.draw(b, Air.move(l, ex, ey)) else love.graphics.draw(b) end
  love.graphics.setShader()
  love.graphics.setColor(1, 1, 1)
end

-- what lies over the secrets that aren't found yet
function Dress:drawCovers()
  for a, b in pairs(self.batches or {}) do if type(a) == "table" and a.k < 1 then
    love.graphics.setColor(1, 1, 1, 1 - a.k)
    love.graphics.draw(b)
  end end
  love.graphics.setColor(1, 1, 1)
end

---------------------------------------------------------------- what is furthest off

-- the fog's color where the eye is, going over from one look into the next. looks: of the pane it is in, and of the one above or below that is closer; k: how far toward that one
function Underwood.fog(look, other, k)
  local a, b = OF[look].fog, OF[other or look].fog
  return { a[1] + (b[1] - a[1]) * k, a[2] + (b[2] - a[2]) * k, a[3] + (b[3] - a[3]) * k }
end

-- the light in the fog, and the great trunks and mushrooms in it. x, y: where the view is in the level, of w by h pixels
local FAR = { { lag = 0.8, step = 250, size = 1.5, fog = 0.9, dim = 0.38, seed = 3 }, { lag = 0.62, step = 390, size = 2.3, fog = 0.84, dim = 0.48, seed = 9 } }
local sky, soft, quads
function Underwood.drawFar(x, y, w, h, fog)
  local lg = love.graphics
  if not sky then
    sky = lg.newMesh({ { 0, 0, 0, 0, 0.18, 0.22, 0.28 }, { 1, 0, 0, 0, 0.18, 0.22, 0.28 }, { 1, 0.6, 0, 0, 0.4, 0.42, 0.48 }, { 0, 0.6, 0, 0, 0.4, 0.42, 0.48 }, { 1, 1, 0, 0, 0.2, 0.24, 0.3 }, { 0, 1, 0, 0, 0.2, 0.24, 0.3 } }, "triangles")
    sky:setVertexMap(1, 2, 3, 1, 3, 4, 4, 3, 5, 4, 5, 6)
    soft, quads = Air.soften(KIT.painted, 9, nil, 0.5), {}
    local sw, sh = lg.newImage(KIT.painted):getDimensions()
    for _, kind in ipairs({ "trunk", "tall" }) do quads[kind] = {} for i, f in ipairs(Sheet.heap[kind]) do quads[kind][i] = lg.newQuad(f[1] - 3, f[2] - 3, f[3] + 6, f[4] + 6, sw, sh) end end
  end
  lg.setColor(fog)
  lg.draw(sky, 0, 0, 0, w, h)
  for i = floor(x * 0.12 / 330) - 1, floor((x * 0.12 + w) / 330) + 1 do -- where the light comes through
    lg.setColor(fog[1] * 0.72, fog[2] * 0.6, fog[3] * 0.54, 0.25 + 0.3 * hash(i, 5))
    lg.draw(Air.puff(), (i + hash(i, 6)) * 330 - x * 0.12, h * (0.2 + 0.4 * hash(i, 7)) - y * 0.05 % 60, 0, 5 + 3 * hash(i, 8), 6 + 5 * hash(i, 9), 32, 32)
  end
  for _, l in ipairs(FAR) do
    local vx, vy = x * (1 - l.lag), y * (1 - l.lag) * 0.6
    Air.begin({ fog[1] * l.dim, fog[2] * l.dim, fog[3] * l.dim * 1.1 }, l.fog)
    lg.setColor(0.4, 0.45, 0.45)
    for i = floor(vx / l.step) - 1, floor((vx + w) / l.step) + 1 do
      local n = hash(i, l.seed)
      local px = (i + 0.2 + 0.6 * hash(i, l.seed, 2)) * l.step - vx
      local f = Sheet.heap.trunk[4 + floor(n * 3)]
      local size = l.size * (0.7 + 0.6 * hash(i, l.seed, 3))
      local tall = 340 * size
      for j = floor(vy / tall) - 1, floor((vy + h) / tall) + 1 do lg.draw(soft, quads.trunk[4 + floor(n * 3)], px, (j + 1) * tall - vy, 0, n * 9 % 1 > 0.5 and size or -size, size, f[5] + 3, f[6] + 3) end
    end
    lg.setShader()
  end
  lg.setColor(1, 1, 1)
end

Underwood.LAYERS, Underwood.OF = LAYERS, OF
return Underwood

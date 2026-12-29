-- The signs of a painted level. In the pane each is a small board on a post; beside it, the interact button opens a
-- close-up of its planks: the words scratched into the wood in one shaky hand, a small carved picture where a move is
-- new, and the Writer's three smudged dots.
-- Each one was left by one of three lives (LORE.md), so the wood is old, worn or fresh, but the hand is the same.
local Input = require("libs.input")

local Carving = {}

local S = 2     -- screen pixels per art pixel in the pane
local CLOSE = 3 -- and in the close-up
local WIDTH = 100 -- of the words, in art pixels
local floor, noise = math.floor, love.math.noise
local function hash(a, b) local v = math.sin(a * 127.1 + (b or 0) * 311.7) * 43758.5453 return v - floor(v) end
local function ramp(list)
  local t = {}
  for h in list:gmatch("#(%x+)") do
    t[#t + 1] = { tonumber(h:sub(1, 2), 16) / 255, tonumber(h:sub(3, 4), 16) / 255, tonumber(h:sub(5, 6), 16) / 255 }
  end
  return t
end

-- by life: the wood from light to dark, then the cut, the lit lip under it, and the dots
local WOOD = {
  { wood = ramp("#989282 #7f796a #676154 #4c473f"), cut = ramp("#1d1a19")[1], lip = ramp("#b5af9d")[1], dots = ramp("#c9c0a6 #a89f88") },
  { wood = ramp("#ad8257 #926a45 #765338 #553b29"), cut = ramp("#1e120c")[1], lip = ramp("#cda070")[1], dots = ramp("#dcbb88 #b8935f") },
  { wood = ramp("#d0a871 #b88d59 #9b7046 #724f32"), cut = ramp("#2a170c")[1], lip = ramp("#f0d09a")[1], dots = ramp("#f6e0b4 #dcb87e") },
}
local MOSS = ramp("#8fb35a #64893f #42632f")

-- the alphabet: rows from top to bottom; capitals don't exist. The number is the first row (0 = tall letters, 2 = the others)
local GLYPHS = {
  a = { 2, ".##.", "...#", ".###", "#..#", ".###" }, b = { 0, "#...", "#...", "###.", "#..#", "#..#", "#..#", "###." },
  c = { 2, ".###", "#...", "#...", "#...", ".###" }, d = { 0, "...#", "...#", ".###", "#..#", "#..#", "#..#", ".###" },
  e = { 2, ".##.", "#..#", "####", "#...", ".###" }, f = { 0, "..##", ".#..", "###.", ".#..", ".#..", ".#..", ".#.." },
  g = { 2, ".###", "#..#", "#..#", ".###", "...#", "...#", "###." }, h = { 0, "#...", "#...", "###.", "#..#", "#..#", "#..#", "#..#" },
  i = { 0, "#", ".", "#", "#", "#", "#", "#" }, j = { 0, ".#", "..", ".#", ".#", ".#", ".#", ".#", ".#", "#." },
  k = { 0, "#...", "#...", "#..#", "#.#.", "##..", "#.#.", "#..#" }, l = { 0, "#.", "#.", "#.", "#.", "#.", "#.", ".#" },
  m = { 2, "##.#.", "#.#.#", "#.#.#", "#.#.#", "#...#" }, n = { 2, "###.", "#..#", "#..#", "#..#", "#..#" },
  o = { 2, ".##.", "#..#", "#..#", "#..#", ".##." }, p = { 2, "###.", "#..#", "#..#", "#..#", "###.", "#...", "#..." },
  q = { 2, ".###", "#..#", "#..#", "#..#", ".###", "...#", "...#" }, r = { 2, "#.#", "##.", "#..", "#..", "#.." },
  s = { 2, ".###", "#...", ".##.", "...#", "###." }, t = { 0, ".#..", ".#..", "####", ".#..", ".#..", ".#..", "..#." },
  u = { 2, "#..#", "#..#", "#..#", "#..#", ".###" }, v = { 2, "#...#", "#...#", ".#.#.", ".#.#.", "..#.." },
  w = { 2, "#...#", "#...#", "#.#.#", "#.#.#", ".#.#." }, x = { 2, "#..#", "#..#", ".##.", "#..#", "#..#" },
  y = { 2, "#..#", "#..#", "#..#", ".###", "...#", "...#", "###." }, z = { 2, "####", "..#.", ".#..", "#...", "####" },
  ["0"] = { 0, ".##.", "#..#", "#..#", "#..#", "#..#", "#..#", ".##." }, ["1"] = { 0, ".#", "##", ".#", ".#", ".#", ".#", ".#" },
  ["2"] = { 0, ".##.", "#..#", "...#", "..#.", ".#..", "#...", "####" }, ["3"] = { 0, "###.", "...#", "...#", ".##.", "...#", "...#", "###." },
  ["4"] = { 0, "#..#", "#..#", "#..#", "####", "...#", "...#", "...#" }, ["5"] = { 0, "####", "#...", "###.", "...#", "...#", "...#", "###." },
  ["6"] = { 0, ".##.", "#...", "#...", "###.", "#..#", "#..#", ".##." }, ["7"] = { 0, "####", "...#", "...#", "..#.", "..#.", ".#..", ".#.." },
  ["8"] = { 0, ".##.", "#..#", "#..#", ".##.", "#..#", "#..#", ".##." }, ["9"] = { 0, ".##.", "#..#", "#..#", ".###", "...#", "...#", ".##." },
  ["."] = { 6, "#" }, [","] = { 6, ".#", "#." }, ["'"] = { 0, "#", "#" },
}
local SPACE, LINE, MARGIN = 4, 12, 7

local function widthOf(text)
  local w = 0
  for ch in text:gmatch(".") do w = w + (ch == " " and SPACE or #GLYPHS[ch][2] + 1) end
  return w - 1
end

-- breaks a sentence where it would run past width
local function split(sentence, width)
  local lines, line = {}, nil
  for word in sentence:gmatch("%S+") do
    local longer = line and line .. " " .. word or word
    if line and widthOf(longer) > width then lines[#lines + 1] = line line = word else line = longer end
  end
  lines[#lines + 1] = line
  return lines
end

-- every sentence in as few lines as width allows, and those about equally long
local function wrap(text, width)
  local all = {}
  for sentence in text:lower():gmatch("[^\n]+") do
    local lines, tight = split(sentence, width), width
    while tight > 20 do
      tight = tight - 2
      local closer = split(sentence, tight)
      if #closer > #lines then break end
      local fits = true
      for _, l in ipairs(closer) do fits = fits and widthOf(l) <= tight end
      if not fits then break end
      lines = closer
    end
    for _, l in ipairs(lines) do all[#all + 1] = l end
  end
  return all
end

---------------------------------------------------------------- the carved pictures: how a move is done

local function line(cut, x0, y0, x1, y1)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0), 1)
  for i = 0, n do cut(floor(x0 + (x1 - x0) * i / n + 0.5), floor(y0 + (y1 - y0) * i / n + 0.5)) end
end
local function shape(cut, x, y, rows)
  for j, row in ipairs(rows) do for i = 1, #row do if row:sub(i, i) == "#" then cut(x + i - 1, y + j - 1) end end end
end
local SYMBOLS = {
  down = { "..#..", "..#..", "#.#.#", ".###.", "..#.." },
  left = { "..#..", ".#...", "#####", ".#...", "..#.." }, right = { "..#..", "...#.", "#####", "...#.", "..#.." },
  enter = { "....#", "..#.#", ".#..#", "#####", ".#...", "..#.." }, m = { "#...#", "##.##", "#.#.#", "#...#", "#...#" },
  a = { ".##.", "#..#", "####", "#..#", "#..#" }, y = { "#.#", "#.#", ".#.", ".#.", ".#." },
  e = { "###", "#..", "##.", "#..", "###" }, up = { "..#..", ".###.", "#.#.#", "..#..", "..#.." },
  back = { "#####", ".....", "#####", ".....", "#####" }, space = { "#.......#", "#########" },
  cross = { "...#...", "..###..", "...#...", ".#...#.", "#######", ".#...#.", "...#...", "..###..", "...#..." },
}
local FROG = { "....##..", "...#..#.", "..#..#.#", ".#.....#", "#..#.##.", "#.##.#..", "########" }
local FLY = { "##.#.", ".###.", "..###", "...#." }
local BEETLE = { "...###...", "..#.#.#..", ".#..#..##", "#########", ".#..#..#." }

-- a key (square), or a button of a gamepad (with its corners off), with its sign inside. Returns where the next thing goes
local function key(cut, x, y, sym, pad)
  local rows = SYMBOLS[sym]
  local w, h = #rows[1] + 5, 11
  for i = 0, w do if not (pad and (i == 0 or i == w)) then cut(x + i, y) cut(x + i, y + h) end end
  for j = 1, h - 1 do if not (pad and (j == 1 or j == h - 1)) then cut(x, y + j) cut(x + w, y + j) end end
  shape(cut, x + 3, y + floor((h - #rows) / 2) + 1, rows)
  return x + w + 3
end

local PICTURES = {
  walk = { w = 66, draw = function(cut, x, y, pad)
    if pad then shape(cut, x + 8, y + 1, SYMBOLS.cross) x = x + 24
    else x = key(cut, x, y, "left") x = key(cut, x, y, "right") end
    shape(cut, x + 1, y + 5, FROG)
    x = key(cut, x + 16, y, pad and "back" or "m", pad)
    -- the map: a folded leaf of bark with a way on it
    line(cut, x, y + 2, x + 10, y + 1) line(cut, x, y + 10, x + 10, y + 9) line(cut, x, y + 2, x, y + 10) line(cut, x + 10, y + 1, x + 10, y + 9)
    cut(x + 2, y + 7) cut(x + 4, y + 5) cut(x + 6, y + 6) cut(x + 8, y + 4)
  end },
  jump = { w = 58, draw = function(cut, x, y, pad) -- held longer, it goes higher
    x = key(cut, x, y, pad and "a" or "space", pad) + (pad and 6 or 1)
    shape(cut, x, y + 5, FROG)
    for _, a in ipairs({ { 14, 5, 2 }, { 24, 13, 1 } }) do
      for i = 0, a[1] * 2 do
        local t = i / (a[1] * 2)
        if i % (a[3] * 2) < a[3] then cut(floor(x + 9 + a[1] * t + 0.5), floor(y + 11 - math.sin(t * math.pi) * a[2] + 0.5)) end
      end
    end
    line(cut, x + 30, y + 10, x + 33, y + 11) line(cut, x + 35, y + 8, x + 33, y + 11)
  end },
  poke = { w = 68, draw = function(cut, x, y, pad)
    x = key(cut, x, y, pad and "y" or "enter", pad)
    shape(cut, x + 1, y + 1, SYMBOLS.cross)
    x = x + 13
    shape(cut, x, y + 5, FROG)
    line(cut, x + 9, y + 8, x + 20, y + 4)
    shape(cut, x + 22, y + 1, FLY)
  end },
  bounce = { w = 72, draw = function(cut, x, y, pad) -- falling on a skater with the tongue out, and up again
    if pad then shape(cut, x, y + 2, SYMBOLS.cross) x = x + 10 else x = key(cut, x, y, "down") end
    x = key(cut, x, y, pad and "y" or "enter", pad)
    shape(cut, x + 4, y - 2, FROG)
    line(cut, x + 8, y + 6, x + 8, y + 9)
    line(cut, x + 2, y + 10, x + 15, y + 10) line(cut, x + 2, y + 10, x, y + 12) line(cut, x + 15, y + 10, x + 17, y + 12)
    for i = 0, 8, 2 do cut(x + 17 + i, y + 8 - floor(math.sin(i / 8 * 2) * 7 + 0.5)) end
  end },
  over = { w = 84, draw = function(cut, x, y, pad) -- diving on a fly, off it, and on over the gap
    if pad then shape(cut, x, y + 2, SYMBOLS.cross) x = x + 10 else x = key(cut, x, y, "right") x = key(cut, x, y, "down") end
    x = key(cut, x, y, pad and "y" or "enter", pad)
    shape(cut, x + 1, y - 2, FROG)
    line(cut, x + 9, y + 4, x + 13, y + 7)
    shape(cut, x + 14, y + 7, FLY)
    for i = 0, 14, 2 do cut(x + 20 + i, y + 6 - floor(math.sin(i / 14 * 2.6) * 7 + 0.5)) end
    line(cut, x + 32, y + 6, x + 38, y + 6)
  end },
  twice = { w = 66, draw = function(cut, x, y, pad)
    x = key(cut, x, y, pad and "y" or "enter", pad)
    x = key(cut, x - 1, y, pad and "y" or "enter", pad)
    shape(cut, x, y + 5, FROG)
    line(cut, x + 9, y + 8, x + 17, y + 8)
    shape(cut, x + 20, y + 7, BEETLE)
    line(cut, x + 22, y + 1, x + 23, y + 4) line(cut, x + 27, y + 1, x + 26, y + 4)
  end },
}

---------------------------------------------------------------- the planks

-- The parts below are also what the map is made of (libs/map.lua).

-- an image to paint on, and the function that sets a pixel of it
function Carving.blank(W, H)
  local img = love.image.newImageData(W, H)
  return img, function(x, y, col, a) if x >= 0 and y >= 0 and x < W and y < H then img:setPixel(x, y, col[1], col[2], col[3], a or 1) end end
end

function Carving.finish(img)
  local out = love.graphics.newImage(img)
  out:setFilter("nearest", "nearest")
  return out
end

-- planks w wide, laid from 2, 2 downward. ends: where each one stops; s: a number that differs from board to board
function Carving.planks(px, life, w, ends, s)
  local look = WOOD[life]
  local dark = look.wood[4]
  local rim = { dark[1] * 0.45, dark[2] * 0.45, dark[3] * 0.5 }
  for k = 0, #ends - 1 do
    local y0, y1 = ends[k] or 0, ends[k + 1] - 1
    local l0, r0 = floor(hash(s, k) * 4), floor(hash(s + 5, k) * 4) -- cut to uneven lengths
    for y = y0, y1 do
      local a, b = l0 + floor(hash(s + y, 2) * 1.7), w - 1 - r0 - floor(hash(s + y, 7) * 1.7)
      for x = a, b do
        local grain = noise(x * 0.018 + s, (y + noise(x * 0.03, k, s) * 5) * 0.42, k * 3)
        local l = 1 + grain * 2.6
        if life == 1 and noise(x * 0.05 + s, y * 0.9, 9) > 0.86 then l = 4 end -- weather cracks
        local col = look.wood[math.max(1, math.min(4, floor(l + 0.3)))]
        if y == y0 then col = look.wood[1] elseif y == y1 or x == a or x == b then col = rim end
        px(x + 2, y + 2, col)
      end
    end
  end
end

-- scratches one line of words through cut(x, y); s and n set how the hand shakes
function Carving.write(cut, text, x, y, s, n)
  local i = 0
  for ch in text:lower():gmatch(".") do
    i = i + 1
    if ch == " " then x = x + SPACE else
      local g = GLYPHS[ch]
      local shake = floor(noise(i * 0.9, n * 7 + s) * 2.6 - 0.8 + 0.5) -- the line wanders up and down
      for j = 2, #g do for q = 1, #g[j] do if g[j]:sub(q, q) == "#" then cut(x + q - 1, y + g[1] + j - 2 + shake) end end end
      if ("fhkmnr"):find(ch, 1, true) and hash(i + s, n) > 0.6 then cut(x, y + 7 + shake) end -- the claw slipped
      x = x + #g[2] + 1
    end
  end
end

-- cuts: a list of { x, y }: first every lit lip, then the cuts over them
function Carving.carve(px, life, cuts)
  local look = WOOD[life]
  for _, p in ipairs(cuts) do px(p[1], p[2] + 1, look.lip) px(p[1] + 1, p[2] + 1, look.lip) end
  for _, p in ipairs(cuts) do px(p[1], p[2], look.cut) end
end

-- the Writer's mark: three smudged dots, one of them dragged
function Carving.mark(px, life, mx, my, s)
  local dots = WOOD[life].dots
  local function dot(x, y, r, drag)
    for q = -3, 3 + drag do for k = -3, 3 do
      local u = q > 0 and math.max(0, q - drag) or q
      if u * u + k * k <= r * r and hash(x + q, y + k + s) > (q > r and 0.45 or 0.1) then px(x + q, y + k, dots[q > r and 2 or 1]) end
    end end
  end
  dot(mx, my, 1.6, 0) dot(mx + 6, my - 4, 1.5, 0) dot(mx + 11, my + 1, 1.8, 3)
end

Carving.WOOD, Carving.widthOf, Carving.shape, Carving.hash = WOOD, widthOf, shape, hash

-- paints a sign's close-up; returns the image
local function paint(c, pad)
  local w, h, s = c.w, c.h, c.seed
  local img, px = Carving.blank(w + 4, h + 4)
  local ends, n = {}, #c.lines -- the planks meet between the lines, never through one
  for k = n % 2 == 0 and 2 or 1, n - 1, 2 do ends[#ends + 1] = MARGIN + k * LINE - 2 end
  if c.picture then ends[#ends + 1] = h - 20 end
  ends[#ends + 1] = h
  Carving.planks(px, c.life, w, ends, s)
  -- moss has had time to settle on the oldest
  if c.life == 1 then
    for x = 2, w do
      local m = noise(x * 0.09, s * 1.3) - 0.48
      for y = 0, floor(m * 13) do px(x + 1, y + 1, MOSS[math.min(3, 1 + floor(y * 0.7 + hash(x, y)))]) end
    end
  end
  local cuts = {}
  local function cut(x, y) cuts[#cuts + 1] = { x + 2, y + 2 } end
  for k, text in ipairs(c.lines) do Carving.write(cut, text, MARGIN + floor(hash(s, k) * 4), MARGIN + (k - 1) * LINE, s, k) end
  if c.picture then PICTURES[c.picture].draw(cut, MARGIN, h - 16, pad) end
  Carving.carve(px, c.life, cuts)
  Carving.mark(px, c.life, c.markX + 2, c.markY + 2, s)
  return Carving.finish(img)
end

-- paints the small board that stands in the pane: the same wood, with scratches too small to read
local function paintSmall(c)
  local look, s = WOOD[c.life], c.seed
  local img = love.image.newImageData(27, 28)
  local function px(x, y, col) if x >= 0 and y >= 0 and x < 27 and y < 28 then img:setPixel(x, y, col[1], col[2], col[3], 1) end end
  local rim = { look.wood[4][1] * 0.45, look.wood[4][2] * 0.45, look.wood[4][3] * 0.5 }
  for y = 12, 27 do for x = -2, 2 do px(13 + x, y, math.abs(x) == 2 and rim or look.wood[x < 0 and 2 or 3]) end end
  for y = 0, 15 do
    local a, b = 1 + floor(hash(floor(y / 8), s) * 2), 25 - floor(hash(floor(y / 8), s + 3) * 2)
    for x = a, b do
      local col = look.wood[math.max(1, math.min(4, floor(1.3 + noise(x * 0.07 + s, y * 0.6) * 2.6)))]
      if y == 1 or y == 9 then col = look.wood[1] end
      if y == 0 or y == 15 or y == 8 or x == a or x == b then col = rim end
      px(x, y, col)
    end
  end
  for x = 5, 20 do if hash(x, s) > 0.25 then px(x, 4 + floor(hash(x, s + 1) * 2), look.cut) end end
  for x = 5, 13 do if hash(x, s + 2) > 0.25 then px(x, 11 + floor(hash(x, s + 4) * 2), look.cut) end end
  px(17, 12, look.dots[1]) px(19, 11, look.dots[2]) px(21, 12, look.dots[1]) px(22, 12, look.dots[2])
  if c.life == 1 then for x = 1, 24 do for y = 0, floor(hash(floor(x / 2), s) * 3.4) - 1 do px(x, y, MOSS[1 + y]) end end end
  local out = love.graphics.newImage(img)
  out:setFilter("nearest", "nearest")
  return out
end

-- def: { words, life = 1..3, picture =, firefly = }; x, y: the foot of the post on the screen
function Carving.new(def, x, y)
  local c = { life = def.life or 2, picture = def.picture, firefly = def.firefly, x = x, y = y, seed = floor(x * 0.37 + y * 1.7) % 97 }
  c.lines = wrap(def[1], WIDTH)
  local w = 0
  for _, l in ipairs(c.lines) do w = math.max(w, widthOf(l)) end
  c.w = math.max(w + 2 * MARGIN + 4, (c.picture and PICTURES[c.picture].w + 24 or 30) + MARGIN)
  c.h = MARGIN + #c.lines * LINE + (c.picture and 21 or 10)
  c.markX, c.markY = c.w - 22, c.h - 7
  return setmetatable(c, { __index = Carving })
end

-- the small board in the pane
function Carving:draw()
  self.small = self.small or paintSmall(self)
  love.graphics.setColor(1, 1, 1)
  love.graphics.draw(self.small, floor(self.x / S) * S - 13 * S, self.y - 26 * S, 0, S, S)
end

-- the interact button as a small key, its middle at x and its top at y. a: how visible
local prompts = {}
function Carving.drawKey(x, y, a, time)
  local sym = Input.pad and "up" or "e"
  if not prompts[sym] then
    local img = love.image.newImageData(14, 14)
    local w = #SYMBOLS[sym][1] + 5
    for y = 1, 12 do for x = 1, w + 1 do
      local edge = x == 1 or x == w + 1 or y == 1 or y == 12
      if not ((x == 1 or x == w + 1) and (y == 1 or y == 12)) then img:setPixel(x, y, edge and 0.1 or 0.9, edge and 0.07 or 0.82, edge and 0.05 or 0.62, 1) end
    end end
    shape(function(x, y) img:setPixel(x, y, 0.15, 0.09, 0.05, 1) end, 4, 4, SYMBOLS[sym])
    prompts[sym] = { image = love.graphics.newImage(img), w = w + 2 }
    prompts[sym].image:setFilter("nearest", "nearest")
  end
  local p = prompts[sym]
  love.graphics.setColor(1, 1, 1, a)
  love.graphics.draw(p.image, floor(x - p.w * S / 2), floor(y + math.sin(time * 3) * 2 + 0.5), 0, S, S)
  love.graphics.setColor(1, 1, 1)
end
-- the button that opens it, over the board
function Carving:drawPrompt(a, time) Carving.drawKey(self.x, self.y - 26 * S - 34, a, time) end

-- the close-up, in the middle of the screen. k: 0..1, how far it has come up
function Carving:drawClose(k, width, height)
  local pad = Input.pad or false
  if self.pad ~= pad then self.pad, self.image = pad, paint(self, pad) end
  local lg = love.graphics
  local x, y = floor((width - self.w * CLOSE) / 2), floor((height - self.h * CLOSE) / 2 + (1 - k) * 50)
  lg.setColor(0.01, 0.02, 0.03, 0.74 * k)
  lg.rectangle("fill", 0, 0, width, height)
  lg.setColor(0, 0, 0, 0.5 * k)
  lg.draw(self.image, x - 2 * CLOSE + 8, y - 2 * CLOSE + 12, 0, CLOSE, CLOSE)
  lg.setColor(0.94, 0.9, 0.84, k)
  lg.draw(self.image, x - 2 * CLOSE, y - 2 * CLOSE, 0, CLOSE, CLOSE)
  lg.setColor(1, 1, 1)
  -- where a firefly hovers to look at the dots
  return x + self.w * CLOSE + 14, y + self.markY * CLOSE - 8
end

return Carving

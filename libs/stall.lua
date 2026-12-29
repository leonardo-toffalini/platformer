local Carving = require("libs.carving")
local Input = require("libs.input")
local Sound = require("libs.sound")

-- What the snail sells: a carved board like the map (libs/map.lua). Interact at the tent opens and closes it, and the game waits meanwhile.
-- The chosen thing is shown large, with its price; below it hangs everything there is, and the empty places are for what comes later.
-- A first version: what is bought is paid for and kept until a new game, but doesn't do anything yet.
local Stall = {}
Stall.__index = Stall

local GOODS = { { id = "map", name = "a map of this place", price = 30 } } -- the price is a guess
Stall.GOODS = GOODS

local S = 3 -- screen pixels per art pixel
local LIFE, SEED = 2, 43
local W, H = 284, 176 -- of the board, in art pixels
local LEAF = { x = 18, y = 16, w = 140, h = 100 } -- the chosen thing
local TEXT = 172 -- where the words begin
local PLACES, PLACE = 4, { x = 18, y = 128, size = 32, step = 40 }
local RAW = { { 0.87, 0.71, 0.49 }, { 0.83, 0.66, 0.44 }, { 0.77, 0.6, 0.39 } } -- wood scraped bare, as on the map
local BARK = { { 0.93, 0.86, 0.69 }, { 0.89, 0.8, 0.62 }, { 0.82, 0.72, 0.54 } } -- the leaf of birch bark a map is drawn on
local WAY, EDGE = { 0.68, 0.53, 0.36 }, { 0.3, 0.19, 0.12 }
local SHADE = { 0.12, 0.07, 0.04 }
local STAIN = { 0.62, 0.1, 0.18 }
local PEARL = { "..xxx..", ".xooox.", "xowwoox", "xowooox", "xooooqx", ".xoqqx.", "..xxx.." }
local SHINE = { x = { 0.14, 0.27, 0.3 }, o = { 0.68, 0.9, 0.88 }, w = { 1, 1, 1 }, q = { 0.42, 0.68, 0.7 } }
local floor, noise = math.floor, love.math.noise

function Stall.new() return setmetatable({ open = false, fade = 0, time = 0, no = 0, row = 1, bought = {} }, Stall) end
-- a new game
function Stall:reset() self.open, self.fade, self.bought = false, 0, {} end

function Stall:toggle()
  self.open = not self.open
  if self.open then self.time, self.no, self.row = 0, 0, 1 end
  Sound.play(self.open and "uiOpen" or "uiClose")
end

-- closes it, and the snail says goodbye
function Stall:shut(shop)
  self:toggle()
  if shop then shop:farewell() end
end

-- pays for the chosen thing out of the purse. Returns whether it could
function Stall:buy(purse)
  local g = GOODS[self.row]
  if self.bought[g.id] then return false end
  if purse.count < g.price then
    self.no = 1
    Sound.play("uiMove", 0.6)
    return false
  end
  purse.count, self.bought[g.id] = purse.count - g.price, true
  Sound.play("uiPick")
  Sound.play("pearl")
  return true
end

function Stall:update(dt)
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
  self.time, self.no = self.time + dt, math.max(0, self.no - 2.5 * dt)
end

function Stall:choose(way)
  local to = math.max(1, math.min(#GOODS, self.row + way))
  if to ~= self.row then self.row = to Sound.play("uiMove") end
end

---------------------------------------------------------------- carving

-- a leaf of bark with the ways of the level on it, w by h, its corner at x0, y0
local function drawMap(px, room, x0, y0, w, h, margin)
  local gx0, gx1, gy0, gy1 = math.huge, -math.huge, math.huge, -math.huge
  local grid = {}
  for _, p in pairs(room.panes) do
    gx0, gx1, gy0, gy1 = math.min(gx0, p.gx), math.max(gx1, p.gx), math.min(gy0, p.gy), math.max(gy1, p.gy)
    grid[p.gy * 1000 + p.gx] = p
  end
  local cols, rows = (gx1 - gx0 + 1) * 30, (gy1 - gy0 + 1) * 20
  local k = math.max(cols / (w - 2 * margin), rows / (h - 2 * margin)) -- cells to a pixel
  local ox, oy = (w - cols / k) / 2, (h - rows / k) / 2
  local function way(x, y) -- mostly open
    local n, open = 0, 0
    for j = 0.17, 0.9, 0.33 do for i = 0.17, 0.9, 0.33 do
      local c, r = floor((x - ox + i) * k), floor((y - oy + j) * k)
      local p = c >= 0 and r >= 0 and c < cols and r < rows and grid[(gy0 + floor(r / 20)) * 1000 + gx0 + floor(c / 30)]
      n = n + 1
      if p and room:known(p, c % 30, r % 20) ~= "#" then open = open + 1 end
    end end
    return open * 2 > n
  end
  local is = {}
  for y = 0, h - 1 do for x = 0, w - 1 do is[y * w + x] = way(x, y) end end
  for y = 0, h - 1 do
    local a, b = floor(noise(y * 0.13, 3) * 3), w - 1 - floor(noise(y * 0.13, 9) * 3) -- torn, not cut
    for x = a, b do
      local top, foot = floor(noise(x * 0.11, 5) * 3), h - 1 - floor(noise(x * 0.11, 12) * 3)
      if y >= top and y <= foot then
        local col = BARK[math.max(1, math.min(3, 1 + floor(noise(x * 0.05, y * 0.6, 4) * 2.6)))]
        if noise(x * 0.09, y * 0.9, 17) > 0.83 then col = BARK[3] end
        if x == a or x == b or y == top or y == foot then col = EDGE
        elseif is[y * w + x] then
          local side = not (is[y * w + x - 1] and is[y * w + x + 1] and is[(y - 1) * w + x] and is[(y + 1) * w + x])
          col = side and EDGE or WAY
        end
        px(x0 + x, y0 + y, col)
        if y == foot then px(x0 + x, y0 + y + 1, SHADE, 0.5) px(x0 + x, y0 + y + 2, SHADE, 0.25) end
      end
    end
  end
end
-- the same leaf rolled up and tied with grass: what is on it is seen only once it is paid for
local GRASS = { { 0.56, 0.7, 0.35 }, { 0.39, 0.54, 0.25 }, { 0.2, 0.3, 0.15 } }
local function drawRoll(px, _, x0, y0, w, h)
  local r = floor(h * 0.19)
  local long, mid, wide = floor(w * 0.44), floor(w / 2), math.max(1, floor(r * 0.45)) -- wide: of the round end, seen from the side
  local cy = floor(h / 2)
  local function lean(x) return floor((mid - x) * 0.16 + 0.5) end -- it lies a little aslant
  local function near(q) return mid - long - floor(wide * math.sqrt(1 - (q / r) ^ 2) + 0.5) end -- the other end bulges
  for q = -r, r do
    for x = near(q), mid + long do
      local v = q / r
      local col = BARK[v < -0.35 and 1 or v < 0.25 and 2 or 3]
      if v > 0.62 then col = WAY elseif noise(x * 0.06, q * 0.9, 17) > 0.72 then col = BARK[3] end
      if math.abs(q) == r or x == near(q) or math.abs(q) < r and x < math.max(near(q - 1), near(q + 1)) then col = EDGE end
      if r > 6 and q == floor(r * 0.3 + noise(x * 0.09, 6) * 2) then col = EDGE end -- the leaf's outer rim
      px(x0 + x, y0 + cy + q + lean(x), col)
    end
  end
  for q = -r, r do for p = -wide, wide do -- the end, wound up
    local d = math.sqrt((q / r) ^ 2 + (p / wide) ^ 2)
    if d <= 1.05 then
      local ring = r > 6 and floor(d * 4.4 + math.atan2(q / r, p / wide) / (2 * math.pi) + 0.5) % 2 == 0
      px(x0 + mid + long + p, y0 + cy + q + lean(mid + long), (d > 0.86 or ring) and EDGE or BARK[2])
    end
  end end
  for x = mid - long, mid + long + floor(wide / 2) do for q = 1, floor(r * 0.35) do px(x0 + x, y0 + cy + r + q + lean(x), SHADE, 0.45 * (1 - q / (r * 0.35 + 1))) end end
  local band = math.max(1, floor(r * 0.16))
  for x = mid - band, mid + band do for q = -r - 1, r + 1 do -- the grass around it
    px(x0 + x, y0 + cy + q + lean(x), (math.abs(q) > r or x == mid + band and band > 1) and GRASS[3] or GRASS[q < 0 and 1 or 2])
  end end
  for _, d in ipairs(r > 6 and { { -1, 1.2 }, { 1, 1.5 }, { 1, 0.5 } } or {}) do -- and its loose ends
    for i = 0, floor(r * d[2]) do
      local x, y = mid + d[1] * i, cy - r + floor(i * i * 0.045 - i * 0.55) + lean(mid)
      px(x0 + x, y0 + y, GRASS[1]) px(x0 + x, y0 + y + 1, GRASS[2]) px(x0 + x, y0 + y + 2, GRASS[3])
    end
  end
end
local PICTURES = { map = { drawRoll, drawMap } } -- before it is bought, and after

-- a hollow scraped into the board
local function scrape(px, x0, y0, w, h, n)
  for y = 0, h - 1 do
    local a, b = floor(noise(y * 0.3, n) * 3), w - 1 - floor(noise(y * 0.3, n + 5) * 3)
    for x = a, b do px(x0 + x, y0 + y, (y == 0 or x == a) and Carving.WOOD[LIFE].cut or RAW[math.max(1, math.min(3, 1 + floor(noise((x + x0) * 0.07, (y + y0) * 0.55, 21) * 3.4)))]) end
  end
end

local function carve(room)
  local img, px = Carving.blank(W + 4, H + 4)
  Carving.planks(px, LIFE, W, { 34, 68, 102, 122, H }, SEED)
  for i = 1, PLACES do scrape(px, 2 + PLACE.x + (i - 1) * PLACE.step, 2 + PLACE.y, PLACE.size, PLACE.size, i * 11) end
  Carving.mark(px, LIFE, W - 24, H - 7, SEED)
  local function paint(how, w, h, margin)
    local one, dot = Carving.blank(w + 2, h + 3)
    how(dot, room, 0, 0, w, h, margin)
    return Carving.finish(one)
  end
  local large, small = {}, {}
  for i, g in ipairs(GOODS) do
    large[i], small[i] = {}, {}
    for k, how in ipairs(PICTURES[g.id]) do large[i][k], small[i][k] = paint(how, LEAF.w, LEAF.h, 8), paint(how, PLACE.size - 8, PLACE.size - 12, 2) end
  end
  return Carving.finish(img), large, small
end

---------------------------------------------------------------- drawing

-- words cut into the board, x, y in art pixels from its corner at bx, by. Every line has its own n, for the shaking hand
local function words(bx, by, text, x, y, n, color, a)
  local look, cuts = Carving.WOOD[LIFE], {}
  Carving.write(function(q, r) cuts[#cuts + 1] = { bx + q * S, by + r * S } end, text, x, y, SEED, n)
  love.graphics.setColor(look.lip[1], look.lip[2], look.lip[3], a)
  for _, c in ipairs(cuts) do love.graphics.rectangle("fill", c[1], c[2] + S, 2 * S, S) end
  love.graphics.setColor(color[1], color[2], color[3], a)
  for _, c in ipairs(cuts) do love.graphics.rectangle("fill", c[1], c[2], S, S) end
end

local function pearl(x, y, a)
  for j, row in ipairs(PEARL) do for i = 1, #row do
    local c = SHINE[row:sub(i, i)]
    if c then
      love.graphics.setColor(c[1], c[2], c[3], a)
      love.graphics.rectangle("fill", x + (i - 1) * S, y + (j - 1) * S, S, S)
    end
  end end
end

local font
function Stall:draw(room, purse, glow, VW, VH)
  if self.fade <= 0 then return end
  if self.room ~= room then self.room, self.board, self.large, self.small = room, carve(room) end
  local lg, a = love.graphics, self.fade
  local ink = Carving.WOOD[LIFE].cut
  local x, y = floor((VW - W * S) / 2), floor((VH - 34 - H * S) / 2) + floor((1 - a) * 5) * 4
  lg.setColor(0.01, 0.02, 0.03, 0.74 * a)
  lg.rectangle("fill", 0, 0, VW, VH)
  lg.setColor(0, 0, 0, 0.5 * a)
  lg.draw(self.board, x - 2 * S + 8, y - 2 * S + 12, 0, S)
  lg.setColor(0.94, 0.9, 0.84, a)
  lg.draw(self.board, x - 2 * S, y - 2 * S, 0, S)
  lg.draw(self.large[self.row][self.bought[GOODS[self.row].id] and 2 or 1], x + LEAF.x * S, y + LEAF.y * S, 0, S)
  for i, g in ipairs(GOODS) do lg.draw(self.small[i][self.bought[g.id] and 2 or 1], x + (PLACE.x + (i - 1) * PLACE.step + 4) * S, y + (PLACE.y + 6) * S, 0, S) end

  local g, right = GOODS[self.row], W - 16
  local own, poor = self.bought[g.id], purse.count < g.price
  -- what the frog has, in the corner
  local have = tostring(purse.count)
  pearl(x + (right - Carving.widthOf(have) - 11) * S, y + 12 * S, a)
  words(x, y, have, right - Carving.widthOf(have), 12, 1, ink, a)
  -- the chosen thing
  local line, n = "", 0
  for word in (g.name .. " "):gmatch("(%S+) ") do
    local longer = line == "" and word or line .. " " .. word
    if Carving.widthOf(longer) > right - TEXT then words(x, y, line, TEXT, 44 + n * 12, 3 + n, ink, a) line, n = word, n + 1 else line = longer end
  end
  words(x, y, line, TEXT, 44 + n * 12, 3 + n, ink, a)
  local py = n == 0 and 79 or 82 -- below where the planks meet
  if own then words(x, y, "it is yours", TEXT, py, 9, ink, a)
  else
    local shake = floor(math.sin(self.no * 22) * self.no * 3 + 0.5)
    pearl(x + (TEXT + shake) * S, y + py * S, a)
    words(x, y, tostring(g.price), TEXT + 11 + shake, py, 9, poor and STAIN or ink, a)
  end
  if a < 0.6 then lg.setColor(1, 1, 1) return end
  -- four corners close around it, as around a lantern on the map
  local half = PLACE.size * S / 2
  local cx, cy = x + (PLACE.x + (self.row - 1) * PLACE.step) * S + half, y + PLACE.y * S + half
  local beat = 0.5 + 0.5 * math.sin(self.time * 4)
  local r = half + 3 + floor(beat * 3 + 0.5)
  glow(cx, cy, half * 1.7, 1, 0.75, 0.3, 0.1 + 0.08 * beat)
  for _, c in ipairs({ { ink, 1 }, { { 1, 0.93, 0.7 }, 0 } }) do
    lg.setColor(c[1])
    for i = -1, 1, 2 do for j = -1, 1, 2 do
      local qx, qy, o = cx + i * r, cy + j * r, c[2]
      lg.rectangle("fill", math.min(qx, qx - i * 15) - o, qy - 1 - o, 15 + 2 * o, 3 + 2 * o)
      lg.rectangle("fill", qx - 1 - o, math.min(qy, qy - j * 15) - o, 3 + 2 * o, 15 + 2 * o)
    end end
  end
  local keys = Input.pad and "up: close" or "E: close"
  if #GOODS > 1 then keys = (Input.pad and "stick: choose" or "arrows: choose") .. "    " .. keys end
  if not own then keys = poor and "not enough pearls    " .. keys or (Input.pad and "A: buy    " or "Enter: buy    ") .. keys end
  font = font or lg.newFont(12)
  local w = font:getWidth(keys) + 12
  lg.setColor(0.05, 0.04, 0.04, 0.78)
  lg.rectangle("fill", floor((VW - w) / 2), VH - 25, w, 18)
  lg.setColor(0.98, 0.92, 0.8)
  lg.setFont(font)
  lg.print(keys, floor((VW - w) / 2) + 6, VH - 24)
  lg.setColor(1, 1, 1)
end

return Stall

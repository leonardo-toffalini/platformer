local Input = require("libs.input")
local Sound = require("libs.sound")
local Carving = require("libs.carving")
local Thorns = require("libs.thorns")

-- The map: one big board of planks with the whole level scratched into it, in the same hand as the signs
-- (libs/carving.lua). The ways through are scraped down to the bare wood, with a wandering cut around them: bluish under
-- the open sky, dark inside a trunk. Only the panes the frog has been in are there; an open way that hasn't been followed
-- yet goes on as a few dots. It carries the Writer's mark.
-- It opens around the frog, and can be dragged and zoomed with the mouse, the keys or the gamepad. Close by, every pane
-- has its name; from further off, every region (pages in the layout, page in its panes).
-- M, Tab or the gamepad's Back button opens and closes it, and the game waits meanwhile.
local Map = {}
Map.__index = Map

local COLS, ROWS = 30, 20
local VW, VH = 960, 640      -- the screen
local START, CLOSEST = 3, 6  -- zoom: screen pixels per art pixel, when it opens and at most
local NAMED = 2.8            -- from this zoom on the panes have their names, below it the regions
local HEAD, FOOT = 64, 34    -- screen pixels kept free for the board with the pane's name and for the keys
local TITLE = 2              -- screen pixels per art pixel of that board
local CELL = 2               -- art pixels per cell
local PW, PH = COLS * CELL, ROWS * CELL
local SIDE, TOP, BOTTOM = 26, 24, 26 -- bare wood around the level
local LIFE = 2               -- the kind of wood (Carving.WOOD)
local SEED = 31

local floor, noise = math.floor, love.math.noise
local RAW = { { 0.87, 0.71, 0.49 }, { 0.83, 0.66, 0.44 }, { 0.77, 0.6, 0.39 } } -- the wood scraped bare
local SKY = { { 0.62, 0.74, 0.77 }, { 0.57, 0.69, 0.73 }, { 0.52, 0.63, 0.68 } } -- and by the kind of place, if not that
local DEEP = { { 0.68, 0.53, 0.52 }, { 0.63, 0.48, 0.48 }, { 0.57, 0.43, 0.44 } }
local BARE = { canopy = SKY, trunk = DEEP, heart = DEEP }
local STAIN = { 0.72, 0.16, 0.24 }  -- the thorns, rubbed with berry
local EMPTY, WARM, SHUT = { 0.6, 0.45, 0.3 }, { 1, 0.78, 0.3 }, { 0.2, 0.13, 0.09 }

function Map.new(room)
  local self = setmetatable({ room = room, seen = {}, names = {}, time = 0, open = false, fade = 0, grid = {} }, Map)
  local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
  for _, p in pairs(room.panes) do x0, x1, y0, y1 = math.min(x0, p.gx), math.max(x1, p.gx), math.min(y0, p.gy), math.max(y1, p.gy) end
  self.gx, self.gy = x0, y0
  self.w, self.h = (x1 - x0 + 1) * PW, (y1 - y0 + 1) * PH
  for _, p in pairs(room.panes) do self.grid[(p.gy - y0) * 100 + p.gx - x0] = p end
  self.furthest = math.min(START, VW / (self.w + 2 * SIDE), (VH - HEAD - FOOT) / (self.h + TOP + BOTTOM)) -- all of it
  return self
end

function Map:visit(p)
  if not self.seen[p.id] then self.seen[p.id], self.board = true, nil end -- to be carved again
end
-- something hidden has been found: it is carved again when it is next looked at
function Map:found() self.board = nil end
function Map:reset() self.seen, self.board, self.open, self.fade = {}, nil, false, 0 end

-- pane, x, y: where the frog is; the map opens around it
function Map:toggle(pane, x, y)
  self.open = not self.open
  Sound.play(self.open and "uiOpen" or "uiClose")
  if not self.open then return end
  self.pane = pane
  self.fx = (pane.gx - self.gx) * PW + math.max(4, math.min(PW - 4, x / (32 / CELL)))
  self.fy = (pane.gy - self.gy) * PH + math.max(4, math.min(PH, y / (32 / CELL)))
  self.x, self.y, self.zoom, self.goal, self.back = self.fx, self.fy, START, START, nil
  self:hold()
end

-- keeps the view (x, y: the art pixel in its middle) on the board; a side that fits whole is centred
function Map:hold()
  local function within(v, lo, hi, half) return hi - lo <= 2 * half and (lo + hi) / 2 or math.max(lo + half, math.min(hi - half, v)) end
  local z = self.zoom
  self.x = within(self.x, -SIDE, self.w + SIDE, VW / 2 / z)
  self.y = within(self.y, -TOP - HEAD / z, self.h + BOTTOM + FOOT / z, VH / 2 / z)
end

-- moves the view by screen pixels
function Map:pan(dx, dy)
  self.x, self.y, self.back = self.x + dx / self.zoom, self.y + dy / self.zoom, nil
  self:hold()
end

-- by: how many times closer; sx, sy: the point of the screen that stays where it is
function Map:zoomBy(by, sx, sy)
  self.goal = math.max(self.furthest, math.min(CLOSEST, self.goal * by))
  self.sx, self.sy, self.back = sx or VW / 2, sy or VH / 2, nil
end

-- back to the frog, as it opened
function Map:home()
  Sound.play("mapLeaf")
  self:zoomBy(START / self.goal)
  self.back = true
end

function Map:update(dt)
  self.time = self.time + dt
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
  if not self.open then return end
  local k, old = math.min(1, 14 * dt), self.zoom
  if self.goal ~= old then
    self.zoom = math.abs(self.goal - old) < 0.005 and self.goal or old + (self.goal - old) * k
    local move = 1 / old - 1 / self.zoom
    self.x, self.y = self.x + (self.sx - VW / 2) * move, self.y + (self.sy - VH / 2) * move
  end
  if self.back then self.x, self.y = self.x + (self.fx - self.x) * k, self.y + (self.fy - self.y) * k end
  self:hold()
end

-- the layout's character under a point of the level, in art pixels, and the pane; nil where the frog hasn't been
function Map:at(x, y)
  local p = self.grid[floor(y / PH) * 100 + floor(x / PW)]
  if x < 0 or y < 0 or x >= self.w or y >= self.h or not p or not self.seen[p.id] then return nil end
  return self.room:known(p, floor(x % PW / CELL), floor(y % PH / CELL)), p
end

-- ways out of a visited pane into one the frog hasn't seen: a few dots at the middle of each opening
function Map:trails(p, ox, oy, dot)
  for _, s in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
    local n = self.room:neighbour(p, s[1], s[2])
    if n and not self.seen[n.id] then
      local first, last
      local count = s[1] ~= 0 and ROWS or COLS
      for i = 0, count do
        local open = i < count
        if open then
          local a, b
          if s[1] ~= 0 then a, b = self.room:known(p, s[1] > 0 and COLS - 1 or 0, i), self.room:known(n, s[1] > 0 and 0 or COLS - 1, i)
          else a, b = self.room:known(p, i, s[2] > 0 and ROWS - 1 or 0), self.room:known(n, i, s[2] > 0 and 0 or ROWS - 1) end
          open = a ~= "#" and b ~= "#"
        end
        if open then first, last = first or i, i
        elseif first then
          -- at the side of an opening the trail runs along its floor
          local mid = ((s[1] ~= 0 and last or (first + last) / 2) + 0.5) * CELL
          for d = 0, 3 do
            local out = 3 + d * 5
            local sway = floor(Carving.hash(mid, d) * 2)
            if s[1] ~= 0 then dot(ox + (s[1] > 0 and PW + out or -out - 1), oy + mid - 1 - sway)
            else dot(ox + mid - 1 + sway, oy + (s[2] > 0 and PH + out or -out - 1)) end
          end
          first = nil -- an opening can be split by ground: each part gets its own trail
        end
      end
    end
  end
end

-- carves everything the frog has seen; done again when there is more
function Map:carve()
  local w, h = self.w + 2 * SIDE, self.h + TOP + BOTTOM
  local img, px = Carving.blank(w + 4, h + 4)
  local ends = {}
  for y = PH, self.h - 1, PH do ends[#ends + 1] = TOP + y end -- the planks meet between the rows of panes
  ends[#ends + 1] = h
  Carving.planks(px, LIFE, w, ends, SEED)
  local X, Y = SIDE + 2, TOP + 2
  -- an unsteady claw: every outline strays a little. 1 wood, 0 open, nil not seen
  local solid = {}
  for y = 0, self.h - 1 do for x = 0, self.w - 1 do
    local ch, p = self:at(x, y)
    if ch then
      local dx, dy = floor((noise(x * 0.11, y * 0.11, 3) - 0.5) * 3.2 + 0.5), floor((noise(x * 0.09, y * 0.13, 8) - 0.5) * 3.2 + 0.5)
      ch = self:at(x + dx, y + dy) or ch
      solid[y * self.w + x] = ch == "#" and 1 or 0
    end
  end end
  local function is(x, y, v) return x >= 0 and x < self.w and solid[y * self.w + x] == v end
  local cuts = {}
  local function cut(x, y) cuts[#cuts + 1] = { X + floor(x), Y + floor(y) } end
  for y = 0, self.h - 1 do for x = 0, self.w - 1 do
    local v = solid[y * self.w + x]
    if v == 0 then
      -- scraped bare, stroke by stroke; under the open sky and towards what isn't known it thins out
      local _, p = self:at(x, y)
      local thin = 0
      if p.openTop then thin = 1 - (y % PH) / 13 end
      for _, d in ipairs({ { -1, 0, x % PW }, { 1, 0, PW - 1 - x % PW }, { 0, -1, y % PH }, { 0, 1, PH - 1 - y % PH } }) do
        if d[3] < 5 and not (d[2] < 0 and p.openTop) and not self:at(x + d[1] * 6, y + d[2] * 6) then thin = math.max(thin, 1 - d[3] / 5) end
      end
      if noise(x * 0.12, y * 0.8, 15) > thin * 0.9 then
        local l = noise(x * 0.07, y * 0.55, 21) * 3.4
        px(X + x, Y + y, (BARE[p.place] or RAW)[math.max(1, math.min(3, floor(l) + 1))])
      end
    elseif v == 1 then
      if is(x - 1, y, 0) or is(x + 1, y, 0) or is(x, y - 1, 0) or is(x, y + 1, 0) then cut(x, y) end
    end
  end end
  -- logs and thorns
  for _, p in pairs(self.grid) do
    if self.seen[p.id] then
      local ox, oy = (p.gx - self.gx) * PW, (p.gy - self.gy) * PH
      for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
        local ch, x, y = self.room:known(p, c, r), ox + c * CELL, oy + r * CELL
        if ch == "=" then
          local sag = floor(noise(x * 0.12, y, 5) * 2)
          for q = 0, CELL - 1 do cut(x + q, y + sag) end
        end
      end end
      self:trails(p, ox, oy, function(x, y) for q = 0, 1 do for k = 0, 1 do cut(x + q, y + k) end end end)
    end
  end
  Carving.carve(px, LIFE, cuts)
  for y = 0, self.h - 1, CELL do for x = 0, self.w - 1, CELL do
    if Thorns.is(self:at(x, y)) then
      for q = 0, CELL - 1 do for k = -1, CELL - 1 do if k >= 1 or (x + q) % 3 == 0 or (k == 0 and (x + q) % 3 ~= 1) then px(X + x + q, Y + y + k, STAIN) end end end
    end
  end end
  Carving.mark(px, LIFE, w - 24, h - 7, SEED)
  local board = Carving.finish(img)
  board:setFilter("linear", "nearest") -- from far off the thin cuts would drop out
  return board
end

local OPTIONAL = { rime = true, briar = true, vesper = true, molt = true, stilt = true, withy = true, snarl = true, eddy = true, dirge = true, cleave = true, fleet = true } -- bosses off the main way: marked

-- the pane's name on a small board of its own
local function nameBoard(title)
  local w, h = Carving.widthOf(title:lower()) + 18, 19
  local img, px = Carving.blank(w + 4, h + 4)
  Carving.planks(px, LIFE, w, { h }, SEED + #title)
  local cuts = {}
  Carving.write(function(x, y) cuts[#cuts + 1] = { x + 2, y + 2 } end, title, 9, 5, SEED, #title)
  Carving.carve(px, LIFE, cuts)
  return Carving.finish(img)
end

-- stands on x, y (screen pixels); s: screen pixels per art pixel
local function icon(x, y, rows, colors, s)
  x, y = floor(x - #rows[1] * s / 2), floor(y - #rows * s)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = colors[row:sub(i, i)]
      if c then
        love.graphics.setColor(c)
        love.graphics.rectangle("fill", x + (i - 1) * s, y + (j - 1) * s, s, s)
      end
    end
  end
end
local LANTERN = { ".xxxxx.", "...x...", "..xxx..", ".xooox.", ".xooox.", ".xooox.", "..xxx..", "...x..." }
local DOOR = { ".xxxx.", "xooxox", "xxooox", "xoxxox", "xoooxx", "xxoxox" }
local ARCH = { ".xxxx.", "xoooox", "xoooox", "xoooox", "xoooox", "xoooox" }
local KNOT = { "..xxxx..", ".xooxxx.", "xoxooxxx", "xxooooxx", "xxooooxx", "xxxooxox", "xxxxxoox", "xxxxxxxx" } -- a door tied shut
local FROG = { "....xxx..", "..xxgwkx.", ".xgggkkgx", "xggggggx.", "xgxgggx..", "xggxggxx.", "xxxxxxxxx" }
local GREEN = { x = { 0.07, 0.12, 0.05 }, g = { 0.45, 0.85, 0.27 }, k = { 0.8, 0.14, 0.1 }, w = { 1, 0.95, 0.85 } }

local small, large -- fonts
-- words on a dark strip, from x, y or centred on it
local function label(font, text, x, y, centred)
  local w, h = font:getWidth(text) + 8, font:getHeight() + 2
  if centred then x, y = x - w / 2, y - h / 2 end
  x, y = floor(x), floor(y)
  love.graphics.setColor(0.05, 0.04, 0.04, 0.78)
  love.graphics.rectangle("fill", x, y, w, h)
  love.graphics.setColor(0.98, 0.92, 0.8)
  love.graphics.setFont(font)
  love.graphics.print(text, x + 4, y + 1)
end

-- lit: is this shrine lit now; glow(x, y, radius, r, g, b, a) draws a light
function Map:draw(isLit, glow)
  if self.fade <= 0 then return end
  local lg, a, z = love.graphics, self.fade, self.zoom
  small, large = small or lg.newFont(12), large or lg.newFont(18)
  local ink = Carving.WOOD[LIFE].cut
  self.board = self.board or self:carve()
  local title = self.pane.title
  self.names[title] = self.names[title] or nameBoard(title)
  lg.setColor(0.01, 0.02, 0.03, 0.74 * a)
  lg.rectangle("fill", 0, 0, VW, VH)
  lg.push()
  lg.translate(0, floor((1 - a) * 5) * 4)
  -- the level's 0, 0 on the screen
  local ox, oy = floor(VW / 2 - self.x * z + 0.5), floor(VH / 2 - self.y * z + 0.5)
  lg.setColor(0.94, 0.9, 0.84, a)
  lg.draw(self.board, ox - (SIDE + 2) * z, oy - (TOP + 2) * z, 0, z)
  if a < 0.6 then lg.pop() return end
  local regions = {}
  for _, p in pairs(self.grid) do
    if self.seen[p.id] then
      local x0, y0 = ox + (p.gx - self.gx) * PW * z, oy + (p.gy - self.gy) * PH * z
      lg.setColor(ink[1], ink[2], ink[3], 0.3)
      lg.rectangle("line", floor(x0) + 0.5, floor(y0) + 0.5, PW * z, PH * z)
      if z >= NAMED then label(small, p.title, x0 + 2, y0 + PH * z - small:getHeight() - 4) end
      local r = regions[p.page] or { x = 0, y = 0, n = 0 }
      regions[p.page] = r
      r.x, r.y, r.n = r.x + x0 + PW * z / 2, r.y + y0 + PH * z / 2, r.n + 1
    end
  end
  local s = z < 1 and 1 or z < NAMED and 2 or 3
  for _, p in pairs(self.grid) do
    if self.seen[p.id] then
      local x0, y0 = ox + (p.gx - self.gx) * PW * z, oy + (p.gy - self.gy) * PH * z
      local function at(q) return x0 + q.x / (32 / CELL) * z, y0 + q.y / (32 / CELL) * z end
      local function shown(q) return q and self.room:shown(p, q.x, q.y - 1) > 0 end
      local function put(q, rows, o) local x, y = at(q) icon(x, y, rows, { x = ink, o = o }, s) end
      for _, sh in ipairs(p.shrines) do if shown(sh) then
        local x, y = at(sh)
        local lit = isLit(sh)
        if lit then glow(x, y - 4 * s, 17 * s + 3 * math.sin(self.time * 3), 1, 0.7, 0.25, 0.7) end
        put(sh, LANTERN, lit and WARM or EMPTY)
      end end
      if p.deadLantern then put(p.deadLantern, LANTERN, SHUT) end
      local fought = p.bossDoor or OPTIONAL[p.guardian] and p.boss
      if shown(fought) then put(fought, KNOT, STAIN) end
      if shown(p.wayDown) then put(p.wayDown, p.wayDown.open and ARCH or DOOR, SHUT) end
    end
  end
  if z < NAMED and self.room.pageNames then
    for page, r in pairs(regions) do label(large, self.room.pageNames[page], r.x / r.n, r.y / r.n, true) end
  end
  -- where the frog is: its pane framed, and itself in a light
  local beat = 0.5 + 0.5 * math.sin(self.time * 4)
  lg.setColor(0.6, 1, 0.3, 0.55 + 0.45 * beat)
  lg.setLineWidth(3)
  lg.rectangle("line", ox + (self.pane.gx - self.gx) * PW * z, oy + (self.pane.gy - self.gy) * PH * z, PW * z, PH * z)
  lg.setLineWidth(1)
  local fx, fy = ox + self.fx * z, oy + self.fy * z
  glow(fx, fy - 4, 44 + 12 * beat, 0.5, 1, 0.3, 0.8)
  icon(fx, fy + 2 * z - (self.time % 1.2 < 0.6 and 0 or 2), FROG, GREEN, z < 1 and 2 or 3)
  -- over the board: the name of the pane the frog is in, and the keys
  local name = self.names[title]
  local nx = floor((VW - name:getWidth() * TITLE) / 2)
  lg.setColor(0, 0, 0, 0.5)
  lg.draw(name, nx + 4, 12, 0, TITLE)
  lg.setColor(0.94, 0.9, 0.84)
  lg.draw(name, nx, 6, 0, TITLE)
  label(small, Input.pad and "stick: move    LB / RB: zoom    A: back to the frog    Back: close"
    or "drag or arrows: move    wheel or Q / E: zoom    Space: back to the frog    M: close", VW / 2, VH - 16, true)
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Map

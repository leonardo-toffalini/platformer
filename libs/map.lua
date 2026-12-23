local Sound = require("libs.sound")
local Carving = require("libs.carving")
local Thorns = require("libs.thorns")

-- The map: planks with the level scratched into them, in the same hand as the signs (libs/carving.lua). The ways
-- through are scraped down to the pale wood, with a wandering cut around them. Only the panes the frog has been in are
-- there; an open way that hasn't been followed yet goes on as a few dots. It carries the Writer's mark.
-- A big level is split over several boards: each pane says which one it is on (page in the layout), and left and right
-- leaf through those the frog has been to.
-- M, Tab or the gamepad's Back button opens and closes it, and the game waits meanwhile.
local Map = {}
Map.__index = Map

local COLS, ROWS = 30, 20
local PX = 2                 -- screen pixels per art pixel
local TITLE = 3              -- and on the little board with the pane's name
local CELL = 2               -- art pixels per cell
local PW, PH = COLS * CELL, ROWS * CELL
local SIDE, TOP, BOTTOM = 15, 16, 20 -- bare wood around the level
local LIFE = 2               -- the kind of wood (Carving.WOOD)
local SEED = 31

local floor, noise = math.floor, love.math.noise
local RAW = { { 0.87, 0.71, 0.49 }, { 0.83, 0.66, 0.44 }, { 0.77, 0.6, 0.39 } } -- the wood scraped bare
local STAIN = { 0.72, 0.16, 0.24 }  -- the thorns, rubbed with berry
local EMPTY, WARM, SHUT = { 0.6, 0.45, 0.3 }, { 1, 0.78, 0.3 }, { 0.2, 0.13, 0.09 }

function Map.new(room)
  local self = setmetatable({ room = room, seen = {}, names = {}, boards = {}, time = 0, open = false, fade = 0, pages = 1 }, Map)
  for _, p in pairs(room.panes) do self.pages = math.max(self.pages, p.page) end
  self:turnTo(1)
  return self
end

-- takes out the board of a page
function Map:turnTo(page)
  self.page = page
  local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
  self.panes = {}
  for _, p in pairs(self.room.panes) do
    if p.page == page then
      self.panes[#self.panes + 1] = p
      x0, x1, y0, y1 = math.min(x0, p.gx), math.max(x1, p.gx), math.min(y0, p.gy), math.max(y1, p.gy)
    end
  end
  self.gx, self.gy = x0, y0
  self.w, self.h = (x1 - x0 + 1) * PW, (y1 - y0 + 1) * PH
  self.x, self.y = floor((480 - self.w) / 2), floor((320 - self.h) / 2) + 8
  self.grid = {}
  for _, p in ipairs(self.panes) do self.grid[(p.gy - y0) * 100 + p.gx - x0] = p end
end

-- the next board that way with anything on it, or nil
function Map:nextPage(dir)
  for page = self.page + dir, dir > 0 and self.pages or 1, dir do
    for _, p in pairs(self.room.panes) do if p.page == page and self.seen[p.id] then return page end end
  end
end
function Map:leaf(dir)
  local page = self:nextPage(dir)
  if page then Sound.play("mapLeaf") self:turnTo(page) end
end

function Map:visit(p)
  if not self.seen[p.id] then self.seen[p.id], self.boards[p.page] = true, nil end -- to be carved again
end
-- something hidden has been found: every board is carved again when it is next looked at
function Map:found() self.boards = {} end
function Map:reset() self.seen, self.boards, self.open, self.fade = {}, {}, false, 0 end
-- pane: where the frog is; the map opens at its page
function Map:toggle(pane)
  self.open = not self.open
  Sound.play(self.open and "uiOpen" or "uiClose")
  if self.open then self:turnTo(pane.page) end
end

function Map:update(dt)
  self.time = self.time + dt
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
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
    if n and (not self.seen[n.id] or n.page ~= p.page) then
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
        px(X + x, Y + y, RAW[math.max(1, math.min(3, floor(l) + 1))])
      end
    elseif v == 1 then
      if is(x - 1, y, 0) or is(x + 1, y, 0) or is(x, y - 1, 0) or is(x, y + 1, 0) then cut(x, y) end
    end
  end end
  -- logs and thorns
  for _, p in ipairs(self.panes) do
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
  return Carving.finish(img)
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

local function icon(x, y, rows, colors)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = colors[row:sub(i, i)]
      if c then
        love.graphics.setColor(c)
        love.graphics.rectangle("fill", (floor(x) + i - 1) * PX, (floor(y) + j - 1) * PX, PX, PX)
      end
    end
  end
end
local LANTERN = { ".xxxxx.", "...x...", "..xxx..", ".xooox.", ".xooox.", ".xooox.", "..xxx..", "...x..." }
local DOOR = { ".xxxx.", "xooxox", "xxooox", "xoxxox", "xoooxx", "xxoxox" }
local ARCH = { ".xxxx.", "xoooox", "xoooox", "xoooox", "xoooox", "xoooox" }
local KNOT = { "..xxxx..", ".xooxxx.", "xoxooxxx", "xxooooxx", "xxooooxx", "xxxooxox", "xxxxxoox", "xxxxxxxx" } -- a door tied shut
local LEFT = { "....xx", "..xxox", "xxooox", "xoooox", "xxooox", "..xxox", "....xx" }
local RIGHT = { "xx....", "xoxx..", "xoooxx", "xoooox", "xoooxx", "xoxx..", "xx...." }
local NOTCH = { ".xxxx.", "xoooox", ".xxxx." }
local FROG = { "....xxx..", "..xxgwkx.", ".xgggkkgx", "xggggggx.", "xgxgggx..", "xggxggxx.", "xxxxxxxxx" }
local GREEN = { x = { 0.07, 0.12, 0.05 }, g = { 0.45, 0.85, 0.27 }, k = { 0.8, 0.14, 0.1 }, w = { 1, 0.95, 0.85 } }

-- px, py: the frog in its pane; lit: is this shrine lit now; glow(x, y, radius, r, g, b, a) draws a light
function Map:draw(pane, px, py, isLit, glow)
  if self.fade <= 0 then return end
  local lg = love.graphics
  local ink = Carving.WOOD[LIFE].cut
  local board = self.boards[self.page] or self:carve()
  self.boards[self.page] = board
  local here = pane.page == self.page
  local title = here and pane.title or self.room.pageNames[self.page]
  self.names[title] = self.names[title] or nameBoard(title)
  local a, name = self.fade, self.names[title]
  lg.setColor(0.01, 0.02, 0.03, 0.74 * a)
  lg.rectangle("fill", 0, 0, 960, 640)
  lg.push()
  lg.translate(0, floor((1 - a) * 5) * 4)
  local bx, by = (self.x - SIDE - 2) * PX, (self.y - TOP - 2) * PX
  local nx, ny = floor(480 - name:getWidth() * TITLE / 2), by - 46
  lg.setColor(0, 0, 0, 0.5 * a)
  lg.draw(board, bx + 6, by + 9, 0, PX)
  lg.setColor(0.94, 0.9, 0.84, a)
  lg.draw(board, bx, by, 0, PX)
  lg.setColor(0, 0, 0, 0.5 * a)
  lg.draw(name, nx + 5, ny + 7, 0, TITLE)
  lg.setColor(0.94, 0.9, 0.84, a)
  lg.draw(name, nx, ny, 0, TITLE)
  if a < 0.6 then lg.pop() return end
  for _, d in ipairs({ -1, 1 }) do -- there is another board this way
    if self:nextPage(d) then
      local x = d < 0 and self.x - SIDE - 14 or self.x + self.w + SIDE + 8
      icon(x + floor(math.sin(self.time * 4) * 1.5) * d, self.y + self.h / 2 - 5, d < 0 and LEFT or RIGHT, { x = RAW[1], o = ink })
    end
  end
  if self.pages > 1 then -- a notch for every board, the one shown scraped bare
    for i = 1, self.pages do
      icon(self.x + self.w / 2 - self.pages * 5 + (i - 1) * 10, self.y + self.h + 9, NOTCH, { x = ink, o = i == self.page and WARM or EMPTY })
    end
  end
  for _, p in ipairs(self.panes) do
    if self.seen[p.id] then
      local ox, oy = self.x + (p.gx - self.gx) * PW, self.y + (p.gy - self.gy) * PH
      local function at(q) return ox + q.x / (32 / CELL), oy + q.y / (32 / CELL) end
      local function shown(q) return q and self.room:shown(p, q.x, q.y - 1) > 0 end
      for _, sh in ipairs(p.shrines) do if shown(sh) then
        local x, y = at(sh)
        local lit = isLit(sh)
        if lit then glow(x * PX + 1, (y - 4) * PX, 34 + 3 * math.sin(self.time * 3), 1, 0.7, 0.25, 0.7) end
        icon(x - 3, y - 8, LANTERN, { x = ink, o = lit and WARM or EMPTY })
      end end
      if p.deadLantern then local x, y = at(p.deadLantern) icon(x - 3, y - 8, LANTERN, { x = ink, o = SHUT }) end
      local fought = p.bossDoor or OPTIONAL[p.guardian] and p.boss
      if shown(fought) then local x, y = at(fought) icon(x - 4, y - 8, KNOT, { x = ink, o = STAIN }) end
      if shown(p.wayDown) then local x, y = at(p.wayDown) icon(x - 3, y - 6, p.wayDown.open and ARCH or DOOR, { x = ink, o = SHUT }) end
    end
  end
  if not here then lg.pop() lg.setColor(1, 1, 1) return end
  local fx = self.x + (pane.gx - self.gx) * PW + math.max(4, math.min(PW - 4, px / (32 / CELL)))
  local fy = self.y + (pane.gy - self.gy) * PH + math.max(4, math.min(PH, py / (32 / CELL)))
  glow(fx * PX, (fy - 2) * PX, 26 + 4 * math.sin(self.time * 4), 0.5, 1, 0.3, 0.6)
  icon(fx - 4, fy - 5 - (self.time % 1.2 < 0.6 and 0 or 1), FROG, GREEN)
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Map

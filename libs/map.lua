-- The map: a strip of pale bark with the level scratched into it. Only the panes the frog has been in are drawn;
-- an open way that hasn't been followed yet shows as a short dotted trail. The bark carries the Writer's mark.
-- M, Tab or the gamepad's Back button opens and closes it, and the game waits meanwhile.
local Map = {}
Map.__index = Map

local COLS, ROWS = 30, 20
local PX = 2                 -- screen pixels per art pixel
local CELL = 2               -- art pixels per cell
local PW, PH = COLS * CELL, ROWS * CELL
local GAP = 3                -- art pixels between panes

local INK, FAINT, GROUND = { 0.23, 0.15, 0.1 }, { 0.23, 0.15, 0.1, 0.45 }, { 0.5, 0.37, 0.24 }
local PALE, EMBER, WARM = { 0.83, 0.75, 0.58 }, { 0.78, 0.25, 0.1 }, { 0.98, 0.72, 0.22 }

function Map.new(room)
  local self = setmetatable({ room = room, seen = {}, pictures = {}, time = 0, open = false, fade = 0 }, Map)
  local x0, x1, y0, y1 = math.huge, -math.huge, math.huge, -math.huge
  for _, p in pairs(room.panes) do
    x0, x1, y0, y1 = math.min(x0, p.gx), math.max(x1, p.gx), math.min(y0, p.gy), math.max(y1, p.gy)
  end
  self.gx, self.gy = x0, y0
  self.w, self.h = (x1 - x0 + 1) * (PW + GAP) - GAP, (y1 - y0 + 1) * (PH + GAP) - GAP
  self.x, self.y = math.floor((480 - self.w) / 2), math.floor((320 - self.h) / 2) - 4
  return self
end

function Map:visit(p) self.seen[p.id] = true end
function Map:reset() self.seen, self.open, self.fade = {}, false, 0 end

-- a pane's little picture: its ground filled in, with a dark line where ground meets air
local function picture(p)
  local img = love.image.newImageData(PW, PH)
  local function ground(x, y)
    local c, r = math.floor(x / CELL), math.floor(y / CELL)
    return p.cells[math.max(0, math.min(ROWS - 1, r))][math.max(0, math.min(COLS - 1, c))] == "#"
  end
  for y = 0, PH - 1 do for x = 0, PW - 1 do
    local ch = p.cells[math.floor(y / CELL)][math.floor(x / CELL)]
    local c
    if ch == "#" then
      local rim = not (ground(x - 1, y) and ground(x + 1, y) and ground(x, y - 1) and ground(x, y + 1))
      c = rim and INK or GROUND
    elseif ch == "=" and y % CELL == 0 then c = INK
    elseif ch == "^" and (y % CELL == 1 or x % 2 == 0) then c = EMBER end
    if c then img:setPixel(x, y, c[1], c[2], c[3], 1) end
  end end
  return love.graphics.newImage(img)
end

-- the bark itself, with ragged ends and grain
local function bark(w, h)
  local img = love.image.newImageData(w, h)
  local noise = love.math.noise
  for y = 0, h - 1 do
    local l, r = 3 + noise(y * 0.13, 1) * 9, w - 4 - noise(y * 0.13, 9) * 9
    for x = 0, w - 1 do
      local t, b = 2 + noise(x * 0.05, 4) * 4, h - 3 - noise(x * 0.05, 7) * 4
      if x > l and x < r and y > t and y < b then
        local edge = math.min(x - l, r - x, y - t, b - y)
        local v = 0.93 + (noise(x * 0.018, y * 0.5, 3) - 0.5) * 0.16 + (noise(x * 0.4, y * 0.4, 5) - 0.5) * 0.05
        if edge < 1.5 then v = v * 0.4 elseif edge < 7 then v = v * (0.7 + edge * 0.04) end
        if noise(x * 0.06, y * 0.7, 12) > 0.86 then v = v * 0.85 end -- the short dark lines of birch-like bark
        img:setPixel(x, y, PALE[1] * v, PALE[2] * v, PALE[3] * v, 1)
      end
    end
  end
  return love.graphics.newImage(img)
end

function Map:toggle() self.open = not self.open end

function Map:update(dt)
  self.time = self.time + dt
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
end

-- ways out of a visited pane into one the frog hasn't seen: a dotted trail at the middle of each opening
function Map:trails(p, ox, oy)
  local lg = love.graphics
  local sides = { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }
  for _, s in ipairs(sides) do
    local n = self.room:neighbour(p, s[1], s[2])
    if n and not self.seen[n.id] then
      local first, last
      local count = s[1] ~= 0 and ROWS or COLS
      for i = 0, count do
        local open = i < count
        if open then
          local a, b
          if s[1] ~= 0 then a, b = p.cells[i][s[1] > 0 and COLS - 1 or 0], n.cells[i][s[1] > 0 and 0 or COLS - 1]
          else a, b = p.cells[s[2] > 0 and ROWS - 1 or 0][i], n.cells[s[2] > 0 and 0 or ROWS - 1][i] end
          open = a ~= "#" and b ~= "#"
        end
        if open then first, last = first or i, i
        elseif first then
          -- at the side of an opening the trail runs along its floor
          local mid = s[1] ~= 0 and last or (first + last) / 2
          for d = 0, 2 do
            local along = (mid + 0.5) * CELL
            local x = s[1] ~= 0 and ox + (s[1] > 0 and PW + 2 + d * 4 or -3 - d * 4) or ox + along
            local y = s[1] ~= 0 and oy + along or oy + (s[2] > 0 and PH + 2 + d * 4 or -3 - d * 4)
            lg.setColor(INK[1], INK[2], INK[3], 0.8 - d * 0.22)
            lg.rectangle("fill", math.floor(x) * PX, math.floor(y) * PX, 2 * PX, 2 * PX)
          end
          first = nil -- an opening can be split by ground: each part gets its own trail
        end
      end
    end
  end
end

local function icon(x, y, rows, colors)
  for j, row in ipairs(rows) do
    for i = 1, #row do
      local c = colors[row:sub(i, i)]
      if c then
        love.graphics.setColor(c[1], c[2], c[3], c[4] or 1)
        love.graphics.rectangle("fill", (math.floor(x) + i - 1) * PX, (math.floor(y) + j - 1) * PX, PX, PX)
      end
    end
  end
end
local LANTERN = { ".xxxxx.", "...x...", "..xxx..", ".xooox.", ".xooox.", ".xooox.", "..xxx..", "...x..." }
local DOOR = { ".xxxx.", "xooxox", "xxooox", "xoxxox", "xoooxx", "xxoxox" }

-- px, py: the frog in its pane; lit: is this shrine lit now; writer(x, y) draws the mark
function Map:draw(pane, px, py, isLit, font, writer)
  if self.fade <= 0 then return end
  local lg = love.graphics
  self.sheet = self.sheet or bark(self.w + 56, self.h + 74)
  local a = self.fade
  lg.setColor(0.01, 0.02, 0.03, 0.78 * a)
  lg.rectangle("fill", 0, 0, 960, 640)
  lg.push()
  lg.translate(0, math.floor((1 - a) * 5) * 4)
  lg.setColor(1, 1, 1, a)
  lg.draw(self.sheet, (self.x - 28) * PX, (self.y - 34) * PX, 0, PX)
  if a < 0.6 then lg.pop() return end
  for _, p in pairs(self.room.panes) do
    if self.seen[p.id] then
      local ox, oy = self.x + (p.gx - self.gx) * (PW + GAP), self.y + (p.gy - self.gy) * (PH + GAP)
      self.pictures[p.id] = self.pictures[p.id] or picture(p)
      if p == pane then
        lg.setColor(1, 0.9, 0.6, 0.3 + 0.08 * math.sin(self.time * 4))
        lg.rectangle("fill", ox * PX, oy * PX, PW * PX, PH * PX)
      end
      lg.setColor(1, 1, 1)
      lg.draw(self.pictures[p.id], ox * PX, oy * PX, 0, PX)
      -- corners of the pane, like scratches
      lg.setColor(FAINT)
      for _, c in ipairs({ { 0, 0, 1, 1 }, { PW, 0, -1, 1 }, { 0, PH, 1, -1 }, { PW, PH, -1, -1 } }) do
        lg.rectangle("fill", (ox + c[1] + math.min(0, c[3] * 4)) * PX, (oy + c[2] - (c[4] < 0 and 1 or 0)) * PX, 4 * PX, PX)
        lg.rectangle("fill", (ox + c[1] - (c[3] < 0 and 1 or 0)) * PX, (oy + c[2] + math.min(0, c[4] * 4)) * PX, PX, 4 * PX)
      end
      self:trails(p, ox, oy)
      local function at(q) return ox + q.x / (32 / CELL), oy + q.y / (32 / CELL) end
      for _, sh in ipairs(p.shrines) do
        local x, y = at(sh)
        icon(x - 3, y - 9, LANTERN, { x = INK, o = isLit(sh) and WARM or { 0.6, 0.5, 0.36 } })
      end
      if p.deadLantern then local x, y = at(p.deadLantern) icon(x - 3, y - 9, LANTERN, { x = INK, o = { 0.36, 0.3, 0.26 } }) end
      if p.wayDown then local x, y = at(p.wayDown) icon(x - 3, y - 6, DOOR, { x = INK, o = { 0.12, 0.09, 0.08 } }) end
    end
  end
  -- the frog: a green dot that breathes
  local fx = self.x + (pane.gx - self.gx) * (PW + GAP) + math.max(1, math.min(PW - 2, px / (32 / CELL)))
  local fy = self.y + (pane.gy - self.gy) * (PH + GAP) + math.max(1, math.min(PH - 2, py / (32 / CELL)))
  local r = 5 + math.sin(self.time * 4) * 1.2
  lg.setColor(0.1, 0.16, 0.06) lg.circle("fill", fx * PX, fy * PX, r + 2.5)
  lg.setColor(0.42, 0.86, 0.26) lg.circle("fill", fx * PX, fy * PX, r)
  lg.setFont(font)
  lg.setColor(INK)
  lg.printf(pane.title, 0, (self.y - 26) * PX, 960, "center")
  writer((self.x + self.w - 8) * PX, (self.y + self.h + 18) * PX)
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Map

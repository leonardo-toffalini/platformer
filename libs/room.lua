-- A room made of panes (screens) on a 2D grid, built from an ASCII layout (maps/hollow, maps/intro).
-- Walking off an edge of a pane enters the neighbouring pane on that side. Edges with no neighbour are
-- invisible walls (top, left, right) or a fall (bottom).
-- The camera follows the frog across them (main.lua): the panes around its own are live too.
-- A pane with openTop has no ceiling: the frog can jump above the screen and drop back in.
-- A layout with painted = true is drawn by libs/terrain.lua, on threads while the game runs; the others use
-- the tileset.
local Platform = require("libs.platform")
local Carving = require("libs.carving")
local Terrain = require("libs.terrain")
local Thorns = require("libs.thorns")

local Room = {}
Room.__index = Room

local TS, SCALE = 16, 2        -- tile size in the tileset, and its on-screen scale
local COLS, ROWS = 30, 20      -- tiles per pane
local SKY = 4000             -- how far up the walls go above a pane with an open top
local PW, PH = COLS * TS * SCALE, ROWS * TS * SCALE
Room.paneW, Room.paneH = PW, PH

-- tile indices (gid - 1) in sprites/tiles/tileset.png, see tools/tilesetGen
local BANK, BACKDROP, LEAVES, FAR_TRUNK, MIST = 16, 32, 33, 34, 35
local TRUNK, HOLLOW, MOSSY, ROOTS = 36, 37, 38, 39
local MOSS_TOP, MOSS_MID, MOSS_CLUMP, MOSS_END = 40, 41, 42, 43
local CANOPY, CANOPY_EDGE, LANTERN, FIREFLIES = 44, 45, 46, 47
local TORCH, LOG_L, LOG_M, LOG_R, THORNS, SIGN, STAKE = 48, 56, 57, 58, 59, 61, 62
local decoTiles = { r = 49, m = 50, o = 51, f = 52, w = 53, g = 54, b = 55, k = 63 }

local function key(gx, gy) return gx .. "," .. gy end

-- deterministic noise so the same layout always looks the same
local function hash(a, b, c)
  local h = (a * 374761393 + b * 668265263 + c * 1442695041) % 2147483647
  h = (h * 1274126177 + 12345) % 2147483647
  h = (h * 1103515245 + 54321) % 2147483647
  return (h % 100000) / 100000
end

---------------------------------------------------------------- building

local PAINTERS = 4

-- queues every pane for the painter threads: nearest the start pane first, as the camera shows the panes around
-- the frog's; then as they come in the layout
function Room:startPainting()
  self.byId, self.done = {}, love.thread.newChannel()
  local jobs, list = love.thread.newChannel(), {}
  for _, p in pairs(self.panes) do list[#list + 1] = p self.byId[p.id] = p end
  for _, p in pairs(self.fills) do list[#list + 1] = p self.byId[p.id] = p end
  local s = self:startPane() or list[1]
  local function dist(p) return math.max(math.abs(p.gx - s.gx), math.abs(p.gy - s.gy)) end
  table.sort(list, function(a, b) if dist(a) ~= dist(b) then return dist(a) < dist(b) end return a.order < b.order end)
  for _, p in ipairs(list) do
    local rows, E = {}, Terrain.EDGE
    for r = -E, ROWS + E - 1 do
      local t = {}
      for c = -E, COLS + E - 1 do
        -- past the world's edge the pane's own last cell goes on, but there is no ground above the open sky
        t[#t + 1] = self:cellAt(p, c, r)
          or (p.openTop and r < 0 and ".")
          or (p.cells[math.max(0, math.min(ROWS - 1, r))][math.max(0, math.min(COLS - 1, c))] == "#" and "#" or ".")
      end
      rows[#rows + 1] = table.concat(t)
    end
    local moons = {} -- in this pane's art pixels: its own moon and its neighbours', whose glow reaches over the edge
    for dy = -1, 1 do for dx = -1, 1 do
      local q = self:neighbour(p, dx, dy)
      if q and q.moon then moons[#moons + 1] = { q.moon[1] + dx * COLS * TS, q.moon[2] + dy * ROWS * TS } end
    end end
    local around = {} -- the kinds of place around, where their panes lie in this pane's art pixels, to fade into them
    for dy = -1, 1 do for dx = -1, 1 do
      local q = self:neighbour(p, dx, dy) or self:fillAt(p, dx, dy)
      if q then around[#around + 1] = { place = q.place, x = dx * COLS * TS, y = dy * ROWS * TS } end
    end end
    jobs:push({ id = p.id, rows = rows, wx = (p.gx + 50) * COLS * TS, wy = (p.gy + 50) * ROWS * TS, place = p.place, moons = moons, around = around, tallies = p.tallies })
  end
  self.threads = {}
  for i = 1, PAINTERS do
    self.threads[i] = love.thread.newThread("libs/terrainThread.lua")
    self.threads[i]:start(jobs, self.done)
  end
end

-- waits until a pane's pictures are there (only the panes around the start are ever waited for)
function Room:ready(p)
  while self.painted and not p.frontImg do
    local got = self.done:demand(0.25)
    if got then
      local q = self.byId[got.id]
      q.backImg, q.frontImg = love.graphics.newImage(got.back), love.graphics.newImage(got.front)
    else
      for _, t in ipairs(self.threads) do if t:getError() then error(t:getError()) end end
    end
  end
end

local function newPane(def)
  local p = { id = def.id, gx = def.gx, gy = def.gy, title = def.title, openTop = def.openTop, place = def.place, abilities = def.abilities, moon = def.moon, enter = def.enter, dry = def.dry, sink = def.sink, hum = def.hum or 0, page = def.page or 1, signTexts = def.signs or {} }
  p.cells = {}
  for r = 0, ROWS - 1 do
    local row = def.rows[r + 1]
    assert(row and #row == COLS, ("pane %s: row %d must be %d characters"):format(def.id, r, COLS))
    p.cells[r] = {}
    for c = 0, COLS - 1 do p.cells[r][c] = row:sub(c + 1, c + 1) end
  end
  p.seed = def.id:byte() * 31
  return p
end

function Room.new(path)
  local self = setmetatable({}, Room)
  local layout = love.filesystem.load(path)()
  self.panes = {}
  self.painted, self.abilities, self.next = layout.painted, layout.abilities, layout.next
  self.pageNames = layout.pages -- what the pages of the map are called
  self.waterY = layout.water and layout.water * TS * SCALE + 8 -- where still water stands in the lowest panes
  self.tileset = love.graphics.newImage("sprites/tiles/tileset.png")
  self.quads = {}
  for i = 0, 63 do
    self.quads[i] = love.graphics.newQuad((i % 8) * TS, math.floor(i / 8) * TS, TS, TS, self.tileset:getDimensions())
  end
  for i, def in ipairs(layout.panes) do
    local p = newPane(def)
    p.order = i
    self.panes[key(p.gx, p.gy)] = p
  end
  for _, p in pairs(self.panes) do self:build(p) end
  -- A corner the camera can look into (both panes beside it open toward it) with no pane there is solid wood: a
  -- filler pane, painted like the rest but never entered. Not in self.panes, so to the game the world still ends there
  self.fills = {}
  local fullRow = ("#"):rep(COLS)
  for _, p in pairs(self.panes) do
    for _, d in ipairs({ { -1, -1 }, { 1, -1 }, { -1, 1 }, { 1, 1 } }) do
      local k = key(p.gx + d[1], p.gy + d[2])
      if not self.panes[k] and not self.fills[k] and self:opensTo(p, d[1], 0) and self:opensTo(p, 0, d[2]) then
        local rows = {}
        for r = 1, ROWS do rows[r] = fullRow end
        local f = newPane({ id = "~" .. k, gx = p.gx + d[1], gy = p.gy + d[2], title = "", rows = rows, dry = true,
          place = self:neighbour(p, d[1], 0).place })
        f.order, f.cradles = math.huge, {}
        self:build(f)
        self.fills[k] = f
      end
    end
  end
  if self.painted then self:startPainting() end
  return self
end

function Room:neighbour(p, dx, dy) return self.panes[key(p.gx + dx, p.gy + dy)] end

-- the solid wood filling a corner with no pane, if the camera can see it (see Room.new)
function Room:fillAt(p, dx, dy) return self.fills[key(p.gx + dx, p.gy + dy)] end

-- where the edge of p toward a side neighbour (dx or dy is 0) is open on both sides: a list of { from, to } in pixels
-- along the edge (x for the top and bottom, y for the sides)
function Room:openings(p, dx, dy)
  local k = dx .. "," .. dy
  p.openingsTo = p.openingsTo or {}
  if p.openingsTo[k] then return p.openingsTo[k] end
  local list, n, T = {}, self:neighbour(p, dx, dy), TS * SCALE
  for i = 0, n and (dx ~= 0 and ROWS or COLS) - 1 or -1 do
    local c, r = dx > 0 and COLS - 1 or 0, dy > 0 and ROWS - 1 or 0
    if dx == 0 then c = i else r = i end
    local nc, nr = dx == 0 and c or COLS - 1 - c, dy == 0 and r or ROWS - 1 - r
    if p.cells[r][c] ~= "#" and n.cells[nr][nc] ~= "#" then
      local last = list[#list]
      if last and last[2] == i * T then last[2] = (i + 1) * T else list[#list + 1] = { i * T, (i + 1) * T } end
    end
  end
  p.openingsTo[k] = list
  return list
end

-- whether the edge of p toward a side neighbour has an opening
function Room:opensTo(p, dx, dy) return #self:openings(p, dx, dy) > 0 end

-- the character at (c, r), looking into the neighbouring pane past the edges
function Room:cellAt(p, c, r)
  local dx, dy = 0, 0
  if c < 0 then dx, c = -1, c + COLS elseif c >= COLS then dx, c = 1, c - COLS end
  if r < 0 then dy, r = -1, r + ROWS elseif r >= ROWS then dy, r = 1, r - ROWS end
  if dx ~= 0 or dy ~= 0 then
    p = self:neighbour(p, dx, dy)
    if not p then return nil end -- nothing there
  end
  return p.cells[r][c]
end

-- ground continues into the neighbouring pane, and the world's outer edges count as ground
function Room:isGround(p, c, r)
  local ch = self:cellAt(p, c, r)
  return ch == nil or ch == "#"
end

local function mergeRects(cells, test, yOff, h)
  -- runs along each row, then stack identical runs from consecutive rows
  local rects, open = {}, {}
  for r = 0, ROWS - 1 do
    local runs, c = {}, 0
    while c < COLS do
      if test(cells[r][c]) then
        local c0 = c
        while c < COLS and test(cells[r][c]) do c = c + 1 end
        runs[#runs + 1] = { c0, c - 1 }
      else
        c = c + 1
      end
    end
    local nextOpen = {}
    for _, run in ipairs(runs) do
      local k = run[1] .. ":" .. run[2]
      local rect = (h == nil) and open[k]
      if rect then rect.r1 = r else rect = { c0 = run[1], c1 = run[2], r0 = r, r1 = r } rects[#rects + 1] = rect end
      nextOpen[k] = rect
    end
    open = nextOpen
  end
  local out = {}
  for _, rc in ipairs(rects) do
    out[#out + 1] = {
      x = rc.c0 * TS * SCALE, y = (rc.r0 * TS + (yOff or 0)) * SCALE,
      w = (rc.c1 - rc.c0 + 1) * TS * SCALE, h = h and h * SCALE or (rc.r1 - rc.r0 + 1) * TS * SCALE,
    }
  end
  return out
end

-- the room a boss at (c, r) fights in: its floor and side walls, the opening on the right that he shuts, and the
-- middle of the way out in the ceiling
function Room:arenaAround(p, c, r)
  local T, cells = TS * SCALE, p.cells
  local c0, c1 = c, c
  while cells[r][c0 - 1] ~= "#" do c0 = c0 - 1 end
  while cells[r][c1 + 1] ~= "#" do c1 = c1 + 1 end
  local r1 = r
  while cells[r1][c1 + 1] == "#" do r1 = r1 - 1 end
  local r0 = r1
  while cells[r0 - 1][COLS - 1] ~= "#" do r0 = r0 - 1 end
  local e0, e1
  for e = 0, COLS - 1 do if cells[0][e] ~= "#" then e0, e1 = e0 or e, e end end
  local x1 = (c1 + 1) * T
  return { x0 = c0 * T, x1 = x1, floor = (r + 1) * T, wake = x1 - 70, exit = (e0 + e1 + 1) / 2 * T,
    door = { x = x1, y = r0 * T, w = T, h = (r1 - r0 + 1) * T } }
end

function Room:build(p)
  local cells = p.cells
  local back, bank, front = {}, {}, {}
  local function set(layer, c, r, tile) layer[r * COLS + c] = tile end
  local function get(layer, c, r) return layer[r * COLS + c] end
  local function rnd(c, r, salt) return hash(c + 7, r + 11, p.seed + salt) end

  -- collision ---------------------------------------------------------------
  p.solids, p.oneways, p.hazards = {}, {}, {}
  for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "#" end)) do
    p.solids[#p.solids + 1] = Platform(rc.x, rc.y, rc.w, rc.h, { 255, 0, 0 })
  end
  for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "|" end)) do -- a curtain of threads: shut
    p.solids[#p.solids + 1] = Platform(rc.x, rc.y, rc.w, rc.h, { 255, 0, 0 })
  end
  for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "=" end, 0, 6)) do
    local s = Platform(rc.x, rc.y, rc.w, rc.h, { 0, 255, 255 })
    s.oneway = true
    p.oneways[#p.oneways + 1] = s
  end
  for _, b in ipairs(Thorns.find(function(c, r) return cells[r] and cells[r][c] end, 0, COLS - 1, 0, ROWS - 1)) do
    local x, y, w, h = Thorns.box(b)
    local hz = Platform(x * SCALE, y * SCALE, w * SCALE, h * SCALE, { 255, 120, 0 })
    hz.grows = b.ch -- which way it points: for the pogo in main.lua
    p.hazards[#p.hazards + 1] = hz
  end

  -- objects -------------------------------------------------------------------
  p.spawns, p.signs, p.shrines, p.cradleSpots, p.perches = {}, {}, {}, {}, {}
  -- the ceiling above a thing that hangs, on the screen
  local function hangsFrom(c, r)
    while r > 0 and cells[r - 1][c] ~= "#" do r = r - 1 end
    return r * TS * SCALE
  end
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      local ch = cells[r][c]
      local cx = (c + 0.5) * TS * SCALE
      if ch == "P" then p.start = { x = cx, y = (r + 1) * TS * SCALE }
      elseif ch == "B" then p.spawns[#p.spawns + 1] = { type = "beetle", x = cx, y = (r + 1) * TS * SCALE }
      elseif ch == "S" then p.shrines[#p.shrines + 1] = { x = cx, y = (r + 1) * TS * SCALE }
      elseif ch == "W" then p.spawns[#p.spawns + 1] = { type = "skater", x = cx, y = self.waterY }
      elseif ch == "A" then p.spawns[#p.spawns + 1] = { type = "bagling", x = cx, y = r * TS * SCALE + 8, top = hangsFrom(c, r) }
      elseif ch == "y" then -- where an open cradle hangs; the tied one is above it in the same column
        local up = r - 1
        while up >= 0 and cells[up][c] ~= "Y" and cells[up][c] ~= "#" do up = up - 1 end
        local tied = up >= 0 and cells[up][c] == "Y" and up
        p.cradleSpots[#p.cradleSpots + 1] = { x = cx, tied = tied and tied * TS * SCALE or nil, rest = r * TS * SCALE,
          top = hangsFrom(c, tied or r), sink = p.sink and p.sink * TS * SCALE }
      elseif ch == "F" then p.spawns[#p.spawns + 1] = { type = "fly", x = cx, y = (r + 0.5) * TS * SCALE }
      elseif ch == "i" then p.perches[#p.perches + 1] = { x = cx, y = (r + 1) * TS * SCALE - 10 } -- the top of the bough
      elseif ch == "s" then
        p.signs[#p.signs + 1] = { x = cx, y = (r + 1) * TS * SCALE, text = p.signTexts[#p.signs + 1] or "", alpha = 0 }
        local sign = p.signs[#p.signs]
        if type(sign.text) == "table" then sign.carving = Carving.new(sign.text, sign.x, sign.y) end
      end
    end
  end

  if self.painted then
    p.lightTiles, p.lights, p.cages, p.lanternSpots = {}, {}, {}, {}
    if p.place == "willows" then -- the far cradles painted behind the pane glow a little, unless something stands before them
      for _, f in ipairs(Terrain.farCradles((p.gx + 50) * COLS * TS, (p.gy + 50) * ROWS * TS)) do
        if cells[math.floor((f.y + 3) / TS)][math.floor(f.x / TS)] ~= "#" then p.lights[#p.lights + 1] = { kind = "far" .. f.n, x = f.x * SCALE, y = f.y * SCALE } end
      end
    end
    for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
      local ch, cx, y = cells[r][c], (c + 0.5) * TS * SCALE, (r + 1) * TS * SCALE
      if ch == "T" or ch == "L" or ch == "m" or ch == "c" then p.lights[#p.lights + 1] = { kind = ch, x = cx, y = y }
        if ch == "L" then -- drawn live, swinging (libs/lantern.lua): tied 4 art pixels into the ceiling above
          local top = r
          while top > 0 and cells[top - 1][c] ~= "#" do top = top - 1 end
          p.lanternSpots[#p.lanternSpots + 1] = { x = cx, y = y, top = (top * TS - 4) * SCALE, light = #p.lights }
        end
      elseif ch == "K" then p.boss = { x = cx, y = y } p.arena = self:arenaAround(p, c, r)
      elseif ch == "C" then
        local top = r
        while top > 0 and cells[top - 1][c] ~= "#" do top = top - 1 end
        p.cages[#p.cages + 1] = { x = cx, y = y, top = top * TS * SCALE }
      elseif ch == "D" then p.deadLantern = { x = cx, y = y }
      elseif ch == "Z" or ch == "X" then p.wayDown = { x = cx, y = y, open = ch == "X" }
      elseif ch == "J" then p.bossDoor = { x = cx, y = y } -- nothing behind it yet
      elseif ch == "q" then p.tallies = true end
    end end
    return
  end

  -- where the ground that reaches the bottom of the pane starts, per column (for trunks and mounds)
  local surface = {}
  for c = 0, COLS - 1 do
    local r = ROWS
    while r > 0 and cells[r - 1][c] == "#" do r = r - 1 end
    surface[c] = (r < ROWS) and r or nil
  end

  -- background ------------------------------------------------------------------
  local canopy = self:neighbour(p, 0, -1) == nil
  local top = canopy and 2 or 0
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      set(back, c, r, rnd(c, r, 1) > 0.72 and LEAVES or BACKDROP)
    end
  end
  for c = 0, COLS - 1 do set(back, c, 17, MIST) end

  -- trunks: a far one and a near one roughly every 7 columns, never through a lantern
  local hasLantern = {}
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do if cells[r][c] == "L" then hasLantern[c] = true end end end
  local trunkCol = {}
  for band = 0, 4 do
    local c = band * 7 + math.floor(rnd(band, 0, 2) * 5)
    if c < COLS and not hasLantern[c] then
      trunkCol[c] = true
      local bottom = (surface[c] or ROWS) - 1
      for r = top, bottom do
        local t = TRUNK
        local v = rnd(c, r, 3)
        if v > 0.93 then t = HOLLOW elseif v > 0.85 then t = MOSSY end
        set(back, c, r, t)
      end
      if surface[c] then set(back, c, bottom, ROOTS) end
    end
    local f = band * 7 + 3 + math.floor(rnd(band, 1, 4) * 3)
    if f < COLS and not trunkCol[f] and not hasLantern[f] then
      trunkCol[f] = true
      for r = 0, ROWS - 1 do set(back, f, r, FAR_TRUNK) end
    end
  end

  if canopy then
    for c = 0, COLS - 1 do
      set(back, c, 0, CANOPY)
      set(back, c, 1, (trunkCol[c] or rnd(c, 1, 5) > 0.8) and CANOPY or CANOPY_EDGE)
    end
    -- hanging moss under the leaves
    for c = 1, COLS - 2 do
      if not trunkCol[c] and not hasLantern[c] and rnd(c, 2, 6) > 0.8 then
        local len = 2 + math.floor(rnd(c, 3, 7) * 4)
        set(back, c, 2, MOSS_TOP)
        for r = 3, 1 + len do set(back, c, r, rnd(c, r, 8) > 0.5 and MOSS_CLUMP or MOSS_MID) end
        set(back, c, 2 + len, MOSS_END)
      end
    end
  end

  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      if cells[r][c] == "L" then set(back, c, r, LANTERN) end
    end
  end
  -- a couple of firefly swarms on open backdrop
  for i = 1, 2 do
    local c, r = math.floor(rnd(i, 9, 9) * COLS), 3 + math.floor(rnd(i, 10, 10) * 12)
    local t = get(back, c, r)
    if (t == BACKDROP or t == LEAVES) and cells[r][c] == "." then set(back, c, r, FIREFLIES) end
  end

  -- overgrown mounds behind the ground that reaches the bottom
  local isBank = {}
  local function bankAt(c, r)
    if c < 0 or c >= COLS or r < 0 or r >= ROWS then return true end
    return isBank[r * COLS + c] or cells[r][c] == "#"
  end
  for c = 0, COLS - 1 do
    if surface[c] then
      local h = math.floor((math.sin(c * 0.55 + p.seed) * 0.5 + 0.5) * 3.2 + rnd(c, 0, 11) * 0.8)
      for r = math.max(surface[c] - h, top), surface[c] - 1 do isBank[r * COLS + c] = true end
    end
  end
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      if isBank[r * COLS + c] then
        local m = (bankAt(c, r - 1) and 1 or 0) + (bankAt(c + 1, r) and 2 or 0)
          + (bankAt(c, r + 1) and 4 or 0) + (bankAt(c - 1, r) and 8 or 0)
        set(bank, c, r, BANK + m)
      end
    end
  end

  -- foreground ------------------------------------------------------------------
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      local ch = cells[r][c]
      if ch == "#" then
        local m = (self:isGround(p, c, r - 1) and 1 or 0) + (self:isGround(p, c + 1, r) and 2 or 0)
          + (self:isGround(p, c, r + 1) and 4 or 0) + (self:isGround(p, c - 1, r) and 8 or 0)
        set(front, c, r, m)
      elseif ch == "=" then
        local l, rr = cells[r][c - 1] == "=", cells[r][c + 1] == "="
        set(front, c, r, (l and rr) and LOG_M or (rr and LOG_L) or (l and LOG_R) or LOG_M)
      elseif Thorns.is(ch) then set(front, c, r, THORNS)
      elseif ch == "s" then set(front, c, r, SIGN)
      elseif ch == "T" then
        -- a torch on a stake: the flame sits a tile higher
        set(front, c, r, STAKE)
        if r > 0 and cells[r - 1][c] == "." then set(front, c, r - 1, TORCH) else set(front, c, r, TORCH) end
      elseif decoTiles[ch] then set(front, c, r, decoTiles[ch])
      end
    end
  end
  -- scatter a little greenery on open ground tops
  local scatter = { 54, 52, 49, 54, 63 }
  for r = 1, ROWS - 1 do
    for c = 0, COLS - 1 do
      if cells[r][c] == "#" and cells[r - 1][c] == "." and get(front, c, r - 1) == nil and rnd(c, r, 12) > 0.84 then
        set(front, c, r - 1, scatter[1 + math.floor(rnd(c, r, 13) * #scatter)])
      end
    end
  end

  -- sprite batches, and the lights that come from tiles
  p.lightTiles = {}
  local function batch(layer)
    local b = love.graphics.newSpriteBatch(self.tileset, COLS * ROWS)
    for i, tile in pairs(layer) do
      local c, r = i % COLS, math.floor(i / COLS)
      b:add(self.quads[tile], c * TS, r * TS)
      p.lightTiles[#p.lightTiles + 1] = { tile = tile, x = c * TS * SCALE, y = r * TS * SCALE }
    end
    return b
  end
  p.backBatch = batch(back)
  p.bankBatch = batch(bank)
  p.frontBatch = batch(front)
end

-- Invisible walls on the sides of a pane that have no neighbour; where there is one, its own ground decides.
-- The bottom stays open (falling off the world is handled by the game). Walls are flagged .edge.
function Room:edgeWalls(p)
  local walls, T = {}, TS * SCALE
  local function wall(x, y, w, h, slick)
    local s = Platform(x, y, w, h, { 255, 0, 0 })
    s.edge, s.slick = true, slick
    walls[#walls + 1] = s
  end
  -- walls above the screen can't be clung to (slick), or the frog could climb out of sight forever
  local h = p.openTop and SKY or 100
  local up = self:neighbour(p, 0, -1)
  for _, side in ipairs({ { -1, -100 }, { 1, PW } }) do
    local n = self:neighbour(p, side[1], 0)
    if not n then wall(side[2], 0, 100, PH) end
    -- past the top corners, so nothing slips around them, except between two open tops
    if not up and not (n and p.openTop and n.openTop) then wall(side[2], -h, 100, h, p.openTop) end
  end
  if not up then
    if not p.openTop then wall(0, -100, PW, 100)
    else -- an open top: walls only over the ground columns
      local c = 0
      while c < COLS do
        if p.cells[0][c] == "#" then
          local c0 = c
          while c < COLS and p.cells[0][c] == "#" do c = c + 1 end
          wall(c0 * T, -SKY, (c - c0) * T, SKY, true)
        else
          c = c + 1
        end
      end
    end
  end
  return walls
end

-- every rectangle the frog collides with in a pane (one-way logs included, flagged .oneway)
function Room:collisionFor(p)
  local all = {}
  for _, s in ipairs(p.solids) do all[#all + 1] = s end
  for _, s in ipairs(self:edgeWalls(p)) do all[#all + 1] = s end
  for _, s in ipairs(p.oneways) do all[#all + 1] = s end
  return all
end

function Room:startPane()
  for _, p in pairs(self.panes) do if p.start then return p end end
end

-- the pane matching a name: its id ("C") or a word of its title ("chimney"), case ignored
function Room:findPane(name)
  name = name:lower()
  for _, p in pairs(self.panes) do if p.id:lower() == name then return p end end
  for _, p in pairs(self.panes) do
    for word in p.title:lower():gmatch("%a+") do
      if word ~= "the" and word:sub(1, #name) == name then return p end
    end
  end
end

-- where to put the frog when starting in a pane directly (for development): the P marker, or else
-- the leftmost spot with ground or a log underfoot and two free cells above it
function Room:spawnIn(p)
  if p.start then return p.start end
  if p.enter then return { x = (p.enter[1] + 0.5) * TS * SCALE, y = (p.enter[2] + 1) * TS * SCALE } end
  local free = function(ch) return ch ~= "#" and not Thorns.is(ch) and ch ~= "=" end
  for c = 0, COLS - 1 do
    for r = 1, ROWS - 2 do
      local under = p.cells[r + 1][c]
      if free(p.cells[r][c]) and free(p.cells[r - 1][c]) and (under == "#" or under == "=") then
        return { x = (c + 0.5) * TS * SCALE, y = (r + 1) * TS * SCALE }
      end
    end
  end
end

function Room:drawBack(p)
  if self.painted then love.graphics.draw(p.backImg, 0, 0, 0, SCALE) return end
  love.graphics.draw(p.backBatch, 0, 0, 0, SCALE)
  love.graphics.draw(p.bankBatch, 0, 0, 0, SCALE)
end

function Room:drawFront(p)
  if self.painted then love.graphics.draw(p.frontImg, 0, 0, 0, SCALE) return end
  love.graphics.draw(p.frontBatch, 0, 0, 0, SCALE)
end

return Room

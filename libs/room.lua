-- A room made of panes (screens) on a 2D grid, built from an ASCII layout (maps/hollow, maps/intro).
-- Walking off an edge of a pane enters the neighbouring pane on that side. Edges with no neighbour are
-- invisible walls (top, left, right) or a fall (bottom).
-- The camera follows the frog across them (main.lua): the panes around its own are live too.
-- A pane with openTop has no ceiling: the frog can jump above the screen and drop back in.
-- libs/terrain.lua paints the wood and the distance, on threads while the game runs; libs/decor.lua puts the plants and
-- things on it.
local Platform = require("libs.platform")
local Carving = require("libs.carving")
local Looks = require("libs.looks")
local Terrain = require("libs.terrain")
local BigTree = require("libs.bigtree")
local Thread = require("libs.thread")
local Thorns = require("libs.thorns")
local Blade = require("libs.blade")
local Decor = require("libs.decor")
local Obstacle = require("libs.obstacle")

local Room = {}
Room.__index = Room

local TS, SCALE = 16, 2        -- a cell in art pixels, and their on-screen scale
local COLS, ROWS = 30, 20      -- tiles per pane
local SKY = 4000             -- how far up the walls go above a pane with an open top
local PW, PH = COLS * TS * SCALE, ROWS * TS * SCALE
Room.paneW, Room.paneH = PW, PH

-- the mobs by their letter: each is the name of its file in libs. Those that stand on the ground, and those in the air
local STANDS = { B = "beetle", Q = "bombardier", G = "cricket", R = "shrew", ["%"] = "newt", ["~"] = "leech", ["&"] = "snake" }
local FLIES = { F = "fly", U = "horsefly", ["*"] = "mayfly" }

local function key(gx, gy) return gx .. "," .. gy end

---------------------------------------------------------------- building

local PAINTERS = 4

-- queues every pane for the painter threads: nearest s, the pane the frog starts in, first, as the camera shows the
-- panes around the frog's; then as they come in the layout
function Room:startPainting(s)
  self.byId, self.done = {}, love.thread.newChannel()
  local jobs, list = love.thread.newChannel(), {}
  for _, p in pairs(self.panes) do list[#list + 1] = p self.byId[p.id] = p end
  for _, p in pairs(self.fills) do list[#list + 1] = p self.byId[p.id] = p end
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
      if q then around[#around + 1] = { place = q.look, open = q.place == "canopy", x = dx * COLS * TS, y = dy * ROWS * TS } end
    end end
    -- where the open top goes on above and below, in the columns of panes from the left to the right of this one
    local above, below = {}, {}
    for dx = -1, 1 do
      local own = self:neighbour(p, dx, 0) and dx or 0 -- past the world's edge it goes on like this column
      local function open(dy) local q = self:neighbour(p, own, dy) return q ~= nil and q.place == "canopy" end
      above[dx + 2], below[dx + 2] = open(-1), open(1)
    end
    jobs:push({ above = above, below = below, id = p.id, rows = rows, wx = (p.gx + 50) * COLS * TS, wy = (p.gy + 50) * ROWS * TS, place = p.look, moons = moons, tree = self.tree, woods = self.woods, treeless = self.treeless, around = around, tallies = p.tallies })
  end
  self.threads = {}
  for i = 1, PAINTERS do
    self.threads[i] = love.thread.newThread("libs/terrainThread.lua")
    self.threads[i]:start(jobs, self.done)
  end
end

-- waits until a pane's pictures are there (only the panes around the start are ever waited for)
function Room:ready(p)
  while not p.frontImg do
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
  local p = { id = def.id, glass = def.glass, gx = def.gx, gy = def.gy, title = def.title, openTop = def.openTop, place = def.place, look = def.look, abilities = def.abilities, moon = def.moon, enter = def.enter, dry = def.dry, sink = def.sink, wind = def.wind, hum = def.hum or 0, page = def.page or 1, spikes = def.spikes, fight = def.fight, mouths = def.mouths, guardian = def.boss or "tock", signTexts = def.signs or {} }
  p.cells, p.raw = {}, {} -- raw: as in the layout
  for r = 0, ROWS - 1 do
    local row = def.rows[r + 1]
    assert(row and #row == COLS, ("pane %s: row %d must be %d characters"):format(def.id, r, COLS))
    p.cells[r], p.raw[r] = {}, {}
    for c = 0, COLS - 1 do
      local ch = row:sub(c + 1, c + 1)
      p.raw[r][c] = ch
      p.cells[r][c] = ch == "7" and "#" or ch -- a false wall is wood to everything but the frog
    end
  end
  return p
end

function Room.new(path)
  local self = setmetatable({}, Room)
  local layout = love.filesystem.load(path)()
  self.panes = {}
  for _, def in ipairs(layout.panes) do def.look = Looks.of(layout, def) end
  self.abilities, self.next = layout.abilities, layout.next
  self.knots = layout.knots or 0 -- how many knots (6) have to be open before the held doors (5) are
  self.pageNames = layout.pages -- what the pages of the map are called
  self.treeless = layout.treeless -- the open air has no trees near or overhead
  self.woods = layout.willows -- { from, to }: the rows of panes its willows are painted over, if not the Cradlewood's three
  self.tree = layout.tree and { limbs = BigTree.grow(layout), boughs = layout.tree.boughs, from = layout.tree.from, to = layout.tree.to } -- only to look at
  self.silk, self.buds = layout.silk, layout.buds -- its curtains (|) are silk, and tear; or buds, and open for a light
  self.waterY = layout.water and layout.water * TS * SCALE + 8 -- where still water stands in the lowest panes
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
          place = self:neighbour(p, d[1], 0).place, look = self:neighbour(p, d[1], 0).look })
        f.order, f.cradles = math.huge, {}
        self:build(f)
        self.fills[k] = f
      end
    end
  end
  self.golden = {}
  for i, def in ipairs(layout.threads or {}) do
    self.golden[i] = Thread.new(def, function(x, y) -- the wood it is tied up to
      x, y = math.floor(x), math.floor(y)
      local p = self.panes[key(math.floor(x / COLS), math.floor(y / ROWS))]
      for r = 1, 9 do if p and self:cellAt(p, x % COLS, y % ROWS - r) == "#" then return y - r + 1 end end
    end)
  end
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
    if p.raw[r][c] ~= "#" and n.raw[nr][nc] ~= "#" then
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

-- the room a boss at (c, r) fights in: its floor and side walls, the opening that it shuts, and the middle of the way
-- out in the ceiling. The opening is on the right above a ledge, on the left level with the floor, or in the ceiling. top: the ceiling over the boss
function Room:arenaAround(p, c, r)
  local T, cells = TS * SCALE, p.cells
  local f = p.fight
  if f then -- the layout says it
    local function box(d) return d and { x = d[1] * T, y = d[2] * T, w = d[3] * T, h = d[4] * T } end
    local coils = {} -- what of the boss can be stood on
    for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "+" end)) do coils[#coils + 1] = { x = rc.x, y = rc.y, w = rc.w } end
    return { x0 = f[1] * T, x1 = f[2] * T, top = f[3] * T, floor = f[4] * T, door = box(f.door), other = box(f.other), pool = f.pool and { f.pool[1] * T, f.pool[2] * T }, water = self.waterY, coils = coils }
  end
  if cells[r][0] ~= "#" then
    local r0, c0, c1 = r, 0, c
    while cells[r0 - 1][0] ~= "#" do r0 = r0 - 1 end
    while cells[r0 - 1][c0] == "#" do c0 = c0 + 1 end
    while cells[r][c1] ~= "#" do c1 = c1 + 1 end
    local top = r
    while top > 0 and cells[top - 1][c] ~= "#" do top = top - 1 end
    return { x0 = c0 * T, x1 = c1 * T, floor = (r + 1) * T, top = top * T, wake = c0 * T + 110,
      door = { x = (c0 - 1) * T, y = r0 * T, w = T, h = (r - r0 + 1) * T } }
  end
  local c0, c1 = c, c
  while cells[r][c0 - 1] ~= "#" do c0 = c0 - 1 end
  while cells[r][c1 + 1] ~= "#" do c1 = c1 + 1 end
  local top = r
  while top > 0 and cells[top - 1][c] ~= "#" do top = top - 1 end
  top = top * T
  local onRight = false
  for q = 0, r do onRight = onRight or cells[q][COLS - 1] ~= "#" end
  if not onRight then -- a shaft: the only way is up
    local e0, e1
    for e = 0, COLS - 1 do if cells[0][e] ~= "#" then e0, e1 = e0 or e, e end end
    return { x0 = c0 * T, x1 = (c1 + 1) * T, floor = (r + 1) * T, top = top, door = { x = e0 * T, y = 0, w = (e1 - e0 + 1) * T, h = T } }
  end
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
  -- collision ---------------------------------------------------------------
  p.solids, p.oneways, p.hazards = {}, {}, {}
  for _, rc in ipairs(mergeRects(p.raw, function(ch) return ch == "#" end)) do
    p.solids[#p.solids + 1] = Platform(rc.x, rc.y, rc.w, rc.h, { 255, 0, 0 })
  end
  for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "|" end)) do -- a curtain of threads: shut
    local s = Platform(rc.x, rc.y, rc.w, rc.h, { 255, 0, 0 })
    s.silk, s.bud = self.silk, self.buds -- the dash tears it (main.lua), or a light opens it (libs/spit.lua)
    p.solids[#p.solids + 1] = s
  end
  if p.glass then -- water that holds the frog, from ground to ground
    local r, c = math.floor(self.waterY / (TS * SCALE)), 0
    while c < COLS do
      local c0 = c
      while c < COLS and cells[r][c] ~= "#" do c = c + 1 end
      if c > c0 then p.solids[#p.solids + 1] = Platform(c0 * TS * SCALE, self.waterY, (c - c0) * TS * SCALE, TS * SCALE, { 120, 200, 255 }) end
      c = c + 1
    end
  end
  p.doors = mergeRects(cells, function(ch) return ch == "5" end) -- held shut by the knots: solid until those are open (main.lua)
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

  local obstacles = Obstacle.find(cells, Looks[p.look], self.waterY, self.tree and p.place == "canopy" and p.gx * COLS >= self.tree.from and p.gx * COLS < self.tree.to, self.treeless and p.place == "canopy")
  p.obstacles, p.moverSpots = obstacles.still, obstacles.moving
  for _, o in ipairs(p.obstacles) do p.solids[#p.solids + 1] = Platform(o.x, o.y, o.w, o.h, { 255, 0, 0 }) end

  p.bladeSpots = Blade.find(cells, Looks[p.look], self.waterY)

  -- objects -------------------------------------------------------------------
  p.spawns, p.signs, p.shrines, p.cradleSpots, p.perches, p.knotSpots = {}, {}, {}, {}, {}, {}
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
      elseif STANDS[ch] then p.spawns[#p.spawns + 1] = { type = STANDS[ch], x = cx, y = (r + 1) * TS * SCALE }
      elseif FLIES[ch] then p.spawns[#p.spawns + 1] = { type = FLIES[ch], x = cx, y = (r + 0.5) * TS * SCALE }
      elseif ch == "S" then p.shrines[#p.shrines + 1] = { x = cx, y = (r + 1) * TS * SCALE }
      elseif ch == "W" then p.spawns[#p.spawns + 1] = { type = "skater", x = cx, y = self.waterY }
      elseif ch == "@" then -- a ring of them
        local n = require("libs.whirligig").COUNT
        for i = 1, n do p.spawns[#p.spawns + 1] = { type = "whirligig", x = cx, y = self.waterY, top = (i - 1) / n } end
      elseif ch == "A" then p.spawns[#p.spawns + 1] = { type = "bagling", x = cx, y = r * TS * SCALE + 8, top = hangsFrom(c, r) }
      elseif ch == "y" then -- where an open cradle hangs; the tied one is above it in the same column
        local up = r - 1
        while up >= 0 and cells[up][c] ~= "Y" and cells[up][c] ~= "#" do up = up - 1 end
        local tied = up >= 0 and cells[up][c] == "Y" and up
        p.cradleSpots[#p.cradleSpots + 1] = { x = cx, tied = tied and tied * TS * SCALE or nil, rest = r * TS * SCALE,
          top = hangsFrom(c, tied or r), sink = p.sink and p.sink * TS * SCALE }
      elseif ch == "6" then p.knotSpots[#p.knotSpots + 1] = { x = cx, y = (r + 1) * TS * SCALE, top = hangsFrom(c, r) }
      elseif ch == "i" then p.perches[#p.perches + 1] = { x = cx, y = (r + 1) * TS * SCALE - 10 } -- the top of the bough
      elseif ch == "s" then
        p.signs[#p.signs + 1] = { x = cx, y = (r + 1) * TS * SCALE, text = p.signTexts[#p.signs + 1] or "", alpha = 0 }
        local sign = p.signs[#p.signs]
        if type(sign.text) == "table" then sign.carving = Carving.new(sign.text, sign.x, sign.y) end
      end
    end
  end

  p.lights, p.cages, p.lanternSpots = {}, {}, {}
  if p.place == "willows" and not self.woods then -- the far cradles painted behind the pane glow a little, unless something stands before them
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
  p.decor = Decor.place(p, function(c, r) return self:cellAt(p, c, r) end)
  for _, m in ipairs(p.mouths or {}) do table.insert(p.decor.under, 1, { mouth = m }) end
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
  for _, s in ipairs(p.solids) do if not s.torn then all[#all + 1] = s end end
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

function Room:drawBack(p) love.graphics.draw(p.backImg, 0, 0, 0, SCALE) end
function Room:drawFront(p) love.graphics.draw(p.frontImg, 0, 0, 0, SCALE) end

return Room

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
local Root = require("libs.root")
local Thorns = require("libs.thorns")
local Blade = require("libs.blade")
local Decor = require("libs.decor")
local Toy = require("libs.toy")
local Windfall = require("libs.windfall")
local Shop = require("libs.shop")
local Obstacle = require("libs.obstacle")
local Nudge = require("libs.nudge")
local Pearls = require("libs.pearls")
local Scenery = require("libs.scenery")

local Room = {}
Room.__index = Room

local TS, SCALE = 16, 2        -- a cell in art pixels, and their on-screen scale
local COLS, ROWS = 30, 20      -- tiles per pane
local SKY = 4000             -- how far up the walls go above a pane with an open top
local PW, PH = COLS * TS * SCALE, ROWS * TS * SCALE
local FADE = 0.4               -- seconds until the cover over a hidden place is gone
Room.paneW, Room.paneH = PW, PH

-- the mobs by their letter: each is the name of its file in libs. Those that stand on the ground, and those in the air
local STANDS = { B = "beetle", z = "caterpillar", Q = "bombardier", G = "cricket", R = "shrew", ["%"] = "newt", ["~"] = "leech", ["&"] = "snake" }
local FLIES = { F = "fly", U = "horsefly", ["*"] = "mayfly", ["/"] = "nuthatch" }

local function key(gx, gy) return gx .. "," .. gy end

---------------------------------------------------------------- building

local PAINTERS = 4 -- more are no faster: they get in each other's way

-- queues every pane for the painter threads: nearest s, the pane the frog starts in, first, as the camera shows the
-- panes around the frog's; then as they come in the layout
function Room:startPainting(s)
  self.byId, self.batches, self.jobs = {}, {}, {}
  local list = {}
  for _, p in pairs(self.panes) do list[#list + 1] = p self.byId[p.id] = p end
  for _, p in pairs(self.fills) do list[#list + 1] = p self.byId[p.id] = p end
  local function dist(p)
    local dx, dy = p.gx - s.gx, p.gy - s.gy
    local d = math.max(math.abs(dx), math.abs(dy))
    if d == 1 and not ((dx == 0 or self:opensTo(s, dx, 0)) and (dy == 0 or self:opensTo(s, 0, dy))) then return 1.5 end -- out of sight
    return d
  end
  table.sort(list, function(a, b) if dist(a) ~= dist(b) then return dist(a) < dist(b) end return a.order < b.order end)
  self:paint(list)
end

-- hands panes to painter threads of their own. A pane that is handed over again before it is done takes only the last pictures.
-- changed: only those that would look different from the last time
function Room:paint(list, changed)
  if self.sketch then return end
  local jobs, batch = love.thread.newChannel(), { done = love.thread.newChannel(), left = 0, shut = {}, of = {} }
  for _, p in ipairs(list) do
    local rows, covered, areas, E = {}, {}, {}, Terrain.EDGE -- covered: the same with what is hidden still wood
    local number = {} -- the areas counted anew in each pane: their ids are not the same every time the game starts
    p.shut = {}
    for r = -E, ROWS + E - 1 do
      local t, u = {}, {}
      for c = -E, COLS + E - 1 do
        -- past the world's edge the pane's own last cell goes on, but there is no ground above the open sky
        local ch = self:cellAt(p, c, r)
          or (p.openTop and r < 0 and ".")
          or (p.cells[math.max(0, math.min(ROWS - 1, r))][math.max(0, math.min(COLS - 1, c))] == "#" and "#" or ".")
        local a = self:areaAt(p, c, r)
        t[#t + 1], u[#u + 1] = a and "." or ch, a and "#" or ch
        if a and not number[a] then p.shut[#p.shut + 1] = a number[a] = #p.shut end
        if a then areas[#areas + 1] = { c + E, r + E, number[a] } end
      end
      rows[#rows + 1], covered[#covered + 1] = table.concat(t), table.concat(u)
    end
    local moons = {} -- in this pane's art pixels: its own moon and its neighbours', whose glow reaches over the edge
    for dy = -1, 1 do for dx = -1, 1 do
      local q = self:neighbour(p, dx, dy)
      if q and q.moon then moons[#moons + 1] = { q.moon[1] + dx * COLS * TS, q.moon[2] + dy * ROWS * TS, dx * COLS * TS, dy * ROWS * TS } end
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
    local job = { file = ("scenery/%s/%d,%d"):format(self.name, p.gx, p.gy), above = above, below = below, id = p.id, rows = rows, covered = areas[1] and covered, areas = areas, wx = (p.gx + 50) * COLS * TS, wy = (p.gy + 50) * ROWS * TS, place = p.look, moons = moons, tree = self.tree, woods = self.woods, treeless = self.treeless, around = around, tallies = p.tallies }
    if not changed or not self.jobs[p.id] or Scenery.key(job) ~= Scenery.key(self.jobs[p.id]) then
      jobs:push(job)
      self.jobs[p.id], p.batch, batch.shut[p.id], batch.of[p.id], batch.left = job, batch, p.shut, p.def.rows, batch.left + 1
    elseif not (p.batch and p.batch.of[p.id]) then p.painted = p.def.rows -- it looks the same with these
    else p.batch.of[p.id] = p.def.rows end
  end
  if batch.left == 0 then return end
  batch.threads = {}
  for i = 1, math.min(PAINTERS, batch.left) do
    batch.threads[i] = love.thread.newThread("libs/terrainThread.lua")
    batch.threads[i]:start(jobs, batch.done)
  end
  self.batches[#self.batches + 1] = batch
end

function Room:take(got, batch)
  batch.left = batch.left - 1
  local q = self.byId[got.id]
  if q.batch ~= batch then return end
  q.painted, batch.of[got.id] = batch.of[got.id], nil -- painted: the rows it shows
  q.depths, q.frontImg, q.covers = {}, love.graphics.newImage(got.front), {}
  for n, data in pairs(got.depths) do q.depths[n] = data and love.graphics.newImage(data) end
  for id, data in pairs(got.covers) do q.covers[batch.shut[got.id][id]] = love.graphics.newImage(data) end
end
-- takes in one painted pane a frame, so that they never come all at once
function Room:receive()
  for i, batch in ipairs(self.batches) do
    local got = batch.done:pop()
    if got then
      self:take(got, batch)
      if batch.left == 0 then table.remove(self.batches, i) end
      return
    end
  end
end
-- waits until a pane's pictures are there (only the panes around the start are ever waited for)
function Room:ready(p)
  while not p.frontImg do
    local batch = p.batch
    local got = batch.done:demand(0.25)
    if got then self:take(got, batch)
    else
      for _, t in ipairs(batch.threads) do if t:getError() then error(t:getError()) end end
    end
  end
end

local function newPane(def)
  local p = { id = def.id, glass = def.glass, gx = def.gx, gy = def.gy, title = def.title, openTop = def.openTop, place = def.place, look = def.look, abilities = def.abilities, moon = def.moon, enter = def.enter, dry = def.dry, sink = def.sink, wind = def.wind, hum = def.hum or 0, page = def.page or 1, spikes = def.spikes, steady = def.steady, fight = def.fight, mouths = def.mouths, guardian = def.boss or "tock", tally = def.tally, reward = def.reward, signTexts = def.signs or {} }
  p.def, p.nudges = def, Nudge.read(def.nudges)
  p.shutFrom, p.spill = def.shutFrom, def.spill
  p.cells, p.raw = {}, {} -- raw: as in the layout
  for r = 0, ROWS - 1 do
    local row = def.rows[r + 1]
    assert(row and #row == COLS, ("pane %s: row %d must be %d characters"):format(def.id, r, COLS))
    p.cells[r], p.raw[r] = {}, {}
    for c = 0, COLS - 1 do
      local ch = row:sub(c + 1, c + 1)
      p.raw[r][c] = ch
      p.cells[r][c] = (ch == "7" or ch == "_") and "#" or ch -- a false wall is wood to everything but the frog, and so is a pool
    end
  end
  return p
end

-- edited: the layout as it was changed in the editor (libs/editor.lua), instead of the one in the file
function Room.new(path, edited)
  local self = setmetatable({}, Room)
  local layout = edited or love.filesystem.load(path)()
  self.layout, self.sketch = layout, layout.sketch -- plain shapes: nothing of it is painted (libs/sketch.lua)
  self.name = path:match("([^/]+)/[^/]*$")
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
  self:findAreas()
  self.golden = {}
  for i, def in ipairs(layout.threads or {}) do
    self.golden[i] = Thread.new(def, function(x, y) -- the wood it is tied up to
      x, y = math.floor(x), math.floor(y)
      local p = self.panes[key(math.floor(x / COLS), math.floor(y / ROWS))]
      for r = 1, 9 do if p and self:cellAt(p, x % COLS, y % ROWS - r) == "#" then return y - r + 1 end end
    end)
  end
  self.roots = {} -- what holds the door instead, where the layout has it (libs/root.lua)
  for i, def in ipairs(layout.roots or {}) do
    self.roots[i] = Root.new(def, function(x, y)
      local p = self.panes[key(math.floor(x / COLS), math.floor(y / ROWS))]
      return p and self:cellAt(p, x % COLS, y % ROWS) ~= "#"
    end)
  end
  self.rootDoor = self.roots[1] and Root.Door.new(self.roots)
  return self
end

-- for the editor: a pane made anew from its layout, whose rows or nudges are others now. What its place in the level depends on (hidden places,
-- corners to look into) waits until the level is loaded again. If it can't be built it stays as it was, and this returns nil and why
local MADE = { "start", "boss", "arena", "deadLantern", "wayDown", "bossDoor", "tallies" }
function Room:rework(p)
  local fresh = newPane(p.def)
  for k, v in pairs(p) do if fresh[k] == nil then fresh[k] = v end end
  for _, k in ipairs(MADE) do fresh[k] = nil end
  local ok, why = pcall(self.build, self, fresh)
  if not ok then return nil, (tostring(why):gsub("^[^:]*:%d+: ", "")) end
  for _, k in ipairs(MADE) do p[k] = nil end
  p.nudges = nil
  for k, v in pairs(fresh) do p[k] = v end
  for dy = -1, 1 do for dx = -1, 1 do local q = self:neighbour(p, dx, dy) if q then q.openingsTo = nil end end end
  return true
end

-- for the pictures in the editor's list: a pane like p that isn't in the level, with these rows
function Room:sample(p, rows)
  local def = { id = "~sample", gx = 1000, gy = 1000, title = "", rows = rows, dry = true, place = p.place, look = p.look, signs = {} }
  local q = newPane(def)
  q.order, q.cradles = math.huge, {}
  self:build(q)
  return q
end

-- What the false walls (7) keep from the frog: each of them is an area, and so is each place that only they lead to, in
-- one pane or over several. Until an area is found it is wood to the camera, the map and the eye (covers); going into
-- a false wall finds it, the places behind it and their other false walls. p.areas: the area of each cell that is in one
function Room:findAreas()
  self.areas = {}
  local start = self:startPane()
  local seen = {}
  -- everything joined to a cell that ok lets through; beside: called with each open cell next to it that isn't
  local function flood(p, c, r, ok, each, beside)
    local queue = { { p, c, r } }
    seen[p.id .. ":" .. r * COLS + c] = true
    for _, q in ipairs(queue) do
      if each then each(q[1], q[2], q[3]) end
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local n, nc, nr = self:locate(q[1], q[2] + d[1], q[3] + d[2])
        local ch = n and n.raw[nr][nc]
        if ch and ch ~= "#" then
          local k = n.id .. ":" .. nr * COLS + nc
          if not ok(ch) then if beside then beside(n, nc, nr) end
          elseif not seen[k] then seen[k] = true queue[#queue + 1] = { n, nc, nr } end
        end
      end
    end
  end
  local function area(p, c, r, ok, beside)
    local a = { id = #self.areas + 1, k = 0, found = false, joins = {} }
    self.areas[a.id] = a
    flood(p, c, r, ok, function(q, qc, qr) q.areas = q.areas or {} q.areas[qr * COLS + qc] = a end, beside)
    return a
  end
  local function open(ch) return ch ~= "7" end
  local walls = {}
  for _, p in pairs(self.panes) do for r = 0, ROWS - 1 do for c = 0, COLS - 1 do if p.raw[r][c] == "7" then walls[#walls + 1] = { p, c, r } end end end end
  if not walls[1] then return end
  flood(start, start.start.c, start.start.r, open) -- what is in plain sight
  for _, w in ipairs(walls) do
    if not seen[w[1].id .. ":" .. w[3] * COLS + w[2]] then
      local a = area(w[1], w[2], w[3], function(ch) return ch == "7" end, function(p, c, r) w[#w + 1] = { p, c, r } end)
      for i = 4, #w do
        local p, c, r = unpack(w[i])
        if not seen[p.id .. ":" .. r * COLS + c] then area(p, c, r, open) end
        local b = p.areas and p.areas[r * COLS + c]
        if b then a.joins[b], b.joins[a] = true, true end
      end
    end
  end
  for _, p in pairs(self.panes) do p.openingsTo = nil end -- they were looked up with everything open, for the fillers
end

-- the frog has gone into an area: it is found, with all that joins it. at once: without the fade
function Room:reveal(a, atOnce)
  a.found, a.k = true, atOnce and 1 or a.k
  for b in pairs(a.joins) do if not b.found then self:reveal(b, atOnce) end end
  for _, p in pairs(self.panes) do p.openingsTo = nil end
end

function Room:hideAreas()
  for _, a in ipairs(self.areas) do a.found, a.k = false, 0 end
  for _, p in pairs(self.panes) do p.openingsTo = nil end
end

-- the cover over what has been found fades
function Room:update(dt)
  for _, a in ipairs(self.areas) do if a.found then a.k = math.min(1, a.k + dt / FADE) end end
end

-- the area of a cell, looking into the panes around, or nil
function Room:areaAt(p, c, r)
  p, c, r = self:locate(p, c, r)
  return p and p.areas and p.areas[r * COLS + c]
end

-- how much of what is at x, y (pixels) in a pane can be seen, 0..1
function Room:shown(p, x, y)
  local a = self:areaAt(p, math.floor(x / (TS * SCALE)), math.floor(y / (TS * SCALE)))
  return a and a.k or 1
end

-- the character of a cell as far as the frog knows: wood until its area is found
function Room:known(p, c, r)
  local a = p.areas and p.areas[r * COLS + c]
  if a and not a.found then return "#" end
  return p.raw[r][c] == "7" and "." or p.raw[r][c]
end

function Room:neighbour(p, dx, dy) return self.panes[key(p.gx + dx, p.gy + dy)] end

-- the solid wood filling a corner with no pane, if the camera can see it (see Room.new)
function Room:fillAt(p, dx, dy) return self.fills[key(p.gx + dx, p.gy + dy)] end

-- where the edge of p toward a side neighbour (dx or dy is 0) is open on both sides, as far as the frog knows: a list of { from, to } in pixels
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
    if self:known(p, c, r) ~= "#" and self:known(n, nc, nr) ~= "#" then
      local last = list[#list]
      if last and last[2] == i * T then last[2] = (i + 1) * T else list[#list + 1] = { i * T, (i + 1) * T } end
    end
  end
  p.openingsTo[k] = list
  return list
end

-- whether the edge of p toward a side neighbour has an opening
function Room:opensTo(p, dx, dy) return #self:openings(p, dx, dy) > 0 end

-- the pane that (c, r) of p lies in, maybe past the edges, and the cell there; nil where there is none
function Room:locate(p, c, r)
  local dx, dy = 0, 0
  if c < 0 then dx, c = -1, c + COLS elseif c >= COLS then dx, c = 1, c - COLS end
  if r < 0 then dy, r = -1, r + ROWS elseif r >= ROWS then dy, r = 1, r - ROWS end
  if dx ~= 0 or dy ~= 0 then
    p = self:neighbour(p, dx, dy)
  end
  return p, c, r
end

-- the character at (c, r), looking into the neighbouring pane past the edges
function Room:cellAt(p, c, r)
  p, c, r = self:locate(p, c, r)
  return p and p.cells[r][c]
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

-- The false walls of a pane with shutFrom are as hard as wood until they are found, and they are only found from the pane it names, by
-- coming close. Here is what stands in the way until then: a list of platforms, each with its area
function Room:bolts(p)
  local list = {}
  if not p.shutFrom then return list end
  for _, rc in ipairs(mergeRects(p.raw, function(ch) return ch == "7" end)) do
    local a = self:areaAt(p, math.floor(rc.x / (TS * SCALE)), math.floor(rc.y / (TS * SCALE)))
    if a and not a.found then
      local s = Platform(rc.x, rc.y, rc.w, rc.h, { 255, 0, 0 })
      s.bolt = a
      list[#list + 1] = s
    end
  end
  return list
end

-- the area of a wall like that close to cell c, r of pane p, on either side, if p is the pane it opens from
local NEAR = 3
function Room:boltNear(p, c, r)
  for d = -NEAR, NEAR do
    local q, qc, qr = self:locate(p, c + d, r)
    if q and q.shutFrom == p.id and q.raw[qr] and q.raw[qr][qc] == "7" then
      local a = self:areaAt(q, qc, qr)
      if a and not a.found then return a end
    end
  end
end

-- the room a boss at (c, r) fights in: its floor and side walls, the opening that it shuts, and the middle of the way
-- out in the ceiling. The opening is on the right above a ledge, on the left level with the floor, or in the ceiling. top: the ceiling over the boss
function Room:arenaAround(p, c, r)
  local T, cells = TS * SCALE, {}
  for q = 0, ROWS - 1 do cells[q] = setmetatable({}, { __index = function(_, k) return p.cells[q][k] or error("The boss's room has to stay closed: it needs its floor and walls.", 0) end }) end
  local f = p.fight
  if f then -- the layout says it
    local function box(d) return d and { x = d[1] * T, y = d[2] * T, w = d[3] * T, h = d[4] * T } end
    local coils = {} -- what of the boss can be stood on
    for _, rc in ipairs(mergeRects(cells, function(ch) return ch == "+" end)) do coils[#coils + 1] = { x = rc.x, y = rc.y, w = rc.w } end
    return { x0 = f[1] * T, x1 = f[2] * T, top = f[3] * T, floor = f[4] * T, door = box(f.door), other = box(f.other), pool = f.pool and { f.pool[1] * T, f.pool[2] * T }, water = self.waterY, coils = coils, wake = f.wake and f.wake * T,
      wide = f[1] < 0 or f[2] > COLS }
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
  for _, b in ipairs(p.def.shop and Shop.bed(p.raw, p.def.shop.pool) or {}) do p.solids[#p.solids + 1] = Platform(b.x, b.y, b.w, b.h, { 255, 0, 0 }) end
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
  for _, l in ipairs(Nudge.ledges(cells, p.nudges)) do
    local s = Platform(l.c0 * TS * SCALE + l.dx, l.r * TS * SCALE + l.dy, (l.c1 - l.c0 + 1) * TS * SCALE, 6 * SCALE, { 0, 255, 255 })
    s.oneway = true
    p.oneways[#p.oneways + 1] = s
  end
  for _, b in ipairs(Thorns.find(function(c, r) return cells[r] and cells[r][c] end, 0, COLS - 1, 0, ROWS - 1)) do
    local x, y, w, h = Thorns.box(b)
    local hz = Platform(x * SCALE, y * SCALE, w * SCALE, h * SCALE, { 255, 120, 0 })
    hz.grows = b.ch -- which way it points: for the pogo in main.lua
    p.hazards[#p.hazards + 1] = hz
  end

  local obstacles = Obstacle.find(cells, Looks[p.look], self.waterY, self.tree and p.place == "canopy" and p.gx * COLS >= self.tree.from and p.gx * COLS < self.tree.to, self.treeless and p.place == "canopy", p.nudges)
  p.obstacles, p.moverSpots = obstacles.still, obstacles.moving
  for _, o in ipairs(p.obstacles) do p.solids[#p.solids + 1] = Platform(o.x, o.y, o.w, o.h, { 255, 0, 0 }) end

  p.windfallSpots = Windfall.find(cells)
  p.toySpots = Toy.find(cells, p.nudges)
  p.bladeSpots = Blade.find(cells, Looks[p.look], self.waterY, p.nudges)

  -- objects -------------------------------------------------------------------
  p.spawns, p.signs, p.shrines, p.cradleSpots, p.perches, p.knotSpots, p.hoards = {}, {}, {}, {}, {}, {}, {}
  -- the ceiling above a thing that hangs, on the screen
  local function hangsFrom(c, r)
    while r > 0 and cells[r - 1][c] ~= "#" do r = r - 1 end
    return r * TS * SCALE
  end
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do
      local ch = cells[r][c]
      local dx, dy = Nudge.at(cells, p.nudges, c, r) -- how far off its cell it is
      local cx = (c + 0.5) * TS * SCALE + dx
      if ch == "P" then p.start = { x = cx, y = (r + 1) * TS * SCALE + dy, c = c, r = r }
      elseif STANDS[ch] then p.spawns[#p.spawns + 1] = { type = STANDS[ch], x = cx, y = (r + 1) * TS * SCALE + dy }
      elseif FLIES[ch] then p.spawns[#p.spawns + 1] = { type = FLIES[ch], x = cx, y = (r + 0.5) * TS * SCALE + dy }
      elseif ch == "?" then Pearls.cupAt(p.hoards, cells, c, r, cx, (r + 1) * TS * SCALE + dy) -- a leaf cup full of money
      elseif ch == "S" then p.shrines[#p.shrines + 1] = { x = cx, y = (r + 1) * TS * SCALE + dy }
      elseif ch == "W" then p.spawns[#p.spawns + 1] = { type = "skater", x = cx, y = self.waterY }
      elseif ch == "@" then -- a ring of them
        local n = require("libs.whirligig").COUNT
        for i = 1, n do p.spawns[#p.spawns + 1] = { type = "whirligig", x = cx, y = self.waterY, top = (i - 1) / n } end
      elseif ch == "A" then p.spawns[#p.spawns + 1] = { type = "bagling", x = cx, y = r * TS * SCALE + 8 + dy, top = hangsFrom(c, r) }
      elseif ch == ":" then p.spawns[#p.spawns + 1] = { type = "weevil", x = cx, y = (r + 0.5) * TS * SCALE + dy, top = hangsFrom(c, r) } -- it walks on that ceiling
      elseif ch == "y" then -- where an open cradle hangs; the tied one is above it in the same column
        local up = r - 1
        while up >= 0 and cells[up][c] ~= "Y" and cells[up][c] ~= "#" do up = up - 1 end
        local tied = up >= 0 and cells[up][c] == "Y" and up
        p.cradleSpots[#p.cradleSpots + 1] = { x = cx, tied = tied and tied * TS * SCALE or nil, rest = r * TS * SCALE + dy,
          top = hangsFrom(c, tied or r), sink = p.sink and p.sink * TS * SCALE }
      elseif ch == "6" then p.knotSpots[#p.knotSpots + 1] = { x = cx, y = (r + 1) * TS * SCALE, top = hangsFrom(c, r) }
      elseif ch == "i" then p.perches[#p.perches + 1] = { x = cx, y = (r + 1) * TS * SCALE - 10 } -- the top of the bough
      elseif ch == "s" then
        p.signs[#p.signs + 1] = { x = cx, y = (r + 1) * TS * SCALE + dy, text = p.signTexts[#p.signs + 1] or "", alpha = 0 }
        local sign = p.signs[#p.signs]
        if type(sign.text) == "table" then sign.carving = Carving.new(sign.text, sign.x, sign.y) end
      end
    end
  end

  p.lights, p.cages, p.lanternSpots = {}, {}, {}
  if p.place == "willows" and not self.woods then -- the far cradles painted behind the pane glow a little, unless something stands before them
    for _, f in ipairs(Terrain.farCradles((p.gx + 50) * COLS * TS, (p.gy + 50) * ROWS * TS)) do
      if cells[math.floor((f.y + 3) / TS)][math.floor(f.x / TS)] ~= "#" then p.lights[#p.lights + 1] = { kind = "far" .. f.n, x = f.x * SCALE, y = f.y * SCALE, depth = f.n + 1 } end
    end
  end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    local dx, dy = Nudge.at(cells, p.nudges, c, r)
    local ch, cx, y = cells[r][c], (c + 0.5) * TS * SCALE + dx, (r + 1) * TS * SCALE + dy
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
  local free = function(ch) return ch ~= "#" and ch ~= "$" and not Thorns.is(ch) and ch ~= "=" end
  for c = 0, COLS - 1 do
    for r = 1, ROWS - 2 do
      local under = p.cells[r + 1][c]
      if free(p.cells[r][c]) and free(p.cells[r - 1][c]) and (under == "#" or under == "=") then
        local dx, dy = 0, 0
        if under == "=" then dx, dy = Nudge.at(p.cells, p.nudges, c, r + 1) end
        return { x = (c + 0.5) * TS * SCALE + dx, y = (r + 1) * TS * SCALE + dy }
      end
    end
  end
end

-- how far depth n (libs/terrain.lua) of pane p is moved from where it was painted, when the eye is at ex, ey in the world
function Room:shift(p, n, ex, ey)
  local lag = Terrain.DEPTHS[n]
  return math.floor(lag * (ex - p.gx * PW) + 0.5), math.floor(lag * Terrain.RISE * (ey - p.gy * PH) + 0.5)
end
-- The distance is a little out of focus, so that what the frog can stand on is the sharpest thing on the screen: how far a pixel of it
-- spreads, in art pixels, in its farthest depth and in its nearest. Done as it is drawn, by the graphics chip, so the painted pictures
-- stay as they are. What is see-through has no color to give, or every edge would get a dark rim
local BLUR = { far = 0.9, near = 0.55 }
Room.BLUR = BLUR -- for libs/debugpanel.lua
local blur
local function blurShader()
  blur = blur or love.graphics.newShader([[
    uniform vec2 reach;
    vec4 effect(vec4 color, Image t, vec2 at, vec2 screen) {
      vec4 sum = vec4(0.0);
      for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
        vec4 c = Texel(t, at + reach * vec2(float(x), float(y)));
        sum += vec4(c.rgb * c.a, c.a) * (x == 0 ? 0.5 : 0.25) * (y == 0 ? 0.5 : 0.25);
      }
      return vec4(sum.rgb / max(sum.a, 0.001), sum.a) * color;
    }]])
  return blur
end

-- the caller keeps it inside the pane: the depths reach past it
function Room:drawDepths(p, ex, ey)
  local m = Terrain.MARGIN * SCALE
  local shader = blurShader()
  love.graphics.setShader(shader)
  for _, n in ipairs(Terrain.ORDER) do local img = p.depths[n] if img then
    local x, y = self:shift(p, n, ex, ey)
    local reach = BLUR.far + (BLUR.near - BLUR.far) * math.max(0, math.min(1, (n - 1) / (#Terrain.DEPTHS - 1)))
    shader:send("reach", { reach / img:getWidth(), reach / img:getHeight() })
    love.graphics.draw(img, x - m, y - m, 0, SCALE)
  end end
  love.graphics.setShader()
end
function Room:drawFront(p) love.graphics.draw(p.frontImg, 0, 0, 0, SCALE) end
-- the wood over what hasn't been found
function Room:drawCovers(p)
  for a, img in pairs(p.covers) do
    if a.k < 1 then
      love.graphics.setColor(1, 1, 1, 1 - a.k)
      love.graphics.draw(img, 0, 0, 0, SCALE)
    end
  end
  love.graphics.setColor(1, 1, 1)
end

return Room

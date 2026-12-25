-- What can be done to a level in the editor (libs/editor.lua), apart from the mouse and the picture: painting cells, and putting, moving and
-- removing things, with undo. It works on the layout itself, whose letters and nudges (libs/nudge.lua) the game is built from. Pure Lua.
-- What can't be done returns nil and the reason, and changes nothing.
-- The rows and nudges of a pane are never changed in place but replaced, so whoever built from them sees that they are others now.
local Nudge = require("libs.nudge")
local LayoutFile = require("libs.layoutfile")

local Edit = {}
Edit.__index = Edit

local COLS, ROWS, CELL = 30, 20, 32
local floor, max, min = math.floor, math.max, math.min

local function set(letters) local t = {} for ch in letters:gmatch(".") do t[ch] = true end return t end
local PAINT = set("#7|^v<>V.")      -- goes on cell by cell; "." is nothing
local BIG = set("laeupbnNtdM89")    -- one thing may be several cells
local STORY = set("K56XZJqCyY+W@") -- the level is built around these: only in the file
local KEPT = set("sPD")             -- can be moved, not removed
local FALLS = set("ltMETmorfwgkhBQGRSPsD1234;") -- they stand on something
local HOLDS = set("#7=lt")          -- and this is what they can stand on
Edit.PAINT = PAINT

local function copyNudges(list)
  local out = {}
  for i, n in ipairs(list or {}) do out[i] = { n[1], n[2], n[3], n[4] } end
  return out
end
local function state(def) return { rows = def.rows, nudges = def.nudges } end

function Edit.new(name, layout)
  local self = setmetatable({ name = name, layout = layout, byId = {}, grid = {}, saved = {}, past = {}, future = {}, before = nil }, Edit)
  for _, def in ipairs(layout.panes) do
    self.byId[def.id], self.grid[def.gx .. "," .. def.gy], self.saved[def.id] = def, def, state(def)
  end
  return self
end

function Edit:paneAt(gx, gy) return self.grid[gx .. "," .. gy] end

local function letter(def, c, r)
  if c < 0 or c >= COLS or r < 0 or r >= ROWS then return nil end
  return def.rows[r + 1]:sub(c + 1, c + 1)
end
Edit.letter = letter

-- the pane's letters by row and column, and its nudges by cell: kept until they change
local function cellsOf(self, def)
  self.cache = self.cache or setmetatable({}, { __mode = "k" })
  local k = self.cache[def]
  if not k or k.rows ~= def.rows or k.nudges ~= def.nudges then
    local cells = {}
    for r = 0, ROWS - 1 do cells[r] = {} for c = 0, COLS - 1 do cells[r][c] = letter(def, c, r) end end
    k = { rows = def.rows, nudges = def.nudges, cells = cells, map = Nudge.read(def.nudges) }
    self.cache[def] = k
  end
  return k.cells, k.map, k
end

---------------------------------------------------------------- changing the layout

-- one step for undo: everything between begin and commit. rollback goes back to begin and stays in the step
function Edit:begin() self.before = {} end
local function touch(self, def)
  if self.before and not self.before[def] then self.before[def] = state(def) end
end
function Edit:rollback()
  for def, s in pairs(self.before or {}) do def.rows, def.nudges = s.rows, s.nudges end
end
function Edit:commit()
  local step, any = {}, false
  for def, s in pairs(self.before or {}) do if not LayoutFile.same(def, s) then step[def], any = s, true end end
  self.before = nil
  if any then self.past[#self.past + 1], self.future = step, {} end
  return any
end
local function swap(from, to)
  local step = table.remove(from)
  if not step then return false end
  local back = {}
  for def, s in pairs(step) do back[def] = state(def) def.rows, def.nudges = s.rows, s.nudges end
  to[#to + 1] = back
  return true, next(step)
end
function Edit:undo() return swap(self.past, self.future) end
function Edit:redo() return swap(self.future, self.past) end

-- the screens that differ from the file, by id
function Edit:changes()
  local out, n = {}, 0
  for id, def in pairs(self.byId) do if not LayoutFile.same(def, self.saved[id]) then out[id] = state(def) n = n + 1 end end
  return out, n
end
function Edit:markSaved(changes) for id, s in pairs(changes) do self.saved[id] = s end end

local function put(self, def, c, r, ch)
  touch(self, def)
  local rows = { unpack(def.rows) }
  rows[r + 1] = rows[r + 1]:sub(1, c) .. ch .. rows[r + 1]:sub(c + 2)
  def.rows = rows
end
-- dx nil: none
local function nudge(self, def, c, r, dx, dy)
  local list, had = {}, false
  for _, n in ipairs(copyNudges(def.nudges)) do if n[1] == c and n[2] == r then had = true else list[#list + 1] = n end end
  if not dx and not had then return end
  touch(self, def)
  if dx then list[#list + 1] = { c, r, dx, dy } end
  table.sort(list, function(a, b) return a[2] * COLS + a[1] < b[2] * COLS + b[1] end)
  def.nudges = list[1] and list or nil
end

-- runs fn, which returns nil and a reason if it can't be done; then everything is as before
local function try(self, fn)
  local own = not self.before
  if own then self:begin() end
  local was = {}
  for _, def in ipairs(self.layout.panes) do was[def] = state(def) end
  local ok, why = fn()
  if not ok then for def, s in pairs(was) do def.rows, def.nudges = s.rows, s.nudges end end
  if own then self:commit() end
  return ok, why
end

---------------------------------------------------------------- things

-- the thing a cell belongs to: { def, ch, c, r, w, h, x, y } with x, y its top left corner in the pane's pixels; nil for wood, thorns and nothing
function Edit:thing(def, c, r)
  local cells, map = cellsOf(self, def)
  local ch = cells[r] and cells[r][c]
  if not ch or PAINT[ch] then return nil end
  local w, h = 1, 1
  if ch == "=" then
    while not Nudge.starts(cells, map, c, r) do c = c - 1 end
    while cells[r][c + w] == "=" and not Nudge.starts(cells, map, c + w, r) do w = w + 1 end
  elseif BIG[ch] then
    while cells[r][c - 1] == ch do c = c - 1 end
    while cells[r - 1] and cells[r - 1][c] == ch do r = r - 1 end
    while cells[r][c + w] == ch do w = w + 1 end
    while cells[r + h] and cells[r + h][c] == ch do h = h + 1 end
  end
  local dx, dy = Nudge.at(cells, map, c, r)
  return { def = def, ch = ch, c = c, r = r, w = w, h = h, x = c * CELL + dx, y = r * CELL + dy }
end

function Edit:things(def)
  local _, _, k = cellsOf(self, def)
  if k.things then return k.things end
  local list, seen = {}, {}
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do if not seen[r * COLS + c] then
    local t = self:thing(def, c, r)
    if t then
      for i = 0, t.w - 1 do for j = 0, t.h - 1 do seen[(t.r + j) * COLS + t.c + i] = true end end
      list[#list + 1] = t
    end
  end end end
  k.things = list
  return list
end

-- the thing at x, y in the pane's pixels. What stands on a ledge comes before the ledge
function Edit:hit(def, x, y)
  local found
  for _, t in ipairs(self:things(def)) do
    local high = t.ch == "=" and 22 or t.h * CELL
    if x >= t.x and x < t.x + t.w * CELL and y >= t.y - (t.ch == "=" and 4 or 0) and y < t.y + high and (not found or found.ch == "=") then found = t end
  end
  return found
end

local function clear(self, t)
  nudge(self, t.def, t.c, t.r)
  for i = 0, t.w - 1 do for j = 0, t.h - 1 do put(self, t.def, t.c + i, t.r + j, ".") end end
end

-- puts a thing with its top left corner at x, y
local function place(self, def, ch, w, h, x, y)
  local how = Nudge.HOW[ch]
  local c, r = floor(x / CELL + 0.5), floor(y / CELL + 0.5)
  local dx, dy = x - c * CELL, y - r * CELL
  if how == "side" and FALLS[ch] then -- down to the ground, or to a ledge, which takes it along
    local cells, map = cellsOf(self, def)
    local on
    dy = 0
    for q = max(r, 0), ROWS - h - 1 do
      for _, l in ipairs(Nudge.ledges(cells, map)) do
        local x0, x1 = l.c0 * CELL + l.dx, (l.c1 + 1) * CELL + l.dx
        if l.r == q + h and x + w * CELL / 2 >= x0 and x + w * CELL / 2 < x1 and l.c1 - l.c0 + 1 >= w then
          c = max(l.c0, min(l.c1 - w + 1, floor((x - l.dx) / CELL + 0.5)))
          dx, on = x - l.dx - c * CELL, true
        end
      end
      for i = 0, w - 1 do on = on or HOLDS[letter(def, c + i, q + h)] end
      if on then r = q break end
    end
    if not on then return nil, "It needs ground or a ledge under it, in the same screen." end
  elseif how ~= "any" then dy = 0 if not how then dx = 0 end end
  if c < 0 or r < 0 or c + w > COLS or r + h > ROWS then return nil, "It has to lie inside one screen." end
  for i = 0, w - 1 do for j = 0, h - 1 do
    local there = letter(def, c + i, r + j)
    if there == "#" or there == "7" then return nil, "There is wood in the way." elseif there ~= "." then return nil, "Something else is there." end
  end end
  if ch == "=" then -- it doesn't grow together with a ledge beside it
    if letter(def, c + w, r) == "=" then
      local _, map = cellsOf(self, def)
      if not (map and map[r * COLS + c + w]) then nudge(self, def, c + w, r, 0, 0) end
    end
  elseif BIG[ch] then
    for i = -1, w do for j = -1, h do
      if (i < 0 or i >= w) ~= (j < 0 or j >= h) and letter(def, c + i, r + j) == ch then return nil, "Two of these need a square between them." end
    end end
  end
  for i = 0, w - 1 do for j = 0, h - 1 do put(self, def, c + i, r + j, ch) end end
  if dx ~= 0 or dy ~= 0 or ch == "=" and letter(def, c - 1, r) == "=" then nudge(self, def, c, r, dx, dy) else nudge(self, def, c, r) end
  return self:thing(def, c, r)
end

function Edit:place(def, ch, w, h, x, y)
  return try(self, function()
    if ch == "P" or ch == "s" then return nil, "There is one already: move that." end
    return place(self, def, ch, w, h, x, y)
  end)
end

function Edit:remove(t)
  if STORY[t.ch] then return nil, "The level is built around this one. Ask for it to be changed in the file." end
  if KEPT[t.ch] then return nil, "This one can be moved, but not removed." end
  return try(self, function() clear(self, t) return true end)
end

-- what stands on a ledge
local function riders(self, t)
  local list = {}
  if t.ch ~= "=" then return list end
  for _, o in ipairs(self:things(t.def)) do
    if o.r + o.h == t.r and o.c >= t.c and o.c < t.c + t.w and Nudge.HOW[o.ch] == "side" then list[#list + 1] = o end
  end
  return list
end

local function signIndex(self, def, sign)
  for i, o in ipairs((function() local l = {} for _, o in ipairs(self:things(def)) do if o.ch == "s" then l[#l + 1] = o end end return l end)()) do
    if o.c == sign.c and o.r == sign.r then return i end
  end
end

-- moves a thing so that its top left corner is at x, y of the pane def, w cells wide from now on (ledges only). What stands on a ledge comes along,
-- but stays where it is when only the ledge's length changes. Returns the thing as it is then
function Edit:move(t, def, x, y, w)
  if STORY[t.ch] then return nil, "The level is built around this one. Ask for it to be changed in the file." end
  if t.ch == "s" and def ~= t.def then return nil, "A sign has to stay in its screen." end
  local sign = t.ch == "s" and signIndex(self, def, t)
  return try(self, function()
    local on, dx, dy = riders(self, t), w and 0 or x - t.x, w and 0 or y - t.y
    clear(self, t)
    for _, o in ipairs(on) do clear(self, o) end
    local new, why = place(self, def, t.ch, w or t.w, t.h, x, y)
    if not new then return nil, why end
    for _, o in ipairs(on) do
      local ok
      ok, why = place(self, def, o.ch, o.w, o.h, o.x + dx, o.y + dy)
      if not ok then return nil, "What stands on it has no room there." end
    end
    if sign and signIndex(self, def, new) ~= sign then return nil, "It can't go past the other sign: their words would change places." end
    return self:thing(new.def, new.c, new.r)
  end)
end

---------------------------------------------------------------- painting

-- a letter of PAINT into a cell. It leaves things alone; "." takes whatever is there away
function Edit:paint(def, c, r, ch)
  local there = letter(def, c, r)
  if not there or there == ch then return nil end
  if not PAINT[there] then
    if ch ~= "." then return nil, "Something else is there." end
    return self:remove(self:thing(def, c, r))
  end
  return try(self, function() put(self, def, c, r, ch) return true end)
end

return Edit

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
local BIG = set("laeupbnNtdM89$")    -- one thing may be several cells
local STORY = set("K56XZJqCyY+W@") -- the level is built around these: only in the file
local KEPT = set("sPD")             -- can be moved, not removed
local FALLS = set("$ltMETmorfwgkhBQGRSPsD1234;?") -- they stand on something
local HOLDS = set("#7=lt")          -- and this is what they can stand on
local SOFT = set("orfwgkhm01234;")  -- plants and the like: wood that is moved over them covers them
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

-- other screens than before: the list is replaced as well, never changed in place
local function setPanes(self, list)
  self.layout.panes, self.byId, self.grid = list, {}, {}
  for _, def in ipairs(list) do self.byId[def.id], self.grid[def.gx .. "," .. def.gy] = def, def end
end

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
function Edit:begin() self.before, self.panesBefore = {}, self.layout.panes end
local function touch(self, def)
  if self.before and not self.before[def] then self.before[def] = state(def) end
end
function Edit:rollback()
  for def, s in pairs(self.before or {}) do def.rows, def.nudges = s.rows, s.nudges end
  if self.before and self.panesBefore ~= self.layout.panes then setPanes(self, self.panesBefore) end
end
function Edit:commit()
  local step, any = { defs = {} }, false
  for def, s in pairs(self.before or {}) do if not LayoutFile.same(def, s) then step.defs[def], any = s, true end end
  if self.before and self.panesBefore ~= self.layout.panes then step.panes, any = self.panesBefore, true end
  self.before = nil
  if any then self.past[#self.past + 1], self.future = step, {} end
  return any
end
local function swap(self, from, to)
  local step = table.remove(from)
  if not step then return false end
  local back = { defs = {} }
  for def, s in pairs(step.defs) do back.defs[def] = state(def) def.rows, def.nudges = s.rows, s.nudges end
  if step.panes then back.panes = self.layout.panes setPanes(self, step.panes) end
  to[#to + 1] = back
  return true, (next(step.defs))
end
function Edit:undo() return swap(self, self.past, self.future) end
function Edit:redo() return swap(self, self.future, self.past) end

-- the screens that differ from the file, by id. Those that aren't in it yet have their def with them (new); false: it is gone
function Edit:changes()
  local out, n = {}, 0
  for id, def in pairs(self.byId) do
    local was = self.saved[id]
    if not was or not LayoutFile.same(def, was) then
      out[id] = state(def)
      out[id].new = not was and def or nil
      n = n + 1
    end
  end
  for id in pairs(self.saved) do if not self.byId[id] then out[id] = false n = n + 1 end end
  return out, n
end
function Edit:markSaved(changes) for id, s in pairs(changes) do self.saved[id] = s and { rows = s.rows, nudges = s.nudges } or nil end end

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
  if ch == "E" and self.layout.sketch then how = "any" end -- it hangs in the air there (libs/sketch.lua)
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

---------------------------------------------------------------- pieces of wood, and boxes

-- An area is a rectangle of the level's cells, { X, Y, W, H, ch }, counted over all the screens. With ch it is a piece of that wood; without, a box
-- around whatever is in it.

local function where(self, X, Y)
  local gx, gy = floor(X / COLS), floor(Y / ROWS)
  local def = self:paneAt(gx, gy)
  if def then return def, X - gx * COLS, Y - gy * ROWS end
end
local function at(self, X, Y)
  local def, c, r = where(self, X, Y)
  return def and letter(def, c, r)
end
local function within(a, X, Y) return X >= a.X and X < a.X + a.W and Y >= a.Y and Y < a.Y + a.H end

-- the piece of wood a cell belongs to, within its screen: as far as the wood goes on just as wide, or just as high, whichever is smaller. So
-- a wall ends where it stands on a floor, a shelf where it comes out of a wall, and a floor at the wall on it
function Edit:piece(def, c, r)
  local ch = letter(def, c, r)
  if ch ~= "#" and ch ~= "7" then return nil end
  local function is(q, k) return letter(def, q, k) == ch end
  local function span(q, k, dx, dy) -- how many cells of it there are from q, k on, back and forth
    local a, b = 0, 0
    while is(q - (a + 1) * dx, k - (a + 1) * dy) do a = a + 1 end
    while is(q + (b + 1) * dx, k + (b + 1) * dy) do b = b + 1 end
    return a, b
  end
  local function grow(dx, dy) -- along dx, dy; and to the sides of that while it is the same there
    local a, b = span(c, r, dx, dy)
    local function same(i)
      if not is(c + i * dy, r + i * dx) then return false end
      local a2, b2 = span(c + i * dy, r + i * dx, dx, dy)
      return a2 == a and b2 == b
    end
    local lo, hi = 0, 0
    while same(lo - 1) do lo = lo - 1 end
    while same(hi + 1) do hi = hi + 1 end
    return { X = def.gx * COLS + c - a * dx + lo * dy, Y = def.gy * ROWS + r - a * dy + lo * dx,
      W = dx * (a + b + 1) + dy * (hi - lo + 1), H = dy * (a + b + 1) + dx * (hi - lo + 1), ch = ch }
  end
  local wide, high = grow(1, 0), grow(0, 1)
  return high.W * high.H < wide.W * wide.H and high or wide
end

-- Moves an area to X, Y, or gives a piece of wood another size there (W, H; 0 takes the area away). What stands on it comes along, and so do the thorns
-- on it; what loses its ground falls. Returns the area as it is then
function Edit:reshape(a, X, Y, W, H)
  W, H = W or a.W, H or a.H
  local to, gone = { X = X, Y = Y, W = W, H = H, ch = a.ch }, W == 0 or H == 0
  local whole = W == a.W and H == a.H
  assert(whole or gone or a.ch, "a box can't be stretched")
  local dL, dT, dR, dB = X - a.X, Y - a.Y, X + W - a.X - a.W, Y + H - a.Y - a.H -- how far each side goes
  return try(self, function()
    local old, new, moved = {}, {}, {} -- cells that are cleared; { X, Y, letter } that are put; and by number those that no longer hold what is on them
    local function num(x, y) return (y + 1000) * 10000 + x + 1000 end
    for y = a.Y, a.Y + a.H - 1 do for x = a.X, a.X + a.W - 1 do
      local ch = at(self, x, y)
      if ch and PAINT[ch] and ch ~= "." and (not a.ch or ch == a.ch) then
        local stays = not whole and not gone and within(to, x, y)
        if not stays then old[#old + 1] = { x, y } end
        if whole then new[#new + 1] = { x + dL, y + dT, ch } end
        if not stays or y == a.Y and dT ~= 0 then moved[num(x, y)] = true end
      end
    end end
    if not whole and not gone then
      for y = Y, Y + H - 1 do for x = X, X + W - 1 do if not within(a, x, y) then new[#new + 1] = { x, y, a.ch } end end end
    end

    -- the thorns on its sides
    local function thorns(x, y, dx, dy, letters, mx, my)
      if not HOLDS[at(self, x, y) or "."] then return end
      local keep = not gone and (whole or within(to, x + mx, y + my))
      x, y = x + dx, y + dy
      while letters:find(at(self, x, y) or ".", 1, true) and at(self, x, y) ~= "." and not within(a, x, y) do
        old[#old + 1] = { x, y }
        if keep then new[#new + 1] = { x + mx, y + my, at(self, x, y) } end
        x, y = x + dx, y + dy
      end
    end
    local mx, my = whole and dL or 0, whole and dT or 0
    for x = a.X, a.X + a.W - 1 do thorns(x, a.Y, 0, -1, "^V", mx, dT) thorns(x, a.Y + a.H - 1, 0, 1, "v", mx, dB) end
    for y = a.Y, a.Y + a.H - 1 do thorns(a.X, y, -1, 0, "<", dL, my) thorns(a.X + a.W - 1, y, 1, 0, ">", dR, my) end

    -- the things in it and on it, and on those
    local things, taken, panes = {}, {}, {}
    for gy = floor((a.Y - 1) / ROWS), floor((a.Y + a.H - 1) / ROWS) do for gx = floor(a.X / COLS), floor((a.X + a.W - 1) / COLS) do
      panes[#panes + 1] = self:paneAt(gx, gy)
    end end
    local function take(t, inside)
      taken[t] = true
      things[#things + 1] = { t = t, inside = inside }
      for i = 0, t.w - 1 do for j = 0, t.h - 1 do moved[num(t.def.gx * COLS + t.c + i, t.def.gy * ROWS + t.r + j)] = true end end
    end
    if not a.ch then for _, def in ipairs(panes) do for _, t in ipairs(self:things(def)) do
      local x, y = def.gx * COLS + t.c, def.gy * ROWS + t.r
      if x < a.X + a.W and x + t.w > a.X and y < a.Y + a.H and y + t.h > a.Y then
        if STORY[t.ch] then return nil, "The level is built around something in there. Pick a smaller area." end
        if gone and KEPT[t.ch] then return nil, "The start, a sign or the dead lantern is in there: those can be moved, but not removed." end
        take(t, true)
      end
    end end end
    local more = true
    while more do
      more = false
      for _, def in ipairs(panes) do for _, t in ipairs(self:things(def)) do if FALLS[t.ch] and not taken[t] then
        for i = 0, t.w - 1 do
          if t.r + t.h < ROWS and moved[num(def.gx * COLS + t.c + i, def.gy * ROWS + t.r + t.h)] then take(t) more = true break end
        end
      end end end
    end
    local signs = {}
    for _, o in ipairs(things) do if o.t.ch == "s" then signs[#signs + 1] = { o = o, i = signIndex(self, o.t.def, o.t) } end end

    for _, o in ipairs(things) do clear(self, o.t) end
    for _, p in ipairs(old) do local def, c, r = where(self, p[1], p[2]) put(self, def, c, r, ".") end
    for _, p in ipairs(new) do
      local def, c, r = where(self, p[1], p[2])
      if not def then return nil, "There is no screen there." end
      local there, wood = letter(def, c, r), p[3] == "#" or p[3] == "7"
      if SOFT[there] and wood then clear(self, self:thing(def, c, r)) there = "." end
      if not PAINT[there] then return nil, "Something else is there." end
      if wood or there ~= "#" and there ~= "7" then put(self, def, c, r, p[3]) end
    end

    -- ledges first, then from the ground up, as they stand on each other
    table.sort(things, function(p, q)
      local s, t = p.t, q.t
      if (s.ch == "=") ~= (t.ch == "=") then return s.ch == "=" end
      local y, z = s.def.gy * ROWS + s.r + s.h, t.def.gy * ROWS + t.r + t.h
      if y ~= z then return y > z end
      return s.def.gx * COLS + s.c < t.def.gx * COLS + t.c
    end)
    for _, o in ipairs(things) do if not (gone and o.inside) then
      local t = o.t
      local dx, dy = whole and dL or 0, gone and 0 or dT
      local gx, gy = floor((t.def.gx * COLS + t.c + dx) / COLS), floor((t.def.gy * ROWS + t.r + dy) / ROWS)
      local def = self:paneAt(gx, gy)
      if not def then return nil, "There is no screen there." end
      if t.ch == "s" and def ~= t.def then return nil, "A sign has to stay in its screen." end
      local ok, why = place(self, def, t.ch, t.w, t.h, t.x + dx * CELL - (gx - t.def.gx) * COLS * CELL, t.y + dy * CELL - (gy - t.def.gy) * ROWS * CELL)
      o.new = ok
      if not ok and not (SOFT[t.ch] and not o.inside) then return nil, o.inside and why or "What stands on it has no room there." end
    end end
    for _, s in ipairs(signs) do
      if signIndex(self, s.o.new.def, s.o.new) ~= s.i then return nil, "It can't go past the other sign: their words would change places." end
    end
    return to
  end)
end

---------------------------------------------------------------- whole screens, in a sketch (libs/sketch.lua)

-- whether a screen can be added there: beside one that is
function Edit:canAdd(gx, gy)
  return not self:paneAt(gx, gy) and (self:paneAt(gx - 1, gy) or self:paneAt(gx + 1, gy) or self:paneAt(gx, gy - 1) or self:paneAt(gx, gy + 1)) ~= nil
end

-- the number of a screen at gx, gy, "row,column", counted on from those that have one; nil if none has
local function numberAt(self, gx, gy)
  for _, def in ipairs(self.layout.panes) do
    local row, column = def.id:match("^(-?%d+),(-?%d+)$")
    if row then return ("%d,%d"):format(row + gy - def.gy, column + gx - def.gx) end
  end
end

function Edit:addPane(gx, gy)
  if not self:canAdd(gx, gy) then return nil, "A new screen has to be beside another." end
  local id, n = numberAt(self, gx, gy), 0
  self.used = self.used or {} -- no name twice, also not that of one that was taken away: undo may bring it back
  while not id or self.byId[id] or not id:find(",") and (self.saved[id] or self.used[id]) do
    id = string.char(65 + n % 26) .. (n >= 26 and floor(n / 26) or "")
    n = n + 1
  end
  self.used[id] = true
  local list, rows = { unpack(self.layout.panes) }, {}
  for r = 1, ROWS do rows[r] = ("."):rep(COLS) end
  local def = { id = id, gx = gx, gy = gy, title = "", place = "boughs", dry = true, rows = rows }
  list[#list + 1] = def
  setPanes(self, list)
  return def
end

function Edit:removePane(def)
  if table.concat(def.rows):find("P", 1, true) then return nil, "The frog starts in this screen. Move the start to another one first." end
  local list = {}
  for _, d in ipairs(self.layout.panes) do if d ~= def then list[#list + 1] = d end end
  setPanes(self, list)
  return true
end

-- fills a box of the level's cells with a letter of PAINT, over several screens. Things in it are left alone; "." takes them away too, but not
-- those that have to be there
function Edit:fill(X, Y, W, H, ch)
  return try(self, function()
    for gy = floor(Y / ROWS), floor((Y + H - 1) / ROWS) do for gx = floor(X / COLS), floor((X + W - 1) / COLS) do
      local def = self:paneAt(gx, gy)
      if def then
        if ch == "." then for _, t in ipairs(self:things(def)) do
          local x, y = gx * COLS + t.c, gy * ROWS + t.r
          if x < X + W and x + t.w > X and y < Y + H and y + t.h > Y and not STORY[t.ch] and not KEPT[t.ch] then clear(self, t) end
        end end
        local rows = { unpack(def.rows) }
        local c0, c1 = max(X - gx * COLS, 0), min(X + W - gx * COLS, COLS) -- from c0 up to before c1
        for r = max(Y - gy * ROWS, 0), min(Y + H - gy * ROWS, ROWS) - 1 do
          local row = rows[r + 1]
          rows[r + 1] = row:sub(1, c0) .. row:sub(c0 + 1, c1):gsub(".", function(there) return PAINT[there] and ch or there end) .. row:sub(c1 + 1)
        end
        touch(self, def)
        def.rows = rows
      end
    end end
    return true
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

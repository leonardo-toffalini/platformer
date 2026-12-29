-- A sketch is a level made of plain shapes: solid walls, platforms, hazards and enemies, to try how it plays before it gets any art.
-- `just sketch NAME` makes one, or opens it again, in the level editor (libs/editor.lua). It is a level like the others,
-- maps/<name>/layout.lua, with `sketch = true` in it: with that line nothing is painted, grown or lit, and without it it is dressed
-- like the rest. Here is what an empty one is, and how its shapes look. The frog and the enemies keep their own pictures, as those show what they are about to do.
local Sketch = {}

local CELL, PW, PH = 32, 960, 640
local AIR, WALL, TOP, LEDGE = { 0.15, 0.16, 0.18 }, { 0.42, 0.44, 0.47 }, { 0.6, 0.62, 0.65 }, { 0.72, 0.74, 0.77 }
local HURTS = { 0.86, 0.3, 0.27 }
local GOLD = { 0.98, 0.8, 0.25 }
local POST, LIT = { 0.5, 0.45, 0.32 }, { 1, 0.8, 0.35 }

local HEAD = [[
-- A sketch: a level of plain shapes, made in the level editor with `just sketch %s` (libs/sketch.lua). The letters are the Hollow's
-- (maps/hollow/layout.lua).
return {
  sketch = true, -- take this line out and it is painted like the other levels
  abilities = {}, -- the moves the frog has: "doubleJump", "wall", "dash", "spit", "swipe"
  panes = {
]]

-- the text of a new one: a screen of nothing but a floor, and the frog on it
function Sketch.blank(name)
  local rows = {}
  for r = 0, 19 do rows[r + 1] = (r > 15 and "#" or "."):rep(30) end
  rows[16] = "...P.........................."
  local screen = require("libs.layoutfile").screen({ id = "1,1", gx = 0, gy = 0, place = "boughs", rows = rows })
  return HEAD:format(name) .. table.concat(screen, "\n") .. "\n  },\n}\n"
end

-- the layout of a sketch and the text it is from, new if there is none by that name yet; or nil and why not
function Sketch.open(name)
  if not name or not name:match("^%w[%w_-]*$") then return nil, "Give the level a name of letters, digits, - and _, like this:  just sketch cave" end
  local text = love.filesystem.read("maps/" .. name .. "/layout.lua")
  local isNew = not text
  text = text or Sketch.blank(name)
  local layout = assert(loadstring(text, "=maps/" .. name .. "/layout.lua"))()
  if not layout.sketch then return nil, ("%s is a level with art already. Give the sketch another name."):format(name) end
  return layout, isNew and text or nil
end

-- makes the folder of a new one, beside those of the other levels
function Sketch.folder(path)
  if love.system.getOS() == "Windows" then os.execute('mkdir "' .. path:gsub("/", "\\") .. '"')
  else os.execute("mkdir -p '" .. path:gsub("'", "'\\''") .. "'") end
end

---------------------------------------------------------------- drawing

-- a row of spikes in the box of a hazard, pointing the way it grows
local function spikes(hz)
  local lg, g = love.graphics, hz.grows
  local upright = g == "^" or g == "v"
  local along = upright and hz.w or hz.h
  local n = math.max(1, math.floor(along / 16 + 0.5))
  for i = 0, n - 1 do
    local a, b = i * along / n, (i + 1) * along / n
    local m = (a + b) / 2
    if g == "^" then lg.polygon("fill", hz.x + a, hz.y + hz.h, hz.x + b, hz.y + hz.h, hz.x + m, hz.y)
    elseif g == "v" then lg.polygon("fill", hz.x + a, hz.y, hz.x + b, hz.y, hz.x + m, hz.y + hz.h)
    elseif g == ">" then lg.polygon("fill", hz.x, hz.y + a, hz.x, hz.y + b, hz.x + hz.w, hz.y + m)
    else lg.polygon("fill", hz.x + hz.w, hz.y + a, hz.x + hz.w, hz.y + b, hz.x, hz.y + m) end
  end
end

function Sketch.air()
  love.graphics.setColor(AIR) love.graphics.rectangle("fill", 0, 0, PW, PH)
  love.graphics.setColor(1, 1, 1)
end

-- all of a pane but its enemies
function Sketch.draw(p)
  local lg = love.graphics
  lg.setColor(WALL)
  for _, s in ipairs(p.solids) do lg.rectangle("fill", s.x, s.y, s.w, s.h) end
  lg.setColor(TOP) -- where one can stand
  for r = 1, 19 do for c = 0, 29 do
    if p.cells[r][c] == "#" and p.cells[r - 1][c] ~= "#" and not (p.areas and p.areas[(r - 1) * 30 + c] and p.areas[(r - 1) * 30 + c].k < 1) then lg.rectangle("fill", c * CELL, r * CELL, CELL, 4) end
  end end
  lg.setColor(LEDGE)
  for _, s in ipairs(p.oneways) do lg.rectangle("fill", s.x, s.y, s.w, s.h) end
  lg.setColor(HURTS)
  for _, hz in ipairs(p.hazards) do spikes(hz) end
  for _, sh in ipairs(p.shrines) do -- a lantern: a post, and its light once it is lit
    lg.setColor(POST)
    lg.rectangle("fill", sh.x - 4, sh.y - 72, 8, 72)
    if sh.state == "lit" then lg.setColor(LIT) end
    lg.rectangle(sh.state == "empty" and "line" or "fill", sh.x - 14, sh.y - 100, 28, 28)
  end
  for _, h in ipairs(p.hoards or {}) do if not h.taken then Sketch.hoard(h.x, h.y) end end
  lg.setColor(1, 1, 1)
  -- what is only put in by hand, in the file, has no plain shape
  for _, o in ipairs(p.movers or {}) do o:draw() end
  for _, b in ipairs(p.blades or {}) do b:draw() end
  lg.setColor(1, 1, 1)
end

-- where a boss will be: words on the wall behind, in the middle of its room or of what this pane has of it
local font
function Sketch.boss(p)
  if not p.boss then return end
  local lg, a, was = love.graphics, p.arena, love.graphics.getFont()
  font = font or lg.newFont(30)
  local name = p.guardian == "standin" and "BIG BOSS" or p.guardian:upper()
  local x0, x1 = math.max(0, a.x0), math.min(PW, a.x1)
  lg.setFont(font)
  lg.setColor(0.95, 0.9, 0.75)
  lg.printf("Here you encounter\n" .. name, x0, a.floor - 210, x1 - x0, "center")
  lg.setFont(was)
  lg.setColor(1, 1, 1)
end

-- words on the wall behind, for whoever has never held the controls: `words = { { "text", column, row }, ... }` in a pane of the layout
local small
function Sketch.words(p)
  if not p.def.words then return end
  local lg, was = love.graphics, love.graphics.getFont()
  small = small or lg.newFont(20)
  lg.setFont(small)
  lg.setColor(0.95, 0.9, 0.75, 0.85)
  for _, w in ipairs(p.def.words) do lg.print(w[1], math.floor(w[2] * CELL), math.floor(w[3] * CELL)) end
  lg.setFont(was)
  lg.setColor(1, 1, 1)
end

-- the doors that the cages of light hold: shut, with a lamp for every cage, lit once that one is open
function Sketch.drawDoors(doors, open, all)
  local lg = love.graphics
  for _, d in ipairs(doors) do
    lg.setColor(POST) lg.rectangle("fill", d.x, d.y, d.w, d.h)
    lg.setColor(LIT)
    for i = 1, all do lg.circle(i <= open and "fill" or "line", d.x + d.w / 2, d.y + d.h * i / (all + 1), 9) end
  end
  lg.setColor(1, 1, 1)
end

-- A pile of money (?): a stand-in for a reward off the main way, until there is money in the game. It is taken by walking into it
function Sketch.hoard(x, y, size)
  local s = size or 9
  love.graphics.setColor(GOLD)
  for _, o in ipairs({ { -2, 0 }, { 0, 0 }, { 2, 0 }, { -1, 1.5 }, { 1, 1.5 }, { 0, 3 } }) do
    local cx, cy = x + o[1] * s * 0.95, y - s - o[2] * s
    love.graphics.polygon("fill", cx - s * 0.9, cy, cx, cy - s, cx + s * 0.9, cy, cx, cy + s)
  end
end
-- takes the piles that the box of the frog touches. True if there was one
function Sketch.take(p, x, y, w, h)
  local any = false
  for _, o in ipairs(p.hoards) do
    if not o.taken and x < o.x + 26 and x + w > o.x - 26 and y < o.y and y + h > o.y - 44 then o.taken, any = true, true end
  end
  return any
end
-- how many piles are taken, and how many there are
function Sketch.count(room)
  local n, all = 0, 0
  for _, p in pairs(room.panes) do for _, o in ipairs(p.hoards) do all = all + 1 if o.taken then n = n + 1 end end end
  return n, all
end

-- the false walls (7) and what only they lead to: wall, until the frog has gone in
function Sketch.drawCovers(p)
  if not p.areas then return end
  local lg = love.graphics
  for r = 0, 19 do for c = 0, 29 do
    local a = p.areas[r * 30 + c]
    if a and a.k < 1 then
      lg.setColor(WALL[1], WALL[2], WALL[3], 1 - a.k) lg.rectangle("fill", c * CELL, r * CELL, CELL, CELL)
      if r > 0 and p.cells[r - 1][c] ~= "#" and not p.areas[(r - 1) * 30 + c] then
        lg.setColor(TOP[1], TOP[2], TOP[3], 1 - a.k) lg.rectangle("fill", c * CELL, r * CELL, CELL, 4)
      end
    end
  end end
  lg.setColor(1, 1, 1)
end

return Sketch

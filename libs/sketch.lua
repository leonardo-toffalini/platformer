-- A sketch is a level made of plain shapes: solid walls, platforms, hazards and enemies, to try how it plays before it gets any art.
-- `just sketch NAME` makes one, or opens it again, in the level editor (libs/editor.lua). It is a level like the others,
-- maps/<name>/layout.lua, with `sketch = true` in it: with that line nothing is painted or lit, and without it it is dressed
-- like the rest. When it is played, one of more than two screens has the scenery of libs/underwood.lua, which follows from its rows. Here is what an empty one is, and how its shapes look. The frog, the enemies and the money keep their own pictures.
local Sketch = {}

local CELL, PW, PH = 32, 960, 640
local AIR, WALL, TOP, LEDGE = { 0.15, 0.16, 0.18 }, { 0.42, 0.44, 0.47 }, { 0.6, 0.62, 0.65 }, { 0.72, 0.74, 0.77 }
local WOOD = { 0.045, 0.07, 0.05 } -- under the scenery of libs/underwood.lua
local HURTS = { 0.86, 0.3, 0.27 }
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

-- all of a pane but its enemies. dressed: libs/underwood.lua has drawn the walls and platforms
function Sketch.draw(p, dressed)
  local lg = love.graphics
  if not dressed then
    lg.setColor(WALL)
    for _, s in ipairs(p.solids) do lg.rectangle("fill", s.x, s.y, s.w, s.h) end
    lg.setColor(TOP) -- where one can stand
    for r = 1, 19 do for c = 0, 29 do
      if p.cells[r][c] == "#" and p.cells[r - 1][c] ~= "#" and not (p.areas and p.areas[(r - 1) * 30 + c] and p.areas[(r - 1) * 30 + c].k < 1) then lg.rectangle("fill", c * CELL, r * CELL, CELL, 4) end
    end end
    lg.setColor(LEDGE)
    for _, s in ipairs(p.oneways) do lg.rectangle("fill", s.x, s.y, s.w, s.h) end
  end
  lg.setColor(HURTS)
  for _, hz in ipairs(p.hazards) do spikes(hz) end
  for _, sh in ipairs(p.shrines) do -- a lantern: a post, and its light once it is lit
    lg.setColor(POST)
    lg.rectangle("fill", sh.x - 4, sh.y - 72, 8, 72)
    if sh.state == "lit" then lg.setColor(LIT) end
    lg.rectangle(sh.state == "empty" and "line" or "fill", sh.x - 14, sh.y - 100, 28, 28)
  end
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
  for _, w in ipairs(p.def.words) do
    local x, y = math.floor(w[2] * CELL), math.floor(w[3] * CELL)
    lg.setColor(0.03, 0.05, 0.04, 0.8) -- to be read before the scenery too
    for _, d in ipairs({ { -2, 0 }, { 2, 0 }, { 0, -2 }, { 0, 2 }, { 1, 2 } }) do lg.print(w[1], x + d[1], y + d[2]) end
    lg.setColor(0.95, 0.9, 0.75)
    lg.print(w[1], x, y)
  end
  lg.setFont(was)
  lg.setColor(1, 1, 1)
end

-- whether x, y of a pane is on its words
function Sketch.written(p, x, y)
  for _, w in ipairs(p.def.words or {}) do
    local lines, long = 0, 0
    for line in w[1]:gmatch("[^\n]+") do lines, long = lines + 1, math.max(long, #line) end
    if x > w[2] * CELL - 16 and x < w[2] * CELL + long * 11 + 16 and y > w[3] * CELL - 16 and y < w[3] * CELL + lines * 24 + 16 then return true end
  end
  return false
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

-- the false walls (7) and what only they lead to: wall, until the frog has gone in
function Sketch.drawCovers(p, dressed)
  if not p.areas then return end
  local lg = love.graphics
  for r = 0, 19 do for c = 0, 29 do
    local a = p.areas[r * 30 + c]
    if a and a.k < 1 then
      local wall = dressed and WOOD or WALL
      lg.setColor(wall[1], wall[2], wall[3], 1 - a.k) lg.rectangle("fill", c * CELL, r * CELL, CELL, CELL)
      if not dressed and r > 0 and p.cells[r - 1][c] ~= "#" and not p.areas[(r - 1) * 30 + c] then
        lg.setColor(TOP[1], TOP[2], TOP[3], 1 - a.k) lg.rectangle("fill", c * CELL, r * CELL, CELL, 4)
      end
    end
  end end
  lg.setColor(1, 1, 1)
end

return Sketch

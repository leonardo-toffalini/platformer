-- A sketch is a level made of plain shapes: solid walls, platforms, hazards and enemies, to try how it plays before it gets any art.
-- `just sketch NAME` makes one, or opens it again, in the level editor (libs/editor.lua). It is a level like the others,
-- maps/<name>/layout.lua, with `sketch = true` in it: with that line nothing is painted, grown or lit, and without it it is dressed
-- like the rest. Here is what an empty one is, and how its shapes look. The frog and the enemies keep their own pictures, as those show what they are about to do.
local Sketch = {}

local CELL, PW, PH = 32, 960, 640
local AIR, WALL, TOP, LEDGE = { 0.15, 0.16, 0.18 }, { 0.42, 0.44, 0.47 }, { 0.6, 0.62, 0.65 }, { 0.72, 0.74, 0.77 }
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
  local screen = require("libs.layoutfile").screen({ id = "A", gx = 0, gy = 0, place = "boughs", rows = rows })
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
    if p.cells[r][c] == "#" and p.cells[r - 1][c] ~= "#" then lg.rectangle("fill", c * CELL, r * CELL, CELL, 4) end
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
  lg.setColor(1, 1, 1)
  -- what is only put in by hand, in the file, has no plain shape
  for _, o in ipairs(p.movers or {}) do o:draw() end
  for _, b in ipairs(p.blades or {}) do b:draw() end
  lg.setColor(1, 1, 1)
end

return Sketch

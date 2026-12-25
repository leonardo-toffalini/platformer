-- The kept game (libs/save.lua), the title over it, the light that got lost, and the words on the screen
love.filesystem.load = loadfile
love.math.noise = function() return 0.5 end
local Save = require("libs.save")
local Input = require("libs.input")

local disk
love.filesystem.read = function() return disk end
love.filesystem.write = function(_, text) disk = text end
love.filesystem.remove = function() disk = nil end
assert(Save.read() == nil, "nothing is kept yet")
Save.write({ level = "hollow", at = { 816, 448 }, deaths = 3, knots = { "V8:1" }, strays = {} })
local s = Save.read()
assert(s.level[1] == "hollow" and tonumber(s.at[2]) == 448 and s.deaths[1] == "3" and s.knots[1] == "V8:1")
assert(#s.strays == 0 and #s.neverHeardOf == 0, "a list is always there")
disk = disk:sub(1, -9) assert(Save.read() == nil, "half a file is none")
Save.write({ level = "hollow" }) Save.erase() assert(Save.read() == nil)

-- the title
local held
Input.override = function(a) return a == held end
local Title = require("libs.title")
local function press(t, a) held = a Input.update() local what = t:update(1 / 60) held = nil Input.update() t:update(1 / 60) return what end
local t = Title.new(false)
assert(not press(t, "right") and t.open and press(t, "jump") == "go" and not t.open, "with no game to go on with, one press starts it")
t = Title.new(true) assert(press(t, "jump") == "go", "going on is what is chosen first")
t = Title.new(true) press(t, "down")
assert(not press(t, "jump") and t.open, "beginning again asks once more")
press(t, "up") press(t, "down") assert(not press(t, "jump"), "and again if one has been elsewhere")
assert(press(t, "jump") == "begin" and not t.open)
held = "right" Input.update()
Input.without(function() assert(not Input.down("right") and Input.axisX() == 0) end)
assert(Input.down("right"), "only the sleeping frog feels nothing")
Input.override = nil

-- a light that got lost
local Stray = require("libs.stray")
local l, frog = Stray.new(500, 300), { x = 0, y = 286, w = 26, h = 28 }
for _ = 1, 60 do assert(not l:update(1 / 60, frog)) end
local alone = l.near
frog.x = 420 for _ = 1, 60 do assert(not l:update(1 / 60, frog)) end
assert(alone < 0.01 and l.near > 0.5, "it brightens for company")
frog.x = 487 local got = 0
for _ = 1, 60 do if l:update(1 / 60, frog) then got = got + 1 end end
assert(got == 1 and l.taken, "it is found once")

-- every level: at most one of them, every part named by panes that exist, and the names and lessons can be written in the signs' alphabet
local Room, Carving = require("libs.room"), require("libs.carving")
for ch, g in pairs(Carving.GLYPHS) do for j = 3, #g do assert(#g[j] == #g[2], ch .. " is ragged") end end
local function writable(text) for ch in text:lower():gmatch("[^ ]") do assert(Carving.GLYPHS[ch], ("%q can't be written: %s"):format(ch, text)) end end
for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse" }) do
  local layout, room, strays = loadfile("maps/" .. level .. "/layout.lua")(), Room.new("maps/" .. level .. "/layout.lua"), 0
  local ids = {}
  for _, p in pairs(room.panes) do ids[p.id] = true strays = strays + #p.straySpots end
  assert(strays <= 1, level)
  for id, name in pairs(room.regions) do assert(ids[id], level .. " has no " .. id) writable(name) end
  if layout.regions then for id in pairs(ids) do assert(room.regions[id], level .. " " .. id .. " is in no part") end end
  assert(not room.clock or ids[room.clock])
end
for file in io.popen("ls libs/*.lua"):lines() do
  for line in io.lines(file) do local learn = line:match('%.learn = "[^"]+", "([^"]+)"') if learn then writable(learn) end end
end

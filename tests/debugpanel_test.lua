-- The debug panel: its sliders turn the game's own numbers, resetting brings back exactly what was there, and changes are kept
-- between runs unless the code has another number by then
local W, H = 960, 640
local disk, clip, now = nil, nil, 0
love.filesystem.load = loadfile
love.filesystem.read = function() return disk end
love.filesystem.write = function(_, text) disk = text end
love.graphics.getDimensions = function() return W, H end
love.system = { setClipboardText = function(t) clip = t end }
love.timer = { getTime = function() return now end }
love.mouse = { getX = function() return W - 50 end }
local Panel, Player, Boss = require("libs.debugpanel"), require("libs.player"), require("libs.boss")
local names = { "tock", "hush", "spiders", "latch", "rime", "briar", "vesper", "molt", "stilt", "withy", "snarl", "eddy", "dirge", "cleave", "heron", "fleet", "swallower" }
local bosses = {}
for _, n in ipairs(names) do bosses[n] = require("libs." .. n) end

local went
local panes = { { id = "A2", title = "Second" }, { id = "A10", title = "Tenth" }, { id = "N", title = "The Doorkeeper", boss = {}, guardian = "tock" }, { id = "B", title = "" } }
local function open()
  local p = Panel.new()
  p:connect({ player = { can = {}, restoreHealth = function() end }, lighting = { ambient = { 0.36, 0.4, 0.52 } }, atmosphere = { mist = { { alpha = 0.1 }, { alpha = 0.13 } } },
    T = { frogLight = 100, farLight = 170, frogGlow = 1, lean = 0.25 }, bosses = bosses, levels = { "hollow" }, panes = function() return panes end,
    goTo = function(q) went = q end, level = function() end, setMove = function() end })
  return p
end
local p = open()
local by = {}
for _, row in ipairs(p.sliders) do
  assert(not by[row.id], "two sliders are called " .. row.id)
  by[row.id] = row
  assert(row.lo <= row.default and row.default <= row.hi, row.id .. " can't show the number in the code")
  assert(#row.targets > 0, row.id .. " turns nothing")
end

-- every one to both its ends and back
for id, row in pairs(by) do
  local before = {}
  for i, t in ipairs(row.targets) do before[i] = t[1][t[2]] assert(type(before[i]) == "number", id) end
  Panel.set(row, row.lo) Panel.set(row, row.hi)
  local differs = false
  for i, t in ipairs(row.targets) do differs = differs or t[1][t[2]] ~= before[i] end
  assert(differs, id .. " changes nothing")
  Panel.set(row, row.default)
  for i, t in ipairs(row.targets) do assert(t[1][t[2]] == before[i], id .. " doesn't come back") end
end

-- with the mouse
assert(not p:pressed(W - 100, 100, 1), "shut, it leaves the clicks to the game")
p:toggle()
assert(p:width() == 300 and not p:pressed(100, 100, 1), "and those on the picture when open")
p:pressed(W - 200, 34 + 10, 1)
assert(p.groups[1].open, "a click opens a group")
local dive = by["Attacks/dive speed"]
p:pressed(W - 34, 34 + 28 + 30, 1) p:moved(W + 500, 90) p:released()
assert(dive.value == dive.hi and Player.T.diveSpeed == dive.hi, "dragged past its end it stops there")
assert(disk:find("dive speed"), "it is saved")
p:pressed(W - 290, 34 + 28 + 30, 1) assert(Player.T.diveSpeed == dive.hi - dive.step, "the minus takes one step")
p:pressed(W - 150, H - 10, 1) assert(Player.T.diveSpeed == 420, "reset all")
p:pressed(W - 100, H - 10, 1) assert(Player.T.diveSpeed == dive.hi - dive.step, "and undone")
p:pressed(W - 290, H - 10, 1) assert(clip:find("dive speed: 420 %-> 890") and clip:find("libs/player.lua, diveSpeed"), clip)
p:pressed(W - 90, 34 + 28 + 10, 1) assert(Player.T.diveSpeed == 420, "reset one")

-- kept, unless the code changed
Panel.set(dive, 500) Panel.set(by["Bosses/Tock, warning time"], 1.5) p:save()
Panel.set(dive, 420) Panel.set(by["Bosses/Tock, warning time"], 1)
local tell = bosses.tock.T.charge.tell
local q = open()
assert(Player.T.diveSpeed == 500 and math.abs(bosses.tock.T.charge.tell - 1.5 * tell) < 1e-9, "the changes are back in the next run")
for _, row in ipairs(q.sliders) do Panel.set(row, row.default) end
Player.T.diveSpeed = 480
q = open() assert(Player.T.diveSpeed == 480, "a new number in the code counts")
for _, row in ipairs(q.sliders) do Panel.set(row, row.default) end
disk = "Attacks/dive speed\t480\tnan\nbogus\t1\t2\nrubbish" open() assert(Player.T.diveSpeed == 480, "a damaged file does no harm")

-- going places: fights first, in the order of the numbers, without the panes that have no name
local list = {}
q:places()
for _, row in ipairs(q.groups[q.goGroup].rows) do if row.kind == "button" then list[#list + 1] = row.label end end
assert(table.concat(list, "|") == "N   Tock: The Doorkeeper|A2   Second|A10   Tenth|1   hollow", table.concat(list, "|"))

-- time
assert(q:pace() == 1 and not q:due())
q.paused = true assert(q:pace() == 0 and not q:takeStep())
q:step() assert(q:takeStep() and not q:takeStep(), "one step at a time")

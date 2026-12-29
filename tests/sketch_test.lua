-- Sketches, levels of plain shapes made in the level editor (libs/sketch.lua): a new one is a level, screens and boxes of wall go in and out with undo,
-- and what is saved is what was made
local Sketch, Edit, File = require("libs.sketch"), require("libs.leveledit"), require("libs.layoutfile")

local onDisk = {}
love.filesystem.read = function(path) return onDisk[path] end
local layout, text = Sketch.open("cave-1")
assert(layout and layout.sketch and text and #layout.panes == 1)
for _, bad in ipairs({ "", "../x", "a b", "a'b", "-x" }) do assert(not Sketch.open(bad), bad .. " is no name") end
assert(not Sketch.open(nil))
onDisk["maps/hollow/layout.lua"] = "return { panes = {} }"
assert(not Sketch.open("hollow"), "a level with art was opened as a sketch")

local e = Edit.new("cave-1", layout)
local a = layout.panes[1]
assert(select(2, e:changes()) == 0)
local function step(fn) e:begin() local ok, why = fn() e:commit() return ok, why end

-- screens go beside others, and never two in one place or with one name
assert(e:canAdd(1, 0) and e:canAdd(0, -1) and not e:canAdd(0, 0) and not e:canAdd(2, 0) and not e:canAdd(1, 1))
assert(not step(function() return e:addPane(3, 0) end) and #layout.panes == 1)
local b = assert(step(function() return e:addPane(1, 0) end))
local c = assert(step(function() return e:addPane(1, 1) end))
assert(b.id ~= a.id and c.id ~= b.id and e:paneAt(1, 1) == c)
assert(e:undo() and not e:paneAt(1, 1) and #layout.panes == 2 and e:redo() and e:paneAt(1, 1) == c)
assert(not step(function() return e:removePane(a) end), "the screen with the start was taken away")

assert(a.id == "1,1" and b.id == "1,2" and c.id == "2,2", "the screens aren't numbered by row and column")
-- a box of wall over two screens; what stands there is left alone, and a box of nothing takes it along, but not the start
assert(e:place(a, "B", 1, 1, 27 * 32, 300))
step(function() return e:fill(25, 12, 10, 6, "#") end)
assert(Edit.letter(a, 27, 15) == "B" and Edit.letter(a, 26, 12) == "#" and Edit.letter(b, 4, 17) == "#" and Edit.letter(b, 5, 17) == "." and Edit.letter(b, 0, 11) == ".")
for _, def in ipairs(layout.panes) do for _, row in ipairs(def.rows) do assert(#row == 30) end end
local was = table.concat(a.rows)
step(function() return e:fill(0, 0, 60, 20, ".") end)
assert(not table.concat(a.rows):find("[#B]") and table.concat(a.rows):find("P") and not table.concat(b.rows):find("#"))
assert(e:undo() and table.concat(a.rows) == was)
step(function() return e:fill(-5, -5, 3, 3, "#") end) -- where no screen is
assert(table.concat(a.rows) == was)

-- into the file and out of it again
assert(e:place(c, "=", 4, 1, 101, 215))
local function save()
  local changes, n = e:changes()
  text = File.rewrite(text, changes)
  e:markSaved(changes)
  local _, now = File.read(text)
  local count = 0
  for id, def in pairs(now) do
    count = count + 1
    assert(File.same(def, e.byId[id]) and def.gx == e.byId[id].gx and def.gy == e.byId[id].gy, id .. " was not saved as it is")
  end
  assert(count == #layout.panes and select(2, e:changes()) == 0)
  return n
end
assert(save() == 3)
local two = text
assert(step(function() return e:removePane(b) end) and save() == 1 and not text:find('id = "' .. b.id .. '"'))
assert(e:undo() and save() == 1) -- it comes back, after it was saved without
local d = assert(step(function() return e:addPane(-1, 0) end))
assert(d.id ~= b.id and d.id ~= c.id and save() == 1 and #text > #two)
assert(text:find("sketch = true", 1, true) and text:find("just sketch cave-1", 1, true), "the rest of the file was lost")
assert(not pcall(File.rewrite, text, { [d.id] = { rows = d.rows, new = d } }), "a screen was put in twice")
assert(not pcall(File.rewrite, text, { nowhere = false }), "a screen that isn't there was taken out")

-- what there is to find in a sketch: piles of money, taken by walking into them, and false walls. A teasel stays where it is put, in the air
do
  local def = layout.panes[1]
  assert(step(function() return e:place(def, "E", 1, 1, 300, 210) end))
  local t = assert(e:hit(def, 310, 220))
  assert(t.ch == "E" and t.x == 300 and t.y == 210, "the teasel fell to the ground")
  love.filesystem.load = loadfile
  local room = require("libs.room").new("maps/first-level/layout.lua")
  local n, all = Sketch.count(room)
  assert(n == 0 and all > 5)
  local pane = room:findPane("4,3")
  local pile = assert(pane.hoards[1])
  local area = assert(room:areaAt(pane, math.floor(pile.x / 32), math.floor((pile.y - 1) / 32)), "the hidden room isn't hidden")
  assert(not area.found and not Sketch.take(pane, pile.x + 60, pile.y - 28, 26, 28))
  assert(Sketch.take(pane, pile.x - 13, pile.y - 28, 26, 28) and Sketch.count(room) == 1 and not Sketch.take(pane, pile.x - 13, pile.y - 28, 26, 28))
end

-- the first level has its places: the shop, the four bosses, the door with a light on either way round, and it can be seen before both
do
  local room = require("libs.room").new("maps/first-level/layout.lua")
  local bosses, knots, doors, shops, titles = {}, 0, 0, 0, {}
  for _, p in pairs(room.panes) do
    assert(p.id == (p.gy + 2) .. "," .. (p.gx + 1), p.id .. " isn't numbered by its place")
    if p.boss then bosses[p.guardian] = p end
    knots, doors, shops = knots + #p.knotSpots, doors + #p.doors, shops + (p.def.shop and 1 or 0)
  end
  for _, name in ipairs({ "standin", "tock", "latch", "rime" }) do assert(bosses[name] and bosses[name].arena.door, "there is no room for " .. name) end
  assert(bosses.tock.reward and not bosses.latch.reward and not bosses.rime.reward)
  assert(shops == 1 and doors > 0 and knots == room.knots and room.knots == 2, "the locked door can't be opened")
end

-- every screen of the first level says what it is for, and nothing else does
do
  local room = require("libs.room").new("maps/first-level/layout.lua")
  local goals = dofile("maps/first-level/goals.lua")
  local there = {}
  for _, p in pairs(room.panes) do
    there[p.id] = true
    assert(goals[p.id] and #goals[p.id] > 10, p.id .. " has no goal")
  end
  for id in pairs(goals) do assert(there[id], id .. " has a goal but isn't there") end
end

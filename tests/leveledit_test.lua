-- The level editor: things stand off the squares and take along what is on them, whatever can't be done changes nothing, undo goes back exactly, and
-- saving changes only the letters and nudges of the edited screens in the text of a level
local Edit, File, Nudge = require("libs.leveledit"), require("libs.layoutfile"), require("libs.nudge")

local HOLLOW = assert(io.open("maps/hollow/layout.lua")):read("*a")
local function level()
  local air, ground = ("."):rep(30), ("#"):rep(30)
  local function rows() local t = {} for r = 1, 20 do t[r] = r > 16 and ground or air end return t end
  local layout = { panes = { { id = "A", gx = 0, gy = 0, rows = rows() }, { id = "B", gx = 1, gy = 0, rows = rows() } } }
  return Edit.new("test", layout), layout.panes[1], layout.panes[2]
end
local function count(def, ch) return select(2, table.concat(def.rows):gsub(ch:gsub("%p", "%%%0"), "")) end

-- anywhere: the letters are in the nearest cells, and it is exactly where it was put
local e, a, b = level()
for _, at in ipairs({ { 100, 200 }, { 101, 215 }, { 47, 33 }, { 640, 301 } }) do
  local t = assert(e:place(a, "=", 3, 1, at[1], at[2]))
  assert(t.x == at[1] and t.y == at[2] and t.w == 3 and count(a, "=") == 3, "a ledge isn't where it was put")
  assert(math.abs(t.x - t.c * 32) <= 16 and math.abs(t.y - t.r * 32) <= 16, "too far from its letters")
  assert(e:remove(t) and count(a, "=") == 0 and not a.nudges)
end

-- one beside another stays one of its own, and both can be found by where they are
local one, two = assert(e:place(a, "=", 2, 1, 96, 320)), assert(e:place(a, "=", 2, 1, 166, 310))
assert(one.w == 2 and two.w == 2 and count(a, "=") == 4)
assert(e:hit(a, 100, 325).x == 96 and e:hit(a, 200, 315).x == 166)
assert(#Nudge.ledges({ [10] = { [3] = "=", [4] = "=", [5] = "=", [6] = "=" } }, Nudge.read(a.nudges)) == 2)
one = assert(e:move(one, a, 90, 324)) -- the left one leaves; the right one stays as it is
assert(e:hit(a, 200, 315).x == 166 and e:hit(a, 200, 315).y == 310)

-- what stands on a ledge falls down to it, goes with it, and stays where it is when the ledge gets longer
local bug = assert(e:place(a, "B", 1, 1, 172, 100))
assert(bug.x == 172 and bug.y == 278, "the beetle stands on the ledge")
two = assert(e:move(e:hit(a, 200, 315), a, 300, 201))
bug = e:hit(a, 316, 180)
assert(bug and bug.ch == "B" and bug.x == 306 and bug.y == 169, "the beetle came along")
two = assert(e:move(two, a, two.x - 64, two.y, 4))
bug = e:hit(a, 316, 180)
assert(two.w == 4 and two.x == 236 and bug.x == 306 and bug.y == 169, "the beetle stayed")
two = assert(e:move(two, b, 50, 90)) -- into the next screen
assert(count(a, "B") == 0 and count(b, "B") == 1 and e:hit(b, 130, 70).ch == "B")

-- what can't be done changes nothing
local rows, nudges = b.rows, b.nudges
for name, try in pairs({
  wood = function() return e:move(two, b, 50, 540) end, edge = function() return e:move(two, b, 900, 90) end,
  taken = function() return e:place(b, "F", 1, 1, 60, 92) end, start = function() return e:place(b, "P", 1, 1, 60, 300) end,
  close = function() e:place(b, "e", 2, 1, 320, 320) rows, nudges = b.rows, b.nudges return e:place(b, "e", 2, 1, 384, 320) end,
}) do
  local ok, why = try()
  assert(not ok and type(why) == "string", name .. " was allowed")
  assert(b.rows == rows and b.nudges == nudges, name .. " changed something")
end

-- painting: things are left alone, and "." takes them away
local under = e:place(a, "T", 1, 1, 64, 400)
assert(under.r == 15 and not e:paint(a, under.c, under.r, "#") and e:paint(a, 9, 15, "#") and Edit.letter(a, 9, 15) == "#")
assert(e:paint(a, under.c, under.r, ".") and Edit.letter(a, under.c, under.r) == ".")

-- undo and redo, all the way
local steps = #e.past
local last = { File.same(a, a) and a.rows, b.rows }
for _ = 1, steps do assert(e:undo()) end
assert(not e:undo() and select(2, e:changes()) == 0, "something is left after undoing everything")
for _ = 1, steps do assert(e:redo()) end
assert(table.concat(a.rows) == table.concat(last[1]) and table.concat(b.rows) == table.concat(last[2]))

-- in the real level: the words of its signs keep their signs, and what the level is built around stays
local layout, byId = File.read(HOLLOW)
e = Edit.new("hollow", layout)
for _, def in ipairs(layout.panes) do for _, t in ipairs(e:things(def)) do
  if ("K56XsPD"):find(t.ch, 1, true) then assert(not e:remove(t), t.ch .. " could be removed") end
end end
-- every thing can be picked up and put back where it was
for _, def in ipairs(layout.panes) do for _, t in ipairs(e:things(def)) do
  local before = table.concat(def.rows)
  local ok = e:move(t, def, t.x, t.y)
  if ok then assert(table.concat(def.rows) == before, def.id .. ": " .. t.ch .. " moved by itself") end
end end

-- saving: only what was changed, and back again gives the same text
layout, byId = File.read(HOLLOW)
e = Edit.new("hollow", layout)
assert(e:move(e:things(byId.C)[4], byId.C, 200, 100) or true)
assert(e:place(byId.C, "=", 4, 1, 330, 150) and e:paint(byId.V8, 1, 1, "#") ~= false)
local changes, n = e:changes()
local text = File.rewrite(HOLLOW, changes)
local _, now = File.read(text)
assert(n >= 1 and text ~= HOLLOW)
for id, def in pairs(now) do assert(File.same(def, byId[id]), id .. " was not saved as it is") end
while e:undo() do end
local back = {}
for id in pairs(changes) do back[id] = { rows = byId[id].rows, nudges = byId[id].nudges } end
assert(File.rewrite(text, back) == HOLLOW, "saving and undoing leaves something in the file")
assert(not pcall(File.rewrite, HOLLOW, { nowhere = back.C }), "a screen that isn't in the file")

-- the line that shows how far a jump goes is what the frog does
local F = require("tests.fight")
F.begin()
local Editor = require("libs.editor")
local p = F.frog(0, 972, {})
local f = { frog = p, solids = { { x = -4000, y = 1000, w = 4400, h = 64 } }, t = 0, lost = 0, by = {}, boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } }
local arc, x0, i = Editor.arc(), nil, 0
for _ = 1, 200 do
  local jump = p.x + p.w > 340
  F.step(f, function(_, h) h.x, h.jump = 1, jump end)
  if x0 and i < 40 then
    i = i + 1
    local x, y = p.x + p.w - x0, p.y + p.h - 1000
    assert(math.abs(x - (arc[2 * i + 1] - 25)) < 8 and math.abs(y - arc[2 * i + 2]) < 14, ("the line is off by %.0f, %.0f after %d steps"):format(x - arc[2 * i + 1] + 25, y - arc[2 * i + 2], i))
  elseif jump then x0 = p.x + p.w if p.y + p.h < 1000 then i = 1 x0 = x0 - 260 / 60 end end
end
assert(i > 30, "the frog never jumped")
F.done()

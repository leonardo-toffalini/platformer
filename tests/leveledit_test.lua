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

-- walls: a piece ends where the wood gets wider, and what is on it goes along
e, a, b = level()
for r = 10, 15 do for c = 10, 12 do assert(e:paint(a, c, r, "#")) end end -- a wall on the ground
for c = 13, 16 do assert(e:paint(a, c, 10, "#")) end                      -- and a shelf from it
local function shape(p) return p and table.concat({ p.X, p.Y, p.W, p.H }, " ") end
assert(shape(e:piece(a, 11, 13)) == "10 11 3 5" and shape(e:piece(a, 15, 10)) == "13 10 4 1" and shape(e:piece(a, 3, 18)) == "0 16 10 4")
assert(not e:piece(a, 3, 3))
local start = table.concat(a.rows, "\n")
assert(e:place(a, "B", 1, 1, 14 * 32 + 6, 100) and e:place(a, "f", 1, 1, 20 * 32, 400) and e:paint(a, 13, 13, ">"))
local shelf = assert(e:reshape(e:piece(a, 15, 10), 14, 7))
assert(shape(shelf) == "14 7 4 1" and Edit.letter(a, 13, 10) == "." and Edit.letter(a, 17, 7) == "#")
bug = e:hit(a, 15 * 32 + 10, 6 * 32 + 10)
assert(bug and bug.ch == "B" and bug.x == 15 * 32 + 6 and bug.r == 6, "the beetle wasn't taken along by the shelf")
local wall = assert(e:reshape(e:piece(a, 11, 13), 19, 10)) -- over the fern, which it covers
assert(Edit.letter(a, 22, 13) == ">" and Edit.letter(a, 13, 13) == "." and count(a, "f") == 0 and Edit.letter(a, 11, 13) == ".")
assert(e:undo() and count(a, "f") == 1 and Edit.letter(a, 11, 13) == "#" and e:redo())
wall = assert(e:reshape(wall, 19, 10, 5, 6)) -- wider: its thorns stay on its side
assert(Edit.letter(a, 24, 13) == ">" and Edit.letter(a, 23, 13) == "#")
-- raised ground lifts what stands on it; ground taken away lets it fall
local g = assert(e:place(b, "T", 1, 1, 160, 300))
local floorPiece = e:piece(b, 5, 17)
floorPiece = assert(e:reshape(floorPiece, 30, 13, 30, 7))
assert(e:hit(b, 170, 12 * 32 + 9).ch == "T" and Edit.letter(b, 0, 13) == "#")
assert(e:reshape(floorPiece, 30, 18, 30, 2) and e:hit(b, 170, 17 * 32 + 9).ch == "T" and Edit.letter(b, 0, 17) == ".")
assert(not e:reshape(e:piece(b, 5, 18), 30, 18, 0, 0), "a lampwort was left in the air")
-- a box, from one screen into the next, with all that is in it and exactly as it stood
e, a, b = level()
assert(e:place(a, "=", 3, 1, 803, 205) and e:place(a, "B", 1, 1, 840, 100) and e:paint(a, 24, 4, "#") and e:place(a, "F", 1, 1, 890, 70))
local was = table.concat(a.rows, "\n")
local box = { X = 24, Y = 1, W = 5, H = 7 }
box = assert(e:reshape(box, 34, 3))
assert(count(a, "=") == 0 and count(b, "=") == 3 and count(b, "B") == 1 and count(b, "F") == 1 and Edit.letter(b, 4, 6) == "#")
local l = e:hit(b, 810 + 320 - 960, 205 + 64 + 6)
assert(l.ch == "=" and l.x == 803 + 320 - 960 and l.y == 205 + 64)
box = assert(e:reshape(box, 24, 1))
assert(table.concat(a.rows, "\n") == was and count(b, "=") == 0, "back is not where it was")
rows = a.rows
assert(not e:reshape(box, 24, -3) and a.rows == rows, "a box left the level")
assert(e:reshape(box, 24, 1, 0, 0) and count(a, "F") + count(a, "B") + count(a, "=") == 0)
-- in the real level: every piece can go a square and come back, or stays as it is
layout = File.read(HOLLOW)
e = Edit.new("hollow", layout)
local went = 0
for _, def in ipairs(layout.panes) do for r = 0, 19, 3 do for c = 0, 29, 3 do
  local piece = e:piece(def, c, r)
  if piece then
    local n = #e.past
    if e:reshape(piece, piece.X + 1, piece.Y) then went = went + 1 end
    while #e.past > n do e:undo() end
    assert(select(2, e:changes()) == 0)
  end
end end end
assert(went > 100, "hardly any wood of the Hollow can be moved")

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

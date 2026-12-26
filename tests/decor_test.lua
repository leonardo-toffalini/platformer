-- Decor.place puts what the layout asks for where it stands or grows from, and only frames that the sheets have
local Decor = require("libs.decor")
local Looks = require("libs.looks")
local Terrain = require("libs.terrain")

local FRAMES = { flora = 540, shelf = 15, trail = 20, thorns = 27, hanging = 8, bough = 6, gates = 7,
  ["flora-wilds"] = 216, ["shelf-wilds"] = 30, ["trail-wilds"] = 32, ["thorns-wilds"] = 81, ["hanging-wilds"] = 24, ["bough-wilds"] = 18, ["gates-wilds"] = 6 } -- as in tools/spriteGen/build.py
local rows = {}
for r = 1, 20 do rows[r] = ("."):rep(30) end
rows[1] = ("#"):rep(30)
rows[2] = "#....v.......................#"
rows[8] = "#...===.....i...............i#"
rows[10] = "............#................."
rows[15] = "#>..........................<#"
rows[19] = "#.T.^^.f.g.w.m.o.r.k.h.X.....#"
rows[20] = ("#"):rep(30)

local function pane(place)
  local cells = {}
  for r = 0, 19 do cells[r] = {} for c = 0, 29 do cells[r][c] = rows[r + 1]:sub(c + 1, c + 1) end end
  return { gx = 2, gy = 1, place = place, cells = cells, signTexts = {} }
end
local function place(kind)
  local p = pane(kind)
  local d = Decor.place(p, function(c, r) return p.cells[r] and p.cells[r][c] end)
  local by = {}
  for _, list in ipairs({ d.under, d.over }) do for _, it in ipairs(list) do if it.sheet then
    assert(it.frame >= 0 and it.frame + (it.sway and Decor.poses(it.sheet) - 1 or 0) < FRAMES[it.sheet], kind .. ": no frame " .. it.frame .. " in " .. it.sheet)
    by[it.sheet] = by[it.sheet] or {}
    table.insert(by[it.sheet], it)
  end end end
  return by
end

for _, kind in ipairs({ "canopy", "boughs", "trunk", "willows", "heart" }) do
  local by = place(kind)
  assert(#by.thorns == 5, "a bramble for every cell of thorns")
  local shelf = {}
  for i, it in ipairs(by.shelf) do shelf[i] = it.frame % 5 assert(it.y == 7 * 32, "the top of a shelf is where the feet go") end
  assert(shelf[1] == 0 and shelf[2] >= 1 and shelf[2] <= 3 and shelf[3] == 4, "a left end, a middle, a right end")
  local snag, wall = by.bough[1], by.bough[2]
  assert(snag.frame == 1 and snag.y == 8 * 32 - 10, "a snag two cells tall, its top under the fly's feet")
  assert(wall.frame == 3 and wall.flip, "a short bough out of the wall on the right")
end
for _, it in ipairs(place("canopy").thorns) do
  if it.x == 32 and it.y == 14.5 * 32 then assert(it.frame >= 18 and not it.flip) end
  if it.x == 29 * 32 then assert(it.frame >= 18 and it.flip, "thorns on a right wall point left") end
end
assert(#place("trunk").flora == 9 and not place("trunk").trail, "nothing grows by itself in the hollow trunk")
assert(#place("canopy").flora > 9, "moss and shoots elsewhere")
for i = 0, 200 do local k = Decor.lean(i * 40, i * 0.3) assert(k >= 0 and k <= 3 and k % 1 == 0) end
for i = 0, 200 do for push = -0.8, 0.8, 0.4 do
  local k, lean = Decor.pose(i * 40, i * 0.3, push)
  assert(k >= 0 and k <= 14 and k % 1 == 0 and Decor.LEANS[k + 1] == lean and (push == 0 or lean * push > 0), "it gives way to what pushes it")
  assert(math.abs(Decor.LEANS[Decor.pose(i * 40, i * 0.3, push, true) + 1] + lean) < 1e-9, "one that is turned around leans the same way")
end end

-- every look has walls, a background, a tint and art; and every layout only asks for looks there are
for name, look in pairs(Looks) do if type(look) == "table" then
  assert(Terrain.STYLE[name] and Terrain.BACKS[name] and #look.tint == 3, name)
  local by = place(name)
  if look.kit then for _, sheet in ipairs({ "flora", "shelf", "thorns" }) do assert(by[sheet .. "-wilds"] and not by[sheet], name .. " still has the old " .. sheet) end end
end end
for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse" }) do
  local layout = dofile("maps/" .. level .. "/layout.lua")
  for _, def in ipairs(layout.panes) do Looks.of(layout, def) end
end

-- The roots that hold Tock's door (roots in maps/hollow/layout.lua): each ends at its cage and at the door, their freed lights never fly through
-- wood and wait for the frog, and the door stands until the last root has come down
local Root = require("libs.root")
local L = require("tests.walk")("maps/hollow/layout.lua", { up = 3, across = 5 })

local function find(id, letter)
  local p = L.grid[id]
  for r, row in ipairs(p.rows) do local c = row:find(letter, 1, true) if c then return p.gx * 30 + c - 1, p.gy * 20 + r - 1 end end
end
local dx, dy = find("M", "5")
local lx, ly = find("M", "S")
local open = function(x, y) return L.at(x, y) ~= "#" end
local roots = {}
assert(#L.layout.roots == L.layout.knots, "a root for each knot")
for i, def in ipairs(L.layout.roots) do
  local kx, ky = find(def.knot, "6")
  local first, last = def.root[1], def.root[#def.root]
  assert(math.abs(last[1] - kx - 0.5) < 0.1 and math.abs(last[2] - (ky - 0.5)) < 0.3, def.knot .. ": the cage hangs from its root")
  assert(first[1] - dx < 2.5 and first[2] >= dy and first[2] <= dy + 3, def.knot .. ": its root gets to the door")
  local root = Root.new(def, open)
  roots[i] = root
  for s = 0, root.freed.length, 8 do
    local x, y = root.freed:at(s)
    assert(open(math.floor(x / 32), math.floor(y / 32)), ("%s: its lights fly through wood at %.1f, %.1f"):format(def.knot, x / 32, y / 32))
  end
  local stop = root.freed.way[#root.freed.way]
  assert(math.abs(stop.x / 32 - lx) < 3 and math.abs(stop.y / 32 - ly) < 4, "they end at the lantern")
end

local function run(root, seconds, x, y, there)
  for _ = 1, seconds * 60 do root:update(1 / 60) if root.freed:update(1 / 60, x, y, there) then return true end end
end
local door = Root.Door.new(roots)
local a, b = roots[1], roots[2]
assert(a:slack() == 0 and door:shut())
a:cut() door:cutBy(a)
assert(not run(a, 30, 0, 0), "they wait for the frog")
assert(a.freed.s == a.freed.stops[1].at and a:slack() == #a.points)
for _ = 1, 40 do local st = a.freed.stops[a.freed.stop] if run(a, 12, st.x, st.y) then break end end
assert(a.freed.home, "ahead of the frog they get to the lantern")
for _ = 1, 300 do door:update(1 / 60, 0) end
assert(door:shut(), "one root still holds it")
b:cut() door:cutBy(b)
assert(run(b, 12, 0, 0, true), "a frog that came another way finds them there")
for _ = 1, 300 do door:update(1 / 60, nil) door:update(1 / 60, Root.T.near + 50) end
assert(door:shut(), "the last root holds until the frog is there")
local said = {}
for _ = 1, 120 do said[#said + 1] = door:update(1 / 60, 100) end
assert(not door:shut() and door:down() and said[1] == "creaks" and said[2] == "falls")
door:reset() a:reset() b:reset()
assert(door:shut() and a:slack() == 0 and not a.freed.on)

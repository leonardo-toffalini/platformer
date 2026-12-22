-- libs/blade.lua: each one shows itself first, hurts only where it is drawn to, and leaves a way past
package.preload["libs.decor"] = package.preload["libs.decor"] or function() return {} end
package.preload["libs.sound"] = package.preload["libs.sound"] or function() return { play = function(name, pitch) assert(name and pitch) end } end
local Blade = require("libs.blade")
local DT = 1 / 60

local function cells(rows)
  local out = {}
  for r = 0, 19 do
    local row = rows[r] or "#............................#"
    out[r] = {}
    for c = 0, 29 do out[r][c] = row:sub(c + 1, c + 1) end
  end
  return out
end
local FULL = ("#"):rep(30)
local function one(r, row, more)
  local rows = { [0] = FULL, [19] = FULL, [r] = row }
  for k, v in pairs(more or {}) do rows[k] = v end
  local found = Blade.find(cells(rows), false)
  assert(#found == 1)
  return Blade.new(found[1])
end
local function frog(x, feet) return { x = x, y = feet - 28, w = 26, h = 28, vy = 0 } end
local FLOOR = 19 * 32
local far = frog(900, 100)

-- the lash: lies long enough to run through (six cells and the frog at 260 a second), and nothing gets past the blow
local lash = one(18, "#.............H..............#")
lash.t = 0
local runs = 0
while lash.t < 1.1 + 0.5 - DT do lash:update(DT, far) runs = runs + DT end
assert(runs > (192 + 26) / 260 + 0.3, "no time to pass under it")
for _, x in ipairs({ -70, 0, 60 }) do
  local l = one(18, "#.............H..............#")
  l.t = 0
  local p, hit = frog(l.o.x + x - 13, FLOOR - 40), false
  assert(not l:hurts(p), "it hurts before it moves")
  for _ = 1, 110 do l:update(DT, far) hit = hit or l:hurts(p) end
  assert(hit, "the blow missed a frog in its way")
end
assert(not pcall(one, 9, "#.............H..............#"), "a lash in the air must be refused")

-- the reaper sweeps to both sides alike, never into a wall, and hangs clear above who keeps low
local reaper = one(9, "#....j.......................#")
local lo, hi, low = 1e9, -1e9, -1e9
for _ = 1, 600 do
  reaper:update(DT, far)
  local s = reaper:spots()
  for i = 1, #s, 3 do lo, hi, low = math.min(lo, s[i] - 9), math.max(hi, s[i] + 9), math.max(low, s[i + 1] + 9) end
end
assert(lo > 32 and math.abs((lo + hi) / 2 - reaper.o.x) < 3, "it is swinging into the wall")
assert(low <= 10 * 32 + 1, "it hangs lower than its cell")
local r = reaper:reach()
assert(lo >= r.x and hi <= r.x + r.w and low <= r.y + r.h + 1)

-- the stakes: a frog that keeps running is across; one that stops isn't; and they go down again
local function cross(stop)
  local s = one(18, "#............VVV.............#")
  local p, hit = frog(s.o.x - 60, FLOOR), false
  for i = 1, 120 do
    if not (stop and p.x > s.o.x + 30) then p.x = p.x + 260 * DT end
    s:update(DT, p)
    hit = hit or s:hurts(p)
  end
  return hit
end
assert(not cross(false), "running across the stakes must work")
assert(cross(true), "standing on them must not")
local s = one(18, "#............VVV.............#")
s:update(DT, frog(s.o.x + 20, FLOOR))
assert(s.state == "tremble" and not s:bounceBox())
while s.state ~= "stay" do s:update(DT, far) end
assert(s:bounceBox())
for _ = 1, 120 do s:update(DT, far) end
assert(s.state == "wait")

-- the chestnut: waits, warns, lands on a ledge under it, hurts nobody once it has crumbled, and grows again
local nut = one(3, "#.............I..............#", { [12] = "#...........=====............#" })
local p = frog(nut.o.x - 13, 12 * 32)
nut:update(DT, frog(nut.o.x + 60, 12 * 32)) assert(nut.state == "wait")
nut:update(DT, p) assert(nut.state == "shiver")
local hit = false
for _ = 1, 90 do nut:update(DT, p) hit = hit or nut:hurts(p) end
assert(hit and nut.y < 12 * 32)
for _ = 1, 260 do nut:update(DT, far) end
assert(nut.state == "wait" and nut.y == nut.o.y)

-- the teasel: always there, always to be bounced on
local teasel = one(12, "#.............E..............#")
assert(teasel:hurts(frog(teasel.o.x - 13, 13 * 32)) and teasel:bounceBox())

-- the layouts: every blade in them can be built
for _, level in ipairs({ "hollow", "cradlewood", "thorntest" }) do
  for _, pane in ipairs(dofile("maps/" .. level .. "/layout.lua").panes) do
    local rows = {}
    for i, row in ipairs(pane.rows) do rows[i - 1] = row end
    for _, o in ipairs(Blade.find(cells(rows), false, 17 * 32)) do Blade.new(o) end
  end
end

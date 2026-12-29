-- The undergrowth of the first level stands on ground, and hides nothing that matters
local Decor = require("libs.decor")
local Thorns = require("libs.thorns")
local Grove = require("libs.grove")
local FRAMES, CELL = 90, 32 -- as in tools/spriteGen/build.py
local panes, by = dofile("maps/hollow/layout.lua").panes, {}
for _, def in ipairs(panes) do by[def.gx .. "," .. def.gy] = def end
local function around(def)
  return function(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and q.rows[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
end
local behind = 0
for _, def in ipairs(panes) do
  local at = around(def)
  local boss = table.concat(def.rows):find("K") ~= nil
  local g = Grove.new({ gx = def.gx, gy = def.gy, look = def.place, boss = boss }, at)
  behind = behind + #g.behind
  assert(not boss or #g.behind == 0, def.id .. ": a fight needs a clear view")
  for _, it in ipairs(g.behind) do
    assert(it.frame >= 0 and it.frame % 15 == 0 and it.frame + 14 < FRAMES, "no frame " .. it.frame)
    local k, r = Grove.KINDS[it.kind], math.floor(it.y / CELL + 0.5)
    for c = math.floor((it.x - k.half - Grove.DRIFT) / CELL), math.floor((it.x + k.half + Grove.DRIFT) / CELL) do
      local where = ("%s: %s at %d, %d"):format(def.id, it.kind, c, r)
      assert(at(c, r) == "#" and at(c, r - 1) ~= "#", where .. " stands on nothing")
      local ch = at(c, r - 1)
      assert(not Thorns.is(ch) and not ("VHjIESDc67qCX5J"):find(ch, 1, true), where .. " is in the way of " .. ch)
    end
  end
end
assert(behind > 50, ("only %d of them"):format(behind))

-- nothing grows on a secret that isn't found, and later levels have none
local def = by["1,0"]
local none = Grove.new({ gx = 1, gy = 0, look = "canopy" }, around(def), function() return true end)
assert(#none.behind == 0, "it gives a secret away")
assert(#Grove.new({ gx = 1, gy = 0, look = "tops" }, around(def)).behind == 0)

-- it stays behind the eye, and never far
local g, xs, sprite, setColor = Grove.new({ gx = 1, gy = 0, look = "canopy" }, around(def)), {}, Decor.sprite, love.graphics.setColor
love.graphics.setColor = function() end
Decor.sprite = function(_, _, x) xs[#xs + 1] = x end
local function first(ex) xs = {} g:draw(ex) return xs[1] - g.behind[1].x end
assert(first(g.behind[1].x - 480 + 200) == 10 and first(g.behind[1].x - 480) == 0) -- in its place in the middle of the view
for ex = -2000, 2000, 100 do assert(math.abs(first(ex)) <= Grove.DRIFT) end
Decor.sprite, love.graphics.setColor = sprite, setColor
print(("undergrowth: %d plants"):format(behind))

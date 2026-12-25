-- The undergrowth of the first level stands on ground, hides nothing that matters, and is thick on the ground
local Decor = require("libs.decor")
local Thorns = require("libs.thorns")
local Grove = require("libs.grove")
local FRAMES, CELL = 72, 32 -- as in tools/spriteGen/build.py
local panes, by = dofile("maps/hollow/layout.lua").panes, {}
for _, def in ipairs(panes) do by[def.gx .. "," .. def.gy] = def end
local function around(def)
  return function(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and q.rows[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
end
local behind, front = 0, 0
for _, def in ipairs(panes) do
  local at = around(def)
  local boss = table.concat(def.rows):find("K") ~= nil
  local g = Grove.new({ gx = def.gx, gy = def.gy, look = def.place, boss = boss }, at)
  behind, front = behind + #g.behind, front + #g.front
  assert(not boss or #g.behind + #g.front == 0, def.id .. ": a fight needs a clear view")
  for layer, list in pairs({ behind = g.behind, front = g.front }) do for _, it in ipairs(list) do
    assert(it.frame >= 0 and it.frame % 4 == 0 and it.frame + 3 < FRAMES, "no frame " .. it.frame)
    local k, r = Grove.KINDS[it.kind], math.floor((it.y + (Grove.KINDS[it.kind].up or 0)) / CELL + 0.5)
    for c = math.floor((it.x - k.half - Grove.DRIFT) / CELL), math.floor((it.x + k.half + Grove.DRIFT) / CELL) do
      local where = ("%s: %s at %d, %d"):format(def.id, it.kind, c, r)
      if it.kind == "curtain" then assert(at(c, r - 1) == "#" and at(c, r) ~= "#", where .. " hangs from nothing")
      else
        assert(at(c, r) == "#" and at(c, r - 1) ~= "#", where .. " stands on nothing")
        local ch = at(c, r - 1)
        assert(not Thorns.is(ch) and not ("VHjIESDc67qCX5J"):find(ch, 1, true), where .. " is in the way of " .. ch)
        if layer == "front" then assert(at(c, r + 1) == "#" and not ("lsSeubpMnN"):find(ch, 1, true), where .. " is in front of " .. ch) end
      end
    end
  end end
end
assert(behind > 150 and front > 50, ("only %d behind and %d in front"):format(behind, front))

-- nothing grows on a secret that isn't found, and later levels have none
local def = by["1,0"]
local none = Grove.new({ gx = 1, gy = 0, look = "canopy" }, around(def), function() return true end)
assert(#none.behind + #none.front == 0, "it gives a secret away")
assert(#Grove.new({ gx = 1, gy = 0, look = "tops" }, around(def)).behind == 0)

-- each layer drifts its own way, and never far
local g, xs, sprite, setColor = Grove.new({ gx = 1, gy = 0, look = "canopy" }, around(def)), {}, Decor.sprite, love.graphics.setColor
love.graphics.setColor = function() end
Decor.sprite = function(_, _, x) xs[#xs + 1] = x end
local function first(layer, ex) xs = {} g:draw(layer, ex) return xs[1] - g[layer][1].x end
assert(first("behind", 300) > 0 and first("front", 300) < 0 and first("behind", 0) == 0)
for ex = -2000, 2000, 100 do for _, layer in ipairs({ "behind", "front" }) do assert(math.abs(first(layer, ex)) <= Grove.DRIFT) end end
Decor.sprite, love.graphics.setColor = sprite, setColor
print(("undergrowth: %d behind, %d in front"):format(behind, front))

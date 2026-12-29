-- What covers the inside of the walls covers nothing else, wherever it slides, and leaves no large bare place
local Thicket = require("libs.thicket")
local CELL = 32
local panes, by = dofile("maps/hollow/layout.lua").panes, {}
for _, def in ipairs(panes) do by[def.gx .. "," .. def.gy] = def end
local function around(def)
  return function(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and q.rows[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
end
local function plan(def, ...) return Thicket.plan({ gx = def.gx, gy = def.gy, look = def.place }, around(def), ...) end

local count, sum, size = {}, {}, {}
local bare, deep = 0, 0
for _, def in ipairs(panes) do
  local at, out = around(def), plan(def)
  for _, layer in ipairs(Thicket.ORDER) do for _, v in ipairs(out[layer]) do
    assert(v[1] >= 0 and v[1] < 18, "no frame " .. v[1])
    count[layer], sum[layer], size[layer] = (count[layer] or 0) + 1, (sum[layer] or 0) + v[8] * Thicket.LAYERS[layer].bright, (size[layer] or 0) + v[5]
    for r = math.floor(v[12] / CELL), math.floor(v[13] / CELL) do for c = math.floor(v[10] / CELL), math.floor(v[11] / CELL) do
      assert(at(c, r) == "#", ("%s: a piece of layer %s can cover %d, %d"):format(def.id, layer, c, r))
    end end
  end end
  -- the middle of thick wood has something over it
  for r = 4, 15 do for c = 6, 23 do
    local thick = true
    for y = -4, 4 do for x = -6, 6 do thick = thick and at(c + x, r + y) == "#" end end
    if thick then
      local x, y, covered = (c + 0.5) * CELL, (r + 0.5) * CELL, false
      for _, layer in ipairs(Thicket.ORDER) do for _, v in ipairs(out[layer]) do covered = covered or x > v[10] and x < v[11] and y > v[12] and y < v[13] end end
      deep, bare = deep + 1, bare + (covered and 0 or 1)
    end
  end end
end
local function mean(t, layer) return t[layer] / count[layer] end
for i, layer in ipairs(Thicket.ORDER) do
  local last = Thicket.ORDER[i - 1]
  assert(not last or mean(sum, layer) < mean(sum, last) and mean(size, layer) > mean(size, last), layer .. " has to be darker and larger than " .. tostring(last))
  assert(count[layer] > 100, "hardly any in layer " .. layer)
end
assert(deep > 200 and bare < deep * 0.02, ("%d of %d places deep in the wood are bare"):format(bare, deep))

-- none over a secret or what has to stay in sight; later levels have none
for _, list in pairs(plan(by["1,0"], function() return {} end)) do assert(#list == 0, "it gives a secret away") end
local out = plan(by["1,0"], nil, function() return true end)
for _, layer in ipairs(Thicket.ORDER) do assert(#out[layer] == 0) end
for _, list in pairs(Thicket.plan({ gx = 1, gy = 0, look = "tops" }, around(by["1,0"]))) do assert(#list == 0) end
print(("thicket: %d, %d and %d pieces"):format(count.deep, count.mid, count.close))

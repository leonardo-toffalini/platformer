-- The moss of the first level is thick, darker the nearer it is, and leaves in sight what hurts and what is secret
local Moss = require("libs.moss")
local Thorns = require("libs.thorns")
local CELL = 32
local panes, by = dofile("maps/hollow/layout.lua").panes, {}
for _, def in ipairs(panes) do by[def.gx .. "," .. def.gy] = def end
local function around(def)
  return function(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and q.rows[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
end
local function plan(def, ...) return Moss.plan({ gx = def.gx, gy = def.gy, look = def.place, boss = table.concat(def.rows):find("K") ~= nil }, around(def), ...) end

local sum, count = {}, {}
for _, def in ipairs(panes) do
  local at = around(def)
  for layer, list in pairs(plan(def)) do
    for _, v in ipairs(list) do
      assert(v[1] >= 0 and v[1] < 24, "no frame " .. v[1])
      sum[layer], count[layer] = (sum[layer] or 0) + (v[6] + v[7] + v[8]) / 3, (count[layer] or 0) + 1
      if layer == "ground" or layer == "near" then
        local c, r = math.floor(v[2] / CELL), math.floor(v[3] / CELL)
        if layer == "near" then for q = c - 2, c + 2 do assert(at(q, r) == "#", ("%s: a dark swell can cover %d, %d"):format(def.id, q, r)) end end
        assert(not Thorns.is(at(c, r)), ("%s: %s moss on thorns at %d, %d"):format(def.id, layer, c, r))
      end
    end
  end
end
local function light(layer) return sum[layer] / count[layer] end
assert(light("haze") > light("far") and light("far") > light("mid") and light("mid") > light("near"), "nearer has to be darker")
assert(count.ground > 10000, "only " .. count.ground .. " pieces on the ground")

-- what grows over a secret is in a list of its own; what has to stay in sight is left free; work done in bits comes to the same
local def, area = by["1,0"], {}
local out = plan(def, function(c, r) return r > 10 and c < 6 and area or nil end)
assert(out[area] and #out[area] > 0, "the secret has no cover")
assert(#plan(def, nil, function() return true end).ground == 0)
for _, v in ipairs(Moss.plan({ gx = -1, gy = 2, look = "trunk" }, around(by["-1,2"]), function() return area end).near) do
  assert(around(by["-1,2"])(math.floor(v[2] / CELL), math.floor(v[3] / CELL)) == "#", "a dark swell would stay before a secret that is found")
end
local rests = 0
assert(#plan(def, nil, nil, function() rests = rests + 1 end).ground == #plan(def).ground and rests > 100)
for _, list in pairs(Moss.plan({ gx = 1, gy = 0, look = "tops" }, around(def))) do assert(#list == 0, "later levels have none") end
print(("moss: %d pieces on the ground, %d behind"):format(count.ground, count.haze + count.far + count.mid))

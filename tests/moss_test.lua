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
      if layer == "ground" then
        local c, r = math.floor(v[2] / CELL), math.floor(v[3] / CELL)
        assert(not Thorns.is(at(c, r)), ("%s: %s moss on thorns at %d, %d"):format(def.id, layer, c, r))
      end
    end
  end
end
local function light(layer) return sum[layer] / count[layer] end
assert(light("haze") > light("far") and light("far") > light("mid"), "nearer has to be darker")
assert(count.ground > 10000, "only " .. count.ground .. " pieces on the ground")

-- what grows over a secret is in a list of its own; what has to stay in sight is left free; work done in bits comes to the same
local def, area = by["1,0"], {}
local out = plan(def, function(c, r) return r > 10 and c < 6 and area or nil end)
assert(out[area] and #out[area] > 0, "the secret has no cover")
assert(#plan(def, nil, function() return true end).ground == 0)
local rests = 0
assert(#plan(def, nil, nil, function() rests = rests + 1 end).ground == #plan(def).ground and rests > 100)
for _, list in pairs(Moss.plan({ gx = 1, gy = 0, look = "tops" }, around(def))) do assert(#list == 0, "later levels have none") end
print(("moss: %d pieces on the ground, %d behind"):format(count.ground, count.haze + count.far + count.mid))

-- the further a layer is, the more fog lies before it and the longer it stays behind the eye
local L, last = Moss.LAYERS, nil
for _, name in ipairs({ "haze", "trunks", "far", "branches", "mid" }) do
  local l = L[name]
  assert(not last or l.fog < last.fog and l.lag < last.lag and l.drift < last.drift and l.rise < last.rise, name .. " has to look nearer than the one behind it")
  last = l
end
-- how far into the wood a place is: nothing at the air, more further in
local Air = require("libs.air")
local d = Air.depths(function(c, r) return r >= 10 end, function() end)
assert(d[20][30] == 0 and d[21][30] == 16 and d[24][30] == 64 and d[10][30] == 0, "the black starts in the wrong place")

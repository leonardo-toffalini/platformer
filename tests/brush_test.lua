-- What grows close around the frog hides nothing that matters, is darker the nearer it is, and is of many kinds
local Brush = require("libs.brush")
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
local function plan(def, ...) return Brush.plan({ gx = def.gx, gy = def.gy, look = def.place, boss = table.concat(def.rows):find("K") ~= nil }, around(def), ...) end

local sum, count, kinds, tall = {}, {}, {}, 0
for _, def in ipairs(panes) do
  local at = around(def)
  for layer, list in pairs(plan(def)) do
    local drift = Brush.LAYERS[layer].drift
    for _, v in ipairs(list) do
      local k, x, y, s = Brush.KINDS[v[10]], v[2], v[3], v[5] * (layer == "near" and 0.85 or 1)
      assert(v[1] >= 0 and v[1] < 30, "no frame " .. v[1])
      sum[layer], count[layer] = (sum[layer] or 0) + (v[6] + v[7] + v[8]) / 3, (count[layer] or 0) + 1
      if layer == "front" then
        kinds[v[10]] = true
        local r = math.floor((y - k.high * s) / CELL) -- the row its top is in
        for c = math.floor((x - k.half * s - drift) / CELL), math.floor((x + k.half * s + drift) / CELL) do
          for q = r, math.floor(y / CELL) - 1 do
            local ch = at(c, q)
            assert(not Thorns.is(ch) and not ("lszSeubpMnNVHjIEDc67qCX5J="):find(ch, 1, true), ("%s: a %s in front of %s at %d, %d"):format(def.id, v[10], ch, c, q))
          end
        end
        if at(math.floor(x / CELL), math.floor((y - k.high * s + 16) / CELL)) ~= "#" then tall = tall + 1 assert(v[10] == "sprig", def.id .. ": only a sprig may reach over the frog's feet, not a " .. v[10]) end
      elseif layer == "lower" or layer == "near" then -- only wood behind it, wherever it drifts
        local top, foot = y - k.high * s, y
        if k.way == Brush.KINDS.vine.way then top, foot = y, y + k.high * s end
        for r = math.max(0, math.floor(top / CELL)), math.min(19, math.floor(foot / CELL)) do
          for c = math.max(-5, math.floor((x - k.half * s - drift) / CELL)), math.min(34, math.floor((x + k.half * s + drift) / CELL)) do
            local open = layer == "near" and top > 0 and k.way == Brush.KINDS.vine.way -- what hangs into a room: over no ground or shelf, and nothing that hurts
            local ch = at(c, r)
            assert(ch == "#" or open and ch ~= "=" and not Thorns.is(ch) and at(c, r + 1) ~= "=" and at(c, r + 1) ~= "#", ("%s: a %s of layer %s can hide %d, %d"):format(def.id, v[10], layer, c, r))
          end
        end
      end
    end
  end
end
local function light(layer) return sum[layer] / count[layer] end
assert(light("front") > light("lower") and light("lower") > light("near"), "nearer has to be darker")
for layer in pairs(Brush.LAYERS) do assert((count[layer] or 0) > (layer == "near" and 8 or 100), "hardly anything in layer " .. layer) end
local n = 0
for _ in pairs(kinds) do n = n + 1 end
assert(n >= 8, "only " .. n .. " kinds in front")
assert(tall < count.front / 4, "too much reaches over the frog's feet")

-- nothing grows on or before a secret, nor over what has to stay in sight, and later levels have none
for _, list in pairs(plan(by["1,0"], function() return {} end)) do assert(#list == 0, "it gives a secret away") end
local out = plan(by["1,0"], nil, function() return true end)
assert(#out.front == 0 and #out.lower == 0)
for _, list in pairs(Brush.plan({ gx = 1, gy = 0, look = "tops" }, around(by["1,0"]))) do assert(#list == 0) end
print(("brush: %d behind, %d at the feet, %d in the frame"):format(count.back + count.low, count.front, count.lower + count.near))

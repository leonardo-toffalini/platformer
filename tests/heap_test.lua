-- The heap the first level is made of covers its wood and nothing else that matters; what slides before it stays over the wood
local Heap = require("libs.heap")
local Sheet = require("libs.heapsheet")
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
local function plan(def, ...) return Heap.plan({ gx = def.gx, gy = def.gy, look = def.place, boss = table.concat(def.rows):find("K") ~= nil }, around(def), ...) end
local function box(v) -- left, right, top, bottom of a piece
  local f = (Sheet.heap[v[1]] or Sheet.front[v[1]])[v[2]]
  local s, t = math.abs(v[5]), v[6]
  return v[3] - f[5] * s, v[3] + (f[3] - f[5]) * s, v[4] - f[6] * t, v[4] + (f[4] - f[6]) * t
end

local count, deep, bare, twins, most = {}, 0, 0, 0, 0
for _, def in ipairs(panes) do
  local at, out = around(def), plan(def)
  for layer, list in pairs(out) do
    count[layer] = (count[layer] or 0) + #list
    for _, v in ipairs(list) do assert((Sheet.heap[v[1]] or Sheet.front[v[1]] or {})[v[2]], "no piece " .. tostring(v[1]) .. " " .. tostring(v[2])) end
  end
  -- what is before the frog covers nothing but wood: here at the middle of each piece, a third of the way to its edges
  for _, layer in ipairs({ "lip", "lip2" }) do for _, v in ipairs(out[layer]) do
    local a, b, t, d = box(v)
    for _, x in ipairs({ a + (b - a) / 3, b - (b - a) / 3 }) do for _, y in ipairs({ t + (d - t) / 3, d - (d - t) / 3 }) do
      local c, r = math.floor(x / CELL), math.floor(y / CELL)
      if r < 20 then assert(at(c, r) == "#", ("%s: %s covers %d, %d"):format(def.id, layer, c, r)) end
    end end
  end end
  -- the same piece doesn't come again and again
  local same = {}
  for i, v in ipairs(out.ground) do
    local k = v[1] .. v[2]
    same[k] = same[k] or {}
    for _, w in ipairs(same[k]) do if math.abs(w[3] - v[3]) < 260 and math.abs(w[4] - v[4]) < 200 then twins = twins + 1 break end end
    table.insert(same[k], v)
    most = math.max(most, #same[k])
  end
  assert(#out.black <= 8 and #out.close <= 10, def.id .. " is full of black shapes")
  -- no dark wall: the inside of the wood lies under the heap
  for r = 3, 16 do for c = 3, 26 do
    local thick = true
    for y = -3, 3 do for x = -3, 3 do thick = thick and at(c + x, r + y) == "#" end end
    if thick then
      local x, y, covered = (c + 0.5) * CELL, (r + 0.5) * CELL, false
      for _, layer in ipairs({ "ground", "lip", "lip2" }) do for _, v in ipairs(out[layer]) do
        local a, b, t, d = box(v)
        covered = covered or x > a and x < b and y > t and y < d
      end end
      deep, bare = deep + 1, bare + (covered and 0 or 1)
    end
  end end
end
assert(deep > 500 and bare < deep * 0.01, ("%d of %d places in the wood are bare"):format(bare, deep))
assert(twins < count.ground * 0.08 and most <= 14, ("%d of %d pieces have a twin close by, one is in a pane %d times"):format(twins, count.ground, most))
assert(count.back > 500 and count.near > 500 and count.black > 10, "a layer is almost empty")

-- what lies over a secret is in a list of its own; what has to stay in sight is left free; work done in bits comes to the same; later levels have none
local def, area = by["1,0"], {}
local out = plan(def, function(c, r) return r > 10 and c < 6 and area or nil end)
assert(out[area] and #out[area] > 0, "the secret has no cover")
local free = plan(def, nil, function() return true end)
for _, layer in ipairs({ "ground", "lip", "lip2", "black", "close" }) do assert(#free[layer] == 0, layer .. " covers what has to be seen") end
local rests = 0
assert(#plan(def, nil, nil, function() rests = rests + 1 end).ground == #plan(def).ground and rests > 100)
assert(not Heap.has("tops"))
for _, list in pairs(Heap.plan({ gx = 1, gy = 0, look = "tops" }, around(def))) do assert(#list == 0) end

-- the further from the frog, before it or behind, the faster or slower it goes by, and the paler or darker it is
local L = Heap.LAYERS
assert(L.back.lag > L.near.lag and L.near.lag > 0 and L.back.fog > L.near.fog and L.lip.lag > L.lip2.lag and L.lip2.lag > L.black.lag and L.black.lag > L.close.lag and L.lip.c > L.lip2.c)
print(("heap: %d pieces, %d behind, %d before"):format(count.ground, count.back + count.near, count.lip + count.lip2 + count.black + count.close))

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

local count, sum, size, roots = {}, {}, {}, 0
local bare, deep, clearings = 0, 0, 0
for _, def in ipairs(panes) do
  local at, out = around(def), plan(def)
  local function wood(x, y) return at(math.floor(x / CELL), math.floor(y / CELL)) == "#" end
  clearings = clearings + #out.light
  for _, layer in ipairs(Thicket.ORDER) do
    local l = Thicket.LAYERS[layer]
    for _, v in ipairs(out[layer].plants) do
      assert(v[1] >= 0 and v[1] < 18, "no frame " .. v[1])
      count[layer], sum[layer], size[layer] = (count[layer] or 0) + 1, (sum[layer] or 0) + v[8] * l.bright, (size[layer] or 0) + v[5]
      local ux, uy = math.cos(v[12]), math.sin(v[12])
      for _, q in ipairs({ { 0, 0 }, { 0, 1 }, { 0.6, 0.8 }, { -0.6, 0.8 }, { 0.9, 0.4 }, { -0.9, 0.4 } }) do for _, slid in ipairs({ -l.drift, 0, l.drift }) do
        local x, y = v[2] + ux * v[11] * q[2] - uy * v[10] * q[1] + slid, v[3] + uy * v[11] * q[2] + ux * v[10] * q[1]
        assert(wood(x, y), ("%s: a plant of layer %s can cover %d, %d"):format(def.id, layer, x / CELL, y / CELL))
      end end
    end
    for _, v in ipairs(out[layer].roots) do
      roots = roots + 1
      for _, d in ipairs({ { -l.drift - v[3], 0 }, { l.drift + v[3], 0 }, { 0, v[3] + l.rise }, { 0, -v[3] - l.rise } }) do
        assert(wood(v[1] + d[1], v[2] + d[2]), ("%s: a root of layer %s can cover the open at %d, %d"):format(def.id, layer, v[1] / CELL, v[2] / CELL))
      end
    end
  end
  -- the middle of thick wood is under the mass
  for r = 4, 15 do for c = 6, 23 do
    local thick = true
    for y = -4, 4 do for x = -6, 6 do thick = thick and at(c + x, r + y) == "#" end end
    if thick then deep, bare = deep + 1, bare + (out.deep.field[2 * r + 1][2 * c + 1] > 7 and 0 or 1) end
  end end
end
local function mean(t, layer) return t[layer] / count[layer] end
for i, layer in ipairs(Thicket.ORDER) do
  local last = Thicket.ORDER[i - 1]
  assert(not last or mean(sum, layer) < mean(sum, last) and mean(size, layer) > mean(size, last), layer .. " has to be darker and larger than " .. tostring(last))
  assert(count[layer] > 30, "hardly any in layer " .. layer)
end
assert(deep > 200 and bare == 0, ("%d of %d places deep in the wood are bare"):format(bare, deep))
assert(clearings > 20, "only " .. clearings .. " clearings")

-- two panes agree on what lies along their seam
local seams = 0
for _, def in ipairs(panes) do
  local next = by[(def.gx + 1) .. "," .. def.gy]
  if next then
    local a, b = plan(def), plan(next)
    for _, layer in ipairs(Thicket.ORDER) do for r = 0, 40 do
      local u, v = a[layer].field[r][60], b[layer].field[r][0]
      if math.max(u, v) > -7 then seams = seams + 1 assert(math.abs(u - v) < 1 or u > 7 and v > 7, ("%s and %s: layer %s breaks off at %d (%.1f, %.1f)"):format(def.id, next.id, layer, r, u, v)) end
    end end
  end
end
assert(seams > 100)

-- none over a secret or what has to stay in sight; later levels have none
local function empty(out, why)
  assert(#out.light == 0, why)
  for _, layer in ipairs(Thicket.ORDER) do assert(#out[layer].plants == 0 and #out[layer].roots == 0, why) end
end
empty(plan(by["1,0"], function() return {} end), "it gives a secret away")
empty(plan(by["1,0"], nil, function() return true end), "it covers what has to stay in sight")
empty(Thicket.plan({ gx = 1, gy = 0, look = "tops" }, around(by["1,0"])), "later levels have none")
print(("thicket: %d, %d and %d plants, %d pieces of root, %d clearings"):format(count.deep, count.mid, count.close, roots, clearings))

-- The scenery of the new first level follows from its rows alone: change them and it changes, over the edges of a screen too. What is before the frog hides
-- nothing one has to see
local Underwood = require("libs.underwood")
local Sheet = require("libs.underwoodsheet")
local CELL = 32
local layout = dofile("maps/first-level/layout.lua")
assert(Underwood.dresses(layout) and not Underwood.dresses({ panes = layout.panes }) and not Underwood.dresses({ sketch = true, panes = { 1 } }))
local by, top, bottom = {}, 99, -99
for _, def in ipairs(layout.panes) do by[def.gx .. "," .. def.gy] = def top, bottom = math.min(top, def.gy), math.max(bottom, def.gy) end
local function around(def, rows)
  return function(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and (rows and rows[q] or q.rows)[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
end
local function plan(def, rows, ...)
  return Underwood.plan({ gx = def.gx, gy = def.gy, look = Underwood.lookOf(def, top, bottom), boss = def.boss, shop = def.shop }, around(def, rows), ...)
end
local function text(out)
  local t = {}
  for _, l in ipairs({ "far", "back", "near", "ground", "lip", "lip2", "black", "close" }) do for _, v in ipairs(out[l]) do t[#t + 1] = table.concat({ l, v[1], v[2], math.floor(v[3]), math.floor(v[4]) }, " ") end end
  return table.concat(t, "\n")
end
local function box(v)
  local f = (Sheet.heap[v[1]] or Sheet.front[v[1]])[v[2]]
  local s, t = math.abs(v[5]), v[6]
  return v[3] - f[5] * s, v[3] + (f[3] - f[5]) * s, v[4] - f[6] * t, v[4] + (f[4] - f[6]) * t
end

local count = {}
for _, def in ipairs(layout.panes) do
  local at, out = around(def), plan(def)
  for layer, list in pairs(out) do count[layer] = (count[layer] or 0) + #list end
  for _, layer in ipairs({ "lip", "lip2", "black", "close" }) do for _, v in ipairs(out[layer]) do
    local a, b, t, d = box(v)
    for _, x in ipairs({ a + (b - a) / 3, b - (b - a) / 3 }) do for _, y in ipairs({ t + (d - t) / 3, d - (d - t) / 3 }) do
      local ch = at(math.floor(x / CELL), math.floor(y / CELL))
      if y < 640 then assert(ch == "#" or (layer == "black" or layer == "close") and ch == ".", ("%s: %s covers %q"):format(def.id, layer, ch)) end
    end end
  end end
end
for _, l in ipairs({ "far", "back", "near", "ground", "lip", "lip2" }) do assert(count[l] > 400, l .. " is almost empty: " .. count[l]) end
assert(count.black > 10 and count.close > 10, "hardly anything black before the eye")

-- a block put into the air at the right edge of the start: it is dressed, and so is what it does to the screen beside it; the same rows, the same scenery
local def, beside = by["0,0"], by["1,0"]
local rows = {}
for r, row in ipairs(def.rows) do rows[r] = r >= 6 and r <= 10 and row:sub(1, 20) .. ("#"):rep(10) or row end
for i, r in ipairs(rows) do assert(#r == 30, i) end
local edited = { [def] = rows }
assert(text(plan(def)) == text(plan(def)) and text(plan(def)) ~= text(plan(def, edited)))
assert(text(plan(beside)) ~= text(plan(beside, edited)), "the screen beside doesn't notice")

-- under a secret the ground is there once it is found
local area = {}
local out = plan(def, nil, function(c, r) return r > 10 and c < 6 and area or nil end)
assert(#out[area] > 0 and #out.ground == #plan(def).ground)
-- the further a layer is from the frog, to the back or to the front, the dimmer it is (and by its lag the more out of focus): here for moss of a middling green
for _, order in ipairs({ { "ground", "near", "back", "far" }, { "ground", "lip", "lip2" } }) do for look, of in pairs(Underwood.OF) do
  local last, lag = 9, -1
  for _, name in ipairs(order) do
    local l = Underwood.LAYERS[name]
    local light = 0.4 * l.c * (1 - (l.fog or 0)) + (l.fog or 0) * of.fog[2] * (l.dim or 0)
    assert(light < last * 0.93 and math.abs(l.lag or 0) > lag, ("%s: %s is not dimmer than what is closer to the frog"):format(look, name))
    last, lag = light, math.abs(l.lag or 0)
  end
end end
print(("underwood: %d pieces, %d behind, %d before"):format(count.ground, count.far + count.back + count.near, count.lip + count.lip2 + count.black + count.close))

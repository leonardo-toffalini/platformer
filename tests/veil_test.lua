-- what passes before the eye has thick wood behind it, none of it in a fight, and is there in the first level
local Veil = require("libs.veil")
local Terrain = require("libs.terrain")
local Thorns = require("libs.thorns")
local all, fronts = 0, { hang = 0, stand = 0, trunk = 0 }
for _, def in ipairs(dofile("maps/hollow/layout.lua").panes) do
  local cells, boss = {}, false
  for r = 0, 19 do cells[r] = {} for c = 0, 29 do cells[r][c] = def.rows[r + 1]:sub(c + 1, c + 1) boss = boss or cells[r][c] == "K" end end
  local list = Veil.new({ cells = cells, look = def.place, gx = def.gx, gy = def.gy, boss = boss })
  assert(not boss or #list == 0, def.id)
  all = all + #list
  for _, v in ipairs(list) do if v.front then -- the black ones only have to leave what hurts in sight, wherever they drift
    fronts[v.kind] = fronts[v.kind] + 1
    local half, r0, r1 = v.row.half, v.kind == "stand" and v.y / 32 - 4 or 0, v.kind == "hang" and 7 or 19
    for r = r0, r1 do for q = math.floor((v.lo - half) / 32), math.ceil((v.hi + half) / 32) - 1 do
      assert(not Thorns.is(cells[r][q]) and not ("=HIjVE"):find(cells[r][q], 1, true), def.id .. ": something black over " .. cells[r][q])
    end end
  else
    for q = math.floor(v.x / 32) - 3, math.floor(v.x / 32) + 3 do assert(cells[v.up == 1 and 2 or 17][q] == "#", def.id .. ": nothing behind it") end
  end end
end
-- none is left of one that has drifted to the end of its wood, where there may be thorns
local Decor, drawn = require("libs.decor"), nil
local sprite, g = Decor.sprite, love.graphics
local setColor = g.setColor
local a = 1
g.setColor = function(_, _, _, k) a = k or 1 end
Decor.sprite = function(_, _, x) drawn[#drawn + 1] = { x, a } end
local wood = {}
for r = 0, 19 do wood[r] = {} for c = 0, 29 do wood[r][c] = c > 2 and c < 27 and "#" or "^" end end
local v, some = Veil.new({ cells = wood, look = "boughs", gx = 3, gy = 1 }), 0
for ex = -960, 960, 40 do
  drawn = {}
  v:draw(ex, 0, -999, -999, 0)
  some = some + #drawn
  for _, d in ipairs(drawn) do if d[2] > 0 then assert(d[1] - 90 >= 3 * 32 and d[1] + 90 <= 27 * 32, "over the thorns at " .. d[1]) end end
end
assert(some > 20, "hardly any left")
g.setColor, Decor.sprite = setColor, sprite

assert(all > 20, "only " .. all)
for kind, n in pairs(fronts) do assert(n > 15, "only " .. n .. " of " .. kind) end

-- a depth goes on from pane to pane: where the view shows both sides of an edge, both show the same place in it
local D = Terrain.DEPTHS
local last
for _, n in ipairs(Terrain.ORDER) do
  local a, b = Terrain.depth(n, 50 * 480, 50 * 320), Terrain.depth(n, 51 * 480, 50 * 320)
  local eye = 0.4 * 480
  local inA, inB = a.wx + 480 - D[n] * eye, b.wx - D[n] * (eye - 480)
  assert(math.abs(inA - inB) <= 1, "depth " .. n .. " breaks at the edge")
  assert(not last or D[n] < last, "the nearer lags less")
  last = D[n]
end

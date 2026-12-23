-- what passes before the eye has thick wood behind it, none of it in a fight, and is there in the first level
local Veil = require("libs.veil")
local Terrain = require("libs.terrain")
local all = 0
for _, def in ipairs(dofile("maps/hollow/layout.lua").panes) do
  local cells, boss = {}, false
  for r = 0, 19 do cells[r] = {} for c = 0, 29 do cells[r][c] = def.rows[r + 1]:sub(c + 1, c + 1) boss = boss or cells[r][c] == "K" end end
  local list = Veil.new({ cells = cells, look = def.place, gx = def.gx, gy = def.gy, boss = boss })
  assert(not boss or #list == 0, def.id)
  all = all + #list
  for _, v in ipairs(list) do
    for q = math.floor(v.x / 32) - 3, math.floor(v.x / 32) + 3 do assert(cells[v.up == 1 and 2 or 17][q] == "#", def.id .. ": nothing behind it") end
  end
end
assert(all > 20, "only " .. all)

-- a depth goes on from pane to pane: where the view shows both sides of an edge, both show the same place in it
local D = Terrain.DEPTHS
for n = 1, #D do
  local a, b = Terrain.depth(n, 50 * 480, 50 * 320), Terrain.depth(n, 51 * 480, 50 * 320)
  local eye = 0.4 * 480
  local inA, inB = a.wx + 480 - D[n] * eye, b.wx - D[n] * (eye - 480)
  assert(math.abs(inA - inB) <= 1, "depth " .. n .. " breaks at the edge")
  assert(n == 1 or D[n] < D[n - 1], "the nearer lags less")
end

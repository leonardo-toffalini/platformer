-- what passes before the eye has thick wood behind it, none of it in a fight, and is there in the first level
local Veil = require("libs.veil")
local Terrain = require("libs.terrain")
local Thorns = require("libs.thorns")
local Spans = { veil = require("sprites.places.veil-spans"), front = require("sprites.places.front-spans") }
local all, fronts, layers = 0, { hang = 0, stand = 0 }, { 0, 0, 0 }
local panes = dofile("maps/hollow/layout.lua").panes
local by = {}
for _, def in ipairs(panes) do by[def.gx .. "," .. def.gy] = def end
local shown = {} -- everything drawn, with its frame
local Decor, g = require("libs.decor"), love.graphics
local sprite, setColor = Decor.sprite, g.setColor
g.setColor = function() end
Decor.sprite = function(name, frame, x, y) shown[#shown + 1] = { name, frame, x, y } end
for _, def in ipairs(panes) do
  local function at(c, r)
    local q = by[def.gx + math.floor(c / 30) .. "," .. def.gy + math.floor(r / 20)]
    return q and q.rows[r % 20 + 1]:sub(c % 30 + 1, c % 30 + 1) or "#"
  end
  local cells, boss = {}, false
  for r = 0, 19 do cells[r] = {} for c = 0, 29 do cells[r][c] = at(c, r) boss = boss or cells[r][c] == "K" end end
  local list = Veil.new({ cells = cells, look = def.place, gx = def.gx, gy = def.gy, boss = boss }, at)
  assert(not boss or #list == 0, def.id)
  all = all + #list
  for _, v in ipairs(list) do if v.front then fronts[v.kind] = fronts[v.kind] + 1 layers[v.layer] = layers[v.layer] + 1 end end
  -- wherever the view is, nothing that hurts or is to be landed on is behind one
  for ey = -600, 600, 75 do for ex = -960, 960, 120 do
    shown = {}
    list:draw(ex, ey, -ey, 0, 0)
    for i = 1, Veil.LAYERS do list:drawFront(i, ex, ey, -ey, 0, 0) end
    for _, s in ipairs(shown) do
      local top = s[4] - (s[1] == "front" and 340 or 96)
      for i, w in ipairs(Spans[s[1]][s[2] + 1]) do
        local y = top + i * 32 - 16
        if w >= 0 and y > ey and y < ey + 640 and y > -640 and y < 1280 then for c = math.floor((s[3] - w * 2) / 32), math.floor((s[3] + w * 2) / 32) do
          local ch = at(c, math.floor(y / 32))
          -- a black shape doesn't hide the frog either, wherever it stands
          local under = at(c, math.floor(y / 32) + 1)
          assert(s[1] ~= "front" or ch == "#" or under ~= "#" and under ~= "=", def.id .. ": a black shape in front of standing ground")
          assert(not Thorns.is(ch) and not ("=HIjVEsS"):find(ch, 1, true), def.id .. ": something in front of " .. ch)
        end end
      end
    end
  end end
end
Decor.sprite = sprite
for i, n in ipairs(layers) do assert(n > 2, "only " .. n .. " in layer " .. i) end

-- none fades, or drifts past the end of its wood, where there may be thorns
local drawn
local a = 1
g.setColor = function(q, _, _, k) a = type(q) == "table" and q[4] or k or 1 end
Decor.sprite = function(_, _, x) drawn[#drawn + 1] = { x, a } end
local wood = {}
for r = 0, 19 do wood[r] = {} for c = 0, 29 do wood[r][c] = c > 2 and c < 27 and "#" or "^" end end
local v, some = Veil.new({ cells = wood, look = "boughs", gx = 3, gy = 1 }, function(c, r) return wood[r % 20][math.max(0, math.min(29, c))] end), 0
for ex = -960, 960, 40 do
  drawn = {}
  v:draw(ex, 0, 0, 0, 0)
  some = some + #drawn
  for _, d in ipairs(drawn) do
    assert(d[2] == 1, "it fades")
    assert(d[1] - 90 >= 3 * 32 and d[1] + 90 <= 27 * 32, "over the thorns at " .. d[1])
  end
end
assert(some > 20, "hardly any left")
g.setColor, Decor.sprite = setColor, sprite

assert(all > 20, "only " .. all)
for kind, n in pairs(fronts) do assert(n > 0, "none of " .. kind) end

-- the camera glances up to 257 pixels past a pane at a jump beside a gap: a black shape holds still in the view then, and is out of it
-- once the view has gone to the next pane
do
  local ys
  Decor.sprite, g.setColor = function(_, _, _, y) ys[#ys + 1] = y end, function() end
  for kind, frame in pairs({ hang = 4, stand = 0 }) do
    local one = setmetatable({ { front = true, kind = kind, side = kind, x = 480, y = kind == "hang" and 320 or 544, layer = 1, frame = frame, lo = 0, hi = 960 } }, Veil)
    local function inView(off) ys = {} one:drawFront(1, 0, 0, off, 0, 0) return ys[1] + off end
    for off = -256, 256, 32 do assert(math.abs(inView(off) - inView(0)) <= 1, kind .. " moves in the view at " .. off) end
    for _, off in ipairs({ -640, 640 }) do
      assert(kind == "hang" and inView(off) < 0 or kind == "stand" and inView(off) - 150 > 640, kind .. " still in view") -- how far they are drawn from their middle
    end
  end
  Decor.sprite, g.setColor = sprite, setColor
end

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

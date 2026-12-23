-- The map's view: it opens around the frog, stays on the board, and zooms towards a point of the screen
love.filesystem.load = loadfile
love.math.noise = function() return 0.5 end
package.loaded["libs.sound"] = { play = function() end }
local Room = require("libs.room")
local Map = require("libs.map")
local function near(a, b) return math.abs(a - b) < 0.01 end
local function settle(map) for _ = 1, 120 do map:update(1 / 60) end end

for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse", "intro" }) do
  local room = Room.new("maps/" .. level .. "/layout.lua")
  local map = Map.new(room)
  for _, p in pairs(room.panes) do
    map:toggle(p, 480, 320)
    assert(math.abs(map.fx - map.x) * map.zoom < 480 and math.abs(map.fy - map.y) * map.zoom < 320, level .. " " .. p.id .. ": the frog is off the screen")
    map:toggle()
  end
  map:toggle(room:startPane(), 480, 320)
  map:zoomBy(0) settle(map)
  assert(map.w * map.zoom <= 960 and map.h * map.zoom <= 640, level .. ": the furthest zoom doesn't show all of it")
end

local room = Room.new("maps/tangle/layout.lua")
local map = Map.new(room)
local pane = room:findPane("W6")
map:toggle(pane, 480, 320)
local x, y = map.x, map.y
map:pan(30, -60) assert(near(map.x, x + 10) and near(map.y, y - 20), "it moves by screen pixels")
local function under(sx, sy) return map.x + (sx - 480) / map.zoom, map.y + (sy - 320) / map.zoom end
local ax, ay = under(600, 200)
map:zoomBy(1.5, 600, 200) settle(map)
local bx, by = under(600, 200)
assert(near(map.zoom, 4.5) and near(ax, bx) and near(ay, by), "what is under the pointer should stay there")
map:zoomBy(100) settle(map) assert(map.zoom == 6, "it stops at the closest")
map:pan(1e6, 1e6) local ex = map.x map:pan(1e6, 0) assert(map.x == ex and ex < map.w, "it can't be dragged off the board")
map:home() settle(map) assert(near(map.x, x) and near(map.y, y) and map.zoom == 3, "home is where it opened")

-- the enemies: where they live, or where they are while their pane is awake; not those beaten or behind a false wall
local function count(p) local n, at = 0, nil map:eachEnemy(p, function(x) n, at = n + 1, x end) return n, at end
local p
for _, q in pairs(room.panes) do if #q.spawns == 1 and not q.areas and not q.boss then p = q end end
assert(count(p) == 1, "an enemy that sleeps is missing")
local e = { x = 90, y = 100, w = 20, h = 20, state = "crawl" }
p.enemies = { e }
map.time = 0 assert(select(2, count(p)) == 100, "it should be where it is now")
e.state = "tumble" assert(count(p) == 0, "a beaten enemy shows")
local hollow = Room.new("maps/hollow/layout.lua")
map = Map.new(hollow)
p = hollow:findPane("W13")
p.spawns, p.enemies = { { x = 10.5 * 32, y = 10.5 * 32 } }, nil
assert(count(p) == 0, "an enemy behind a false wall gives it away")

-- the dots: walkers stay on the ground of their ledge and get about on it; every other mob moves too, but for the snake
local WALKERS, moved = { beetle = true, bombardier = true, cricket = true, leech = true, newt = true, shrew = true }, {}
for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse" }) do
  local R = Room.new("maps/" .. level .. "/layout.lua")
  local M = Map.new(R)
  for _, a in ipairs(R.areas) do R:reveal(a, true) end
  for _, q in pairs(R.panes) do
    local first = {}
    for t = 0, 30, 0.5 do
      M.time = t
      local i = 0
      M:eachEnemy(q, function(x, y)
        i = i + 1
        local sp = q.spawns[i]
        first[i] = first[i] or { x, y }
        if x ~= first[i][1] or y ~= first[i][2] then moved[sp.type] = true end
        moved[sp.type] = moved[sp.type] or false
        if WALKERS[sp.type] then
          local c, r = math.floor(x / 32), math.floor((sp.y - 1) / 32)
          assert(y == sp.y - 8 and R:cellAt(q, c, r) ~= "#", level .. " " .. q.id .. ": a " .. sp.type .. " walks through wood")
          if x ~= sp.x then assert(("#="):find(R:cellAt(q, c, r + 1) or "#", 1, true), level .. " " .. q.id .. ": a " .. sp.type .. " walks on air") end
        end
      end)
    end
  end
end
for kind, did in pairs(moved) do assert(did == (kind ~= "snake"), kind .. (did and " should lie still" or " never moves")) end

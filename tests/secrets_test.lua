-- What the false walls (7) hide: it is wood to the camera and the map until the frog goes in, and nothing else is
love.filesystem.load = loadfile
love.math.noise = function() return 0.5 end
local Room = require("libs.room")
local function pane(room, id) for _, p in pairs(room.panes) do if p.id == id then return p end end end

local room = Room.new("maps/hollow/layout.lua")
local w9, w12, w13, w14 = pane(room, "W9"), pane(room, "W12"), pane(room, "W13"), pane(room, "W14")
-- a room inside a pane, with a false wall on either side
assert(room:known(w9, 12, 14) == "#" and room:known(w9, 8, 14) == "#" and room:known(w9, 18, 14) == "#", "the room in the root shows")
assert(room:known(w9, 5, 14) ~= "#", "plain ground is hidden")
assert(room:shown(w9, 12.5 * 32, 14.5 * 32) == 0 and room:shown(w9, 5 * 32, 14.5 * 32) == 1)
room:reveal(room:areaAt(w9, 8, 14))
assert(room:known(w9, 8, 14) == "." and room:known(w9, 12, 14) ~= "#", "going in should show the room")
assert(room:known(w9, 18, 14) == ".", "with its other false wall")
assert(room:shown(w9, 12.5 * 32, 14.5 * 32) == 0) room:update(0.2)
local k = room:shown(w9, 12.5 * 32, 14.5 * 32) assert(k > 0 and k < 1, "the cover should fade") room:update(1)
assert(room:shown(w9, 12.5 * 32, 14.5 * 32) == 1)
-- panes behind an edge
assert(not room:opensTo(w12, 1, 0) and room:known(w13, 10, 10) == "#", "the camera can look behind the false wall")
room:reveal(room:areaAt(w12, 28, 14))
assert(room:opensTo(w12, 1, 0) and room:opensTo(w13, 0, -1) and room:known(w14, 10, 8) ~= "#", "found, the camera may look there")
assert(room:opensTo(w14, -1, 0), "and the way out at its other end")
room:hideAreas()
assert(not room:opensTo(w12, 1, 0) and room:known(w9, 12, 14) == "#", "a restart hides it all again")

-- in every level: each false wall is an area, joins what is in plain sight, and little enough is hidden
for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse", "intro" }) do
  local R = Room.new("maps/" .. level .. "/layout.lua")
  local hidden, all = 0, 0
  for _, p in pairs(R.panes) do for r = 0, 19 do for c = 0, 29 do
    local a = R:areaAt(p, c, r)
    assert((p.raw[r][c] ~= "7" or a) and not (a and p.raw[r][c] == "#"), level .. " " .. p.id)
    if p.raw[r][c] ~= "#" then all = all + 1 if a then hidden = hidden + 1 end end
  end end end
  assert(hidden < all * 0.12, level .. ": too much is hidden")
end

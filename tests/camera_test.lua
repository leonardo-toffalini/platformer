-- The view holds still while the frog fights or hops about, also beside a hole or an opening, follows it when it really goes
-- somewhere, and never looks past a side with no way through
love.filesystem.load = loadfile
love.math.noise = function() return 0.5 end
local Camera, Room = require("libs.camera"), require("libs.room")
local PW, PH, DT = Room.paneW, Room.paneH, 1 / 60
local room = Room.new("maps/hollow/layout.lua")
local pane, cam, frog
local function put(id, x, feet)
  for _, p in pairs(room.panes) do if p.id == id then pane = p end end
  cam, frog = Camera.new(PW, PH), { x = x - 13, y = feet - 28, w = 26, h = 28, vx = 0, vy = 0, grounded = true }
end
local moved -- how far the view went, in the world
local function step(n, vx, vy)
  frog.vx, frog.vy = vx or 0, vy or 0
  frog.grounded = frog.vy == 0
  for _ = 1, n do
    frog.x, frog.y = frog.x + frog.vx * DT, frog.y + frog.vy * DT
    local cx, cy = frog.x + frog.w / 2, frog.y + frog.h / 2
    local dx, dy = cx < 0 and -1 or cx >= PW and 1 or 0, cy < 0 and -1 or cy >= PH and 1 or 0
    if dx ~= 0 or dy ~= 0 then
      pane = assert(room:neighbour(pane, dx, dy))
      frog.x, frog.y = frog.x - dx * PW, frog.y - dy * PH
      cam:shift(-dx * PW, -dy * PH)
    end
    local x, y, snap = cam.x, cam.y, cam.snap
    cam:update(DT, frog, function(a, b) return room:openings(pane, a, b) end)
    if not snap then moved = moved + math.abs(cam.x - x) + math.abs(cam.y - y) end
    local sx, sy = frog.x + 13 - cam.x, frog.y + 14 - cam.y
    assert(sx >= 0 and sx <= PW and sy >= 0 and sy <= PH, "the frog is out of view")
  end
end
local function hop() step(18, 0, -360) step(18, 0, 360) step(6) end

-- a fight on the floor, not far from the hole in it
moved = 0
put("V11", 600, 544)
step(20) for _ = 1, 3 do step(30, -260) hop() step(30, 260) end
assert(moved == 0, "a fight moves the view by " .. moved)

-- in the hole, down one shelf into the pane below, which is open to the left, and back up
put("V11", 320, 576)
step(120)
moved = 0
step(16, 0, 360) step(60)
assert(pane.id == "S", pane.id)
hop() step(10, -260) step(10, 260) step(60)
step(16, 0, -360) step(60)
assert(pane.id == "V11" and moved < 1, "a shelf down moves the view by " .. moved)

-- a long run and a long fall take the view along
put("V11", 320, 576)
step(16, 0, 360) step(30, 0, 500) step(60)
assert(pane.id == "S" and cam.y > -60, "it stayed behind in a fall")
step(110, -260) step(90)
assert(pane.id == "R" or cam.x < -200, "it stayed behind in a run")

-- no view past a side that is all wood
put("X", 850, 300)
step(60)
assert(cam.x == 0 and cam.y == 0, "it looks behind the wood")
-- a boss's room holds it
cam:update(DT, frog, function() return { { 0, 960 } } end, { 0, 0 })
assert(cam.gx == 0 and cam.gy == 0)

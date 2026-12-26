-- The warm rooms of the Hollow (Z panes), the payoff for Tock's light: the real frog gets over each of their gaps with the double jump, never gets in without
-- it, and the wall by which they let it out into the trunk is hard from there.
-- shortcut: it jumps at random and never minds what hurts. Leaves and swinging logs stand still. How it feels needs playing.
love.math.noise = function() return 0.5 end
local F = require("tests.fight")
F.begin()
local Fly = require("libs.fly")
local C, COLS, ROWS, GAP = 32, 30, 20, 14
local TRIES = 160
local at, solids, flies = {}, {}, {}
for _, p in ipairs(dofile("maps/hollow/layout.lua").panes) do
  if p.id:match("^Z") or p.id == "W7" or p.id == "W1" then
    local X, Y = p.gx * COLS * C, p.gy * ROWS * C
    at[p.id] = { p.gx * COLS, p.gy * ROWS }
    for r, row in ipairs(p.rows) do
      for _, ch in ipairs({ "#", "=", "e", "a" }) do
        for c, last in row:gmatch("()" .. ch .. "+()") do
          solids[#solids + 1] = { x = X + (c - 1) * C, y = Y + (r - 1) * C, w = (last - c) * C, h = ch == "#" and C or 12, oneway = ch ~= "#" }
        end
      end
      for c in row:gmatch("()F") do if p.steady then flies[#flies + 1] = { x = (c - 0.5) * C, y = (r - 0.5) * C, ox = X, oy = Y } end end
    end
  end
end

-- how many times out of TRIES the frog gets from one ledge to another: { pane, first column, last, the row it stands in }
local function over(from, to, can, withFly)
  local a, b = at[from[1]], at[to[1]]
  local ax0, ax1, ay, bx0, bx1, by = a[1] + from[2], a[1] + from[3], a[2] + from[4], b[1] + to[2], b[1] + to[3], b[2] + to[4]
  local dir, goal, near, times = bx0 + bx1 > ax0 + ax1 and 1 or -1, (bx0 + bx1 + 1) / 2 * C, {}, 0
  for _, s in ipairs(solids) do if s.x < ax0 * C + 1100 and s.x + s.w > ax0 * C - 1100 and math.abs(s.y - ay * C) < 700 then near[#near + 1] = s end end
  for _ = 1, TRIES do
    local back = math.min((ax1 - ax0 + 1) * C - 26, math.random() * 260)
    local p = F.frog((dir == 1 and (ax1 + 1) * C - 20 or ax0 * C - 4) - dir * back, (ay + 1) * C - 28, can)
    p.grounded = true
    local buzz, hit = {}, nil
    for i, s in ipairs(withFly and flies or {}) do
      local o = Fly(s.x, s.y)
      o.ox, o.oy, o.steady, o.plain, o.appear, o.t = s.ox, s.oy, true, true, 0, math.random() * 9
      buzz[i] = o
    end
    local f = { frog = p, solids = near, t = 0, boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } }
    local run, long, air, long2, air2 = back / 260 * (0.9 + math.random() * 0.15), 0.2 + math.random() * 0.25, 0.2 + math.random() * 0.45, 0.2 + math.random() * 0.25, 0.1 + math.random() * 0.5
    while f.t < 3.2 do
      F.step(f, function(_, h)
        local t, past = f.t - run, (p.x + 13 - goal) * dir
        h.x = past > 8 and -dir or past < -8 and dir or 0
        if hit then h.jump = f.t - hit > air2 and f.t - hit < air2 + long2
        else h.jump = t >= 0 and t < long or t > air and t > long + 0.03 and t < math.max(air, long + 0.03) + long2 end
        for _, o in ipairs(buzz) do
          local dx, dy = (o.x + o.w / 2 + o.ox - p.x - 13) * dir, o.y + o.h / 2 + o.oy - p.y - GAP
          if o:isSolidToPlayer() and not hit and t > 0 and dx > -10 and dx < 85 and dy > 8 and dy < 85 and math.abs(dy - dx) < 70 and p.vy > -250 then
            h.y, h.attack = 1, math.floor(f.t * 30) % 2 == 0
          end
        end
      end)
      local x, y, w, h = p:getTongueHitbox()
      for _, o in ipairs(buzz) do
        p.x, p.y = p.x - o.ox, p.y - o.oy
        o:update({}, F.DT, p, {})
        p.x, p.y = p.x + o.ox, p.y + o.oy
        if x and o:isSolidToPlayer() and F.touching({ x = x - o.ox, y = y - o.oy, w = w, h = h }, o.x, o.y, o.w, o.h) and o:hit(p) then
          p:tongueHit(o.x + o.w / 2, o.y, true)
          hit = hit or f.t
        end
      end
      local c = (p.x + 13) / C
      if f.t > run + 0.1 and p.grounded and math.abs((p.y + 28) / C - by - 1) < 0.1 and c > bx0 - 0.4 and c < bx1 + 1.4 then times = times + 1 break end
    end
  end
  return times
end

math.randomseed(1)
local DOUBLE = { "doubleJump" }
local door = { "W7", 0, 3, 10 }
for _, from in ipairs({ { "W7", 5, 12, 15 }, { "W7", 11, 12, 8 }, { "W7", 5, 8, 5 }, { "W7", 14, 16, 10 }, { "W7", 19, 20, 5 }, { "W7", 25, 26, -1 }, { "W1", 15, 18, 14 } }) do
  assert(over(from, door, {}) == 0, ("the single jump gets in from column %d, row %d"):format(from[2], from[4]))
end
for _, w in ipairs({
  { { "W7", 5, 12, 15 }, door },
  { { "Z1", 24, 29, 10 }, { "Z1", 12, 16, 10 }, alone = true }, { { "Z1", 12, 16, 10 }, { "Z1", 0, 5, 7 }, alone = true },
  { { "Z2", 22, 29, 7 }, { "Z2", 3, 8, 8 }, fly = true }, { { "Z2", 10, 21, 16 }, { "Z2", 19, 20, 12 } }, { { "Z2", 19, 20, 12 }, { "Z2", 22, 26, 7 } },
  { { "Z2", 6, 8, 8 }, { "Z2", 3, 4, 3 } }, { { "Z2", 3, 4, 3 }, { "Z3", 3, 4, 18 } },
  { { "Z3", 3, 4, 18 }, { "Z3", 8, 20, 17 } }, { { "Z3", 10, 22, 17 }, { "Z3", 16, 17, 12 } }, { { "Z3", 16, 17, 12 }, { "Z3", 24, 25, 8 } },
  { { "Z3", 24, 25, 8 }, { "Z3", 17, 18, 5 } }, { { "Z3", 17, 18, 5 }, { "Z3", 10, 11, 5 } }, { { "Z3", 10, 11, 5 }, { "Z3", 0, 5, 5 } },
  { { "Z4", 12, 20, 12 }, { "Z4", 9, 11, 7 } }, { { "Z4", 9, 11, 7 }, { "Z4", 5, 6, 2 } }, { { "Z4", 5, 6, 2 }, { "Z5", 5, 6, 17 } },
  { { "Z5", 5, 6, 17 }, { "Z5", 9, 20, 17 } }, { { "Z5", 10, 18, 17 }, { "Z5", 12, 14, 13 } }, { { "Z5", 12, 14, 13 }, { "Z5", 20, 22, 9 } },
  { { "Z5", 20, 22, 9 }, { "Z5", 24, 25, 5 } }, { { "Z5", 24, 25, 5 }, { "Z5", 16, 18, 3 } }, { { "Z5", 16, 18, 3 }, { "Z5", 11, 12, 1 } }, { { "Z5", 11, 12, 1 }, { "Z6", 10, 11, 16 } },
  { { "Z6", 10, 11, 16 }, { "Z6", 4, 5, 12 } }, { { "Z6", 4, 5, 12 }, { "Z6", 11, 12, 8 } }, { { "Z6", 11, 12, 8 }, { "Z6", 20, 21, 7 }, alone = true }, { { "Z6", 20, 21, 7 }, { "Z6", 25, 29, 6 } },
  { { "Z7", 0, 3, 6 }, { "Z7", 10, 11, 6 }, alone = true }, { { "Z7", 10, 11, 6 }, { "Z7", 23, 27, 6 }, fly = true },
}) do
  local a, b = w[1], w[2]
  local way = ("%s %d, %d to %s %d, %d"):format(a[1], a[2], a[4], b[1], b[2], b[4])
  local n = over(a, b, DOUBLE, w.fly)
  assert(n >= TRIES * 0.06, way .. ": only " .. n .. " of " .. TRIES .. " get there")
  if w.alone then assert(over(a, b, {}) == 0, way .. ": the single jump is enough") end
  if w.fly then assert(over(a, b, DOUBLE) == 0, way .. ": it can be done without the fly") end
end
F.done()
love.filesystem.load = loadfile

-- the wall between Rime's rooms and the trunk
local Room = require("libs.room")
local room = Room.new("maps/hollow/layout.lua")
local y1, p = room:findPane("Y1"), room:findPane("P")
assert(#room:bolts(p) == 1 and #room:bolts(y1) == 0, "it should be hard")
assert(not room:boltNear(p, 4, 11), "it opens from the trunk")
assert(not room:boltNear(y1, 20, 11), "it opens from too far off")
local a = assert(room:boltNear(y1, 28, 11), "it doesn't open from Rime's side")
room:reveal(a)
assert(#room:bolts(p) == 0 and not room:boltNear(y1, 28, 11), "found, it is a false wall like the others")
room:hideAreas()
assert(#room:bolts(p) == 1, "a restart shuts it")

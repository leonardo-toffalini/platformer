-- The gaps of the open crown (V panes of the Hollow) that are too wide to jump: the real frog gets over them off the real flies, and not without.
-- shortcut: it plays in only one way, and it never goes wrong for lack of nerve; how it feels needs playing.
local F = require("tests.fight")
F.begin()
love.math.noise = function() return 0.5 end
love.math.random = function(a, b) if b then return math.random(a, b) elseif a then return math.random(a) end return math.random() end
local Fly = require("libs.fly")
local T, COLS, ROWS = 32, 30, 20
local panes, solids, spots = {}, {}, {}
for _, p in ipairs(dofile("maps/hollow/layout.lua").panes) do
  if p.id:match("^V") then
    panes[p.id] = p
    for r, row in ipairs(p.rows) do
      local X, Y = p.gx * COLS * T, (p.gy * ROWS + r - 1) * T
      for _, kind in ipairs({ "=+", "e+", "#+" }) do
        local c, last = row:find(kind)
        while c do
          solids[#solids + 1] = { x = X + (c - 1) * T, y = Y, w = (last - c + 1) * T, h = kind == "#+" and T or 12, oneway = kind ~= "#+" }
          c, last = row:find(kind, last + 1)
        end
      end
      for c in row:gmatch("()F") do if p.steady then spots[#spots + 1] = { x = (c - 0.5) * T, y = (r - 0.5) * T, ox = X, oy = p.gy * ROWS * T } end end
    end
  end
end

-- from the edge of the shelf at a to the one at b ({ pane, column, row }, two cells wide), diving on every fly on the way, or on none.
-- Returns whether it got there, and how many flies it stung itself on
local function cross(a, b, dives)
  local A, B = panes[a[1]], panes[b[1]]
  local x, y = (A.gx * COLS + a[2]) * T, (A.gy * ROWS + a[3]) * T
  local goal, floor = (B.gx * COLS + b[2] + 1) * T, (B.gy * ROWS + b[3]) * T
  local dir = goal > x and 1 or -1
  local p = F.frog(dir == 1 and x + 2 * T - 24 or x - 2, y - 28, {})
  p.grounded = true
  local flies, stings, jumped = {}, 0, nil
  for _, s in ipairs(spots) do if math.abs(s.x + s.ox - x) < 20 * T then
    local o = Fly(s.x, s.y)
    o.ox, o.oy, o.steady, o.plain, o.appear, o.t = s.ox, s.oy, true, true, 0, math.random() * 9
    flies[#flies + 1] = o
  end end
  local f = { frog = p, solids = solids, t = 0, boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } }
  local wait = math.random()
  while f.t < 6 do
    F.step(f, function(_, h)
      if f.t < wait then return end
      jumped = jumped or f.t
      local mid, ahead, below = p.x + p.w / 2, nil, nil
      for _, o in ipairs(flies) do if o:isSolidToPlayer() then
        local dx = (o.x + o.w / 2 + o.ox - mid) * dir
        if dx > -10 and dx < (ahead or 260) then ahead, below = dx, o.y + o.h / 2 + o.oy - p.y - p.h / 2 end
      end end
      local past = (mid - goal) * dir
      h.x = past > 10 and -dir or past < -10 and dir or 0
      h.jump = f.t - jumped < 0.35
      if dives and ahead and ahead < 75 and below > 8 and below < 85 and math.abs(below - ahead) < 45 and p.vy > -250 then h.y, h.attack = 1, math.floor(f.t * 30) % 2 == 0 end
    end)
    local tx, ty, tw, th = p:getTongueHitbox()
    for _, o in ipairs(flies) do
      p.x, p.y = p.x - o.ox, p.y - o.oy
      o:update({}, F.DT, p, {})
      if tx and o:isSolidToPlayer() and F.touching({ x = tx - o.ox, y = ty - o.oy, w = tw, h = th }, o.x, o.y, o.w, o.h) then
        if o:hit(p) then p:tongueHit(o.x + o.w / 2, o.y, true) p:killed() end
      elseif o:isSolidToPlayer() and F.touching(p, o.x, o.y, o.w, o.h) and p:hurt(o.x + o.w / 2) then stings = stings + 1 o:stung(p) end
      p.x, p.y = p.x + o.ox, p.y + o.oy
    end
    if jumped and p.grounded and f.t - jumped > 0.1 or p.y > floor + 400 then
      return math.abs(p.y + p.h - floor) < 3 and math.abs(p.x + p.w / 2 - goal) < T + p.w / 2, stings
    end
  end
  return false, stings
end

for _, g in ipairs({
  { "the first one", { "V2", 14, 10 }, { "V2", 22, 11 } },
  { "to the lookout", { "V6", 18, 11 }, { "V6", 9, 12 } },
  { "two flies", { "V7", 2, 11 }, { "V7", 14, 11 } },
  { "two more", { "V7", 14, 11 }, { "V7", 27, 12 } },
  { "before the light", { "V8", 10, 10 }, { "V8", 18, 11 } },
}) do
  math.randomseed(1)
  local over = 0
  for _ = 1, 40 do
    if cross(g[2], g[3], true) then over = over + 1 end
    local jumped, stings = cross(g[2], g[3], false) -- its sting may throw the frog across, for a light
    assert(not jumped or stings > 0, g[1] .. ": the gap can be jumped without the fly")
  end
  if os.getenv("CROWN") then print(g[1], over .. " of 40") end
  assert(over >= 34, ("%s: only %d of 40 get over"):format(g[1], over))
end
F.done()

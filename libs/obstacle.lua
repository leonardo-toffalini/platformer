-- Obstacles that never hurt: they are only in the way, or a hard place to stand. Two lie still, a felled log (l) and a
-- stump (t); four move: a log swinging on two vines (a), a log drifting on the water (d), a heavy bole that sinks to the
-- ground and is pulled up again (u), and a leaf that folds under the frog's weight (e). They have a collision box and no
-- hitbox. The moving ones carry the frog; where it is in the way they wait for it, so nothing is ever crushed.
local Decor = require("libs.decor")

local Obstacle = {}
Obstacle.__index = Obstacle

local CELL, COLS, ROWS = 32, 30, 20
-- the sizes there is art for, in cells, each with its frame in sprites/places/obstacles.png
local SIZES = {
  l = { ["3x1"] = 0, ["4x2"] = 1 }, t = { ["1x1"] = 2, ["1x2"] = 3, ["1x3"] = 4 },
  a = { ["3x1"] = 5 }, u = { ["2x2"] = 6 }, d = { ["3x1"] = 7 }, e = { ["2x1"] = 16 },
}
local GREY = 8        -- the same again in the grey wood of the Cradlewood
local LEAF_FRAMES = 4 -- flat, bent, hanging, folded; then the willow's
local T = {
  swing = 64, swingTime = 3.4,       -- how far to each side, and there and back
  drift = 4 * CELL, driftSpeed = 90, -- how far to each side at most, and the fastest it goes
  float = 14,                        -- how much of the drifting log is above the water
  up = 1.1, fall = 0.5, down = 0.9, rise = 1.4, -- the bole: how long it hangs, sinks, lies and is pulled up
  hold = 0.55, gone = 1.5,           -- the leaf: how long it carries the frog, and how long it stays folded
}
local LOG_H = 22 -- the swinging and drifting logs are thinner than a cell

-- the obstacles in a pane's cells: { still = {...}, moving = {...} }, each { ch, frame, x, y, w, h } in screen pixels, and
-- for the moving ones what they need to know about the room around them. waterY: where the water stands, if there is any
function Obstacle.find(cells, willow, waterY)
  local found = { still = {}, moving = {} }
  local function at(c, r) return cells[r] and cells[r][c] end
  local function solid(c, r) local ch = at(c, r) return ch == nil or ch == "#" end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    local ch = at(c, r)
    if SIZES[ch] and at(c - 1, r) ~= ch and at(c, r - 1) ~= ch then
      local w, h = 1, 1
      while at(c + w, r) == ch do w = w + 1 end
      while at(c, r + h) == ch do h = h + 1 end
      local frame = SIZES[ch][w .. "x" .. h]
      assert(frame, ("no obstacle %s of %dx%d cells (column %d, row %d)"):format(ch, w, h, c, r))
      local o = { ch = ch, x = c * CELL, y = r * CELL, w = w * CELL, h = h * CELL,
        frame = frame + (willow and (ch == "e" and LEAF_FRAMES or GREY) or 0) }
      local function free(d) -- the cells free to one side, as far as the pane goes
        local n = 0
        while true do
          for i = 0, h - 1 do if solid(d < 0 and c - n - 1 or c + w + n, r + i) then return n * CELL end end
          n = n + 1
        end
      end
      if ch == "a" then
        o.h, o.swing = LOG_H, math.min(T.swing, free(-1), free(1))
        local top = r
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        o.top = top * CELL
      elseif ch == "d" then
        o.h, o.y = LOG_H, assert(waterY, "a drifting log needs water") - T.float
        o.lo, o.hi = o.x - math.min(T.drift, free(-1)), o.x + math.min(T.drift, free(1))
      elseif ch == "u" then
        local top, n = r, 0
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        while not solid(c, r + h + n) and not solid(c + 1, r + h + n) do n = n + 1 end
        o.top, o.drop = top * CELL, n * CELL
      elseif ch == "e" then -- its stalk grows from the ground below, or from below the pane
        local n = r + 1
        while n < ROWS and not solid(c, n) and not solid(c + 1, n) do n = n + 1 end
        o.h, o.foot, o.stalk = 6, n * CELL + 6, willow and { 0.25, 0.32, 0.235 } or { 0.12, 0.275, 0.22 }
      end
      local list = (ch == "l" or ch == "t") and found.still or found.moving
      list[#list + 1] = o
    end
  end end
  return found
end

-- a moving one; o: from Obstacle.find
function Obstacle.new(o)
  local self = setmetatable({ o = o, load = 0 }, Obstacle)
  -- slick: not to be clung to. moving: never a safe place to come back to
  self.solid = { x = o.x, y = o.y, w = o.w, h = o.h, oneway = o.ch ~= "u", slick = true, moving = true, draw = function(s)
    love.graphics.rectangle("line", s.x, s.y, s.w, s.h)
  end }
  self.t = o.x * 0.013 -- so that two in a row don't move as one
  if o.ch == "u" then self.t = 0 end
  self.solid.x, self.solid.y = self:at(self.t)
  return self
end

-- where it is at time t, in whole pixels, so that the frog on it doesn't tremble
function Obstacle:at(t)
  local o, x, y = self.o, self.o.x, self.o.y
  if o.ch == "a" then
    local dx = math.sin(t / T.swingTime * 2 * math.pi) * o.swing
    local len = math.max(o.y - o.top, o.swing * 1.5)
    x, y = x + dx, y - (len - math.sqrt(len * len - dx * dx))
  elseif o.ch == "d" then
    local half = (o.hi - o.lo) / 2
    x = o.lo + half + half * math.sin(t * T.driftSpeed / math.max(half, 1))
    y = y + math.sin(t * 1.9) * 1.5
  elseif o.ch == "u" then
    local k = t % (T.up + T.fall + T.down + T.rise)
    if k < T.up then k = 0
    elseif k < T.up + T.fall then k = ((k - T.up) / T.fall) ^ 2
    elseif k < T.up + T.fall + T.down then k = 1
    else k = (k - T.up - T.fall - T.down) / T.rise k = 1 - k * k * (3 - 2 * k) end
    y = y + o.drop * k
  end
  return math.floor(x + 0.5), math.floor(y + 0.5)
end

function Obstacle:updateLeaf(dt, rides)
  if rides or self.load > 0 then self.load = self.load + dt end
  if self.load > T.hold + T.gone then self.load = 0 end
  self.solid.y = self.load > T.hold and 1e6 or self.o.y -- folded: nothing there to land on
end

-- before the frog moves. still: what the frog collides with that doesn't move, in the frog's coordinates; ox, oy: where
-- the obstacle's pane lies in them
function Obstacle:update(dt, player, still, ox, oy)
  local s, feet = self.solid, player.y + player.h
  local function over(x) return player.x + player.w > x + ox and player.x < x + ox + s.w end
  local rides = player.grounded and player.vy >= 0 and math.abs(feet - s.y - oy) < 1 and over(s.x)
  if self.o.ch == "e" then return self:updateLeaf(dt, rides) end
  local x, y = self:at(self.t + dt)
  local dx, dy = x - s.x, y - s.y
  -- coming up under falling feet, it catches them as if they had landed
  local lifts = not rides and dy < 0 and player.vy >= 0 and player.dropTimer <= 0 and over(x) and feet <= s.y + oy + 1 and feet > y + oy
  if rides or lifts then
    local up = y + oy - player.h
    if up < player.y and player:solidAt(still, player.x, up) then return end -- no room over the frog: it waits
    if up > player.y then player:moveY(still, up - player.y) else player.y = up end
    player:moveX(still, dx)
  elseif not s.oneway and over(x) and feet > y + oy and player.y < y + oy + s.h then return end -- the frog is in the way
  s.x, s.y, self.t = x, y, self.t + dt
end

function Obstacle:draw()
  local o, s, frame = self.o, self.solid, self.o.frame
  local x, y = s.x + s.w / 2, s.y
  if o.ch == "a" then for d = -1, 1, 2 do Decor.vine(o.x + o.w / 2 + d * 34, o.top - 8, x + d * 34, y + 4) end
  elseif o.ch == "u" then
    local k = self.t % (T.up + T.fall + T.down + T.rise)
    if k > T.up - 0.35 and k < T.up then x = x + math.floor(k * 30) % 2 end -- it shivers before it goes
    for d = -1, 1, 2 do Decor.vine(x + d * 12, o.top - 8, x + d * 12, y + 4) end
  elseif o.ch == "e" then
    y = o.y
    Decor.vine(x + 2, y + 68, x - 3, o.foot, o.stalk)
    local l = self.load
    local left = T.hold + T.gone - l
    frame = frame + (l == 0 and 0 or l < T.hold and 1 or (l < T.hold + 0.08 or left < 0.24) and 2 or 3)
    if l > 0 and l < T.hold and left < T.gone + 0.3 then x = x + math.floor(l * 30) % 2 end
    if left < 0.12 then frame = o.frame + 1 end
  end
  Decor.sprite("obstacles", frame, x, y)
end

-- a faint light, so that it is seen where it goes
function Obstacle:light()
  return { x = self.solid.x + self.o.w / 2, y = (self.o.ch == "e" and self.o.y or self.solid.y) + 10, radius = 80, color = { 0.42, 0.42, 0.36 } }
end

return Obstacle

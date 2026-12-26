-- Obstacles that never hurt: they are only in the way, or a hard place to stand. Two lie still, a felled log (l) and a
-- stump (t); four move: a log swinging on two vines (a), a log drifting on the water (d), a heavy bole that sinks to the
-- ground and is pulled up again (u), and a leaf that folds under the frog's weight (e). Harder ones: rollers that drag the
-- frog one way and then the other (b), a ram that shoves it along (p), night flowers that are only there while they are
-- open (n, and N on the other beat), a cap that throws it up (M), and a wheel of three logs (O, its hub). They have a collision box and no
-- hitbox. The chairs (8) and the lamps (9) of the spiders' house hang in twos: one sinks under the frog, its twin rises as far.
-- The moving ones carry the frog; where it is in the way they wait for it, so nothing is ever crushed.
local Nudge = require("libs.nudge")
local Decor = require("libs.decor")

local Obstacle = {}
Obstacle.__index = Obstacle

local CELL, COLS, ROWS = 32, 30, 20
-- the sizes there is art for, in cells, each with its frame in sprites/places/obstacles.png
local SIZES = {
  l = { ["3x1"] = 0, ["4x2"] = 1 }, t = { ["1x1"] = 2, ["1x2"] = 3, ["1x3"] = 4 },
  a = { ["3x1"] = 5 }, u = { ["2x2"] = 6 }, d = { ["3x1"] = 7 }, e = { ["2x1"] = 16 },
  p = { ["3x1"] = 24 }, b = { ["4x1"] = 25 }, O = { ["1x1"] = 29 }, n = { ["2x1"] = 38 }, N = { ["2x1"] = 38 }, M = { ["2x1"] = 41 },
  ["8"] = { ["2x1"] = 0 }, ["9"] = { ["2x1"] = 0 }, -- drawn here, not in the sheet
}
local TWINS = { ["8"] = 70, ["9"] = 60 } -- how far they go up and down
-- how many frames on the same is again as it looks in the Cradlewood; the flowers and the cap look the same in both
local WILLOW = { l = 8, t = 8, a = 8, u = 8, d = 8, e = 4, p = 7, b = 7, O = 7, n = 0, N = 0, M = 0, ["8"] = 0, ["9"] = 0 }
-- past the great tree the sheet has 25 frames for each kit of libs/looks.lua, with no gaps: how many the same is further back
local WILD = { l = 0, t = 0, a = 0, u = 0, d = 0, e = 8, p = 12, b = 12, O = 12, n = 19, N = 19, M = 19, ["8"] = 0, ["9"] = 0 }
-- What folds, shuts and springs has a sheet of its own in the first two levels, obstacles-moves, with every picture in between: the first of
-- each there, and how many there are
local MOVES = { e = { 0, 12 }, n = { 24, 8 }, N = { 24, 8 }, M = { 32, 7 } }
-- how the cap goes on after it has thrown the frog, for so many seconds: from one picture to the next, 0 pressed flat, 3 at rest, 6 sprung up
local THROW = { { 0, 2 }, { 0.03, 0 }, { 0.1, 0 }, { 0.15, 6 }, { 0.2, 5.4 }, { 0.27, 2 }, { 0.34, 3.7 }, { 0.42, 3 } }
local T = {
  swing = 64, swingTime = 3.4,       -- how far to each side, and there and back
  drift = 4 * CELL, driftSpeed = 90, -- how far to each side at most, and the fastest it goes
  float = 14,                        -- how much of the drifting log is above the water
  up = 1.1, fall = 0.5, down = 0.9, rise = 1.4, -- the bole: how long it hangs, sinks, lies and is pulled up
  ram = 3 * CELL, ramTime = 2.8,     -- how far to each side at most, and there and back
  roll = 170, rollTime = 4.4,        -- how fast the rollers drag (the frog runs 260), and one way and back again
  open = 1.4, shut = 1.2, warn = 0.4, -- the flowers; they tremble this long before they close
  spring = 950,                      -- how fast the cap throws the frog up: six cells
  sink = 50, settle = 30, moved = 160, -- the twins: how fast under the frog, back by themselves, and when the house comes down or goes up
  wheel = 80, wheelTime = 7,         -- how far its logs are from the hub, and once round
  hold = 0.55, gone = 1.5,           -- the leaf: how long it carries the frog, and how long it stays folded
}
local LOG_H = 22 -- the swinging and drifting logs are thinner than a cell

-- the obstacles in a pane's cells: { still = {...}, moving = {...} }, each { ch, frame, x, y, w, h } in screen pixels, and
-- for the moving ones what they need to know about the room around them. waterY: where the water stands, if there is any
-- nudges: how far off its cells each is (libs/nudge.lua)
function Obstacle.find(cells, look, waterY, inTree, openSky, nudges)
  look = look or {}
  local found = { still = {}, moving = {} }
  local ties = {}
  local function at(c, r) return cells[r] and cells[r][c] end
  local function solid(c, r) local ch = at(c, r) return ch == nil or ch == "#" end
  -- openSky: a vine that goes up to the edge of the pane hangs from nothing, unless a shelf is there
  local function loose(c, top) return openSky and top == 0 and at(c, 0) ~= "=" and "top" or nil end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    local ch = at(c, r)
    if SIZES[ch] and at(c - 1, r) ~= ch and at(c, r - 1) ~= ch then
      local w, h = 1, 1
      while at(c + w, r) == ch do w = w + 1 end
      while at(c, r + h) == ch do h = h + 1 end
      local frame = SIZES[ch][w .. "x" .. h]
      assert(frame, ("no obstacle %s of %dx%d cells (column %d, row %d)"):format(ch, w, h, c, r))
      local dx, dy = Nudge.at(cells, nudges, c, r)
      local o = { ch = ch, x = c * CELL + dx, y = r * CELL + dy, w = w * CELL, h = h * CELL,
        sheet = look.kit and "obstacles-wilds" or "obstacles", cord = Decor.CORDS[look.kit],
        frame = frame + (look.kit and look.kit * 25 - WILD[ch] or look.grey and WILLOW[ch] or 0) }
      local function free(d) -- the cells free to one side, as far as the pane goes
        local n = 0
        while true do
          for i = 0, h - 1 do if solid(d < 0 and c - n - 1 or c + w + n, r + i) then return n * CELL end end
          n = n + 1
        end
      end
      if ch == "a" or ch == "p" or ch == "b" then -- hung on vines
        o.h = ch == "p" and CELL or LOG_H
        o.swing, o.time = math.min(ch == "p" and T.ram or T.swing, free(-1) + dx, free(1) - dx), ch == "p" and T.ramTime or T.swingTime
        local top = r
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        o.top, o.fade = top * CELL, loose(c, top)
      elseif ch == "d" then
        o.h, o.y = LOG_H, assert(waterY, "a drifting log needs water") - T.float
        o.lo, o.hi = o.x - math.min(T.drift, free(-1) + dx), o.x + math.min(T.drift, free(1) - dx)
      elseif ch == "u" then
        local top, n = r, 0
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        while not solid(c, r + h + n) and not solid(c + 1, r + h + n) do n = n + 1 end
        o.top, o.drop, o.fade = top * CELL, n * CELL - dy, loose(c, top)
      elseif ch == "e" or ch == "n" or ch == "N" then -- its stalk grows from the ground below, or from below the pane
        local n = r + 1
        while n < ROWS and not solid(c, n) and not solid(c + 1, n) do n = n + 1 end
        if inTree then n = r + 2 end -- a branch of the great tree holds it (libs/bigtree.lua)
        o.fade = n == ROWS and "foot" or nil -- it goes on out of sight
        o.h, o.foot, o.stalk = 6, n * CELL + 6, look.grey and { 0.25, 0.32, 0.235 } or { 0.12, 0.275, 0.22 }
      elseif ch == "M" then o.h = 12
      elseif TWINS[ch] then
        local top, n = r, r + 1
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        while n < ROWS and not solid(c, n) do n = n + 1 end
        o.h, o.top, o.ground = 10, top * CELL, n * CELL
        o.side, o.tie = ties[ch] and -1 or 1, ties[ch] or {}
        ties[ch] = o.tie
      elseif ch == "O" then -- the logs, and the frog on the top one, need this much room
        for i = -4, 3 do for j = -4, 4 do assert(at(c + j, r + i) ~= "#", ("no room for the wheel at column %d, row %d"):format(c, r)) end end
        o.x, o.w, o.h, o.hub = o.x + CELL / 2 - CELL, 2 * CELL, LOG_H, { x = o.x + CELL / 2, y = o.y + CELL / 2 }
        local top = r
        while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
        o.top, o.fade = top * CELL, loose(c, top)
        for k = 1, 2 do local more = { k = k } for f, v in pairs(o) do more[f] = v end found.moving[#found.moving + 1] = more end
        o.k = 0 -- last, so that the hub is drawn over all the spokes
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
  self.solid = { x = o.x, y = o.y, w = o.w, h = o.h, oneway = o.ch ~= "u" and o.ch ~= "p", slick = true, moving = true, draw = function(s)
    love.graphics.rectangle("line", s.x, s.y, s.w, s.h)
  end }
  self.t = o.x * 0.013 -- so that two in a row don't move as one
  if ("unNO"):find(o.ch) then self.t = 0 end -- these keep time with each other
  self.turned = 0
  if o.tie then o.tie.d, o.tie.lift, o.tie.house, o.tie[1], o.tie[-1] = 0, 0, nil, nil, nil end
  self.solid.x, self.solid.y = self:at(self.t)
  return self
end

-- where it is at time t, in whole pixels, so that the frog on it doesn't tremble
function Obstacle:at(t)
  local o, x, y = self.o, self.o.x, self.o.y
  if o.ch == "O" then
    local a = (t / T.wheelTime + o.k / 3) * 2 * math.pi
    x, y = o.hub.x - o.w / 2 + math.cos(a) * T.wheel, o.hub.y - o.h / 2 + math.sin(a) * T.wheel
  elseif o.ch == "a" or o.ch == "p" then
    local dx = math.sin(t / o.time * 2 * math.pi) * o.swing
    local len = math.max(o.y - o.top, o.swing * 1.5)
    x, y = x + dx, y - (len - math.sqrt(len * len - dx * dx))
  elseif o.ch == "d" then
    local half = (o.hi - o.lo) / 2
    x = o.lo + half + half * math.sin(t * T.driftSpeed / math.max(half, 1))
    y = y + math.sin(t * 1.9) * 1.5
  elseif o.tie then y = y + o.side * o.tie.d - o.tie.lift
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

-- the twins. tie.house: "down" when nothing holds the house up any more (the lamps lie on the floor, the chairs hang still),
-- "up" when nothing holds it down (libs/spiders.lua)
function Obstacle:weigh(dt, rides)
  local o, tie = self.o, self.o.tie
  tie[o.side] = rides
  if o.side < 0 then return end -- once for the two of them
  local function to(v, want, speed) return v < want and math.min(want, v + speed * dt) or math.max(want, v - speed * dt) end
  local range, a, b = TWINS[o.ch], tie[1], tie[-1]
  if tie.house or not a and not b then tie.d = to(tie.d, 0, T.settle)
  elseif a ~= b then tie.d = to(tie.d, a and range or -range, T.sink) end
  tie.lift = to(tie.lift, tie.house == "up" and range or tie.house == "down" and o.ch == "9" and o.y + 20 - o.ground or 0, T.moved)
end

function Obstacle:updateLeaf(dt, rides)
  if rides or self.load > 0 then self.load = self.load + dt end
  if self.load > T.hold + T.gone then self.load = 0 end
  self.solid.y = self.load > T.hold and 1e6 or self.o.y -- folded: nothing there to land on
end

-- seconds into being open (up to T.open), then into being shut
function Obstacle:beat()
  local k = (self.t + (self.o.ch == "N" and T.open or 0)) % (T.open + T.shut)
  if k < T.open then return k end
  return nil, k - T.open
end

-- how hard the rollers drag right now, -1..1: they slow down before they turn
function Obstacle:drag() return math.max(-1, math.min(1, math.sin(self.t / T.rollTime * 2 * math.pi) * 3)) end

-- what it is doing, for its sounds (libs/voices.lua)
function Obstacle:phase()
  local ch = self.o.ch
  if self.o.tie then return "hang" end
  if ch == "e" then return self.load == 0 and "flat" or self.load < T.hold and "bend" or "fold"
  elseif ch == "n" or ch == "N" then
    local open = self:beat()
    return not open and "shut" or open > T.open - T.warn and "tremble" or "open"
  elseif ch == "M" then return self.load > 0 and "throw" or "wait"
  elseif ch == "u" then
    local k = self.t % (T.up + T.fall + T.down + T.rise)
    return k < T.up - 0.35 and "up" or k < T.up and "tremble" or k < T.up + T.fall and "fall" or k < T.up + T.fall + T.down and "down" or "rise"
  elseif ch == "O" then return self.o.k == 0 and self.t / T.wheelTime * 4 % 2 < 1 and "there" or "back" end
  return ch ~= "d" and ch ~= "b" and math.cos(self.t / self.o.time * 2 * math.pi) > 0 and "there" or "back"
end

-- before the frog moves. still: what the frog collides with that doesn't move, in the frog's coordinates; ox, oy: where
-- the obstacle's pane lies in them
function Obstacle:update(dt, player, still, ox, oy)
  local s, feet = self.solid, player.y + player.h
  local function over(x) return player.x + player.w > x + ox and player.x < x + ox + s.w end
  local rides = player.grounded and player.vy >= 0 and math.abs(feet - s.y - oy) < 1 and over(s.x)
  local ch = self.o.ch
  if ch == "e" then return self:updateLeaf(dt, rides)
  elseif ch == "n" or ch == "N" then
    self.t = self.t + dt
    s.y = self:beat() and self.o.y or 1e6
    return
  elseif ch == "M" then
    self.load = math.max(0, self.load - dt)
    self.thrown = self.thrown and self.thrown < THROW[#THROW][1] and self.thrown + dt or nil
    if over(s.x) and player.vy >= 0 and math.abs(feet - s.y - oy) < 1 then
      player:spring(T.spring)
      self.load, self.thrown = 0.2, 0
    end
    return
  elseif ch == "b" then
    self.t = self.t + dt
    local dx = self:drag() * T.roll * dt
    self.turned = self.turned + dx
    if rides then player:moveX(still, dx) end
    return
  end
  if self.o.tie then self:weigh(dt, rides) end
  local x, y = self:at(self.t + dt)
  local dx, dy = x - s.x, y - s.y
  -- coming up under falling feet, it catches them as if they had landed
  local lifts = not rides and dy < 0 and player.vy >= 0 and player.dropTimer <= 0 and over(x) and feet <= s.y + oy + 1 and feet > y + oy
  if rides or lifts then
    local up = y + oy - player.h
    if up < player.y and player:solidAt(still, player.x, up) then return end -- no room over the frog: it waits
    if up > player.y then player:moveY(still, up - player.y) else player.y = up end
    player:moveX(still, dx)
  elseif not s.oneway and over(x) and feet > y + oy and player.y < y + oy + s.h then -- the frog is in the way
    if over(s.x) or dx == 0 then return end
    -- beside it: shoved along, unless there is a wall behind
    player:moveX(still, dx > 0 and x + ox + s.w - player.x or x + ox - player.w - player.x)
    if over(x) then return end
  end
  s.x, s.y, self.t = x, y, self.t + dt
end

-- Which picture in obstacles-moves it shows. The leaf bends under the frog, folds and spreads again; the flower shuts and opens; the cap springs
function Obstacle:moves()
  local ch, many = self.o.ch, MOVES[self.o.ch][2]
  local at
  if ch == "e" then
    local l = self.load
    local left = T.hold + T.gone - l
    if l == 0 then at = 0
    elseif left < 0.36 then at = left < 0.12 and 3 * left / 0.12 or 3 + 8 * (left - 0.12) / 0.24
    else at = l < T.hold and math.min(3, l / 0.03) or math.min(11, 3 + 8 * (l - T.hold) / 0.14) end
  elseif ch == "M" then
    at = 3
    for i = 2, #THROW do
      local a, b = THROW[i - 1], THROW[i]
      if self.thrown and self.thrown >= a[1] and self.thrown < b[1] then at = a[2] + (b[2] - a[2]) * (self.thrown - a[1]) / (b[1] - a[1]) end
    end
  else
    local open, shut = self:beat()
    if open then at = math.max(0, 3 * (1 - (T.open - open) / 0.12)) -- it carries the frog until it is half shut
    else at = math.min(7, 3 + shut / 0.03, 7 * (T.shut - shut) / 0.26) end
  end
  return math.max(0, math.min(many - 1, math.floor(at + 0.5)))
end

function Obstacle:draw()
  local o, s, frame = self.o, self.solid, self.o.frame
  local x, y = s.x + s.w / 2, s.y
  if o.tie then return self:drawTwin(x, y) end
  local sheet, moves = o.sheet, MOVES[o.ch]
  if moves and sheet == "obstacles" then
    sheet, frame = "obstacles-moves", moves[1] + (o.ch == "e" and o.frame ~= SIZES.e["2x1"] and moves[2] or 0) + self:moves()
  else moves = nil end
  if o.ch == "a" or o.ch == "p" or o.ch == "b" then
    local d = o.ch == "b" and 60 or 34
    for i = -d, d, 2 * d do Decor.vine(o.x + o.w / 2 + i, o.top - 8, x + i, y + 4, o.cord, o.fade) end
    if o.ch == "b" then frame = frame + math.floor(self.turned / 11 / (math.pi / 2) * 4) % 4 end
  elseif o.ch == "O" then
    if o.k == 1 then for i = -3, 3, 6 do Decor.vine(o.hub.x + i, o.top - 8, o.hub.x + i, o.hub.y, o.cord, o.fade) end end -- the first one drawn
    Decor.spoke(o.hub.x, o.hub.y, x, y + o.h / 2, o.cord)
    if o.k == 0 then Decor.sprite(o.sheet, frame, o.hub.x, o.hub.y) end
    frame = frame + 1
  elseif o.ch == "n" or o.ch == "N" then
    local open, shut = self:beat()
    y = o.y
    if open and open > T.open - T.warn then x = x + math.floor(open * 30) % 2 end
    if moves then -- its picture is found already
    elseif open then frame = frame + (open > T.open - 0.12 and 1 or 0)
    else frame = frame + (shut > T.shut - 0.15 and 1 or 2) end
    Decor.vine(x + 2, y + 68, x - 3, o.foot, o.stalk, o.fade)
  elseif o.ch == "M" then frame = moves and frame or frame + (self.load > 0.08 and 1 or self.load > 0 and 2 or 0) -- pressed, then sprung up
  elseif o.ch == "u" then
    local k = self.t % (T.up + T.fall + T.down + T.rise)
    if k > T.up - 0.35 and k < T.up then x = x + math.floor(k * 30) % 2 end -- it shivers before it goes
    for d = -1, 1, 2 do Decor.vine(x + d * 12, o.top - 8, x + d * 12, y + 4, o.cord, o.fade) end
  elseif o.ch == "e" then
    y = o.y
    Decor.vine(x + 2, y + 68, x - 3, o.foot, o.stalk, o.fade)
    local l = self.load
    local left = T.hold + T.gone - l
    if not moves then frame = left < 0.12 and l > 0 and frame + 1 or frame + (l == 0 and 0 or l < T.hold and 1 or (l < T.hold + 0.08 or left < 0.24) and 2 or 3) end
    if l > 0 and l < T.hold and left < T.gone + 0.3 then x = x + math.floor(l * 30) % 2 end
  end
  Decor.sprite(sheet, frame, x, y)
end

-- the chairs and lamps, from the sheet of the spiders' house (tools/spriteGen/spider-house.js): its cell, its origin, frames across
local HOUSE = { w = 160, h = 280, ox = 80, oy = 180, wide = 9 }
function Obstacle:drawTwin(x, y)
  local lg, o = love.graphics, self.o
  if not HOUSE.img then HOUSE.img = lg.newImage("sprites/enemies/spider-house.png") HOUSE.quad = lg.newQuad(0, 0, 1, 1, HOUSE.img:getDimensions()) end
  if o.tie.house ~= "down" or o.ch == "8" then for d = -1, 1, 2 do Decor.vine(o.x + o.w / 2 + d * 26, o.top - 8, x + d * 26, y + 2, { 0.62, 0.58, 0.5 }) end end
  local f = o.ch == "8" and (o.side > 0 and 0 or 1) or (o.side > 0 and 2 or 6) + math.floor(self.t * 6) % 4
  local high = math.min(HOUSE.h, HOUSE.oy + o.ground - y) -- a lamp that lies on the net has gone through it: only its roof shows
  HOUSE.quad:setViewport(f % HOUSE.wide * HOUSE.w, math.floor(f / HOUSE.wide) * HOUSE.h, HOUSE.w, high)
  lg.setColor(1, 1, 1)
  lg.draw(HOUSE.img, HOUSE.quad, math.floor(x + 0.5), math.floor(y + 0.5), 0, 1, 1, HOUSE.ox, HOUSE.oy)
end

-- a faint light, so that it is seen where it goes
function Obstacle:light()
  if self.o.ch == "9" then return { x = self.solid.x + self.o.w / 2, y = self.solid.y + 20, radius = 170, color = { 0.95, 0.78, 0.45 } } end
  return { x = self.solid.x + self.o.w / 2, y = (self.solid.y < 1e5 and self.solid.y or self.o.y) + 10, radius = 80, color = { 0.42, 0.42, 0.36 } }
end

return Obstacle

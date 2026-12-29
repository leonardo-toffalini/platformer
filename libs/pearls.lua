local Sound = require("libs.sound")

-- The money: dew pearls. A beaten creature leaves some, and leaf cups hold more (? in a layout; some side by side make one large cup): the
-- tongue tips a cup, once, and they spill. They fall, roll and wobble, and the frog picks them up by coming near. How many it has is
-- under its lights in the corner; it keeps them when it dies. It buys things at the snail's shop (libs/stall.lua).
-- A pearl is in the coordinates of the whole level, as it may roll from one pane into the next.
local Pearls = {}
Pearls.__index = Pearls

local T = {
  cup = 10,                       -- in a cup; a large one has that many for every ? it is made of
  worth = { caterpillar = 1, fly = 2, weevil = 2, beetle = 3, bombardier = 6, nuthatch = 15 }, other = 3, -- what a creature leaves
  gravity = 1000, bounce = 0.45, roll = 130, -- roll: how fast it slows down on the ground
  still = 0.45,                   -- this long after it came out it can't be picked up, so that it is seen
  reach = 62, take = 18,          -- this near it comes to the frog, and is picked up
  pull = 9, speed = 560,          -- how quickly it turns to it, and how fast it comes
  picture = 0.15, tip = 0.05, nudge = 0.055, -- how long a picture of a cup is shown: at rest, tipped, and brushed against
}
Pearls.T = T
local R = 6                                -- half a pearl
local PEARL = { w = 32, h = 32, ox = 16, oy = 16 } -- the sheets, as in tools/spriteGen/pearls/build.py
local CUPS = {
  small = { w = 88, h = 80, ox = 44, oy = 76, half = 26, high = 50, rim = 36 },
  large = { w = 136, h = 124, ox = 68, oy = 118, half = 44, high = 80, rim = 54 },
}
local FULL, NUDGED, TIPPED, EMPTY, PICTURES = 0, 1, 2, 3, 12

local images = {}
local function draw(name, cell, column, row, x, y, dir)
  local s = images[name]
  if not s then
    s = { image = love.graphics.newImage("sprites/pearls/" .. name .. ".png") }
    s.image:setFilter("nearest", "nearest")
    s.quad = love.graphics.newQuad(0, 0, cell.w, cell.h, s.image:getDimensions())
    images[name] = s
  end
  s.quad:setViewport(column * cell.w, row * cell.h, cell.w, cell.h)
  love.graphics.draw(s.image, s.quad, math.floor(x + 0.5), math.floor(y + 0.5), 0, dir or 1, 1, cell.ox, cell.oy)
end

local function overlaps(x, y, w, h, s) return x < s.x + s.w and x + w > s.x and y < s.y + s.h and y + h > s.y end

function Pearls.new(paneW, paneH)
  return setmetatable({ count = 0, loose = {}, gone = {}, pw = paneW, ph = paneH, time = 0, bump = 0, row = 0, since = 9 }, Pearls)
end
-- a new game
function Pearls:clear() self.count, self.loose, self.gone, self.bump = 0, {}, {}, 0 end

---------------------------------------------------------------- the cups

-- a ? of a layout, read from left to right: another cup in the list, or one more for the cup that began just before it
function Pearls.cupAt(list, cells, c, r, x, y)
  local last = list[#list]
  if last and last.row == r and last.column == c - 1 then
    last.n, last.column, last.x, last.size = last.n + 1, c, last.x + (x - last.x) / (last.n + 1), "large"
  else
    last = { n = 1, row = r, column = c, x = x, y = y, size = "small", t = c * 0.4 }
    list[#list + 1] = last
  end
  -- beside a wall it stands a little further away, to have room for its leaf
  last.shift = 0
  if last.size == "small" then
    if cells[r][c - 1] == "#" then last.shift = 14 elseif cells[r][c + 1] == "#" then last.shift = -14 end
  end
end
local function middle(h) return h.x + h.shift end

function Pearls.refill(h) h.taken, h.mode = nil, nil end

function Pearls.box(h)
  local s = CUPS[h.size]
  return { x = middle(h) - s.half, y = h.y - s.high, w = 2 * s.half, h = s.high }
end

-- the cups of a pane, with the frog in its coordinates (or nil): the tongue spills them, and brushing against one makes it sway
function Pearls:cups(pane, dt, frog)
  for _, h in ipairs(pane.hoards) do
    h.t = h.t + dt
    if h.mode and h.t > PICTURES * (h.mode == "tip" and T.tip or T.nudge) then h.mode, h.t = nil, 0 end
    if frog and not h.taken then
      local box = Pearls.box(h)
      local tx, ty, tw, th = frog:getTongueHitbox()
      if tx and overlaps(tx, ty, tw, th, box) then
        h.dir = frog.x + frog.w / 2 <= middle(h) and 1 or -1
        h.taken, h.mode, h.t = true, "tip", 0
        self:spill(pane, middle(h) + h.dir * 8, h.y - CUPS[h.size].rim, h.n * T.cup, h.dir)
        Sound.play("leafFold")
      elseif not h.mode and math.abs(frog.vx) > 60 and overlaps(frog.x, frog.y, frog.w, frog.h, box) then
        if not h.brushed then h.mode, h.t, h.dir = "nudge", 0, frog.vx > 0 and 1 or -1 end
        h.brushed = true
      elseif not overlaps(frog.x, frog.y, frog.w, frog.h, box) then h.brushed = nil end
    end
  end
end

function Pearls.drawCups(pane)
  love.graphics.setColor(1, 1, 1)
  for _, h in ipairs(pane.hoards) do
    local row = h.mode == "tip" and TIPPED or h.mode == "nudge" and NUDGED or h.taken and EMPTY or FULL
    local i = math.floor(h.t / (h.mode == "tip" and T.tip or h.mode == "nudge" and T.nudge or T.picture)) % PICTURES
    draw(h.size, CUPS[h.size], i, row, middle(h), h.y, h.dir)
  end
end

-- a full one shines a little, so that it is seen in the dark
function Pearls.light(h)
  if h.taken then return nil end
  local s = CUPS[h.size]
  return { x = middle(h), y = h.y - s.rim, radius = s.half * 3, color = { 0.42, 0.52, 0.56 } }
end

---------------------------------------------------------------- the pearls

-- n of them jump out at x, y in the pane, more of them to the side dir (0: to both)
function Pearls:spill(pane, x, y, n, dir)
  local random = love.math.random
  for i = 1, n do
    local u = n > 1 and (i - 1) / (n - 1) * 2 - 1 or random() * 2 - 1
    self.loose[#self.loose + 1] = {
      x = pane.gx * self.pw + x + u * 6, y = pane.gy * self.ph + y + (random() - 0.5) * math.min(n, 16),
      vx = dir * 90 + u * (70 + 5 * math.min(n, 16)) + (random() - 0.5) * 40, vy = -190 - 130 * random(),
      t = 0, squash = 0, phase = random() * 5,
    }
  end
end

-- what a creature leaves once it is beaten by the frog. One that comes back while the frog stays about has nothing more on it
local BEATEN = { tumble = true, caught = true, gone = true }
function Pearls:leave(pane, e)
  if e.paid or not e.kind or not BEATEN[e.state] or not (e.lastSwipe or e.swept) then return end
  e.paid = true
  self:spill(pane, e.x + e.w / 2, e.y + e.h / 2, T.worth[e.kind] or T.other, 0)
end

local function wall(pane, x, y, fallenFrom)
  for _, s in ipairs(pane.collision) do
    if overlaps(x - R, y - R, 2 * R, 2 * R, s) and (not s.oneway or fallenFrom and fallenFrom + R <= s.y + 0.5) then return s end
  end
end

-- one of them in the pane it is in, x, y there: true if it can't stay
local function roll(p, pane, x, y, dt)
  p.vy = math.min(p.vy + T.gravity * dt, 620)
  if wall(pane, x, y) then return true end -- it came out inside the ground
  local nx, ny = x + p.vx * dt, y + p.vy * dt
  if wall(pane, nx, y) then nx, p.vx = x, -p.vx * T.bounce end
  local s = wall(pane, nx, ny, p.vy > 0 and y or nil)
  if s then
    if p.vy > 0 then
      ny = math.max(y, math.min(ny, s.y - R - 0.01))
      if p.vy > 70 then p.squash, p.squashed = math.min(1, p.vy / 330), 0 p.vy = -p.vy * T.bounce else p.vy = 0 end
      local slow = T.roll * dt
      p.vx = math.abs(p.vx) <= slow and 0 or p.vx - slow * (p.vx > 0 and 1 or -1)
    else ny, p.vy = y, 0 end
  end
  p.x, p.y = p.x + nx - x, p.y + ny - y
  for _, hz in ipairs(pane.hazards) do if overlaps(nx - 2, ny - 2, 4, 4, hz) then return true end end
end

-- near: the live panes, at: the frog's, frog: nil while it is out of play
function Pearls:update(dt, near, at, frog)
  self.time, self.since, self.bump = self.time + dt, self.since + dt, math.max(0, self.bump - dt / 0.22)
  local fx, fy
  if frog then fx, fy = at.gx * self.pw + frog.x + frog.w / 2, at.gy * self.ph + frog.y + frog.h / 2 end
  local kept, taken = {}, 0
  for _, p in ipairs(self.loose) do
    p.t = p.t + dt
    p.squashed = (p.squashed or 9) + dt
    local pane
    local gx, gy = math.floor(p.x / self.pw), math.floor(p.y / self.ph)
    for _, n in ipairs(near) do if n.pane.gx == gx and n.pane.gy == gy then pane = n.pane end end
    local dx, dy = (fx or p.x) - p.x, (fy or p.y) - p.y
    local far = math.sqrt(dx * dx + dy * dy)
    if frog and p.t > T.still and far < T.reach then p.comes = true end
    if p.comes then -- it comes to the frog, through anything
      if frog then
        local k = math.min(1, T.pull * dt)
        p.vx, p.vy = p.vx + (dx / math.max(1, far) * T.speed - p.vx) * k, p.vy + (dy / math.max(1, far) * T.speed - p.vy) * k
        p.x, p.y = p.x + p.vx * dt, p.y + p.vy * dt
      end
    elseif pane then
      if roll(p, pane, p.x - gx * self.pw, p.y - gy * self.ph, dt) then p.comes = p.t > T.still or nil end -- in thorns, in the ground: not lost
    elseif p.y > at.gy * self.ph + self.ph and math.floor(p.x / self.pw) == at.gx then p.comes = true end -- nor in the water below
    if frog and p.comes and far < T.take then
      taken = taken + 1
      self.gone[#self.gone + 1] = { x = p.x, y = p.y, t = 0 }
    elseif pane or p.comes then kept[#kept + 1] = p end -- what was left in a pane far behind is gone
  end
  self.loose = kept
  if taken > 0 then
    self.row = self.since < 0.6 and math.min(self.row + 1, 9) or 0 -- one soon after another sounds higher
    self.count, self.bump, self.since = self.count + taken, 1, 0
    Sound.play("pearl", 2 ^ (self.row / 12))
  end
  for i = #self.gone, 1, -1 do
    local g = self.gone[i]
    g.t = g.t + dt
    if g.t > 0.25 then table.remove(self.gone, i) end
  end
end

-- which picture: stretched in a fast fall, pressed flat as it lands and trembling after that, and now and then a shine goes over it
local function picture(p, time)
  if p.squashed < 0.45 then
    local k = p.squash * math.cos(p.squashed * 30) * math.exp(-p.squashed * 7)
    return math.max(0, math.min(4, math.floor(2 + 2.4 * k + 0.5)))
  end
  if math.abs(p.vy) > 260 then return 1 end
  local shine = (time + p.phase) % 3.2 / 0.07
  return shine < 4 and 5 + math.floor(shine) or 2
end

function Pearls:draw(at)
  local ox, oy = -at.gx * self.pw, -at.gy * self.ph
  love.graphics.setColor(1, 1, 1)
  for _, p in ipairs(self.loose) do draw("pearl", PEARL, picture(p, self.time), 0, p.x + ox, p.y + oy) end
  for _, g in ipairs(self.gone) do draw("pearl", PEARL, math.min(4, math.floor(g.t / 0.05)), 1, g.x + ox, g.y + oy) end
end

function Pearls:addLights(lights, at)
  for i, p in ipairs(self.loose) do
    if i > 12 then return end
    lights[#lights + 1] = { x = p.x - at.gx * self.pw, y = p.y - at.gy * self.ph, radius = 44, color = { 0.36, 0.44, 0.47 } }
  end
end

local font
function Pearls:drawCount(alpha)
  local lg, was = love.graphics, love.graphics.getFont()
  font = font or lg.newFont(20)
  lg.setColor(1, 1, 1, alpha)
  draw("pearl", PEARL, 0, 2, 32, 74 - math.floor(3 * math.sin(self.bump * math.pi) + 0.5))
  lg.setFont(font)
  lg.setColor(0, 0, 0, 0.6 * alpha) lg.print(self.count, 51, 64)
  lg.setColor(0.9, 0.97, 0.96, alpha) lg.print(self.count, 50, 63)
  lg.setFont(was)
  lg.setColor(1, 1, 1)
end

return Pearls

-- What hurts and doesn't lie still, all of it grown or broken here. Each shows what it is about to do before it does it:
--   H a lash: a cane rooted in a floor or a ceiling. It lies to one side, draws back, and whips over to the other
--   j a reaper: a broken bough with an edge of hooks, swinging on the root it still hangs by
--   V stakes: only their tips show. Something steps on them, they tremble, and then they are up
--   I a horned chestnut: it lets go when something passes below, sticks where it lands, and grows again
--   E a teasel: a head of spines on a stalk. It only stands there, to be bounced on with a poke from above
-- All cost what thorns cost. Those that a poke from above bounces off have a bounceBox. The still thorns: libs/thorns.lua.
local Nudge = require("libs.nudge")
local Decor = require("libs.decor")

local Blade = {}
Blade.__index = Blade

local CELL, COLS, ROWS = 32, 30, 20
local T = {
  long = 96, rest = math.rad(78), back = math.rad(88), -- the lash: how long, how far over it lies, and drawn back
  lie = 1.1, draw = 0.5, whip = 0.2,
  swing = 130,                                         -- the reaper: how far to each side at most
  tremble = 0.5, rise = 0.07, stay = 0.6, sink = 0.35, -- the stakes: a frog that keeps running is just across in time
  tall = 44, tips = 11, notice = 100,                   -- how far they come out, how much shows, how high up they feel a frog
  near = 34, shiver = 0.35, gravity = 1900, fastest = 760, stick = 0.5, crumble = 0.25, gone = 2, grow = 0.6, -- the chestnut
}
-- the first frame of each in sprites/places/blades.png
local LASH, REAPER, GREY, STAKES, NUT, TEASEL = 0, 18, 28, 38, 46, 51
local WILDS = { STAKES = 28, NUT = 36, TEASEL = 41, all = 42 } -- in blades-wilds.png, for each kit of libs/looks.lua
local HEADS, FOOT, NECK, STEM = 9, 13, 44, 42 -- in teasel.png: how many heads, the first foot; how far below the middle of the head the stem begins, and how long a stretch of it is at most
local LASH_FRAMES, REAPER_STEP = 9, math.rad(6)

-- the blades in a pane's cells, in screen pixels. waterY: where the water stands, if there is any
function Blade.find(cells, look, waterY, nudges)
  look = look or {}
  local found = {}
  local function at(c, r) return cells[r] and cells[r][c] end
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    local ch = at(c, r)
    local o = { ch = ch, x = c * CELL + CELL / 2, y = r * CELL + CELL / 2, grey = look.grey, kit = look.kit }
    local dx, dy = Nudge.at(cells, nudges, c, r) -- how far off its cell it is
    o.x, o.y = o.x + dx, o.y + dy
    local top, n = r, r + 1 -- the ceiling over it, and what is below it
    while top > 0 and at(c, top - 1) ~= "#" do top = top - 1 end
    while n < ROWS and at(c, n) ~= "#" and not (ch == "I" and at(c, n) == "=") do n = n + 1 end
    o.top, o.ground = top * CELL, n * CELL
    if ch == "H" then
      local floor = at(c, r + 1) == "#"
      assert(floor or at(c, r - 1) == "#", ("a lash needs a floor or a ceiling (column %d, row %d)"):format(c, r))
      o.up = floor and 1 or -1
      o.y = (floor and (r + 1) * CELL or r * CELL) + dy
    elseif ch == "j" then
      local function free(d) local k = 0 while at(c + d * (k + 1), r) and at(c + d * (k + 1), r) ~= "#" do k = k + 1 end return k * CELL end
      o.len = (r + 1) * CELL + dy - o.top
      assert(o.len - dy >= 4 * CELL, ("a reaper needs four cells to hang (column %d, row %d)"):format(c, r))
      o.angle = math.asin(math.min(T.swing, free(-1) - 20 + dx, free(1) - 20 - dx, o.len * 0.75) / o.len)
      o.time = 1.4 + o.len / 160
    elseif ch == "V" then
      if at(c - 1, r) == "V" then o = nil
      else
        local w = 1
        while at(c + w, r) == "V" do w = w + 1 end
        for i = 0, w - 1 do assert(at(c + i, r + 1) == "#", ("stakes need ground (column %d, row %d)"):format(c + i, r)) end
        o.x, o.y, o.w = c * CELL, (r + 1) * CELL, w
      end
    elseif ch == "I" then
      if n == ROWS then o.water = waterY end
    elseif ch ~= "E" then o = nil end
    found[#found + 1] = o
  end end
  return found
end

function Blade.new(o)
  local self = setmetatable({ o = o, t = 0, state = "wait", side = -1, y = o.y, vy = 0, bob = 0 }, Blade)
  if o.ch == "j" then self.t = o.x * 0.013 elseif o.ch == "H" then self.t = o.x * 0.007 % T.lie end -- two in a pane keep their own time
  return self
end

-- the box (x, y, w, h) and the round spot at cx, cy
local function meets(x, y, w, h, cx, cy, r)
  local dx, dy = cx - math.max(x, math.min(cx, x + w)), cy - math.max(y, math.min(cy, y + h))
  return dx * dx + dy * dy < r * r
end

-- which way the lash points: 0 straight out, minus to the left
function Blade:lashAngle()
  local k = self.t - T.lie
  if k < 0 then return self.side * T.rest end
  if k < T.draw then return self.side * (T.rest + (T.back - T.rest) * math.min(1, k / T.draw * 2)) end
  k = math.min(1, (k - T.draw) / T.whip)
  return self.side * (T.back - (T.back + T.rest) * k * k * (3 - 2 * k))
end
function Blade:reaperAngle() return self.o.angle * math.sin(self.t / self.o.time * 2 * math.pi) end

-- the spots that hurt right now, as cx, cy, r one after the other
function Blade:spots()
  local o, s = self.o, {}
  local function spot(x, y, r) s[#s + 1] = x s[#s + 1] = y s[#s + 1] = r end
  if o.ch == "H" then
    local a = self:lashAngle()
    for d = 12, T.long, 12 do spot(o.x + math.sin(a) * d, o.y - o.up * math.cos(a) * d, 6) end
  elseif o.ch == "j" then
    local a = self:reaperAngle()
    for i = -1, 1 do
      local x, y = i * 24, o.len - 10 - math.abs(i) * 9
      spot(o.x + math.cos(a) * x + math.sin(a) * y, o.top - math.sin(a) * x + math.cos(a) * y, 9)
    end
  elseif o.ch == "E" then spot(o.x, o.y + self.bob, 13)
  elseif o.ch == "I" and (self.state == "wait" or self.state == "shiver" or self.state == "fall" or self.state == "stick") then spot(o.x, self.y, 11) end
  return s
end

-- how far the stakes are out
function Blade:height()
  if self.state == "rise" then return T.tips + (T.tall - T.tips) * math.min(1, self.t / T.rise)
  elseif self.state == "stay" then return T.tall
  elseif self.state == "sink" then return T.tall + (T.tips - T.tall) * math.min(1, self.t / T.sink) end
  return T.tips
end

function Blade:hurts(p)
  local x, y, w, h = p.x + 3, p.y + 3, p.w - 6, p.h - 6
  if self.o.ch == "V" then
    local tall = self:height()
    return self.state ~= "wait" and tall > 14 and x + w > self.o.x + 3 and x < self.o.x + self.o.w * CELL - 3 and y + h > self.o.y - tall and y < self.o.y
  end
  local s = self:spots()
  for i = 1, #s, 3 do if meets(x, y, w, h, s[i], s[i + 1], s[i + 2]) then return true end end
  return false
end

-- where a poke from above bounces off it, or nil
function Blade:bounceBox()
  local o = self.o
  if o.ch == "V" then
    local tall = self:height()
    return tall > 14 and { x = o.x, y = o.y - tall, w = o.w * CELL, h = tall } or nil
  elseif o.ch == "H" then return nil end
  local s = self:spots()
  if #s == 0 then return nil end
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for i = 1, #s, 3 do x0, y0, x1, y1 = math.min(x0, s[i] - s[i + 2]), math.min(y0, s[i + 1] - s[i + 2]), math.max(x1, s[i] + s[i + 2]), math.max(y1, s[i + 1] + s[i + 2]) end
  return { x = x0, y = y0, w = x1 - x0, h = y1 - y0 }
end
function Blade:bounced() self.dip = 0.4 end

-- what it is doing, for its sounds (libs/voices.lua)
function Blade:phase()
  if self.o.ch == "H" then return self.t < T.lie and "lie" or self.t < T.lie + T.draw and "draw" or "whip" end
  if self.o.ch == "j" then return math.cos(self.t / self.o.time * 2 * math.pi) > 0 and "there" or "back" end
  return self.state
end

-- everywhere it can ever hurt: no place in there is one to come back to
function Blade:reach()
  local o = self.o
  if o.ch == "H" then return { x = o.x - T.long, y = o.up > 0 and o.y - T.long or o.y, w = 2 * T.long, h = T.long }
  elseif o.ch == "j" then
    local dx = math.sin(o.angle) * o.len + 36
    local high = math.cos(o.angle) * o.len - 50
    return { x = o.x - dx, y = o.top + high, w = 2 * dx, h = o.len - high }
  elseif o.ch == "V" then return { x = o.x, y = o.y - T.tall, w = o.w * CELL, h = T.tall }
  elseif o.ch == "I" then return { x = o.x - 14, y = o.y - 14, w = 28, h = (o.water or o.ground) - o.y + 14 } end
  return { x = o.x - 16, y = o.y - 16, w = 32, h = 32 }
end

-- p: the frog, in the pane's coordinates
function Blade:update(dt, p)
  local o = self.o
  self.t = self.t + dt
  local function go(state) self.state, self.t = state, 0 end
  if o.ch == "H" then
    if self.t >= T.lie + T.draw + T.whip then self.t, self.side = 0, -self.side end
  elseif o.ch == "V" then
    if self.state == "wait" then
      local feet = p.y + p.h
      if p.x + p.w > o.x and p.x < o.x + o.w * CELL and feet <= o.y + 1 and feet > o.y - T.notice and p.vy >= 0 then go("tremble") end
    elseif self.state == "tremble" and self.t >= T.tremble then go("rise")
    elseif self.state == "rise" and self.t >= T.rise then go("stay")
    elseif self.state == "stay" and self.t >= T.stay then go("sink")
    elseif self.state == "sink" and self.t >= T.sink then go("wait") end
  elseif o.ch == "I" then
    if self.state == "wait" then
      if math.abs(p.x + p.w / 2 - o.x) < T.near and p.y > o.y and p.y < o.ground then go("shiver") end
    elseif self.state == "shiver" and self.t >= T.shiver then go("fall") self.vy = 0
    elseif self.state == "fall" then
      self.vy = math.min(T.fastest, self.vy + T.gravity * dt)
      self.y = self.y + self.vy * dt
      if self.y > (o.water or 1e9) + 12 or o.ground >= ROWS * CELL and self.y > o.ground + 20 then go("gone")
      elseif o.ground < ROWS * CELL and self.y >= o.ground - 10 then self.y = o.ground - 10 go("stick") end
    elseif self.state == "stick" and self.t >= T.stick then go("crumble")
    elseif self.state == "crumble" and self.t >= T.crumble then go("gone")
    elseif self.state == "gone" and self.t >= T.gone then self.y = o.y go("grow")
    elseif self.state == "grow" and self.t >= T.grow then go("wait") end
  elseif o.ch == "E" then
    self.dip = math.max(0, (self.dip or 0) - dt)
    self.bob = math.sin(self.dip * 32) * self.dip * 24
  end
end

function Blade:draw()
  local o = self.o
  local kit, cord = o.kit, Decor.CORDS[o.kit]
  local function sprite(frame, x, y, flip) Decor.sprite(kit and "blades-wilds" or "blades", frame + (kit or 0) * WILDS.all, x, y, flip) end
  local STAKES, NUT = kit and WILDS.STAKES or STAKES, kit and WILDS.NUT or NUT
  if o.ch == "H" then
    local first, k, frame = LASH + (o.up > 0 and 0 or LASH_FRAMES), self.t - T.lie, 0
    local x = o.x
    if k >= T.draw then frame = 2 + math.min(6, math.floor((k - T.draw) / T.whip * 7))
    elseif k >= 0 then frame = 1 x = x + (k > 0.15 and math.floor(k * 30) % 2 or 0) end
    sprite(first + frame, x, o.y, self.side < 0)
  elseif o.ch == "j" then
    local a = self:reaperAngle()
    local x, y = o.x + math.sin(a) * (o.len - 34), o.top + math.cos(a) * (o.len - 34)
    Decor.vine(o.x - 2, o.top - 8, x - 2, y, cord) Decor.vine(o.x + 2, o.top - 8, x + 2, y, cord)
    sprite((o.grey and GREY or REAPER) + math.min(9, math.floor(math.abs(a) / REAPER_STEP + 0.5)), x, y, a < 0)
  elseif o.ch == "V" then
    local tall = self:height()
    local shiver = self.state == "tremble"
    for i = 0, o.w - 1 do
      local x, kind = o.x + (i + 0.5) * CELL + (shiver and math.floor(self.t * 30 + i) % 2 or 0), (i + math.floor(o.x / CELL)) % 2
      if kit then sprite(STAKES + (shiver and 1 or tall > 34 and 3 or tall > 14 and 2 or 0) + kind * 4, x, o.y)
      else -- a picture for every 3 pixels that they are out, from 14 on
        Decor.sprite("stakes", math.max(0, math.min(11, math.floor(((shiver and 17 or tall) - 14) / 3 + 0.5))) + kind * 12, x, o.y)
      end
    end
  elseif o.ch == "I" then
    if self.state == "wait" or self.state == "shiver" or self.state == "grow" then Decor.vine(o.x, o.top - 8, o.x, o.y - 8, cord) end
    if self.state == "grow" then sprite(NUT + (self.t < T.grow / 2 and 3 or 4), o.x, o.y)
    elseif self.state ~= "gone" then
      sprite(NUT + (self.state == "stick" and 1 or self.state == "crumble" and 2 or 0), o.x + (self.state == "shiver" and math.floor(self.t * 30) % 2 * 2 - 1 or 0), self.y)
    end
  elseif not kit and not o.grey then -- the first level's stands on a thick stem (tools/spriteGen/teasel.js), so that nobody takes it for floating
    local top, seed = o.y + NECK, math.floor(o.x / CELL)
    local n = math.max(0, math.ceil((o.ground - top - 18) / STEM)) -- so many stretches, each with its knot over the top of the one below
    if o.ground < ROWS * CELL then Decor.sprite("teasel", FOOT + seed % 2, o.x, o.ground) else n = n + 1 end -- or it goes on out of sight
    local step = (o.ground < ROWS * CELL and o.ground - 18 - top or n * STEM) / math.max(1, n)
    for i = n, 2, -1 do Decor.sprite("teasel", HEADS + (i + seed) % 4, o.x, top + i * step) end
    if n > 0 then Decor.sprite("teasel", HEADS + (1 + seed) % 4, o.x, top + step, nil, nil, nil, nil, math.floor(step)) end -- none of it behind the neck, which bends
    Decor.sprite("teasel", math.max(0, math.min(HEADS - 1, math.floor(self.bob / 2.5 + 4.5))), o.x, o.y)
  else
    Decor.vine(o.x, o.y + 40, o.x - 3, o.ground + 6, o.grey and { 0.25, 0.32, 0.235 } or { 0.12, 0.275, 0.22 })
    sprite(kit and WILDS.TEASEL or TEASEL + (o.grey and 1 or 0), o.x, o.y + self.bob)
  end
end

-- the same faint light the thorns have, so that it is seen in time
function Blade:light()
  local o, s = self.o, self:spots()
  local n = #s
  return { x = o.ch == "V" and o.x + o.w * CELL / 2 or s[n - 2] or o.x, y = o.ch == "V" and o.y - 14 or s[n - 1] or o.y, radius = o.ch == "V" and 40 + o.w * 14 or 80, color = { 0.5, 0.42, 0.34 } }
end

function Blade:drawDebug()
  love.graphics.setColor(1, 0.47, 0)
  local s = self:spots()
  for i = 1, #s, 3 do love.graphics.circle("line", s[i], s[i + 1], s[i + 2]) end
  if self.o.ch == "V" then local t = self:height() love.graphics.rectangle("line", self.o.x, self.o.y - t, self.o.w * CELL, t) end
  love.graphics.setColor(1, 1, 1)
end

return Blade

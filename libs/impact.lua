-- What it feels like to land a hit: time stops, the creature turns white and is pressed flat, a cut of light goes through
-- it, the view jolts along the tongue, and when time runs on, drops of its light burst out behind it, fall, and are drunk.
-- The final blow to an elite or a boss (elite = true on its class, as in libs/tock.lua) is bigger: the world goes dark, its
-- light is torn out in its own shape and swallowed, and what is left stays dark for a while.
-- Designed as 1, with the drops of 2, and 3 in concept/vfx/hit.
local Impact = {}
Impact.__index = Impact
local sin, cos, floor, ceil, sqrt, exp, min, max, pi = math.sin, math.cos, math.floor, math.ceil, math.sqrt, math.exp, math.min, math.max, math.pi

local function hex(s) return { tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255 } end
local WHITE, INK, AMBER, RUST, LIME, MOSS, PALE, HOLLOW = hex("#ffffff"), hex("#2a1420"), hex("#ffc848"), hex("#b8481c"),
  hex("#a8e03c"), hex("#7cb82c"), hex("#f4ffc0"), hex("#0d0f1f")

-- seconds and pixels
local WOUND = { freeze = 0.06, slow = 0, kick = 5, drops = 9 }
local HEAVY = { freeze = 0.11, slow = 0.1, kick = 9, drops = 20 } -- kills, or turns a boss over
local FINAL = { freeze = 0.13, slow = 0.22, kick = 6, drops = 0, dim = 0.8 }
local STOP = { poke = 0.035, swipe = 0.07 } -- the least freeze of a hit on anything; a poke that hurts a creature goes by the above
local AGAIN = 0.03        -- the freeze for the next creature the same attack hits
local LIGHTEN = 0.22      -- the final blow: the world comes back over this long
local SWALLOW = 0.26      -- the light on its way to the mouth...
local ECHO = 0.016        -- ...each of the copies behind it this much later
local REFILL = 0.9        -- the darkness on what is left fades over this long
local LIFE = 1.6
local SIZE = 640          -- of the canvases: every creature's picture fits, turned any way
local shader, scratch     -- made when first needed: tests load this file without graphics

local function random(a, b) return a + (b - a) * love.math.random() end

Impact.WOUND, Impact.HEAVY, Impact.FINAL, Impact.STOP = WOUND, HEAVY, FINAL, STOP

function Impact.new() return setmetatable({ hits = {}, drops = {} }, Impact) end
function Impact:clear() self.hits, self.drops, self.last = {}, {}, nil end

-- into the coordinates of another pane, with the frog
function Impact:shift(dx, dy)
  for _, list in ipairs({ self.hits, self.drops }) do for _, p in ipairs(list) do p.x, p.y = p.x + dx, p.y + dy end end
  for _, d in ipairs(self.drops) do if d.fromX then d.fromX, d.fromY = d.fromX + dx, d.fromY + dy end end
end

-- the tongue hits e, of that pane, at x, y going along dx, dy (length 1). final: the last blow to an
-- elite. again: the same attack already hit another, so it barely freezes, or a row of them would stutter. Says how long
-- the game should freeze
function Impact:land(e, pane, x, y, dx, dy, heavy, again, final)
  local kind = final and FINAL or heavy and HEAVY or WOUND
  local h = { e = e, pane = pane, x = x, y = y, dx = dx, dy = dy, heavy = heavy, final = final, dead = e.hp and e.hp <= 0, t = 0,
    freeze = again and not final and AGAIN or kind.freeze, slow = kind.slow, kick = kind.kick, dim = kind.dim }
  for i = #self.hits, 1, -1 do if self.hits[i].e == e then table.remove(self.hits, i) end end
  self.hits[#self.hits + 1] = h
  self.last = h
  local angle = math.atan2(dy, dx)
  for i = 1, kind.drops do
    local a, v, ahead = angle + random(-0.75, 0.45) * (dx < 0 and -1 or 1), random(170, heavy and 560 or 460), random(0.01, 0.05)
    self.drops[#self.drops + 1] = { x = x + dx * 14 + cos(a) * v * ahead, y = y + dy * 14 + sin(a) * v * ahead, vx = cos(a) * v, vy = sin(a) * v - 100,
      r = random(1.2, 2.6) * (i % 5 == 0 and 1.6 or 1), amber = i % 3 == 0, wait = random(0.12, 0.3), t = -h.freeze }
  end
  return h.freeze
end

-- how fast the world runs: slowly for a moment after a heavy hit
function Impact:speed()
  local h = self.last
  local t = h and h.t - h.freeze
  if not h or t < 0 or t >= h.slow then return 1 end
  return 0.3 + 0.7 * (t / h.slow) ^ 2
end

-- dt: real time, which goes on through the freeze. mx, my: the frog's mouth. solids: what the drops land on
function Impact:update(dt, frozen, mx, my, solids)
  self.mx, self.my = mx, my
  for i = #self.hits, 1, -1 do
    local h = self.hits[i]
    h.t = h.t + dt
    if h.t > LIFE then table.remove(self.hits, i) end
  end
  if frozen then return end
  dt = dt * self:speed()
  for i = #self.drops, 1, -1 do
    local d = self.drops[i]
    d.t = max(0, d.t) + dt
    if d.fromX then -- drunk
      local k = min(1, d.t / 0.2)
      d.lastX, d.lastY = d.x, d.y
      d.x, d.y = d.fromX + (mx - d.fromX) * k * k, d.fromY + (my - d.fromY) * k * k - 26 * sin(pi * k * k)
      if k >= 1 then table.remove(self.drops, i) end
    elseif d.landed then
      if d.t > d.wait then d.fromX, d.fromY, d.t = d.x, d.y, 0 end
    else
      d.vx, d.vy = d.vx * (1 - 1.6 * dt), d.vy + 1100 * dt
      d.x, d.y = d.x + d.vx * dt, d.y + d.vy * dt
      for _, s in ipairs(solids) do
        if d.x >= s.x and d.x < s.x + s.w and d.y >= s.y and d.y < s.y + s.h then
          if d.vy > 0 and d.y - d.vy * dt <= s.y + 4 then d.landed, d.y, d.t = true, s.y, 0 -- lies on it
          else d.fromX, d.fromY, d.t = d.x, d.y, 0 end -- a wall
          break
        end
      end
      if not d.landed and not d.fromX and d.t > 0.45 then d.fromX, d.fromY, d.t = d.x, d.y, 0 end
    end
  end
end

-- the jolt of the view, along the tongue and back
function Impact:jolt()
  local h = self.last
  if not h or h.t > 0.3 then return 0, 0 end
  local k = h.kick * exp(-h.t * 13) * cos(h.t * 38)
  return h.dx * k, h.dy * k
end

-- how dark the world is around an elite that just got its final blow, 0 to 1
function Impact:dark()
  local a = 0
  for _, h in ipairs(self.hits) do if h.dim then a = max(a, h.dim * min(1, max(0, 1 - (h.t - h.freeze) / LIGHTEN))) end end
  return a
end

---------------------------------------------------------------- drawing

local function disc(x, y, r)
  x, y = floor(x + 0.5), floor(y + 0.5)
  for v = -ceil(r), ceil(r) do
    local w = r * r + 0.2 - v * v
    if w >= 0 then w = floor(sqrt(w)) love.graphics.rectangle("fill", x - w, y + v, 2 * w + 1, 1) end
  end
end

-- a creature that was just hit is pressed flat along the blow and trembles while time stands still, then springs back.
-- Not an elite: it is too big for that, and may draw more than its body. A mob that stays where it is beaten (stays, as in
-- libs/caterpillar.lua) flattens by itself, and only trembles here
local function squeeze(h)
  local e, t = h.e, h.t - h.freeze
  if e.elite or t > 0.22 then return end
  if h.dead and e.stays then if t < 0 then love.graphics.translate(floor(h.t * 60) % 2 == 0 and 2 or -2, 0) end return end
  local s, push = 0.24, 0
  if t < 0 then push = 3 + (floor(h.t * 60) % 2 == 0 and 2 or -2) else s = s * exp(-t * 14) * cos(t * 42) end
  local x, y = e.x + e.w / 2, e.y + (h.dead and e.h / 2 or e.h)
  local lg = love.graphics
  lg.translate(x + floor(h.dx * push + 0.5), y + floor((h.dead and h.dy or 0) * push + 0.5))
  if math.abs(h.dx) > 0.5 then lg.scale(1 - s, 1 + s * 0.7) else lg.scale(1 + s * 0.7, 1 - s) end
  lg.translate(-x, -y)
end

function Impact:drawEnemy(e)
  for _, h in ipairs(self.hits) do
    if h.e == e then
      love.graphics.push()
      squeeze(h)
      e:draw()
      love.graphics.pop()
      return
    end
  end
  e:draw()
end

-- the middle of it, or of the piece of it that was hit (found, as in libs/latch.lua)
local function middle(e)
  e = e.found or e
  return floor(e.x + e.w / 2), floor(e.y + e.h / 2)
end

-- the creature all in white, in the middle of a canvas
local function outline(h, canvas)
  local lg, e = love.graphics, h.e
  shader = shader or lg.newShader("vec4 effect(vec4 c, Image t, vec2 p, vec2 s) { return vec4(1.0, 1.0, 1.0, Texel(t, p).a * c.a); }")
  lg.push("all")
  lg.setCanvas(canvas)
  lg.clear(0, 0, 0, 0)
  lg.origin()
  local x, y = middle(e)
  lg.translate(SIZE / 2 - x, SIZE / 2 - y)
  squeeze(h)
  lg.setShader(shader)
  e.outlined = true -- only the creature: not its doors or its pool (libs/boss.lua)
  if e.drawBody then e:drawBody() else e:draw() end
  e.outlined = nil
  lg.pop()
end

-- all of it in one color c, a: 0 to 1
local function tint(h, c, a)
  if a <= 0 then return end
  local lg, e = love.graphics, h.e
  scratch = scratch or lg.newCanvas(SIZE, SIZE)
  outline(h, scratch)
  lg.setBlendMode("alpha", "premultiplied")
  lg.setColor(c[1] * a, c[2] * a, c[3] * a, a)
  local x, y = middle(e)
  lg.draw(scratch, x - SIZE / 2, y - SIZE / 2)
  lg.setBlendMode("alpha")
end

local function glow(lighting, x, y, radius, r, g, b, a)
  love.graphics.setBlendMode("add")
  lighting:glowAt(x, y, radius, r, g, b, a)
  love.graphics.setBlendMode("alpha")
end

-- one clean cut through it, and a short one across
local function drawCut(h, lighting)
  local last = h.freeze + 0.05
  if h.t >= last then return end
  local angle, side, size, k = math.atan2(h.dy, h.dx), h.dx < 0 and -1 or 1, h.heavy and 1.45 or 1, h.t / last
  local function cut(a, long, back, thick, c)
    love.graphics.setColor(c[1], c[2], c[3])
    for i = 0, long * size do
      local r = thick * size * sin(pi * (i / (long * size)) ^ 0.7) * (1 - k * k)
      if r > 0.3 then disc(h.x + cos(a) * (i - back * size), h.y + sin(a) * (i - back * size), r) end
    end
  end
  glow(lighting, h.x + h.dx * 14, h.y + h.dy * 14, 44 * size, 1, 0.8, 0.4, 0.7 * (1 - k))
  local a, b = angle - 0.32 * side, angle + 1.58 * side
  cut(a, 112, 34, 4, AMBER) cut(b, 62, 31, 2.8, AMBER)
  cut(a, 108, 32, 2.6, WHITE) cut(b, 58, 29, 1.6, WHITE)
end

-- the light of a beaten elite, in its own shape, on its way into the mouth
local function drawLight(self, h, lighting)
  local t = h.t - h.freeze
  if not h.light or t < 0 or t > SWALLOW + 5 * ECHO then return end
  for i = 5, 0, -1 do
    local k = (t - i * ECHO) / SWALLOW
    if k > 0 and k < 1 then
      k = k * k * (3 - 2 * k)
      local x, y = h.lightX + (self.mx - h.lightX) * k, h.lightY + (self.my - h.lightY) * k - 20 * sin(pi * k)
      local s, c = 1 - 0.86 * k, i == 0 and PALE or i < 3 and LIME or AMBER
      love.graphics.setColor(c[1], c[2], c[3], i == 0 and 1 or 0.5 - i * 0.06)
      love.graphics.draw(h.light, floor(x), floor(y), 0, s * (1 + 0.5 * sin(pi * k)), s * (1 - 0.3 * sin(pi * k)), SIZE / 2, SIZE / 2)
      if i == 0 then glow(lighting, x, y, 46 * s + 14, 0.75, 0.95, 0.35, 0.55) end
    end
  end
end

local function drawDrop(d, lighting)
  local lg = love.graphics
  local c, shade = d.amber and AMBER or LIME, d.amber and RUST or MOSS
  if d.landed and not d.fromX then
    local w = floor(d.r * 2 + min(1, d.t / 0.06) * d.r * 2)
    lg.setColor(shade[1], shade[2], shade[3]) lg.rectangle("fill", floor(d.x - w / 2), floor(d.y), w, 2)
    lg.setColor(c[1], c[2], c[3]) lg.rectangle("fill", floor(d.x - w / 2) + 1, floor(d.y) - 1, w - 2, 2)
    if d.r > 2 then glow(lighting, d.x, d.y, 14, 0.6, 0.8, 0.25, 0.35) end
    return
  end
  local bx, by = d.vx * 0.04, d.vy * 0.04 -- its tail
  if d.fromX then bx, by = d.x - (d.lastX or d.x), d.y - (d.lastY or d.y) end
  local n = min(9, ceil(sqrt(bx * bx + by * by) / max(1, d.r))) -- no more discs than it takes to look whole
  for pass = 1, 2 do
    for i = n, 0, -1 do
      local u = i / max(1, n)
      local k = pass == 1 and shade or u < 0.3 and PALE or c
      lg.setColor(k[1], k[2], k[3])
      if pass == 1 then disc(d.x - bx * u, d.y - by * u + 1, d.r * (1 - 0.8 * u))
      else disc(d.x - bx * u, d.y - by * u, max(0.5, d.r * (1 - 0.7 * u) - (u < 0.3 and 1 or 0))) end
    end
  end
end

-- unlit, over the lit scene. ox, oy: the frog's pane on screen; offsetOf(pane): where another pane lies from it, or nil
function Impact:draw(lighting, ox, oy, offsetOf)
  local lg = love.graphics
  lg.push()
  lg.translate(ox, oy)
  for _, h in ipairs(self.hits) do
    local px, py = offsetOf(h.pane)
    local t = h.t - h.freeze
    if px then
      lg.push()
      lg.translate(px, py)
      if h.final then
        if t < 0 then
          tint(h, PALE, 1)
          h.light = h.light or lg.newCanvas(SIZE, SIZE)
          outline(h, h.light)
          local x, y = middle(h.e)
          h.lightX, h.lightY = x + px, y + py
        else tint(h, HOLLOW, 0.9 * max(0, 1 - t / REFILL)) end
      elseif h.t < h.freeze * 0.7 then tint(h, WHITE, h.e.flash or 1)
      elseif t < 0.02 then tint(h, INK, 0.85)
      elseif t < 0.06 then tint(h, AMBER, 0.6) end
      lg.pop()
    end
    if h.final then drawLight(self, h, lighting) else drawCut(h, lighting) end
  end
  for _, d in ipairs(self.drops) do if d.t >= 0 then drawDrop(d, lighting) end end -- held back until time runs again
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Impact

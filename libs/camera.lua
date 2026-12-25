-- Where the view is. It holds still while the frog fights, hops about or drops to the next shelf, and glides after it only
-- once it really goes somewhere: runs on, falls further, or stands clearly higher or lower than before. It looks past a side of the
-- frog's pane only where there is a way through nearby, so it never shows what lies behind solid wood.
local Camera = {}
Camera.__index = Camera

local T = {
  aside = 200,     -- the frog may go this far to the sides of the middle of the view before the view comes along
  standing = 130,  -- the same up and down, on the ground: more than from one shelf to the next (96)
  below = 130,     -- and falling
  above = 200,     -- and jumping: more than a jump, and so little that the frog stays in sight
  glide = 0.3,     -- about how many seconds it takes to get there
  fallGlide = 0.22, -- while it follows a fall
  near = 56,       -- it looks through an opening once the frog is this many pixels from being level with it
  far = 300,       -- and stops when the frog is this far away: much more, so that it doesn't go to and fro beside one
  edge = 90,       -- the frog never gets closer than this to the edge of the view, if the view can help it
}

function Camera.new(w, h)
  -- x, y: the view's top-left, in the coordinates of the frog's pane; gx, gy: where it glides to
  return setmetatable({ w = w, h = h, x = 0, y = 0, gx = 0, gy = 0, vx = 0, vy = 0, ground = 0, snap = true }, Camera)
end

-- the frog is in another pane: all moves into its coordinates
function Camera:shift(dx, dy)
  self.x, self.gx = self.x + dx, self.gx + dx
  self.y, self.gy, self.ground = self.y + dy, self.gy + dy, self.ground + dy
end

-- whether any of the pane that lies at ox, oy is in view
function Camera:shows(ox, oy, margin) return math.abs(ox - self.x) < self.w + (margin or 0) and math.abs(oy - self.y) < self.h + (margin or 0) end

-- the nearest opening's distance from the frog along the edge toward dx, dy
local function away(openings, dx, dy, along)
  local best = math.huge
  for _, o in ipairs(openings(dx, dy)) do best = math.min(best, math.max(o[1] - along, along - o[2], 0)) end
  return best
end

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

-- glides from x toward goal, starting and ending softly (a critically damped spring). v: its speed so far
local function glide(x, goal, v, time, dt)
  local k = 2 / time
  local d, e = x - goal, math.exp(-k * dt)
  local c = v + k * d
  return goal + (d + c * dt) * e, (v - c * k * dt) * e
end

-- frog: the player. openings(dx, dy): the openings in that edge of its pane (Room:openings).
-- held: { x, y } where the view has to be now, whatever the frog does (a boss's room), or nil
function Camera:update(dt, frog, openings, held)
  local cx, cy = frog.x + frog.w / 2, frog.y + frog.h / 2
  if self.snap then
    self.gx, self.gy, self.vx, self.vy, self.ground, self.running, self.moving = 0, 0, 0, 0, cy, nil, nil
  end
  if frog.grounded then self.ground = cy end
  if held then
    self.gx, self.gy, self.running, self.moving = held[1], held[2], nil, nil
  else
    -- how far it may look: out of a side where it already does it goes on for longer
    local function open(dx, dy, along, looking, ready)
      local d = away(openings, dx, dy, along)
      return ready and d <= T.near or looking and d <= T.far
    end
    -- down a hole only from beside it or on the way in, not in a jump across
    local into = self.snap or frog.grounded or cy > self.ground + 8
    local left = open(-1, 0, cy, self.gx < -1, true) and -self.w or 0
    local right = open(1, 0, cy, self.gx > 1, true) and self.w or 0
    local up = open(0, -1, cx, self.gy < -1, true) and -self.h or 0
    local down = open(0, 1, cx, self.gy > 1, into) and self.h or 0

    -- to the sides: once the frog leaves the middle the view goes with it, until it stops or turns round
    local mx, my = cx - self.w / 2, cy - self.h / 2 -- with the frog in the middle
    local off = mx - self.gx
    if self.running and frog.vx * self.running < 30 then self.running = nil end
    if math.abs(off) > T.aside then self.running = off > 0 and 1 or -1 end
    if self.running or self.snap then self.gx = mx end
    self.gx = clamp(self.gx, left, right)

    -- up and down: at once where the frog stands, but in the air only if it goes further than a jump
    off = my - self.gy
    if self.moving and (frog.grounded or frog.vy * self.moving <= 0) then
      if frog.grounded then self.gy = my end
      self.moving = nil
    end
    if frog.grounded then
      if math.abs(off) > T.standing then self.gy = my end
    elseif frog.vy > 0 and off > T.below then self.moving = 1
    elseif frog.vy < 0 and off < -T.above then self.moving = -1 end
    if self.moving or self.snap then self.gy = my end
    self.gy = clamp(self.gy, up, down)
  end
  if self.snap then self.x, self.y, self.snap = self.gx, self.gy, false return end

  self.x, self.vx = glide(self.x, self.gx, self.vx, T.glide, dt)
  self.y, self.vy = glide(self.y, self.gy, self.vy, self.moving == 1 and T.fallGlide or T.glide, dt)
  -- never so slow that the frog gets out of sight, but no further for that than where it is going anyway
  local e = T.edge
  self.x = clamp(self.x, math.min(cx - self.w + e, self.gx), math.max(cx - e, self.gx))
  self.y = clamp(self.y, math.min(cy - self.h + e, self.gy), math.max(cy - e, self.gy))
end

Camera.T = T -- for libs/debugpanel.lua
return Camera

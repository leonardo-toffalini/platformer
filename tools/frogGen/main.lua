-- Generates the player sprites: a lanky red-eyed tree frog. Run from the repository root:   love tools/frogGen
--
-- sprites/player/frog.png  one animation per row, drawn at screen resolution (twice the map's density)
-- sprites/player/frog.lua  what the game needs to use it: the cell size, the feet origin in a cell,
--                          each animation's row and frame count, and per tongue swipe the mouth
--                          position and the tongue's hitbox per frame, measured from the drawn pixels
--
-- "love tools/frogGen bare" writes sprites/player/frog_bare.png instead: the same without the reed around its hand,
-- for the memory of the time before
--
-- Everything faces right; the game mirrors it for facing left.
-- frog.lua draws a pose; this file holds the poses. Hands and feet are placed, and knees and elbows
-- are worked out from fixed bone lengths, so the limbs never change length between frames.

local F = require("frog")

local LIFT = 3 -- toes and outline reach this far below y = 0: the sprite is drawn this much higher
local THIGH, SHIN, UPPER, FORE = 13.5, 14, 8.5, 9.5

---------------------------------------------------------------- posing helpers

-- the joint between a and c for bones l1 and l2; bend picks the side. Pulls c in if it is out of reach
local function joint(a, c, l1, l2, bend)
  local dx, dy = c[1] - a[1], c[2] - a[2]
  local d = math.sqrt(dx * dx + dy * dy)
  local ux, uy = dx / d, dy / d
  local reach = math.max(math.abs(l1 - l2) + 0.5, math.min(l1 + l2 - 0.05, d))
  local along = (l1 * l1 - l2 * l2 + reach * reach) / (2 * reach)
  local off = math.sqrt(math.max(0, l1 * l1 - along * along)) * bend
  return { a[1] + ux * along - uy * off, a[2] + uy * along + ux * off }, { a[1] + ux * reach, a[2] + uy * reach }
end

local FLAT = { -24, 6, 2, lens = { 5, 6.5, 11 } } -- planted: toes lie along the ground at different lengths
local SPREAD = { -38, 0, 36 }
local TRAIL = { -15, 0, 15 }

-- heel: where the ankle goes; toe: direction of the foot; len: foot length
local function leg(hip, heel, bend, toe, fan, len)
  local knee, h = joint(hip, heel, THIGH, SHIN, bend)
  local l = math.sqrt(toe[1] ^ 2 + toe[2] ^ 2)
  len = len or 8.5
  return { hip, knee, h, { h[1] + toe[1] / l * len, h[2] + toe[2] / l * len }, toe, fan }
end
local function arm(shoulder, hand, bend, toe, fan)
  local elbow, h = joint(shoulder, hand, UPPER, FORE, bend)
  return { shoulder, elbow, h, toe, fan }
end

-- the trunk from the hips at an angle (negative = chest up), then the neck and head
local function trunk(pelvis, angle, neck, headRot, o)
  local p = { pelvis = pelvis, headRot = headRot }
  p.chest = { pelvis[1] + math.cos(angle) * 18, pelvis[2] + math.sin(angle) * 18 }
  p.head = { p.chest[1] + math.cos(neck) * 9, p.chest[2] + math.sin(neck) * 9 }
  for k, v in pairs(o or {}) do p[k] = v end
  return p
end
-- shoulders and hips hang off the trunk
local function shoulders(p) return { p.chest[1] + 4, p.chest[2] + 2 }, { p.chest[1] + 7, p.chest[2] + 2 } end

local function eachPoint(p, fn)
  local function pt(v) v[1], v[2] = fn(v[1], v[2]) end
  local seen = {}
  local function once(v) if not seen[v] then seen[v] = true pt(v) end end
  once(p.pelvis) once(p.chest) once(p.head)
  for _, k in ipairs({ "legF", "legB" }) do for i = 1, 4 do once(p[k][i]) end end
  for _, k in ipairs({ "armF", "armB" }) do for i = 1, 3 do once(p[k][i]) end end
end
-- turns a whole pose about a point
local function turned(p, a, cx, cy, dx, dy)
  local c, s = math.cos(a), math.sin(a)
  eachPoint(p, function(x, y) x, y = x - cx, y - cy return cx + x * c - y * s + (dx or 0), cy + x * s + y * c + (dy or 0) end)
  p.headRot = (p.headRot or 0) + a
  for _, k in ipairs({ "legF", "legB", "armF", "armB" }) do
    local i = (k:sub(1, 3) == "leg") and 5 or 4
    local d = p[k][i]
    p[k][i] = { d[1] * c - d[2] * s, d[1] * s + d[2] * c }
  end
  return p
end

---------------------------------------------------------------- on the ground

-- sitting: feet and hands planted. bob lowers the chest, sink lowers the hips
local function sit(o)
  o = o or {}
  local p = trunk({ -15, -8 + (o.sink or 0) }, -0.56 + (o.bob or 0) * 0.05, -0.8 + (o.bob or 0) * 0.04, -0.2,
    { throat = o.throat or 0.2, blink = o.blink })
  p.legF = { { -15, -9 }, { -3, -7 }, { -13, -3 }, { -6, -2 }, { 1, 0 }, FLAT }
  p.legB = { { -12, -9 }, { 1, -8 }, { -9, -4 }, { 0, -3 }, { 1, 0 }, FLAT }
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { 7, -3 }, 1, { 1, 0.1 }, FLAT)
  p.armB = arm(sb, { 14, -4 }, 1, { 1, 0.1 }, FLAT)
  return p
end

-- knees up beside the back, belly near the ground. d: 1 deepest .. 0 nearly sitting
local function crouch(d, x)
  x = x or 0
  local p = trunk({ -14 + x, -8 + d }, -0.5 + 0.38 * d, -0.6 + 0.2 * d, -0.12 * (1 - d))
  local up = 12 + 6 * math.min(d, 1) -- how high the knees stand
  p.legF = { { -14 + x, -7 }, { -5 + x, -up }, { -15 + x, -4 }, { -7 + x, -2 }, { 1, 0 }, FLAT }
  p.legB = { { -10 + x, -8 }, { 0 + x, -up - 1 }, { -10 + x, -5 }, { -1 + x, -3 }, { 1, 0 }, FLAT }
  local sf, sb = shoulders(p)
  p.armF = { sf, { sf[1] - 5, -6 }, { sf[1] + 3, -2 }, { 1, 0 }, FLAT }
  p.armB = { sb, { sb[1] + 1, -7 }, { sb[1] + 7, -3 }, { 1, 0 }, FLAT }
  return p
end

-- one bound: pelvis, trunk angle, ankles, hands
local function bound(pel, angle, neck, hr, heelF, bendF, toeF, heelB, handF, handB, toeH, fan)
  local p = trunk(pel, angle, neck, hr, { rp = 3.5 })
  p.legF = leg({ pel[1] - 1, pel[2] + 1 }, heelF, bendF, toeF, fan or TRAIL)
  p.legB = leg({ pel[1] + 1, pel[2] }, heelB, bendF, toeF, fan or TRAIL)
  local sf, sb = shoulders(p)
  p.armF = arm(sf, handF, 1, toeH, { -22, 0, 20 })
  p.armB = arm(sb, handB, 1, toeH, { -22, 0, 20 })
  return p
end

local run = {
  crouch(0.8),
  -- push off: the back legs fire straight while the toes still grip
  bound({ -9, -13 }, -0.42, -0.5, -0.2, { -33, -5 }, -1, { -1, 0.35 }, { -29, -6 }, { 18, -10 }, { 23, -15 }, { 1, 0.2 }),
  -- full stretch
  bound({ -8, -18 }, -0.26, -0.4, -0.12, { -34, -11 }, -1, { -1, 0.15 }, { -32, -15 }, { 26, -17 }, { 31, -23 }, { 1, 0 }),
  -- flight: the legs trail, then start to fold
  bound({ -8, -20 }, -0.08, -0.2, 0, { -31, -20 }, -1, { -1, -0.1 }, { -28, -24 }, { 28, -16 }, { 32, -20 }, { 1, 0.15 }),
  bound({ -8, -19 }, 0.06, -0.1, 0.1, { -17, -12 }, -1, { 0.4, 1 }, { -12, -13 }, { 26, -11 }, { 30, -14 }, { 1, 0.3 }, SPREAD),
  -- reach for the ground, hands first, legs swinging through
  bound({ -9, -16 }, 0.12, -0.05, 0.1, { -14, -8 }, -1, { 1, 0.4 }, { -8, -9 }, { 22, -4 }, { 27, -6 }, { 1, 0.1 }, FLAT),
  crouch(1.1),
  crouch(1),
}

---------------------------------------------------------------- in the air

-- rising: pitched up, legs trailing. fold: 0 straight .. 1 gathered under the body
local function rise(fold, pitch)
  local p = trunk({ -7, -10 }, pitch, pitch - 0.1, pitch + 0.45, { rp = 3.4, rc = 5 })
  local function foot(hx, straightX, straightY, foldX, foldY)
    return leg({ hx, -9 }, { straightX + (foldX - straightX) * fold, straightY + (foldY - straightY) * fold }, -1,
      { -0.35 + 0.8 * fold, 1 }, { -24, 0, 24 }, 10)
  end
  p.legF = foot(-7, -19, 16, -12, -1)
  p.legB = foot(-5, -11, 17.5, -5, 1)
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { sf[1] + 1, sf[2] + 15 }, -1, { -0.4, 1 }, { -24, 0, 24 })
  p.armB = arm(sb, { sb[1] + 7, sb[2] + 13 }, -1, { 0, 1 }, { -24, 0, 24 })
  return p
end

-- the top of the jump: a tucked ball
local function tuck(k)
  local p = trunk({ -11, -15 }, -0.3 + 0.2 * k, -0.45 + 0.2 * k, -0.1 + 0.1 * k)
  p.legF = leg({ -11, -14 }, { -12, -8 + k }, -1, { 1, 0.35 }, { -26, 0, 24 })
  p.legB = leg({ -8, -15 }, { -7, -9 + k }, -1, { 1, 0.35 }, { -26, 0, 24 })
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { 13, -8 }, 1, { 1, 0.5 }, { -26, 0, 24 })
  p.armB = arm(sb, { 18, -10 }, 1, { 1, 0.4 }, { -26, 0, 24 })
  return p
end

-- falling: limbs spread, toes reaching for the ground. k: 0 opening .. 1 spread; w: a little flutter
local function fall(k, w)
  local p = trunk({ -12, -19 - 3 * k }, 0.02 + 0.1 * k, 0, 0.12 + 0.1 * k)
  p.legF = leg({ -12, -18 - 3 * k }, { -10 - k, -7 + 4 * k + w }, -1, { 0.45, 1 }, SPREAD, 9)
  p.legB = leg({ -13, -19 - 3 * k }, { -17 - 8 * k, -8 + 5 * k - w }, 1, { -0.2, 1 }, SPREAD, 9)
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { 17 + 2 * k, -7 + 3 * k + w }, 1, { 0.7, 1 }, SPREAD)
  p.armB = arm(sb, { 22 + 5 * k, -14 - 7 * k - w }, 1, { 1, -0.5 }, SPREAD)
  return p
end

-- clinging to a wall on the right: belly to it, toe pads flat on it
local function wall(w)
  local p = trunk({ -3, -9 }, -1.46, -1.15, -0.95, { rp = 3.6, rc = 5 })
  local pads = { -14, 2, 22, lens = { 10, 7, 4 } } -- toes up the wall
  p.legF = leg({ -3, -9 }, { 5, -6 + w }, -1, { 0.75, -0.6 }, pads, 5)
  p.legB = leg({ -2, -8 }, { 4, 14 - w }, -1, { 0.8, -0.5 }, pads, 5)
  p.armF = arm({ 1, -26 }, { 8, -23 - w }, 1, { 0.5, -1 }, { -20, 5, 40 })
  p.armB = arm({ 3, -28 }, { 9, -37 + w }, 1, { 0.5, -1 }, { -20, 5, 40 })
  return p
end

-- dashing along +x, then turned to the dash direction about the body's middle.
-- reach: 0 coiled .. 1 an arrow about twice the body's length
local function dash(reach, angle, w)
  local p = trunk({ -10 - reach, -14 }, -0.05, 0, 0, { rp = 3.2, rc = 4.8 })
  if reach < 0.5 then
    p.legF = leg({ -11, -13 }, { -17, -9 }, -1, { -1, 0.4 }, TRAIL)
    p.legB = leg({ -11, -15 }, { -16, -15 }, -1, { -1, 0 }, TRAIL)
  else
    p.legF = leg({ -12, -13 }, { -12 - 30 * reach, -12 + w }, -1, { -1, 0.05 }, TRAIL, 9.5)
    p.legB = leg({ -12, -15 }, { -12 - 30 * reach, -18 - w }, -1, { -1, -0.1 }, TRAIL, 9.5)
  end
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { sf[1] - 16, sf[2] + 4 }, -1, { -1, 0.05 }, TRAIL)
  p.armB = arm(sb, { sb[1] - 13, sb[2] + 7 }, -1, { -1, 0.05 }, TRAIL)
  return turned(p, angle, 0, -14)
end

-- limp, for the death sequence: the game turns it belly up
local function dead()
  local p = trunk({ -13, -9 }, -0.05, 0.05, 0.1, { blink = true })
  p.legF = leg({ -13, -8 }, { -16, 8 }, -1, { 0.5, 1 }, SPREAD, 6)
  p.legB = leg({ -11, -9 }, { -24, 4 }, 1, { -0.4, 1 }, SPREAD, 6)
  local sf, sb = shoulders(p)
  p.armF = arm(sf, { 5, 6 }, 1, { -0.2, 1 }, SPREAD)
  p.armB = arm(sb, { 18, 4 }, -1, { 0.5, 1 }, SPREAD)
  return p
end

---------------------------------------------------------------- the tongue

local function bezier(p0, p1, p2, t)
  local u = 1 - t
  return u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1], u * u * p0[2] + 2 * u * t * p1[2] + t * t * p2[2]
end

-- a crescent along the path the tip just swept, thickest at the leading edge, with speed streaks
local function drawSmear(b, pose, a0, a1, length)
  local m = F.mouth(pose)
  local steps = math.max(2, math.floor(math.abs(a1 - a0) * 2.5))
  for i = 0, steps do
    local k = i / steps -- 0 trailing, 1 leading
    local a = math.rad(a0 + (a1 - a0) * k)
    local thick = 2 + 7 * k
    for d = length - thick, length + 3, 0.5 do
      local streak = math.floor(d) % 4 == 0 and k < 0.75
      F.set(b, m[1] + math.cos(a) * d, m[2] + math.sin(a) * d, (k > 0.7 or streak) and "T" or "q")
    end
  end
end

-- leaves the mouth along the head, then bends toward the tip; lag bends it against the swing
local function drawTongue(b, pose, angle, length, lag)
  local m, a, h = F.mouth(pose), math.rad(angle), pose.headRot or 0
  local tip = { m[1] + math.cos(a) * length, m[2] + math.sin(a) * length }
  local reach = math.min(14, length * 0.45)
  local c = { m[1] + math.cos(h) * reach - math.sin(a) * lag, m[2] + math.sin(h) * reach + math.cos(a) * lag }
  local n = math.ceil(length * 3)
  for _, pass in ipairs({ { 1.9, 0, "r" }, { 1.5, -0.4, "R" }, { 0.4, -1, "T" } }) do
    for i = 0, n do
      local x, y = bezier(m, c, tip, i / n)
      for dy = -2, 2 do for dx = -2, 2 do
        if dx * dx + dy * dy <= pass[1] * pass[1] then F.set(b, x + dx, y + dy + pass[2], pass[3]) end
      end end
    end
  end
  for dy = -4, 4 do for dx = -4, 4 do -- the sticky tip
    local d = dx * dx + dy * dy
    if d <= 14 then F.set(b, tip[1] + dx, tip[2] + dy, (dx + dy > 3) and "r" or ((dx + dy < -2 and d < 9) and "T" or "R")) end
  end end
end

-- low on planted feet, the chest raised by lean: forward and upward swipes
local function lunge(lean, look)
  return function(open)
    local p = trunk({ -14, -8 }, lean, lean - 0.1, look, { throat = not open and 1 or nil, mouth = open })
    p.legF = { { -14, -9 }, { -2, -7 }, { -12, -3 }, { -5, -2 }, { 1, 0 }, FLAT }
    p.legB = { { -11, -9 }, { 2, -8 }, { -8, -4 }, { 1, -3 }, { 1, 0 }, FLAT }
    local sf, sb = shoulders(p)
    p.armF = arm(sf, { 6, -3 }, 1, { 1, 0.1 }, FLAT)
    p.armB = arm(sb, { 14, -4 }, 1, { 1, 0.1 }, FLAT)
    return p
  end
end

-- airborne, pitched nose down by a: legs kicked up behind, hands reaching along the body
local function dive(a)
  return function(open)
    local p = trunk({ -11, -16 }, 0, 0, 0, { throat = not open and 1 or nil, mouth = open, rp = 3.5 })
    p.legF = leg({ -12, -15 }, { -27, -8 }, 1, { -1, 0.3 }, SPREAD)
    p.legB = leg({ -12, -17 }, { -34, -22 }, 1, { -1, -0.2 }, SPREAD)
    local sf, sb = shoulders(p)
    p.armF = arm(sf, { sf[1] + 6, sf[2] + 12 }, 1, { 1, 0.6 }, SPREAD)
    p.armB = arm(sb, { sb[1] + 10, sb[2] + 10 }, 1, { 1, 0.4 }, SPREAD)
    return turned(p, a, 0, -16, -4, -10)
  end
end

--[[ one swipe per direction. Angles in degrees: 0 forward, -90 up, +90 down. Each sweeps the tongue
     across its direction: 1 wind-up, 2 lash out, 3-5 sweep with smears, 6 recoil, 7 snap back ]]
local function swipe(name, poses, a, shorten)
  local s = shorten or 0
  return { name = name, frames = {
    { pose = poses[1](false) },
    { pose = poses[2](true), angle = a[1], length = 36 - s, lag = -6 },
    { pose = poses[3](true), angle = a[2], length = 54 - s, lag = 10, smear = a[1] },
    { pose = poses[4](true), angle = a[3], length = 62 - s, lag = 10, smear = a[2] },
    { pose = poses[5](true), angle = a[4], length = 54 - s, lag = 6, smear = a[3] },
    { pose = poses[5](true), angle = a[4] - 4, length = 26, lag = -8 },
    { pose = poses[5](true), angle = a[4], length = 8, lag = 0 },
  } }
end

local swipes = {
  swipe("forward", { lunge(-0.6, -0.35), lunge(-0.55, -0.4), lunge(-0.35, -0.2), lunge(-0.15, 0), lunge(-0.08, 0.15) },
    { -100, -55, -12, 10 }, 5),
  swipe("upForward", { lunge(-0.6, -0.5), lunge(-0.55, -0.65), lunge(-0.42, -0.55), lunge(-0.3, -0.45), lunge(-0.2, -0.35) },
    { -125, -88, -48, -26 }, 5),
  swipe("up", { lunge(-0.75, -0.7), lunge(-0.8, -1), lunge(-0.75, -0.95), lunge(-0.68, -0.85), lunge(-0.6, -0.75) },
    { -160, -125, -88, -62 }, 5),
  swipe("downForward", { dive(0.35), dive(0.55), dive(0.65), dive(0.7), dive(0.75) }, { -15, 22, 52, 72 }, 3),
  swipe("down", { dive(0.9), dive(1.1), dive(1.2), dive(1.25), dive(1.3) }, { 25, 62, 98, 122 }, 0),
}

--[[ the quick poke: a straight jab, out from the first frame, whose tip stops POKE_REACH from the
     body's middle whatever the direction. 1 jab, 2 full reach, 3 recoil, 4 mouth closing ]]
local POKE_REACH = 64
local function poke(name, pose, angle)
  local open = pose(true)
  local m, a = F.mouth(open), math.rad(angle)
  local dx, dy = math.cos(a) * POKE_REACH - m[1], -14 + LIFT + math.sin(a) * POKE_REACH - m[2]
  local dir, len = math.deg(math.atan2(dy, dx)), math.sqrt(dx * dx + dy * dy) - 4 -- 4: the sticky tip's radius
  return { name = name, frames = {
    { pose = open, angle = dir, length = len * 0.75, lag = 0 },
    { pose = open, angle = dir, length = len, lag = 0 },
    { pose = open, angle = dir, length = len * 0.6, lag = 3 },
    { pose = pose(true), angle = dir, length = 6, lag = 0 },
  } }
end

local pokes = {
  poke("forward", lunge(-0.3, -0.1), 2),
  poke("upForward", lunge(-0.5, -0.6), -45),
  poke("up", lunge(-0.75, -1), -68),
  poke("downForward", dive(0.6), 45),
  poke("down", dive(1.15), 90),
}

---------------------------------------------------------------- output

local A45, A90 = math.pi / 4, math.pi / 2
local function dashRow(a) return { dash(0, a, 0), dash(0.8, a, 0), dash(1, a, 0), dash(1, a, 1) } end
local anims = {
  { "idle", { sit({ throat = 0.1 }), sit({ throat = 0.9, bob = -0.5 }), sit({ throat = 0.3, bob = 0.8 }),
    sit({ throat = 0.1, bob = 0.4 }), sit({ throat = 0.1, blink = true, bob = 0.4 }), sit({ throat = 0.5 }) } },
  { "run", run },
  { "rise", { rise(0, -1.2), rise(0.12, -1.15), rise(0.5, -0.95) } },
  { "apex", { tuck(0), tuck(1) } },
  { "fall", { fall(0.3, 0), fall(0.8, 0), fall(1, 0), fall(1, 1.6) } },
  { "land", { crouch(1.2), crouch(0.8), crouch(0.3) } },
  { "wall", { wall(0), wall(1.2) } },
  { "dash", dashRow(0) }, { "dashUpForward", dashRow(-A45) }, { "dashUp", dashRow(-A90) },
  { "dashDownForward", dashRow(A45) }, { "dashDown", dashRow(A90) },
  { "dead", { dead() } },
}

local PUFF = 3.6 -- how far the throat swells when a swipe is ready

local function save(path, bytes)
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(bytes)
  f:close()
  print("wrote " .. path)
end

-- the box around some of a frame's colours, from the feet origin
local function bounds(b, colors)
  local x0, y0, x1, y1
  for y = -F.OY, F.H - F.OY - 1 do
    for x = -F.OX, F.W - F.OX - 1 do
      local c = F.get(b, x, y)
      if c and (not colors or colors[c]) then
        x0, y0 = math.min(x0 or x, x), math.min(y0 or y, y)
        x1, y1 = math.max(x1 or x, x), math.max(y1 or y, y)
      end
    end
  end
  return x0, y0 and y0 - LIFT, x1, y1 and y1 - LIFT
end

function love.load(args)
  F.bare = args[1] == "bare"
  local rows, cols = #anims + #swipes + #pokes, 16
  local img = love.image.newImageData(F.W * cols, F.H * rows)
  local out = { "-- generated by tools/frogGen: do not edit", "return {",
    ("  cellW = %d, cellH = %d, originX = %d, originY = %d,"):format(F.W, F.H, F.OX, F.OY + LIFT),
    "  puff = 8, -- the same frame with a swollen throat (swipe ready) is this many cells to the right",
    "  -- per animation: its row in the sheet and how many frames it has", "  anims = {" }
  local function frame(b, row, i, name)
    if b.clipped then print(("WARNING: %s %d does not fit its cell"):format(name, i)) end
    F.blit(img, b, (i - 1) * F.W, (row - 1) * F.H)
  end
  local deadTop, deadBottom
  for row, an in ipairs(anims) do
    for i, pose in ipairs(an[2]) do
      local b = F.render(pose)
      frame(b, row, i, an[1])
      local throat = pose.throat
      pose.throat = PUFF
      frame(F.render(pose), row, i + 8, an[1])
      pose.throat = throat
      if an[1] == "dead" then local _, y0, _, y1 = bounds(b) deadTop, deadBottom = y0, y1 end
    end
    out[#out + 1] = ("    %s = { row = %d, frames = %d },"):format(an[1], row, #an[2])
  end
  out[#out + 1] = "  },"
  out[#out + 1] = "  -- turned about this height, the dead frog lies on its back on the feet line"
  out[#out + 1] = ("  deadPivot = %g,"):format((deadTop) / 2)
  out[#out + 1] = "  -- tongue attacks: the row, the mouth, and the tongue's box per frame ({ x, y, w, h }, false = none),"
  out[#out + 1] = "  -- in pixels from the feet origin, facing right"
  local tongue = { R = true, r = true, T = true, q = true }
  local row = #anims
  for _, kind in ipairs({ { "swipe", swipes }, { "poke", pokes } }) do
    out[#out + 1] = "  " .. kind[1] .. " = {"
    for _, at in ipairs(kind[2]) do
      row = row + 1
      local boxes = {}
      for i, f in ipairs(at.frames) do
        local b = F.render(f.pose,
          f.smear and function(b) drawSmear(b, f.pose, f.smear, f.angle, f.length) end,
          f.length and function(b) drawTongue(b, f.pose, f.angle, f.length, f.lag) end)
        frame(b, row, i, kind[1] .. " " .. at.name)
        local x0, y0, x1, y1 = bounds(b, tongue)
        boxes[i] = (x0 and f.length and f.length > 10) and
          ("{ %d, %d, %d, %d }"):format(x0, y0, x1 - x0 + 1, y1 - y0 + 1) or "false"
      end
      local m = F.mouth(at.frames[math.min(4, #at.frames)].pose)
      out[#out + 1] = ("    %s = { row = %d, mouth = { %d, %d }, boxes = { %s } },"):format(
        at.name, row, math.floor(m[1] + 0.5), math.floor(m[2] + 0.5) - LIFT, table.concat(boxes, ", "))
    end
    out[#out + 1] = "  },"
  end
  out[#out + 1] = "}"
  save(F.bare and "sprites/player/frog_bare.png" or "sprites/player/frog.png", img:encode("png"):getString())
  save("sprites/player/frog.lua", table.concat(out, "\n") .. "\n")
  love.event.quit()
end

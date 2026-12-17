-- Generates the player sprites: a red-eyed tree frog. Run from the repository root:   love tools/frogGen
--
-- sprites/player/frog.png         256x96, 32x32 cells; body centre at x = 14, feet on the bottom row
--   row 0: idle 1-6 (throat pulses, frame 5 blinks)
--   row 1: hop-run 1-8
--   row 2: 1 rise, 2 apex, 3-4 fall, 5-6 wall cling (facing the wall), 7-8 dash
-- sprites/player/frog_tongue.png  560x440, 80x88 cells; the feet origin is at (30, 56) in every cell
--   one row per swipe direction: forward, upForward, up, downForward (in the air), down (in the air)
--   7 frames each: 1 wind-up, 2 tongue lashes out, 3-5 sweep with smears, 6 recoil, 7 snap back
-- sprites/player/frog_tongue.lua  the tongue's hitbox per frame and the mouth position, per direction
--
-- Everything faces right; the game mirrors it for facing left.
-- The frog is described in body-local coordinates (x forward, y down) and rasterised per pose,
-- so stretching and rotating it (hops, wall cling, dash) keeps the markings in place.
-- The tongue hitboxes are measured from the drawn pixels, so they always match the art.

local P = {
  o = "#0f1a10",                                                    -- outline
  G = "#6ccf3a", g = "#4aa32c", d = "#2e7524", L = "#a6ec5c",       -- greens
  B = "#f2eec8", b = "#cfc89a",                                     -- belly
  F = "#3a62c8", f = "#283f8c", Y = "#f0dc6a",                      -- blue flank, cream bars
  E = "#e33522", e = "#9c1a14", P = "#111111", W = "#ffffff",       -- eye
  O = "#f08a24", Q = "#ffb550",                                     -- orange toes, toe pads
  m = "#1f4a18", M = "#4a1222",                                     -- mouth line, mouth inside
  R = "#e65a78", r = "#b03a58", T = "#ffb3c4", q = "#f6c6d2",       -- tongue, smear
}

local function hex(s)
  return tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255
end

---------------------------------------------------------------- pixel buffer

local function newBuf(w, h) return { w = w, h = h, px = {} } end
local function set(b, x, y, c)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if x < 0 or y < 0 or x >= b.w or y >= b.h then return end
  b.px[y * b.w + x] = c
end
local function get(b, x, y)
  if x < 0 or y < 0 or x >= b.w or y >= b.h then return nil end
  return b.px[y * b.w + x]
end

local function line(b, x0, y0, x1, y1, c, thick)
  local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 2))
  for i = 0, n do
    local x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
    set(b, x, y, c)
    if thick and thick >= 2 then set(b, x + 0.5, y, c) set(b, x, y + 0.5, c) end
  end
end

local function disc(b, cx, cy, r, c)
  for y = math.floor(cy - r), math.ceil(cy + r) do
    for x = math.floor(cx - r), math.ceil(cx + r) do
      if (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r then set(b, x, y, c) end
    end
  end
end

local function outline(b)
  local add = {}
  for y = 0, b.h - 1 do
    for x = 0, b.w - 1 do
      if not get(b, x, y) and (get(b, x + 1, y) or get(b, x - 1, y) or get(b, x, y + 1) or get(b, x, y - 1)) then
        add[#add + 1] = { x, y }
      end
    end
  end
  for _, p in ipairs(add) do set(b, p[1], p[2], "o") end
end

---------------------------------------------------------------- the frog body

-- pose: cx, cy (body centre), rot (radians, + tilts the nose down), sx, sy (stretch),
--       blink, throat (0..1), mouth ("closed" | "open"), spentFlank (unused here; the game recolours)
local function toWorld(pose, lx, ly)
  local c, s = math.cos(pose.rot or 0), math.sin(pose.rot or 0)
  lx, ly = lx * (pose.sx or 1), ly * (pose.sy or 1)
  return pose.cx + lx * c - ly * s, pose.cy + lx * s + ly * c
end

local function toLocal(pose, x, y)
  local c, s = math.cos(pose.rot or 0), math.sin(pose.rot or 0)
  local dx, dy = x - pose.cx, y - pose.cy
  return (dx * c + dy * s) / (pose.sx or 1), (-dx * s + dy * c) / (pose.sy or 1)
end

local function inEllipse(x, y, cx, cy, rx, ry)
  return ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1
end

-- colour of the body at a body-local point, or nil
local function bodyColor(pose, x, y)
  local inBody = inEllipse(x, y, -0.5, 0.3, 6.6, 4.3)
  local inHead = inEllipse(x, y, 5.2, -0.9, 4.4, 3.7)
  local inThroat = pose.throat and pose.throat > 0 and inEllipse(x, y, 5.5, 2.2, 3.2, 1.6 + pose.throat)
  if not (inBody or inHead or inThroat) then return nil end

  if pose.mouth == "open" then
    -- jaw hinged at the back of the mouth: a dark wedge opening forward
    local hx, hy = 3.4, 0.9
    if x > hx and y > hy - (x - hx) * 0.75 and y < hy + (x - hx) * 0.8 then
      if y > hy + (x - hx) * 0.5 then return "b" end -- lower lip
      return "M"
    end
  else
    -- mouth line: a smile from the nose back to under the eye
    local my = 0.9 + (x - 9.5) ^ 2 * 0.012
    if x > 3 and x < 9.6 and math.abs(y - my) < 0.5 then return "m" end
  end
  if inThroat and not inBody and y > 1.5 then return (pose.throat > 0.6) and "B" or "b" end

  -- underside
  if y > 2.2 + math.max(0, x - 4) * 0.12 then return "B" end
  -- blue flank with cream bars
  if inEllipse(x, y, -1.6, 1.3, 4.2, 1.6) then
    if math.abs(x + 3.4) < 0.6 or math.abs(x - 0.2) < 0.6 then return "Y" end
    return "F"
  end
  -- back: lighter on top, darker toward the rear
  if y < -3.1 and x < 3 then return "L" end
  if x < -4.6 then return "g" end
  if inHead and x > 8.4 and y < -1.6 then return "d" end -- nostril
  return "G"
end

local function drawBody(b, pose)
  for y = 0, b.h - 1 do
    for x = 0, b.w - 1 do
      local lx, ly = toLocal(pose, x, y)
      local c = bodyColor(pose, lx, ly)
      if c then set(b, x, y, c) end
    end
  end
end

-- the big red eye sits on top of the head, drawn upright whatever the body rotation
local function drawEye(b, pose)
  local ex, ey = toWorld(pose, 5.0, -4.0)
  ex, ey = math.floor(ex + 0.5), math.floor(ey + 0.5)
  if pose.blink then
    disc(b, ex, ey, 2.6, "G")
    line(b, ex - 2, ey + 1, ex + 2, ey + 1, "d")
    line(b, ex - 2, ey - 1, ex + 2, ey - 1, "L")
    return
  end
  disc(b, ex, ey, 2.7, "E")
  set(b, ex - 2, ey + 1, "e") set(b, ex - 1, ey + 2, "e") set(b, ex, ey + 2, "e") set(b, ex - 2, ey, "e")
  -- vertical slit pupil, looking forward
  set(b, ex + 1, ey - 1, "P") set(b, ex + 1, ey, "P") set(b, ex + 1, ey + 1, "P")
  set(b, ex - 1, ey - 2, "W")
  -- the far eye peeks over the crown
  local fx, fy = toWorld(pose, 2.2, -4.4)
  set(b, fx, fy, "E") set(b, fx + 1, fy, "E") set(b, fx, fy - 1, "e")
end

-- limbs: thick green thigh, thinner shin, orange foot with round toe pads
local function drawLimb(b, pts, color, padColor)
  for i = 1, #pts - 1 do
    line(b, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], color, (i == 1) and 2 or 1)
  end
end

local function drawFoot(b, heel, dir, len, color, pads)
  local dx, dy = dir[1], dir[2]
  local tx, ty = heel[1] + dx * len, heel[2] + dy * len
  line(b, heel[1], heel[2], tx, ty, color)
  set(b, tx, ty, pads)
  -- spread toes
  set(b, tx - dy * 1.2, ty + dx * 1.2, pads)
  set(b, tx + dy * 1.2 - dx, ty - dx * 1.2 - dy, pads)
end

--[[ leg spec: { knee = {x,y}, heel = {x,y}, toe = {dx,dy}, toeLen } in world coords
     arm spec: { elbow = {x,y}, hand = {x,y}, toe = {dx,dy} } ]]
local function drawFrog(b, pose)
  local hipF = { toWorld(pose, -3.6, 2.6) }
  local hipB = { toWorld(pose, -4.6, 1.6) }
  local shF = { toWorld(pose, 3.6, 2.6) }
  local shB = { toWorld(pose, 2.6, 2.2) }

  -- far limbs first, darker
  local lb, ab = pose.legB, pose.armB
  if ab then
    drawLimb(b, { shB, ab.elbow, ab.hand }, "d")
    drawFoot(b, ab.hand, ab.toe or { 1, 0 }, 1.5, "O", "O")
  end
  if lb then
    drawLimb(b, { hipB, lb.knee, lb.heel }, "d")
    drawFoot(b, lb.heel, lb.toe or { 1, 0 }, lb.toeLen or 3, "O", "O")
  end

  drawBody(b, pose)

  local lf, af = pose.legF, pose.armF
  -- the near thigh is a fat drumstick folded along the side
  drawLimb(b, { hipF, lf.knee, lf.heel }, "G")
  line(b, hipF[1], hipF[2] + 1, lf.knee[1], lf.knee[2] + 1, "g")
  drawFoot(b, lf.heel, lf.toe or { 1, 0 }, lf.toeLen or 3, "O", "Q")

  drawEye(b, pose)

  drawLimb(b, { shF, af.elbow, af.hand }, "G")
  drawFoot(b, af.hand, af.toe or { 1, 0 }, 1.5, "O", "Q")
end

---------------------------------------------------------------- tongue

local function bezier(p0, p1, p2, t)
  local u = 1 - t
  return u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1], u * u * p0[2] + 2 * u * t * p1[2] + t * t * p2[2]
end

local function mouthPoint(pose)
  return { toWorld(pose, 5.2, 1.4) }
end

-- angle in degrees: -90 up, 0 forward, + down; lag bends the tongue against the swing
local function tongueTip(pose, angle, length)
  local m = mouthPoint(pose)
  local a = math.rad(angle)
  return { m[1] + math.cos(a) * length, m[2] + math.sin(a) * length }
end

-- a crescent along the path the tip just swept, thickest at the leading edge, with speed streaks
local function drawSmear(b, pose, a0, a1, length)
  local m = mouthPoint(pose)
  local steps = math.max(2, math.floor(math.abs(a1 - a0) / 1.5))
  for i = 0, steps do
    local k = i / steps -- 0 trailing, 1 leading
    local a = math.rad(a0 + (a1 - a0) * k)
    local thick = 1 + 3.5 * k
    for d = length - thick, length + 1.5, 0.5 do
      local streak = (math.floor(d * 2) % 3 == 0) and k < 0.6
      if not streak then
        local c = (k > 0.7 or d > length) and "T" or "q"
        set(b, m[1] + math.cos(a) * d, m[2] + math.sin(a) * d, c)
      end
    end
  end
end

local function drawTongue(b, pose, angle, length, lag)
  local m = mouthPoint(pose)
  local tip = tongueTip(pose, angle, length)
  local a = math.rad(angle)
  -- control point pulled sideways so the tongue whips
  -- leaves the mouth going forward (along the head), then bends toward the tip and whips
  local fx, fy = toWorld(pose, 1, 0)
  fx, fy = fx - pose.cx, fy - pose.cy
  local fl = math.sqrt(fx * fx + fy * fy)
  local reach = math.min(7, length * 0.45)
  local c = { m[1] + fx / fl * reach - math.sin(a) * (lag or 0),
              m[2] + fy / fl * reach + math.cos(a) * (lag or 0) }
  local n = math.ceil(length * 3)
  for i = 0, n do
    local x, y = bezier(m, c, tip, i / n)
    set(b, x, y, "R")
    set(b, x, y + 1, "r")
  end
  -- the root sits inside the open mouth
  set(b, m[1], m[2], "R") set(b, m[1] - 1, m[2], "r")
  disc(b, tip[1], tip[2], 1.9, "R")
  set(b, tip[1] - 1, tip[2] - 1, "T") set(b, tip[1], tip[2] - 1, "T")
  set(b, tip[1] + 1, tip[2] + 1, "r")
end

---------------------------------------------------------------- poses (32x32: body centre ~ (14, 25), feet y = 31)

local function sitting(o)
  o = o or {}
  local by = o.by or 0
  local p = {
    cx = 14 + (o.bx or 0), cy = 25 + by, rot = o.rot or -0.12, sx = o.sx, sy = o.sy,
    blink = o.blink, throat = o.throat, mouth = o.mouth,
    legF = { knee = { 15, 29 + by * 0.5 }, heel = { 9, 30 }, toe = { 1, 0 }, toeLen = 4 },
    legB = { knee = { 13, 28 + by * 0.5 }, heel = { 8, 30 }, toe = { 1, 0 }, toeLen = 3 },
    armF = { elbow = { 19, 28 + by * 0.5 }, hand = { 19, 31 }, toe = { 1, 0 } },
    armB = { elbow = { 17, 28 + by * 0.5 }, hand = { 17, 31 }, toe = { 1, 0 } },
  }
  for k, v in pairs(o.override or {}) do p[k] = v end
  return p
end

local idle = {
  sitting({ throat = 0.3 }),
  sitting({ throat = 0.9 }),
  sitting({ throat = 0.3, by = 0.4 }),
  sitting({ throat = 0 }),
  sitting({ throat = 0, blink = true }),
  sitting({ throat = 0.3 }),
}

-- hop cycle: crouch, push off, stretch, flight, reach, land
local function hop(i)
  local frames = {
    { bx = 0, by = 0.6, rot = -0.05, sx = 1.05, sy = 0.92,
      legF = { knee = { 15, 29 }, heel = { 9, 30 }, toe = { 1, 0 } }, armF = { elbow = { 19, 29 }, hand = { 20, 31 } } },
    { bx = 1, by = -0.5, rot = -0.3, sx = 1.08, sy = 0.95,
      legF = { knee = { 9, 29 }, heel = { 6, 30 }, toe = { -1, 0.6 } }, armF = { elbow = { 20, 26 }, hand = { 22, 27 } } },
    { bx = 2, by = -2.5, rot = -0.22, sx = 1.18, sy = 0.85,
      legF = { knee = { 7, 28 }, heel = { 4, 29 }, toe = { -1, 0.4 } }, armF = { elbow = { 21, 25 }, hand = { 23, 25 } } },
    { bx = 2, by = -3, rot = -0.05, sx = 1.12, sy = 0.88,
      legF = { knee = { 9, 27 }, heel = { 6, 27 }, toe = { -1, 0.2 } }, armF = { elbow = { 21, 26 }, hand = { 23, 27 } } },
    { bx = 2, by = -2.5, rot = 0.12, sx = 1.05, sy = 0.95,
      legF = { knee = { 12, 27 }, heel = { 8, 27 }, toe = { 1, 0.3 } }, armF = { elbow = { 21, 27 }, hand = { 23, 29 } } },
    { bx = 1, by = -1, rot = 0.22, sx = 1.0, sy = 1.0,
      legF = { knee = { 14, 27 }, heel = { 9, 28 }, toe = { 1, 0.3 } }, armF = { elbow = { 20, 28 }, hand = { 21, 31 } } },
    { bx = 0, by = 0.8, rot = 0.05, sx = 1.12, sy = 0.86,
      legF = { knee = { 15, 30 }, heel = { 10, 30 }, toe = { 1, 0 } }, armF = { elbow = { 20, 29 }, hand = { 21, 31 } } },
    { bx = 0, by = 0.5, rot = -0.08, sx = 1.08, sy = 0.9,
      legF = { knee = { 15, 29 }, heel = { 9, 30 }, toe = { 1, 0 } }, armF = { elbow = { 19, 29 }, hand = { 20, 31 } } },
  }
  local f = frames[i]
  local p = sitting({ bx = f.bx, by = f.by, rot = f.rot, sx = f.sx, sy = f.sy })
  p.legF = f.legF
  p.legB = { knee = { f.legF.knee[1] - 1.5, f.legF.knee[2] - 0.5 }, heel = { f.legF.heel[1] - 1, f.legF.heel[2] - 0.5 }, toe = f.legF.toe }
  p.armF = f.armF
  p.armB = { elbow = { f.armF.elbow[1] - 2, f.armF.elbow[2] - 0.5 }, hand = { f.armF.hand[1] - 2, f.armF.hand[2] - 0.5 } }
  return p
end

local air = {
  -- rise: stretched up and forward, legs kicked back
  (function() local p = sitting({ by = -2, rot = -0.5, sx = 1.15, sy = 0.88 })
    p.legF = { knee = { 9, 29 }, heel = { 5, 31 }, toe = { -1, 0.5 } }
    p.legB = { knee = { 8, 28 }, heel = { 4, 30 }, toe = { -1, 0.5 } }
    p.armF = { elbow = { 18, 23 }, hand = { 20, 21 }, toe = { 0.5, -1 } }
    p.armB = { elbow = { 16, 23 }, hand = { 18, 21 }, toe = { 0.5, -1 } }
    return p end)(),
  -- apex: tucked ball
  (function() local p = sitting({ by = -3, rot = -0.1, sx = 1.0, sy = 1.0 })
    p.legF = { knee = { 15, 26 }, heel = { 9, 27 }, toe = { 1, 0 } }
    p.legB = { knee = { 13, 25 }, heel = { 8, 26 }, toe = { 1, 0 } }
    p.armF = { elbow = { 19, 26 }, hand = { 20, 28 } }
    p.armB = { elbow = { 17, 26 }, hand = { 18, 28 } }
    return p end)(),
  -- fall: legs dangle, hands reach forward and down
  (function() local p = sitting({ by = -3, rot = 0.15 })
    p.legF = { knee = { 13, 28 }, heel = { 11, 31 }, toe = { 1, 0.3 } }
    p.legB = { knee = { 11, 27 }, heel = { 9, 30 }, toe = { 1, 0.3 } }
    p.armF = { elbow = { 20, 25 }, hand = { 22, 27 }, toe = { 1, 0.5 } }
    p.armB = { elbow = { 18, 25 }, hand = { 20, 27 }, toe = { 1, 0.5 } }
    return p end)(),
  (function() local p = sitting({ by = -3, rot = 0.18 })
    p.legF = { knee = { 13, 29 }, heel = { 12, 31 }, toe = { 1, 0.5 } }
    p.legB = { knee = { 11, 28 }, heel = { 10, 31 }, toe = { 1, 0.5 } }
    p.armF = { elbow = { 20, 26 }, hand = { 22, 26 }, toe = { 1, 0.2 } }
    p.armB = { elbow = { 18, 26 }, hand = { 20, 26 }, toe = { 1, 0.2 } }
    return p end)(),
  -- wall cling: body upright, belly to the wall on the right, toe pads spread on it
  (function() local p = sitting({ bx = 4, by = -2, rot = -1.45, sx = 0.95, sy = 1.0 })
    p.legF = { knee = { 21, 28 }, heel = { 22, 31 }, toe = { 0, -1 }, toeLen = 3 }
    p.legB = { knee = { 20, 27 }, heel = { 22, 29 }, toe = { 0, -1 } }
    p.armF = { elbow = { 22, 20 }, hand = { 23, 18 }, toe = { 0, -1 } }
    p.armB = { elbow = { 21, 22 }, hand = { 23, 21 }, toe = { 0, -1 } }
    return p end)(),
  (function() local p = sitting({ bx = 4, by = -1, rot = -1.45, sx = 0.95, sy = 1.0 })
    p.legF = { knee = { 21, 29 }, heel = { 22, 31 }, toe = { 0, -1 }, toeLen = 3 }
    p.legB = { knee = { 20, 28 }, heel = { 22, 30 }, toe = { 0, -1 } }
    p.armF = { elbow = { 22, 21 }, hand = { 23, 19 }, toe = { 0, -1 } }
    p.armB = { elbow = { 21, 23 }, hand = { 23, 22 }, toe = { 0, -1 } }
    return p end)(),
  -- dash: a long streamlined dart, legs straight back
  (function() local p = sitting({ bx = 2, by = -2, rot = 0, sx = 1.3, sy = 0.78 })
    p.legF = { knee = { 7, 26 }, heel = { 2, 26 }, toe = { -1, 0 } }
    p.legB = { knee = { 7, 25 }, heel = { 2, 25 }, toe = { -1, 0 } }
    p.armF = { elbow = { 19, 26 }, hand = { 17, 27 }, toe = { -1, 0 } }
    p.armB = { elbow = { 18, 25 }, hand = { 16, 26 }, toe = { -1, 0 } }
    return p end)(),
  (function() local p = sitting({ bx = 2, by = -2, rot = 0, sx = 1.32, sy = 0.76 })
    p.legF = { knee = { 7, 27 }, heel = { 1, 27 }, toe = { -1, 0 } }
    p.legB = { knee = { 7, 26 }, heel = { 1, 26 }, toe = { -1, 0 } }
    p.armF = { elbow = { 19, 27 }, hand = { 17, 28 }, toe = { -1, 0 } }
    p.armB = { elbow = { 18, 26 }, hand = { 16, 27 }, toe = { -1, 0 } }
    return p end)(),
}

-- tongue swipes, 80x88 cells: the frog's feet origin sits at (30, 56) so there is room all round
local CELL_W, CELL_H, ORIGIN_X, ORIGIN_Y = 80, 88, 30, 56

local function shifted(p, dx, dy)
  p.cx, p.cy = p.cx + dx, p.cy + dy
  for _, limb in ipairs({ p.legF, p.legB, p.armF, p.armB }) do
    for _, k in ipairs({ "knee", "heel", "elbow", "hand" }) do
      if limb[k] then limb[k] = { limb[k][1] + dx, limb[k][2] + dy } end
    end
  end
  return p
end

-- sitting frog (forward and upward swipes), moved into the attack cell
local function attackPose(o)
  return shifted(sitting(o), ORIGIN_X - 14, ORIGIN_Y - 31)
end

-- airborne frog pitched nose-down for the downward swipes: legs kicked up behind, hands reaching down
local function divePose(o)
  local p = sitting({ by = -6, rot = o.rot, mouth = o.mouth, throat = o.throat, sx = 1.05, sy = 0.95 })
  p.legF = { knee = { 6, 22 }, heel = { 4, 15 }, toe = { -0.5, -1 }, toeLen = 3 }
  p.legB = { knee = { 5, 21 }, heel = { 2, 15 }, toe = { -0.6, -1 }, toeLen = 3 }
  p.armF = { elbow = { 18, 26 }, hand = { 18, 29 }, toe = { 0.3, 1 } }
  p.armB = { elbow = { 16, 26 }, hand = { 16, 29 }, toe = { 0.3, 1 } }
  return shifted(p, ORIGIN_X - 14, ORIGIN_Y - 31)
end

--[[ one swipe per direction (facing right; the game mirrors for left). Angles in degrees:
     0 forward, -90 up, +90 down. Each sweeps the tongue across its direction:
     1 wind-up, 2 lash out, 3-5 sweep with smears, 6 recoil, 7 snap back ]]
local function swipeSet(poseFn, rots, a)
  return {
    { pose = poseFn({ rot = rots[1], throat = 1 }) },
    { pose = poseFn({ rot = rots[2], mouth = "open" }), angle = a[1], length = 18, lag = -3 },
    { pose = poseFn({ rot = rots[3], mouth = "open" }), angle = a[2], length = 27, lag = 5, smear = a[1] },
    { pose = poseFn({ rot = rots[4], mouth = "open" }), angle = a[3], length = 31, lag = 5, smear = a[2] },
    { pose = poseFn({ rot = rots[5], mouth = "open" }), angle = a[4], length = 27, lag = 3, smear = a[3] },
    { pose = poseFn({ rot = rots[5], mouth = "open" }), angle = a[4] - 4, length = 13, lag = -4 },
    { pose = poseFn({ rot = rots[5], mouth = "open" }), angle = a[4], length = 4, lag = 0 },
  }
end

local swipes = {
  -- overhead to the ground in front (the original side swipe)
  { name = "forward", frames = swipeSet(attackPose, { -0.45, -0.5, -0.3, -0.05, 0.2 }, { -100, -55, -12, 4 }) },
  -- a diagonal lash up and ahead
  { name = "upForward", frames = swipeSet(attackPose, { -0.75, -0.85, -0.7, -0.6, -0.5 }, { -125, -88, -48, -28 }) },
  -- sits back and sweeps the tongue over its head, from behind to in front
  { name = "up", frames = swipeSet(attackPose, { -1.0, -1.15, -1.1, -1.0, -0.9 }, { -160, -125, -88, -62 }) },
  -- in the air: a diagonal lash down and ahead
  { name = "downForward", frames = swipeSet(divePose, { 0.35, 0.55, 0.65, 0.7, 0.75 }, { -15, 22, 52, 72 }) },
  -- in the air: nose down, sweeping right under itself
  { name = "down", frames = swipeSet(divePose, { 0.9, 1.1, 1.2, 1.25, 1.3 }, { 25, 62, 98, 122 }) },
}

---------------------------------------------------------------- output

local function blit(img, b, ox, oy)
  for y = 0, b.h - 1 do
    for x = 0, b.w - 1 do
      local c = get(b, x, y)
      if c then
        local r, g, bl = hex(P[c])
        img:setPixel(ox + x, oy + y, r, g, bl, 1)
      end
    end
  end
end

local function render(pose, w, h, extra)
  local b = newBuf(w or 32, h or 32)
  if extra and extra.smear then drawSmear(b, pose, extra.smear, extra.angle, extra.length) end
  drawFrog(b, pose)
  if extra and extra.length then drawTongue(b, pose, extra.angle, extra.length, extra.lag) end
  outline(b)
  return b
end

local function save(img, path)
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString())
  f:close()
  print("wrote " .. path)
end

function love.load()
  local sheet = love.image.newImageData(256, 96)
  for i = 1, 6 do blit(sheet, render(idle[i]), (i - 1) * 32, 0) end
  for i = 1, 8 do blit(sheet, render(hop(i)), (i - 1) * 32, 32) end
  for i = 1, 8 do blit(sheet, render(air[i]), (i - 1) * 32, 64) end
  save(sheet, "sprites/player/frog.png")

  -- one row per direction; tongue hitboxes and mouth positions go to a data file the game loads
  local img = love.image.newImageData(CELL_W * 7, CELL_H * #swipes)
  local data = { "-- generated by tools/frogGen: do not edit", "return {",
    string.format("  cellW = %d, cellH = %d, originX = %d, originY = %d,", CELL_W, CELL_H, ORIGIN_X, ORIGIN_Y),
    "  -- per direction: row in the sheet, the mouth position, and the tongue's box per frame",
    "  -- ({ x, y, w, h } in sprite pixels from the feet origin, facing right; false = no tongue)",
    "  swipes = {" }
  for row, sw in ipairs(swipes) do
    local boxes = {}
    for i, f in ipairs(sw.frames) do
      local b = render(f.pose, CELL_W, CELL_H, f)
      blit(img, b, (i - 1) * CELL_W, (row - 1) * CELL_H)
      local x0, y0, x1, y1
      for y = 0, b.h - 1 do
        for x = 0, b.w - 1 do
          local c = get(b, x, y)
          if c == "R" or c == "r" or c == "T" or c == "q" then
            x0, y0 = math.min(x0 or x, x), math.min(y0 or y, y)
            x1, y1 = math.max(x1 or x, x), math.max(y1 or y, y)
          end
        end
      end
      boxes[i] = (x0 and f.length and f.length > 8) and
        string.format("{ %d, %d, %d, %d }", x0 - ORIGIN_X, y0 - ORIGIN_Y, x1 - x0 + 1, y1 - y0 + 1) or "false"
    end
    local m = mouthPoint(sw.frames[4].pose)
    data[#data + 1] = string.format("    %s = { row = %d, mouth = { %d, %d }, boxes = { %s } },",
      sw.name, row, math.floor(m[1] + 0.5) - ORIGIN_X, math.floor(m[2] + 0.5) - ORIGIN_Y, table.concat(boxes, ", "))
  end
  data[#data + 1] = "  },"
  data[#data + 1] = "}"
  save(img, "sprites/player/frog_tongue.png")
  local f = assert(io.open("sprites/player/frog_tongue.lua", "w"))
  f:write(table.concat(data, "\n") .. "\n")
  f:close()
  print("wrote sprites/player/frog_tongue.lua")
  love.event.quit()
end

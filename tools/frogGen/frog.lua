-- Draws the red-eyed tree frog from a pose. It has twice the map's pixel density: 1 art pixel is 1
-- screen pixel. Coordinates are pixels from the feet origin: x forward, y down, ground at 0. The body
-- is a set of smooth shapes shaded from above, so the markings follow the spine in every pose.
local F = {}
local W, H, OX, OY = 176, 168, 80, 102
F.W, F.H, F.OX, F.OY = W, H, OX, OY

local P = {
  o = "#0d170f", s = "#17401b",
  g1 = "#1f5a20", g2 = "#34852a", g3 = "#5cbb2c", g4 = "#8bdd3e", g5 = "#c3f56e",
  c1 = "#a79f74", c2 = "#d6cf9f", c3 = "#f4f0cc", c4 = "#fffde6",
  b1 = "#22327a", b2 = "#3556bd", b3 = "#5a86e6", y1 = "#e8cf5c",
  r1 = "#7d120f", r2 = "#bb2317", r3 = "#e83a22", r4 = "#ff7a4a", ring = "#141a33",
  wr1 = "#7d6a3e", wr2 = "#b59c62", wr3 = "#dcc890", wr4 = "#f3e7bd", -- the strip of reed around its hand
  k = "#0c0c0e", w = "#ffffff", m = "#1d4a1a",
  R = "#e65a78", r = "#b03a58", T = "#ffb3c4", q = "#f6c6d2", -- tongue, smear (only used by the tongue)
  o1 = "#9c4412", o2 = "#d96c1a", o3 = "#f58f2a", o4 = "#ffc065",
}
F.P = P
local GREEN = { "g1", "g2", "g3", "g4", "g5" }
local CREAM = { "c1", "c2", "c3", "c4", "c4" }
local BLUE = { "b1", "b1", "b2", "b3", "b3" }
local ORANGE = { "o1", "o2", "o3", "o4", "o4" }

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end
local function smin(a, b, k) local h = clamp(0.5 + 0.5 * (b - a) / k, 0, 1) return b + (a - b) * h - k * h * (1 - h) end
-- distance to a capsule whose radius tapers from ra to rb
local function cone(x, y, a, b, ra, rb)
  local dx, dy = b[1] - a[1], b[2] - a[2]
  local l2 = dx * dx + dy * dy
  local t = l2 > 0 and clamp(((x - a[1]) * dx + (y - a[2]) * dy) / l2, 0, 1) or 0
  local qx, qy = x - a[1] - dx * t, y - a[2] - dy * t
  return math.sqrt(qx * qx + qy * qy) - (ra + (rb - ra) * t), t
end

local function shadeIndex(sdf, x, y, r, bias)
  local d = sdf(x, y)
  local ny = (sdf(x, y + 0.5) - sdf(x, y - 0.5))
  local nx = (sdf(x + 0.5, y) - sdf(x - 0.5, y))
  local edge = clamp(1 + d / r, 0, 1)
  local v = (-ny * 0.95 + nx * 0.15) * edge + (bias or 0)
  if v > 0.74 then return 5 elseif v > 0.34 then return 4 elseif v > -0.3 then return 3 elseif v > -0.7 then return 2 end
  return 1
end

local function newBuf() return {} end
local function idx(x, y) return (y + OY) * W + (x + OX) end
local function set(b, x, y, c)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if x < -OX or y < -OY or x >= W - OX or y >= H - OY then b.clipped = true return end
  b[idx(x, y)] = c
end
local function get(b, x, y)
  if x < -OX or y < -OY or x >= W - OX or y >= H - OY then return nil end
  return b[idx(x, y)]
end

-- fills a shape; where it overlaps something already drawn it gets a thin dark seam
-- (pts and margin: points it is built on and how far it can reach from them, to skip empty space)
local function part(b, sdf, color, seam, pts, margin)
  local x0, y0, x1, y1 = 1e9, 1e9, -1e9, -1e9
  for _, p in ipairs(pts) do
    x0, y0 = math.min(x0, p[1]), math.min(y0, p[2])
    x1, y1 = math.max(x1, p[1]), math.max(y1, p[2])
  end
  for y = math.max(-OY, math.floor(y0 - margin)), math.min(H - OY - 1, math.ceil(y1 + margin)) do
    for x = math.max(-OX, math.floor(x0 - margin)), math.min(W - OX - 1, math.ceil(x1 + margin)) do
      local d = sdf(x, y)
      if d < 0 then b[idx(x, y)] = color(x, y)
      elseif seam and d < 1 and b[idx(x, y)] then b[idx(x, y)] = seam end
    end
  end
end

local function limb(b, pts, radii, far, ramps)
  for i = 1, #pts - 1 do
    local p, q, ra, rb = pts[i], pts[i + 1], radii[i], radii[i + 1]
    local ramp = ramps and ramps[i] or GREEN
    local sdf = function(x, y) return (cone(x, y, p, q, ra, rb)) end
    part(b, sdf, function(x, y)
      local n = shadeIndex(sdf, x, y, (ra + rb) / 2, far and -0.35 or 0.05)
      return ramp[far and math.max(1, n - 1) or n]
    end, "s", { p, q }, 6)
  end
end

-- a long foot and three toes ending in round pads. fan: toe angles in degrees around dir
local function foot(b, heel, ball, dir, far, size, fan)
  local a0 = math.atan2(dir[2], dir[1])
  local function tone(n) return ORANGE[far and math.max(1, n - 1) or n] end
  local sdf = function(x, y) return (cone(x, y, heel, ball, 1.35 * size, 1.25 * size)) end
  part(b, sdf, function(x, y) return tone(shadeIndex(sdf, x, y, 1.6, 0.1)) end, nil, { heel, ball }, 4)
  fan = fan or { -32, 0, 26 }
  for i, deg in ipairs(fan) do
    local a = a0 + math.rad(deg)
    local len = fan.lens and fan.lens[i] * size or ((deg == 0) and 8 * size or 6.5 * size)
    local tip = { ball[1] + math.cos(a) * len, ball[2] + math.sin(a) * len }
    for i = 0, 14 do -- the toe
      set(b, ball[1] + (tip[1] - ball[1]) * i / 14, ball[2] + (tip[2] - ball[2]) * i / 14, tone(3))
    end
    for y = -2, 2 do for x = -2, 2 do
      if x * x + y * y <= 2 then set(b, tip[1] + x, tip[2] + y, tone((y < 0) and 4 or 3)) end
    end end
  end
end

local function rot(x, y, a) return x * math.cos(a) - y * math.sin(a), x * math.sin(a) + y * math.cos(a) end

-- the head in side view, snout to the right: flat crown, pointed snout, long jaw
local HEAD = { { -8, -2.5 }, { -2, -4.6 }, { 5, -3.6 }, { 12, -1.6 }, { 13, 0 }, { 10.5, 1.6 }, { 2, 4 }, { -6, 4 } }
local HEAD_ROUND = 1.3
local JAW = { { -5, 3 }, { 2, 5.5 }, { 9, 8.5 }, { 9.5, 7.5 }, { 2, 2 } } -- hangs open for the tongue
local function polygon(x, y, v)
  local d, sgn, j = 1e9, 1, #v
  for i = 1, #v do
    local a, b = v[i], v[j]
    local ex, ey, wx, wy = b[1] - a[1], b[2] - a[2], x - a[1], y - a[2]
    local t = clamp((wx * ex + wy * ey) / (ex * ex + ey * ey), 0, 1)
    d = math.min(d, (wx - ex * t) ^ 2 + (wy - ey * t) ^ 2)
    if (a[2] > y) ~= (b[2] > y) and x < ex * (y - a[2]) / ey + a[1] then sgn = -sgn end
    j = i
  end
  return sgn * math.sqrt(d)
end

local function body(b, p)
  local pel, ch, hd, ha = p.pelvis, p.chest, p.head, p.headRot or 0
  local rp, rc = p.rp or 3.8, p.rc or 5.4
  local thx, thy = rot(0, 4, ha)
  local th = { hd[1] + thx, hd[2] + thy }
  local trunk = function(x, y) return smin((cone(x, y, pel, ch, rp, rc)), (cone(x, y, ch, hd, rc, 4.4)), 2) end
  local headf = function(x, y)
    local lx, ly = rot(x - hd[1], y - hd[2], -ha)
    local d = polygon(lx, ly, HEAD) - HEAD_ROUND
    if p.mouth then d = math.min(d, polygon(lx, ly, JAW) - 0.8) end
    if p.throat then d = smin(d, (cone(x, y, th, th, 1.5 + 2.4 * p.throat, 2)), 1.5) end
    return d
  end
  local all = function(x, y) return smin(trunk(x, y), headf(x, y), 3) end
  local ux, uy = ch[1] - pel[1], ch[2] - pel[2]
  local L = math.sqrt(ux * ux + uy * uy) ux, uy = ux / L, uy / L
  part(b, all, function(x, y)
    local n = shadeIndex(all, x, y, 5.5)
    local hx, hy = rot(x - hd[1], y - hd[2], -ha)
    -- the mouth: a long straight line from the snout, turning up a little at the back
    local my = 1.1 + (13 - hx) * 0.1 - math.max(0, -1 - hx) * 0.5
    if hx > -5 and hy > -8 then
      if p.mouth then
        if hx > 1 and hy > my - 0.6 and hy < 2.4 + (hx - 1) * 0.6 then return "r1" end
      elseif math.abs(hy - my) < 0.55 then return "m" end
      if hy > my then return CREAM[n] end
      if math.abs(hx - 11) < 0.6 and math.abs(hy + 0.9) < 0.6 then return "g1" end -- nostril
      if hy > my - 1.5 and hx > 4 then return "g5" end -- the pale lip
      return GREEN[n]
    end
    -- trunk: s along the spine, v toward the belly
    local s = (x - pel[1]) * ux + (y - pel[2]) * uy
    local v = -(x - pel[1]) * uy + (y - pel[2]) * ux
    local k = rp + (rc - rp) * clamp(s / L, 0, 1) -- the body's half width here
    if v > 0.62 * k then return CREAM[n] end
    if v > 0.02 * k and s > -2 then
      if (s + 40) % 5 < 1.2 then return "y1" end
      return BLUE[n]
    end
    if v > -0.2 * k and s > -2 then return "y1" end -- cream-yellow line between back and flank
    return GREEN[n]
  end, nil, { pel, ch, hd }, 18)
end

local function eye(b, p)
  local ha = p.headRot or 0
  local ex, ey = rot(0.5, -3.4, ha)
  ex, ey = math.floor(p.head[1] + ex + 0.5), math.floor(p.head[2] + ey + 0.5)
  local R = 4.5
  for y = -6, 6 do for x = -6, 6 do
    local d = math.sqrt(x * x + y * y)
    if d < R + 1 then
      local c
      if d >= R then c = (y < -1) and "g4" or ((x + y < 1) and "g2" or nil)   -- the lid's fold
      elseif d >= R - 1 then c = "ring"                                        -- dark ring
      else
        local v = -y * 0.8 - x * 0.45
        c = (v > 1.9) and "r4" or (v > -1.5) and "r3" or "r2"
      end
      if p.blink and d < R then c = (y == 1) and "g1" or ((y < -1) and "g4" or "g3") end
      if c then set(b, ex + x, ey + y, c) end
    end
  end end
  if not p.blink then
    for y = -2, 2 do set(b, ex + 1, ey + y, "k") end
    for y = -1, 1 do set(b, ex, ey + y, "k") end
    set(b, ex - 1, ey - 2, "w") set(b, ex, ey - 2, "w") set(b, ex - 1, ey - 1, "w")
  end
end

local function outline(b, n)
  for _ = 1, n do
    local add = {}
    for y = -OY, H - OY - 1 do for x = -OX, W - OX - 1 do
      if not get(b, x, y) and (get(b, x + 1, y) or get(b, x - 1, y) or get(b, x, y + 1) or get(b, x, y - 1)) then add[#add + 1] = idx(x, y) end
    end end
    for _, i in ipairs(add) do b[i] = "o" end
  end
end

--[[ pose: pelvis, chest, head {x,y}, headRot, rp/rc (half width at the hips and chest), throat 0..1 (more = puffed up),
     blink, mouth (open); legF/legB (near, far) { hip, knee, heel, ball, dir, fan };
     armF/armB { shoulder, elbow, hand, dir, fan }; dir is where the toes point, fan their spread.
     overlay(b): draws over the frog before the outline; under(b): behind it ]]
function F.render(p, under, overlay)
  local b = newBuf()
  local function leg(l, far)
    limb(b, { l[3], l[2] }, { 1.5, 2.1 }, far)             -- shin
    foot(b, l[3], l[4], l[5], far, 1, l[6])
    limb(b, { l[1], l[2] }, { 3.7, 2.3 }, far)             -- thigh over the shin
  end
  local function arm(a, far)
    limb(b, { a[1], a[2], a[3] }, { 2.1, 1.7, 1.3 }, far, { BLUE, GREEN })
    foot(b, a[3], a[3], a[4], far, 0.85, a[5])
  end
  if under then under(b) end
  arm(p.armB, true) leg(p.legB, true)
  body(b, p)
  leg(p.legF) eye(b, p) arm(p.armF)
  if not F.bare then
    -- a strip of reed wound around the wrist and hand, with a loose end
    local e, h, d = p.armF[2], p.armF[3], p.armF[4]
    local a = { e[1] + (h[1] - e[1]) * 0.45, e[2] + (h[2] - e[2]) * 0.45 }
    local l = math.sqrt(d[1] ^ 2 + d[2] ^ 2)
    local q = { h[1] + d[1] / l * 2.2, h[2] + d[2] / l * 2.2 }
    local ux, uy = q[1] - a[1], q[2] - a[2]
    local L = math.sqrt(ux * ux + uy * uy) ux, uy = ux / L, uy / L
    part(b, function(x, y) return (cone(x, y, a, q, 2.2, 2.9)) end, function(x, y)
      local s = (x - a[1]) * ux + (y - a[2]) * uy + ((x - a[1]) * -uy + (y - a[2]) * ux) * 0.5
      local up = (x - a[1]) * -uy + (y - a[2]) * ux
      if (s + 30) % 3 < 1 then return "wr1" end
      return up * (ux >= 0 and 1 or -1) < -0.8 and "wr4" or "wr3"
    end, "s", { a, q }, 5)
    for i = 0, 5 do set(b, a[1] - i * 0.9, a[2] + 1 + i * 0.75, i % 2 == 0 and "wr3" or "wr2") end
  end
  if overlay then overlay(b) end
  outline(b, 2)
  return b
end

-- where the tongue leaves the mouth
function F.mouth(p)
  local x, y = rot(5, 3.4, p.headRot or 0)
  return { p.head[1] + x, p.head[2] + y }
end

F.set, F.get = set, get

-- copies a drawn frame into an image at px, py
function F.blit(img, b, px, py)
  for k, c in pairs(b) do
    if type(k) == "number" then
      local s = P[c]
      img:setPixel(px + k % W, py + math.floor(k / W), tonumber(s:sub(2, 3), 16) / 255,
        tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255, 1)
    end
  end
end

return F

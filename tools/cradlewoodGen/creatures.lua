-- The creatures of the Cradlewood, drawn with the same kit as the game's other creatures: Hush in her bag and without
-- it, baglings, reed skaters and cradles. Coordinates are screen pixels.
local Kit = require("bugKit")
local H = {}
local sin, cos, pi, floor, min, max, abs, sqrt = math.sin, math.cos, math.pi, math.floor, math.min, math.max, math.abs, math.sqrt
local function hash(a, b) local v = sin(a * 127.1 + (b or 0) * 311.7) * 43758.5453 return v - floor(v) end

-- dark to light
local OUT = "#0a0b0e"
local TWIG = {
  { "#1d1a1b", "#332d2b", "#50463f", "#716459", "#94867a", "#b9ac9d" },
  { "#1a1715", "#2d2520", "#483a2f", "#675443", "#87705a", "#a98f74" },
  { "#1c1e20", "#303437", "#4a5052", "#687070", "#8a928d", "#b1b7ac" },
}
local SILK = { "#3d4148", "#5f6468", "#83888a", "#a8aba6", "#cbcbc0", "#e8e5d6" }
local SKIN = { "#4d3a3c", "#7a5e59", "#a78a7c", "#cdb3a0", "#e8d6c2", "#f8eede" }
-- the same ramp with steps in between, for large round shapes
local function fine(r, k)
  local t = {}
  for i = 1, #r - 1 do for j = 0, k - 1 do
    local s = "#"
    for c = 2, 6, 2 do local a, b = tonumber(r[i]:sub(c, c + 1), 16), tonumber(r[i + 1]:sub(c, c + 1), 16) s = s .. ("%02x"):format(floor(a + (b - a) * j / k + 0.5)) end
    t[#t + 1] = s
  end end
  t[#t + 1] = r[#r]
  return t
end
local HEAD = fine({ "#3f2f2e", "#6d544b", "#9c7f6e", "#c4a78f", "#dfc9b0", "#f3e6d0" }, 3)
local MARK = fine({ "#1a1012", "#291a1a", "#3b2725", "#533832", "#6a4a3f" }, 2)
local LEG = { "#1b1212", "#32211e", "#523730", "#7c5745", "#a67c5f" }
local THORN = { "#4a4034", "#7d6d56", "#b3a17f", "#d9caa4", "#f3e8c8" }
local LEAF = { "#2f3d26", "#4b5f34", "#718646", "#9db160", "#c6d384" }
local REED = { "#4a3f29", "#7b6b45", "#ab9763", "#d2be86", "#eedfae" }
local GLOW = { "#b4581c", "#e08a32", "#f9b950", "#ffdc86", "#fff5cd" }
H.GLOW = {} for _, c in ipairs(GLOW) do H.GLOW[c] = true end

-- the knot: clumsy, off centre, two loose ends. The same one that ties the frog's wrap
function H.knot(b, x, y, k)
  b:stroke({ { x - 2 * k, y }, { x - 6 * k, y + 5 * k }, { x - 7 * k, y + 11 * k } }, { 1.5 * k, 1.2 * k, 0.8 * k }, REED)
  b:stroke({ { x + 2 * k, y }, { x + 8 * k, y + 2 * k }, { x + 10 * k, y + 6 * k } }, { 1.5 * k, 1.2 * k, 0.8 * k }, REED)
  b:ellipse(x - 2.4 * k, y - 1 * k, 3.6 * k, 2.4 * k, REED, { seam = OUT, rot = 0.5 })
  b:ellipse(x + 2.2 * k, y, 3.2 * k, 2.2 * k, REED, { seam = OUT, rot = -0.4 })
end

-- a woven willow pod. x, y: the middle of its top; r: half its width. open: untied, its light gone; light: 0..1
function H.cradle(b, x, y, r, o)
  o = o or {}
  local h = r * 2.7
  for yy = 0, floor(h) do
    local v = yy / h
    local w = r * sin(pi * (0.08 + 0.92 * v) ^ 0.8) ^ 0.62
    if o.open then w = r * (v < 0.42 and 0 or sqrt(max(0, 1 - ((v - 0.42) / 0.58) ^ 2))) ^ 0.7 * 1.15 end
    for q = -floor(w), floor(w) do
      local u = q / max(1, w)
      local lon = math.asin(max(-1, min(1, u))) / pi * 2
      local rib, band = (lon * 3.2 + 20) % 1, (v * h / (r * 0.42) + sin(u * 2) * 0.2) % 1
      local over = (floor(lon * 3.2 + 20) + floor(v * h / (r * 0.42))) % 2 == 0
      local c
      if band < 0.5 and (over or rib > 0.42) then c = Kit.tone(TWIG[2], u, (band - 0.25) * 2.4, o.open and 0.12 or -0.45)
      elseif rib < 0.42 then c = Kit.tone(TWIG[1], u * 0.8 + (rib - 0.2) * 1.5, -0.2, o.open and 0 or -0.6)
      elseif o.open then c = "#15110f"
      else local g = 1 - sqrt(u * u + ((v - 0.58) * 1.9) ^ 2) c = GLOW[max(1, min(5, floor(2 + g * 4)))] end
      b:set(x + q, y + yy, c)
    end
  end
  if o.open then -- the sides folded back like petals, and the rim
    for _, d in ipairs({ -1, 1 }) do
      for k = 0, 3 do
        b:stroke({ { x + d * r * (1 - k * 0.12), y + h * 0.46 }, { x + d * r * (1.4 - k * 0.1), y + h * (0.3 + k * 0.05) }, { x + d * r * (1.75 - k * 0.16), y + h * (0.36 + k * 0.08) } }, { 1.8, 1.5, 0.8 }, TWIG[1 + k % 2])
      end
    end
    for q = -floor(r * 1.1), floor(r * 1.1) do b:set(x + q, y + h * 0.42, TWIG[2][6]) b:set(x + q, y + h * 0.42 + 1, TWIG[2][4]) end
    for _, d in ipairs({ -1, 1 }) do b:line(x, y - h * 0.15, x + d * r * 1.02, y + h * 0.42, REED[3]) end
  else
    for k = -1, 1, 2 do -- two willow leaves tucked under the knot
      b:stroke({ { x, y + 3 }, { x + k * r * 0.7, y + h * 0.1 }, { x + k * r * 1.15, y + h * 0.3 } }, { 0.8, r * 0.13, 0.5 }, LEAF, -0.2)
    end
  end
  if not o.open then H.knot(b, x, y + 2, r / 13) end
end

-- the bag: sticks tied on in rows, each hanging over the next, on a lining of silk.
-- path(t), width(t) for t in 0 (neck) .. 1 (tail); layers 3 .. 0 of sticks left
function H.bag(b, path, width, len, layers, seed, k)
  k = k or 1
  for i = 0, floor(len * 1.6) do
    local t = i / (len * 1.6)
    local x, y = path(t)
    local w = width(t) * 0.86
    for q = -w, w do
      local u = q / w
      local fold = sin(u * 9 + t * 5 + seed) * 0.28 + sin(t * len * 0.3 / k) * 0.12
      b:set(x + q, y + u * u * -3, Kit.tone(SILK, u, -0.1, fold - 0.45 - t * 0.2))
    end
  end
  local rows = 13
  for row = rows, 0, -1 do
    local t0 = row / rows * 0.86
    local n = floor(7 + width(t0) / (5.2 * k))
    for j = 0, n do
      local id = row * 40 + j + seed * 7
      local u = (j + (row % 2) * 0.5 + (hash(id, 1) - 0.5) * 0.7) / n * 2 - 1
      local keep = layers >= 3 or hash(id, 9) < ({ [0] = 0.04, 0.26, 0.6 })[layers]
      if keep and abs(u) <= 1.05 then
        local t1 = t0 + (0.16 + 0.16 * hash(id, 2)) * (1 - 0.2 * abs(u))
        local x0, y0 = path(t0)
        local x1, y1 = path(min(1.03, t1))
        local out = 1 + 0.22 * hash(id, 3)
        local a = { x0 + u * width(t0) * 0.94, y0 - u * u * 3 }
        local z = { x1 + u * width(min(1, t1)) * out + u * 5 * k, y1 + (hash(id, 4) - 0.3) * 7 * k }
        local kind = hash(id, 5)
        local bias = -0.28 * abs(u) - (u > 0.3 and 0.22 or 0) + (hash(id, 6) - 0.5) * 0.45
        if kind < 0.07 then -- a shard of bark
          b:ellipse((a[1] + z[1]) / 2, (a[2] + z[2]) / 2, 11 * k, 6 * k, TWIG[3], { seam = OUT, rot = math.atan2(z[2] - a[2], z[1] - a[1]), bias = bias })
        elseif kind < 0.16 and abs(u) > 0.5 then -- a thorn, pointing out
          b:stroke({ a, { z[1] + u * 9 * k, z[2] - 6 * k } }, { 3.2 * k, 0.6 }, THORN, bias)
        elseif kind < 0.24 then
          b:stroke({ a, { (a[1] + z[1]) / 2 + 2, (a[2] + z[2]) / 2 }, z }, { 1, 2.6 * k, 0.6 }, LEAF, bias - 0.3)
        else
          local r = (1.7 + 1.5 * hash(id, 7)) * k
          b:stroke({ { a[1] + 1, a[2] + 1 }, { z[1] + 1.6 * k, z[2] + 1 } }, { r + 0.9 * k, r + 0.7 * k }, { "#100e10", "#151214" })
          b:stroke({ a, z }, { r, r * 0.8 }, TWIG[1 + floor(hash(id, 8) * 3)], bias)
          if r > 2 then b:ellipse(z[1], z[2], r * 0.8, r * 0.6, TWIG[2], { bias = 0.7 }) end
        end
      end
    end
  end
end

-- her head, turned a little toward us and facing right: a narrow mask of a face. k: size; sad: lids half down;
-- hood: the top of the bag drawn up round it
function H.head(b, x, y, k, o)
  o = o or {}
  local R = o.rot or 0
  local c, s = cos(R), sin(R)
  local function T(px, py) return x + (px * c - py * s) * k, y + (px * s + py * c) * k end
  local function P(px, py) return { T(px, py) } end
  local function ell(px, py, rx, ry, rmp, e) local X, Y = T(px, py) e = e or {} e.rot = (e.rot or 0) + R b:ellipse(X, Y, rx * k, ry * k, rmp, e) end
  if o.hood then
    for ring = 1, 2 do for i = 0, 13 do -- twigs and leaves, fanned out behind
      local a = 2.35 + i / 13 * 2.75 + (hash(i, ring) - 0.5) * 0.12
      local r = (ring == 1 and 37 or 30) + (hash(i, ring + 4) - 0.5) * 9
      local from, to = P(-4 + cos(a) * 14, 1 + sin(a) * 16), P(-4 + cos(a) * r * 0.92, 1 + sin(a) * r)
      local kind = hash(i, ring + 8)
      if kind < 0.3 then b:stroke({ from, P(-4 + cos(a) * r * 0.65, 1 + sin(a) * r * 0.65), to }, { 1.5 * k, 3.4 * k, 0.6 }, LEAF, -0.2)
      else
        b:stroke({ from, to }, { 3.4 * k, 2.8 * k }, { "#100e10", "#151214" })
        b:stroke({ from, to }, { 2.5 * k, 1.9 * k }, TWIG[1 + floor(hash(i, ring + 12) * 3)], (hash(i, ring + 2) - 0.6) * 0.5)
      end
    end end
    ell(-3, 1, 25, 27, SILK, { seam = OUT, bias = -0.55, color = function(lx, ly, nx, ny)
      if (math.atan2(ly, lx) * 9) % 2 < 0.7 then return Kit.tone(SILK, nx, ny, -0.9) end
    end })
    ell(0, 2, 21, 24, { "#131216", "#1b1a1f", "#25232a" }) -- the dark inside it
  end
  -- feelers like a moth's, folded back and never opened
  local function feeler(x0, y0, dx, len, far)
    local px, py
    for i = 0, 26 do
      local t = i / 26
      local fx, fy = x0 + dx * t * len - sin(t * 2.6) * 3 * (dx < 0 and 1 or -1), y0 - sin(t * 2.5) * len * 0.62
      if px then b:stroke({ P(px, py), P(fx, fy) }, { (1.5 - t * 0.7) * k, (1.5 - t * 0.7) * k }, LEG, far and -0.1 or 0.35) end
      if i > 4 and i % 2 == 0 then
        local l = 6.5 * sin(t * pi) + 1.5
        b:stroke({ P(fx, fy), P(fx + dx * 2.5, fy + l) }, { 0.75 * k, 0.4 * k }, SILK, far and -0.5 or -0.05)
      end
      px, py = fx, fy
    end
  end
  feeler(11, -15, 0.55, 17, true)
  -- the mask: broad over the brow, drawn in at the cheeks, a small chin
  local function wide(v) -- v: -1 crown .. 1 chin
    return v < -0.1 and 18.5 * sqrt(max(0, 1 - ((v + 0.1) / 0.9) ^ 2)) ^ 0.85 or 18.5 - 12 * ((v + 0.1) / 1.1) ^ 1.7
  end
  local M = floor(34 * k)
  for yy = -M, M do for xx = -M, M do
    local lx, ly = (xx * c + yy * s) / k, (-xx * s + yy * c) / k
    local v = ly / 24
    if abs(v) < 1 then
      local w = wide(v)
      local lean = 2.5 * (v + 1) * 0.5 -- the chin points the way she looks
      local u = (lx - lean) / w
      if v > 0.86 then u = u / sqrt(max(0.02, 1 - ((v - 0.86) / 0.14) ^ 2)) end
      if abs(u) < 1 then
        local col
        local cheek = (u > 0.05 and -0.16 or 0) - max(0, v) * 0.3
        -- f: where on the face, 0 being its middle, which is turned to the right
        local f = math.asin(u) / (pi / 2) - 0.3
        local fork = abs(f) - (v + 0.62) * 0.62 -- the seam every caterpillar has, splitting over the brow
        if v < -0.6 and abs(f) < 0.035 or v >= -0.62 and v < 0.12 and abs(fork) < 0.04 then col = Kit.tone(MARK, u, v, 0.35)
        else
          for _, m in ipairs({ { -1.04, 0.13 }, { -0.64, 0.11 }, { 0.5, 0.08 } }) do -- dark bars, tapering down past the eyes
            local at = m[1] + 0.2 * (v + 0.4) ^ 2
            local thick = m[2] * max(0, 1 - ((v + 0.35) / (m[1] < -1 and 0.95 or 0.5)) ^ 2)
            if abs(f - at) < thick then col = Kit.tone(MARK, u, v, 0.1) end
          end
        end
        if not col and hash(floor(lx * 1.3), floor(ly * 1.3)) > 0.975 then col = Kit.tone(HEAD, u, v, cheek - 0.3) end
        b:set(x + xx, y + yy, col or Kit.tone(HEAD, u * 0.95, v * 0.9, cheek + 0.05))
      elseif abs(u) < 1 + 1.2 / (w * k) and b:get(x + xx, y + yy) then b:set(x + xx, y + yy, OUT) end
    end
  end end
  -- two wet dark eyes, set low, lids heavy at the outside
  local function eye(ex, ey, rx, ry, out)
    ell(ex, ey + 1, rx + 1.7, ry + 1.5, HEAD, { bias = -0.45 })
    ell(ex, ey, rx, ry, { "#08070a", "#0d0c11", "#15131b", "#231f2e", "#3d3650" }, { color = function(lx, ly, nx, ny)
      local px, py = lx / k, ly / k
      local lid = o.sad and -ry * 0.34 - out * px * 0.36 or -ry * 0.82
      if py < lid then return py > lid - 1 and MARK[2] or Kit.tone(HEAD, nx, ny * 0.6, -0.1) end
      if py > ry * 0.5 and abs(px) < rx * 0.6 then return "#4b4263" end
    end })
    local gx, gy = T(ex + 1.2, ey - ry * 0.05)
    for q = 0, max(0, floor(1.5 * k) - 1) do for w = 0, max(0, floor(1.3 * k) - 1) do b:set(gx + q, gy + w, "#ffffff") end end
  end
  eye(-1.5, 4, 5.4, 6.4, 1)
  eye(12.4, 4, 3.3, 5.9, -1)
  for i, q in ipairs({ { -8, 10.5 }, { -5, 13.2 }, { -1, 14.2 }, { 13.4, 12.6 } }) do ell(q[1], q[2], 1.15, 1.15, MARK, { bias = -0.2 }) end
  for _, q in ipairs({ { 5.2, 19.4, 1.8, 2.5, 0.35 }, { 8.4, 19.4, 1.5, 2.4, -0.35 } }) do ell(q[1], q[2], q[3], q[4], MARK, { rot = q[5], seam = "#1a1012", bias = 0.25 }) end -- a small, shut mouth
  feeler(-1, -18, -1, 23)
end

function H.arm(b, pts, k, far)
  local rmp = far and { LEG[1], LEG[1], LEG[2], LEG[3] } or LEG
  local r = { 5.2 * k, 3.8 * k, 2.4 * k }
  for i = 1, 2 do b:stroke({ { pts[i][1], pts[i][2] }, { pts[i + 1][1], pts[i + 1][2] } }, { r[i] + 1.3, r[i + 1] + 1.2 }, { OUT, OUT }) end
  b:stroke(pts, r, rmp, 0.1)
  b:ellipse(pts[2][1], pts[2][2], 4 * k, 3.8 * k, rmp, { bias = 0.1 })
  local a = math.atan2(pts[3][2] - pts[2][2], pts[3][1] - pts[2][1]) + (pts.curl or 0.8)
  local e = pts[3]
  b:stroke({ e, { e[1] + cos(a) * 8 * k, e[2] + sin(a) * 8 * k }, { e[1] + cos(a + 0.7) * 13 * k, e[2] + sin(a + 0.7) * 13 * k } }, { 2.4 * k, 1.8 * k, 0.7 }, THORN, 0)
end

-- Hush in her bag, hanging head up, facing right; the origin is her neck.
-- layers: 3..0; pose: "shh", "rock" (holds a cradle), "reach", "spent"; bend: how the bag swings
function H.hush(o)
  local b = Kit.cell(420, 440, 190, 110)
  local L, bend = 232, o.bend or 0
  local function path(t) return bend * t * t + sin(t * 3) * 4, 4 + t * L * (1 - abs(bend) * 0.0012) end
  local function width(t) return 25 + 37 * sin(min(1, t * 1.75 + 0.06) * pi / 2) * (1 - max(0, t - 0.45) * 0.55) - max(0, t - 0.8) * 95 end
  local p = o.pose or "shh"
  local A = ({
    shh = { near = { { 18, -2 }, { 58, 14 }, { 35, -18 }, curl = -0.5 }, far = { { 20, 4 }, { 62, 34 }, { 84, 12 } } },
    rock = { near = { { 16, 4 }, { 54, 30 }, { 88, 8 }, curl = -0.3 }, far = { { 20, -2 }, { 58, -14 }, { 92, -34 } } },
    reach = { near = { { 18, 0 }, { 62, 2 }, { 104, 30 } }, far = { { 20, -4 }, { 66, -22 }, { 108, -8 } } },
    spent = { near = { { 14, 10 }, { 40, 44 }, { 60, 74 } }, far = { { 22, 4 }, { 54, 34 }, { 78, 60 } } },
  })[p]
  local hx, hy, rot = 9, -36, -0.1
  if p == "rock" then rot, hx = 0.24, 14 elseif p == "spent" then rot, hx, hy = 0.55, 24, -24 elseif p == "reach" then hx = 16 end
  H.arm(b, A.far, 1, true)
  H.bag(b, path, width, L, o.layers or 3, 3)
  -- the soft body between bag and head, then a ruff of silk with leaves stuck in it
  for i = 2, 0, -1 do b:ellipse(2 + i * hx * 0.22, -2 - i * 9, 22 - i * 1.5, 12, SKIN, { seam = OUT, bias = -0.3, rot = rot * 0.5 }) end
  for i = -6, 6 do
    local u = i / 6
    b:stroke({ { u * 24, 1 + u * u * -5 }, { u * 33 + sin(i * 2.3) * 3, 15 - u * u * 7 + (i % 2) * 4 } }, { 5, 1.6 }, SILK, -0.12 - 0.22 * u)
    if i % 3 == 0 then b:stroke({ { u * 26, 2 }, { u * 33, 10 }, { u * 39, 23 } }, { 1, 2.8, 0.6 }, LEAF, 0.1 - 0.2 * u) end
  end
  H.head(b, hx, hy, 1.12, { rot = rot, sad = p ~= "reach", hood = (o.layers or 3) > 1 })
  if p == "rock" then H.cradle(b, 92, -6, 19) end
  H.arm(b, A.near, 1)
  if (o.layers or 3) < 3 then -- loose ends where sticks have gone
    for i = 1, (3 - o.layers) * 5 do
      local t = 0.2 + 0.7 * hash(i, 4) local x, y = path(t) local u = hash(i, 5) * 2 - 1
      b:line(x + u * width(t), y, x + u * width(t) * 1.15 + 3, y + 12 + 12 * hash(i, 6), SILK[5])
    end
  end
  b:outline(OUT, 2)
  return b
end

-- Hush without it. pts: a curve (t -> x, y) her body lies along, tail to head; arms: lists for H.arm
function H.bare(o)
  local b = Kit.cell(360, 420, 170, 220)
  for _, a in ipairs(o.far or {}) do H.arm(b, a, 0.8, true) end
  local n = 13
  for i = 0, n do
    local t = i / n
    local x, y = o.body(t)
    local x2, y2 = o.body(min(1, t + 0.02)) local x1, y1 = o.body(max(0, t - 0.02))
    local r = 6.5 + 10.5 * sin(min(1, t * 1.35) * pi / 2)
    local rot = math.atan2(y2 - y1, x2 - x1)
    if i > 2 and i < 9 and i % 2 == 0 then -- stubby back feet
      local a = rot + pi / 2 * (o.side or 1)
      b:stroke({ { x, y }, { x + cos(a) * (r + 5), y + sin(a) * (r + 5) } }, { 4.5, 3 }, SKIN, -0.25)
    end
    b:ellipse(x, y, 9, r, SKIN, { seam = "#5d4644", rot = rot, color = function(lx, ly, nx, ny)
      if i >= n - 3 and ly * (o.side or 1) < -r * 0.15 and abs(lx) < 5 then return Kit.tone(MARK, nx, ny, 0.3) end -- plates behind her head
      if hash(floor(lx / 2) + i * 9, floor(ly / 2)) > 0.955 then return SKIN[2] end
    end })
  end
  for i = 1, 7 do -- rags of silk still stuck to her
    local t = 0.08 + i * 0.09 local x, y = o.body(t)
    b:stroke({ { x, y + 8 }, { x + sin(i * 3) * 5, y + 22 + 14 * hash(i, 2) } }, { 2, 0.6 }, SILK, -0.1)
  end
  local hx, hy = o.body(1)
  H.head(b, hx + (o.hx or 6), hy + (o.hy or -12), 0.95, { rot = o.headRot, sad = true })
  if o.cradle then H.cradle(b, o.cradle[1], o.cradle[2], o.cradle[3] or 19) end
  for _, a in ipairs(o.near or {}) do H.arm(b, a, 0.8) end
  b:outline(OUT, 2)
  return b
end

-- a bagling: closed, or with its head out (and dazed)
function H.bagling(o)
  local b = Kit.cell(120, 130, 60, 40)
  local function path(t) return sin(t * 3) * 2, t * 56 end
  local function width(t) return 7 + 11 * sin(min(1, t * 1.9) * pi / 2) - max(0, t - 0.75) * 34 end
  H.bag(b, path, width, 56, 3, o.seed or 1, 0.55)
  if o.out then
    b:ellipse(1, -3, 9, 6, SKIN, { seam = OUT, bias = -0.2 })
    H.head(b, 3, -15, 0.56, { rot = o.rot or -0.1 })
    H.arm(b, { { 5, -2 }, { 18, 6 }, { 25, 0 } }, 0.45)
  else
    for i = -2, 2 do b:stroke({ { i * 1.5, -5 }, { i * 4, 6 } }, { 1.2, 2 }, SILK, -0.1) end
  end
  b:outline(OUT, 1)
  return b
end

-- a reed skater: a pond skater on long legs with a thorn for a lance. The origin is on the water under its middle.
-- step: 0..1, where in a stroke its legs are; dip: pushed down; pull: the lance drawn back (windup, < 0) or thrust
-- (> 0), the body leaning with it; held = false: without the lance, which the game draws aimed (H.skaterLance), held
-- at (38 + pull, cy + 5) where cy is -12 drawn back and -19 otherwise
function H.skater(o)
  o = o or {}
  local b = Kit.cell(260, 90, 120, 70)
  local dark = { "#14161a", "#22282c", "#37423f", "#54645a", "#7d8f78", "#a9b797" }
  local cy = o.dip and -7 or -19
  local pull = o.pull or 0
  cy = cy + (pull < 0 and 7 or 0) -- crouched, ready to spring
  local function leg(x, kx, ky, fx, r, w) b:stroke({ { x, cy + 2 }, { kx, ky }, { fx, 0 } }, { w or 2.2, 1.7, 0.8 }, r, 0.15) b:line(fx - 4, 0, fx + 5, 0, r[4] or r[3]) end
  local far = { dark[1], dark[2], dark[3], dark[3] }
  local row = o.step and sin(o.step * pi * 2) * 9 or 0
  leg(-4, -34 - row * 0.4, cy - 19, -62 - row, far) leg(6, 30 - row * 0.4, cy - 17, 54 - row, far)
  b:ellipse(-14, cy, 29, 5.5, dark, { rot = 0.05, seam = OUT, color = function(lx, ly, nx, ny) if (lx + 60) % 7 < 1.2 then return dark[1] end end })
  b:ellipse(12, cy - 1, 13, 7, dark, { seam = OUT, rot = -0.08 })
  b:stroke({ { -38, cy - 4 }, { -6, cy - 8 }, { 12, cy - 8 } }, { 0.8, 3, 1.5 }, LEAF, 0) -- a folded leaf for a cape
  local hx = pull * 0.35 -- the head leans into the thrust, or back from it
  b:ellipse(28 + hx, cy - 2, 8, 6.5, dark, { seam = OUT })
  b:ellipse(31 + hx, cy - 4, 3.6, 3.8, { "#5b2d14", "#a3521c", "#e08a34", "#ffcf7d" }, { seam = OUT })
  for _, a in ipairs({ { 50, -16 }, { 46, -22 } }) do b:stroke({ { 32 + hx, cy - 7 }, { a[1] - 8 + hx, cy + a[2] + 5 }, { a[1] + 4 + hx, cy + a[2] + 4 } }, { 1.2, 0.9, 0.6 }, dark, 0.2) end
  -- the lance: one long pale thorn, bound with reed where it is held
  local lx = pull
  if o.held ~= false then H.lance(b, 38 + lx, cy + 5) end
  b:stroke({ { 20, cy + 3 }, { 30 + lx * 0.5, cy + 13 }, { 38 + lx, cy + 6 } }, { 2.2, 1.8, 1.4 }, dark, 0.2)
  leg(-10, -46 + row * 0.4, cy - 15, -84 + row, dark) leg(2, 38 + row * 0.4, cy - 13, 74 + row, dark)
  b:outline(OUT, 1)
  return b
end

-- the lance: one long pale thorn, bound with reed where it is held at x, y
function H.lance(b, x, y)
  b:stroke({ { x - 30, y + 3 }, { x + 8, y }, { x + 78, y - 4 } }, { 2.6, 3.4, 0.5 }, THORN, 0.1)
  for q = 0, 3 do b:line(x - 8 + q * 3, y - 2, x - 6 + q * 3, y + 4, REED[4]) end
end

-- the lance on its own, held at the origin, for the game to aim
function H.skaterLance()
  local b = Kit.cell(260, 90, 120, 70)
  H.lance(b, 0, 0)
  b:outline(OUT, 1)
  return b
end
return H

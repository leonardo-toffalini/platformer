-- Paints a pane of swamp from its ASCII cells, with no tiles: the great tree is the cells' shape with
-- the corners worn round, filled with limbs, stems and leaves coloured from noise in world coordinates, so nothing repeats and neighbouring
-- panes flow into each other. Collision stays on the cells (libs/room.lua).
-- Runs on threads (libs/terrainThread.lua), so it may only use love.math and love.image.
local Terrain = {}

local ffi = require("ffi")
local bit = require("bit")
local noise, floor, min, max, abs, sin, cos, sqrt = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt

local TS = 16
local W, H = 480, 320   -- art pixels per pane; the game draws them at 2x
local EDGE = 3          -- cells of the neighbouring panes the job brings along on every side
local B = EDGE * TS
local MW, MH = W + 2 * B, H + 2 * B

local function hex(s) return { tonumber(s:sub(2, 3), 16), tonumber(s:sub(4, 5), 16), tonumber(s:sub(6, 7), 16) } end
local function ramp(s) local t = {} for h in s:gmatch("#%x+") do t[#t + 1] = hex(h) end return t end -- light to dark
local function hash(a, b)
  local h = bit.bxor(bit.tobit(a * 374761 + 1013), bit.tobit(b * 668265 + 7919))
  h = bit.tobit(bit.bxor(h, bit.rshift(h, 13)) * 12741)
  h = bit.bxor(h, bit.rshift(h, 11))
  return (bit.band(h, 0xffff)) / 65536
end
local function clamp(v, a, b) return max(a, min(b, v)) end

local STYLE = {
  -- the top of the great upland tree: warm red-brown limbs, with leaves packed between and under them
  canopy = {
    bark = ramp("#d99a6c #b8734c #935339 #713d2e #532d27 #3a2122 #27181c"),
    leaves = { ramp("#a9dc62 #79bd4b #4f9a43 #33773d #235836 #193f30 #122c27"), ramp("#d2e06a #a6bf4c #7a9a41 #55783a #3a5a35 #26412e #172d26"),
      ramp("#7fcf7d #4fa862 #348550 #256545 #1c4a3a #15352f #102625") },
    fern = ramp("#c5e874 #93c656 #5f9c48 #3c7440 #275237"),
  },
  -- further down inside the crown: the same tree in its own shade
  boughs = {
    bark = ramp("#b98468 #97624c #774a3d #5a3832 #432a2a #301f23 #21171c"),
    leaves = { ramp("#83bb6c #5b9958 #407a4c #2d5d42 #214638 #19342f #132526"), ramp("#a3b968 #7b9652 #5a7746 #405b3c #2e4535 #20332d #162424"),
      ramp("#6bb08a #48896d #336b5b #26514a #1d3d3b #172e30 #122225") },
    fern = ramp("#a6cf7c #74a862 #4d8254 #346048 #24453b"),
  },
  trunk = {
    body = ramp("#b58a59 #93693f #73502f #573b25 #3f2b1e #2c1f19 #1c1515 #110e10"),
    root = ramp("#c79c68 #a1764a #7a5735 #573c27 #3d2a1f"),
    stone = ramp("#a67c50 #835f3b #62462d #463120 #302219"),
    moss = ramp("#d6ad74 #b38552 #8c6439 #684829 #4b331f #342418"),
  },
}

local WOODR = ramp("#b08a5c #8c6a44 #684d33 #493626 #30241c")

---------------------------------------------------------------- a canvas of pixels

local Canvas = {}
Canvas.__index = Canvas
local function newCanvas()
  local d = love.image.newImageData(W, H)
  return setmetatable({ d = d, p = ffi.cast("uint8_t*", d:getFFIPointer()) }, Canvas)
end
function Canvas:px(x, y, c, a)
  x, y = floor(x), floor(y)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  local i = (y * W + x) * 4
  local p = self.p
  if a and a < 1 and p[i + 3] > 0 then
    for k = 0, 2 do p[i + k] = p[i + k] * (1 - a) + c[k + 1] * a end
  else
    p[i], p[i + 1], p[i + 2], p[i + 3] = c[1], c[2], c[3], 255
  end
end
function Canvas:solid(x, y) return x >= 0 and y >= 0 and x < W and y < H and self.p[(y * W + x) * 4 + 3] > 0 end
-- a shaded blob, lit from the top left
function Canvas:ball(cx, cy, rx, ry, rmp, grain)
  for y = floor(cy - ry), floor(cy + ry + 1) do for x = floor(cx - rx), floor(cx + rx + 1) do
    local u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
    local d = u * u + v * v
    if d <= 1 then
      local l = 0.45 + 0.28 * u + 0.5 * v + (hash(x, y) - 0.5) * (grain or 0.12)
      self:px(x, y, rmp[clamp(floor(l * #rmp) + 1, 1, #rmp)])
    end
  end end
end
-- a tapering stroke along a curve: f(t) gives x, y for t in 0..1
function Canvas:stroke(f, r0, r1, rmp, n)
  for i = 0, n or 40 do
    local t = i / (n or 40)
    local x, y = f(t)
    local r = r0 + (r1 - r0) * t
    if r <= 0.8 then self:px(x, y, rmp[2]) else self:ball(x, y, r, r, rmp, 0.05) end
  end
end

---------------------------------------------------------------- the shape of the ground

local function buildShape(job)
  local n = MW * MH
  local a, b = ffi.new("float[?]", n), ffi.new("float[?]", n)
  for y = 0, MH - 1 do
    local row = job.rows[floor(y / TS) + 1]
    for x = 0, MW - 1 do
      local c = floor(x / TS) + 1
      a[y * MW + x] = row:byte(c) == 35 and 1 or 0
    end
  end
  -- blurring and cutting at one half keeps straight edges in place and wears the corners round
  local R = 5
  for _ = 1, 2 do
    for y = 0, MH - 1 do
      local s, o = 0, y * MW
      for x = -R, R do s = s + a[o + clamp(x, 0, MW - 1)] end
      for x = 0, MW - 1 do b[o + x] = s / (2 * R + 1) s = s + a[o + min(x + R + 1, MW - 1)] - a[o + max(x - R, 0)] end
    end
    for x = 0, MW - 1 do
      local s = 0
      for y = -R, R do s = s + b[clamp(y, 0, MH - 1) * MW + x] end
      for y = 0, MH - 1 do a[y * MW + x] = s / (2 * R + 1) s = s + b[min(y + R + 1, MH - 1) * MW + x] - b[max(y - R, 0) * MW + x] end
    end
  end
  local solid, up = ffi.new("uint8_t[?]", n), ffi.new("float[?]", n)
  for y = 2, MH - 3 do for x = 2, MW - 3 do
    local i = y * MW + x
    local v = a[i]
    if v > 0.98 then solid[i] = 1
    elseif v > 0.02 then
      local dx, dy = a[i + 2] - a[i - 2], a[i + 2 * MW] - a[i - 2 * MW]
      local u = dy / (sqrt(dx * dx + dy * dy) + 1e-4)
      up[i] = u
      -- walls and ceilings are lumpy; tops stay true to what the frog stands on
      local wx, wy = job.wx + x - B, job.wy + y - B
      local lump = (noise(wx * 0.055, wy * 0.055, 3) - 0.5) * 0.62 + (noise(wx * 0.22, wy * 0.22, 8) - 0.5) * 0.2
      if v + lump * (1 - 0.92 * clamp(u * 1.6, 0, 1)) > 0.5 then solid[i] = 1 end
    end
  end end
  for x = 0, MW - 1 do for y = 0, 1 do solid[y * MW + x], solid[(MH - 1 - y) * MW + x] = solid[2 * MW + x], solid[(MH - 3) * MW + x] end end
  for y = 0, MH - 1 do for x = 0, 1 do solid[y * MW + x], solid[y * MW + MW - 1 - x] = solid[y * MW + 2], solid[y * MW + MW - 3] end end
  -- how deep each pixel lies in the ground, and how far under open air straight above
  local depth, under = ffi.new("float[?]", n), ffi.new("float[?]", n)
  for i = 0, n - 1 do depth[i] = solid[i] == 1 and 999 or 0 end
  for y = 1, MH - 1 do for x = 1, MW - 2 do
    local i = y * MW + x
    if solid[i] == 1 then
      depth[i] = min(depth[i], depth[i - 1] + 1, depth[i - MW] + 1, depth[i - MW - 1] + 1.4, depth[i - MW + 1] + 1.4)
      under[i] = solid[i - MW] == 0 and 1 or (under[i - MW] > 0 and under[i - MW] + 1 or 0)
    end
  end end
  for y = MH - 2, 0, -1 do for x = MW - 2, 1, -1 do
    local i = y * MW + x
    if solid[i] == 1 then depth[i] = min(depth[i], depth[i + 1] + 1, depth[i + MW] + 1, depth[i + MW + 1] + 1.4, depth[i + MW - 1] + 1.4) end
  end end
  return { solid = solid, depth = depth, under = under, up = up }
end

---------------------------------------------------------------- the ground

-- a network of roots from the level lines of noise: 0 outside, else the roundness across the root (0..1) and its side
local function rootAt(x, y, s, w, z)
  local n = noise(x * s, y * s * 1.4, z) - 0.5
  if abs(n) > w then return 0, 0 end
  return sqrt(1 - (n / w) ^ 2), n / w
end

---------------------------------------------------------------- what grows in a swamp: no lawn anywhere

-- a frond of the little fern that lives on bark: arches out from x, y and hangs
local function frond(cv, x, y, dir, len, rmp)
  for k = 0, len do
    local t = k / len
    local fx, fy = x + dir * sin(t * 1.9) * len * 0.62, y - sin(t * 3.1) * len * 0.16 + t * t * len * 0.75
    cv:px(fx, fy, rmp[3])
    if k % 2 == 0 and k > 1 then
      local w = 1 + 2.6 * sin(min(1, t * 1.15) * 2.9)
      for q = 1, w do
        cv:px(fx + dir * q * 0.5, fy - q * 0.8, rmp[q < w - 1 and 2 or 1])
        cv:px(fx - dir * q * 0.5, fy + q * 0.8, rmp[4])
      end
    end
  end
end

-- a spray of young leaves on a thin twig, growing up from x, y
local function spray(cv, x, y, size, s, rmp)
  for k = 1, 3 do
    local lean = (k - 2) * 0.45 + (hash(k, s) - 0.5) * 0.4
    local h = size * (0.6 + 0.4 * hash(k, s + 3))
    for q = 0, h do
      local t = q / h
      local tx, ty = x + lean * h * t * t * 0.9 + (k - 2) * 2, y - q * (1 - 0.15 * abs(lean) * t)
      cv:px(tx, ty, WOODR[4])
      if q > h * 0.3 and q % 4 == 0 or q >= h - 1 then
        local side = q % 8 == 0 and 1 or -1
        for i = 0, 5 do -- one pointed leaf
          local w = i < 1 and 0 or i < 4 and 1 or 0
          for j = -w, w do cv:px(tx + side * (i + 1), ty - i * 0.6 + j, rmp[j < 0 and 1 or j == 0 and 2 or 3]) end
        end
      end
    end
  end
end

-- a clump of leaves, lit from above, its rim cut into leaf tips. ok(x, y) says where it may be drawn
local function clump(cv, cx, cy, r, rmp, shade, s, ok)
  local lobes = 5 + floor(hash(s, 3) * 3)
  local turn = hash(s, 5) * 6
  for y = floor(cy - r), floor(cy + r) do for x = floor(cx - r * 1.25), floor(cx + r * 1.25) do
    local dx, dy = (x - cx) / 1.2, y - cy
    local d = sqrt(dx * dx + dy * dy)
    if d <= r then
      local a = math.atan2(dy, dx)
      local rim = r * (0.8 + 0.2 * abs(sin(a * lobes * 0.5 + turn)))
      if d <= rim and (not ok or ok(x, y)) then
        local l = 2.5 + dy / r * 1.7 + dx / r * 0.5 + shade
        local leaf = sin(x * 0.9 + y * 0.5 + s) + sin(y * 1.1 - x * 0.35) -- leaf by leaf, in soft flecks
        l = l + (leaf > 1 and -0.8 or leaf < -1.1 and 0.7 or 0)
        if d > rim - 1.2 then l = l + (dy < 0 and -0.6 or 1.6) end
        cv:px(x, y, rmp[clamp(floor(l + 0.5), 1, #rmp)])
      end
    end
  end end
end

-- the hollow trunk: bare wood, its grain running up
local function paintWood(cv, job, sh, st)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local i = (y + B) * MW + x + B
    if sh.solid[i] == 1 then
      local wx, wy, d, u, grit = job.wx + x, job.wy + y, sh.depth[i], sh.under[i], hash(job.wx + x, job.wy + y)
      local set, l = st.body, 1.6 + d * 0.16 + sin(wx * 0.9 + noise(wx * 0.04, wy * 0.012, 5) * 14) * 0.8 + (grit - 0.5) * 0.6
      if u > 0 and u <= 3 then set, l = st.moss, 1 + u * 0.8 + (grit > 0.85 and 1 or 0) end
      if d < 1.6 then l = l + (u > 0 and u < 3 and -1 or 2) end
      cv:px(x, y, set[clamp(floor(l + 0.5), 1, #set)])
    end
  end end
end

local LIMB, STEM = 17, 13   -- how thick the limbs along the tops and the stems up the sides are
local NARROW = 58           -- solids no wider or higher than this are all wood

-- the living tree: the frog walks on limbs, climbs past stems, and the rest is leaves
local function paintGround(cv, job, sh, st)
  if job.place == "trunk" then return paintWood(cv, job, sh, st) end
  local n = MW * MH
  local function at(x, y) return clamp(floor(y) + B, 0, MH - 1) * MW + clamp(floor(x) + B, 0, MW - 1) end
  local function solid(x, y) return sh.solid[at(x, y)] == 1 end
  -- how far each pixel is from open air to its left and right, and below; and under a ceiling
  local left, right, below, ceil = ffi.new("float[?]", n), ffi.new("float[?]", n), ffi.new("float[?]", n), ffi.new("float[?]", n)
  for y = 0, MH - 1 do
    local r = 999
    for x = 0, MW - 1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 left[i] = r end
    r = 999
    for x = MW - 1, 0, -1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 right[i] = r end
  end
  for x = 0, MW - 1 do
    local r, c = 999, 999
    for y = MH - 1, 0, -1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 below[i] = r end
    for y = 0, MH - 1 do local i = y * MW + x c = sh.solid[i] == 1 and 0 or c + 1 ceil[i] = c end
  end
  -- the deep shade inside, then stout branches crossing it, then leaves in overlapping clumps
  local dark = st.leaves[1][7]
  for y = 0, H - 1 do for x = 0, W - 1 do if solid(x, y) then cv:px(x, y, dark, 1) end end end
  local function inside(x, y) return solid(x, y) or (ceil[at(x, y)] <= 8 and ceil[at(x, y)] > 0) end
  local function leaves(part)
    for gy = floor((job.wy - 14) / 10), floor((job.wy + H + 14) / 10) do for gx = floor((job.wx - 14) / 13), floor((job.wx + W + 14) / 13) do
      if (hash(gx, gy + 60) < 0.45) == part then
        local cx = gx * 13 + (gy % 2) * 6 + hash(gx, gy) * 7 - job.wx
        local cy = gy * 10 + hash(gy, gx) * 5 - job.wy
        local i = at(cx, cy)
        if sh.solid[i] == 1 and (hash(gx, gy + 20) > 0.12) then
          local deep = min(sh.depth[i], 70)
          local kind = noise(gx * 0.16, gy * 0.2, 3) + (hash(gx, gy + 7) - 0.5) * 0.25
          clump(cv, cx, cy, 8 + hash(gx, gy + 11) * 4.5, st.leaves[kind > 0.62 and 2 or kind < 0.36 and 3 or 1],
            deep * 0.05 + (part and 0.8 or 0), gx * 7 + gy, inside)
        end
      end
    end end
  end
  leaves(true)
  for gy = floor(job.wy / 74) - 1, floor((job.wy + H) / 74) + 1 do for gx = floor(job.wx / 110) - 1, floor((job.wx + W) / 110) + 1 do
    local x0, y0 = gx * 110 + hash(gx, gy + 91) * 80 - job.wx, gy * 74 + 60 + hash(gx, gy + 92) * 30 - job.wy
    local dir = hash(gx, gy + 93) > 0.5 and 1 or -1
    for f = 0, 2 do -- a fork of three, rising
      for k = 0, 70 do
        local t = k / 70
        local x, y = x0 + dir * t * (26 + f * 24) * (f == 1 and -0.8 or 1), y0 - t * (62 - f * 13) + sin(t * 4 + gx + f) * 3
        local r = (f == 0 and 3.6 or 2.6) * (1 - 0.65 * t)
        for q = floor(-r), floor(r) do
          if solid(x + q, y) then
            local deep = min(sh.depth[at(x + q, y)], 60)
            cv:px(x + q, y, st.bark[clamp(floor(3.4 + q / r * 1.2 + deep * 0.035 + 0.5), 2, 7)])
          end
        end
      end
    end
  end end
  leaves(false)
  -- wood: stems along the sides, then limbs along the tops
  for y = 0, H - 1 do for x = 0, W - 1 do
    local i = (y + B) * MW + x + B
    if sh.solid[i] == 1 then
      local wx, wy, u = job.wx + x, job.wy + y, sh.under[i]
      local o = max(0, i - 6 * MW) -- looking a little higher too, or a wavering ceiling would count as a side
      local a, b, down = max(left[i], left[o]), max(right[i], right[o]), below[i]
      local grit = hash(wx, wy)
      local thick = LIMB + (noise(wx * 0.025, 9.5) - 0.5) * 9
      local slab = u > 0 and u + down <= NARROW
      if slab then thick = u + down end
      local l
      if u > 0 and u <= thick then
        -- a limb lies across: round, with the bark's grain along it
        local v = u / thick
        local grain = noise(wx * 0.035, u * 0.45 + noise(wx * 0.02, 3) * 3, 6)
        l = 1.3 + v * v * 5 + (0.5 - grain) * 3.4 + (grit - 0.5) * 0.5
        if grain > 0.49 and grain < 0.53 then l = l + 1.3 end
        local kx = (wx + 40) % 97 - 48 -- now and then a knot
        local r = sqrt(kx * kx * 0.5 + (u - thick * 0.5) ^ 2 * 1.6)
        if r < 5 and hash(floor((wx + 40) / 97), 5) > 0.45 then l = r < 2 and 6 or r < 3.5 and 3 or 5.4 end
        if u <= 1.5 then l = 1 elseif v > 0.9 then l = 6.6 end
        if min(a, b) <= 2 then l = l + 1.5 end
      else
        local narrow = a + b <= NARROW
        local w = narrow and a + b or STEM + (noise(wy * 0.03, floor(wx / 64), 4) - 0.5) * 7
        local q = narrow and a or min(a, b)
        if q <= w then
          local v = narrow and q / w or (a < b and q / w or 1 - q / w)
          local grain = noise(q * 0.5 + noise(wy * 0.02, 8) * 3, wy * 0.035, 12)
          l = 2 + abs(v - 0.34) * 5 + (0.5 - grain) * 3.4 + (grit - 0.5) * 0.5
          if grain > 0.49 and grain < 0.53 then l = l + 1.3 end
          if min(a, b) <= 1.5 then l = 6.4 elseif not narrow and q > w - 1.5 then l = 6.6 end
        end
      end
      if l then cv:px(x, y, st.bark[clamp(floor(l + 0.5), 1, 7)]) end
    end
  end end
  -- leaves that spill over the wood, placed by world position so they carry on into the next pane
  local function thorny(x, y)
    local row = job.rows[clamp(floor((y - 6) / TS) + EDGE + 1, 1, #job.rows)]
    for d = -16, 16, 16 do if row:byte(clamp(floor((x + d) / TS) + EDGE + 1, 1, #row)) == 94 then return true end end
  end
  for x = -30, W + 29 do
    local wx = job.wx + x
    for y = -8, H + 7 do
      local i = (y + B) * MW + x + B
      if sh.solid[i] == 1 and sh.solid[i - MW] == 0 and sh.up[i] > 0.6 and not thorny(x, y) then
        local tuft = noise(wx * 0.021, 7.7)
        if wx % 11 == 0 and tuft > 0.5 and hash(wx, 31) > 0.35 then spray(cv, x, y, 10 + hash(wx, 32) * 13, wx, st.leaves[1 + wx % 3]) end
        local edge = (not solid(x - 9, y + 4)) and -1 or (not solid(x + 9, y + 4)) and 1 or 0
        if edge ~= 0 and wx % 7 == 0 then clump(cv, x + edge * 2, y + 5, 5 + hash(wx, 33) * 2.5, st.leaves[1 + wx % 2], 0, wx)
        elseif wx % 9 == 0 and tuft < 0.4 and hash(wx, 35) > 0.5 then clump(cv, x, y + 10 + hash(wx, 36) * 6, 5 + hash(wx, 37) * 3, st.leaves[1 + wx % 3], 0.3, wx, solid) end
      end
    end
  end
end

---------------------------------------------------------------- the distance

local function mix(a, b, t) return { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t } end

-- a limb in silhouette with leaves along it. path(t) gives x, y; r0 to r1 its thickness
local function limb(cv, path, r0, r1, n, dark, hi, leaf, s, size, loose)
  for k = 0, n do
    local t = k / n
    local x, y = path(t)
    local r = r0 + (r1 - r0) * t + (noise(k * 0.06, s) - 0.5) * r0 * 0.35
    if loose then r = r * min(1, t * 4) end -- not growing from anything in sight, so it thins out at both ends
    for q = -r, r do cv:px(x, y + q, (q < -r * 0.45 and noise(x * 0.16, q * 0.5, s) > 0.42) and hi or dark) end
    if k % 9 == 0 and t > 0.22 and hash(k, s) < 0.35 + t * 0.6 then
      clump(cv, x + (hash(k, s + 1) - 0.5) * 12, y - 3 + (hash(k, s + 2) - 0.5) * 12, size * (0.6 + 0.6 * hash(k, s + 4)), leaf, 0, floor(s * 10) + k)
    end
  end
end

-- high up: no ground to see, only haze, and the crowns of the other giants standing out of it
local function paintCanopy(cv, job)
  local sky = ramp("#3f6788 #4d7c98 #6196a4 #7bb0ac #9ac8b4 #bcdcc0 #eaf2d8")
  for y = 0, H - 1 do for x = 0, W - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local l = 1 + y / H * 5 + (noise(wx * 0.005, wy * 0.018, 2) - 0.5) * 3 + (hash(wx, wy) - 0.5) * 0.55
    cv:px(x, y, sky[clamp(floor(l + 0.5), 1, #sky)])
  end end
  local mx, my = unpack(job.moon or {}) -- behind the haze
  if mx then for y = 0, 260 do for x = max(0, floor(mx - 190)), min(W - 1, floor(mx + 190)) do
    local r = sqrt((x - mx) ^ 2 + (y - my) ^ 2)
    local cloud = noise((x + job.wx) * 0.012, y * 0.06, 61)
    if r < 23 then cv:px(x, y, sky[7], 0.95 - max(0, cloud - 0.5) * 1.1 - 0.12 * floor(noise(x * 0.09, y * 0.09, 3) * 2.4))
    elseif r < 190 and hash(x, y) > 0.25 then cv:px(x, y, sky[7], (1 - r / 190) ^ 2 * 0.5 * (1.2 - cloud * 0.6)) end
  end end end
  local rows = { -- the other trees of the upland: round crowns, and here and there a spruce
    { gap = 84, w = 30, top = 128, c = ramp("#86b5a6 #75a69e #669795"), wood = "#5f8a8d", r = 2 },
    { gap = 136, w = 46, top = 158, c = ramp("#65a08a #528c80 #437774"), wood = "#3f676c", r = 4 },
    { gap = 230, w = 74, top = 205, c = ramp("#46846a #356f60 #285955"), wood = "#2c4a4e", r = 7 },
  }
  for n, L in ipairs(rows) do
    local wood = hex(L.wood)
    local tone = { L.c[1], L.c[1], L.c[2], L.c[2], L.c[3], L.c[3], L.c[3] }
    for k = floor((job.wx - 220) / L.gap), floor((job.wx + W + 220) / L.gap) do
      local cx = (k + 0.5 + (hash(k, n * 13) - 0.5) * 0.7) * L.gap - job.wx
      local top, w = L.top + (hash(k, n * 17) - 0.5) * 60, L.w * (0.75 + 0.5 * hash(k, n * 19))
      for y = floor(top), H - 1 do for x = floor(cx - L.r), floor(cx + L.r) do cv:px(x, y, wood) end end
      if hash(k, n * 41) > 0.66 then -- a spruce: tier on drooping tier
        for tier = 0, 8 do
          local ty, tw = top - w * 1.1 + tier * w * 0.27, w * (0.1 + tier * 0.085)
          for x = floor(cx - tw), floor(cx + tw) do
            local u = abs(x - cx) / tw
            for y = floor(ty + u * w * 0.2), floor(ty + w * 0.3 + u * w * 0.1 - (x % 4) * u) do cv:px(x, y, tone[clamp(2 + floor((y - ty) / w * 9 + u), 1, 7)]) end
          end
        end
      else
        for tuft = 0, 12 do
          local a, d = hash(k, tuft + n * 23) * 6.28, sqrt(hash(k, tuft + n * 31))
          local ty = top + sin(a) * d * w * 0.55 + tuft * w * 0.02
          clump(cv, cx + cos(a) * d * w * 0.9, ty, w * (0.3 + 0.14 * hash(tuft, k)), tone, (ty - top) / w * 1.2, k * 13 + tuft)
        end
      end
    end
  end
  -- mist pooling far below
  for y = 200, H - 1 do for x = 0, W - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local m = (y - 200) / 160 + (noise(wx * 0.008, wy * 0.03, 40) - 0.5) * 0.5
    if m > 0.12 then cv:px(x, y, sky[5], clamp(m, 0, 0.6)) end
  end end
  -- the near limbs of the tree the frog is in
  local dark, hi = hex("#3a2a31"), hex("#674640")
  local leaf = ramp("#4f8a5c #3f7752 #316349 #26503f #1e4137 #18342f #132a29")
  for k = floor((job.wx - 420) / 560), floor((job.wx + W + 420) / 560) do
    local x0 = (k + 0.1 + hash(k, 71) * 0.4) * 560 - job.wx
    for b = 1, 3 do
      local y0, dir = 46 + (b - 1) * 62 + hash(k, b + 72) * 34, (b + k) % 2 == 0 and 1 or -1
      local len = 90 + hash(k, b + 74) * 130
      limb(cv, function(t) return x0 + dir * t * len, y0 + (1 - t) ^ 3 * 18 - t * 40 + sin(t * 6 + k + b) * 7 end, 8, 1.5, floor(len * 1.2), dark, hi, leaf, k + b * 0.31, 13)
    end
    for y = 0, H - 1 do -- the bole they grow from
      local hw = 17 + 7 * hash(k, 79) + y * 0.025 + (noise(y * 0.03, k * 3.3) - 0.5) * 6
      local mid = x0 + sin(y * 0.011 + k) * 7
      for x = floor(mid - hw), floor(mid + hw) do
        local u = (x - mid) / hw
        local flute = noise((x - mid) * 0.24 + k * 9, y * 0.018, 11)
        cv:px(x, y, (flute > 0.6 and u < 0.35 or u < -0.86) and hi or dark)
      end
    end
  end
  -- leaves overhead
  for row = 0, 4 do for gx = floor(job.wx / 15) - 1, floor((job.wx + W) / 15) + 1 do
    local edge = 10 + noise(gx * 0.2, 4.4) * 44
    local y = row * 11 + hash(gx, row + 80) * 6 - 4
    if y < edge then clump(cv, gx * 15 + hash(gx, row + 85) * 9 - job.wx, y, 9 + hash(gx, row + 88) * 4, leaf, 2.2 - row * 0.3, gx * 5 + row) end
  end end
end

-- inside the crown: bough behind bough, and less haze between them the deeper it goes
local function paintBoughs(cv, job)
  local k = clamp((job.deep - 1) / 2, 0, 1)
  local function down(a, b) local A, Z, t = ramp(a), ramp(b), {} for i = 1, #A do t[i] = mix(A[i], Z[i], k) end return t end
  local haze = down("#5d8486 #507478 #436369 #375259 #2c434b", "#33424e #2c3944 #25303a #1f2831 #1a222a")
  for y = 0, H - 1 do for x = 0, W - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local l = 2.6 + (noise(wx * 0.009, wy * 0.013, 2) - 0.5) * 6 + (hash(wx, wy) - 0.5) * 0.6
    cv:px(x, y, haze[clamp(floor(l + 0.5), 1, #haze)])
  end end
  -- two depths of crown: masses of leaves, and the boughs that carry them
  local depths = {
    { c = 150, leaf = down("#6fa08a #5f9080 #517f76 #46716c #3d6463 #365a5b #305154", "#41584f #394e49 #324543 #2c3d3d #273638 #233033 #1f2b2f"),
      wood = down("#58787a #4a6769", "#36434a #2e3a42"), r = 6, cut = 0.5 },
    { c = 210, leaf = down("#4d8068 #3f6f5d #335e52 #2a4f48 #23433f #1d3938 #183031", "#2f463d #293d37 #233531 #1e2d2c #1a2728 #172224 #141e21"),
      wood = down("#4d4a4e #3a383f", "#322c31 #282429"), r = 10, cut = 0.58 },
  }
  for n, L in ipairs(depths) do
    for gy = floor((job.wy - 200) / L.c), floor((job.wy + H + 200) / L.c) do for gx = floor((job.wx - 340) / L.c), floor((job.wx + W + 340) / L.c) do
      local x0, y0 = (gx + hash(gx, gy + n * 50)) * L.c - job.wx, (gy + hash(gy, gx + n * 60)) * L.c - job.wy
      local dir, len = hash(gx, gy + n * 70) > 0.5 and 1 or -1, 150 + hash(gx, gy + n * 80) * 130
      limb(cv, function(t) return x0 + dir * t * len, y0 - t * len * 0.35 + sin(t * 5 + gx) * 11 end, L.r, 2, floor(len), L.wood[2], L.wood[1], L.leaf, gx + gy * 3 + n * 0.3, 12 + n * 3, true)
    end end
    for gy = floor(job.wy / 15) - 1, floor((job.wy + H) / 15) + 1 do for gx = floor(job.wx / 19) - 1, floor((job.wx + W) / 19) + 1 do
      local m = noise(gx * 0.13, gy * 0.15, n * 21)
      if m > L.cut then
        clump(cv, gx * 19 + hash(gx, gy + n) * 10 - job.wx, gy * 15 + hash(gy, gx + n) * 7 - job.wy, 11 + hash(gx, gy + n * 9) * 4, L.leaf, 1 + (m - L.cut) * 5, gx * 3 + gy)
      end
    end end
  end
end

local function paintTrunk(cv, job)
  local wood = ramp("#4a3524 #3e2c1f #33251b #291e17 #1f1814 #161211")
  for y = 0, H - 1 do for x = 0, W - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local bow = sin(wx * 0.018) * 10 + noise(wx * 0.02, wy * 0.006, 3) * 30
    local l = 3.1 + sin((wx + bow) * 0.42) * 0.9 + (noise(wx * 0.6, wy * 0.025, 6) - 0.5) * 2.2 + (noise(wx * 0.01, wy * 0.012, 9) - 0.5) * 2.4
    -- knots the grain flows round
    local qx, qy = floor(wx / 120), floor(wy / 90)
    if hash(qx, qy + 40) > 0.55 then
      local dx, dy = wx - qx * 120 - 60, (wy - qy * 90 - 45) * 0.6
      local r = sqrt(dx * dx + dy * dy)
      if r < 13 then l = 3 + sin(r * 1.5) * 1.6 + (r < 3 and 2 or 0) end
    end
    cv:px(x, y, wood[clamp(floor(l + 0.5), 1, #wood)])
  end end
end

---------------------------------------------------------------- things standing in it

local OUT = hex("#0b0d11")
local CORD = ramp("#8f7a55 #6c5a40 #4c3f2f")
local GLOW, GLOWC = ramp("#fff3c0 #ffd97a #f2ac45 #c67a2c"), ramp("#e9fff6 #a5f5dd #57cdb8 #2c8f8a")
local GREEN, PALE = ramp("#9cc25c #6e9a46 #4a7339 #30502f"), ramp("#f6efe0 #d8ccb4 #a99c86 #776d60")
local REED = ramp("#eddcab #cdb783 #a08c5e #6f6043")
local EMBER = ramp("#fff2b0 #ffb63e #f0611f #9c2a1a")

local function marks(cv, x, y) -- the Writer's three smudged dots
  cv:px(x, y, PALE[2]) cv:px(x + 3, y - 2, PALE[3]) cv:px(x + 5, y, PALE[2]) cv:px(x + 6, y, PALE[3])
end

local Props = {}
-- x: the middle of the tile, y: the ground under it; s: a number that differs from place to place
Props["s"] = function(cv, x, y, s)
  cv:stroke(function(t) return x + 1 - t, y - t * 14 end, 1.6, 1.6, WOODR)
  local tilt = (s % 3 - 1) * 0.05
  for yy = -24, -12 do for xx = -11, 11 do
    local rag = floor(hash(yy, s) * 2)
    if xx > -11 + rag and xx < 11 - floor(hash(yy, s + 1) * 2) then
      local l = 2 + sin(yy * 1.3 + xx * 0.1) + (yy == -24 and -1 or 0) + (yy == -18 and 2 or 0) + (hash(xx + s, yy) - 0.5)
      cv:px(x + xx, y + yy + xx * tilt, WOODR[clamp(floor(l + 0.5), 1, 5)])
    end
  end end
  for k = 0, 8 do if k ~= 4 then cv:px(x - 8 + k, y - 21, WOODR[5]) end end
  for k = 0, 6 do cv:px(x - 8 + k, y - 16, WOODR[5]) end
  marks(cv, x + 3, y - 14)
end
Props["T"] = function(cv, x, y, s) -- lampwort: a nodding flower with a lamp in it
  local side = s % 2 == 0 and 1 or -1
  cv:stroke(function(t) return x - side * 4 + side * 8 * t * t, y - 24 * sin(t * 2.0) end, 1.3, 0.9, GREEN)
  for k = -1, 1, 2 do cv:stroke(function(t) return x - side * 4 + k * 8 * t, y - 5 * sin(t * 2.6) end, 1.2, 0.5, GREEN, 14) end
  local fx, fy = x + side * 4, y - 20
  cv:ball(fx, fy, 3.2, 3.6, GLOW) cv:ball(fx, fy - 2.6, 3.4, 1.8, GREEN)
  for k = -1, 1 do cv:px(fx + k * 2, fy + 4, GLOW[3]) end
end
Props["m"] = function(cv, x, y, s)
  for k = 1, 4 do
    local mx, h = x - 7 + k * 3 + hash(k, s) * 2, 3 + hash(k, s + 2) * 7
    for q = 0, h do cv:px(mx, y - q, PALE[3]) end
    cv:ball(mx + 0.5, y - h, 2 + hash(k, s + 3) * 2, 1.8, GLOWC)
  end
end
Props["o"] = function(cv, x, y, s)
  local cap = ramp("#f2a25a #cf7337 #9c4f2a #6b3522")
  for k = 1, 3 do
    local mx, h = x - 8 + k * 4 + hash(k, s) * 2, 3 + hash(k, s + 2) * 5
    for q = 0, h do cv:px(mx, y - q, PALE[2]) cv:px(mx + 1, y - q, PALE[4]) end
    cv:ball(mx + 0.5, y - h, 3.4, 2.2, cap)
  end
end
Props["r"] = function(cv, x, y, s) -- an air plant: a rosette of stiff leaves round a red spike
  for k = -4, 4 do
    local len, h = k * 3.1, 13 - abs(k) * 1.5
    cv:stroke(function(t) return x + len * t ^ 0.8, y - h * sin(t * 2) end, 1.2, 0.5, k % 2 == 0 and GREEN or REED, 16)
  end
  for q = 0, 15 do cv:px(x + sin(q * 0.2 + s), y - 8 - q, q > 5 and EMBER[2 + q % 2] or GREEN[3]) if q > 6 and q % 3 == 0 then cv:px(x + 1, y - 8 - q, EMBER[1]) cv:px(x - 1, y - 8 - q, EMBER[3]) end end
end
Props["f"] = function(cv, x, y, s, st) -- a fern in the crook of a limb
  for k = -3, 3 do if k ~= 0 then frond(cv, x + k, y - 2 - (3 - abs(k)) * 3, k > 0 and 1 or -1, 13 + 4 * hash(k + 9, s), GREEN) end end
end
Props["w"] = function(cv, x, y, s)
  local petal = ({ ramp("#f5f1ff #c9c2ee #8f86c4"), ramp("#ffe9ef #f0b2c4 #b9748f") })[s % 2 + 1]
  for k = 1, 4 do
    local fx, h = x - 8 + k * 3.4, 4 + hash(k, s) * 7
    for q = 0, h do cv:px(fx, y - q, GREEN[3]) end
    cv:ball(fx + 0.5, y - h, 1.9, 1.7, petal) cv:px(fx, y - h, GLOW[2])
  end
end
Props["g"] = function(cv, x, y, s, st) spray(cv, x, y, 24 + hash(s, 2) * 10, s, st.leaves and st.leaves[1 + s % 3] or GREEN) end
Props["k"] = function(cv, x, y, s, st) -- stubs of broken branches
  for k = 1, 3 do
    local kx, h = x - 10 + k * 5 + hash(k, s) * 3, 8 + hash(k, s + 2) * 13
    cv:stroke(function(t) return kx + sin(t * 3 + k) * 0.8, y - h * t end, 3.2, 1.3, st.bark or WOODR, 30)
  end
end
Props["h"] = function(cv, x, y, s) -- woven wicker, mended with paler reed
  for k = -6, 6, 4 do for q = 0, 15 do cv:px(x + k, y - q, WOODR[3]) cv:px(x + k + 1, y - q, WOODR[4]) end end
  for row = 0, 4 do for xx = -8, 8 do
    local over = (floor((xx + 8) / 4) + row) % 2 == 0
    local set = (row + s) % 4 == 1 and REED or CORD
    cv:px(x + xx, y - 3 - row * 2.4, set[over and 1 or 3])
    if over then cv:px(x + xx, y - 2 - row * 2.4, set[3]) end
  end end
end
Props["q"] = function(cv, x, y) -- Tock's broom against the wall, and a stool far too small for him
  cv:stroke(function(t) return x - 14 - 8 * t, y - 5 - 42 * t end, 1.1, 1.1, WOODR, 60)
  for k = -5, 5 do cv:stroke(function(t) return x - 14 + k * t * 0.9, y - 8 + 8 * t end, 0.9, 0.5, REED, 12) end
  cv:ball(x - 14, y - 8, 2.4, 1.4, CORD)
  for _, k in ipairs({ -5, 4 }) do for q = 0, 8 do cv:px(x + 12 + k, y - q, WOODR[3]) cv:px(x + 13 + k, y - q, WOODR[4]) end end
  cv:ball(x + 12.5, y - 9, 8, 2.2, WOODR)
end
Props["L"] = function(cv, x, y, s, _, top) -- a seed pod with a light in it, on a vine from above
  for yy = top, y - 12 do cv:px(x + sin((y - yy) * 0.09) * 1.5, yy, CORD[hash(yy, s) > 0.5 and 2 or 3]) end
  cv:ball(x + 0.5, y - 6, 4.4, 6, GLOW)
  for k = -1, 1 do for q = -5, 5 do cv:px(x + k * 3 * sqrt(1 - (q / 6) ^ 2), y - 6 + q, WOODR[k == 0 and 2 or 3]) end end
  cv:ball(x + 0.5, y - 11.5, 3, 1.5, WOODR)
end
Props["c"] = function(cv, x, y, s, _, top) -- a cage of roots
  for yy = top, y - 22 do cv:px(x + sin(yy * 0.12) * 1.2, yy, WOODR[hash(yy, s) > 0.5 and 3 or 4]) end
  for k = -3, 3 do
    cv:stroke(function(t) local a = t * 3.14 return x + sin(a) * k * 3 + sin(t * 9 + k) * 0.6, y - 22 + 22 * t end, 0.9, 0.9, WOODR, 34)
  end
  for _, yy in ipairs({ -17, -6 }) do cv:stroke(function(t) return x - 8.5 + 17 * t, y + yy + sin(t * 3.14) * 2 end, 0.8, 0.8, CORD, 24) end
  for k = 1, 5 do cv:px(x - 5 + hash(k, s) * 10, y - 17 + hash(s, k) * 12, GLOW[1 + k % 2]) end
end
Props["Z"] = function(cv, x, y) -- the way down, grown shut
  for yy = -58, 0 do for xx = -22, 22 do
    local u = xx / 22
    if yy > -58 + 24 * (1 - sqrt(max(0, 1 - u * u))) then cv:px(x + xx, y + yy, hash(xx, yy) > 0.97 and WOODR[5] or OUT) end
  end end
  for k = 0, 1 do cv:stroke(function(t) local a = 3.14 * t return x - cos(a) * 23, y - (k == 0 and 0 or 1) - 59 * min(1, sin(a) * 1.25) end, 3, 3, WOODR, 110) end
  for k = 1, 7 do
    local y0, y1 = -8 - hash(k, 1) * 48, -4 - hash(k, 2) * 48
    cv:stroke(function(t) return x - 21 + 42 * t, y + y0 + (y1 - y0) * t + sin(t * 6 + k) * 4 end, 1.8, 1.2, WOODR, 60)
  end
end

-- a branch lying across the gap: crooked, with bark, broken ends and a little moss
local function paintBranch(cv, c0, c1, r, job, st, hang)
  local x0, x1, y = c0 * TS, (c1 + 1) * TS - 1, r * TS
  for x = x0 - 2, x1 + 2 do
    local wx = job.wx + x
    local edge = min(x - x0 + 2, x1 + 2 - x)
    local thick = 5 + noise(wx * 0.09, r * 3.3) * 4
    if edge < 5 then thick = thick * (0.55 + edge * 0.09) end
    local y0 = edge < 2 and 1 or 0
    for k = y0, floor(thick) do
      local l = 1 + k / thick * 3.4 + (noise(wx * 0.11, k * 0.7, r) - 0.5) * 2.4
      if edge < 2 then l = 2 end
      cv:px(x, y + k, (st.bark or WOODR)[clamp(floor(l + 0.5), 1, 5)])
    end
    if st.leaves and wx % 10 == 0 and edge > 2 and hash(wx, r + 2) > 0.45 then
      clump(hang, x, y + thick + 1, 4.5 + hash(wx, r + 5) * 3, st.leaves[1 + wx % 3], 0.6, wx + r)
    end
  end
  if c1 - c0 >= 1 then -- a twig with a leaf or two
    local tx = x0 + 6 + floor(hash(c0, r) * (x1 - x0 - 12))
    cv:stroke(function(t) return tx + 5 * t, y + 5 + 7 * t end, 1, 0.6, WOODR, 10)
    if job.place ~= "trunk" then cv:ball(tx + 6, y + 13, 2.2, 1.4, GREEN) end
  end
end

-- emberthorn: a crimson bramble with pale hooked thorns. Nothing else in the tree is red, and nothing about it moves
local function paintThorns(cv, c0, c1, r, job)
  local cane, hook = ramp("#f0546a #c62f52 #8e1f43 #581534"), ramp("#fff1d6 #ffc7a6 #ee7f78")
  local x0, x1, y = c0 * TS, (c1 + 1) * TS - 1, (r + 1) * TS
  for k = 3, 1, -1 do
    local function at(x) local e = min(1, (x - x0) / 8, (x1 - x) / 8)
      return y - (1.5 + k * 1.2 + (3 + k * 1.4) * abs(sin((job.wx + x) * (0.07 + k * 0.017) + k * 2))) * max(0.3, e) end
    for x = x0, x1 do cv:ball(x + 0.5, at(x) + 0.5, 1.9, 1.8, cane, 0) end
    for x = x0 + 3 + k * 2, x1 - 3, 9 do
      local yy, lean = at(x), (floor((job.wx + x) / 9) + k) % 2 == 0 and 0.35 or -0.35
      for q = 1, 7 do
        cv:px(x + lean * q, yy - q, hook[q > 4 and 1 or q > 2 and 2 or 3])
        if q < 4 then cv:px(x + lean * q + 1, yy - q, hook[3]) end
      end
    end
  end
end

local function outline(cv)
  local edge = {}
  for y = 0, H - 1 do for x = 0, W - 1 do
    if not cv:solid(x, y) and (cv:solid(x - 1, y) or cv:solid(x + 1, y) or cv:solid(x, y - 1) or cv:solid(x, y + 1)) then edge[#edge + 1] = y * W + x end
  end end
  for _, i in ipairs(edge) do cv:px(i % W, floor(i / W), OUT) end
end

local HANGING = { L = true, c = true }
local SOFT = { g = true, f = true } -- no dark outline

local function paintThings(cv, job, st, front)
  local function cell(c, r) return job.rows[r + EDGE + 1]:sub(c + EDGE + 1, c + EDGE + 1) end
  local function run(ch, r, f)
    local c = -EDGE
    while c < 30 + EDGE do
      if cell(c, r) == ch then local c0 = c while c + 1 < 30 + EDGE and cell(c + 1, r) == ch do c = c + 1 end f(c0, c) end
      c = c + 1
    end
  end
  for r = 0, 19 do
    run("=", r, function(a, b) paintBranch(cv, a, b, r, job, st, front) end)
    run("^", r, function(a, b) paintThorns(cv, a, b, r, job) end)
    for c = -1, 30 do -- things on the next pane's edge lean in here too
      local ch = cell(c, r)
      if Props[ch] then
        local top = 0
        if HANGING[ch] then
          local q = r - 1
          while q > -EDGE and cell(c, q) ~= "#" do q = q - 1 end
          top = (q + 1) * TS - 4
        end
        Props[ch](SOFT[ch] and front or cv, c * TS + 8, (r + 1) * TS, floor(job.wx / TS) + c * 7 + r * 13 + floor(job.wy / TS), st, top)
      end
    end
  end
end

-- the wall of scratches in Tock's room: he made one for every day he waited
local function paintTallies(cv)
  local c = { hex("#8a6a45"), hex("#a8875a") }
  for row = 0, 5 do for k = 0, 9 do
    local x, y = 244 + k * 15 + (hash(k, row) - 0.5) * 3, 88 + row * 15 + (hash(row, k) - 0.5) * 3
    local n = (row == 5 and k > 6) and 0 or 4
    for m = 1, n do for q = 0, 8 do cv:px(x + m * 2.4 + q * 0.1, y + q, c[1 + (m + k) % 2]) end end
    if n == 4 then for q = 0, 12 do cv:px(x + q, y + 7 - q * 0.5, c[2]) end end
  end end
end

-- job: { rows = cell rows with EDGE cells of the neighbours all round, wx, wy = the pane's place in the world, place, tallies }
function Terrain.paint(job)
  local st = STYLE[job.place]
  local back, front, things = newCanvas(), newCanvas(), newCanvas()
  ;({ canopy = paintCanopy, boughs = paintBoughs, trunk = paintTrunk })[job.place](back, job)
  if job.tallies then paintTallies(back) end
  paintGround(front, job, buildShape(job), st)
  paintThings(things, job, st, front)
  outline(things)
  for i = 0, W * H - 1 do
    if things.p[i * 4 + 3] > 0 then ffi.copy(front.p + i * 4, things.p + i * 4, 4) end
  end
  return back.d, front.d
end

-- one prop on its own, for things that move: an image with its foot in the middle of the bottom edge, w x h art pixels
function Terrain.sprite(ch, w, h)
  local cv = newCanvas()
  Props[ch](cv, w / 2, h - 2, 5, STYLE.trunk, h)
  outline(cv)
  local img = love.image.newImageData(w, h)
  img:paste(cv.d, 0, 0, 0, 0, w, h)
  return img
end

Terrain.EDGE = EDGE
return Terrain

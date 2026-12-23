-- Paints a pane of swamp from its ASCII cells, with no tiles: the great tree is the cells' shape with
-- the corners worn round, bark outside and heartwood inside, coloured from noise in world coordinates, so nothing repeats
-- and neighbouring panes flow into each other. Only the wood and the distance: what grows, hangs and stands on it are
-- sprites (libs/decor.lua). Collision stays on the cells (libs/room.lua).
-- Runs on threads (libs/terrainThread.lua), so it may only use love.math and love.image.
local Terrain = {}

local ffi = require("ffi")
local bit = require("bit")
local BigTree = require("libs.bigtree")
local noise, floor, min, max, abs, sin, cos, sqrt = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt

local TS = 16
local W, H = 480, 320   -- art pixels per pane; the game draws them at 2x
local M = 32            -- how far the depths of the distance are painted past the pane, for the frog's own part in the parallax
-- The distance is painted in depths, the furthest first, and each lags behind the camera by its share (of what the camera
-- moves; up and down less): 0 stands still behind the ground. A depth is a world of its own, smaller by its lag, and
-- everything in it is placed by its place there, so it goes on from pane to pane. BACKS paint the depth in job.depth
-- The halves are the first level's own: only its looks paint them
local DEPTHS = { 0.5, 0.38, 0.27, 0.17, 0.08, 0, [1.5] = 0.44, [2.5] = 0.32, [3.5] = 0.22, [4.5] = 0.125, [5.5] = 0.04 }
local ORDER = { 1, 1.5, 2, 2.5, 3, 3.5, 4, 4.5, 5, 5.5, 6 }
local RISE = 0.25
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
  -- the top of the great upland tree: warm red-brown bark round paler heartwood
  canopy = {
    bark = ramp("#e2aa78 #bd7c50 #945440 #6d3c3a #4e2b36 #372032 #241728"),
    core = ramp("#b07c5c #855948 #684640 #52383a #402c35 #31222e #241a27"),
  },
  -- further down inside the crown: the same tree in its own shade
  boughs = {
    bark = ramp("#c08c70 #986552 #764b48 #583842 #40293a #2e1f31 #1f1626"),
    core = ramp("#94705c #6f5049 #574043 #45343e #362a37 #2a212e #1f1925"),
  },
  trunk = {
    body = ramp("#c09462 #976b48 #735038 #563a30 #3e2a2b #2b1e25 #1c151d #110d15"),
    root = ramp("#c79c68 #a1764a #7a5735 #573c27 #3d2a1f"),
    stone = ramp("#a67c50 #835f3b #62462d #463120 #302219"),
    moss = ramp("#d6ad74 #b38552 #8c6439 #684829 #4b331f #342418"),
    inside = ramp("#4e3a30 #403029 #342726 #291f22 #1f181d #161118"),
  },
  -- the Cradlewood: silver willow bark, and leaves more yellow than green
  willows = {
    bark = ramp("#d4d6c4 #a8aea4 #7d8788 #5a6674 #424c60 #2f364a #1f2433"),
    core = ramp("#8e8c82 #6c6e70 #545863 #424755 #343947 #282c3a #1c202c"),
  },
  -- inside the great willow
  heart = {
    body = ramp("#aaa899 #87877d #686a66 #4e5252 #3a3f41 #2a2e32 #1d2025 #14161a"),
    moss = ramp("#d9d7c2 #b4b3a2 #8b8c81 #666963 #484c4b #33373a"),
    inside = ramp("#50545a #42474f #363b45 #2b303b #212531 #191c26"),
  },
}

---------------------------------------------------------------- a canvas of pixels

local Canvas = {}
Canvas.__index = Canvas
-- m: how far it goes past the pane on every side. glass: what is painted thinly on nothing stays thin
local function newCanvas(m)
  m = m or 0
  local d = love.image.newImageData(W + 2 * m, H + 2 * m)
  return setmetatable({ d = d, p = ffi.cast("uint8_t*", d:getFFIPointer()), m = m, w = W + 2 * m, h = H + 2 * m, glass = m > 0 }, Canvas)
end
function Canvas:px(x, y, c, a)
  x, y = floor(x) + self.m, floor(y) + self.m
  if x < 0 or y < 0 or x >= self.w or y >= self.h then return end
  local i = (y * self.w + x) * 4
  local p = self.p
  self.used = true
  if a and a < 1 and p[i + 3] == 255 then
    for k = 0, 2 do p[i + k] = p[i + k] * (1 - a) + c[k + 1] * a end
  elseif a and a < 1 and self.glass then
    local under = p[i + 3] / 255 * (1 - a)
    local all = a + under
    if all <= 0 then return end
    for k = 0, 2 do p[i + k] = (p[i + k] * under + c[k + 1] * a) / all end
    p[i + 3] = all * 255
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
  local rough = STYLE[job.place].lump or 1 -- stems stand straighter than wood grows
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
      lump = lump * rough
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

-- a clump of leaves, lit from above, its rim cut into leaf tips; inside it leaf overlaps leaf, each darker toward its tip
local function clump(cv, cx, cy, r, rmp, shade, s)
  local lobes = 5 + floor(hash(s, 3) * 3)
  local turn = hash(s, 5) * 6
  local x0, y0 = floor(cx), floor(cy)
  local m = cv.m
  for y = max(-m, floor(cy - r)), min(cv.h - m - 1, floor(cy + r)) do for x = max(-m, floor(cx - r * 1.25)), min(cv.w - m - 1, floor(cx + r * 1.25)) do
    local dx, dy = (x - cx) / 1.2, y - cy
    local d = sqrt(dx * dx + dy * dy)
    if d <= r then
      local rim = d < r * 0.8 - 1.2 and r or r * (0.8 + 0.2 * abs(sin(math.atan2(dy, dx) * lobes * 0.5 + turn))) -- only the edge needs it
      if d <= rim then
        -- counted from the clump's middle, so that a clump across the edge of a pane is the same on both sides
        local leaf = floor((x - x0) / 5)
        local down = y - y0 + floor(hash(leaf, s + 1) * 5) -- each column of leaves hangs at its own height
        local row, u, v = floor(down / 5), (x - x0) % 5 - 2, down % 5
        local l = 2.6 + dy / r * 1.9 + dx / r * 0.6 + shade + (hash(leaf + s, row) - 0.5) * 1.1
        if abs(u) > (v < 2 and 1 + v or 4.5 - v) then l = l + 0.8 elseif u < 1 and v < 2 then l = l - 0.4 end
        if d > rim - 1.2 then l = l + (dy < 0 and -0.6 or 1.4) end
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

local TOP, SIDE, UNDER = 13, 9, 8 -- how thick the bark is
local NARROW = 20           -- solids no wider or higher than this are bark all through
local RINGS = 40            -- how deep the growth rings follow the outline; less than EDGE cells, or panes wouldn't meet

-- how far each pixel is from open air to its left and right, and below
local function reach(sh)
  local n = MW * MH
  local left, right, below = ffi.new("float[?]", n), ffi.new("float[?]", n), ffi.new("float[?]", n)
  for y = 0, MH - 1 do
    local r = 999
    for x = 0, MW - 1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 left[i] = r end
    r = 999
    for x = MW - 1, 0, -1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 right[i] = r end
  end
  for x = 0, MW - 1 do
    local r = 999
    for y = MH - 1, 0, -1 do local i = y * MW + x r = sh.solid[i] == 1 and r + 1 or 0 below[i] = r end
  end
  return left, right, below
end

-- the living tree: a skin of bark, then a pale line of young wood, then heartwood with its rings
local function paintGround(cv, job, sh, st)
  if st.paint then return st.paint(cv, job, sh, st) end -- libs/wilds.lua
  if st.body then return paintWood(cv, job, sh, st) end
  local function at(x, y) return clamp(floor(y) + B, 0, MH - 1) * MW + clamp(floor(x) + B, 0, MW - 1) end
  local function solid(x, y) return sh.solid[at(x, y)] == 1 end
  local left, right, below = reach(sh)
  for y = 0, H - 1 do for x = 0, W - 1 do
    local i = (y + B) * MW + x + B
    if sh.solid[i] == 1 then
      local wx, wy, u, d = job.wx + x, job.wy + y, sh.under[i], sh.depth[i]
      local o = max(0, i - 6 * MW) -- looking a little higher too, or a wavering ceiling would count as a side
      local a, b, down = max(left[i], left[o]), max(right[i], right[o]), below[i]
      local grit = hash(wx, wy)
      local sway = (noise(wx * 0.04, wy * 0.04, 9.5) - 0.5) * 6
      local top, side, under = TOP + sway, SIDE + sway, UNDER + sway
      local slab, narrow = u > 0 and u + down <= NARROW, a + b <= NARROW
      if slab then top = u + down end
      if narrow then side = a + b end
      local q = narrow and a or min(a, b)
      local l
      if u > 0 and u <= top then
        -- bark lying across, with its grain along it
        local v = u / top
        local grain = noise(wx * 0.035, u * 0.45 + noise(wx * 0.02, 3) * 3, 6)
        l = 1.3 + v * (slab and v * 5 or 3) + (0.5 - grain) * 3.4 + (grit - 0.5) * 0.5
        if grain > 0.49 and grain < 0.53 then l = l + 1.3 end
        if u <= 1.5 then l = 1 elseif slab and v > 0.9 then l = 6.6 end
        if min(a, b) <= 2 then l = l + 1.5 end
      elseif q <= side then
        local v = narrow and q / side or (a < b and q / side or 1 - q / side)
        local grain = noise(q * 0.5 + noise(wy * 0.02, 8) * 3, wy * 0.035, 12)
        l = 2 + abs(v - 0.34) * (narrow and 5 or 3) + (0.5 - grain) * 3.4 + (grit - 0.5) * 0.5
        if grain > 0.49 and grain < 0.53 then l = l + 1.3 end
        if min(a, b) <= 1.5 then l = 6.4 end
      elseif down <= under then
        local grain = noise(wx * 0.035, down * 0.45 + noise(wx * 0.02, 13) * 3, 16)
        l = 4.6 + (0.5 - grain) * 3 + (grit - 0.5) * 0.5
        if down <= 1.5 then l = 6.6 end
      end
      if l then
        cv:px(x, y, st.bark[clamp(floor(l + 0.5), 1, 7)])
      else
        -- how far past the bark: a dark seam, the young wood, then ever darker
        local past = min(u > 0 and u - top or 99, q - side, down - under)
        local deep = min(d, RINGS)
        local warp = noise(wx * 0.007, wy * 0.012, 23) * 9 + noise(wx * 0.03, wy * 0.03, 24) * 0.9
        local ring = deep * 0.1 + warp
        local f = ring - floor(ring)
        local wide = 0.12 + 0.16 * hash(floor(ring), 77)
        l = 2.7 + deep / RINGS * 1.7 + f * 0.9 + (noise(wx * 0.02, wy * 0.35, 25) - 0.5) * 1.1 + (grit - 0.5) * 0.35
        if f > 1 - wide then l = l + 0.9 end
        if past <= 1.5 then l = 7 elseif past <= 4 then l = 1.6 + (grit - 0.5) * 0.8 end
        cv:px(x, y, st.core[clamp(floor(l + 0.5), 1, 7)])
      end
    end
  end end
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

-- a trailing willow twig, its narrow leaves in pairs. up: how much lighter than its ramp's middle
local function strand(cv, x, y, len, rmp, s, up)
  local sway = (hash(s, 1) - 0.5) * 9
  for k = 0, len do
    local t = k / len
    local xx, yy = x + sway * t * t + sin(k * 0.06 + s), y + k
    cv:px(xx, yy, rmp[min(#rmp, 5)])
    if k % 3 == 0 and k > 2 then
      local d = floor(k / 3) % 2 == 0 and 1 or -1
      local l = 3 + t * 2 - up + (hash(k, s) - 0.5) * 2.4
      for q = 1, 4 + (1 - t) * 2 do cv:px(xx + d * q * 0.55, yy + q, rmp[floor(clamp(l + (q > 3 and 1 or 0), 1, #rmp))]) end
    end
  end
end

-- mist between two depths, in drifts, so that what is behind it looks further off
local function film(cv, job, c, a)
  local n, drift = job.depth * 9, {}
  for y = -M, H + M - 1 do
    local wy = job.wy + y
    if y == -M or wy % 4 == 0 then -- by blocks of 4 by 4 in the world, being slow
      for bx = floor((job.wx - M) / 4), floor((job.wx + W + M) / 4) do drift[bx] = a * (0.35 + 1.3 * noise(bx * 0.028, floor(wy / 4) * 0.048, n)) * 24 end
    end
    for x = -M, W + M - 1 do
      local wx = job.wx + x
      local m = floor(drift[floor(wx / 4)] + hash(wx, wy)) / 24
      if m > 0 then cv:px(x, y, c, m) end
    end
  end
end

-- stems that go all the way up and down, wandering a little: far trunks, or lianas close by. tone(y): light to dark
local function stems(cv, job, gap, w, tone, s, leaf)
  for k = floor((job.wx - 80 - M) / gap), floor((job.wx + W + 80 + M) / gap) do
    local x0 = (k + 0.5 + (hash(k, s) - 0.5) * 0.8) * gap - job.wx
    for y = -M, H + M - 1 do
      local wy, c = job.wy + y, tone(y)
      local mid = x0 + (noise(wy * 0.006, k * 3.3 + s) - 0.5) * (50 + w)
      local hw = w * (0.6 + 0.8 * noise(wy * 0.008, k * 7.7 + s))
      for x = floor(mid - hw), floor(mid + hw) do
        cv:px(x, y, c[(x - mid < -hw * 0.3 and noise((x - mid) * 0.2, wy * 0.03, k + s) > 0.4) and 1 or 2])
      end
      if leaf and wy % 7 == 0 and hash(wy, k + s) < 0.6 then
        local d, l = hash(wy, k + s + 1) > 0.5 and 1 or -1, leaf(y)
        for q = 1, 5 do for v = 0, q == 1 and 0 or 5 - q do cv:px(mid + d * (hw + q), y + q * 0.6 + v * 0.7, l[v == 0 and 2 or 5]) end end
      end
    end
  end
end

-- high up: no ground to see, only haze, and the crowns of the other giants standing out of it
-- which column of panes a place in the art is in: 1 left of this pane, 2 this one, 3 right of it. Where the open top is several panes
-- high (job.above, job.below) only the highest has leaves overhead, and only the lowest the crowns and the mist
local function column(job, x)
  local lap = DEPTHS[job.depth] * W / 2 -- in its depth a pane lies partly over the next
  return x < lap and 1 or x >= W - lap and 3 or 2
end

-- the great tree of an open crown (libs/bigtree.lua), standing behind the shelves
local TREE = ramp("#87685f #735a58 #625052 #54474e #483f4a #3e3846 #353242")
local function paintTree(cv, job, leaf)
  local near, light, along, side = ffi.new("float[?]", W * H), ffi.new("float[?]", W * H), ffi.new("float[?]", W * H), ffi.new("float[?]", W * H)
  for i = 0, W * H - 1 do near[i] = 1 end
  local ox, oy = 50 * W - job.wx, 50 * H - job.wy
  local tufts = {}
  for n, b in ipairs(job.tree.limbs) do
    local len = (sqrt((b[3] - b[1]) ^ 2 + (b[4] - b[2]) ^ 2) + sqrt((b[5] - b[3]) ^ 2 + (b[6] - b[4]) ^ 2)) * TS
    local steps = floor(len / max(1, min(b[7], b[8]) * TS * 0.2)) + 1
    for k = 0, steps do
      local t = k / steps
      local x, y, r = BigTree.at(b, t)
      local tx, ty = (1 - t) * (b[3] - b[1]) + t * (b[5] - b[3]), (1 - t) * (b[4] - b[2]) + t * (b[6] - b[4])
      local long = sqrt(tx * tx + ty * ty) + 1e-4
      x, y, r = x * TS + ox, y * TS + oy, r * TS
      r = r * (1 + (noise(t * len * 0.03, n * 3.7) - 0.5) * 0.3)
      if x > -r and x < W + r and y > -r and y < H + r then
        for py = max(0, floor(y - r)), min(H - 1, floor(y + r)) do for px = max(0, floor(x - r)), min(W - 1, floor(x + r)) do
          local dx, dy, i = (px + 0.5 - x) / r, (py + 0.5 - y) / r, py * W + px
          local d = sqrt(dx * dx + dy * dy)
          if d < near[i] then near[i], light[i], along[i], side[i] = d, dx * 0.6 + dy * 0.8, n * 50 + t * len, (dy * tx - dx * ty) / long * r end
        end end
      end
    end
    -- leaves: thicker toward the end of a bough
    local big = n <= #job.tree.boughs
    for k = 1, n == 1 and 0 or floor(len / 26) do
      local t = (k + hash(k, n + 300) * 0.8) / (len / 26)
      if t < 1 and hash(k, n + 310) < (big and t * 0.75 or t > 0.6 and 0.45 or 0) then
        local x, y, r = BigTree.at(b, t)
        for m = 1, big and 4 or 2 do -- a few clumps together, now over the wood, now under it
          local a, s = hash(k, n + 330 + m) * 6.28, n * 31 + k * 7 + m
          tufts[#tufts + 1] = { x * TS + ox + cos(a) * 15, y * TS + oy + sin(a) * 6 + (hash(k, n + 340) < 0.7 and -r or r) * TS * 0.8, 7 + 6 * hash(s, 320), s }
        end
      end
    end
  end
  for y = 0, H - 1 do for x = 0, W - 1 do
    local i = y * W + x
    if near[i] < 1 then
      local a = light[i]
      local grain = noise(along[i] * 0.02, side[i] * 0.22 + noise(along[i] * 0.02, 4) * 3, 31)
      local l = 3.4 + a * 2 + (0.5 - grain) * 3 + (grain > 0.49 and grain < 0.53 and 1.2 or 0) + (hash(job.wx + x, job.wy + y) - 0.5) * 0.5
      cv:px(x, y, TREE[clamp(floor(l + 0.5), 1, 7)])
    end
  end end
  for _, q in ipairs(tufts) do
    if q[1] > -30 and q[1] < W + 30 and q[2] > -30 and q[2] < H + 30 then clump(cv, q[1], q[2], q[3], leaf, 0.7, q[4]) end
  end
end

-- the moons, behind the haze; its own pane's and the neighbours', so the glow goes on over the edge
local function paintMoons(cv, job, sky)
  for _, m in ipairs(job.moons) do
    local mx, my = m[1], m[2]
    for y = max(-M, floor(my - 190)), min(H + M - 1, floor(my + 190)) do for x = max(-M, floor(mx - 190)), min(W + M - 1, floor(mx + 190)) do
      local r, wx, wy = sqrt((x - mx) ^ 2 + (y - my) ^ 2), job.wx + x, job.wy + y
      local cloud = noise(wx * 0.012, wy * 0.06, 61)
      if r < 23 then cv:px(x, y, sky[7], 0.95 - max(0, cloud - 0.5) * 1.1 - 0.12 * floor(noise((x - mx) * 0.09, (y - my) * 0.09, 3) * 2.4))
      elseif r < 190 and hash(wx, wy) > 0.25 then cv:px(x, y, sky[7], (1 - r / 190) ^ 2 * 0.5 * (1.2 - cloud * 0.6)) end
    end end
  end
end

local function paintCanopy(cv, job)
  local sky = ramp("#3f6788 #4d7c98 #6196a4 #7bb0ac #9ac8b4 #bcdcc0 #eaf2d8")
  if job.depth == 1 then
  for y = -M, H + M - 1 do for x = -M, W + M - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local l = 1 + (job.deep and 5 or job.below[2] and 0 or y / H * 5) + (noise(wx * 0.005, wy * 0.018, 2) - 0.5) * 3 + (hash(wx, wy) - 0.5) * 0.55
    cv:px(x, y, sky[clamp(floor(l + 0.5), 1, #sky)])
  end end
  paintMoons(cv, job, sky)
  end
  if job.depth == 1.5 then for y = -M, H + M - 1 do for x = -M, W + M - 1 do -- banks of cloud, lit from above
    local wx, wy = job.wx + x, job.wy + y
    local function bank(v) return noise(wx * 0.006, v * 0.022, 77) + (noise(wx * 0.03, v * 0.07, 78) - 0.5) * 0.3 end
    local m = bank(wy)
    if m > 0.58 then cv:px(x, y, bank(wy - 5) < 0.58 and sky[7] or m > 0.72 and sky[4] or sky[5], min(0.5, (m - 0.52) * 4)) end
  end end end
  local rows = { -- the other trees of the upland: round crowns, and here and there a spruce
    { gap = 84, w = 30, top = 128, c = ramp("#86b5a6 #75a69e #669795"), wood = "#5f8a8d", r = 2, depth = 2 },
    { gap = 136, w = 46, top = 158, c = ramp("#65a08a #528c80 #437774"), wood = "#3f676c", r = 4, depth = 3 },
    { gap = 230, w = 74, top = 205, c = ramp("#46846a #356f60 #285955"), wood = "#2c4a4e", r = 7, depth = 4 },
    { gap = 112, w = 38, top = 146, c = ramp("#76ab98 #649b94 #558886"), wood = "#4f787c", r = 3, depth = 2.5 },
    { gap = 178, w = 58, top = 182, c = ramp("#559277 #437d75 #356868"), wood = "#36595e", r = 5, depth = 3.5 },
    { gap = 340, w = 92, top = 262, c = ramp("#37705a #2a5b51 #20494a"), wood = "#253c42", r = 9, depth = 4.5 },
  }
  for n, L in ipairs(rows) do if job.depth == L.depth then
    local wood = hex(L.wood)
    local tone = { L.c[1], L.c[1], L.c[2], L.c[2], L.c[3], L.c[3], L.c[3] }
    for k = floor((job.wx - 220 - M) / L.gap), floor((job.wx + W + 220 + M) / L.gap) do if not job.below[column(job, (k + 0.5) * L.gap - job.wx)] then
      local cx = (k + 0.5 + (hash(k, n * 13) - 0.5) * 0.7) * L.gap - job.wx
      local top, w = L.top + (hash(k, n * 17) - 0.5) * 60, L.w * (0.75 + 0.5 * hash(k, n * 19))
      for y = job.deep and -M or floor(top), H + M - 1 do for x = floor(cx - L.r), floor(cx + L.r) do cv:px(x, y, wood) end end
      if job.deep then -- only the trunks come down this far
      elseif hash(k, n * 41) > 0.66 then -- a spruce: tier on drooping tier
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
    end end
  end end
  -- mist pooling far below
  if job.depth == 4 then for y = job.deep and -M or 200, job.below[2] and -M - 1 or H + M - 1 do for x = -M, W + M - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local m = ((job.deep and H or y) - 200) / 160 + (noise(wx * 0.008, wy * 0.03, 40) - 0.5) * 0.5
    if m > 0.12 then cv:px(x, y, sky[5], clamp(m, 0, 0.6)) end
  end end end
  -- the near limbs of the tree the frog is in
  local dark, hi = hex("#3a2a31"), hex("#674640")
  local leaf = ramp("#4f8a5c #3f7752 #316349 #26503f #1e4137 #18342f #132a29")
  if job.depth == 5 then for k = floor((job.wx - 420 - M) / 560), floor((job.wx + W + 420 + M) / 560) do
    local x0 = (k + 0.1 + hash(k, 71) * 0.4) * 560 - job.wx
    local cell = (x0 + job.wx) / TS - 50 * W / TS
    local great = job.treeless or job.tree and cell > job.tree.from and cell < job.tree.to -- the great tree stands here instead
    for b = 1, great and 0 or 3 do
      local y0, dir = 46 + (b - 1) * 62 + hash(k, b + 72) * 34, (b + k) % 2 == 0 and 1 or -1
      local len = 90 + hash(k, b + 74) * 130
      limb(cv, function(t) return x0 + dir * t * len, y0 + (1 - t) ^ 3 * 18 - t * 40 + sin(t * 6 + k + b) * 7 end, 8, 1.5, floor(len * 1.2), dark, hi, leaf, k + b * 0.31, 13)
    end
    for y = -M, great and -M - 1 or H + M - 1 do -- the bole they grow from
      local wy = job.wy + y - 50 * H -- goes on from pane to pane, thinner the higher
      local hw = max(5, 17 + 7 * hash(k, 79) + wy * 0.025 + (noise(wy * 0.03, k * 3.3) - 0.5) * 6)
      local mid = x0 + sin(wy * 0.011 + k) * 7
      for x = floor(mid - hw), floor(mid + hw) do
        local u = (x - mid) / hw
        local flute = noise((x - mid) * 0.24 + k * 9, y * 0.018, 11)
        cv:px(x, y, (flute > 0.6 and u < 0.35 or u < -0.86) and hi or dark)
      end
    end
  end end
  if job.depth == 5.5 and not job.treeless then -- sprays of leaves hanging in from above
    for k = floor((job.wx - M) / 58) - 1, floor((job.wx + W + M) / 58) + 1 do
      local x = (k + hash(k, 501) * 0.7) * 58 - job.wx
      if hash(k, 503) < 0.6 and not job.above[column(job, x)] then
        for q = 0, 3 do strand(cv, x + q * 5, -M, M + 30 + hash(k, q + 505) * 52, leaf, k * 5 + q, 0.5) end
      end
    end
  end
  if job.depth < 6 then return end
  if job.tree then paintTree(cv, job, leaf) end
  -- leaves overhead
  for row = 0, job.treeless and -1 or 4 do for gx = floor((job.wx - M) / 15) - 1, floor((job.wx + W + M) / 15) + 1 do
    local edge = 10 + noise(gx * 0.2, 4.4) * 44
    local y = row * 11 + hash(gx, row + 80) * 6 - 4
    if y < edge and not job.above[column(job, gx * 15 - job.wx)] then clump(cv, gx * 15 + hash(gx, row + 85) * 9 - job.wx, y, 9 + hash(gx, row + 88) * 4, leaf, 2.2 - row * 0.3, gx * 5 + row) end
  end end
end

local SHAFT, MIST = hex("#b9dcc0"), hex("#7fa3a8")
-- inside the crown: bough behind bough, and less haze between them the deeper it goes
local function paintBoughs(cv, job)
  -- how deep: by world height, so it goes on smoothly from pane to pane (the middle of the crown's top row is 0)
  local function depth(y) return clamp((job.wy + y - job.at(51.5 * H)) / (job.at(53.5 * H) - job.at(51.5 * H)), 0, 1) end
  -- a ramp from a (high up) to b (deep down), for a height in the pane
  local function down(a, b)
    local A, Z, at = ramp(a), ramp(b), {}
    return function(y)
      local q = floor(depth(y) * 32 + 0.5)
      if not at[q] then at[q] = {} for i = 1, #A do at[q][i] = mix(A[i], Z[i], q / 32) end end
      return at[q]
    end
  end
  local haze = down("#5d8486 #507478 #436369 #375259 #2c434b", "#33424e #2c3944 #25303a #1f2831 #1a222a")
  if job.depth == 1 then for y = -M, H + M - 1 do
    local hz = haze(y)
    for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local l = 2.6 + (noise(wx * 0.009, wy * 0.013, 2) - 0.5) * 6 + (hash(wx, wy) - 0.5) * 0.6
      cv:px(x, y, hz[clamp(floor(l + 0.5), 1, #hz)])
    end
  end end
  -- far trunks, as good as lost in the haze
  if job.depth == 1.5 then stems(cv, job, 190, 24, down("#547b7e #4a7075", "#2f3d48 #293540"), 510) end
  -- three depths of crown: masses of leaves, and the boughs that carry them
  local depths = {
    { c = 190, leaf = down("#74a191 #6b978a #638e84 #5c847e #567b78 #507372 #4b6b6d", "#3a4c4d #364648 #324144 #2f3d41 #2c383d #29343a #263036"),
      wood = down("#628584 #56777a", "#38464d #323f47"), r = 4, cut = 0.56 },
    { c = 150, leaf = down("#6fa08a #5f9080 #517f76 #46716c #3d6463 #365a5b #305154", "#41584f #394e49 #324543 #2c3d3d #273638 #233033 #1f2b2f"),
      wood = down("#58787a #4a6769", "#36434a #2e3a42"), r = 6, cut = 0.53 },
    { c = 210, leaf = down("#4d8068 #3f6f5d #335e52 #2a4f48 #23433f #1d3938 #183031", "#2f463d #293d37 #233531 #1e2d2c #1a2728 #172224 #141e21"),
      wood = down("#4d4a4e #3a383f", "#322c31 #282429"), r = 10, cut = 0.62 },
    { c = 170, leaf = down("#72a095 #669489 #58887d #4e7a75 #456e6d #3d6264 #365a5e", "#3e5250 #374b4a #314345 #2c3d41 #28373b #243136 #202c32"),
      wood = down("#5d7f7f #51706f", "#37444b #303b43"), r = 5, cut = 0.6 },
    { c = 230, leaf = down("#5e947a #4f8070 #427064 #38605b #2f5352 #284949 #223f41", "#384f45 #31453e #2b3c3b #263435 #212d30 #1d272a #192226"),
      wood = down("#52615f #425153", "#343b41 #2b3138"), r = 8, cut = 0.64 },
  }
  local AT = { 2, 3, 4, 2.5, 3.5 }
  if job.depth == 2.5 or job.depth == 3.5 then film(cv, job, MIST, 0.16) end
  for n, L in ipairs(depths) do if job.depth == AT[n] then
    for gy = floor((job.wy - 200 - M) / L.c), floor((job.wy + H + 200 + M) / L.c) do for gx = floor((job.wx - 340 - M) / L.c), floor((job.wx + W + 340 + M) / L.c) do
      local x0, y0 = (gx + hash(gx, gy + n * 50)) * L.c - job.wx, (gy + hash(gy, gx + n * 60)) * L.c - job.wy
      local dir, len = hash(gx, gy + n * 70) > 0.5 and 1 or -1, 150 + hash(gx, gy + n * 80) * 130
      local wood = L.wood(y0)
      limb(cv, function(t) return x0 + dir * t * len, y0 - t * len * 0.35 + sin(t * 5 + gx) * 11 end, L.r, 2, floor(len), wood[2], wood[1], L.leaf(y0), gx + gy * 3 + n * 0.3, 12 + n * 3, true)
    end end
    for gy = floor((job.wy - M) / 15) - 1, floor((job.wy + H + M) / 15) + 1 do for gx = floor((job.wx - M) / 19) - 1, floor((job.wx + W + M) / 19) + 1 do
      local m = noise(gx * 0.13, gy * 0.15, n * 21)
      if m > L.cut then
        local cy = gy * 15 + hash(gy, gx + n) * 7 - job.wy
        clump(cv, gx * 19 + hash(gx, gy + n) * 10 - job.wx, cy, 11 + hash(gx, gy + n * 9) * 4, L.leaf(cy), 1 + (m - L.cut) * 5, gx * 3 + gy)
      end
    end end
  end end
  -- shafts of moonlight coming down between them, less of it the deeper
  local shaft = {}
  if job.depth == 3.5 then for y = -M, H + M - 1 do
    local a = 0.2 * (1 - depth(y))
    if a > 0.01 then for x = -M, W + M - 1 do
      local u = floor(job.wx + x + (job.wy + y) * 0.45)
      if not shaft[u] then shaft[u] = clamp((noise(u * 0.013, 91) + (noise(u * 0.07, 92) - 0.5) * 0.25 - 0.62) * 9, 0, 1) end
      if shaft[u] > 0 then cv:px(x, y, SHAFT, a * shaft[u]) end
    end end
  end end
  -- a bough hung with creepers
  if job.depth == 4.5 then
    local leaf, wood = down("#457862 #396757 #2e574b #264a44 #1f3f3b #1a3533 #162d2c", "#2a4038 #243832 #1f302d #1b2927 #172322 #131d1d #101819"), down("#4c4c4e #353a40", "#30303a #262830")
    for gy = floor((job.wy - 260) / 250), floor((job.wy + H + 260) / 250) do for gx = floor((job.wx - 460) / 330), floor((job.wx + W + 460) / 330) do
      local x0, y0 = (gx + hash(gx, gy + 520) * 0.8) * 330 - job.wx, (gy + hash(gy, gx + 530) * 0.8) * 250 - job.wy
      local dir, len, w = hash(gx, gy + 540) > 0.5 and 1 or -1, 220 + hash(gx, gy + 550) * 140, wood(y0)
      local function path(t) return x0 + dir * t * len, y0 - t * len * 0.18 + sin(t * 5 + gx) * 12 end
      for k = 2, floor(len / 7) - 2 do
        local x, y = path(k * 7 / len)
        if hash(k, gx + gy * 7 + 560) < 0.55 then strand(cv, x, y, 14 + 70 * hash(k, gx * 3 + gy + 570) ^ 2, leaf(y), k + gx * 17 + gy * 5, 0.6) end
      end
      limb(cv, path, 9, 2, floor(len), w[2], w[1], leaf(y0), gx * 5 + gy + 0.4, 11, true)
    end end
  end
  -- lianas, close by
  if job.depth == 5.5 then stems(cv, job, 250, 2, down("#4a4046 #28222c", "#2c252b #1c181f"), 580, down("#3b6a55 #315b4b #284e43 #21423b #1b3733", "#253a32 #20322d #1b2b28 #172423 #131e1e")) end
  -- nearest, the great bare boughs, with a few leaves standing on them
  if job.depth == 5 then
    local leaf, wood = down("#3b6a55 #315b4b #284e43 #21423b #1b3733 #162d2c #122525", "#253a32 #20322d #1b2b28 #172423 #131e1e #101919 #0d1516"), down("#4b3f45 #2c2630", "#2f272d #1f1b22")
    for gy = floor((job.wy - 260) / 300), floor((job.wy + H + 260) / 300) do for gx = floor((job.wx - 560) / 390), floor((job.wx + W + 560) / 390) do
      local x0, y0 = (gx + hash(gx, gy + 350) * 0.8) * 390 - job.wx, (gy + hash(gy, gx + 360) * 0.8) * 300 - job.wy
      local dir, len, w = hash(gx, gy + 370) > 0.5 and 1 or -1, 330 + hash(gx, gy + 380) * 170, wood(y0)
      limb(cv, function(t) return x0 + dir * t * len, y0 - t * len * 0.22 + sin(t * 4 + gx) * 16 end, 13, 3, floor(len), w[2], w[1], leaf(y0), gx * 3 + gy + 0.7, 14, true)
    end end
  end
end

---------------------------------------------------------------- the Cradlewood: willows standing in still water

-- how the trunks and curtains stand in the mist, from the furthest to the nearest. Everything is placed by world
-- position, so it goes on from pane to pane
local WILLOWS = {
  { gap = 46, w = 3, wood = ramp("#84a09e #7b9899 #728f92"), leaf = ramp("#93ab96 #86a08f #7a9589 #6f8a83 #657f7c"), curtain = 0.42, up = 0.4 },
  { gap = 88, w = 6, wood = ramp("#648086 #587479 #4c676e"), leaf = ramp("#7f9879 #718b71 #647e6b #577165 #4b645f"), curtain = 0.5, up = 0.2 },
  { gap = 168, w = 12, wood = ramp("#4d656b #41575f #364b54 #2d3f49"), leaf = ramp("#6d8558 #5d7650 #4f674a #425844 #374b40 #2d3f3a"), curtain = 0.55, up = 0 },
  { gap = 390, w = 21, wood = ramp("#3b4c56 #2f3e49 #26323d #1e2833"), leaf = ramp("#58704c #4a6043 #3d513b #324335 #283730 #20302c"), curtain = 0.3, up = 0 },
}
-- the other cradles, far off among the trees: where they are in a pane, in art pixels, and how far back (n, 3 the nearest)
-- wx, wy: the pane's place in the world. past: also those that reach into it from the panes beside it
function Terrain.farCradles(wx, wy, past)
  local list = {}
  for n = 1, 3 do
    local at = Terrain.depth(n + 1, wx, wy)
    local lap = past and -M or DEPTHS[n + 1] * W / 2
    for k = floor((at.wx - M) / 74), floor((at.wx + W + M) / 74) do
      local x, y = (k + hash(k, n * 41)) * 74 - at.wx, at.at(50 * H + 40 + hash(k, n * 43) * 2.35 * H) - at.wy
      if x >= lap and x < W - lap and y > (past and -M or 4) and y < H - (past and 0 or 50) then list[#list + 1] = { x = x, y = y, n = n } end
    end
  end
  return list
end
local function paintWillows(cv, job)
  local mist = ramp("#b3c9ba #93b1ae #78999e #5f818b #4b6b78 #3b5765 #2e4553")
  local woods = job.woods or { from = 0, to = 2 } -- the rows of panes from the crowns down to the water (willows in the layout)
  local h0 = job.at((50 + woods.from) * H)
  local tall = job.at((51 + woods.to) * H) - h0
  if job.depth == 1 then
  for y = -M, H + M - 1 do for x = -M, W + M - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local low = (wy - h0) / tall -- 0 at the crowns, 1 at the water
    local l = 5.4 - low * 2.4 + (noise(wx * 0.006, wy * 0.02, 2) - 0.5) * 2.6 + (hash(wx, wy) - 0.5) * 0.5
    cv:px(x, y, mist[clamp(floor(l + 0.5), 1, 7)])
  end end
  for _, m in ipairs(job.moons) do -- its own pane's and the neighbours', so the glow goes on over the edge
    local mx, my = m[1], m[2]
    for y = max(-M, floor(my - 170)), min(H + M - 1, floor(my + 170)) do for x = max(-M, floor(mx - 170)), min(W + M - 1, floor(mx + 170)) do
      local r = sqrt((x - mx) ^ 2 + (y - my) ^ 2)
      if r < 25 then cv:px(x, y, hex(noise((x - mx) * 0.09, (y - my) * 0.09, 3) > 0.62 and "#dfe3ca" or "#f3f2da"))
      elseif r < 170 and hash(job.wx + x, job.wy + y) > 0.3 then cv:px(x, y, mist[1], (1 - r / 170) ^ 2 * 0.6) end
    end end
  end
  end
  local foot = job.at((50 + woods.to) * H) + H - 44 -- where the water is
  for n, L in ipairs(WILLOWS) do if job.depth == n + 1 then
    for k = floor((job.wx - 120 - M) / L.gap), floor((job.wx + W + 120 + M) / L.gap) do
      local x0 = (k + 0.5 + (hash(k, n * 13) - 0.5) * 0.75) * L.gap - job.wx
      local topW = h0 + (hash(k, n * 17) - 0.35) * 260 -- some are broken off below the crowns
      for y = max(-M, floor(topW - job.wy)), min(H + M - 1, foot - job.wy) do
        local wy = job.wy + y
        local flare = math.exp((wy - foot) / (L.w * 2.2)) * 0.9
        local hw = L.w * (0.6 + 0.5 * (wy - h0) / tall + flare) + (noise(wy * 0.035, k * 3.1 + n) - 0.5) * L.w * 0.3
        local mid = x0 + sin(wy * 0.009 + k) * L.w * 0.5
        if wy - topW > 10 or hash(floor(mid), k) * 10 < wy - topW then
          for x = floor(mid - hw), floor(mid + hw) do
            local u = (x - mid) / hw
            local l = 1.4 + abs(u + 0.4) * (#L.wood - 1) * 0.75 + (0.5 - noise(u * 3 + k * 9, wy * 0.012, n)) * 2.6
            cv:px(x, y, L.wood[clamp(floor(l + 0.5), 1, #L.wood)])
          end
        end
      end
      for b = 0, 3 * (woods.to - woods.from) + 2 do -- bare boughs, going up and out
        local by, dir = topW + 18 + b * 74 + hash(k, b + n) * 40, hash(k * 3 + b, n) > 0.5 and 1 or -1
        local len = (26 + hash(k, b + 30) * 40) * (0.6 + n * 0.35)
        if by < foot - 90 and by - job.wy > -30 and by - job.wy < H + 60 then
          cv:stroke(function(t) return x0 + dir * t * len, by - job.wy - t * len * 0.75 + sin(t * 5 + b) * 3 end, L.w * 0.42, 0.6, L.wood, floor(len))
          cv:stroke(function(t) return x0 + dir * (0.5 + t * 0.35) * len, by - job.wy - (0.4 + t * 0.1) * len - t * len * 0.35 end, L.w * 0.22, 0.5, L.wood, floor(len * 0.6))
        end
      end
    end
    local cw, ch = 64 + n * 18, 118 -- curtains of leaves, thickest in the crowns
    for gy = floor((job.wy - 170 - M) / ch), floor((job.wy + H + M) / ch) do for gx = floor((job.wx - 40 - M) / cw), floor((job.wx + W + 40 + M) / cw) do
      local low = ((gy + 0.5) * ch - h0) / tall
      if hash(gx * 7 + n, gy) < L.curtain * (1.5 - low * 1.1) then
        local y0 = gy * ch + hash(gy, gx + n * 9) * 60 - job.wy
        for k = 0, floor(cw / 4) do
          local x = gx * cw + k * 4 + hash(k, gx) * 3 - job.wx
          local u = k / (cw / 4) * 2 - 1
          strand(cv, x, y0 + u * u * 22 + hash(k, gy) * 6, (16 + 92 * hash(k + gx * 31, n) ^ 1.3) * (1 - 0.6 * u * u), L.leaf, k + gx * 17 + gy * 5, L.up)
        end
      end
    end end
    for y = max(-M, foot - 70 - job.wy), H + M - 1 do for x = -M, W + M - 1 do -- mist lying on the water
      local wx, wy = job.wx + x, job.wy + y
      local m = (wy - foot + 70) / 70 * (0.5 - n * 0.1) * (0.5 + noise(wx * 0.011, wy * 0.06, n * 5))
      if m > 0.02 then cv:px(x, y, mist[2], min(m, 0.55)) end
    end end
    for _, f in ipairs(job.woods and {} or Terrain.farCradles(job.world[1], job.world[2], true)) do
      local x, y, r = f.x, f.y, 1 + n
      if f.n == n then
        for q = 1, 46 do cv:px(x, y - q, L.wood[#L.wood], 0.6) end
        for q = 0, floor(r * 2.6) do
          local w = r * sin(3.14 * (0.1 + 0.9 * q / (r * 2.6)) ^ 0.8)
          for v = -floor(w), floor(w) do cv:px(x + v, y + q, (q + v) % 3 == 0 and hex("#8a5a2c") or hex(n == 3 and "#ffd27a" or n == 2 and "#f2b860" or "#d9a865")) end
        end
      end
    end
  end end
end

-- folds of the wood standing out of the far wall of a hollow, one row before the other, and what hangs between them.
-- set: light to dark. rows = { depth, gap, w = half as wide, up = how much lighter }
local function paintFolds(cv, job, set, rows)
  for n, L in ipairs(rows) do if job.depth == L.depth then
    for k = floor((job.wx - 160 - M) / L.gap), floor((job.wx + W + 160 + M) / L.gap) do
      local x0 = (k + 0.5 + (hash(k, n * 13 + 400) - 0.5) * 0.8) * L.gap - job.wx
      for y = -M, H + M - 1 do
        local wy = job.wy + y
        local mid = x0 + (noise(wy * 0.0035, k * 3.3 + n) - 0.5) * L.w * 5 + (noise(wy * 0.015, k * 5.1 + n) - 0.5) * L.w
        local hw = L.w * (0.35 + 1.5 * noise(wy * 0.0045, k * 7.7 + n * 3))
        for x = floor(mid - hw), floor(mid + hw) do
          local u = (x - mid) / hw
          local l = 0.62 + abs(u + 0.45) * 0.3 - L.up * 0.12 + (noise((x - mid) * 0.3, wy * 0.02, k + n * 9) - 0.5) * 0.4 -- lit from the left
          cv:px(x, y, set[clamp(floor(l * #set) + 1, 1, #set)])
        end
      end
      for b = floor((job.wy - 150 - M) / 90), floor((job.wy + H + M) / 90) do -- roots leaving it, and hanging
        if hash(b, k + n * 21) < 0.55 then
          local by, dir, len = (b + hash(b, k + n * 23)) * 90 - job.wy, hash(b * 3, k + n) > 0.5 and 1 or -1, 40 + 90 * hash(b, k * 3 + n)
          local x1 = x0 + (noise((job.wy + by) * 0.0035, k * 3.3 + n) - 0.5) * L.w * 5
          cv:stroke(function(f) return x1 + dir * len * 0.7 * f ^ 0.7, by + len * f ^ 2 + sin(f * 7 + b) * 2 end, L.w * 0.3, 0.5, { set[#set - 3], set[#set - 2], set[#set - 1], set[#set] }, floor(len * 1.2))
        end
      end
    end
  end end
end
local FOLDS = { { depth = 3, gap = 76, w = 9, up = 1 }, { depth = 4, gap = 170, w = 15, up = 0 }, { depth = 5, gap = 360, w = 20, up = -1 } }
local MORE = { FOLDS[1], FOLDS[2], FOLDS[3], { depth = 2, gap = 44, w = 5, up = 1.6 }, { depth = 2.5, gap = 58, w = 7, up = 1.3 }, { depth = 3.5, gap = 118, w = 11, up = 0.5 },
  { depth = 4.5, gap = 240, w = 13, up = -0.5 }, { depth = 5.5, gap = 290, w = 4, up = -1.3 } } -- the first level's

local function paintTrunk(cv, job)
  local wood = STYLE[job.place].inside
  if job.place == "trunk" and (job.depth == 2.5 or job.depth == 3.5 or job.depth == 4.5) then film(cv, job, MIST, 0.13) end
  if job.depth > 1 then return paintFolds(cv, job, wood, job.place == "trunk" and MORE or FOLDS) end
  for y = -M, H + M - 1 do for x = -M, W + M - 1 do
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

local BACKS = { canopy = paintCanopy, boughs = paintBoughs, trunk = paintTrunk, willows = paintWillows, heart = paintTrunk }
do -- the levels past the great tree
  local styles, backs = require("libs.wilds")({ W = W, H = H, B = B, MW = MW, ramp = ramp, hash = hash, clamp = clamp, clump = clump, reach = reach, moons = paintMoons, M = M, folds = paintFolds })
  for k, v in pairs(styles) do STYLE[k] = v end
  for k, v in pairs(backs) do BACKS[k] = v end
end
Terrain.STYLE, Terrain.BACKS = STYLE, BACKS -- for the tests
local BLEND = 160 -- art pixels over which one kind of place fades into the next

-- Where kinds of place meet, the ground fades from one style into the other. How much of each a
-- pixel gets depends only on where it is in the world (1 inside that kind's panes, falling to 0 BLEND pixels away), so
-- the panes on both sides of an edge paint it the same, and there is never a line. Mixed only where own has something
local function blendStyles(own, others)
  local o = own.p
  for y = 0, H - 1 do for x = 0, W - 1 do
    local i = (y * W + x) * 4
    if o[i + 3] > 0 then
      local px, py, sum, r, g, b = x + 0.5, y + 0.5, 1, o[i], o[i + 1], o[i + 2]
      for _, s in ipairs(others) do
        local c = s.canvas.p
        if c[i + 3] > 0 then
          local w = 0
          for _, q in ipairs(s.panes) do
            local dx, dy = max(q.x - px, 0, px - q.x - W), max(q.y - py, 0, py - q.y - H)
            w = max(w, 1 - sqrt(dx * dx + dy * dy) / BLEND)
          end
          if w > 0 then sum, r, g, b = sum + w, r + c[i] * w, g + c[i + 1] * w, b + c[i + 2] * w end
        end
      end
      if sum > 1 then o[i], o[i + 1], o[i + 2] = r / sum, g / sum, b / sum end
    end
  end end
end

-- job: { rows = cell rows with EDGE cells of the neighbours all round, wx, wy = the pane's place in the world, place,
-- covered = the same rows with what is hidden still wood, areas = { column, row, id } of each hidden cell (Terrain.covers),
-- moons, tree = the great tree (libs/bigtree.lua) if the level has one, treeless = nothing near or overhead in the open air, around = the panes around: { place, open, x, y }; place is a pane's look (libs/looks.lua), open: it is under the open sky, tallies }
-- frontOnly: without the distance, for a cover
-- The same for a depth of the distance: what each kind has there, thinly where it has little
-- all: the canvases, each with its panes; the first one gets the result
local sums = ffi.new("float[?]", (W + 2 * M) * (H + 2 * M) * 5)
local share = ffi.new("float[?]", (W + 2 * M) * (H + 2 * M) / 16)
local function weigh(cv, lag, rise)
  local p, w, across = cv.p, cv.w, cv.w / 4
  ffi.fill(share, ffi.sizeof(share))
  for _, q in ipairs(cv.panes) do -- in a depth the panes lie over one another. Worked out for blocks of 4 by 4, being slow
    local qx, qy = q.x * (1 - lag) + M, q.y * (1 - rise) + M
    for i = 0, across * cv.h / 4 - 1 do
      local x, y = i % across * 4 + 2, floor(i / across) * 4 + 2
      local dx, dy = max(qx - x, 0, x - qx - W), max(qy - y, 0, y - qy - H)
      share[i] = max(share[i], 1 - sqrt(dx * dx + dy * dy) / BLEND)
    end
  end
  for i = 0, w * cv.h - 1 do
    local x = i % w
    local k = share[bit.rshift((i - x) / w, 2) * across + bit.rshift(x, 2)]
    if k > 0 then
      local o, c = i * 5, i * 4
      local t = k * p[c + 3]
      sums[o], sums[o + 1], sums[o + 2], sums[o + 3], sums[o + 4] = sums[o] + k, sums[o + 1] + p[c] * t, sums[o + 2] + p[c + 1] * t, sums[o + 3] + p[c + 2] * t, sums[o + 4] + t
    end
  end
end
local function blendDepth(all, lag, rise)
  ffi.fill(sums, ffi.sizeof(sums))
  for _, cv in ipairs(all) do weigh(cv, lag, rise) end
  local own = all[1].p
  for i = 0, all[1].w * all[1].h - 1 do
    local o, c = i * 5, i * 4
    local a = sums[o + 4]
    if a > 0 then own[c], own[c + 1], own[c + 2], own[c + 3] = sums[o + 1] / a, sums[o + 2] / a, sums[o + 3] / a, a / sums[o] + 0.5 end
  end
end

-- where a pane at wx, wy in the world lies in depth n: wx, wy there, and at(y), the height there of a height in the world
function Terrain.depth(n, wx, wy)
  local lag, rise = DEPTHS[n], DEPTHS[n] * RISE
  return { wx = floor(wx - lag * (wx - 50 * W) + 0.5), wy = floor(wy - rise * (wy - 50 * H) + 0.5), at = function(y) return y - rise * (floor(y / H) * H - 50 * H) end, lag = lag, rise = rise }
end

local HALVES = { canopy = true, boughs = true, trunk = true }
-- the depths of the distance behind a pane: a list by depth, false where there is nothing
local function paintDepths(job)
  local list = {}
  for _, n in ipairs(ORDER) do if n % 1 > 0 and not HALVES[job.place] then list[n] = false else
    local d = Terrain.depth(n, job.wx, job.wy)
    d.depth, d.world, d.moons = n, { job.wx, job.wy }, {}
    for i, q in ipairs(job.moons) do d.moons[i] = { q[1] - q[3] * d.lag, q[2] - q[4] * d.rise } end
    local own, kinds = newCanvas(M), {}
    local all = { own }
    own.panes = { { x = 0, y = 0 } }
    BACKS[job.place](own, setmetatable(d, { __index = job }))
    if n == #DEPTHS and job.tallies then paintTallies(own) end
    local any = own.used
    for _, q in ipairs(job.around) do
      if q.place == job.place then table.insert(own.panes, q)
      elseif kinds[q.place] then table.insert(kinds[q.place].panes, q)
      else
        local cv = newCanvas(M)
        -- deep: the open air of the pane above goes on here from its foot, not from its top
        BACKS[q.place](cv, setmetatable({ place = q.place, deep = q.open and job.above[2] }, { __index = d }))
        cv.panes, any = { q }, any or cv.used
        kinds[q.place], all[#all + 1] = cv, cv
      end
    end
    if any and all[2] then blendDepth(all, d.lag, d.rise) end
    list[n] = any and own.d or false
  end end
  return list
end
Terrain.DEPTHS, Terrain.ORDER, Terrain.RISE, Terrain.MARGIN = DEPTHS, ORDER, RISE, M

function Terrain.paint(job, frontOnly)
  local st = STYLE[job.place]
  local front = newCanvas()
  local shape = buildShape(job)
  paintGround(front, job, shape, st)
  local kinds, fronts = {}, {}
  for _, q in ipairs(job.around) do
    if q.place ~= job.place then
      if not kinds[q.place] then
        local f = newCanvas()
        paintGround(f, setmetatable({ place = q.place, deep = q.open and job.above[2] }, { __index = job }), shape, STYLE[q.place])
        kinds[q.place] = {}
        fronts[#fronts + 1] = { canvas = f, panes = kinds[q.place] }
      end
      table.insert(kinds[q.place], q)
    end
  end
  if #fronts > 0 then blendStyles(front, fronts) end
  return front.d, not frontOnly and paintDepths(job) or nil
end

-- the wood that hides each area of a pane (libs/room.lua): what is in covered, painted with all of them shut, and not in
-- front. Each pixel goes to the area whose cells are nearest. Returns pictures by the area's id
function Terrain.covers(job, front, covered)
  local list = {}
  local a, b = ffi.cast("uint8_t*", front:getFFIPointer()), ffi.cast("uint8_t*", covered:getFFIPointer())
  for r = 0, H / TS - 1 do for c = 0, W / TS - 1 do
    local best, id = math.huge, nil
    for _, q in ipairs(job.areas) do
      local d = (q[1] - EDGE - c) ^ 2 + (q[2] - EDGE - r) ^ 2
      if d < best then best, id = d, q[3] end
    end
    for y = r * TS, r * TS + TS - 1 do for x = c * TS, c * TS + TS - 1 do
      local i = (y * W + x) * 4
      if b[i + 3] > 0 and (a[i] ~= b[i] or a[i + 1] ~= b[i + 1] or a[i + 2] ~= b[i + 2] or a[i + 3] ~= b[i + 3]) then
        list[id] = list[id] or newCanvas()
        for k = 0, 3 do list[id].p[i + k] = b[i + k] end
      end
    end end
  end end
  for id, cv in pairs(list) do list[id] = cv.d end
  return list
end

Terrain.EDGE = EDGE
return Terrain

-- Paints a pane of swamp from its ASCII cells, with no tiles: the great tree is the cells' shape with
-- the corners worn round, bark outside and heartwood inside, coloured from noise in world coordinates, so nothing repeats
-- and neighbouring panes flow into each other. Leaves only grow outside the wood: on the floating shelves, and in tufts. Collision stays on the cells (libs/room.lua).
-- Runs on threads (libs/terrainThread.lua), so it may only use love.math and love.image.
local Terrain = {}

local ffi = require("ffi")
local Thorns = require("libs.thorns")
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
  -- the top of the great upland tree: warm red-brown bark round paler heartwood
  canopy = {
    bark = ramp("#d99a6c #b8734c #935339 #713d2e #532d27 #3a2122 #27181c"),
    core = ramp("#d3a070 #b5825a #9a6b4c #835a42 #6e4a39 #5a3c31 #47302a"),
    leaves = { ramp("#a9dc62 #79bd4b #4f9a43 #33773d #235836 #193f30 #122c27"), ramp("#d2e06a #a6bf4c #7a9a41 #55783a #3a5a35 #26412e #172d26"),
      ramp("#7fcf7d #4fa862 #348550 #256545 #1c4a3a #15352f #102625") },
    fern = ramp("#c5e874 #93c656 #5f9c48 #3c7440 #275237"),
  },
  -- further down inside the crown: the same tree in its own shade
  boughs = {
    bark = ramp("#b98468 #97624c #774a3d #5a3832 #432a2a #301f23 #21171c"),
    core = ramp("#b08a6c #947058 #7c5c4b #684c41 #563f38 #46332f #372827"),
    leaves = { ramp("#83bb6c #5b9958 #407a4c #2d5d42 #214638 #19342f #132526"), ramp("#a3b968 #7b9652 #5a7746 #405b3c #2e4535 #20332d #162424"),
      ramp("#6bb08a #48896d #336b5b #26514a #1d3d3b #172e30 #122225") },
    fern = ramp("#a6cf7c #74a862 #4d8254 #346048 #24453b"),
  },
  trunk = {
    body = ramp("#b58a59 #93693f #73502f #573b25 #3f2b1e #2c1f19 #1c1515 #110e10"),
    root = ramp("#c79c68 #a1764a #7a5735 #573c27 #3d2a1f"),
    stone = ramp("#a67c50 #835f3b #62462d #463120 #302219"),
    moss = ramp("#d6ad74 #b38552 #8c6439 #684829 #4b331f #342418"),
    inside = ramp("#4a3524 #3e2c1f #33251b #291e17 #1f1814 #161211"),
  },
  -- the Cradlewood: silver willow bark, and leaves more yellow than green
  willows = {
    bark = ramp("#c9cbbd #a3a79d #7e847f #5f6666 #464d51 #32383f #22272e"),
    core = ramp("#b3a98f #938a77 #787264 #625f57 #4f4e4b #3f4041 #313436"),
    leaves = { ramp("#d3d886 #aebb68 #86974f #61763f #455b38 #2f4333 #20302c"), ramp("#bfcf83 #97ad66 #718951 #516b43 #3a523a #283d33 #1d2d2b"),
      ramp("#dcd58a #bcb368 #948f50 #6d6f41 #4d5638 #353f32 #232e2b") },
    fern = ramp("#c3d084 #93a862 #677f4a #475d3d #2f4233"),
  },
  -- inside the great willow
  heart = {
    body = ramp("#aaa899 #87877d #686a66 #4e5252 #3a3f41 #2a2e32 #1d2025 #14161a"),
    moss = ramp("#d9d7c2 #b4b3a2 #8b8c81 #666963 #484c4b #33373a"),
    inside = ramp("#4a4c4a #3e4141 #343739 #2a2e31 #212528 #191c20"),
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

local TOP, SIDE, UNDER = 13, 9, 8 -- how thick the bark is
local NARROW = 20           -- solids no wider or higher than this are bark all through
local RINGS = 40            -- how deep the growth rings follow the outline; less than EDGE cells, or panes wouldn't meet

-- the living tree: a skin of bark, then a pale line of young wood, then heartwood with its rings
local function paintGround(cv, job, sh, st)
  if st.body then return paintWood(cv, job, sh, st) end
  local n = MW * MH
  local function at(x, y) return clamp(floor(y) + B, 0, MH - 1) * MW + clamp(floor(x) + B, 0, MW - 1) end
  local function solid(x, y) return sh.solid[at(x, y)] == 1 end
  -- how far each pixel is from open air to its left and right, and below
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
  -- leaves that grow on the wood, placed by world position so they carry on into the next pane
  local function thorny(x, y)
    local row = job.rows[clamp(floor((y - 6) / TS) + EDGE + 1, 1, #job.rows)]
    for d = -16, 16, 16 do if Thorns.is(row:sub(clamp(floor((x + d) / TS) + EDGE + 1, 1, #row), clamp(floor((x + d) / TS) + EDGE + 1, 1, #row))) then return true end end
  end
  for x = -30, W + 29 do
    local wx = job.wx + x
    for y = -8, H + 7 do
      local i = (y + B) * MW + x + B
      if sh.solid[i] == 1 and sh.solid[i - MW] == 0 and sh.up[i] > 0.6 and not thorny(x, y) then
        local tuft = noise(wx * 0.021, 7.7)
        if wx % 11 == 0 and tuft > 0.5 and hash(wx, 31) > 0.35 then spray(cv, x, y, 10 + hash(wx, 32) * 13, wx, st.leaves[1 + wx % 3]) end
        local edge = (not solid(x - 9, y + 4)) and -1 or (not solid(x + 9, y + 4)) and 1 or 0
        if edge ~= 0 and wx % 7 == 0 then clump(cv, x + edge * 2, y + 5, 5 + hash(wx, 33) * 2.5, st.leaves[1 + wx % 2], 0, wx) end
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
  for _, m in ipairs(job.moons) do -- behind the haze; its own pane's and the neighbours', so the glow goes on over the edge
    local mx, my = m[1], m[2]
    for y = max(0, floor(my - 190)), min(H - 1, floor(my + 190)) do for x = max(0, floor(mx - 190)), min(W - 1, floor(mx + 190)) do
      local r, wx, wy = sqrt((x - mx) ^ 2 + (y - my) ^ 2), job.wx + x, job.wy + y
      local cloud = noise(wx * 0.012, wy * 0.06, 61)
      if r < 23 then cv:px(x, y, sky[7], 0.95 - max(0, cloud - 0.5) * 1.1 - 0.12 * floor(noise((x - mx) * 0.09, (y - my) * 0.09, 3) * 2.4))
      elseif r < 190 and hash(wx, wy) > 0.25 then cv:px(x, y, sky[7], (1 - r / 190) ^ 2 * 0.5 * (1.2 - cloud * 0.6)) end
    end end
  end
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
  -- how deep: by world height, so it goes on smoothly from pane to pane (the middle of the crown's top row is 0)
  local function depth(y) return clamp(((job.wy + y) / H - 51.5) / 2, 0, 1) end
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
  for y = 0, H - 1 do
    local hz = haze(y)
    for x = 0, W - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local l = 2.6 + (noise(wx * 0.009, wy * 0.013, 2) - 0.5) * 6 + (hash(wx, wy) - 0.5) * 0.6
      cv:px(x, y, hz[clamp(floor(l + 0.5), 1, #hz)])
    end
  end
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
      local wood = L.wood(y0)
      limb(cv, function(t) return x0 + dir * t * len, y0 - t * len * 0.35 + sin(t * 5 + gx) * 11 end, L.r, 2, floor(len), wood[2], wood[1], L.leaf(y0), gx + gy * 3 + n * 0.3, 12 + n * 3, true)
    end end
    for gy = floor(job.wy / 15) - 1, floor((job.wy + H) / 15) + 1 do for gx = floor(job.wx / 19) - 1, floor((job.wx + W) / 19) + 1 do
      local m = noise(gx * 0.13, gy * 0.15, n * 21)
      if m > L.cut then
        local cy = gy * 15 + hash(gy, gx + n) * 7 - job.wy
        clump(cv, gx * 19 + hash(gx, gy + n) * 10 - job.wx, cy, 11 + hash(gx, gy + n * 9) * 4, L.leaf(cy), 1 + (m - L.cut) * 5, gx * 3 + gy)
      end
    end end
  end
end

---------------------------------------------------------------- the Cradlewood: willows standing in still water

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

-- how the trunks and curtains stand in the mist, from the furthest to the nearest. Everything is placed by world
-- position, so it goes on from pane to pane
local WILLOWS = {
  { gap = 46, w = 3, wood = ramp("#84a09e #7b9899 #728f92"), leaf = ramp("#93ab96 #86a08f #7a9589 #6f8a83 #657f7c"), curtain = 0.42, up = 0.4 },
  { gap = 88, w = 6, wood = ramp("#648086 #587479 #4c676e"), leaf = ramp("#7f9879 #718b71 #647e6b #577165 #4b645f"), curtain = 0.5, up = 0.2 },
  { gap = 168, w = 12, wood = ramp("#4d656b #41575f #364b54 #2d3f49"), leaf = ramp("#6d8558 #5d7650 #4f674a #425844 #374b40 #2d3f3a"), curtain = 0.55, up = 0 },
}
-- the other cradles, far off among the trees: where they are in a pane, in art pixels, and how far back (n, 3 the nearest)
function Terrain.farCradles(wx, wy)
  local list = {}
  for n = 1, 3 do for k = floor(wx / 74), floor((wx + W) / 74) do
    local x, y = (k + hash(k, n * 41)) * 74 - wx, 50 * H + 40 + hash(k, n * 43) * 2.35 * H - wy
    if x > 4 and x < W - 4 and y > 4 and y < H - 50 then list[#list + 1] = { x = x, y = y, n = n } end
  end end
  return list
end
local function paintWillows(cv, job)
  local mist = ramp("#b3c9ba #93b1ae #78999e #5f818b #4b6b78 #3b5765 #2e4553")
  local h0 = 50 * H -- the world's first row of panes
  for y = 0, H - 1 do for x = 0, W - 1 do
    local wx, wy = job.wx + x, job.wy + y
    local low = (wy - h0) / (3 * H) -- 0 at the crowns, 1 at the water
    local l = 5.4 - low * 2.4 + (noise(wx * 0.006, wy * 0.02, 2) - 0.5) * 2.6 + (hash(wx, wy) - 0.5) * 0.5
    cv:px(x, y, mist[clamp(floor(l + 0.5), 1, 7)])
  end end
  for _, m in ipairs(job.moons) do -- its own pane's and the neighbours', so the glow goes on over the edge
    local mx, my = m[1], m[2]
    for y = max(0, floor(my - 170)), min(H - 1, floor(my + 170)) do for x = max(0, floor(mx - 170)), min(W - 1, floor(mx + 170)) do
      local r = sqrt((x - mx) ^ 2 + (y - my) ^ 2)
      if r < 25 then cv:px(x, y, hex(noise((x - mx) * 0.09, (y - my) * 0.09, 3) > 0.62 and "#dfe3ca" or "#f3f2da"))
      elseif r < 170 and hash(job.wx + x, job.wy + y) > 0.3 then cv:px(x, y, mist[1], (1 - r / 170) ^ 2 * 0.6) end
    end end
  end
  local foot = h0 + 3 * H - 44 -- where the water is
  for n, L in ipairs(WILLOWS) do
    for k = floor((job.wx - 120) / L.gap), floor((job.wx + W + 120) / L.gap) do
      local x0 = (k + 0.5 + (hash(k, n * 13) - 0.5) * 0.75) * L.gap - job.wx
      local topW = h0 + (hash(k, n * 17) - 0.35) * 260 -- some are broken off below the crowns
      for y = max(0, floor(topW - job.wy)), min(H - 1, foot - job.wy) do
        local wy = job.wy + y
        local flare = math.exp((wy - foot) / (L.w * 2.2)) * 0.9
        local hw = L.w * (0.6 + 0.5 * (wy - h0) / (3 * H) + flare) + (noise(wy * 0.035, k * 3.1 + n) - 0.5) * L.w * 0.3
        local mid = x0 + sin(wy * 0.009 + k) * L.w * 0.5
        if wy - topW > 10 or hash(floor(mid), k) * 10 < wy - topW then
          for x = floor(mid - hw), floor(mid + hw) do
            local u = (x - mid) / hw
            local l = 1.4 + abs(u + 0.4) * (#L.wood - 1) * 0.75 + (0.5 - noise(u * 3 + k * 9, wy * 0.012, n)) * 2.6
            cv:px(x, y, L.wood[clamp(floor(l + 0.5), 1, #L.wood)])
          end
        end
      end
      for b = 0, 8 do -- bare boughs, going up and out
        local by, dir = topW + 18 + b * 74 + hash(k, b + n) * 40, hash(k * 3 + b, n) > 0.5 and 1 or -1
        local len = (26 + hash(k, b + 30) * 40) * (0.6 + n * 0.35)
        if by < foot - 90 and by - job.wy > -30 and by - job.wy < H + 60 then
          cv:stroke(function(t) return x0 + dir * t * len, by - job.wy - t * len * 0.75 + sin(t * 5 + b) * 3 end, L.w * 0.42, 0.6, L.wood, floor(len))
          cv:stroke(function(t) return x0 + dir * (0.5 + t * 0.35) * len, by - job.wy - (0.4 + t * 0.1) * len - t * len * 0.35 end, L.w * 0.22, 0.5, L.wood, floor(len * 0.6))
        end
      end
    end
    local cw, ch = 64 + n * 18, 118 -- curtains of leaves, thickest in the crowns
    for gy = floor((job.wy - 170) / ch), floor((job.wy + H) / ch) do for gx = floor((job.wx - 40) / cw), floor((job.wx + W + 40) / cw) do
      local low = ((gy + 0.5) * ch - h0) / (3 * H)
      if hash(gx * 7 + n, gy) < L.curtain * (1.5 - low * 1.1) then
        local y0 = gy * ch + hash(gy, gx + n * 9) * 60 - job.wy
        for k = 0, floor(cw / 4) do
          local x = gx * cw + k * 4 + hash(k, gx) * 3 - job.wx
          local u = k / (cw / 4) * 2 - 1
          strand(cv, x, y0 + u * u * 22 + hash(k, gy) * 6, (16 + 92 * hash(k + gx * 31, n) ^ 1.3) * (1 - 0.6 * u * u), L.leaf, k + gx * 17 + gy * 5, L.up)
        end
      end
    end end
    for y = max(0, foot - 70 - job.wy), H - 1 do for x = 0, W - 1 do -- mist lying on the water
      local wx, wy = job.wx + x, job.wy + y
      local m = (wy - foot + 70) / 70 * (0.5 - n * 0.1) * (0.5 + noise(wx * 0.011, wy * 0.06, n * 5))
      if m > 0.02 then cv:px(x, y, mist[2], min(m, 0.55)) end
    end end
    for _, f in ipairs(Terrain.farCradles(job.wx, job.wy)) do
      local x, y, r = f.x, f.y, 1 + n
      if f.n == n then
        for q = 1, 46 do cv:px(x, y - q, L.wood[#L.wood], 0.6) end
        for q = 0, floor(r * 2.6) do
          local w = r * sin(3.14 * (0.1 + 0.9 * q / (r * 2.6)) ^ 0.8)
          for v = -floor(w), floor(w) do cv:px(x + v, y + q, (q + v) % 3 == 0 and hex("#8a5a2c") or hex(n == 3 and "#ffd27a" or n == 2 and "#f2b860" or "#d9a865")) end
        end
      end
    end
  end
end

-- willow twigs trailing from the undersides of things, in front
local function trail(cv, job, sh, st)
  for x = 0, W - 1 do
    local wx = job.wx + x
    if wx % 4 == 0 and noise(wx * 0.03, job.wy * 0.01 + 4) > 0.46 then
      for y = 1, H - 12 do
        local i = (y + B) * MW + x + B
        if sh.solid[i] == 0 and sh.solid[i - MW] == 1 and hash(wx, job.wy + y) > 0.35 then
          local room = 0
          while room < 44 and y + room < H and sh.solid[i + room * MW] == 0 do room = room + 1 end
          strand(cv, x, y - 1, min(room * 0.6, 9 + hash(wx, 5) * 24), st.leaves[1], wx % 97, 0.3)
        end
      end
    end
  end
end

local function paintTrunk(cv, job)
  local wood = STYLE[job.place].inside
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
local SILK = ramp("#f4f6ee #c3cccb #8d999d")
local REED = ramp("#eddcab #cdb783 #a08c5e #6f6043")
local EMBER = ramp("#fff2b0 #ffb63e #f0611f #9c2a1a")

local Props = {}
-- x: the middle of the tile, y: the ground under it; s: a number that differs from place to place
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

-- what the frog can stand on in mid-air: a crooked branch, and outside the hollow trunk a pad of leaves grown over it.
-- The pad is flat and lightest along the top, where the frog stands
local function paintShelf(cv, c0, c1, r, job, st)
  local x0, x1, y = c0 * TS, (c1 + 1) * TS - 1, r * TS
  local leafy = st.leaves
  local drop = leafy and 5 or 0 -- the branch runs through the lower half of the leaves
  for x = x0 - 2, x1 + 2 do
    local wx = job.wx + x
    local edge = min(x - x0 + 2, x1 + 2 - x)
    local thick = 5 + noise(wx * 0.09, r * 3.3) * 4
    if edge < 5 then thick = thick * (0.55 + edge * 0.09) end
    for k = edge < 2 and 1 or 0, floor(thick) do
      local l = 1 + k / thick * 3.4 + (noise(wx * 0.11, k * 0.7, r) - 0.5) * 2.4
      if edge < 2 then l = 2 end
      cv:px(x, y + drop + k, (st.bark or WOODR)[clamp(floor(l + 0.5), 1, 5)])
    end
  end
  if not leafy then return end
  local function ok(_, py) return py >= y end
  local kind = st.leaves[1 + floor(hash(floor(job.wx / TS) + c0, floor(job.wy / TS) + r) * 2)] -- the third kind is too dark to make out
  local count = floor((x1 - x0) / 8 + 0.5)
  for part = 0, 1 do for k = part, count, 2 do -- every other clump lies in front
    local s = floor(job.wx / TS) + c0 * 5 + k * 3 + r * 11
    local last = k == 0 or k == count
    local size = last and 6 + hash(s, 41) * 1.5 or 7.5 + hash(s, 41) * 3.5
    clump(cv, x0 + 2 + (x1 - x0 - 4) * k / count, y + 4 + hash(s, 42) * 3, size, kind, part == 0 and 0.4 or -0.9, s, ok)
  end end
  for x = x0 - 2, x1 + 2 do
    local wx = job.wx + x
    if cv:solid(x, y + 2) then -- the top leaves, lit, with a tip standing up here and there
      cv:px(x, y, kind[hash(wx, r) > 0.25 and 1 or 2])
      if hash(wx, r + 1) > 0.4 then cv:px(x, y + 1, kind[hash(wx, r + 2) > 0.5 and 1 or 2]) end
      if hash(wx, r + 3) > 0.9 then
        local lean = hash(wx, r + 4) > 0.5 and 1 or -1
        cv:px(x, y - 1, kind[1]) cv:px(x + lean, y - 1, kind[2]) cv:px(x + lean, y - 2, kind[1])
      end
    end
  end
  for x = x0 + 3, x1 - 3 do -- single leaves hanging from the underside
    local wx = job.wx + x
    if wx % 6 == 0 and hash(wx, r + 6) > 0.4 then
      local yy = y + 20
      while yy > y and not cv:solid(x, yy) do yy = yy - 1 end
      for q = 1, 3 do for w = 0, q < 3 and 1 or 0 do cv:px(x + w, yy + q, kind[w == 0 and 3 or 5]) end end
    end
  end
end

-- emberthorn: a dark brown bramble with pale hooked thorns, growing out of the wood: its canes start inside the ground
-- and its outline is only drawn against the air (see Terrain.paint), so it is part of the terrain, not set on it. The
-- pale hooks are what make it read as a danger. Nothing about it moves.
-- b: a bramble from Thorns.find; it is painted in its own frame (u along its ground, v out from it), so the same
-- bramble grows up from the floor, down from a ceiling or sideways out of a wall, and taller the more cells it has
local function paintThorns(cv, b, job)
  local cane, hook = ramp("#7a5240 #5a3a2d #3f2820 #2a1a16"), ramp("#efe3c8 #c9b493 #94806a")
  local P, L = Thorns.frame(b), b.len * TS - 1
  local seed = (b.ch == "^" or b.ch == "v") and job.wx + b.c * TS + (b.ch == "v" and 500 or 0) or job.wy + b.r * TS + (b.ch == ">" and 900 or 1300)
  -- a taller bramble grows half again as high a base per cell, and longer spikes
  local tall, hooks = 1 + 0.5 * (b.n - 1), 7 + 10 * (b.n - 1)
  for k = 3, 1, -1 do
    local function at(u) local e = min(1, u / 8, (L - u) / 8)
      return (1.5 + k * 1.2 + (3 + k * 1.4) * abs(sin((seed + u) * (0.07 + k * 0.017) + k * 2))) * max(0.3, e) * tall end
    for u = 0, L do
      local x, y = P(u + 0.5, at(u) - 0.5)
      cv:ball(x, y, 1.9, 1.8, cane, 0)
      -- the canes run down into the wood like roots, far enough to reach it where its edge dips below the cell's;
      -- Terrain.paint fades them out inside it
      if (k == 3 and u % 5 == 2) or (k == 1 and u % 2 == 0) then
        for v = -6, at(u) - 1, 1.5 do x, y = P(u + 0.5 + sin(v + u) * 0.8, v) cv:ball(x, y, 1.2, 1.2, cane, 0) end
      end
    end
    for u = 3 + k * 2, L - 3, 9 do
      local vv, lean = at(u), (floor((seed + u) / 9) + k) % 2 == 0 and 0.35 or -0.35
      for q = 1, hooks do
        local x, y = P(u + lean * q, vv + q)
        cv:px(x, y, hook[q > hooks - 3 and 1 or q > hooks - 5 and 2 or 3])
        if q < hooks - 3 then x, y = P(u + lean * q + 1, vv + q) cv:px(x, y, hook[3]) end
      end
    end
  end
end

local DEADWOOD = ramp("#c2b39a #9a8a74 #6f6253 #4a4139")
Props["i"] = function(cv, x, y, s, _, root) -- a dead bough for a fly to sit on, bare but for a leaf or two, level at its end
  local tx, ty = x, y - 5 -- where the fly's feet go
  local rx, ry = x + root[1], y + root[2]
  local side = root[1] ~= 0 and (root[1] > 0 and 1 or -1) or (s % 2 == 0 and 1 or -1)
  local function twig(x0, y0, dx, dy) cv:stroke(function(t) return x0 + dx * t, y0 + dy * t - 2 * sin(t * 3.14) end, 1.3, 0.6, DEADWOOD, 24) end
  if root[1] == 0 then -- a snag standing on the ground
    local h = ry - ty
    rx = x + side * 5
    cv:stroke(function(t) return rx + (tx + side * 3 - rx) * t + sin(t * 5 + s) * 1.5, ry - h * t end, 3.4, 1.7, DEADWOOD, 90)
    for k = -1, 1, 2 do cv:stroke(function(t) return rx + k * 6 * t, ry - 4 * (1 - t) end, 1.8, 0.8, DEADWOOD, 14) end
    twig(rx + side, ry - h * 0.5, side * 9, -8)
    if h > 34 then twig(rx, ry - h * 0.3, -side * 8, -6) end
  else -- growing out of a wall
    cv:stroke(function(t) return rx + (tx + side * 6 - rx) * t, ry + (ty - ry) * sin(t * 1.57) end, 3.2, 1.7, DEADWOOD, 90)
    twig((rx + tx) / 2, (ry + ty) / 2 - 2, -side * 6, -9)
  end
  cv:stroke(function(t) return tx + side * (7 - 18 * t), ty + 1 + sin(t * 3.14) * 0.6 end, 1.7, 1.1, DEADWOOD, 40)
  twig(tx + side * 6, ty, side * 6, -7)
  cv:ball(tx + side * 12, ty - 8, 2, 1.3, GREEN) cv:ball(tx - side * 11, ty + 3, 1.3, 2, GREEN)
end
local function outline(cv)
  local edge = {}
  for y = 0, H - 1 do for x = 0, W - 1 do
    if not cv:solid(x, y) and (cv:solid(x - 1, y) or cv:solid(x + 1, y) or cv:solid(x, y - 1) or cv:solid(x, y + 1)) then edge[#edge + 1] = y * W + x end
  end end
  for _, i in ipairs(edge) do cv:px(i % W, floor(i / W), OUT) end
end

Props["X"] = function(cv, x, y) -- the way down, open: steps of root going into the dark
  for yy = -44, 0 do for xx = -15, 15 do
    local u = xx / 15
    if yy > -44 + 17 * (1 - sqrt(max(0, 1 - u * u))) then cv:px(x + xx, y + yy, yy > -14 and floor(yy / 4) % 2 == 0 and abs(xx) < 14 + yy * 0.4 and WOODR[5] or OUT) end
  end end
  for k = 0, 1 do cv:stroke(function(t) local a = 3.14 * t return x - cos(a) * (16 + k), y - 45 * min(1, sin(a) * 1.25) - k end, 3, 3, WOODR, 110) end
  for _, d in ipairs({ -1, 1 }) do cv:stroke(function(t) return x + d * (15 + t * 9), y - 12 + t * 11 end, 3, 1.5, WOODR, 20) end
end
Props["J"] = function(cv, x, y) -- the door of somebody who can wait: round, planked, and tied shut across the middle
  local R, cy = 30, y - 29
  for yy = -R, R - 1 do for xx = -R, R do
    local d = sqrt(xx * xx + yy * yy)
    if d < R and cy + yy < y then
      local plank = floor((xx + 40) / 8)
      local seam = (xx + 40) % 8 == 0
      local l = 2.6 + hash(plank, 3) * 1.1 + noise(xx * 0.5, yy * 0.06, 4) * 1.6 + (d / R) ^ 4 * 1.5 + (yy + R) / R * 0.4
      cv:px(x + xx, cy + yy, seam and OUT or WOODR[clamp(floor(l + 0.5), 1, 5)])
    end
  end end
  for k = 0, 2 do cv:stroke(function(t) local a = 3.14 * (0.9 - 1.0 + t * 1.2) return x - cos(a) * (R + k), min(y - 1, cy - sin(a) * (R + k)) end, 3.2, 3.2, WOODR, 150) end
  for _, q in ipairs({ { -18, 14 }, { 12, -17 }, { -5, -2 }, { 4, 6 } }) do -- reeds wound right round it
    for k = 0, 1 do cv:stroke(function(t) return x - R + 2 * R * t, cy + q[1] + (q[2] - q[1]) * t + k * 2 end, 1.6, 1.6, SILK, 90) end
  end
  for _, q in ipairs({ { -7, -4 }, { 7, -4 }, { -5, 6 }, { 5, 6 } }) do
    cv:stroke(function(t) local a = t * 6.3 return x + q[1] * 0.6 + cos(a) * 5, cy + q[2] * 0.6 + sin(a) * 4 end, 2, 2, SILK, 40)
  end
end
Props["x"] = Props["X"] -- the same, behind the frog: where it came from
Props["|"] = function(cv, x, y, s) -- a curtain of threads, drawn shut
  for k = -8, 7 do for q = 0, TS - 1 do
    local thick = hash(floor(x) + k, 3)
    if thick > 0.42 then cv:px(x + k + (sin((y - q) * 0.1 + (x + k) * 1.7) > 0.4 and 1 or 0), y - 1 - q, SILK[thick > 0.85 and 1 or thick > 0.62 and 2 or 3]) end
  end end
end

local HANGING = { L = true, c = true }
local SOFT = { g = true, f = true } -- no dark outline

local function paintThings(cv, job, st, front)
  local function cell(c, r) return job.rows[r + EDGE + 1]:sub(c + EDGE + 1, c + EDGE + 1) end
  -- where a dead bough grows from, against the bottom of its cell: the ground below it, else a wall beside it
  local function boughRoot(c, r)
    for k = 1, EDGE do if r + k < 20 + EDGE and cell(c, r + k) == "#" then return { 0, (k - 1) * TS + 1 } end end
    for k = 1, EDGE do for _, d in ipairs({ -1, 1 }) do
      if c + d * k >= -EDGE and c + d * k < 30 + EDGE and cell(c + d * k, r) == "#" then return { d * (k * TS - 6), 4 } end
    end end
    return { 0, TS }
  end
  local function run(ch, r, f)
    local c = -EDGE
    while c < 30 + EDGE do
      if cell(c, r) == ch then local c0 = c while c + 1 < 30 + EDGE and cell(c + 1, r) == ch do c = c + 1 end f(c0, c) end
      c = c + 1
    end
  end
  for r = 0, 19 do
    run("=", r, function(a, b) paintShelf(cv, a, b, r, job, st) end)
    for c = -1, 30 do -- things on the next pane's edge lean in here too
      local ch = cell(c, r)
      if Props[ch] and ch ~= "L" then -- lanterns swing, so the game draws them (libs/lantern.lua)
        local top = 0
        if HANGING[ch] then
          local q = r - 1
          while q > -EDGE and cell(c, q) ~= "#" do q = q - 1 end
          top = (q + 1) * TS - 4
        elseif ch == "i" then top = boughRoot(c, r)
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

local BACKS = { canopy = paintCanopy, boughs = paintBoughs, trunk = paintTrunk, willows = paintWillows, heart = paintTrunk }
local BLEND = 160 -- art pixels over which one kind of place fades into the next

-- Where kinds of place meet, the ground and the background fade from one style into the other. How much of each a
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
-- moons, around = the panes around: { place, x, y }, tallies }
function Terrain.paint(job)
  local st = STYLE[job.place]
  local back, front, things = newCanvas(), newCanvas(), newCanvas()
  BACKS[job.place](back, job)
  if job.tallies then paintTallies(back) end
  local shape = buildShape(job)
  paintGround(front, job, shape, st)
  local kinds, backs, fronts = {}, {}, {}
  for _, q in ipairs(job.around) do
    if q.place ~= job.place then
      if not kinds[q.place] then
        local other, b, f = setmetatable({ place = q.place }, { __index = job }), newCanvas(), newCanvas()
        BACKS[q.place](b, other)
        paintGround(f, other, shape, STYLE[q.place])
        kinds[q.place] = {}
        backs[#backs + 1] = { canvas = b, panes = kinds[q.place] }
        fronts[#fronts + 1] = { canvas = f, panes = kinds[q.place] }
      end
      table.insert(kinds[q.place], q)
    end
  end
  if #backs > 0 then blendStyles(back, backs) blendStyles(front, fronts) end
  if job.place == "willows" then trail(front, job, shape, st) end
  paintThings(things, job, st, front)
  outline(things)
  for i = 0, W * H - 1 do
    if things.p[i * 4 + 3] > 0 then ffi.copy(front.p + i * 4, things.p + i * 4, 4) end
  end
  -- thorns last, over the ground they grow from. Inside the ground they thin out over a few pixels (dithered), so the
  -- canes come out of the wood; their dark outline is drawn only where it meets the air
  local thorns, outX, outY, out = newCanvas(), {}, {}, nil
  thorns.px = function(self, x, y, c, a) -- remembers which way each pixel's bramble grows
    Canvas.px(self, x, y, c, a)
    x, y = floor(x), floor(y)
    if x >= 0 and y >= 0 and x < W and y < H then outX[y * W + x], outY[y * W + x] = out[1], out[2] end
  end
  local function at(c, r) local row = job.rows[r + EDGE + 1] return row and row:sub(c + EDGE + 1, c + EDGE + 1) end
  for _, b in ipairs(Thorns.find(at, -EDGE, 30 + EDGE - 1, -EDGE, 20 + EDGE - 1)) do
    local d = Thorns.DIR[b.ch]
    out = { -d[1], -d[2] }
    paintThorns(thorns, b, job)
  end
  local cane = {}
  for i = 0, W * H - 1 do cane[i] = thorns.p[i * 4 + 3] > 0 end
  outline(thorns)
  local BAYER = { 0, 8, 2, 10, 12, 4, 14, 6, 3, 11, 1, 9, 15, 7, 13, 5 }
  for i = 0, W * H - 1 do
    if thorns.p[i * 4 + 3] > 0 then
      local show = front.p[i * 4 + 3] == 0
      if cane[i] and not show then -- in the ground: how deep, toward the air the bramble grows into
        local x, y, depth = i % W, floor(i / W), 7
        for k = 1, 6 do if not front:solid(x + outX[i] * k, y + outY[i] * k) then depth = k break end end
        show = (1 - (depth - 1) / 4) * 16 > BAYER[y % 4 * 4 + x % 4 + 1] + 0.5
      end
      if show then ffi.copy(front.p + i * 4, thorns.p + i * 4, 4) end
    end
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

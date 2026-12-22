-- Only the old Tiled maps use this; the levels are painted (libs/terrain.lua, libs/decor.lua).
-- Generates sprites/tiles/tileset.png: 128x128 px, 8x8 tiles of 16x16 px, a dim swamp forest.
-- Run from the repository root:   love tools/tilesetGen
--
-- Tile layout (index = gid - 1, row-major, 8 per row):
--    0-15  ground autotile (mud with a moss top), index = N + E + S + W where a set bit means
--          the neighbour on that side is also ground (N=1, E=2, S=4, W=8)
--   16-31  background bank autotile (dark overgrown mounds), same bitmask, index = 16 + mask
--   32-35  backdrop: plain, distant leaves, far trunk, mist
--   36-39  tree trunk: plain, hollow, mossy with shelf fungus, roots at the base
--   40-43  hanging moss on backdrop: top, middle, middle with clumps, end
--   44     canopy foliage (fill), 45 canopy lower edge
--   46     hanging lantern (light source), 47 fireflies (light source)
--   48-55  decorations (transparent): torch (light source), reeds and cattails,
--          glowing mushrooms (light source), orange mushrooms, fern, swamp flowers,
--          tall grass, berry shrub
--   56-58  one-way log platform: left, middle, right
--   59     thorns
--   60     stump
--   61     signpost
--   62     torch stake (put under a torch to make it taller)
--   63     mossy rocks
-- The game reads light sources from tiles 46, 47, 48 and 50 (see libs/lighting.lua).

local bit = require("bit")

local T, COLS = 16, 8
local img

local function hex(s)
  return tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255
end

local P = {
  mud = "#3a3024", mudDark = "#2a231b", mudLight = "#4b3e2d", mudEdge = "#16120d",
  root = "#5b4630", rootLight = "#76603f",
  stone = "#5d5a4e", stoneLight = "#7a7666", stoneDark = "#3e3c34",
  moss = "#3b6a55", mossLight = "#58906f", mossDark = "#2a4f42", mossDeep = "#1d3a32",
  bank = "#1b2529", bankDark = "#141d21", bankLight = "#233137", bankTop = "#2f4a4b", bankEdge = "#0b1114",
  sky = "#111a1d", skyDark = "#0d1517", skyLight = "#152125", mist = "#1c2a2f", mistLight = "#22333a",
  farTrunk = "#0b1214", farTrunkLight = "#101a1c", farLeaf = "#16262a",
  bark = "#3a2e26", barkDark = "#271f1a", barkLight = "#4f3f31", barkEdge = "#15110e",
  leaf = "#22403f", leafDark = "#172e30", leafLight = "#335d58", leafEdge = "#0f1c1f",
  hangMoss = "#5b7c73", hangMossDark = "#3f5952",
  flame = "#ffb347", flameCore = "#fff1b0", flameRed = "#e8602c",
  glass = "#ffcf6e", iron = "#2e2c2a", ironLight = "#55504a",
  glowCyan = "#8ff6ec", glowCyanDark = "#2fa8b0", capBlue = "#2c6f86",
  firefly = "#e8ff8a", fireflyDim = "#a8c85a",
  reed = "#6d8070", reedDark = "#4c5c52", cattail = "#5a3a22", cattailLight = "#7a5230",
  shroom = "#c4703a", shroomLight = "#e0904e", stem = "#d0c4a8", stemDark = "#9c9078",
  fern = "#3d7262", fernLight = "#5a9580", fernDark = "#2b5248",
  wood = "#6b4a2e", woodLight = "#8a6440", woodDark = "#432c1a", woodRing = "#a07a4e",
  thorn = "#5e2a3c", thornLight = "#9a4c64", thornTip = "#f0d6de", thornDark = "#3a1826",
  berry = "#b03a5a", berryLight = "#d8607a", bulb = "#c8d8a0", bulbDark = "#8aa070",
}

---------------------------------------------------------------- tile-local pixel helpers

local function origin(t)
  return (t % COLS) * T, math.floor(t / COLS) * T
end

local function px(t, x, y, c)
  if x < 0 or y < 0 or x >= T or y >= T then return end
  local ox, oy = origin(t)
  local r, g, b = hex(c)
  img:setPixel(ox + x, oy + y, r, g, b, 1)
end

local function clear(t, x, y)
  if x < 0 or y < 0 or x >= T or y >= T then return end
  local ox, oy = origin(t)
  img:setPixel(ox + x, oy + y, 0, 0, 0, 0)
end

local function rect(t, x, y, w, h, c)
  for j = y, y + h - 1 do
    for i = x, x + w - 1 do px(t, i, j, c) end
  end
end

-- deterministic per-pixel noise in [0, 1)
local function noise(x, y, seed)
  local h = bit.bxor(x * 374761393, y * 668265263, seed * 1442695041)
  h = bit.bxor(h, bit.rshift(h, 13))
  h = bit.tobit(h * 1274126177)
  h = bit.bxor(h, bit.rshift(h, 16))
  return bit.band(h, 0xffff) / 0x10000
end

local N, E, S, W = 1, 2, 4, 8
local function has(m, b) return bit.band(m, b) ~= 0 end

local function roundCorners(t, m, edgeColor)
  if not has(m, N) and not has(m, W) then clear(t, 0, 0) clear(t, 1, 0) clear(t, 0, 1) end
  if not has(m, N) and not has(m, E) then clear(t, 15, 0) clear(t, 14, 0) clear(t, 15, 1) end
  if not has(m, S) and not has(m, W) then
    clear(t, 0, 15) clear(t, 1, 15) clear(t, 0, 14) px(t, 1, 14, edgeColor)
  end
  if not has(m, S) and not has(m, E) then
    clear(t, 15, 15) clear(t, 14, 15) clear(t, 15, 14) px(t, 14, 14, edgeColor)
  end
end

---------------------------------------------------------------- ground: mud with a moss top

-- moss depth per column, shared by every tile so edges line up
local mossDepth = { 3, 4, 4, 3, 2, 3, 4, 5, 4, 3, 3, 4, 3, 2, 3, 3 }

local function stone(t, x, y)
  rect(t, x, y, 3, 2, P.stone)
  px(t, x, y, P.stoneLight)
  px(t, x + 2, y + 1, P.stoneDark)
end

local function drawGround(t, m)
  for y = 0, 15 do
    for x = 0, 15 do
      local v = noise(x, y, 11)
      local c = P.mud
      if v < 0.18 then c = P.mudDark elseif v > 0.9 then c = P.mudLight end
      px(t, x, y, c)
    end
  end
  -- buried roots and stones
  for x = 3, 9 do px(t, x, 9 + math.floor(x / 4), P.root) end
  px(t, 4, 9, P.rootLight)
  for y = 11, 14 do px(t, 12, y, P.root) end
  px(t, 11, 11, P.root)
  stone(t, 9, 5)
  stone(t, 2, 13)

  local topOpen = not has(m, N)
  if topOpen then
    for x = 0, 15 do
      local d = mossDepth[x + 1]
      for y = 0, d - 1 do
        local c = P.moss
        if y == 0 then c = noise(x, 0, 5) > 0.45 and P.mossLight or P.moss
        elseif noise(x, y, 7) > 0.8 then c = P.mossLight end
        px(t, x, y, c)
      end
      px(t, x, d, P.mossDark)
      px(t, x, d + 1, P.mossDeep)
    end
    -- moss drips over the dirt
    for _, x in ipairs({ 2, 7, 13 }) do
      local d = mossDepth[x + 1]
      px(t, x, d + 2, P.mossDark)
      if x == 7 then px(t, x, d + 3, P.mossDark) end
    end
  end
  local function sideColor(x, y)
    if topOpen and y <= mossDepth[x + 1] then return P.mossDark end
    return P.mudEdge
  end
  if not has(m, W) then
    for y = 0, 15 do px(t, 0, y, sideColor(0, y)) end
    for y = 0, 15 do if not (topOpen and y <= mossDepth[2]) then px(t, 1, y, P.mudDark) end end
    if topOpen then for y = mossDepth[1] + 1, mossDepth[1] + 4 do px(t, 1, y, P.mossDark) end end
  end
  if not has(m, E) then
    for y = 0, 15 do px(t, 15, y, sideColor(15, y)) end
    for y = 0, 15 do if not (topOpen and y <= mossDepth[15]) then px(t, 14, y, P.mudDark) end end
    if topOpen then for y = mossDepth[16] + 1, mossDepth[16] + 3 do px(t, 14, y, P.mossDark) end end
  end
  if not has(m, S) then
    for x = 0, 15 do px(t, x, 15, P.mudEdge) px(t, x, 14, P.mudDark) end
    -- dangling root hairs
    px(t, 5, 13, P.root) px(t, 10, 13, P.root)
  end
  roundCorners(t, m, P.mudEdge)
end

---------------------------------------------------------------- background banks

local function drawBank(t, m)
  for y = 0, 15 do
    for x = 0, 15 do
      local v = noise(math.floor(x / 2), math.floor(y / 2), 23)
      local c = P.bank
      if v < 0.25 then c = P.bankDark elseif v > 0.82 then c = P.bankLight end
      px(t, x, y, c)
    end
  end
  -- leaf shapes in the mass
  for _, p in ipairs({ { 3, 5 }, { 10, 3 }, { 7, 11 }, { 13, 9 } }) do
    px(t, p[1], p[2], P.bankLight) px(t, p[1] + 1, p[2], P.bankLight) px(t, p[1] + 1, p[2] - 1, P.bankTop)
  end
  if not has(m, N) then
    for x = 0, 15 do
      local h = 1 + math.floor(noise(x, 3, 29) * 2.2)
      for y = 0, h do px(t, x, y, y == 0 and P.bankTop or P.bankLight) end
      -- ragged leafy silhouette
      if noise(x, 0, 31) > 0.6 then clear(t, x, 0) end
    end
  end
  if not has(m, W) then
    for y = 0, 15 do px(t, 0, y, P.bankEdge) end
  end
  if not has(m, E) then
    for y = 0, 15 do px(t, 15, y, P.bankEdge) px(t, 14, y, P.bankDark) end
  end
  if not has(m, S) then
    for x = 0, 15 do px(t, x, 15, P.bankEdge) end
  end
  roundCorners(t, m, P.bankEdge)
end

---------------------------------------------------------------- backdrop and trees

local function drawSky(t, seed)
  for y = 0, 15 do
    for x = 0, 15 do
      local v = noise(x, y, seed)
      local c = P.sky
      if v < 0.12 then c = P.skyDark elseif v > 0.94 then c = P.skyLight end
      px(t, x, y, c)
    end
  end
end

local function drawBark(t, x0, x1, seed)
  for y = 0, 15 do
    for x = x0, x1 do
      local v = noise(x, math.floor(y / 3), seed)
      local c = P.bark
      if v < 0.3 then c = P.barkDark elseif v > 0.85 then c = P.barkLight end
      px(t, x, y, c)
    end
    px(t, x0, y, P.barkEdge)
    px(t, x0 + 1, y, P.barkLight)
    px(t, x1, y, P.barkEdge)
    px(t, x1 - 1, y, P.barkDark)
  end
  -- vertical grooves
  for y = 0, 15 do
    if (y + 3) % 7 ~= 0 then px(t, x0 + 4, y, P.barkDark) end
    if (y + 1) % 5 ~= 0 then px(t, x0 + 8, y, P.barkDark) end
  end
end

local function hangStrand(t, x, y0, y1, wave)
  for y = y0, y1 do
    local dx = math.floor(math.sin((y + wave) * 0.6) + 0.5)
    px(t, x + dx, y, (y % 3 == 0) and P.hangMossDark or P.hangMoss)
  end
end

local function leafClump(t, cx, cy, r, base, light)
  for y = cy - r, cy + r do
    for x = cx - r, cx + r do
      local d = (x - cx) ^ 2 + (y - cy) ^ 2
      if d <= r * r then
        local c = base
        if (y - cy) < 0 and (x - cx) < 1 and d < (r - 1) ^ 2 then c = light end
        px(t, x % 16, y, c)
      end
    end
  end
end

---------------------------------------------------------------- decorations

local function blade(t, x, h, c, lean)
  for i = 0, h - 1 do
    px(t, x + math.floor((lean or 0) * i / h + 0.5), 15 - i, c)
  end
end

local function flameShape(t, cx, top)
  -- outer, mid, core
  local rows = {
    { 0, 0, P.flameRed }, { -1, 0, P.flameRed }, { -1, 1, P.flame }, { -2, 1, P.flame },
    { -2, 2, P.flame }, { -2, 2, P.flame },
  }
  for i, r in ipairs(rows) do
    for x = cx + r[1], cx + r[2] do px(t, x, top + i - 1, r[3]) end
  end
  px(t, cx, top + 2, P.flameCore) px(t, cx, top + 3, P.flameCore) px(t, cx - 1, top + 3, P.flameCore)
  px(t, cx, top + 4, P.flameCore) px(t, cx - 1, top + 4, P.flameCore)
  px(t, cx + 2, top + 1, P.flameRed)
end

local tiles = {}

for m = 0, 15 do
  tiles[m] = function(t) drawGround(t, m) end
  tiles[16 + m] = function(t) drawBank(t, m) end
end

tiles[32] = function(t) drawSky(t, 41) end
tiles[33] = function(t)
  drawSky(t, 42)
  for _, p in ipairs({ { 3, 4 }, { 11, 2 }, { 7, 10 }, { 13, 13 }, { 1, 12 } }) do
    px(t, p[1], p[2], P.farLeaf) px(t, p[1] + 1, p[2], P.farLeaf) px(t, p[1], p[2] + 1, P.farLeaf)
  end
end
tiles[34] = function(t)
  drawSky(t, 43)
  rect(t, 5, 0, 6, 16, P.farTrunk)
  for y = 0, 15 do px(t, 6, y, P.farTrunkLight) end
  px(t, 4, 6, P.farTrunk) px(t, 3, 5, P.farTrunk) px(t, 11, 11, P.farTrunk) px(t, 12, 10, P.farTrunk)
end
tiles[35] = function(t)
  drawSky(t, 44)
  for x = 0, 15 do
    local y = 7 + math.floor(math.sin(x / 16 * 2 * math.pi) * 1.5 + 0.5)
    px(t, x, y, P.mist) px(t, x, y + 1, P.mistLight) px(t, x, y + 2, P.mist)
    if x % 3 ~= 0 then px(t, x, y - 1, P.mist) px(t, x, y + 3, P.mist) end
  end
end

tiles[36] = function(t) drawSky(t, 45) drawBark(t, 2, 13, 51) end
tiles[37] = function(t)
  drawSky(t, 46) drawBark(t, 2, 13, 52)
  -- hollow
  rect(t, 6, 5, 4, 6, P.barkEdge)
  rect(t, 5, 6, 6, 4, P.barkEdge)
  rect(t, 6, 6, 4, 4, "#0a0807")
  for x = 6, 9 do px(t, x, 4, P.barkLight) end
  px(t, 5, 5, P.barkLight) px(t, 10, 5, P.barkDark)
end
tiles[38] = function(t)
  drawSky(t, 47) drawBark(t, 2, 13, 53)
  -- moss patches
  for _, p in ipairs({ { 3, 2 }, { 4, 3 }, { 3, 3 }, { 5, 9 }, { 4, 10 }, { 3, 10 }, { 3, 11 } }) do
    px(t, p[1], p[2], P.mossDark)
  end
  px(t, 4, 2, P.moss)
  -- shelf fungus
  rect(t, 10, 6, 5, 2, P.shroom)
  rect(t, 11, 5, 3, 1, P.shroomLight)
  rect(t, 10, 8, 4, 1, P.woodDark)
  rect(t, 11, 11, 4, 1, P.shroom)
  rect(t, 12, 10, 2, 1, P.shroomLight)
end
tiles[39] = function(t)
  drawSky(t, 48) drawBark(t, 2, 13, 54)
  -- roots flaring to the edges
  for i = 0, 5 do
    px(t, 1 - math.floor(i / 3), 10 + i, P.bark) px(t, 2 - math.floor(i / 3), 10 + i, P.barkDark)
    px(t, 14 + math.floor(i / 3), 10 + i, P.bark) px(t, 13 + math.floor(i / 3), 10 + i, P.barkDark)
  end
  rect(t, 0, 14, 16, 2, P.barkDark)
  for x = 0, 15, 3 do px(t, x, 14, P.barkLight) end
end

tiles[40] = function(t)
  drawSky(t, 61)
  rect(t, 2, 0, 12, 2, P.hangMossDark)
  rect(t, 3, 0, 10, 1, P.hangMoss)
  hangStrand(t, 4, 2, 15, 0) hangStrand(t, 8, 2, 15, 3) hangStrand(t, 11, 2, 12, 5)
end
tiles[41] = function(t)
  drawSky(t, 62)
  hangStrand(t, 4, 0, 15, 0) hangStrand(t, 8, 0, 15, 3) hangStrand(t, 11, 0, 15, 5)
end
tiles[42] = function(t)
  drawSky(t, 63)
  hangStrand(t, 4, 0, 15, 0) hangStrand(t, 8, 0, 15, 3) hangStrand(t, 11, 0, 15, 5)
  for _, p in ipairs({ { 4, 5 }, { 8, 10 }, { 11, 3 } }) do
    rect(t, p[1] - 1, p[2], 3, 3, P.hangMoss)
    px(t, p[1], p[2] + 3, P.hangMossDark) px(t, p[1] - 1, p[2], P.hangMossDark)
  end
end
tiles[43] = function(t)
  drawSky(t, 64)
  hangStrand(t, 4, 0, 9, 0) hangStrand(t, 8, 0, 13, 3) hangStrand(t, 11, 0, 6, 5)
end

tiles[44] = function(t)
  rect(t, 0, 0, 16, 16, P.leafDark)
  for _, c in ipairs({ { 3, 3, 3 }, { 11, 2, 3 }, { 7, 8, 3 }, { 14, 10, 3 }, { 2, 12, 3 }, { 9, 14, 2 } }) do
    leafClump(t, c[1], c[2], c[3], P.leaf, P.leafLight)
  end
end
tiles[45] = function(t)
  drawSky(t, 65)
  rect(t, 0, 0, 16, 6, P.leafDark)
  for _, c in ipairs({ { 2, 4, 3 }, { 8, 5, 3 }, { 14, 3, 3 }, { 11, 8, 2 }, { 5, 8, 2 } }) do
    leafClump(t, c[1], c[2], c[3], P.leaf, P.leafLight)
  end
  -- drooping leaves
  for _, x in ipairs({ 1, 7, 13 }) do
    px(t, x, 10, P.leaf) px(t, x, 11, P.leafEdge)
  end
end
tiles[46] = function(t)
  drawSky(t, 66)
  for y = 0, 5 do px(t, 8, y, P.ironLight) end
  rect(t, 6, 6, 5, 1, P.iron)
  rect(t, 5, 7, 7, 6, P.iron)
  rect(t, 6, 8, 5, 4, P.glass)
  rect(t, 7, 9, 3, 2, P.flameCore)
  px(t, 8, 8, P.flame)
  rect(t, 6, 13, 5, 1, P.iron)
  px(t, 8, 14, P.ironLight)
end
tiles[47] = function(t)
  drawSky(t, 67)
  for _, p in ipairs({ { 4, 5 }, { 11, 3 }, { 9, 11 } }) do
    px(t, p[1], p[2], P.firefly)
    px(t, p[1] + 1, p[2], P.fireflyDim) px(t, p[1], p[2] + 1, P.fireflyDim)
  end
end

tiles[48] = function(t)
  -- stake
  rect(t, 7, 7, 2, 9, P.wood)
  for y = 7, 15 do px(t, 8, y, P.woodDark) end
  -- wrapped head
  rect(t, 6, 6, 4, 2, P.woodDark)
  rect(t, 6, 6, 4, 1, P.woodLight)
  flameShape(t, 8, 0)
end
tiles[49] = function(t)
  blade(t, 3, 11, P.reedDark, -1) blade(t, 5, 14, P.reed, 0) blade(t, 9, 12, P.reed, 1)
  blade(t, 11, 9, P.reedDark, 1) blade(t, 13, 13, P.reed, 2)
  -- cattails
  rect(t, 5, 2, 2, 4, P.cattail) px(t, 5, 2, P.cattailLight) px(t, 5, 1, P.reedDark)
  rect(t, 13, 4, 2, 4, P.cattail) px(t, 13, 4, P.cattailLight) px(t, 14, 3, P.reedDark)
end
tiles[50] = function(t)
  local function shroom(x, h, w)
    rect(t, x, 16 - h, 1, h, P.stem)
    local top = 16 - h - 2
    rect(t, x - w, top, 2 * w + 1, 2, P.glowCyan)
    rect(t, x - w + 1, top - 1, 2 * w - 1, 1, P.glowCyan)
    rect(t, x - w, top + 1, 2 * w + 1, 1, P.glowCyanDark)
    px(t, x - 1, top, "#ffffff")
  end
  shroom(4, 4, 2) shroom(9, 7, 2) shroom(13, 3, 1)
end
tiles[51] = function(t)
  rect(t, 5, 10, 2, 6, P.stem) px(t, 6, 10, P.stemDark)
  rect(t, 2, 8, 8, 2, P.shroom) rect(t, 3, 7, 6, 1, P.shroomLight) rect(t, 2, 10, 8, 1, P.woodDark)
  rect(t, 11, 12, 1, 4, P.stem)
  rect(t, 9, 11, 5, 1, P.shroom) rect(t, 10, 10, 3, 1, P.shroomLight)
end
tiles[52] = function(t)
  local function frond(x0, dir, h)
    for i = 0, h do
      local x = x0 + dir * math.floor(i * i / (h * 1.6))
      local y = 15 - h + i
      px(t, x, 15 - i + math.floor(i * i / (h * 2)), P.fern)
      if i % 2 == 0 and i > 1 then
        px(t, x + dir, 15 - i + math.floor(i * i / (h * 2)) , P.fernLight)
      end
      if y < 0 then break end
    end
  end
  frond(7, -1, 9) frond(8, 1, 10) frond(6, -1, 6) frond(9, 1, 7)
  blade(t, 7, 4, P.fernDark) blade(t, 8, 5, P.fernDark)
end
tiles[53] = function(t)
  for _, f in ipairs({ { 3, 7 }, { 7, 10 }, { 11, 6 }, { 14, 8 } }) do
    blade(t, f[1], f[2], P.fernDark)
    local y = 15 - f[2]
    px(t, f[1], y, P.bulb) px(t, f[1] - 1, y + 1, P.bulb) px(t, f[1] + 1, y + 1, P.bulbDark)
    px(t, f[1], y + 1, P.bulb)
  end
end
tiles[54] = function(t)
  for x = 1, 14 do
    local h = 3 + math.floor(noise(x, 0, 71) * 8)
    blade(t, x, h, x % 3 == 0 and P.mossDark or (x % 3 == 1 and P.moss or P.reedDark), (x % 2 == 0) and 1 or -1)
  end
end
tiles[55] = function(t)
  for y = 6, 15 do
    for x = 1, 14 do
      local d = math.sqrt(((x - 7.5) / 7) ^ 2 + ((y - 15) / 9) ^ 2)
      if d < 1 then
        local c = P.leaf
        if y < 9 or noise(x, y, 81) > 0.8 then c = P.leafLight end
        if y > 13 or noise(x, y, 83) < 0.15 then c = P.leafDark end
        px(t, x, y, c)
      end
    end
  end
  for _, p in ipairs({ { 4, 10 }, { 9, 9 }, { 11, 12 }, { 6, 13 } }) do
    px(t, p[1], p[2], P.berry) px(t, p[1], p[2] - 1, P.berryLight)
  end
end

local function log(t, x0, x1)
  rect(t, x0, 1, x1 - x0 + 1, 1, P.woodLight)
  rect(t, x0, 2, x1 - x0 + 1, 3, P.wood)
  rect(t, x0, 5, x1 - x0 + 1, 1, P.woodDark)
  for x = x0, x1 do
    if noise(x, 0, 91) > 0.7 then px(t, x, 3, P.woodDark) end
    if x % 6 == 2 then px(t, x, 1, P.mossLight) px(t, x + 1, 1, P.moss) end
  end
  rect(t, x0, 0, x1 - x0 + 1, 1, P.woodDark)
end
tiles[56] = function(t)
  log(t, 2, 15)
  -- cut end with rings
  rect(t, 0, 1, 3, 4, P.woodRing) px(t, 1, 2, P.woodDark) px(t, 1, 3, P.woodLight)
  px(t, 0, 0, P.woodDark) px(t, 0, 5, P.woodDark)
end
tiles[57] = function(t) log(t, 0, 15) end
tiles[58] = function(t)
  log(t, 0, 13)
  rect(t, 13, 1, 3, 4, P.woodRing) px(t, 14, 2, P.woodDark) px(t, 14, 3, P.woodLight)
  px(t, 15, 0, P.woodDark) px(t, 15, 5, P.woodDark)
end
tiles[59] = function(t)
  -- bramble: a twisted vine along the bottom with sharp spikes, pale tips so they read as dangerous
  for i = 0, 15 do
    local y = 13 + math.floor(math.sin(i * 0.8) * 0.8 + 0.5)
    px(t, i, y, P.thorn) px(t, i, y + 1, P.thornDark) px(t, i, 15, P.thornDark)
    if i % 2 == 0 then px(t, i, y - 1, P.thornLight) end
  end
  local spikes = { { 1, 7 }, { 5, 9 }, { 9, 6 }, { 13, 8 } }
  for _, sp in ipairs(spikes) do
    local x, top = sp[1], sp[2]
    for y = top, 13 do
      local half = math.floor((y - top) / 3)
      for dx = -half, half + 1 do px(t, x + dx, y, dx <= 0 and P.thornLight or P.thorn) end
    end
    px(t, x, top - 1, P.thornTip) px(t, x + 1, top, P.thornTip) px(t, x, top, P.thornTip)
  end
end
tiles[60] = function(t)
  rect(t, 2, 6, 12, 10, P.bark)
  for y = 6, 15 do px(t, 2, y, P.barkEdge) px(t, 13, y, P.barkEdge) px(t, 3, y, P.barkLight) end
  rect(t, 2, 4, 12, 3, P.woodRing)
  rect(t, 4, 5, 8, 1, P.wood) rect(t, 6, 5, 4, 1, P.woodLight)
  rect(t, 2, 4, 12, 1, P.woodLight)
  rect(t, 0, 14, 2, 2, P.bark) rect(t, 14, 14, 2, 2, P.bark)
  px(t, 5, 4, P.mossLight) px(t, 6, 4, P.moss)
end
tiles[61] = function(t)
  rect(t, 7, 8, 2, 8, P.woodDark)
  rect(t, 2, 2, 12, 7, P.wood)
  rect(t, 2, 2, 12, 1, P.woodLight)
  rect(t, 2, 8, 12, 1, P.woodDark)
  rect(t, 4, 4, 6, 1, P.woodDark)
  rect(t, 4, 6, 8, 1, P.woodDark)
  px(t, 3, 2, P.mossLight) px(t, 4, 2, P.moss)
end
tiles[62] = function(t)
  rect(t, 7, 0, 2, 16, P.wood)
  for y = 0, 15 do px(t, 8, y, P.woodDark) end
  px(t, 7, 5, P.woodLight) px(t, 7, 11, P.woodLight)
end
tiles[63] = function(t)
  rect(t, 2, 10, 7, 6, P.stone) rect(t, 3, 9, 5, 1, P.stone)
  rect(t, 3, 9, 4, 2, P.stoneLight) rect(t, 2, 15, 7, 1, P.stoneDark)
  rect(t, 9, 12, 5, 4, P.stoneDark) rect(t, 10, 11, 3, 1, P.stone)
  rect(t, 3, 8, 3, 1, P.moss) px(t, 4, 7, P.mossLight) rect(t, 10, 11, 2, 1, P.moss)
end

function love.load()
  img = love.image.newImageData(T * COLS, T * COLS)
  for i = 0, COLS * COLS - 1 do
    if tiles[i] then tiles[i](i) end
  end
  local out = "sprites/tiles/tileset.png"
  local f = assert(io.open(out, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString())
  f:close()
  print("wrote " .. out)
  love.event.quit()
end

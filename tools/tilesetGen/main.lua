-- Generates sprites/tiles/tileset.png: 128x128 px, 8x8 tiles of 16x16 px.
-- Run from the repository root:   love tools/tilesetGen
--
-- Tile layout (index = gid - 1, row-major, 8 per row):
--    0-15  ground autotile, index = N + E + S + W where a set bit means the
--          neighbour on that side is also ground (N=1, E=2, S=4, W=8)
--   16-31  background rock autotile, same bitmask, index = 16 + mask
--   32-34  brick wall variants (plain, speckled, cracked)
--   35     wall panel, left edge (stone trim on the left)
--   36     stone pillar
--   37     wall panel, right edge (stone trim on the right)
--   38     brick wall, mossy
--   39     brick wall, dark alcove
--   40-43  vine on brick: top, middle, middle with leaves, end
--   44-46  chain on brick: top, middle, end
--   47     lantern on brick
--   48-55  decorations (transparent): grass tuft, tall grass, flowers,
--          mushroom, pebbles, crystal, sprout, bush
--   56-58  one-way wooden platform: left, middle, right
--   59     spikes
--   60     crate
--   61     signpost
--   62-63  empty

local bit = require("bit")

local T, COLS = 16, 8
local img

local function hex(s)
  return tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255
end

local P = {
  dirt = "#5a3c2e", dirtDark = "#47302a", dirtLight = "#6c4836", dirtEdge = "#2b1d18",
  stone = "#857566", stoneLight = "#a89888", stoneDark = "#5e5047",
  grass = "#5fb34a", grassLight = "#97dd68", grassDark = "#3b7d39",
  rock = "#3d3a5e", rockDark = "#343153", rockLight = "#4a4670", rockEdge = "#1c1a33", rockTop = "#6a659a",
  mortar = "#14172b", brick = "#21264a", brickAlt = "#1f2445", brickLight = "#2a3059", brickDark = "#1b1f3d",
  pillar = "#2f3563", pillarLight = "#3d447c", pillarDark = "#20254c",
  vine = "#3f8a45", vineDark = "#2a5e31", leaf = "#5fb34a", leafLight = "#86cf5c",
  metal = "#7d8296", metalLight = "#b4b9c9", metalDark = "#4b4f60",
  wood = "#9a6a3e", woodLight = "#c08a52", woodDark = "#5e3d22",
  glow = "#ffd36b", glowLight = "#fff2b8", glowDim = "#c98f35",
  petalPink = "#e86f9a", petalBlue = "#7fb7ff", petalCenter = "#ffd866",
  capRed = "#c8453c", capLight = "#e0685c", stem = "#e8dcc8", stemDark = "#b8a88f",
  crystal = "#6fe3e0", crystalDark = "#3aa7c2", white = "#f4f6ff",
}

-- tile-local pixel helpers ----------------------------------------------------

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

-- grass depth per column, shared by every tile so grass edges line up
local grassDepth = { 3, 4, 3, 3, 4, 4, 3, 2, 3, 4, 3, 4, 4, 3, 3, 2 }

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

-- ground ----------------------------------------------------------------------

local function pebble(t, x, y)
  rect(t, x, y, 3, 2, P.stone)
  px(t, x, y, P.stoneLight)
  px(t, x + 2, y + 1, P.stoneDark)
end

local function drawGround(t, m)
  for y = 0, 15 do
    for x = 0, 15 do
      local v = noise(x, y, 11)
      local c = P.dirt
      if v < 0.14 then c = P.dirtDark elseif v > 0.9 then c = P.dirtLight end
      px(t, x, y, c)
    end
  end
  pebble(t, 2, 9)
  pebble(t, 10, 6)
  pebble(t, 8, 12)

  local topOpen = not has(m, N)
  if topOpen then
    for x = 0, 15 do
      local d = grassDepth[x + 1]
      for y = 0, d - 1 do
        px(t, x, y, (y == 0 and noise(x, 0, 5) > 0.55) and P.grassLight or P.grass)
      end
      px(t, x, d, P.grassDark)
      px(t, x, d + 1, P.dirtDark)
    end
  end
  local function sideColor(x, y)
    if topOpen and y <= grassDepth[x + 1] then return P.grassDark end
    return P.dirtEdge
  end
  if not has(m, W) then
    for y = 0, 15 do px(t, 0, y, sideColor(0, y)) end
    for y = 0, 15 do if not (topOpen and y <= grassDepth[2]) then px(t, 1, y, P.dirtDark) end end
  end
  if not has(m, E) then
    for y = 0, 15 do px(t, 15, y, sideColor(15, y)) end
    for y = 0, 15 do if not (topOpen and y <= grassDepth[15]) then px(t, 14, y, P.dirtDark) end end
  end
  if not has(m, S) then
    for x = 0, 15 do px(t, x, 15, P.dirtEdge) px(t, x, 14, P.dirtDark) end
  end
  roundCorners(t, m, P.dirtEdge)
end

-- background rock -------------------------------------------------------------

local function drawRock(t, m)
  for y = 0, 15 do
    for x = 0, 15 do
      local v = noise(math.floor(x / 2), math.floor(y / 2), 23)
      local c = P.rock
      if v < 0.22 then c = P.rockDark elseif v > 0.85 then c = P.rockLight end
      px(t, x, y, c)
    end
  end
  if not has(m, N) then
    for x = 0, 15 do px(t, x, 0, P.rockTop) px(t, x, 1, P.rockLight) end
  end
  if not has(m, W) then
    for y = 0, 15 do px(t, 0, y, P.rockEdge) end
    for y = has(m, N) and 0 or 2, 15 do px(t, 1, y, P.rockLight) end
  end
  if not has(m, E) then
    for y = 0, 15 do px(t, 15, y, P.rockEdge) px(t, 14, y, P.rockDark) end
  end
  if not has(m, S) then
    for x = 0, 15 do px(t, x, 15, P.rockEdge) end
  end
  if not has(m, N) then
    if not has(m, W) then px(t, 0, 0, P.rockEdge) px(t, 0, 1, P.rockEdge) end
    if not has(m, E) then px(t, 15, 0, P.rockEdge) px(t, 15, 1, P.rockEdge) end
  end
  roundCorners(t, m, P.rockEdge)
end

-- walls -----------------------------------------------------------------------

local function drawBricks(t, seed)
  for y = 0, 15 do
    for x = 0, 15 do
      local row, ly = math.floor(y / 4), y % 4
      local off = (row % 2 == 0) and 0 or 4
      local lx = (x + off) % 8
      local brickId = math.floor((x + off) / 8) + row * 3
      local c
      if ly == 3 or lx == 7 then
        c = P.mortar
      elseif ly == 0 then
        c = P.brickLight
      elseif ly == 2 then
        c = P.brickDark
      else
        c = noise(brickId, 0, seed) > 0.5 and P.brick or P.brickAlt
      end
      px(t, x, y, c)
    end
  end
end

local function drawSpeckles(t, seed)
  for y = 0, 15 do
    for x = 0, 15 do
      if y % 4 ~= 3 and noise(x, y, seed) > 0.93 then px(t, x, y, P.brickDark) end
    end
  end
end

local function drawTrim(t, x0, colors)
  for i, c in ipairs(colors) do
    for y = 0, 15 do
      px(t, x0 + i - 1, y, (y == 7 or y == 15) and P.pillarDark or c)
    end
  end
end

local function drawPillar(t)
  for y = 0, 15 do
    for x = 0, 15 do
      local c = P.pillar
      if x == 0 then c = P.pillarLight
      elseif x == 15 then c = P.pillarDark
      elseif x == 4 or x == 8 or x == 12 then c = P.pillarDark
      elseif x == 5 or x == 9 or x == 13 then c = P.pillarLight end
      if y == 7 or y == 15 then c = P.pillarDark end
      px(t, x, y, c)
    end
  end
end

-- overlays on brick -----------------------------------------------------------

local function vineX(y) return 7 + math.floor(1.5 * math.sin(y / 16 * 2 * math.pi) + 0.5) end

local function leaf(t, x, y, dir)
  px(t, x, y, P.leaf)
  px(t, x + dir, y, P.leaf)
  px(t, x + dir, y - 1, P.leafLight)
  px(t, x + 2 * dir, y - 1, P.leaf)
end

local function drawVine(t, y0, y1)
  for y = y0, y1 do
    local x = vineX(y)
    px(t, x, y, P.vine)
    px(t, x + 1, y, P.vineDark)
  end
end

local function drawChain(t, y0, y1)
  for y = y0, y1 do
    local link = y % 4
    if link == 0 or link == 3 then
      px(t, 7, y, P.metal) px(t, 8, y, P.metalDark)
    else
      px(t, 6, y, P.metalLight) px(t, 9, y, P.metalDark)
    end
  end
end

-- decorations -----------------------------------------------------------------

local function blade(t, x, h, c)
  for y = 15, 16 - h, -1 do px(t, x, y, c) end
end

local function flower(t, x, h, petal)
  blade(t, x, h, P.grassDark)
  local y = 15 - h
  px(t, x, y, P.petalCenter)
  px(t, x - 1, y, petal) px(t, x + 1, y, petal)
  px(t, x, y - 1, petal) px(t, x, y + 1, petal)
end

local tiles = {}

for m = 0, 15 do
  tiles[m] = function(t) drawGround(t, m) end
  tiles[16 + m] = function(t) drawRock(t, m) end
end

tiles[32] = function(t) drawBricks(t, 1) end
tiles[33] = function(t) drawBricks(t, 2) drawSpeckles(t, 9) end
tiles[34] = function(t)
  drawBricks(t, 3)
  local crack = { { 5, 1 }, { 6, 2 }, { 6, 3 }, { 7, 4 }, { 8, 5 }, { 8, 6 }, { 9, 8 }, { 10, 9 }, { 10, 10 } }
  for _, p in ipairs(crack) do px(t, p[1], p[2], P.mortar) end
end
tiles[35] = function(t) drawBricks(t, 4) drawTrim(t, 0, { P.pillar, P.pillar, P.pillarDark }) px(t, 3, 0, P.mortar) end
tiles[36] = drawPillar
tiles[37] = function(t) drawBricks(t, 5) drawTrim(t, 13, { P.pillarLight, P.pillar, P.pillar }) end
tiles[38] = function(t)
  drawBricks(t, 6)
  for x = 0, 15 do
    for _, y in ipairs({ 0, 4, 8, 12 }) do
      if noise(x, y, 31) > 0.55 then px(t, x, y, P.vineDark) end
      if noise(x, y, 37) > 0.8 then px(t, x, y + 1, P.vineDark) end
    end
  end
end
tiles[39] = function(t)
  drawBricks(t, 7)
  rect(t, 4, 3, 8, 13, P.mortar)
  rect(t, 5, 2, 6, 1, P.mortar)
  rect(t, 3, 3, 1, 13, P.brickLight)
  rect(t, 12, 3, 1, 13, P.brickDark)
end

tiles[40] = function(t)
  drawBricks(t, 8)
  rect(t, 5, 0, 6, 2, P.vineDark)
  rect(t, 6, 0, 4, 1, P.vine)
  drawVine(t, 2, 15)
  leaf(t, vineX(6) + 2, 6, 1)
  leaf(t, vineX(12) - 1, 12, -1)
end
tiles[41] = function(t)
  drawBricks(t, 9)
  drawVine(t, 0, 15)
  leaf(t, vineX(9) + 2, 9, 1)
end
tiles[42] = function(t)
  drawBricks(t, 10)
  drawVine(t, 0, 15)
  leaf(t, vineX(3) - 1, 3, -1)
  leaf(t, vineX(8) + 2, 8, 1)
  leaf(t, vineX(13) - 1, 13, -1)
end
tiles[43] = function(t)
  drawBricks(t, 11)
  drawVine(t, 0, 9)
  local x = vineX(10)
  px(t, x, 10, P.vine) px(t, x - 1, 11, P.vine) px(t, x - 1, 12, P.vineDark) px(t, x, 13, P.vine)
  leaf(t, x + 2, 6, 1)
end
tiles[44] = function(t)
  drawBricks(t, 12)
  rect(t, 5, 0, 6, 2, P.metalDark)
  rect(t, 6, 0, 4, 1, P.metal)
  drawChain(t, 2, 15)
end
tiles[45] = function(t) drawBricks(t, 13) drawChain(t, 0, 15) end
tiles[46] = function(t)
  drawBricks(t, 14)
  drawChain(t, 0, 9)
  px(t, 7, 10, P.metal) px(t, 7, 11, P.metal) px(t, 8, 12, P.metalLight) px(t, 9, 11, P.metal)
end
tiles[47] = function(t)
  drawBricks(t, 15)
  for y = 1, 14 do
    for x = 1, 14 do
      local d = math.sqrt((x - 7.5) ^ 2 + (y - 8) ^ 2)
      if d < 7 and noise(x, y, 41) > d / 7 then px(t, x, y, P.glowDim) end
    end
  end
  rect(t, 7, 0, 2, 3, P.metalDark)
  rect(t, 5, 3, 6, 1, P.metal)
  rect(t, 5, 4, 6, 7, P.metalDark)
  rect(t, 6, 5, 4, 5, P.glow)
  rect(t, 7, 6, 2, 2, P.glowLight)
  rect(t, 5, 11, 6, 1, P.metal)
end

tiles[48] = function(t)
  for _, b in ipairs({ { 4, 3 }, { 5, 5 }, { 6, 2 }, { 9, 4 }, { 10, 6 }, { 11, 3 } }) do
    blade(t, b[1], b[2], b[2] > 4 and P.grassLight or P.grass)
  end
end
tiles[49] = function(t)
  for x = 1, 14 do
    local h = 3 + math.floor(noise(x, 0, 51) * 8)
    blade(t, x, h, x % 3 == 0 and P.grassDark or (x % 3 == 1 and P.grass or P.grassLight))
  end
end
tiles[50] = function(t)
  blade(t, 3, 3, P.grass) blade(t, 12, 2, P.grass) blade(t, 8, 3, P.grassLight)
  flower(t, 5, 6, P.petalPink)
  flower(t, 10, 8, P.petalBlue)
end
tiles[51] = function(t)
  rect(t, 7, 11, 3, 5, P.stem)
  rect(t, 9, 11, 1, 5, P.stemDark)
  rect(t, 4, 9, 9, 2, P.capRed)
  rect(t, 5, 7, 7, 2, P.capRed)
  rect(t, 6, 6, 5, 1, P.capLight)
  px(t, 6, 8, P.white) px(t, 10, 9, P.white) px(t, 8, 7, P.white)
end
tiles[52] = function(t)
  pebble(t, 3, 14)
  pebble(t, 9, 13)
  rect(t, 7, 15, 2, 1, P.stoneDark)
  px(t, 13, 15, P.stone)
end
tiles[53] = function(t)
  local shape = {
    { 7, 5, 2, 11, P.crystal }, { 9, 7, 1, 9, P.crystalDark },
    { 4, 10, 2, 6, P.crystal }, { 6, 11, 1, 5, P.crystalDark },
    { 11, 9, 2, 7, P.crystalDark },
  }
  for _, s in ipairs(shape) do rect(t, s[1], s[2], s[3], s[4], s[5]) end
  px(t, 7, 6, P.white) px(t, 7, 7, P.white) px(t, 4, 11, P.white)
end
tiles[54] = function(t)
  blade(t, 8, 5, P.grassDark)
  rect(t, 5, 10, 3, 2, P.leaf) px(t, 5, 10, P.leafLight)
  rect(t, 9, 11, 3, 2, P.leaf) px(t, 11, 11, P.leafLight)
end
tiles[55] = function(t)
  for y = 6, 15 do
    for x = 1, 14 do
      local d = math.sqrt(((x - 7.5) / 7) ^ 2 + ((y - 15) / 9) ^ 2)
      if d < 1 then
        local c = P.grass
        if y < 9 or noise(x, y, 61) > 0.8 then c = P.grassLight end
        if y > 13 or noise(x, y, 67) < 0.15 then c = P.grassDark end
        px(t, x, y, c)
      end
    end
  end
end

local function plank(t, x0, x1)
  rect(t, x0, 0, x1 - x0 + 1, 1, P.woodLight)
  rect(t, x0, 1, x1 - x0 + 1, 3, P.wood)
  rect(t, x0, 4, x1 - x0 + 1, 1, P.woodDark)
  for x = x0, x1 do if x % 8 == 7 then rect(t, x, 0, 1, 5, P.woodDark) end end
end
tiles[56] = function(t)
  plank(t, 1, 15)
  rect(t, 0, 1, 1, 3, P.woodDark)
  rect(t, 3, 5, 2, 4, P.woodDark)
  for i = 0, 3 do px(t, 3 + i, 5 + i, P.wood) end
end
tiles[57] = function(t) plank(t, 0, 15) end
tiles[58] = function(t)
  plank(t, 0, 14)
  rect(t, 15, 1, 1, 3, P.woodDark)
  rect(t, 11, 5, 2, 4, P.woodDark)
  for i = 0, 3 do px(t, 12 - i, 5 + i, P.wood) end
end
tiles[59] = function(t)
  for s = 0, 3 do
    local cx = s * 4 + 2
    for y = 0, 5 do
      local half = math.floor(y / 3)
      for x = cx - half - 1, cx + half do
        px(t, x, 10 + y, x <= cx - 1 and P.metalLight or P.metal)
      end
    end
    px(t, cx, 9, P.white)
  end
  rect(t, 0, 15, 16, 1, P.metalDark)
end
tiles[60] = function(t)
  rect(t, 1, 2, 14, 14, P.wood)
  rect(t, 1, 2, 14, 1, P.woodLight)
  rect(t, 1, 2, 1, 14, P.woodLight)
  rect(t, 14, 2, 1, 14, P.woodDark)
  rect(t, 1, 15, 14, 1, P.woodDark)
  rect(t, 2, 8, 12, 1, P.woodDark)
  for i = 0, 11 do px(t, 2 + i, 3 + math.floor(i / 2), P.woodDark) end
  for i = 0, 11 do px(t, 2 + i, 9 + math.floor(i / 2), P.woodDark) end
end
tiles[61] = function(t)
  rect(t, 7, 8, 2, 8, P.woodDark)
  rect(t, 2, 2, 12, 7, P.wood)
  rect(t, 2, 2, 12, 1, P.woodLight)
  rect(t, 2, 8, 12, 1, P.woodDark)
  rect(t, 4, 4, 6, 1, P.woodDark)
  rect(t, 4, 6, 8, 1, P.woodDark)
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

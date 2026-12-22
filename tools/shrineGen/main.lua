-- No longer used: tools/spriteGen/shrine.js draws the shrine, and running this would replace it with its old look.
-- Generates the firefly lantern shrine (a checkpoint). Run from the repository root:   love tools/shrineGen
--
-- sprites/shrine/lantern.png  192x64, four 48x64 cells sharing one frame; the post's foot is at (14, 63)
--   1 the post: carved frog glyph, crossbeam with curled ends, stones and cattails at its foot
--   2-4 the rope and lantern alone, to draw over the post (the game sways it from the rope's top at (34, 10)):
--       2 empty, never visited   3 dim, visited before   4 lit, the current checkpoint
-- The game adds the glow, the light and the fireflies circling a lit lantern.

local W, H = 48, 64

local function hex(s)
  return { tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255 }
end

-- the tileset's swamp palette (tools/tilesetGen)
local P = {}
for k, v in pairs({
  stone = "#5d5a4e", stoneLight = "#7a7666", stoneDark = "#3e3c34",
  moss = "#3b6a55", mossLight = "#58906f", mossDark = "#2a4f42", mossDeep = "#1d3a32",
  hollow = "#0a0807", cage = "#1a1410",
  firefly = "#e8ff8a", fireflyDim = "#a8c85a", fireflyHot = "#fbffd6",
  reed = "#6d8070", cattail = "#5a3a22", cattailLight = "#7a5230",
  wood = "#6b4a2e", woodLight = "#8a6440", woodDark = "#432c1a", woodRing = "#a07a4e",
  amber = "#ffb347", amberDeep = "#c2611f", amberDim = "#6a3a1c", amberDimLight = "#8f5426",
  rope = "#9c8a62", ropeDark = "#6b5d40",
  edge = "#0b0d0c",
}) do P[k] = hex(v) end

local img
local function hash(x, y, s) return ((x * 73856093 + y * 19349663 + (s or 0) * 83492791) % 1000) / 1000 end
local function px(x, y, c)
  x, y = math.floor(x), math.floor(y)
  if x >= 0 and y >= 0 and x < W and y < H and c then img:setPixel(x, y, c[1], c[2], c[3], 1) end
end
local function rect(x, y, w, h, c) for j = y, y + h - 1 do for i = x, x + w - 1 do px(i, j, c) end end end
local function ellipse(cx, cy, rx, ry, c)
  for j = math.floor(cy - ry), math.ceil(cy + ry) do
    for i = math.floor(cx - rx), math.ceil(cx + rx) do
      local dx, dy = (i + 0.5 - cx) / rx, (j + 0.5 - cy) / ry
      if dx * dx + dy * dy <= 1 then px(i, j, c) end
    end
  end
end
local function opaque(x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return false end
  local _, _, _, a = img:getPixel(x, y)
  return a > 0
end
-- dark 1-pixel outline around everything drawn so far, like the other sprites
local function outline()
  local add = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if not opaque(x, y) and (opaque(x - 1, y) or opaque(x + 1, y) or opaque(x, y - 1) or opaque(x, y + 1)) then
        add[#add + 1] = { x, y }
      end
    end
  end
  for _, p in ipairs(add) do px(p[1], p[2], P.edge) end
end
local function moss(x, y, w)
  for i = 0, w - 1 do
    px(x + i, y, (hash(x + i, y, 3) < 0.4) and P.mossLight or P.moss)
    if hash(x + i, y, 9) < 0.55 then px(x + i, y + 1, P.mossDark) end
    if hash(x + i, y, 5) < 0.18 then px(x + i, y + 2, P.mossDeep) end
  end
end

local function post()
  for y = 6, 63 do
    for x = 12, 16 do
      local c = P.wood
      if x == 12 or x == 16 then c = P.woodDark elseif x == 15 and hash(x, y, 4) < 0.6 then c = P.woodLight end
      if hash(x, y, 6) < 0.06 then c = P.woodDark end
      px(x, y, c)
    end
  end
  rect(6, 6, 34, 4, P.wood) rect(6, 9, 34, 1, P.woodDark) rect(6, 6, 34, 1, P.woodLight)
  rect(4, 4, 3, 3, P.wood) px(4, 4, P.woodLight) rect(39, 4, 3, 3, P.wood) px(41, 4, P.woodLight) -- curled ends
  rect(10, 10, 9, 2, P.woodDark) -- the joint
  -- a frog carved into the post: two eyes and a squat body
  px(13, 22, P.woodRing) px(15, 22, P.woodRing)
  rect(13, 24, 3, 3, P.woodRing) px(12, 27, P.woodRing) px(16, 27, P.woodRing)
  -- stones and cattails around its foot
  ellipse(10, 61, 4, 2.5, P.stoneDark) ellipse(18, 61, 3.5, 2.5, P.stone) ellipse(14, 62, 3, 2, P.stoneLight)
  for _, r in ipairs({ { 5, 50 }, { 7, 46 }, { 21, 52 }, { 23, 48 } }) do
    for y = r[2], 63 do px(r[1], y, P.reed) end
    rect(r[1], r[2] - 3, 1, 3, P.cattail) px(r[1], r[2] - 3, P.cattailLight)
  end
  moss(6, 5, 6) moss(28, 5, 5)
  outline()
end

-- state: "empty", "dim" or "lit"
local function lantern(state)
  for y = 10, 17 do px(34, y, (y % 2 == 0) and P.rope or P.ropeDark) end
  rect(31, 17, 7, 2, P.woodDark) -- the lid
  rect(32, 16, 5, 1, P.wood)
  if state == "lit" then
    ellipse(34.5, 29, 8, 10.5, P.amberDeep)
    ellipse(34.5, 29.5, 6.5, 9, P.amber)
    ellipse(34.5, 30, 4.5, 6.5, P.firefly)
    ellipse(34.5, 30.5, 2.5, 4, P.fireflyHot)
  elseif state == "dim" then
    ellipse(34.5, 29, 8, 10.5, P.cage)
    ellipse(34.5, 30, 6, 8, P.amberDim)
    ellipse(34.5, 31, 3.5, 4.5, P.amberDimLight)
    px(33, 33, P.fireflyDim) px(36, 28, P.fireflyDim) -- a couple of sleepy fireflies
  else
    ellipse(34.5, 29, 8, 10.5, P.cage)
    ellipse(34.5, 30, 6, 8.5, P.hollow)
  end
  -- the wicker weave over whatever is inside
  for y = 19, 40 do
    for x = 26, 43 do
      if opaque(x, y) and ((x + y) % 4 == 0 or (x - y) % 4 == 0) then
        px(x, y, ((x + y) % 8 == 0) and P.woodLight or P.wood)
      end
    end
  end
  rect(31, 39, 7, 2, P.woodDark) -- the base
  px(34, 41, P.rope) px(34, 42, P.ropeDark) -- a tassel
  outline()
end

function love.load()
  local sheet = love.image.newImageData(W * 4, H)
  local cells = { post, function() lantern("empty") end, function() lantern("dim") end, function() lantern("lit") end }
  for i, draw in ipairs(cells) do
    img = love.image.newImageData(W, H)
    draw()
    sheet:paste(img, (i - 1) * W, 0, 0, 0, W, H)
  end
  local path = "sprites/shrine/lantern.png"
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(sheet:encode("png"):getString())
  f:close()
  print("wrote " .. path)
  love.event.quit()
end

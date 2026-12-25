-- Generates the game's icon from the frog's own sheet. Run from the repository root:   love tools/iconGen
--
-- sprites/icon.png  512x512: the sitting frog on a mossy log, in front of a lantern's light, on a tile with round corners.
-- The tile leaves the edge free that macOS icons have, so that it is as big as its neighbours in the Dock.
local SIZE, PX = 512, 7    -- the picture, and how many of its pixels one art pixel is wide
local TILE, ROUND = 58, 13 -- the tile and its corners, in art pixels
local FRAME = 1            -- the frog's frame: the first of idle
local GROUND = 45          -- the row its feet stand on
local GLOW = { x = 33, y = 22 }

local NIGHT = "#0f1f2a"
local LIGHT = { { 11, "#f6d67c" }, { 15, "#d9a04a" }, { 19.5, "#8f7440" }, { 25, "#4a5a40" }, { 32, "#243f3e" }, { 40, "#17303a" } } -- radius, color
local MOSS = { "#a5c84a", "#6d9a35", "#44702f" }
local BARK = { "#5a4030", "#463027", "#33231f", "#241a1a" }

local function rgb(hex)
  return tonumber(hex:sub(2, 3), 16) / 255, tonumber(hex:sub(4, 5), 16) / 255, tonumber(hex:sub(6, 7), 16) / 255
end

local function read(path)
  local file = assert(io.open(path, "rb"))
  local data = file:read("*a")
  file:close()
  return love.image.newImageData(love.filesystem.newFileData(data, path))
end

-- the tile behind the frog, by art pixel
local function backdrop(x, y)
  local moss = GROUND + ((x * 5 + math.floor(x / 3) * 7) % 4 < 2 and 2 or 3) -- its ragged lower edge
  if y >= GROUND then
    if y == GROUND then return MOSS[1] elseif y < moss then return MOSS[2] elseif y == moss then return MOSS[3] end
    local depth = 1 + math.floor((y - GROUND - 2) / 4)
    local crack = y % 3 == 0 and (x * 3 + y * 7) % 47 < 24 -- short cracks along the log
    return BARK[math.min(4, depth + (crack and 1 or 0))]
  end
  local d = math.sqrt((x - GLOW.x) ^ 2 + (y - GLOW.y) ^ 2)
  for _, ring in ipairs(LIGHT) do if d < ring[1] then return ring[2] end end
  return NIGHT
end

-- how much of a pixel of the picture is inside the tile's round corners
local function coverage(px, py)
  local half, r = TILE * PX / 2, ROUND * PX
  local dx = math.max(0, math.abs(px + 0.5 - SIZE / 2) - (half - r))
  local dy = math.max(0, math.abs(py + 0.5 - SIZE / 2) - (half - r))
  return math.max(0, math.min(1, r - math.sqrt(dx * dx + dy * dy) + 0.5))
end

function love.load()
  local cell = dofile("sprites/player/frog.lua")
  local sheet = read("sprites/player/frog.png")
  local columns = sheet:getWidth() / cell.cellW
  local cx, cy = (FRAME - 1) % columns * cell.cellW, math.floor((FRAME - 1) / columns) * cell.cellH
  local left, right = cell.cellW, 0 -- the frog's own width, to put it in the middle
  for y = 0, cell.cellH - 1 do for x = 0, cell.cellW - 1 do
    if select(4, sheet:getPixel(cx + x, cy + y)) > 0 then left, right = math.min(left, x), math.max(right, x) end
  end end
  local frogX, frogY = left - math.floor((TILE - (right - left + 1)) / 2), cell.originY - GROUND - 1

  local icon, corner = love.image.newImageData(SIZE, SIZE), (SIZE - TILE * PX) / 2
  icon:mapPixel(function(px, py)
    local a = coverage(px, py)
    if a == 0 then return 0, 0, 0, 0 end
    local x = math.max(0, math.min(TILE - 1, math.floor((px - corner) / PX)))
    local y = math.max(0, math.min(TILE - 1, math.floor((py - corner) / PX)))
    local r, g, b, solid = sheet:getPixel(cx + frogX + x, cy + frogY + y)
    if solid == 0 then r, g, b = rgb(backdrop(x, y)) end
    return r, g, b, a
  end)
  local file = assert(io.open("sprites/icon.png", "wb"))
  file:write(icon:encode("png"):getString())
  file:close()
  love.event.quit()
end

-- Generates the bog fly enemy. Run from the repository root:   love tools/flyGen
--
-- sprites/enemies/fly.png  48x16, 16x16 cells; body centre at (8, 8)
--   1-2 wing beat (up, down), 3 caught on the tongue (wings folded, legs curled)
-- Everything faces right; the game mirrors it for facing left.
-- Wings are translucent and drawn after the outline so they stay light and airy.

local P = {
  o = "#0c0a10",                                                     -- outline
  K = "#2b2a38", k = "#1c1b26", s = "#4a4a62",                       -- body, shadow, sheen
  G = "#5fa88e", g = "#3e7466",                                      -- iridescent abdomen bands
  A = "#ffb13b", a = "#c86a1c", w = "#fff0c0",                       -- amber eyes, glint
  L = "#3a3848",                                                     -- legs
  V = "#d8e4ff",                                                     -- wing membrane (drawn translucent)
  v = "#9fb2e0",                                                     -- wing veins
}

local W, H = 16, 16

local function hex(c)
  return tonumber(c:sub(2, 3), 16) / 255, tonumber(c:sub(4, 5), 16) / 255, tonumber(c:sub(6, 7), 16) / 255
end
local function newBuf() return { px = {}, alpha = {} } end
local function set(b, x, y, c, alpha)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  b.px[y * W + x] = c
  b.alpha[y * W + x] = alpha or 1
end
local function get(b, x, y)
  if x < 0 or y < 0 or x >= W or y >= H then return nil end
  return b.px[y * W + x]
end
local function line(b, x0, y0, x1, y1, c)
  local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0)) * 2))
  for i = 0, n do set(b, x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n, c) end
end
local function inEllipse(x, y, cx, cy, rx, ry) return ((x - cx) / rx) ^ 2 + ((y - cy) / ry) ^ 2 <= 1 end
local function outline(b)
  local add = {}
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if not get(b, x, y) and (get(b, x + 1, y) or get(b, x - 1, y) or get(b, x, y + 1) or get(b, x, y - 1)) then
        add[#add + 1] = { x, y }
      end
    end
  end
  for _, p in ipairs(add) do set(b, p[1], p[2], "o") end
end

local function body(b, curl)
  -- legs tucked under the thorax
  if curl then
    line(b, 7.5, 11.4, 8.5, 12.2, "L") line(b, 9.5, 11.4, 10.5, 12.2, "L")
  else
    line(b, 7, 11.4, 6.2, 13.4, "L") line(b, 8.8, 11.4, 8.6, 13.8, "L") line(b, 10.4, 11, 11.2, 13.2, "L")
  end
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      -- abdomen (low at the back, banded, tapering), humped thorax, head low at the front
      local ax, ay = x - 4.6, y - 10.2
      local ar = 1 - math.max(0, -ax) * 0.12
      if (ax / 3.6) ^ 2 + (ay / (2.4 * ar)) ^ 2 <= 1 then
        local c = (x == 3 or x == 5) and "G" or "K"
        if y >= 11.6 then c = "k" elseif y <= 8.6 then c = (x == 3 or x == 5) and "G" or "s" end
        set(b, x, y, c)
      end
      if inEllipse(x, y, 8.6, 8.6, 2.7, 2.8) then set(b, x, y, y <= 7 and "s" or (y >= 10.6 and "k" or "K")) end
      if inEllipse(x, y, 11.9, 9.6, 2.0, 2.0) then set(b, x, y, "K") end
    end
  end
  -- big amber compound eye with a glint
  for _, e in ipairs({ { 11.8, 8.6 }, { 12.8, 8.6 }, { 11.8, 9.6 }, { 12.8, 9.6 }, { 12.8, 10.6 } }) do set(b, e[1], e[2], "A") end
  set(b, 11.8, 10.6, "a")
  set(b, 12.8, 8.6, "w")
  outline(b)
end

local function wing(b, tipX, tipY, rootX, rootY, width)
  -- a teardrop from the root to the tip, translucent, with a pale rim and a vein along it
  local n = 24
  local filled = {}
  for i = 0, n do
    local t = i / n
    local cx, cy = rootX + (tipX - rootX) * t, rootY + (tipY - rootY) * t
    local r = math.sin(math.pi * math.min(1, 0.15 + t * 0.95)) * (width or 2.4)
    for y = math.floor(cy - r), math.ceil(cy + r) do
      for x = math.floor(cx - r), math.ceil(cx + r) do
        if (x - cx) ^ 2 + (y - cy) ^ 2 <= r * r and not get(b, x, y) then
          set(b, x, y, "V", 0.5)
          filled[#filled + 1] = { x, y }
        end
      end
    end
  end
  -- rim: wing pixels next to empty space
  for _, p in ipairs(filled) do
    local x, y = p[1], p[2]
    if not get(b, x + 1, y) or not get(b, x - 1, y) or not get(b, x, y + 1) or not get(b, x, y - 1) then
      set(b, x, y, "v", 0.85)
    end
  end
  line(b, rootX, rootY, tipX * 0.7 + rootX * 0.3, tipY * 0.7 + rootY * 0.3, "v")
end

local frames = {
  function(b) body(b) wing(b, 1.8, 0.8, 8, 5.8, 3.0) wing(b, 5.6, 0.4, 8.8, 5.6, 2.2) end,    -- wings up
  function(b) body(b) wing(b, 0.4, 4.6, 7.6, 6.2, 2.8) wing(b, 1.4, 7.4, 8.2, 6.8, 2.0) end,  -- wings swept back
  function(b) body(b, true) wing(b, 1.4, 7.2, 8, 6.4, 1.8) end,                              -- caught: wings folded
}

function love.load()
  local img = love.image.newImageData(W * #frames, H)
  for i, draw in ipairs(frames) do
    local b = newBuf()
    draw(b)
    for y = 0, H - 1 do
      for x = 0, W - 1 do
        local c = b.px[y * W + x]
        if c then
          local r, g, bl = hex(P[c])
          img:setPixel((i - 1) * W + x, y, r, g, bl, b.alpha[y * W + x])
        end
      end
    end
  end
  local path = "sprites/enemies/fly.png"
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString())
  f:close()
  print("wrote " .. path)
  love.event.quit()
end

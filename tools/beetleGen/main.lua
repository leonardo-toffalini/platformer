-- Generates the swamp beetle enemy. Run from the repository root:   love tools/beetleGen
--
-- sprites/enemies/beetle.png  120x16, 24x16 cells; body centre at x = 12, feet on the bottom row
--   1-4 crawl cycle, 5 flipped on its back (knocked out by the tongue)
-- Everything faces right; the game mirrors it for facing left.
-- The shell carries glowing spots so the beetle reads in the dark swamp.

local P = {
  o = "#0b0814",                                                     -- outline
  S = "#2a2347", s = "#3d3466", h = "#6a5aa8", H = "#b3a6ec",        -- shell dark / mid / light / glint
  r = "#1a1530",                                                     -- shell rim
  Y = "#e8f06a", y = "#9fb83a",                                      -- glowing spots
  d = "#4a3f72", D = "#2e2750", E = "#ff9a3a", e = "#ffd9a0",        -- head, eye
  l = "#5a4d84", m = "#c49a62", B = "#4a3f6e",                       -- legs, mandible, belly
}

local function hex(c)
  return tonumber(c:sub(2, 3), 16) / 255, tonumber(c:sub(4, 5), 16) / 255, tonumber(c:sub(6, 7), 16) / 255
end

local W, H = 24, 16

local function newBuf() return { px = {} } end
local function set(b, x, y, c)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  if x < 0 or y < 0 or x >= W or y >= H then return end
  b.px[y * W + x] = c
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

-- spots on the shell, in shell-local coordinates
local spots = { { -4.6, -2.4 }, { -0.6, -3.2 }, { 3.2, -2.6 }, { 0.8, -1.2 } }

-- bob: body raised by this many pixels; phase 0..1 through the crawl cycle
local function crawler(bob, phase)
  local b = newBuf()
  local cx, cy = 10, 12 - bob -- shell centre (bottom of the dome)

  -- short legs: the far side in shadow, the near side a half step out of phase
  local function leg(baseX, ph, color)
    local swing = math.sin(ph * 2 * math.pi) * 1.5
    local lift = math.cos(ph * 2 * math.pi) > 0.3 and 1 or 0
    local kx, ky = baseX + 1 + swing * 0.4, cy + 1
    line(b, baseX, cy, kx, ky, color)
    line(b, kx, ky, baseX + swing, 15 - lift, color)
  end
  for i, bx in ipairs({ 4.5, 9, 13.5 }) do leg(bx + 1, phase + i / 3 + 0.5, "r") end
  for i, bx in ipairs({ 4.5, 9, 13.5 }) do leg(bx, phase + i / 3, "l") end

  -- head with mandibles and one swept-back antenna
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      if inEllipse(x, y, cx + 8, cy - 1.4, 2.8, 2.3) then
        set(b, x, y, y > cy - 0.4 and "D" or "d")
      end
    end
  end
  line(b, cx + 10.4, cy - 0.4, cx + 12, cy + 0.6, "m")
  set(b, cx + 12, cy - 0.2, "m")
  local wave = math.sin(phase * 2 * math.pi) * 0.5
  line(b, cx + 8.6, cy - 3.6, cx + 10.6, cy - 5.6 + wave, "l")
  line(b, cx + 10.6, cy - 5.6 + wave, cx + 12.4, cy - 5 + wave, "l")
  set(b, cx + 9, cy - 2, "E") set(b, cx + 9.6, cy - 2.6, "e")

  -- shell dome
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local lx, ly = x - cx, y - cy
      if ly <= 0.6 and inEllipse(lx, ly, 0, 0, 7.4, 6.4) then
        local c = "s"
        if ly > -0.6 then c = "r"
        elseif inEllipse(lx, ly, -1.6, -4.4, 3.8, 1.5) then c = "h"
        elseif lx > 3.6 or ly > -1.6 then c = "S" end
        set(b, x, y, c)
      end
    end
  end
  set(b, cx - 2.6, cy - 5.2, "H") set(b, cx - 1.6, cy - 5.6, "H")
  for _, sp in ipairs(spots) do
    set(b, cx + sp[1], cy + sp[2], "Y")
    set(b, cx + sp[1] + 1, cy + sp[2], "y")
  end
  outline(b)
  return b
end

-- knocked onto its back: shell down, legs flailing up
local function flipped()
  local b = newBuf()
  local cx, cy = 11, 9
  for i, bx in ipairs({ 7, 11, 15 }) do
    local up = (i % 2 == 0) and 1 or 0
    line(b, bx, cy - 0.5, bx - 1, cy - 3 - up, "l")
    line(b, bx - 1, cy - 3 - up, bx + 0.5, cy - 5 - up, "l")
  end
  for y = 0, H - 1 do
    for x = 0, W - 1 do
      local lx, ly = x - cx, y - cy
      if inEllipse(x, y, cx + 8.4, cy + 1, 2.6, 2.2) then set(b, x, y, "d") end
      if ly >= -0.6 and inEllipse(lx, ly, 0, 0, 7.6, 5.4) then
        local c = "S"
        if ly < 0.6 then c = "B" elseif ly < 2 then c = "r" end
        set(b, x, y, c)
      end
    end
  end
  set(b, cx + 9.4, cy + 1.6, "E")
  -- dazed: the spots still glow on the underside of the shell
  set(b, cx - 3, cy + 3, "Y") set(b, cx + 1, cy + 3.6, "Y") set(b, cx + 4, cy + 2.6, "y")
  outline(b)
  return b
end

function love.load()
  local frames = {
    crawler(0, 0), crawler(1, 0.25), crawler(0, 0.5), crawler(1, 0.75), flipped(),
  }
  local img = love.image.newImageData(W * #frames, H)
  for i, b in ipairs(frames) do
    for y = 0, H - 1 do
      for x = 0, W - 1 do
        local c = b.px[y * W + x]
        if c then
          local r, g, bl = hex(P[c])
          img:setPixel((i - 1) * W + x, y, r, g, bl, 1)
        end
      end
    end
  end
  local path = "sprites/enemies/beetle.png"
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString())
  f:close()
  print("wrote " .. path)
  love.event.quit()
end

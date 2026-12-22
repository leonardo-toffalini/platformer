-- Paints concept art for mobs that are not in the game yet into concept/mobs. Run from the repository root:
--   love tools/mobConceptGen          all pictures
--   love tools/mobConceptGen heron    only those with the word in their name (small: all regular mobs)
-- The creatures are the sprites that tools/spriteGen draws, at the game's own scale (1 px is 1 screen px) and the frog is in every picture for size.
package.path = "tools/?.lua;tools/mobConceptGen/?.lua;tools/conceptGen/?.lua;tools/cradlewoodGen/?.lua;" .. package.path
local Cv, Kit = require("canvas"), require("bugKit")
local ramp, hex, clamp, hash = Cv.ramp, Cv.hex, Cv.clamp, Cv.hash
local noise, floor, min, max, abs, sin, cos, sqrt, pi = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.pi

local OUT = "#0a0b0e"
-- ramps for creatures run dark to light, with k steps put in between each two colors
local function fine(r, k)
  local t = {}
  for i = 1, #r - 1 do for j = 0, k - 1 do
    local s = "#"
    for c = 2, 6, 2 do
      local a, b = tonumber(r[i]:sub(c, c + 1), 16), tonumber(r[i + 1]:sub(c, c + 1), 16)
      s = s .. ("%02x"):format(floor(a + (b - a) * j / k + 0.5))
    end
    t[#t + 1] = s
  end end
  t[#t + 1] = r[#r]
  return t
end
local THORN = { "#4a4034", "#7d6d56", "#b3a17f", "#d9caa4", "#f3e8c8" }
local REED = { "#4a3f29", "#7b6b45", "#ab9763", "#d2be86", "#eedfae" }
local PAD = { "#1c3020", "#2c4a2b", "#43683a", "#628a4a", "#8bad62" }
local GLOWS = { "#e08a32", "#f9b950", "#ffdc86", "#fff5cd" }
local GLOW = {} for _, c in ipairs(GLOWS) do GLOW[c] = true end
local function glowLum(h) return GLOW[h] and 1 or 0 end

local function frog(cv, anim, frame, x, y, flip)
  local f = assert(io.open("sprites/player/frog.png", "rb"))
  local img = love.image.newImageData(love.filesystem.newFileData(f:read("*a"), "frog.png")) f:close()
  local art = dofile("sprites/player/frog.lua")
  local ox = flip and art.cellW - 1 - art.originX or art.originX
  local i, cols = art.anims[anim].first + frame - 2, img:getWidth() / art.cellW
  cv:sprite(img, i % cols * art.cellW, math.floor(i / cols) * art.cellH, art.cellW, art.cellH, x - ox, y - art.originY, flip)
end

-- a frame of a creature drawn by tools/spriteGen, its lights shining by themselves
local cells, sheets = dofile("concept/mobs/sprites/cells.lua"), {}
local LIT = { ["#ffb040"] = true, ["#ffd868"] = true, ["#fff4c0"] = true, ["#fffffe"] = true }
local function mob(cv, name, tag, frame, x, y, flip)
  local c, i = cells[name], cells[name].tags[tag] + frame - 2
  if not sheets[name] then local f = assert(io.open("concept/mobs/sprites/" .. name .. ".png", "rb")) sheets[name] = love.image.newImageData(love.filesystem.newFileData(f:read("*a"), "mob.png")) f:close() end
  local s = cv.s cv.s = 1
  for yy = 0, c.h - 1 do for xx = 0, c.w - 1 do
    local r, g, b, a = sheets[name]:getPixel(i % c.wide * c.w + xx, floor(i / c.wide) * c.h + yy)
    if a > 0 then cv:px(x + (flip and c.ox - xx or xx - c.ox), y + yy - c.oy, { r, g, b }, a, LIT[("#%02x%02x%02x"):format(r * 255 + 0.5, g * 255 + 0.5, b * 255 + 0.5)] and 1 or nil) end
  end end
  cv.s = s
end

-- a smooth line through points { x, y, r }, as points and radii for Kit:stroke
local function smooth(p, n)
  local pts, rad = {}, {}
  for i = 1, #p - 1 do
    local a, b, c, d = p[max(1, i - 1)], p[i], p[i + 1], p[min(#p, i + 2)]
    for j = 0, n - (i < #p - 1 and 1 or 0) do
      local t, v = j / n, {}
      for q = 1, 3 do
        v[q] = 0.5 * (2 * b[q] + (c[q] - a[q]) * t + (2 * a[q] - 5 * b[q] + 4 * c[q] - d[q]) * t * t + (3 * b[q] - a[q] - 3 * c[q] + d[q]) * t ^ 3)
      end
      pts[#pts + 1], rad[#rad + 1] = { v[1], v[2] }, max(0.6, v[3])
    end
  end
  return pts, rad
end
local function curve(b, p, r, bias, n) local a, c = smooth(p, n or 8) b:stroke(a, c, r, bias) end

-- a captive light: a small bright body with its shine
local function spark(b, x, y, r) b:ellipse(x, y, r, r, GLOWS, { bias = 0.4 }) end
local function shine(cv, x, y, r, k) cv:glow(x, y, r, { 0.9, 0.6, 0.22 }, k or 1) end

local function board(top, bottom)
  local cv = Cv.new(1280, 720)
  local r = ramp(top .. " " .. bottom)
  for y = 0, 359 do for x = 0, 639 do
    local t = y / 359 + (noise(x * 0.008, y * 0.02, 3) - 0.5) * 0.35 + (hash(x, y) - 0.5) * 0.05
    t = floor(clamp(t, 0, 1) * 14) / 14
    cv:px(x, y, { r[1][1] + (r[2][1] - r[1][1]) * t, r[1][2] + (r[2][2] - r[1][2]) * t, r[1][3] + (r[2][3] - r[1][3]) * t }, 1, 0.5)
  end end
  return cv
end
-- cattails and blades, in scenery pixels
local function reeds(cv, x0, x1, base, n, h, rmp, seed)
  for i = 1, n do
    local x, tall = x0 + (x1 - x0) * hash(i, seed), h * (0.55 + 0.5 * hash(i, seed + 1))
    local lean = (hash(i, seed + 2) - 0.5) * 34
    for k = 0, tall do
      local t = k / tall
      local xx, c = x + lean * t * t, rmp[1 + floor(hash(i, seed + 3) * (#rmp - 0.01))]
      cv:px(xx, base - k, c) if t < 0.6 then cv:px(xx + 1, base - k, c) end
      if i % 3 == 0 and t > 0.84 and t < 0.97 then for q = -1, 2 do cv:px(xx + q, base - k, hex(q == -1 and "#6e4a30" or "#4a3022")) end end
    end
  end
end

---------------------------------------------------------------- the diving bell spider (set aside)
local FUR = { "#17141c", "#2a2530", "#463d48", "#6a5c62", "#948279", "#c0ad98" }
local AIR = { "#3f5f70", "#6b93a0", "#9dc3c6", "#cfe8e2", "#f6fffa" }
-- x, y: her waist. She wears a coat of air on her belly, silver under water
local function spider(o)
  local b = Kit.cell(360, 300, 180, 150)
  local function leg(p, dark)
    local r = {} for i = 1, #p do r[i] = ({ 4.6, 4.2, 3, 2, 1 })[i] end
    b:stroke(p, r, FUR, dark and -0.6 or 0.1)
    if not dark then for i = 2, #p - 1 do b:ellipse(p[i][1], p[i][2], 4, 4, { FUR[4], FUR[5] }) end end
  end
  local L = o.legs or {
    { { 20, 14 }, { 72, -30 }, { 108, -22 }, { 126, 22 } }, { { 14, -8 }, { 34, -76 }, { 74, -92 }, { 104, -62 } },
    { { 6, -6 }, { -14, -68 }, { -56, -80 }, { -88, -48 } }, { { 2, 8 }, { -34, -46 }, { -86, -40 }, { -118, 12 } } }
  for _, p in ipairs(L) do local q = {} for i, v in ipairs(p) do q[i] = { v[1] + (i > 1 and 9 or 0), v[2] + (i > 1 and 12 or 0) } end leg(q, true) end
  b:ellipse(-38, 8, 43, 34, AIR, { rot = 0.12, seam = OUT, color = function(lx, ly, nx, ny) -- fur showing through the air
    local d = nx * nx + ny * ny
    if d > 0.86 then return Kit.tone(AIR, nx, ny, 0.5) end
    if (lx + 14) ^ 2 + (ly + 15) ^ 2 < 40 then return AIR[5] end
    if hash(lx, ly) > 0.8 then return AIR[2] end
    return Kit.tone(FUR, nx, ny, 0.2 + noise(lx * 0.08, ly * 0.08) * 0.3)
  end })
  b:ellipse(24, 0, 34, 26, FUR, { rot = 0.05, seam = OUT, color = function(lx, ly, nx, ny) if hash(floor(lx / 2), floor(ly)) > 0.82 then return Kit.tone(FUR, nx, ny, 0.45) end end })
  -- a shawl of water weed, tied with a reed
  curve(b, { { 2, -16, 4 }, { -4, 0, 6 }, { 4, 20, 5 } }, PAD, 0.1) b:stroke({ { 4, 20 }, { -4, 36 } }, { 4, 1 }, PAD) b:stroke({ { 4, 20 }, { 12, 34 } }, { 3.4, 1 }, PAD, -0.3) b:ellipse(4, 19, 4, 3, REED, { seam = OUT })
  -- eight eyes: two big and tired, six small
  for _, e in ipairs({ { 31, -3, 7.5 }, { 48, -2, 6.5 }, { 23, -14, 3 }, { 34, -16, 3 }, { 45, -14, 2.6 }, { 19, -5, 2.6 }, { 55, 6, 2 }, { 40, 9, 2 } }) do
    b:ellipse(e[1], e[2], e[3], e[3], { "#120c12", "#22161f", "#3c2836", "#7d5a6c" }, { seam = "#c0ad98" })
    b:set(e[1] - 1, e[2] - e[3] * 0.4, "#fff5cd") if e[3] > 4 then b:set(e[1], e[2] - e[3] * 0.4, "#fff5cd") b:set(e[1] - 1, e[2] - e[3] * 0.4 + 1, "#fff5cd") b:stroke({ { e[1] - 7, e[2] - 4 }, { e[1] + 5, e[2] - 7 } }, { 2, 2 }, FUR, 0.4) end
  end
  b:stroke({ { 42, 18 }, { 46, 28 }, { 42, 34 } }, { 4, 3, 1 }, FUR, 0.3) b:stroke({ { 51, 15 }, { 56, 25 }, { 53, 31 } }, { 4, 3, 1 }, FUR, 0.1)
  for _, p in ipairs(L) do leg(p) end
  b:outline(OUT, 1)
  return b
end
-- a bell of silk filled with air. see-through; x, y: the middle of its open foot
local function bell(cv, x, y, r, seed)
  local s = cv.s cv.s = 1
  local h = r * 1.25
  for yy = 0, h do
    local v = yy / h
    local w = r * sqrt(max(0, 1 - (1 - v) ^ 2.3)) * (1 - 0.12 * v ^ 4)
    for q = -floor(w), floor(w) do
      local u = q / max(1, w)
      local lon = math.asin(clamp(u, -1, 1))
      local edge = abs(u) ^ 5 + (1 - v) ^ 7
      local thread = abs(sin(lon * 7 + seed)) < 0.09 or abs(sin(v * h * 0.16 + cos(lon) * 1.6 + seed)) < 0.09
      cv:px(x + q, y - h + yy, hex("#c4e4e2"), clamp(0.1 + edge * 0.5 + (thread and 0.22 or 0), 0, 0.85), 0.5)
    end
  end
  for q = -floor(r * 0.88), floor(r * 0.88) do cv:px(x + q, y + sin(q * 0.12) * 1.5, hex("#eefcf4"), 0.8, 0.7) end -- the water's skin inside
  for k = 0, r * 0.5 do local a = 3.6 + k / r * 1.4 cv:px(x + cos(a) * r * 0.74, y - h * 0.42 + sin(a) * h * 0.46, hex("#ffffff"), 0.8, 0.8) end
  cv.s = s
end

local WRAP = { "#5d625f", "#8f9690", "#bdc3b8", "#e2e4d6", "#fbfaee" }

---------------------------------------------------------------- the pictures
local pictures = {}
local LIGHT = { 0.62, 0.62, 0.6 }
local AMB = { 0.6, 0.62, 0.66 }

pictures["1-bullfrog"] = function(path)
  local cv = board("#2b3b3f", "#1a2529")
  reeds(cv, 0, 640, 252, 60, 190, ramp("#33464a #2d3f44 #283a3f"), 5)
  local WL = 500
  -- an island you can stand on, until it blinks
  mob(cv, "bullfrog", "afloat", 3, 250, WL)
  frog(cv, "idle", 1, 196, WL - 16)
  -- awake, and then full
  cv.s = 2
  for y = 246, 359 do for x = 268, 640 do if y > 248 + noise(x * 0.05, 2) * 5 then cv:px(x, y, ramp("#4d5138 #34382b #24291f #1a1e19")[clamp(floor(1 + (y - 247) / 9 + hash(x, y)), 1, 4)]) end end end
  mob(cv, "bullfrog", "sit", 1, 700, WL + 3) mob(cv, "bullfrog", "swell", 4, 1040, WL + 3)
  frog(cv, "idle", 1, 895, WL, false)
  cv:light(1152, 432, 330, { 0.95, 0.55, 0.22 }) shine(cv, 1152, 432, 150, 0.3)
  cv:light(560, 260, 1100, LIGHT)
  local out = cv:render(AMB)
  cv:water(out, WL, 0, 536, { 0.01, 0.025, 0.03 })
  cv:save(out, path)
end

pictures["2-water-scorpion"] = function(path)
  local cv = board("#33443f", "#18221f")
  local WL = 300
  reeds(cv, 0, 215, 250, 34, 210, ramp("#50624a #43553f #394a38"), 3)
  reeds(cv, 0, 640, 250, 40, 170, ramp("#33443f #2d3d3a"), 9)
  for y = 250, 359 do for x = 0, 639 do if y > 251 + noise(x * 0.05, 7) * 6 - (x < 230 and -80 or 0) then cv:px(x, y, ramp("#55563c #3a3c2d #282b21 #1c1f19")[clamp(floor(1 + (y - (x < 230 and 331 or 251)) / 10 + hash(x, y)), 1, 4)]) end end end
  -- waiting under the surface: only the breathing reed shows
  for y = WL / 2, 335 do for x = 0, 229 do cv:px(x, y, hex("#14312f"), 0.66, 0.2) end end
  for x = 0, 229 do cv:px(x, WL / 2, hex("#a9c9b8"), 0.6, 0.6) end
  mob(cv, "water-scorpion", "hide", 1, 160, WL + 197)
  frog(cv, "idle", 1, 356, 0 + WL)
  cv.s = 2 for x = 160, 196 do for y = 0, 3 do cv:px(x, WL / 2 + y, ramp("#8a7253 #6d583f #4c3c2c #33281e")[y + 1]) end end
  -- on guard, striking, and spent with its red back bare
  mob(cv, "water-scorpion", "guard", 1, 570, 504) mob(cv, "water-scorpion", "stroke", 2, 800, 504)
  mob(cv, "water-scorpion", "spent", 1, 1160, 504, true)
  frog(cv, "apex", 1, 960, 400, true) -- over the stroke
  cv:light(700, 300, 1100, LIGHT)
  cv:save(cv:render(AMB), path)
end

pictures["3-dragonfly"] = function(path)
  local cv = board("#56686b", "#26343a")
  reeds(cv, 0, 640, 360, 70, 150, ramp("#4b5f5c #415552 #384b4a"), 4)
  reeds(cv, 60, 130, 360, 9, 300, ramp("#6f7f52 #5b6b46"), 12)
  local function fly(tag, i, x, y, flip)
    mob(cv, "dragonfly", tag, i, x, y, flip)
    if tag == "carry" then local q = x + (flip and -11 or 11) cv:light(q, y + 42, 190, { 1, 0.6, 0.25 }) shine(cv, q, y + 42, 60, 0.8) end
  end
  fly("carry", 1, 470, 250) -- carrying one off
  fly("dive", 2, 860, 250) -- the stoop
  frog(cv, "rise", 1, 960, 430)
  shine(cv, 930, 372, 22) shine(cv, 1000, 352, 22) shine(cv, 1016, 402, 22)
  fly("carry", 2, 1080, 560, true)
  mob(cv, "dragonfly", "empty shell", 1, 172, 420) mob(cv, "dragonfly", "empty shell", 1, 226, 590)
  cv.s = 2 for y = 150, 359 do for q = 0, 2 do cv:px(74 + q, y, ramp("#8d9a62 #6f7f52 #4b5836")[q + 1]) end end
  for y = 240, 359 do for q = 0, 2 do cv:px(101 + q, y, ramp("#8d9a62 #6f7f52 #4b5836")[q + 1]) end end
  cv:light(640, 200, 1200, LIGHT)
  cv:save(cv:render(AMB), path)
end

pictures["aside-bell-spider"] = function(path)
  local cv = board("#1f4a50", "#0a1a22")
  for x = 0, 639 do for y = 0, 28 do cv:px(x, y, hex(y == 28 and "#b9d8cc" or "#33474a"), 1, 0.6) end end
  for i = 0, 7 do for y = 29, 300 do local x = 60 + i * 78 + y * 0.25 for q = 0, 14 do cv:px(x + q, y, hex("#7fb5ac"), 0.07 * (1 - y / 300), 0.6) end end end
  for i = 1, 34 do -- lily stems and long weed
    local x, top = hash(i, 3) * 640, i % 4 == 0 and 29 or 150 + hash(i, 4) * 130
    for y = top, 359 do local xx = x + sin(y * 0.03 + i) * 6 cv:px(xx, y, hex(i % 2 == 0 and "#24504a" or "#1b413f")) cv:px(xx + 1, y, hex("#173836")) if i % 4 ~= 0 and y % 5 == 0 then for q = 1, 7 do cv:px(xx + q * ((y / 5) % 2 == 0 and 1 or -1), y - q * 0.6, hex("#2c5c4e")) end end end
    if i % 4 == 0 then for q = -26, 26 do cv:px(x + q + 4, 28, hex("#4d7a4a")) cv:px(x + q + 4, 29, hex("#2a4a35")) end end
  end
  local function lamp(x, y, k) local b = Kit.cell(30, 30, 15, 15) spark(b, 0, 0, 5) cv:kit(b, x, y, false, 1) cv:light(x, y, 210 * k, { 0.95, 0.65, 0.32 }) shine(cv, x, y, 62 * k, 0.8) end
  -- her house: a bell of breath hung between the stems, with a shelf of small ones
  cv.s = 1
  for _, p in ipairs({ { 390, 231, 250, 58 }, { 390, 231, 560, 58 }, { 276, 380, 130, 460 }, { 504, 380, 640, 470 } }) do for i = 0, 300 do local t = i / 300 cv:px(p[1] + (p[3] - p[1]) * t, p[2] + (p[4] - p[2]) * t + sin(t * pi) * 8, hex("#d5ebe4"), 0.55, 0.5) end end
  cv.s = 2
  cv:kit(spider({}), 392, 330, false) lamp(306, 300, 0.8) lamp(478, 404, 0.7)
  bell(cv, 390, 420, 152, 1)
  -- the breaths she keeps
  for i, p in ipairs({ { 120, 500, 24 }, { 190, 560, 30 }, { 640, 500, 28 }, { 700, 590, 22 }, { 560, 600, 34 } }) do if i % 2 == 1 then lamp(p[1], p[2] - p[3] * 0.5, 0.45) end bell(cv, p[1], p[2], p[3], i) end
  -- one lent out: the frog walks the bottom in it; and her, swimming with a fresh one
  frog(cv, "idle", 1, 860, 622) bell(cv, 862, 630, 50, 4)
  local swim = { { { 20, 16 }, { 66, 44 }, { 112, 38 }, { 148, 52 } }, { { 14, -8 }, { 52, -52 }, { 104, -52 }, { 132, -74 } }, { { 8, 8 }, { -8, 46 }, { -56, 62 }, { -104, 52 } }, { { 4, 4 }, { -24, -44 }, { -80, -54 }, { -124, -38 } } }
  cv:kit(spider({ legs = swim }), 1030, 260)
  for i = 0, 5 do cv.s = 1 for a = 0, 40 do local r = 3 + i % 3 cv:px(930 - i * 13 + cos(a) * r, 190 - i * 19 + sin(a) * r, hex("#cfe8e2"), 0.8, 0.6) end cv.s = 2 end
  for y = 312, 359 do for x = 0, 639 do if y > 314 + noise(x * 0.03, 5) * 8 - 4 then cv:px(x, y, ramp("#38504a #263b39 #182a2b #101d20")[clamp(floor(1 + (y - 312) / 11 + hash(x, y)), 1, 4)]) end end end
  cv:light(640, 0, 1000, { 0.5, 0.62, 0.62 })
  cv:save(cv:render({ 0.62, 0.7, 0.72 }), path)
end

-- the pair in their web: spokes are dry, the beaded spiral sticks
pictures["4-spider-pair"] = function(path)
  local cv = board("#3c3b45", "#17161d")
  local WL = 640
  reeds(cv, 0, 640, 320, 80, 230, ramp("#3d3f49 #34363f #2c2d36"), 31)
  for y = 0, 320 do for x = 0, 639 do -- dusk in the middle, dark thicket round it
    local d = sqrt(((x - 330) / 330) ^ 2 + ((y - 130) / 190) ^ 2)
    cv:px(x, y, d < 0.85 and hex("#8a7f80") or hex("#0f0e13"), clamp(d < 0.85 and (0.85 - d) * 0.34 or (d - 0.85) * 1.1, 0, 0.8), 0.5)
  end end
  -- solid walls: two old trunks, floor to ceiling, to slide down and kick off
  local bark = ramp("#a39a80 #7f775f #5e5846 #434034 #2f2d28 #201f1f")
  for y = 0, 359 do for _, side in ipairs({ 0, 1 }) do
    local w = 48 + (noise(y * 0.02, side * 7 + 2) - 0.5) * 7
    for q = 0, w do -- q: how deep into the wood, from its face
      local x = side == 0 and w - q or 639 - w + q
      local groove = noise(q * 0.22 + side * 9, y * 0.014, 6)
      cv:px(x, y, bark[clamp(floor(1.6 + q / w * 2.6 + (groove - 0.5) * 5 + (hash(q, floor(y / 3)) - 0.5) * 0.8 + (q < 1 and -1 or 0)), 1, 6)])
    end
  end end
  cv.s = 1
  local hx, hy, N = 610, 262, 20
  local ends = {}
  for i = 0, N do -- where each spoke is tied: the frame of the web
    local a = (i % N) / N * 2 * pi + (hash(i % N, 5) - 0.5) * 0.12
    local c, q = cos(a), sin(a)
    ends[i] = { min(c > 0 and (1180 - hx) / max(c, 1e-4) or (100 - hx) / min(c, -1e-4), q > 0 and (592 - hy) / max(q, 1e-4) or (-6 - hy) / min(q, -1e-4)), c, q }
  end
  local dry, wet = hex("#8b8781"), hex("#dfe9e4")
  local function thread(x0, y0, x1, y1, sag, c, a, w, beads)
    local n = max(1, floor(sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)))
    for i = 0, n do
      local t = i / n
      local x, y = x0 + (x1 - x0) * t, y0 + (y1 - y0) * t + 4 * sag * t * (1 - t)
      for q = 0, w - 1 do cv:px(x, y + q, c, a, 0.35) end
      if beads and i % 9 == 4 then for u = -1, 1 do for v = -1, 1 do if abs(u) + abs(v) < 2 then cv:px(x + u, y + v + 1, hex(v < 0 and "#ffffff" or "#bfe0dc"), 1, 0.7) end end end end
    end
  end
  for i = 0, N - 1 do local e = ends[i] thread(hx, hy, hx + e[1] * e[2], hy + e[1] * e[3], 0, dry, 0.95, 3) end
  for i = 0, N - 1 do
    local a, b = ends[i], ends[i + 1]
    for ring = 1, 20 do
      local r = 40 + ring * 31
      local torn = (i >= 2 and i <= 4 and ring > 6 and ring < 10) or hash(i, ring) > 0.9 or (ring > 3 and ring % 4 == 0)
      if r < a[1] and r < b[1] and not torn then thread(hx + r * a[2], hy + r * a[3], hx + r * b[2], hy + r * b[3], ring * 0.9, wet, 0.72, 1, ring > 2) end
    end
  end
  -- the nursery: wrapped lights hung under the top
  for _, p in ipairs({ { 170, 96, 15 }, { 222, 134, 12 }, { 128, 160, 13 }, { 1050, 92, 14 }, { 1110, 142, 16 }, { 1000, 128, 11 } }) do
    thread(p[1], 0, p[1], p[2], 0, wet, 0.6, 1)
    local b = Kit.cell(60, 70, 30, 30)
    b:ellipse(0, 0, p[3], p[3] * 1.25, WRAP, { bias = -0.1, color = function(lx, ly) if lx * lx + ly * ly < p[3] * 1.6 then return GLOWS[3] end if (lx * 0.6 + ly + 60) % 6 < 1.2 then return WRAP[2] end if (ly - lx + 60) % 9 < 1.2 then return GLOWS[2] end end })
    b:outline(OUT, 1) cv:kit(b, p[1], p[2], false, glowLum)
    cv:light(p[1], p[2], 130, { 0.8, 0.5, 0.22 }) shine(cv, p[1], p[2], 44, 0.55)
  end
  -- the floor, a sagging sheet of silk over the water
  for x = 94, 1184 do
    local top = 590 + 14 * sin((x - 94) / 1090 * pi) + noise(x * 0.02, 3) * 4
    for y = 0, 15 do cv:px(x, top + y, WRAP[1] and hex(y < 2 and "#cfd3c8" or (x + y * 2) % 11 < 2 and "#a3a89f" or (x - y * 3) % 17 < 2 and "#8f958e" or "#5a5e5e"), y < 2 and 1 or 0.85 - y * 0.03, 0.1) end
    if hash(x, 9) > 0.97 then for y = 15, 15 + hash(x, 4) * 30 do cv:px(x, top + y, hex("#a3a89f"), 0.6) end end
  end
  -- him first, then the one thread that ties them together, then her
  local mx, my = 300, 392
  local gold = hex("#f3d28a")
  for w = 0, 1 do thread(mx - 34, my - 20 + w, 604, 170 + w, 54, gold, 1, 1) end
  mob(cv, "spider-pair", "he runs", 1, mx, my)
  cv:light(mx + 33, my + 10, 170, { 0.9, 0.55, 0.24 }) shine(cv, mx + 33, my + 10, 50, 0.7)
  mob(cv, "spider-pair", "she waits", 1, 612, 236)
  -- the frog, caught on a wet thread and pulling it out of shape
  local fx, fy = 872, 470
  for _, e in ipairs({ { 742, 398 }, { 1010, 408 }, { 768, 440 }, { 1002, 452 } }) do thread(e[1], e[2], fx + (e[1] < fx and -14 or 14), fy - 8, 6, wet, 0.95, 2, true) end
  frog(cv, "fall", 3, fx, fy, true)
  for i = -1, 1 do thread(fx + i * 9, fy - 30, fx + i * 34, fy - 74, 0, wet, 0.8, 1, true) end
  frog(cv, "wall", 1, 1164, 330) -- and on the wall
  cv:light(620, 240, 900, { 0.62, 0.58, 0.56 })
  local out = cv:render({ 0.55, 0.55, 0.62 })
  cv:water(out, WL, 0, 1280, { 0.015, 0.015, 0.025 })
  cv:save(out, path)
end

local function dusk()
  local cv = Cv.new(1280, 720)
  local sky = ramp("#e4d3b4 #c9c0ae #a3adab #7f979e #637f8b #4d6876 #3b5362")
  for y = 0, 359 do for x = 0, 639 do
    cv:px(x, y, sky[floor(clamp(1.5 + (1 - y / 330) * 6 + (noise(x * 0.005, y * 0.03, 2) - 0.5) * 1.6 + (hash(x, y) - 0.5) * 0.4, 1, 7))], 1, 0.75)
  end end
  return cv
end
pictures["5-heron"] = function(path)
  local cv = dusk()
  local WL = 640
  reeds(cv, 0, 640, 320, 90, 150, ramp("#8b9da0 #7e9196"), 2)
  reeds(cv, 0, 640, 320, 70, 210, ramp("#657d85 #5a727b"), 6)
  for y = 270, 320 do for x = 0, 639 do cv:px(x, y, hex("#c9c0ae"), (y - 270) / 50 * 0.45 * (0.5 + noise(x * 0.01, y * 0.06, 4)), 0.6) end end
  mob(cv, "heron", "stand", 1, 765, WL, true)
  shine(cv, 574, 390, 230, 0.36) cv:light(574, 390, 380, { 0.42, 0.22, 0.04 })
  reeds(cv, 420, 640, 322, 26, 230, ramp("#33454b #2b3b42"), 8) reeds(cv, 0, 60, 322, 10, 260, ramp("#33454b #2b3b42"), 21)
  for i, x in ipairs({ 132, 226 }) do for q = -30, 30 do cv:px(x + q, 319, hex("#6d8a58")) cv:px(x + q, 318, hex("#8bad62")) end end
  frog(cv, "idle", 1, 262, 636)
  cv:light(500, 200, 1300, LIGHT)
  local out = cv:render(AMB)
  cv:water(out, WL, 0, 1280, { 0.02, 0.03, 0.035 })
  cv:save(out, path)
end
local BARK = ramp("#a08c6c #7c6a50 #5a4c3b #3f362b #2b2621")
-- a floating log, in scenery pixels; split: where a blow has cracked it
local function log(cv, x0, x1, y0, split)
  for x = x0, x1 do for y = 0, 24 do
    local top = y0 + noise(x * 0.05, 3) * 5
    local crack = split and abs(x - split + (noise(y * 0.3, 4) - 0.5) * 9) < 5 - y * 0.12 and y > 3
    cv:px(x, top + y, crack and hex("#17120f") or BARK[clamp(floor(1 + y / 6 + noise(x * 0.04, y * 0.5, 8) * 2 - 0.4), 1, 5)])
  end end
end
-- the heron's pool at dusk; draw puts her and the frog in it. light, amb: how dark it is
local function pool(path, seed, draw, light, amb)
  local cv, WL = dusk(), 660
  reeds(cv, 0, 640, 330, 100, 220, ramp("#7e9196 #657d85 #5a727b"), seed)
  draw(cv, WL)
  cv:light(500, 200, 1300, light or LIGHT)
  local out = cv:render(amb or AMB)
  cv:water(out, WL, 0, 1280, { 0.02, 0.03, 0.035 })
  cv:save(out, path)
end
pictures["6-heron-strike"] = function(path) pool(path, 15, function(cv, WL)
  mob(cv, "heron-stab", "stuck", 2, 1008, WL, true) shine(cv, 806, 420, 200, 0.3)
  log(cv, 120, 420, 310, 294)
  cv.s = 2 for i = 1, 16 do local a = -pi * hash(i, 2) local d = 14 + 34 * hash(i, 3) for q = 0, 3 do cv:px(294 + cos(a) * d + q, 308 + sin(a) * d * 0.9 + (i % 2) * q * 0.5, BARK[1 + i % 3]) end end
  frog(cv, "run", 3, 610, 540) -- up the bill
end) end
pictures["7-heron-stomp"] = function(path) pool(path, 31, function(cv, WL)
  mob(cv, "heron-stomp", "wave", 1, 860, WL, true) shine(cv, 670, 420, 200, 0.3)
  log(cv, 60, 190, 320) frog(cv, "apex", 1, 540, 520)
end) end
pictures["8-heron-sweep"] = function(path) pool(path, 47, function(cv, WL)
  mob(cv, "heron-sweep", "sweep", 1, 900, WL, true)
  log(cv, 40, 170, 320) frog(cv, "rise", 1, 430, 470, true)
end) end
pictures["9-heron-canopy"] = function(path) pool(path, 63, function(cv, WL)
  mob(cv, "heron-canopy", "night", 2, 860, WL, true)
  cv:light(655, 430, 330, { 0.75, 0.42, 0.12 }) shine(cv, 655, 430, 260, 0.6)
  log(cv, 210, 330, 320) frog(cv, "idle", 1, 520, 640)
end, { 0.1, 0.11, 0.14 }, { 0.17, 0.19, 0.27 }) end
pictures["10-heron-fly-by"] = function(path) pool(path, 79, function(cv, WL)
  mob(cv, "heron-fly-by", "fly", 1, 700, WL - 40) shine(cv, 910, 390, 180, 0.3)
  log(cv, 40, 600, 322) frog(cv, "run", 3, 1010, 644)
end) end

-- the stoat's warren: a chamber in the earth cut open, two bare walls and a flat floor, and her tunnels all round it.
-- In scenery pixels: the room, and the tunnels as points from mouth to mouth. night: the shaft of day is gone
local SOIL = ramp("#6e5844 #574536 #43352b #322823 #261f1d")
local ROOM = { x0 = 112, x1 = 528, y0 = 62, y1 = 300 }
local TUNNELS = {
  { { 112, 268 }, { 84, 268 }, { 52, 236 }, { 48, 170 }, { 76, 124 }, { 112, 118 } },
  { { 528, 268 }, { 556, 268 }, { 588, 236 }, { 592, 170 }, { 564, 124 }, { 528, 118 } },
  { { 48, 170 }, { 40, 90 }, { 90, 34 }, { 200, 26 }, { 236, 62 } }, { { 592, 170 }, { 600, 90 }, { 550, 34 }, { 440, 26 }, { 404, 62 } },
  { { 52, 236 }, { 60, 322 }, { 130, 342 }, { 210, 336 }, { 224, 300 } }, { { 588, 236 }, { 580, 322 }, { 510, 342 }, { 430, 336 }, { 416, 300 } },
  { { 210, 336 }, { 320, 346 }, { 430, 336 } },
}
local function warren(path, night, draw)
  local cv, open = Cv.new(1280, 720), {}
  local function carve(x, y, d) local k = y * 640 + x if x >= 0 and x < 640 and y >= 0 and y < 360 and d < (open[k] or 9) then open[k] = d end end
  for _, t in ipairs(TUNNELS) do
    local pts = {} for i, p in ipairs(t) do pts[i] = { p[1], p[2], 1 } end
    for _, p in ipairs((smooth(pts, 40))) do
      local r = 13 + noise(p[1] * 0.06, p[2] * 0.06, 5) * 3
      for y = -17, 17 do for x = -17, 17 do local d = sqrt(x * x + y * y) / r if d < 1 then carve(floor(p[1] + x), floor(p[2] + y), d) end end end
    end
  end
  for y = 0, 359 do for x = 0, 639 do
    local wob = (noise(x * 0.07, y * 0.07, 9) - 0.5) * 5
    local arch = ROOM.y0 + ((x - 320) / 208) ^ 4 * 46 + wob -- the roof comes down at the corners
    local room = x > ROOM.x0 + wob * 0.4 and x < ROOM.x1 + wob * 0.4 and y > arch and y < ROOM.y1
    local n = noise(x * 0.04, y * 0.09, 3) + (hash(x, y) - 0.5) * 0.12
    if room then cv:px(x, y, ramp("#3a3029 #332a25 #2c2421")[clamp(floor(1 + n * 3), 1, 3)])
    elseif open[y * 640 + x] then cv:px(x, y, hex(open[y * 640 + x] > 0.84 and "#2f2521" or open[y * 640 + x] > 0.6 and "#1e1816" or "#171211"))
    else
      local edge = y >= ROOM.y1 and x > ROOM.x0 and x < ROOM.x1 and y - ROOM.y1 < 3 or y < ROOM.y1 and (abs(x - ROOM.x0) < 4 or abs(x - ROOM.x1) < 4) and y > arch - 3
      cv:px(x, y, SOIL[edge and 1 or clamp(floor(2 + n * 3.4), 2, 5)])
      if hash(floor(x / 4), floor(y / 3)) > 0.988 then cv:px(x, y, hex("#8a7a66")) end
    end
  end end
  -- roots, thin, from the roof: the meadow is up there
  for i = 1, 26 do
    local x, len = 130 + hash(i, 5) * 380, 12 + hash(i, 6) ^ 2 * 62
    for k = -14, len do local xx = x + sin(k * 0.12 + i) * 3 cv:px(xx, 66 + k, hex(k > len * 0.6 and "#7d6b52" or "#5f4f3d")) if k < len * 0.5 then cv:px(xx + 1, 66 + k, hex("#4a3d30")) end end
  end
  if not night then for y = 0, 299 do local w = 15 + y * 0.16 for x = floor(320 - w), floor(320 + w) do -- a shaft up to the day
    cv:px(x, y, hex("#c9c59f"), y < 60 and 0.75 or 0.13 + 0.62 * max(0, 1 - (y - 60) / 60) ^ 2)
  end end end
  draw(cv, 600)
  if not night then cv:light(640, 120, 520, { 0.42, 0.42, 0.34 }) cv:light(640, 560, 480, { 0.3, 0.3, 0.24 }) end
  cv:save(cv:render(night and { 0.42, 0.42, 0.5 } or { 0.8, 0.78, 0.78 }), path)
end
-- her light, wherever she is
local function lamp(cv, x, y, k) cv:light(x, y, 250 * k, { 0.62, 0.4, 0.15 }) shine(cv, x, y, 90, 0.5 * k) end
pictures["11-stoat"] = function(path) warren(path, false, function(cv, G)
  mob(cv, "stoat-bow", "bow", 2, 800, G, true) lamp(cv, 787, G - 72, 0.8) frog(cv, "idle", 1, 480, G)
end) end
pictures["12-stoat-wall"] = function(path) warren(path, false, function(cv, G)
  mob(cv, "stoat-wall", "climb", 2, 1054, 480) mob(cv, "stoat-wall", "kick", 2, 1010, 330) lamp(cv, 857, 246, 1)
  frog(cv, "fall", 1, 560, 470)
end) end
pictures["13-stoat-tunnels"] = function(path) warren(path, false, function(cv, G)
  mob(cv, "stoat-burrow", "tail", 2, 448, G) mob(cv, "stoat-dig", "dig", 1, 640, 706) lamp(cv, 700, 700, 1.1)
  frog(cv, "idle", 1, 610, G, true)
end) end
pictures["14-stoat-flurry"] = function(path) warren(path, true, function(cv, G)
  mob(cv, "stoat-white-flurry", "hang", 2, 780, 420) lamp(cv, 780, 350, 1.3) mob(cv, "stoat-white-flurry", "spin", 1, 420, 520, true)
  lamp(cv, 344, 472, 0.9) frog(cv, "run", 1, 640, G)
end) end
pictures["15-stoat-asleep"] = function(path) warren(path, true, function(cv, G)
  mob(cv, "stoat-asleep", "sleep", 1, 660, G) lamp(cv, 676, G - 23, 0.9) frog(cv, "idle", 1, 560, G)
end) end

-- the regular mobs, in concept/mobs/small
for n, f in pairs(require("small")({ Cv = Cv, frog = frog, mob = mob, shine = shine, reeds = reeds })) do pictures["small/" .. n] = f end

function love.load(args)
  local names = {}
  for n in pairs(pictures) do if not args[1] or n:find(args[1], 1, true) then names[#names + 1] = n end end
  table.sort(names)
  for _, n in ipairs(names) do pictures[n]("concept/mobs/" .. n .. ".png") end
  love.event.quit()
end

-- Paints the concept art for the Cradlewood into concept/cradlewood. Run from the repository root:
--   love tools/conceptGen          all pictures
--   love tools/conceptGen hush     only those with the word in their name
package.path = "tools/?.lua;tools/conceptGen/?.lua;tools/cradlewoodGen/?.lua;" .. package.path
local Cv, Kit, H = require("canvas"), require("bugKit"), require("creatures")
local ramp, hex, clamp, hash = Cv.ramp, Cv.hex, Cv.clamp, Cv.hash
local noise, floor, min, max, abs, sin, cos, sqrt, pi = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.pi

local WARM, WARMG = { 1.5, 0.95, 0.42 }, { 1, 0.62, 0.22 }
local BARK = ramp("#c9cbbd #a3a79d #7e847f #5f6666 #464d51 #32383f #22272e")     -- silver willow bark
local BOUGH = ramp("#878b84 #646a69 #4a5154 #363d43 #282f36 #1f252b #191e24")
local LEAVES = ramp("#d8dc8a #b3bf6b #88994f #62773f #445a37 #2e4232 #1f2f2b")
local ROOT = ramp("#a3a08f #7d7c70 #5a5c57 #40444400 #2b3034")
ROOT = ramp("#a3a08f #7d7c70 #5a5c57 #404444 #2b3034")
local THREAD = hex("#d9dccb")

local function frogSheet()
  local f = assert(io.open("sprites/player/frog.png", "rb"))
  local d = love.image.newImageData(love.filesystem.newFileData(f:read("*a"), "frog.png")) f:close()
  return d, dofile("sprites/player/frog.lua")
end
-- the frog; x, y: its feet
local function frog(cv, anim, frame, x, y, flip)
  local img, art = frogSheet()
  local ox = flip and art.cellW - 1 - art.originX or art.originX
  local i, cols = art.anims[anim].first + frame - 2, img:getWidth() / art.cellW
  cv:sprite(img, i % cols * art.cellW, math.floor(i / cols) * art.cellH, art.cellW, art.cellH, x - ox, y - art.originY, flip)
end
local function glowLum(h) return H.GLOW[h] and 1 or 0 end

-- a trailing willow twig with narrow leaves in pairs
local function strand(cv, x, y, len, rmp, s, bright)
  local sway = (hash(s, 1) - 0.5) * 10
  for k = 0, len do
    local t = k / len
    local xx, yy = x + sway * t * t + sin(k * 0.06 + s) * 1.2, y + k
    cv:px(xx, yy, rmp[5])
    if k % 3 == 0 and k > 3 then
      local d = (k / 3) % 2 == 0 and 1 or -1
      local l = clamp(3 + t * 2.4 - (bright or 0) + (hash(k, s) - 0.5) * 2.4, 1, #rmp)
      for q = 1, 4 + (1 - t) * 2 do cv:px(xx + d * q * 0.55, yy + q, rmp[floor(clamp(l + (q > 3 and 1 or 0), 1, #rmp))]) end
    end
  end
end
-- a curtain of them. cut(x): how low it hangs
local function curtain(cv, x0, x1, y, cut, rmp, seed, gap, bright)
  for x = x0, x1, gap do
    local n = noise(x * 0.035, seed * 3.1)
    local len = cut(x) * (0.55 + 0.6 * n) * (0.75 + 0.4 * hash(x, seed))
    if n > 0.2 then strand(cv, x + hash(x, seed + 2) * 2, y + hash(x, seed + 4) * 8, len, rmp, x * 0.7 + seed, bright) end
  end
end
-- a standing trunk, from its top down to y1. flare: how much it spreads at the foot
local function bole(cv, x, top, y1, w, rmp, seed, flare, flat)
  for y = top, y1 do
    local f = math.exp((y - y1) / (w * 1.1 + 8)) * (flare or 1)
    local hw = w * (0.82 + 0.18 * (y - top) / (y1 - top) + f) + (noise(y * 0.04, seed) - 0.5) * w * 0.22
    local mid = x + sin(y * 0.013 + seed) * w * 0.25
    for xx = floor(mid - hw), floor(mid + hw) do
      local u = (xx - mid) / hw
      local jag = y - top < 14 and hash(xx, seed) * 12 > y - top
      if not jag then
        local flute = noise(u * w * 0.16 + seed * 9, y * 0.011 + u * f * 2, 11) -- deep grooves running up
        local grain = noise(xx * 0.55, y * 0.05, seed)
        local l = flat and 2 + u * 0.8 or 2.3 + abs(u + 0.35) * 2.6 + (0.5 - flute) * 5.5 + (grain - 0.5) * 2.2
        if abs(u) > 0.94 then l = l + 1 end
        cv:px(xx, y, rmp[floor(clamp(l + 0.5, 1, #rmp))])
      end
    end
  end
end
local function branch(cv, x, y, a, len, r, rmp, seed, depth)
  local px, py = x, y
  for i = 0, len do
    local t = i / len
    a = a + (noise(i * 0.06, seed) - 0.5) * 0.09
    px, py = px + cos(a), py + sin(a)
    local rr = r * (1 - t * 0.8)
    if rr < 0.8 then cv:px(px, py, rmp[min(#rmp, 3)]) else cv:ball(px, py, rr, rr, rmp) end
    if depth > 0 and i > len * 0.25 and hash(i, seed) < 0.05 then branch(cv, px, py, a + (hash(i, seed + 1) > 0.5 and 1 or -1) * (0.5 + hash(i, seed + 2) * 0.5), len * 0.45, rr * 0.7, rmp, seed + i, depth - 1) end
  end
end

-- a cradle in a scene, on its thread, with its light. x, y in screen pixels: the middle of its top
local function cradle(cv, x, y, r, o)
  o = o or {}
  local s = cv.s cv.s = 1
  for yy = o.top or 0, y do cv:px(x + sin(yy * 0.02 + x) * 1.2, yy, THREAD, 0.75, 0.25) end
  cv.s = s
  local b = Kit.cell(r * 4 + 40, r * 4 + 40, r * 2 + 20, 16)
  H.cradle(b, 0, 0, r, o) b:outline("#0a0b0e", 1)
  cv:kit(b, x, y, false, glowLum)
  if not o.open then cv:light(x, y + r * 1.5, r * (o.reach or 9), { 1.05, 0.64, 0.28 }, r * 2.6, { 0.42, 0.25, 0.09 }) end
end
-- a small one far off: a drop of light with a few dark bars
local function farCradle(cv, x, y, r, k, top)
  for yy = top or 0, y do cv:px(x, yy, hex("#59666a"), 0.45) end
  for yy = 0, r * 2.6 do local w = r * sin(pi * (0.1 + 0.9 * yy / (r * 2.6)) ^ 0.8)
    for q = -floor(w), floor(w) do cv:px(x + q, y + yy, (yy + q) % 3 == 0 and hex("#5a3d26") or hex(k > 0.6 and "#f4b455" or "#b98346"), 1, 0.55 + 0.45 * k) end
  end
  cv:glow(x * cv.s, (y + r * 1.3) * cv.s, r * 11, { 0.6, 0.34, 0.11 }, k)
end

local pictures = {}

-- 1. the picture of the area: every light hangs twice
pictures["1-black-mirror"] = function(path)
  local cv = Cv.new(1280, 720)
  local W, HH, WL = 640, 360, 232
  local SKATERS = { 200, 452, 704 }
  local sky = ramp("#dfe6cf #b9cdbf #93b1ae #6f9299 #527682 #3b5b6b #2a4455 #1f3343")
  local mx, my = 236, 92
  for y = 0, WL do for x = 0, W - 1 do
    local d = sqrt((x - mx) ^ 2 + ((y - my) * 1.15) ^ 2)
    local l = 3.5 + d / 110 - (y / WL) ^ 2 * 1.7 + (noise(x * 0.006, y * 0.022, 2) - 0.5) * 2 + (hash(x, y) - 0.5) * 0.5
    cv:px(x, y, sky[floor(clamp(l + 0.5, 1, 8))], 1, 0.75)
    if d < 27 then cv:px(x, y, hex(noise(x * 0.09, y * 0.09, 3) > 0.62 and "#e3e6cc" or "#f5f4dc"), 1, 1) end
  end end
  cv:glow(mx * 2, my * 2, 260, { 0.1, 0.12, 0.09 })
  -- drowned trees in three depths, each darker
  local far = {
    { n = 19, w = 3, c = ramp("#8faaa8 #86a3a3 #7c9a9c"), top = 40, v = 70 },
    { n = 12, w = 6, c = ramp("#6b888d #5e7b82 #516d76"), top = 10, v = 90 },
    { n = 7, w = 11, c = ramp("#4d6770 #405862 #354b56 #2c404b"), top = -10, v = 60 },
  }
  for d, L in ipairs(far) do
    for i = 0, L.n do
      local x = (i + 0.5 + (hash(i, d * 7) - 0.5) * 0.8) * W / L.n
      local top = L.top + hash(i, d * 9) * L.v
      if not (d == 3 and abs(x - mx) < 60) and not (d == 3 and x > 380) then
        bole(cv, x, floor(top), WL, L.w * (0.7 + hash(i, d) * 0.6), L.c, i + d * 20, 0.7, d < 3)
        for k = 1, 3 + d do
          local dir = hash(i * 9 + k, d) > 0.5 and 1 or -1
          branch(cv, x, top + 8 + hash(k, i + d) * 80, dir > 0 and -0.6 or -pi + 0.6, 16 + d * 13 * hash(k, i), L.w * 0.4, L.c, i * 31 + k + d * 7, 1)
        end
        if hash(i, d * 3) > 0.45 and abs(x - mx) > 62 then curtain(cv, floor(x - 22 - d * 9), floor(x + 22 + d * 9), floor(top - 10), function() return 60 + d * 26 end, d == 3 and ramp("#7f9470 #6b8165 #58705c #476054 #384f4b") or ramp("#93ab9b #86a095 #78958e #6b8a88 #5f7f80"), i + d, d == 3 and 5 or 7) end
      end
    end
    for y = WL - 46, WL do for x = 0, W - 1 do -- mist on the water between them
      local m = (y - WL + 46) / 46 * (0.55 - d * 0.09) * (0.5 + noise(x * 0.012, y * 0.06, d * 5))
      cv:px(x, y, sky[4], clamp(m, 0, 0.7), 0.6)
    end end
    for i = 1, 12 do
      local x = hash(i, d * 41) * W
      if abs(x - mx) > 34 then farCradle(cv, floor(x), floor(60 + hash(i, d * 43) * 120), d, 0.35 + 0.2 * d, floor(hash(i, d * 47) * 20)) end
    end
  end
  -- the great willow
  local gx = 500
  curtain(cv, 350, 640, -6, function(x) return 130 + 50 * sin(x * 0.03) end, ramp("#8a9c62 #728557 #5b6f4d #485c45 #384b3f #2b3b37"), 4, 3)
  for i, a in ipairs({ -2.75, -2.45, -0.5, -0.75, -2.0 }) do branch(cv, gx + cos(a) * 30, 62 - i * 5, a, 150, 15, BOUGH, i * 5, 0) end
  bole(cv, gx, -10, WL, 52, BARK, 2.6, 0.75)
  for i = 0, 8 do -- its roots, going down into the water
    local x0, d = gx - 66 + i * 16.5, (i - 4) / 4
    local reach, y0 = d * (26 + hash(i, 5) * 34), WL - 30 + hash(i, 6) * 10
    cv:stroke(function(t) return x0 + reach * t ^ 0.8 + sin(t * 5 + i) * 3, y0 + (WL + 4 - y0) * t ^ 1.3 end, 9, 4 + hash(i, 7) * 3, BOUGH, 70)
  end
  -- the hole high in its side, with light in it
  for y = -15, 15 do for x = -10, 10 do
    local d = (x / 9.5) ^ 2 + (y / 14.5) ^ 2
    if d < 1.35 then cv:px(gx - 14 + x, 92 + y, d < 1 and hex(y > 2 and "#e79a45" or "#7c4a26") or BARK[2], 1, d < 1 and 1 or 0) end
  end end
  cv:light((gx - 14) * 2, 190, 150, WARM, 70, { 0.8, 0.45, 0.16 })
  -- its leaves in front, parted around the trunk
  curtain(cv, 392, 640, -8, function(x) return abs(x - gx) < 42 and 40 or 150 + 26 * sin(x * 0.05) end, LEAVES, 8, 3, 0.4)
  curtain(cv, 0, 150, -8, function(x) return 150 - x * 0.85 end, LEAVES, 12, 3, -0.6)
  cv:light(mx * 2, my * 2, 900, { 0.12, 0.16, 0.18 })
  -- the cradles in play, and three skaters in a row
  for _, c in ipairs({ { 190, 236, 19 }, { 384, 130, 22 }, { 566, 250, 20 }, { 716, 110, 23 }, { 812, 262, 19 }, { 1178, 210, 22 } }) do cradle(cv, c[1], c[2], c[3], { reach = 11 }) end
  for _, x in ipairs(SKATERS) do
    cv:kit(H.skater(), x, WL * 2 - 1, false, glowLum)
    cv:light(x, WL * 2 - 24, 95, { 0.5, 0.52, 0.44 })
  end
  frog(cv, "fall", 5, 452, 372)
  cv:light(452, 356, 130, { 0.85, 0.82, 0.7 })
  local out = cv:render({ 0.5, 0.56, 0.64 })
  cv:water(out, WL * 2, 0, 1280, { 0.012, 0.026, 0.034 })
  for _, x in ipairs(SKATERS) do -- dimples under the feet
    for _, d in ipairs({ -84, 74, -62, 54 }) do
      for q = -13, 13 do for r = 0, 1 do
        local i = ((WL * 2 + 3 + floor(abs(sin(q / 13 * 1.57)) * -2) + r * 5) * 1280 + floor(x + d + q * (1 - r * 0.4))) * 3
        for k = 0, 2 do out[i + k] = out[i + k] + 0.16 end
      end end
    end
  end
  -- the near bank, dark
  local fg = Cv.new(1280, 720)
  for x = 0, 200 do
    local top = 318 + (x / 200) ^ 2 * 40 + noise(x * 0.05, 3) * 10
    for y = floor(top), HH - 1 do fg:px(x, y, ROOT[floor(clamp(2.2 + (y - top) * 0.22 + (hash(x, y) - 0.5) * 0.8 + (noise(x * 0.2, y * 0.06, 4) - 0.5) * 3, 1, 5))]) end
  end
  for i = 0, 6 do fg:stroke(function(t) return 10 + i * 27 + t * 46, 322 + i * 5 + sin(t * 3 + i) * 5 + t * t * 26 end, 4, 1.5, ROOT, 50) end
  Cv.over(out, fg, fg:render({ 0.3, 0.35, 0.42 }))
  cv:save(out, path)
end

-- the inside of the willow's foot: smooth wood, hanging lights, a woven floor over water.
-- torn: holes in the floor { from, to } in screen pixels; lights: how many cradles still hang
local FLOOR, SIDE = 566, 64
local function room(o)
  local cv = Cv.new(1280, 720)
  local W, HH = 640, 360
  local wood = ramp("#8d8b7f #716f67 #585853 #444643 #343736 #272a2c #1c1f23")
  for y = 0, HH - 1 do for x = 0, W - 1 do
    local u = (x - 320) / 320
    local bow = noise(x * 0.018, y * 0.005, 3) * 34
    local l = 4.3 + abs(u) ^ 1.6 * 1.6 + sin((x + bow) * 0.34) * 0.7 + (noise(x * 0.5, y * 0.018, 6) - 0.5) * 2 + (noise(x * 0.012, y * 0.01, 9) - 0.5) * 2 - max(0, 1 - y / 150) * max(0, 1 - abs(x - 320) / 80) * 2.4
    cv:px(x, y, wood[floor(clamp(l + 0.5, 1, 7))])
  end end
  -- tied up in their hundreds: rows behind rows
  for d = 1, 3 do
    for i = 0, ({ 64, 40, 22 })[d] do
      if hash(i, d * 5) < (o.lights or 1) then
        local x = 40 + hash(i, d * 3) * 560
        farCradle(cv, floor(x), floor(14 + hash(i, d * 7) ^ 1.3 * (90 + 45 * abs(x - 320) / 280)), d + (d == 3 and 1 or 0), 0.1 + d * 0.16)
      end
    end
  end
  for i = 1, 40 do -- silk strung across, high up
    local x0, x1, y = hash(i, 91) * W, hash(i, 92) * W, hash(i, 93) * 60
    for q = 0, 80 do local t = q / 80 cv:px(x0 + (x1 - x0) * t, y + sin(t * pi) * 26, THREAD, 0.22) end
  end
  -- the walls
  local sw = SIDE / 2
  for y = 0, HH - 1 do for _, d in ipairs({ 0, 1 }) do
    local edge = sw + (noise(y * 0.03, d * 7 + 1) - 0.5) * 9
    for x = 0, floor(edge) do
      local xx = d == 0 and x or W - 1 - x
      local l = 5.6 - x / edge * 3.2 + (0.5 - noise(x * 0.28, y * 0.02, d * 5)) * 3.4
      cv:px(xx, y, x > edge - 1.5 and BARK[2] or BARK[floor(clamp(l + 0.5, 1, 7))])
    end
  end end
  return cv
end
local function mat(cv, torn)
  local straw = ramp("#d3c79a #ad9f76 #857a5b #5f5843 #403d32 #2a2a26")
  local function hole(x) for _, h in ipairs(torn or {}) do if x * 2 > h[1] + hash(x, 5) * 14 and x * 2 < h[2] - hash(x, 6) * 14 then return true end end end
  for x = 26, 613 do if not hole(x) then
    for y = 0, 13 do
      local over = (floor(x / 5) + floor(y / 2)) % 2 == 0 -- reeds laid across, over and under the uprights
      local l = (over and 1.1 + (y % 2) * 0.9 or 2.9) + abs((x % 5) - 2) * 0.3 + y * 0.12 + (hash(x, floor(y / 2)) - 0.5) * 1.1
      cv:px(x, FLOOR / 2 + y, y == 0 and straw[1] or straw[floor(clamp(l + 0.5, 1, 6))])
    end
    if hash(x, 3) > 0.8 then for q = 0, hash(x, 4) * 12 do cv:px(x + q * 0.2, FLOOR / 2 + 14 + q, straw[4]) end end
  end end
  for _, h in ipairs(torn or {}) do for _, e in ipairs(h) do for k = 1, 6 do -- frayed ends
    local d = e == h[1] and 1 or -1
    cv:stroke(function(t) return e / 2 + d * (4 + t * (5 + k * 2)), FLOOR / 2 + k * 2 + t * t * (4 + k * 2) end, 0.9, 0.5, straw, 14)
  end end end
end

-- 3. she sees you, and lifts a claw to her mouth
pictures["3-her-room"] = function(path)
  local cv = room({})
  for _, c in ipairs({ { 214, 250, 22 }, { 356, 96, 24 }, { 884, 70, 22 }, { 966, 262, 23 }, { 1104, 150, 20 } }) do cradle(cv, c[1], c[2], c[3], { reach = 10 }) end
  mat(cv)
  for yy = 0, 168 do cv.s = 1 cv:px(642, yy, THREAD, 1, 0.6) cv:px(643, yy, THREAD, 0.5, 0.4) end
  cv.s = 2
  cradle(cv, 520, 226, 22, { reach = 9 })
  cv:kit(H.hush({ pose = "shh", bend = 26 }), 628, 226, false, glowLum)
  cv:light(660, 300, 330, { 0.62, 0.6, 0.54 })
  cv:light(640, 0, 420, { 0.4, 0.5, 0.56 })
  for i = 0, 9 do -- the door of threads, behind the frog
    cv.s = 1 for y = 330, FLOOR do cv:px(1196 + i * 3 + sin(y * 0.03 + i) * 2, y, THREAD, 0.6, 0.15) end cv.s = 2
  end
  frog(cv, "idle", 1, 1010, FLOOR, true)
  cv:light(1010, FLOOR - 20, 190, { 0.8, 0.78, 0.66 }) cv:light(500, FLOOR, 420, { 0.4, 0.34, 0.24 })
  for i, p in ipairs({ { 1046, 506 }, { 1064, 480 }, { 1036, 472 } }) do cv:light(p[1], p[2], 90, { 0.5, 0.6, 0.2 }, 22, { 0.8, 0.95, 0.35 }) cv:glow(p[1], p[2], 8, { 1, 1, 0.8 }) end
  local out = cv:render({ 0.34, 0.38, 0.47 })
  cv:water(out, FLOOR + 62, 60, 1220, { 0.01, 0.02, 0.028 })
  cv:save(out, path)
end

-- 4. the end of the fight: nothing left to hit, only a knot to untie
pictures["4-the-last-cradle"] = function(path)
  local torn = { { 150, 330 }, { 520, 760 }, { 960, 1090 } }
  local cv = room({ lights = 0.3 })
  for _, c in ipairs({ { 236, 452, 22 }, { 1020, 430, 23 } }) do cradle(cv, c[1], c[2], c[3], { open = true }) end
  mat(cv, torn)
  -- she hangs from the left wall by one claw, head down towards what she holds
  local b = H.bare({
    side = -1, headRot = 0.42, hx = 10, hy = 2,
    body = function(t) return -92 + 24 * sin(t * 2.2) + t * 68, 92 - t * 128 + sin(t * pi) * -14 end,
    far = { { { -24, -22 }, { -78, -66 }, { -128, -92 }, curl = -1.6 } },
    near = { { { -14, -12 }, { 34, 14 }, { 82, -12 }, curl = -0.4 }, { { -24, 4 }, { 24, 46 }, { 76, 34 }, curl = -0.3 } },
    cradle = { 96, -22, 23 },
  })
  cv:kit(b, 196, 262, false, glowLum)
  cv:light(292, 276, 420, WARM, 90, { 0.85, 0.5, 0.18 })
  cv:light(640, -20, 560, { 0.42, 0.55, 0.62 })
  frog(cv, "idle", 1, 420, FLOOR, true)
  cv:light(420, FLOOR - 20, 150, { 0.75, 0.74, 0.64 })
  for i, p in ipairs({ { 446, 506 }, { 468, 482 }, { 438, 468 } }) do cv:light(p[1], p[2], 90, { 0.5, 0.6, 0.2 }, 22, { 0.8, 0.95, 0.35 }) cv:glow(p[1], p[2], 8, { 1, 1, 0.8 }) end
  for i = 1, 26 do -- what is left of her bag
    local x, r = 780 + hash(i, 3) * 170, hash(i, 4) * 0.6 - 0.3
    cv.s = 1 cv:stroke(function(t) return x + t * 46 * cos(r), FLOOR - 4 - hash(i, 5) * 22 * (1 - abs(x - 860) / 100) + t * 46 * sin(r) * 0.4 end, 3.2, 2, BARK, 50) cv.s = 2
  end
  local out = cv:render({ 0.28, 0.32, 0.42 })
  cv:water(out, FLOOR + 62, 60, 1220, { 0.012, 0.024, 0.034 })
  cv:save(out, path)
end

local function board(w, h)
  local cv = Cv.new(w, h)
  for y = 0, h / 2 - 1 do for x = 0, w / 2 - 1 do
    local v = 0.112 + 0.05 * (1 - abs(y / h * 4 - 1)) + (noise(x * 0.01, y * 0.012, 2) - 0.5) * 0.03 + (hash(x, y) - 0.5) * 0.006
    cv:px(x, y, { v * 0.92, v * 1.12, v * 1.24 })
  end end
  return cv
end

-- 2. Hush: the shhh, rocking, the bag coming apart, and what is inside it
pictures["2-hush"] = function(path)
  local cv = board(1480, 860)
  local function thread(x, y) cv.s = 1 for yy = 0, y do cv:px(x, yy, THREAD, 0.8, 0.3) end cv.s = 2 end
  thread(214, 140) thread(586, 140) thread(920, 140)
  cv:kit(H.hush({ pose = "shh" }), 200, 180, false, glowLum)
  cv:kit(H.hush({ pose = "rock", bend = -30 }), 560, 180, false, glowLum)
  cv:light(652, 200, 260, WARM, 70, { 0.7, 0.42, 0.15 })
  cv:kit(H.hush({ pose = "reach", layers = 2, bend = 34 }), 900, 180, false, glowLum)
  cv:kit(H.hush({ pose = "spent", layers = 1, bend = 10 }), 1250, 180, false, glowLum)
  cv:kit(H.bare({ side = 1, headRot = 0.05, hx = 16, hy = -12,
    body = function(t) return -120 + t * 190, 20 - 26 * max(0, sin((t - 0.12) * 4.4)) - max(0, t - 0.75) * 60 end,
    near = { { { 60, 4 }, { 74, 22 }, { 88, 34 } }, { { 40, 10 }, { 52, 26 }, { 64, 36 } }, { { 72, -8 }, { 104, 4 }, { 120, 22 } } } }), 240, 700, false, glowLum)
  -- clinging to a trunk, about to kick off
  for y = 470, 859 do for x = 560, 628 do cv.s = 1 cv:px(x, y, BARK[floor(clamp(2 + (x - 560) / 68 * 2.5 + (0.5 - noise(x * 0.12, y * 0.01, 4)) * 5, 1, 7))]) end end cv.s = 2
  cv:kit(H.bare({ side = -1, headRot = -0.5, hx = 12, hy = -14,
    body = function(t) return -2 + 20 * sin(t * 3.4) + max(0, t - 0.6) * 30, 96 - t * 150 end,
    far = { { { 14, -44 }, { -10, -84 }, { -40, -96 }, curl = -1.4 } },
    near = { { { 10, -30 }, { -14, -48 }, { -38, -40 }, curl = 1.6 }, { { 16, -42 }, { 52, -30 }, { 74, -58 }, curl = -0.6 } } }), 668, 690, false, glowLum)
  -- her face, close
  local f = Kit.cell(440, 420, 200, 220)
  for i = -7, 7 do local u = i / 7 f:stroke({ { u * 74 - 6, 96 - u * u * 12 }, { u * 108 - 6, 150 - u * u * 24 + (i % 2) * 12 } }, { 15, 5 }, { "#3d4148", "#5f6468", "#83888a", "#a8aba6", "#cbcbc0", "#e8e5d6" }, -0.1 - u * 0.25) end
  for i = 2, 0, -1 do f:ellipse(i * 5 - 6, 92 - i * 20, 66 - i * 4, 34, { "#4d3a3c", "#7a5e59", "#a78a7c", "#cdb3a0", "#e8d6c2", "#f8eede" }, { seam = "#0a0b0e", bias = -0.3 }) end
  H.head(f, 0, -20, 3.4, { rot = -0.04, sad = true, hood = true })
  H.arm(f, { { 60, 130 }, { 168, 120 }, { 96, 52 }, curl = -0.7 }, 2.9)
  f:outline("#0a0b0e", 2)
  cv:kit(f, 1130, 690)
  frog(cv, "idle", 1, 80, 812) -- for size
  cv:light(740, 430, 1300, { 0.62, 0.62, 0.6 })
  cv:save(cv:render({ 0.55, 0.58, 0.64 }), path)
end

-- 5. the small things: cradles, the knot, baglings, skaters
pictures["5-small-things"] = function(path)
  local cv = board(1280, 720)
  local function thread(x, y) cv.s = 1 for yy = 0, y do cv:px(x, yy, THREAD, 0.8, 0.3) end cv.s = 2 end
  -- a big one, to show the weave and the knot
  cradle(cv, 170, 70, 66, { reach = 4.4 })
  cradle(cv, 372, 90, 24, { reach = 9 })                       -- tied
  cradle(cv, 500, 150, 24, { open = true })                      -- untied, its light going up
  for i = 0, 5 do cv:glow(500 + sin(i * 1.3) * 9, 150 - i * 25, 15 - i, { 0.9, 0.75, 0.35 }, 1 - i * 0.13) end
  cradle(cv, 640, 220, 24, { open = true })                      -- stood on
  frog(cv, "idle", 1, 640, 249)
  -- baglings: asleep, dropping, dazed
  thread(800, 70) cv:kit(H.bagling({ seed = 1 }), 800, 74)
  thread(920, 190) cv:kit(H.bagling({ seed = 4, out = true }), 918, 196)
  cv:kit(H.bagling({ seed = 6, out = true, rot = 0.5 }), 1050, 236)
  for i = 0, 2 do cv:glow(1036 + i * 17, 200 + (i % 2) * -8, 6, { 1, 0.95, 0.6 }) end
  -- the skaters, at home on the water
  local out
  cv:kit(H.skater(), 250, 527, false, glowLum) cv:kit(H.skater(), 620, 527, true, glowLum) cv:kit(H.skater({ dip = true }), 1010, 533, false, glowLum)
  frog(cv, "dashDown", 1, 1004, 470)
  cv:light(640, 260, 1100, { 0.6, 0.6, 0.58 })
  out = cv:render({ 0.55, 0.58, 0.64 })
  cv:water(out, 528, 0, 1280, { 0.01, 0.02, 0.03 })
  cv:save(out, path)
end

function love.load(args)
  local names = {}
  for n in pairs(pictures) do if not args[1] or n:find(args[1], 1, true) then names[#names + 1] = n end end
  table.sort(names)
  for _, n in ipairs(names) do pictures[n]("concept/cradlewood/" .. n .. ".png") end
  love.event.quit()
end

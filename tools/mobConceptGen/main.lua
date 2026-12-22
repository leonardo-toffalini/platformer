-- Paints concept art for mobs that are not in the game yet into concept/mobs. Run from the repository root:
--   love tools/mobConceptGen          all pictures
--   love tools/mobConceptGen heron    only those with the word in their name (small: all regular mobs)
-- Creatures are at the game's own scale (1 px is 1 screen px) and the frog is in every picture for size.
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

---------------------------------------------------------------- the bullfrog
local HIDE = fine({ "#12180f", "#222c16", "#3a4820", "#58682e", "#7f8c45", "#adb36c" }, 3)
local BELLY = fine({ "#575033", "#857b50", "#b3a873", "#d8cf9d", "#f1ebc8" }, 3)
local SAC = fine({ "#7a3f1c", "#b5692b", "#dc9a45", "#f2c878", "#fbe8b4" }, 3)
-- x, y: between his feet. swell: 0..1 how full his throat is
local function bullfrog(o)
  local b = Kit.cell(520, 420, 230, 350)
  local s = o.swell or 0
  local function warts(lx, ly, nx, ny)
    local n = noise(lx * 0.045 + 40, ly * 0.06 + 9, 4)
    local spot = hash(floor(lx / 9), floor(ly / 8)) > 0.86 and (lx % 9 - 4) ^ 2 + (ly % 8 - 4) ^ 2 < 7
    if spot then return Kit.tone(HIDE, nx * 0.4, ny, 0.5) end
    if n > 0.66 then return Kit.tone(HIDE, nx, ny, -0.55) end
    if ny < -0.62 and noise(lx * 0.1, ly * 0.1, 8) > 0.42 then return Kit.tone(PAD, nx, ny, hash(lx, ly) * 0.5 - 0.4) end -- moss on his back
  end
  local function toes(x, y, l, r) for i = -1, 2 do b:stroke({ { x, y }, { x + l * (0.6 + i * 0.16), y + 1 + i }, { x + l * (0.8 + i * 0.2), y + 3 } }, { 5, 3.6, 3.4 }, r, -0.1) end end
  toes(-58, -8, 64, HIDE)
  b:stroke({ { 66, -84 }, { 88, -44 }, { 80, -8 } }, { 17, 13, 9 }, HIDE, -0.5) toes(82, -7, 30, HIDE) -- far arm
  b:ellipse(-32, -92, 122, 74, HIDE, { rot = -0.42, color = warts })
  b:ellipse(46, -72, 54, 60, BELLY, { rot = 0.25, seam = "#222c16", bias = -0.2, color = function(lx, ly, nx, ny)
    if noise(lx * 0.08, ly * 0.08, 6) > 0.68 then return Kit.tone(BELLY, nx, ny, -0.7) end end })
  -- the head: wider than anything needs to be
  b:ellipse(72, -146, 78, 45, HIDE, { rot = -0.06, seam = OUT, color = warts })
  b:ellipse(82, -122, 66, 21, BELLY, { rot = -0.1, seam = OUT, bias = -0.25 }) -- the lower jaw
  if s > 0 then
    local r = 26 + 36 * s
    local cx, cy = 88 + 14 * s, -119 + r * 0.94
    b:ellipse(cx, cy, r * 1.12, r, SAC, { seam = OUT, bias = -0.05, color = function(lx, ly, nx, ny)
      local a = math.atan2(ly + r * 1.4, lx)
      if abs(sin(a * 13 + noise(lx * 0.03, ly * 0.03) * 3)) < 0.1 and nx * nx + ny * ny < 0.9 then return Kit.tone(SAC, nx, ny, -0.45) end
    end })
    for i, p in ipairs({ { -0.4, 0.1 }, { 0.25, -0.2 }, { 0.42, 0.4 }, { -0.1, 0.55 }, { -0.12, -0.42 } }) do
      if i <= 1 + 4 * s then spark(b, cx + p[1] * r, cy + p[2] * r, 5) end
    end
    o.cx, o.cy, o.r = cx, cy, r
  end
  curve(b, { { 150, -140, 1.6 }, { 120, -130, 1.8 }, { 60, -124, 1.8 }, { 14, -112, 1.4 }, { 6, -102, 1 } }, { "#12180f" })
  b:ellipse(26, -140, 16, 16, HIDE, { seam = OUT, bias = -0.2 }) b:ellipse(26, -140, 6, 6, HIDE, { bias = 0.35 }) -- the ear, bigger than his eye
  curve(b, { { 48, -164, 3 }, { 22, -164, 4 }, { 4, -146, 4 }, { 4, -120, 3 } }, HIDE, 0.4)
  b:ellipse(74, -184, 23, 20, HIDE, { seam = OUT })
  b:ellipse(80, -184, 14, 13, { "#5b3210", "#9a6218", "#d6a02c", "#f3d264" }, { seam = OUT })
  b:ellipse(82, -183, 9, 3.6, { "#0c0a08" }) b:set(77, -189, "#fff5cd") b:set(78, -189, "#fff5cd")
  curve(b, { { 58, -192, 3 }, { 76, -196, 4 }, { 98, -188, 2 } }, HIDE, 0.1) -- a heavy lid
  b:ellipse(142, -158, 2.4, 1.6, { "#12180f" })
  -- a lily pad for a crown, and its flower
  b:ellipse(30, -192, 48, 9, PAD, { rot = -0.16, seam = OUT, color = function(lx, ly) if lx > 0 and abs(ly) < 1 then return PAD[2] end if abs(sin(lx * 0.22)) < 0.12 then return PAD[2] end end })
  for i = -2, 2 do b:ellipse(16 + i * 7, -207 + abs(i) * 3, 4.6, 12, { "#8c6f86", "#c4a5b8", "#e8d3dc", "#fbf3f2" }, { rot = i * 0.42, seam = "#4c3a4c" }) end
  b:ellipse(16, -200, 4, 3, { "#b4581c", "#f0b043" })
  curve(b, { { -14, -186, 1.6 }, { -40, -164, 1.4 }, { -50, -128, 1 } }, PAD) -- a stem hanging down his neck
  -- near legs
  b:ellipse(-88, -52, 66, 43, HIDE, { rot = -0.45, seam = OUT, color = warts })
  b:stroke({ { -134, -22 }, { -70, -13 }, { -44, -9 } }, { 14, 12, 8 }, HIDE, -0.15) toes(-52, -7, 70, HIDE)
  b:stroke({ { 24, -88 }, { 44, -44 }, { 30, -10 } }, { 21, 16, 11 }, HIDE, 0) toes(32, -7, 40, HIDE)
  b:outline(OUT, 2)
  return b, o
end

---------------------------------------------------------------- the water scorpion
local HUSK = { "#17110d", "#2b2018", "#463426", "#685038", "#8d7150", "#b4976e" }
local RED = { "#4a1210", "#86221a", "#c04028", "#e87848" }
-- x, y: its middle on the ground. rot: how far it leans; arm: "guard", "strike" or "spent"; open: wing covers lifted, red back bare
local function scorpion(o)
  local b = Kit.cell(420, 300, 210, 240)
  local r = o.rot or -0.5
  local ca, sa = cos(r), sin(r)
  local cx, cy = 0, o.y or -58
  local function P(u, v) return { cx + u * ca - v * sa, cy + u * sa + v * ca } end
  local function leg(a, k, f, w, dark) b:stroke({ a, k, f }, { w, w * 0.75, 1 }, HUSK, dark and -0.6 or 0.05) b:line(f[1] - 2, f[2], f[1] + 6, f[2], HUSK[3]) end
  local far, G = not o.swim, function(x) return { x, 0 } end
  if far then leg(P(14, 4), { 34, cy + 6 }, G(48), 3, true) leg(P(-8, 4), { -30, cy + 2 }, G(-54), 3, true) end
  -- the breathing tail: two half pipes held together, passing for a dry reed
  local t0, t1 = P(-50, 0), P(-150, o.tail or 0)
  curve(b, { { t0[1], t0[2], 3 }, { (t0[1] + t1[1]) / 2, (t0[2] + t1[2]) / 2 + 3, 2.3 }, { t1[1], t1[2], 1.5 } }, REED, -0.1)
  b:line(t0[1], t0[2] + 1, t1[1], t1[2] + 1, REED[1])
  -- the body, a dead leaf: ribs, a midline and bitten edges
  if o.open then b:ellipse(P(-14, 1)[1], P(-14, 1)[2], 46, 14, RED, { rot = r, color = function(lx) if lx % 9 < 1.3 then return RED[1] end end }) end
  local hinge = o.open and 0.5 or 0
  local bc = o.open and P(-26, -24) or P(-14, 0)
  b:ellipse(bc[1], bc[2], 48, o.open and 9 or 19, HUSK, { rot = r + hinge, seam = OUT, color = function(lx, ly, nx, ny)
    local edge = abs(ly) / (19 * sqrt(max(0.01, 1 - (lx / 48) ^ 2)))
    if edge > 0.86 and hash(floor(lx / 5), ly > 0 and 1 or 2) > 0.66 then return false end
    if abs(ly + 2) < 0.7 then return HUSK[5] end
    if (lx + abs(ly) * 0.9 + 90) % 11 < 1 then return HUSK[2] end
    if noise(lx * 0.12, ly * 0.12, 5) > 0.7 then return "#5b6136" end
  end })
  local th = P(38, 0) b:ellipse(th[1], th[2], 21, 14, HUSK, { rot = r, seam = OUT, bias = 0.1 })
  curve(b, { { P(26, -13)[1], P(26, -13)[2], 2 }, { P(40, -15)[1], P(40, -15)[2], 4 }, { P(54, -9)[1], P(54, -9)[2], 2 } }, HUSK, 0.25) -- a raised collar
  local hd = P(62, 1) b:ellipse(hd[1], hd[2], 11, 9, HUSK, { rot = r, seam = OUT })
  local bk = P(72, 5) b:stroke({ bk, P(80, 13) }, { 3.4, 1 }, THORN, -0.3) -- a short beak
  local ey = P(65, -4) b:ellipse(ey[1], ey[2], 4.6, 4.6, { "#5b2d14", "#a3521c", "#e08a34", "#ffcf7d" }, { seam = OUT })
  -- the sword: one long curved thorn bound with reed, held in the hook of a folding arm
  local a0, elbow, hand, tip, bow
  if o.arm == "strike" then a0, elbow, hand = P(46, 8), { th[1] + 44, th[2] - 6 }, { th[1] + 82, th[2] + 14 } tip, bow = { hand[1] + 92, hand[2] + 16 }, -16
  elseif o.arm == "spent" then a0, elbow, hand = P(46, 8), { th[1] + 36, th[2] + 8 }, { th[1] + 46, th[2] + 30 } tip, bow = { hand[1] + 84, hand[2] + 4 }, -14
  elseif o.swim then a0, elbow, hand = P(46, 6), P(72, 26), P(92, 14) tip, bow = P(30, 40), 10
  else a0, elbow, hand = P(46, 8), { th[1] + 42, th[2] + 22 }, { th[1] + 58, th[2] - 16 } tip, bow = { hand[1] + 26, hand[2] - 96 }, 16 end
  local a2 = P(40, 10)
  b:stroke({ a2, { a2[1] + 28, a2[2] + 20 }, { a2[1] + 46, a2[2] + 2 }, { a2[1] + 40, a2[2] - 5 } }, { 5, 6, 3, 1 }, HUSK, -0.5) -- the other arm, folded shut
  local vx, vy = tip[1] - hand[1], tip[2] - hand[2]
  local l = sqrt(vx * vx + vy * vy)
  local nx, ny = -vy / l * bow, vx / l * bow
  curve(b, { { hand[1] - vx * 0.13, hand[2] - vy * 0.13, 4 }, { hand[1] + vx * 0.25 + nx * 0.7, hand[2] + vy * 0.25 + ny * 0.7, 5 }, { hand[1] + vx * 0.6 + nx, hand[2] + vy * 0.6 + ny, 3.6 }, { tip[1], tip[2], 0.6 } }, THORN, 0.05)
  for i = -1, 2 do local q = i * 0.045 b:line(hand[1] + vx * q - vy / l * 5, hand[2] + vy * q + vx / l * 5, hand[1] + vx * q + vy / l * 5, hand[2] + vy * q - vx / l * 5, i % 2 == 0 and REED[2] or REED[4]) end
  b:stroke({ a0, elbow, hand }, { 7, 7.5, 3.4 }, HUSK, 0.1) b:stroke({ hand, { hand[1] + 5, hand[2] - 6 } }, { 3.2, 1.4 }, HUSK, 0.3)
  if o.swim then
    b:stroke({ P(16, 10), P(0, 34), P(-26, 44) }, { 3, 2.2, 1 }, HUSK) b:stroke({ P(-6, 12), P(-26, 32), P(-52, 36) }, { 3, 2.2, 1 }, HUSK)
  else leg(P(22, 9), { 40, cy + 22 }, G(24), 3.6) leg(P(-4, 12), { -14, cy + 18 }, G(-30), 3.6) end
  b:outline(OUT, 1)
  return b
end

---------------------------------------------------------------- the dragonfly
local PETROL = { "#0b1a22", "#123240", "#1c5163", "#2f7a87", "#5fb0ae", "#b2e2d0" }
local AMBER = { "#5a3312", "#935a1e", "#cf9236", "#f0c96c" }
-- a skeleton leaf for a wing: midrib, side veins, a net between them, and the odd hole
local function leafWing(b, x, y, a, len, w, seed, behind)
  local ca, sa = cos(a), sin(a)
  for yy = -len, len do for xx = -len, len do
    local u, v = xx * ca + yy * sa, -xx * sa + yy * ca
    local t = u / len
    if t > 0 and t < 1 then
      local h = w * sin(pi * t ^ 0.72) ^ 0.62
      if abs(v) <= h and not b:get(x + xx, y + yy) then
        local side = (u - abs(v) * 0.9) % 9
        local net = (u * 0.5 + abs(v)) % 5
        local hole = noise(u * 0.07, v * 0.13, seed) > 0.76
        if abs(v) > h - 1.1 then b:set(x + xx, y + yy, "#d9cba0", behind and 0.55 or 0.95)
        elseif abs(v) < 0.8 then b:set(x + xx, y + yy, "#e9dfb8", behind and 0.55 or 0.95)
        elseif side < 1 then b:set(x + xx, y + yy, "#c3b687", behind and 0.4 or 0.75)
        elseif not hole then b:set(x + xx, y + yy, net < 1 and "#b5b48e" or "#7f9c92", (behind and 0.5 or 1) * (net < 1 and 0.5 or 0.22)) end
      end
    end
  end end
end
-- x, y: its chest. tilt: nose up or down; light: carries one in its basket of legs; flap: wings lowered
local function dragonfly(o)
  local b = Kit.cell(460, 360, 260, 190)
  local r = o.tilt or 0
  local function P(u, v) return { u * cos(r) - v * sin(r), u * sin(r) + v * cos(r) } end
  local function E(u, v, rx, ry, rmp, e) local p = P(u, v) e = e or {} e.rot = (e.rot or 0) + r e.seam = e.seam or OUT b:ellipse(p[1], p[2], rx, ry, rmp, e) end
  -- the tail: ten thin segments with amber rings and a clasp at the end
  for i = 9, 0, -1 do
    local t = i / 9
    E(-22 - i * 14.5, 3 + t * t * 14, 9.5, 6.6 - 2.2 * sin(pi * min(1, t * 1.5)) + (i > 7 and 1.4 or 0), PETROL, { rot = -t * 0.16, color = function(lx) if lx < -6.5 then return AMBER[3] end end })
  end
  local tl = P(-162, 18) b:stroke({ tl, { tl[1] - 11, tl[2] - 4 } }, { 2, 0.8 }, PETROL) b:stroke({ tl, { tl[1] - 11, tl[2] + 4 } }, { 2, 0.8 }, PETROL)
  E(0, 0, 25, 18, PETROL, { rot = -0.25, color = function(lx, ly, nx, ny) local q = (lx + ly * 0.5 + 60) % 16 if q < 3.4 and ny > -0.75 then return Kit.tone(AMBER, nx, ny, 0.1) end end })
  -- six bristly legs closed into a basket
  local q = P(20, 36)
  if o.light then spark(b, q[1], q[2], 6) end
  for i = 0, 5 do
    local a = P(4 + i * 4.4, 12)
    local out = (i - 2.5) * 10
    local e = o.light and P(20 + (i - 2.5) * 2.6, 58) or P(26 + out * 0.9, 50)
    local k = P(20 + out, 32)
    b:stroke({ a, k, e }, { 2.1, 1.5, 0.8 }, i % 2 == 0 and { "#17110d", "#2b2018", "#54402c" } or HUSK)
    for j = 1, 3 do local x, y = k[1] + (e[1] - k[1]) * j / 4, k[2] + (e[2] - k[2]) * j / 4 b:line(x, y, x + (out > 0 and -4 or 4), y - 2, HUSK[3]) end
  end
  -- the head is nearly all eye
  E(32, -5, 9, 9, PETROL) E(43, -3, 14, 15, PETROL, { bias = -0.1 })
  E(45, -7, 12.5, 12, { "#3a1420", "#74263a", "#b8483e", "#ea8a50", "#ffd694" }, { color = function(lx, ly, nx, ny) if (floor(lx) + floor(ly)) % 4 == 0 and nx * nx + ny * ny > 0.2 then return "#8a3040" end end })
  E(50, 8, 6, 4.5, AMBER) local m = P(56, 10) b:stroke({ m, P(54, 15) }, { 1.6, 0.8 }, THORN)
  b:outline(OUT, 1)
  local up = o.flap and 0.5 or 0
  local w1, w2 = P(8, -14), P(-8, -13)
  leafWing(b, w1[1], w1[2], r - 1.05 + up, 132, 17, 3) leafWing(b, w2[1], w2[2], r - 2.2 - up, 122, 21, 9)
  leafWing(b, w1[1] + 4, w1[2], r - 0.62 + up, 116, 15, 14, true) leafWing(b, w2[1] - 2, w2[2], r - 2.62 - up, 108, 18, 21, true)
  return b, q
end
-- the shell it left when it climbed out of the water: hollow, split down the back
local function shell()
  local b = Kit.cell(120, 140, 60, 70)
  local DRY = { "#33261a", "#5a452e", "#8a6d48", "#b89a6c", "#dcc598" }
  for i = -1, 1 do b:stroke({ { 0, i * 14 - 6 }, { -20, i * 16 - 14 }, { -30, i * 12 } }, { 2, 1.5, 1 }, DRY) end
  b:ellipse(4, 26, 13, 30, DRY, { rot = 0.12, seam = OUT, color = function(_, ly) if ly % 8 < 1.2 then return DRY[1] end end })
  b:ellipse(2, -12, 13, 17, DRY, { seam = OUT }) b:ellipse(6, -15, 4, 13, { "#120d0a" }, { rot = 0.1 })
  b:ellipse(0, -34, 14, 9, DRY, { seam = OUT }) b:ellipse(-8, -36, 5, 5, { "#8a6d48", "#dcc598" }, { seam = OUT }) b:ellipse(9, -36, 5, 5, { "#8a6d48", "#dcc598" }, { seam = OUT })
  b:outline(OUT, 1)
  return b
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

---------------------------------------------------------------- the spider pair
local DUSK = fine({ "#1b1214", "#33211f", "#54372c", "#7c553c", "#a87c55", "#d3aa78" }, 2)
local CREAM = { "#6f5a45", "#a68c69", "#d6c096", "#f3e6c4" }
local WRAP = { "#5d625f", "#8f9690", "#bdc3b8", "#e2e4d6", "#fbfaee" }
-- seen from above, flat on the web. k: size; rot: where the head points; needles: her two weaving thorns; gift: his bundle
local function weaver(o)
  local k = o.k or 1
  local R = floor(300 * k)
  local b = Kit.cell(R * 2, R * 2, R, R)
  local ca, sa = cos(o.rot), sin(o.rot)
  local function P(u, v) return { (u * ca - v * sa) * k, (u * sa + v * ca) * k } end
  local function E(u, v, rx, ry, r, e) local p = P(u, v) e = e or {} e.rot, e.seam = o.rot, e.seam or OUT b:ellipse(p[1], p[2], rx * k, ry * k, r, e) end
  local thin = o.thin or 1
  local L = o.legs or {
    { { 24, 14 }, { 74, 56 }, { 124, 48 }, { 166, 26 } }, { { 14, 18 }, { 46, 80 }, { 96, 108 }, { 142, 112 } },
    { { 4, 19 }, { -12, 76 }, { -48, 108 }, { -78, 134 } }, { { -6, 16 }, { -56, 68 }, { -112, 68 }, { -168, 50 } } }
  for _, side in ipairs({ -1, 1 }) do
    if o.needles then -- long pale thorns, bound with reed where she grips them
      local a, m, z = P(118, side * 46), P(180, side * 24), P(262, side * -20)
      curve(b, { { a[1], a[2], 4.4 }, { m[1], m[2], 4.6 }, { z[1], z[2], 0.6 } }, THORN, 0.05)
      local g = P(160, side * 31) b:ellipse(g[1], g[2], 7, 5.5, REED, { rot = o.rot, seam = OUT })
    end
    for i, l in ipairs(L) do
      local p = {} for j, v in ipairs(l) do local q = P(v[1], v[2] * side) p[j] = q end
      local w = max(1.3, 6.4 * k * thin)
      b:stroke(p, { w, w * 0.9, w * 0.6, 1 }, DUSK, 0.05)
      for j = 1, 3 do for q = 0.25, 0.8, 0.5 do -- pale bands
        local x, y = p[j][1] + (p[j + 1][1] - p[j][1]) * q, p[j][2] + (p[j + 1][2] - p[j][2]) * q
        b:ellipse(x, y, w * 0.8, w * 0.8, CREAM, { bias = -0.35 })
      end end
      if o.k ~= 1 and i == 1 then b:ellipse(p[2][1], p[2][2], w * 1.1, w * 1.1, CREAM) end
    end
  end
  local fat = o.fat or 1
  E(-54, 0, 54, 37 * fat, DUSK, { bias = -0.05, color = function(lx, ly, nx, ny)
    local u, v = lx / (54 * k), ly / (37 * k * fat)
    local wave = abs(v) - (0.5 + 0.1 * sin(u * 13))
    if abs(wave) < 0.09 and abs(u) < 0.86 then return Kit.tone(CREAM, nx, ny, 0) end -- the two pale stripes
    if abs(v) < 0.34 * (1 - abs(u)) + 0.05 and abs(v) > 0.2 * (1 - abs(u)) then return Kit.tone(CREAM, nx, ny, -0.5) end
    if hash(floor(lx), floor(ly)) > 0.86 then return Kit.tone(DUSK, nx, ny, 0.4) end
  end })
  E(14, 0, 29, 24, DUSK, { bias = 0.05, color = function(lx, ly, nx, ny)
    local v = abs(ly) / (24 * k)
    if v > 0.55 and v < 0.74 then return Kit.tone(CREAM, nx, ny, -0.1) end
    if v < 0.09 then return Kit.tone(CREAM, nx, ny, -0.3) end end })
  for _, side in ipairs({ -1, 1 }) do
    b:stroke({ P(40, side * 7), P(52, side * 9), P(58, side * 4) }, { 6 * k, 5 * k, 1 }, DUSK, 0.3) -- fangs
    for _, e in ipairs({ { 33, 5, 4.6 }, { 28, 13, 3.6 }, { 38, 13, 2.4 }, { 22, 7, 2.4 } }) do
      local q = P(e[1], e[2] * side) local r = max(1.2, e[3] * k)
      b:ellipse(q[1], q[2], r, r, { "#120c0c", "#5b2d14", "#c8742a", "#ffcf7d" }, { bias = 0.3 })
    end
  end
  if o.gift then
    local g = P(84, 0) spark(b, g[1], g[2], 5)
    b:ellipse(g[1], g[2], 17, 14, WRAP, { rot = o.rot + 0.4, seam = OUT, color = function(lx, ly)
      if lx * lx + ly * ly < 26 then return GLOWS[4] end if (lx + ly * 0.7 + 40) % 6 < 1.2 then return WRAP[2] end if (lx - ly * 0.9 + 40) % 9 < 1.2 then return GLOWS[2] end end })
    b:stroke({ { g[1] - 4, g[2] - 15 }, { g[1], g[2] - 11 }, { g[1] + 5, g[2] - 16 } }, { 1.2, 1.6, 1.2 }, REED, 0.2)
    for _, side in ipairs({ -1, 1 }) do b:stroke({ P(44, side * 12), P(70, side * 36), P(88, side * 22) }, { 3, 2.4, 1.2 }, DUSK, 0.2) end
    o.gx, o.gy = g[1], g[2]
  end
  b:outline(OUT, 1)
  return b
end

---------------------------------------------------------------- the heron
local SLATE = fine({ "#141d28", "#23323f", "#374c5b", "#546d7c", "#7c95a0", "#aebfc2" }, 2)
local PALE = fine({ "#56616a", "#828d91", "#aeb7b4", "#d5dad0", "#f2f3e4" }, 2)
local INK = { "#0b0e14", "#151b25", "#232d3a", "#36465a" }
local BILL = fine({ "#4b3518", "#7f5a22", "#b98a35", "#dfb75a", "#f4dd94" }, 2)
local SHANK = { "#1f211c", "#393b2f", "#5b5c48", "#828067", "#aba68a" }
-- the head on its own: x, y the back of the skull, a: where the bill points, f: 1 or -1, which side its crown is on
local function heronHead(b, x, y, a, f)
  local ca, sa = cos(a), sin(a)
  local function P(u, v) return { x + u * ca - v * f * sa, y + u * sa + v * f * ca } end
  local function S(p, r, bias, n) local q = {} for i, v in ipairs(p) do local c = P(v[1], v[2]) q[i] = { c[1], c[2], v[3] } end curve(b, q, r, bias, n) end
  S({ { -4, -12, 5 }, { -60, -18, 4.6 }, { -120, -6, 3 }, { -168, 20, 0.8 } }, INK, 0.1) S({ { 0, -8, 5 }, { -52, 0, 4 }, { -104, 22, 2.4 }, { -138, 48, 0.8 } }, INK, 0.1) -- crest
  S({ { 64, 5, 12 }, { 120, 7, 8 }, { 178, 8, 4 }, { 226, 8, 0.8 } }, BILL, -0.35) S({ { 62, -3, 11 }, { 120, 0, 8.4 }, { 180, 5, 4.4 }, { 230, 8, 0.8 } }, BILL, 0.15)
  local g0, g1 = P(60, 5), P(222, 8) b:line(g0[1], g0[2], g1[1], g1[2], "#3a2912") b:line(P(82, -4)[1], P(82, -4)[2], P(112, -2)[1], P(112, -2)[2], "#3a2912")
  local c = P(28, 0) b:ellipse(c[1], c[2], 48, 26, PALE, { rot = a, seam = "#2a333c" })
  S({ { 58, -14, 3 }, { 34, -20, 8 }, { 4, -18, 9 }, { -18, -10, 6 } }, INK, 0.25) -- the black brow
  S({ { 44, -4, 3 }, { 62, -2, 6 }, { 74, 1, 4 } }, BILL, -0.1)
  local e = P(44, -5) b:ellipse(e[1], e[2], 9.5, 9.5, { "#8f5d14", "#d29a26", "#f5cf4e", "#ffeb9c" }, { seam = OUT }) b:ellipse(e[1], e[2], 4.4, 4.4, { "#0b0906" }) b:set(e[1] - 2, e[2] - 3, "#ffffff") b:set(e[1] - 1, e[2] - 3, "#ffffff")
end
local function mottle(b, pts, rad) -- dark dashes down the front of the neck
  for i = 3, #pts - 2, 2 do
    local dx, dy = pts[i + 1][1] - pts[i - 1][1], pts[i + 1][2] - pts[i - 1][2]
    local l = sqrt(dx * dx + dy * dy)
    for _, k in ipairs({ 0.1, 0.42 }) do
      local ox, oy = -dy / l * rad[i] * k, dx / l * rad[i] * k
      b:stroke({ { pts[i][1] + ox, pts[i][2] + oy }, { pts[i][1] + ox + dx / l * 9, pts[i][2] + oy + dy / l * 9 } }, { 2.4, 1 }, INK)
    end
  end
end
local function feather(b, x, y, a, len, w, r, bias)
  b:ellipse(x + cos(a) * len / 2, y + sin(a) * len / 2, len / 2, w, r, { rot = a, seam = "#101820", bias = bias, color = function(lx, ly, nx, ny) if abs(ly) < 0.7 then return Kit.tone(r, 0, 0.2, bias) end end })
end
-- the whole bird, hunched and waiting, facing left, in screen pixels
local function heron(ground)
  local b = Kit.cell(1280, 720, 0, 0)
  local function shank(x, kx, ky, fx, bias)
    curve(b, { { x, 420, 17 }, { (x + kx) / 2, 470, 9 }, { kx, ky, 7 } }, SHANK, bias) curve(b, { { kx, ky, 7 }, { (kx + fx) / 2 + 2, ky + 60, 6 }, { fx, ground + 6, 7 } }, SHANK, bias)
    b:ellipse(kx, ky, 11, 13, SHANK, { seam = OUT, bias = bias })
    for i = 0, 11 do local y = ky + 20 + i * 9 if y < ground then b:line(kx + (fx - kx) * (y - ky) / (ground - ky) - 5, y, kx + (fx - kx) * (y - ky) / (ground - ky) + 5, y + 1, SHANK[1]) end end
    for i = 0, 26 do local y = ground - hash(i, x) * 54 local q = kx + (fx - kx) * (y - ky) / (ground - ky) + (hash(i, 3) - 0.5) * 14 b:stroke({ { q, y }, { q + (hash(i, 5) - 0.5) * 8, y + 12 } }, { 3, 1 }, PAD, -0.2) end -- moss: she hasn't moved in a long time
  end
  shank(800, 836, 520, 812, -0.5)
  for i = 6, 0, -1 do feather(b, 800 + i * 9, 370 + i * 7, 0.52 + i * 0.03, 200 - i * 12, 15, INK, 0.1 + i * 0.05) end -- tail and long flight feathers
  b:ellipse(716, 322, 172, 92, SLATE, { rot = 0.36, bias = -0.45 })
  shank(706, 726, 528, 704, 0.05)
  b:ellipse(676, 392, 86, 44, PALE, { rot = 0.5, bias = -0.5 })
  -- the neck, folded into an S like a drawn bow
  local pts, rad = smooth({ { 640, 300, 58 }, { 570, 338, 54 }, { 508, 312, 41 }, { 506, 250, 33 }, { 552, 204, 29 }, { 574, 154, 26 }, { 546, 108, 25 }, { 496, 98, 24 } }, 9)
  b:stroke(pts, rad, PALE, -0.12) mottle(b, pts, rad)
  -- wing coverts, laid like shingles from the tail forward
  for row = 8, 0, -1 do for j = 4, -2, -1 do
    local x, y = 606 + row * 25 + j * 7, 256 + row * 11 + j * 25 - row * j * 1.2
    feather(b, x, y, 0.36 + j * 0.05 + hash(row, j) * 0.06, 84 + row * 5, 14, SLATE, 0.24 - j * 0.12 - row * 0.03)
  end end
  curve(b, { { 640, 222, 8 }, { 610, 262, 17 }, { 618, 316, 17 }, { 652, 366, 7 } }, INK, 0.1) -- the dark shoulder
  heronHead(b, 508, 100, pi - 0.16, -1)
  -- long breast plumes, with her light behind them
  for i = 0, 44 do
    local u = hash(i, 71)
    local x = 506 + u * 124
    local y = 326 + 44 * sin(pi * (0.15 + u * 0.7)) + (hash(i, 73) - 0.5) * 34
    local len = 70 + 90 * hash(i, 72) - abs(u - 0.5) * 70
    local lit = abs(u - 0.5) < 0.3 and i % 5 == 0
    curve(b, { { x + 3, y - 18, 1 }, { x, y, 6 }, { x - 4, y + len * 0.5, 4.6 }, { x + (u - 0.5) * 34, y + len, 0.8 } }, lit and GLOWS or PALE, lit and 0.2 or -0.35 - 0.3 * hash(i, 74), 5)
  end
  b:outline(OUT, 2)
  return b
end

---------------------------------------------------------------- the pictures
local pictures = {}
local LIGHT = { 0.62, 0.62, 0.6 }
local AMB = { 0.6, 0.62, 0.66 }

pictures["1-bullfrog"] = function(path)
  local cv = board("#2b3b3f", "#1a2529")
  reeds(cv, 0, 640, 252, 60, 190, ramp("#33464a #2d3f44 #283a3f"), 5)
  local WL = 500
  -- an island you can stand on, until it blinks
  local a = bullfrog({}) cv:kit(a, 250, WL + 150)
  frog(cv, "idle", 1, 170, WL - 5)
  -- awake, and then full
  cv.s = 2
  for y = 246, 359 do for x = 268, 640 do if y > 248 + noise(x * 0.05, 2) * 5 then cv:px(x, y, ramp("#4d5138 #34382b #24291f #1a1e19")[clamp(floor(1 + (y - 247) / 9 + hash(x, y)), 1, 4)]) end end end
  local s, o = bullfrog({ swell = 1 })
  cv:kit(bullfrog({}), 700, WL, false) cv:kit(s, 1040, WL, false, glowLum)
  frog(cv, "idle", 1, 895, WL, false)
  cv:light(1040 + o.cx, WL + o.cy, 330, { 0.95, 0.55, 0.22 }) shine(cv, 1040 + o.cx, WL + o.cy, 170, 0.35)
  for _, p in ipairs({ { -0.4, 0.1 }, { 0.25, -0.2 }, { 0.42, 0.4 }, { -0.1, 0.55 }, { -0.12, -0.42 } }) do shine(cv, 1040 + o.cx + p[1] * o.r, WL + o.cy + p[2] * o.r, 26, 0.7) end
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
  cv:kit(scorpion({ rot = 0.95, swim = true, y = -58 }), 214, WL + 172)
  frog(cv, "idle", 1, 356, 0 + WL)
  cv.s = 2 for x = 160, 196 do for y = 0, 3 do cv:px(x, WL / 2 + y, ramp("#8a7253 #6d583f #4c3c2c #33281e")[y + 1]) end end
  -- on guard, striking, and spent with its red back bare
  cv:kit(scorpion({ rot = -0.62, y = -64, tail = -38 }), 566, 504) cv:kit(scorpion({ rot = -0.12, y = -44, arm = "strike", tail = -14 }), 800, 504)
  cv:kit(scorpion({ rot = 0.16, y = -40, arm = "spent", open = true }), 1150, 504, true)
  frog(cv, "apex", 1, 960, 400, true) -- over the stroke
  cv:light(700, 300, 1100, LIGHT)
  cv:save(cv:render(AMB), path)
end

pictures["3-dragonfly"] = function(path)
  local cv = board("#56686b", "#26343a")
  reeds(cv, 0, 640, 360, 70, 150, ramp("#4b5f5c #415552 #384b4a"), 4)
  reeds(cv, 60, 130, 360, 9, 300, ramp("#6f7f52 #5b6b46"), 12)
  local function fly(o, x, y, flip)
    local b, q = dragonfly(o)
    cv:kit(b, x, y, flip, glowLum)
    if o.light then q[1] = flip and -q[1] or q[1] cv:light(x + q[1], y + q[2], 190, { 1, 0.6, 0.25 }) shine(cv, x + q[1], y + q[2], 60, 0.8) end
  end
  fly({ light = true }, 470, 250) -- carrying one off
  fly({ tilt = 0.62, flap = true }, 860, 250) -- the stoop
  frog(cv, "rise", 1, 960, 430)
  shine(cv, 930, 372, 22) shine(cv, 1000, 352, 22) shine(cv, 1016, 402, 22)
  fly({ tilt = -0.1, light = true, flap = true }, 1080, 560, true)
  cv:kit(shell(), 182, 420) cv:kit(shell(), 236, 590)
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
  local him = { k = 0.52, rot = 0.5, thin = 1.25, fat = 0.72, gift = true, legs = {
    { { 24, 14 }, { 66, 72 }, { 128, 84 }, { 176, 66 } }, { { 14, 18 }, { 46, 96 }, { 98, 136 }, { 152, 148 } },
    { { 4, 19 }, { -12, 92 }, { -58, 132 }, { -96, 168 } }, { { -6, 16 }, { -66, 78 }, { -136, 84 }, { -204, 64 } } } }
  local hm = weaver(him)
  local mx, my = 300, 392
  local gold = hex("#f3d28a")
  for w = 0, 1 do thread(mx - 34, my - 20 + w, 604, 170 + w, 54, gold, 1, 1) end
  cv:kit(hm, mx, my, false, glowLum)
  cv:light(mx + him.gx, my + him.gy, 170, { 0.9, 0.55, 0.24 }) shine(cv, mx + him.gx, my + him.gy, 50, 0.7)
  cv:kit(weaver({ rot = 1.36, needles = true }), 612, 236)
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
  cv:kit(heron(WL), 0, 0, false, glowLum)
  shine(cv, 566, 420, 230, 0.42) cv:light(566, 420, 380, { 0.42, 0.22, 0.04 })
  reeds(cv, 420, 640, 322, 26, 230, ramp("#33454b #2b3b42"), 8) reeds(cv, 0, 60, 322, 10, 260, ramp("#33454b #2b3b42"), 21)
  for i, x in ipairs({ 132, 226 }) do for q = -30, 30 do cv:px(x + q, 319, hex("#6d8a58")) cv:px(x + q, 318, hex("#8bad62")) end end
  frog(cv, "idle", 1, 262, 636)
  cv:light(500, 200, 1300, LIGHT)
  local out = cv:render(AMB)
  cv:water(out, WL, 0, 1280, { 0.02, 0.03, 0.035 })
  cv:save(out, path)
end
pictures["6-heron-strike"] = function(path)
  local cv = dusk()
  local WL = 660
  reeds(cv, 0, 640, 330, 100, 250, ramp("#7e9196 #657d85 #5a727b"), 15)
  local b = Kit.cell(1280, 900, 0, 180)
  local pts, rad = smooth({ { 1010, -170, 62 }, { 900, -60, 50 }, { 850, 60, 40 }, { 800, 160, 32 }, { 742, 236, 27 }, { 716, 268, 25 } }, 10)
  b:stroke(pts, rad, PALE, -0.12) mottle(b, pts, rad)
  heronHead(b, 724, 262, pi - 0.72, -1)
  b.clipped = false b:outline(OUT, 2)
  cv:kit(b, 0, 24)
  -- the log she missed the frog on, split by the blow
  local bark = ramp("#a08c6c #7c6a50 #5a4c3b #3f362b #2b2621")
  for x = 90, 420 do for y = 0, 26 do
    local top = 204 + noise(x * 0.05, 3) * 5
    local crack = abs(x - 294 + (noise(y * 0.3, 4) - 0.5) * 9) < 5 - y * 0.12 and y > 3
    cv:px(x, top + y, crack and hex("#17120f") or bark[clamp(floor(1 + y / 6 + noise(x * 0.04, y * 0.5, 8) * 2 - 0.4), 1, 5)])
  end end
  for i = 1, 16 do local a = -pi * hash(i, 2) local d = 14 + 34 * hash(i, 3) for q = 0, 3 do cv:px(294 + cos(a) * d + q, 202 + sin(a) * d * 0.9 + (i % 2) * q * 0.5, bark[1 + i % 3]) end end
  frog(cv, "run", 3, 640, 342, false) -- up the bill
  cv:light(500, 200, 1300, LIGHT)
  local out = cv:render(AMB)
  cv:water(out, WL, 0, 1280, { 0.02, 0.03, 0.035 })
  cv:save(out, path)
end

-- the regular mobs, in concept/mobs/small
for n, f in pairs(require("small")({ Cv = Cv, Kit = Kit, fine = fine, smooth = smooth, frog = frog, shine = shine, reeds = reeds, OUT = OUT,
  THORN = THORN, REED = REED, PAD = PAD, GLOWS = GLOWS, glowLum = glowLum })) do pictures["small/" .. n] = f end

function love.load(args)
  local names = {}
  for n in pairs(pictures) do if not args[1] or n:find(args[1], 1, true) then names[#names + 1] = n end end
  table.sort(names)
  for _, n in ipairs(names) do pictures[n]("concept/mobs/" .. n .. ".png") end
  love.event.quit()
end

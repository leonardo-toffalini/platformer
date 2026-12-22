-- The regular mobs drawn from concept/mobs/wetland-creatures.md, one strip each with its key poses. Painted at the game's
-- scale and saved twice as large. main.lua hands over its helpers in e and gets the pictures back.
return function(e)
  local Cv, Kit, fine, smooth, frog, shine, OUT = e.Cv, e.Kit, e.fine, e.smooth, e.frog, e.shine, e.OUT
  local THORN, REED, PAD, GLOWS, glowLum = e.THORN, e.REED, e.PAD, e.GLOWS, e.glowLum
  local ramp, hex, clamp, hash = Cv.ramp, Cv.hex, Cv.clamp, Cv.hash
  local noise, floor, min, max, abs, sin, cos, sqrt, pi = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.pi
  local W, H = 640, 220
  local EYE = { "#120c0c", "#5b2d14", "#c8742a", "#ffcf7d" }
  local pictures = {}

  -- a cell drawn in the creature's own turned coordinates: u along its body to the right, v down
  local B = {} B.__index = B
  local function new(rot) return setmetatable({ b = Kit.cell(420, 320, 210, 190), r = rot or 0, x = 0, y = 0 }, B) end
  function B:P(u, v) local c, s = cos(self.r), sin(self.r) return self.x + u * c - v * s, self.y + u * s + v * c end
  function B:E(u, v, rx, ry, rmp, o) o = o or {} o.rot = (o.rot or 0) + self.r if o.seam == nil then o.seam = OUT end local x, y = self:P(u, v) self.b:ellipse(x, y, rx, ry, rmp, o) end
  function B:L(p, rmp, bias) local q, r = {}, {} for i, v in ipairs(p) do q[i] = { self:P(v[1], v[2]) } r[i] = v[3] end self.b:stroke(q, r, rmp, bias) end
  function B:S(p, rmp, bias, n) local q = {} for i, v in ipairs(p) do local x, y = self:P(v[1], v[2]) q[i] = { x, y, v[3] } end local a, c = smooth(q, n or 7) self.b:stroke(a, c, rmp, bias) end
  function B:eye(u, v, r, rmp) self:E(u, v, r, r, rmp or EYE) local x, y = self:P(u, v) self.b:set(x - r * 0.3, y - r * 0.4, "#fff5cd") end
  function B:glow(u, v, r) self:E(u, v, r, r, GLOWS, { seam = false, bias = 0.4 }) end
  function B:done() self.b:outline(OUT, 1) return self.b end

  local function strip(top, bottom)
    local cv = Cv.new(W, H)
    local a, b = hex(top), hex(bottom)
    for y = 0, H / 2 - 1 do for x = 0, W / 2 - 1 do
      local t = floor(clamp(y / 110 + (noise(x * 0.014, y * 0.04, 3) - 0.5) * 0.35 + (hash(x, y) - 0.5) * 0.06, 0, 1) * 12) / 12
      cv:px(x, y, { a[1] + (b[1] - a[1]) * t, a[2] + (b[2] - a[2]) * t, a[3] + (b[3] - a[3]) * t }, 1, 0.5)
    end end
    return cv
  end
  local MUD = ramp("#6a5a42 #4b3f30 #352d24 #26211c #1b1815")
  local function ground(cv, x0, x1, y, rmp) -- in screen pixels
    for x = floor(x0 / 2), floor(x1 / 2) - 1 do local top = y / 2 + floor(noise(x * 0.07, 2) * 2) for yy = top, H / 2 - 1 do cv:px(x, yy, (rmp or MUD)[clamp(floor(1 + (yy - top) / 7 + hash(x, yy)), 1, 5)]) end end
  end
  local function pool(cv, x0, x1, y) -- water seen from the side
    for yy = y / 2, H / 2 - 1 do for x = floor(x0 / 2), floor(x1 / 2) - 1 do cv:px(x, yy, hex(yy < y / 2 + 1 and "#b7d6cc" or "#17393c"), yy < y / 2 + 1 and 0.9 or 0.72, yy < y / 2 + 1 and 0.6 or 0.35) end end
  end
  local function grass(cv, x0, x1, y, n, h, seed, c)
    e.reeds(cv, x0 / 2, x1 / 2, y / 2, n, h, c or ramp("#4d5d46 #41503e #36433a"), seed)
  end
  local function dots(cv, list, c, r) cv.s = 1 for _, p in ipairs(list) do for y = -r, r do for x = -r, r do if x * x + y * y <= r * r then cv:px(p[1] + x, p[2] + y, hex(c), 0.9, 0.3) end end end end cv.s = 2 end
  local function put(cv, c, x, y, flip) cv:kit(c, x, y, flip, glowLum) end
  local function save(cv, path, water)
    cv:light(W / 2, 60, 720, { 0.62, 0.62, 0.6 })
    local out = cv:render({ 0.62, 0.64, 0.67 })
    if water then cv:water(out, water, 0, W, { 0.012, 0.025, 0.03 }) end
    local img = love.image.newImageData(W * 2, H * 2)
    img:mapPixel(function(x, y) local i = (floor(y / 2) * W + floor(x / 2)) * 3 return clamp(out[i], 0, 1), clamp(out[i + 1], 0, 1), clamp(out[i + 2], 0, 1), 1 end)
    local f = assert(io.open(path, "wb"), "run this from the repository root") f:write(img:encode("png"):getString()) f:close()
    print("wrote " .. path)
  end

  ---------------------------------------------------------------- land and mud
  local VELVET = fine({ "#21160f", "#3d2a1b", "#62452b", "#8b6740", "#b78f5f" }, 2)
  local function moleCricket(rot, y, open)
    local c = new(rot) c.y = y or 0
    for i = 0, 2 do c:L({ { -14 + i * 12, -12, 3 }, { -22 + i * 13, -2, 2.4 }, { -28 + i * 14, 6, 1.2 } }, VELVET, -0.5) end
    c:S({ { -62, -16, 1 }, { -80, -24, 0.8 }, { -96, -22, 0.6 } }, VELVET) c:S({ { -62, -14, 1 }, { -82, -14, 0.8 }, { -98, -8, 0.6 } }, VELVET)
    c:E(-32, -17, 36, 13, VELVET, { rot = 0.06, color = function(lx) if (lx + 60) % 8 < 1.3 then return VELVET[2] end end })
    c:E(-20, -23, 24, 9, { "#4a3b20", "#77602f", "#a58a48", "#cdb672" }, { rot = 0.12, color = function(lx, ly) if abs(ly - lx * 0.2) < 0.7 or (lx + ly * 2 + 60) % 9 < 1 then return "#5d4a27" end end }) -- short, crumpled wings
    c:E(15, -20, 24, 17, VELVET, { bias = 0.05, color = function(lx, ly, nx, ny) if hash(lx, ly) > 0.84 then return Kit.tone(VELVET, nx, ny, 0.4) end end })
    c:E(40, -18, 13, 11, VELVET) c:eye(46, -19, 2.8)
    c:S({ { 47, -20, 1 }, { 60, -34, 0.8 }, { 76, -36, 0.6 } }, VELVET, 0.3) c:S({ { 47, -18, 1 }, { 64, -26, 0.8 }, { 82, -24, 0.6 } }, VELVET, 0.3)
    c:L({ { 46, -11, 3 }, { 53, -8, 2 }, { 50, -4, 1 } }, THORN, -0.3)
    -- digging hands
    local hy = open and -6 or 2
    c:L({ { 20, -9, 7 }, { 38, -4 + hy, 6 } }, VELVET, 0.1) c:E(50, -5 + hy, 13, 9, VELVET, { rot = open and -0.5 or 0.25 })
    for i = 0, 3 do local a = (open and -0.9 or -0.3) + i * 0.38 c:L({ { 55 + cos(a) * 5, -5 + hy + sin(a) * 5, 2.8 }, { 58 + cos(a) * 15, -4 + hy + sin(a) * 14, 0.7 } }, THORN, 0.1) end
    -- an acorn cap for a helmet, with a bit of glowing fungus for a lamp
    c:E(39, -27, 16, 11, { "#3b2a1a", "#5f4629", "#8a6a3f", "#b8945e" }, { rot = 0.1, color = function(lx, ly) if ly > 3 then return false end if (floor(lx) + floor(ly) * 2) % 5 == 0 then return "#4a3420" end end })
    c:L({ { 23, -25, 2 }, { 55, -22, 2 } }, { "#3b2a1a", "#8a6a3f", "#b8945e" }) c:L({ { 37, -37, 1.8 }, { 33, -44, 1.3 } }, { "#3b2a1a", "#8a6a3f" }) c:glow(53, -28, 3.6)
    c:L({ { -22, -14, 6 }, { -34, -30, 4 }, { -44, -2, 2 }, { -36, 0, 1.4 } }, VELVET, 0.1)
    return c:done()
  end
  pictures["mole-cricket"] = function(path)
    local cv = strip("#3a4340", "#20211e") grass(cv, 0, W, 170, 40, 60, 3)
    ground(cv, 0, W, 170)
    for k = 0, 90 do local x = 92 + k local h = 22 * sin(pi * k / 90) ^ 0.8 for q = 0, h / 2 do cv:px(x / 2, 86 - q, MUD[clamp(floor(1 + hash(k, q) * 2.4), 1, 3)]) end end -- the ridge
    dots(cv, { { 150, 138 }, { 166, 130 }, { 176, 144 }, { 134, 134 }, { 186, 154 } }, "#6a5a42", 2)
    frog(cv, "run", 3, 238, 172)
    put(cv, moleCricket(-0.75, -4, true), 372, 172)
    for i = 1, 26 do local a = -pi * hash(i, 2) dots(cv, { { 352 + cos(a) * 54 * hash(i, 4) * 1.4, 170 + sin(a) * 46 * hash(i, 5) } }, "#6a5a42", 1 + i % 3) end
    put(cv, moleCricket(0, 0), 545, 172)
    shine(cv, 598, 144, 34, 0.7)
    save(cv, path)
  end

  local NIGHT = fine({ "#0c1119", "#18222f", "#28384a", "#456075", "#8fb0bb" }, 2)
  local RUST = fine({ "#431a0f", "#7c3318", "#b85424", "#e2803a", "#f7b56c" }, 2)
  local function bombardier(rot, hot)
    local c = new(rot)
    local function leg(x, k, f, d) c:L({ { x, -14, 2.6 }, { k, -20, 2.2 }, { f, 0, 1 } }, RUST, d and -0.6 or 0) end
    leg(-10, -26, -32, true) leg(6, 14, 12, true) leg(20, 34, 36, true)
    c:L({ { -40, -20, 7 }, { -56, -21, 5 } }, { "#4a3420", "#7d5c36", "#ab8650" }, 0) c:L({ { -56, -21, 6 }, { -62, -21, 7 } }, { "#4a3420", "#7d5c36", "#ab8650" }, 0.2) -- the seed pod at its tail
    c:E(-16, -22, 31, 17, NIGHT, { bias = -0.05, color = function(lx, ly, nx, ny) if ny < 0.4 and (ly * 1.2 + 40) % 6 < 1 then return Kit.tone(NIGHT, nx, ny, -0.5) end end })
    if hot then for _, p in ipairs({ { -26, -18, 6 }, { -12, -17, 5 } }) do c:glow(p[1], p[2], p[3]) end c:glow(-62, -21, 4) end
    c:E(20, -20, 12, 10, RUST) c:E(33, -19, 9, 8, RUST) c:eye(36, -22, 2.8, { "#0c0a08", "#2a2020" })
    c:S({ { 40, -23, 1.6 }, { 54, -36, 1.2 }, { 72, -38, 0.8 } }, RUST, 0.2) c:S({ { 40, -21, 1.6 }, { 58, -28, 1.2 }, { 76, -26, 0.8 } }, RUST, 0.2) c:L({ { 41, -15, 2 }, { 47, -12, 1 } }, THORN)
    leg(-16, -36, -44) leg(4, 6, 0) leg(18, 28, 26)
    return c:done()
  end
  pictures["bombardier-beetle"] = function(path)
    local cv = strip("#4a4638", "#24211b") grass(cv, 0, W, 170, 34, 70, 11) ground(cv, 0, W, 170)
    put(cv, bombardier(0), 90, 172)
    put(cv, bombardier(0.32, true), 250, 164, true) shine(cv, 268, 142, 46, 0.7) shine(cv, 310, 124, 26, 0.8) -- turned round, heating up
    put(cv, bombardier(0.1, true), 420, 170, true)
    cv.s = 1
    for i = 0, 1400 do local d = hash(i, 1) ^ 0.7 * 118 local s = (hash(i, 2) - 0.5) * (4 + d * 0.42) local q = d / 118 -- the boiling jet, turning to steam
      cv:px(486 + d, 143 - d * 0.1 + s, hex(q < 0.25 and "#fff5cd" or q < 0.5 and "#ffdc86" or q < 0.7 and "#e08a32" or "#b9b2a4"), 1 - q * 0.65, q < 0.7 and 1 or 0.4) end
    cv.s = 2
    shine(cv, 500, 142, 70, 0.6) frog(cv, "rise", 1, 566, 112, true)
    save(cv, path)
  end

  local SNAKE = fine({ "#1c241f", "#33413a", "#546459", "#7d8f7e", "#aebaa1" }, 2)
  local SBELLY = { "#5c5a48", "#96927a", "#cbc5a6", "#ece6cb" }
  local function scales(b, pts, rad, belly)
    b:stroke(pts, rad, belly and SBELLY or SNAKE, 0)
    for i = 3, #pts - 3, 3 do
      local dx, dy = pts[i + 1][1] - pts[i - 1][1], pts[i + 1][2] - pts[i - 1][2] local l = max(0.1, sqrt(dx * dx + dy * dy)) local nx, ny = -dy / l, dx / l
      if belly then b:line(pts[i][1] - nx * rad[i] * 0.7, pts[i][2] - ny * rad[i] * 0.7, pts[i][1] + nx * rad[i] * 0.7, pts[i][2] + ny * rad[i] * 0.7, i % 2 == 0 and "#2a2f2c" or "#77735d")
      else for _, k in ipairs({ -0.5, 0.3 }) do b:line(pts[i][1] + nx * rad[i] * k, pts[i][2] + ny * rad[i] * k, pts[i][1] + nx * rad[i] * (k + 0.35), pts[i][2] + ny * rad[i] * (k + 0.35), "#161c19") end end
    end
  end
  local function snake(dead)
    local c = new()
    local body = dead and { { -150, -4, 2 }, { -110, -8, 6 }, { -70, -20, 10 }, { -40, -9, 12 }, { 0, -11, 13 }, { 40, -10, 12 }, { 74, -8, 9 } }
      or { { -120, -4, 1.5 }, { -70, -6, 6 }, { 0, -8, 11 }, { 48, -14, 13 }, { 30, -30, 13 }, { -28, -26, 13 }, { -48, -38, 13 }, { -10, -48, 13 }, { 26, -58, 12 }, { 34, -84, 11 }, { 24, -108, 9.5 }, { 40, -124, 9 } }
    local pts, rad = smooth(body, 9) scales(c.b, pts, rad, dead)
    local hx, hy, r = dead and 90 or 54, dead and -7 or -126, dead and 0.1 or 0.12
    c.x, c.y, c.r = hx, hy, r
    -- a collar of marsh marigolds where the real one is yellow
    for i = -2, 2 do local v = i * 4.4 c:E(-15 + abs(i), v, 4.6, 3.6, { "#8a5a12", "#d59a1f", "#f4c93c", "#ffe88a" }, { rot = i * 0.5 }) c.b:set(select(1, c:P(-15 + abs(i), v)), select(2, c:P(-15 + abs(i), v)), "#8a5a12") end
    if dead then
      c:E(4, -3, 16, 6, SBELLY) c:E(4, 5, 14, 5, SNAKE) c:L({ { 8, 1, 3 }, { 19, 1, 2 } }, { "#5b1f2b", "#a34a58" }) -- mouth open, on its back
      c:S({ { 17, 1, 1.6 }, { 28, 5, 1.4 }, { 33, 12, 1 } }, { "#7b2536", "#c65a68" }) c:L({ { -2, 7, 1.4 }, { 3, 6, 1.4 } }, { "#0b0906" })
    else
      c:E(2, 0, 18, 9, SNAKE, { bias = 0.05 }) c:L({ { 19, 3, 1 }, { 2, 5, 1.2 }, { -10, 3, 1 } }, { "#161c19" })
      c:E(5, -3, 4, 4, { "#8f5d14", "#d29a26", "#f5cf4e" }) c:E(5, -3, 1.8, 3, { "#0b0906" }, { seam = false })
      c:S({ { 20, 2, 1.2 }, { 30, 4, 1 } }, { "#7b2536", "#c65a68" }) c:L({ { 30, 4, 0.9 }, { 36, 1, 0.7 } }, { "#c65a68" }) c:L({ { 30, 4, 0.9 }, { 36, 8, 0.7 } }, { "#c65a68" })
    end
    return c:done()
  end
  pictures["grass-snake"] = function(path)
    local cv = strip("#46563f", "#1f271f") grass(cv, 0, W, 180, 60, 90, 17) ground(cv, 0, W, 180)
    put(cv, snake(), 160, 182) frog(cv, "idle", 1, 300, 182, true)
    put(cv, snake(true), 500, 182)
    save(cv, path)
  end

  local FURB = fine({ "#15151b", "#25262e", "#3a3c46", "#5b5e69", "#8b8f97" }, 2)
  local FURW = { "#6c6a66", "#a09c92", "#cfcabb", "#eeeadb" }
  local function shrew(o)
    local c = new(o.rot)
    local g = o.run and 1 or 0
    c:S({ { -36, -14, 3 }, { -58, -20 - g * 6, 2.2 }, { -84, -12 - g * 14, 1.2 } }, FURB, 0.2)
    c:L({ { -20, -8, 5 }, { -30 - g * 14, -3, 3 }, { -36 - g * 18, -1, 1.6 } }, FURB, -0.4) c:L({ { 18, -8, 4 }, { 24 + g * 16, -3, 2.6 }, { 30 + g * 18, 0, 1.4 } }, FURB, -0.4)
    c:E(-4, -18, 36, 17, FURB, { rot = -0.04, color = function(lx, ly, nx, ny)
      if ly > 6 + sin(lx * 0.2) * 1.5 then return Kit.tone(FURW, nx, ny * 0.5, 0.1) end
      if hash(floor(lx / 3), floor(ly)) > 0.8 then return Kit.tone(FURB, nx, ny, 0.4) end end })
    -- a snail shell on its back for a larder
    c:E(-14, -36, 15, 14, { "#4b3520", "#7d5a32", "#b28a50", "#dcbc80", "#f3e2b4" }, { color = function(lx, ly) local a, d = math.atan2(ly, lx), sqrt(lx * lx + ly * ly) if (d + a * 1.15 + 20) % 7.2 < 1.3 then return "#5e4124" end end })
    c:S({ { -26, -26, 1.4 }, { -10, -20, 1.6 }, { 6, -30, 1.4 } }, REED, 0.1)
    c:S({ { 22, -20, 13 }, { 38, -20, 9 }, { 52, -16, 5 }, { 62, -15, 2.6 } }, FURB, 0.05) c:S({ { 30, -12, 5 }, { 46, -11, 3.4 }, { 58, -12, 1.6 } }, FURW, 0)
    c:E(63, -16, 3, 2.6, { "#6b3038", "#b8606a", "#e39a9c" }) c:eye(40, -23, 2.2, { "#0b0906" }) c:E(25, -27, 4, 3.4, FURB, { bias = -0.4 })
    for i = -1, 1 do c.b:line(select(1, c:P(56, -14)), select(2, c:P(56, -14)), select(1, c:P(68, -10 + i * 6)), select(2, c:P(68, -10 + i * 6)), "#cfcabb", true) end
    if o.bite then c:E(48, -7, 11, 3.4, FURW, { rot = 0.35 }) c:L({ { 54, -11, 1.8 }, { 55, -4, 0.7 } }, { "#8c2f2a", "#d9604a", "#f6e6d0" }) for _, p in ipairs({ { 56, 0 }, { 53, 6 } }) do c:E(p[1], p[2], 1.8, 2.4, { "#4b7a22", "#9ccb3e", "#dcf28a" }) end end
    c:L({ { -24, -8, 6 }, { -18 - g * 22, -3, 3.4 }, { -10 - g * 26, 0, 1.8 } }, FURB, 0.1) c:L({ { 14, -8, 5 }, { 14 + g * 22, -3, 3 }, { 21 + g * 24, 0, 1.6 } }, FURB, 0.1)
    return c:done()
  end
  pictures["water-shrew"] = function(path)
    local cv = strip("#3b4a4c", "#1e2422") grass(cv, 0, W, 170, 40, 80, 23) ground(cv, 0, W, 170)
    put(cv, shrew({ run = true, rot = -0.06 }), 110, 168) dots(cv, { { 30, 166 }, { 16, 160 }, { 44, 158 } }, "#6a5a42", 2)
    put(cv, shrew({ bite = true, rot = -0.2 }), 290, 170) frog(cv, "apex", 1, 392, 140, true)
    put(cv, shrew({}), 530, 172)
    local f = new() f:E(0, 0, 7, 5, NIGHT) f:E(-3, -6, 7, 3, { "#8fa6a4", "#c9dcd6" }, { rot = 0.5 }) f:glow(6, 1, 2.6) put(cv, f:done(), 606, 160) shine(cv, 612, 161, 22, 0.8)
    save(cv, path)
  end

  local DEWRED = { "#5a1420", "#96283a", "#cf4a50", "#f08a76" }
  local LEAFY = fine({ "#26361f", "#43592c", "#6d8539", "#a3b252", "#d6d784" }, 2)
  -- one leaf on its stalk; shut: 0..1 how far its hairs have folded in
  local function sunLeaf(c, x0, y0, x, y, r, shut)
    c:S({ { x0, y0, 2.6 }, { (x0 + x) / 2 + (x - x0) * 0.15, (y0 + y) / 2 + 6, 2.2 }, { x, y, 2 } }, LEAFY, -0.1)
    c:E(x, y, r, r * 0.8, LEAFY, { color = function(lx, ly) if hash(floor(lx / 2), floor(ly / 2)) > 0.72 then return DEWRED[3] end end })
    for i = 0, 15 do
      local a = i / 16 * 2 * pi
      local far = r * (1.75 - shut * 0.9)
      local bx, by = x + cos(a) * r * 0.85, y + sin(a) * r * 0.7
      local mx, my = x + cos(a) * r * (1.4 - shut * 0.1), y + sin(a) * r * (1.25 - shut * 0.1) - 2
      local tx, ty = x + cos(a + shut * 0.8) * far, y + sin(a + shut * 0.8) * far * 0.9 - 2
      c:L({ { bx, by, 1.2 }, { mx, my, 1 }, { tx, ty, 0.8 } }, DEWRED, 0.2)
      c:E(tx, ty, 2.3, 2.3, i % 5 == 0 and GLOWS or { "#b8606a", "#f0b8b0", "#fff1ea" }, { seam = false, bias = 0.3 })
    end
  end
  pictures["sundew"] = function(path)
    local cv = strip("#4b4048", "#231d22") grass(cv, 0, W, 180, 44, 60, 29) ground(cv, 0, W, 180, ramp("#5d6b3c #46502f #343a26 #26281e #1b1b17"))
    local a = new() sunLeaf(a, -4, -2, -48, -34, 17, 0) sunLeaf(a, 4, -2, 46, -40, 18, 0) sunLeaf(a, 0, -2, -2, -74, 20, 0) put(cv, a:done(), 120, 182)
    for _, p in ipairs({ { 88, 140 }, { 178, 134 }, { 118, 100 } }) do shine(cv, p[1], p[2], 44, 0.3) end
    local d = new() sunLeaf(d, -4, -2, -46, -30, 16, 0) sunLeaf(d, 4, -2, 44, -36, 16, 0) sunLeaf(d, 0, -2, 0, -58, 26, 0.1) put(cv, d:done(), 330, 182) -- caught
    frog(cv, "fall", 3, 330, 128)
    local f = new() for i = -2, 2 do f:S({ { i * 11, 34, 1.2 }, { i * 13, 14, 1.2 }, { i * 7, 4, 1 } }, DEWRED, 0.2) f:E(i * 7, 3, 2.4, 2.4, { "#b8606a", "#f0b8b0", "#fff1ea" }, { seam = false }) end put(cv, f:done(), 330, 106)
    local g = new() sunLeaf(g, -4, -2, -46, -32, 16, 0.5) sunLeaf(g, 4, -2, 46, -36, 17, 0.8) sunLeaf(g, 0, -2, 0, -66, 22, 1) put(cv, g:done(), 530, 182)
    save(cv, path)
  end

  ---------------------------------------------------------------- on and under the water
  local MIRROR = fine({ "#080c12", "#121c28", "#22384a", "#4b7387", "#a9ccd0", "#f1fbf4" }, 2)
  local function whirligig()
    local c = new()
    c:L({ { 12, -4, 2 }, { 26, 2, 1.6 }, { 34, 0, 1 } }, RUST, 0) c:L({ { -10, 0, 2.6 }, { -18, 5, 2 } }, RUST) c:L({ { 2, 0, 2.6 }, { -4, 6, 2 } }, RUST)
    c:E(-2, -8, 25, 12, MIRROR, { bias = -0.2, color = function(lx, ly) if (lx + 9) ^ 2 + (ly + 5) ^ 2 < 8 then return MIRROR[#MIRROR] end if abs(ly + 0.5) < 0.6 and lx < 14 then return MIRROR[2] end end })
    c:E(21, -8, 8, 9, MIRROR) c:E(24, -13, 3.4, 3, EYE) c:E(24, -3, 3.4, 3, { "#0b2a2c", "#1f7a74", "#7fe0c4" }) -- an eye for the air and one for the water
    return c:done()
  end
  pictures["whirligig-beetle"] = function(path)
    local cv = strip("#4d6268", "#2a3a40") grass(cv, 0, W, 150, 40, 90, 37, ramp("#42565a #394b50 #304146"))
    local WL = 150
    for i, p in ipairs({ { 96, 0 }, { 170, 1 }, { 236, 0 }, { 330, 0 }, { 402, 1 }, { 476, 0 }, { 556, 1 } }) do put(cv, whirligig(), p[1], WL + 5, p[2] == 1) end
    frog(cv, "dashDown", 1, 330, 104)
    cv.s = 1 for _, x in ipairs({ 60, 206, 440, 520 }) do for q = -16, 16 do cv:px(x + q, WL - 1, hex("#cfe8e2"), 0.7 * (1 - abs(q) / 17), 0.6) end end cv.s = 2
    save(cv, path, WL)
  end

  local OAR = fine({ "#2b2414", "#574a26", "#8a7a3e", "#bdae66", "#e9e0a6" }, 2)
  local POD = { "#3a2c1c", "#604a2c", "#8d7045", "#bb9b67", "#e0c894" }
  local function backswimmer(rot, stroke)
    local c = new(rot)
    c:E(-2, 4, 38, 11, POD, { color = function(lx, ly) if ly < -1 then return false end if (lx + ly * 0.4 + 60) % 10 < 1.1 then return POD[1] end end }) -- half a seed pod for a hull
    c:E(0, 0, 34, 9, OAR, { bias = 0.05, color = function(lx) if (lx + 60) % 9 < 1.2 and lx < 10 then return OAR[2] end end })
    c:E(30, 1, 8, 8, OAR) c:E(33, 2, 5, 6, { "#3c0f16", "#8a2430", "#d65a4c", "#ffb08a" }) c:L({ { 38, -2, 2 }, { 45, -7, 0.7 } }, THORN)
    for i = 0, 1 do c:L({ { 14 + i * 9, -5, 2 }, { 20 + i * 9, -13, 1.6 }, { 26 + i * 8, -9, 0.8 } }, OAR, 0.1) end
    for _, a in ipairs(stroke and { { -22, -18, -52, -10 }, { -26, -8, -50, 6 } } or { { 10, -13, 46, -15 }, { -20, -13, -50, -14 } }) do
      c:L({ { -4, -4, 3 }, { a[1], a[2], 2.6 }, { a[3], a[4], 1.4 } }, OAR, 0.15)
      for i = 2, 9 do local t = i / 9 local x, y = a[1] + (a[3] - a[1]) * t, a[2] + (a[4] - a[2]) * t c:L({ { x, y, 0.7 }, { x + (a[3] > 0 and 3 or -3), y + 5, 0.6 } }, OAR, 0.3) end -- the oar's fringe
    end
    return c:done()
  end
  pictures["backswimmer"] = function(path)
    local cv = strip("#56625a", "#2b3a38") grass(cv, 0, W, 90, 40, 70, 41) pool(cv, 0, W, 90)
    put(cv, backswimmer(0), 110, 110) frog(cv, "apex", 1, 118, 44)
    cv.s = 1 for q = -20, 20 do cv:px(118 + q, 91, hex("#0c1f22"), 0.6) end cv.s = 2
    put(cv, backswimmer(-0.95, true), 320, 88) dots(cv, { { 292, 74 }, { 350, 78 }, { 284, 60 }, { 362, 62 }, { 304, 84 } }, "#cfe8e2", 2)
    frog(cv, "rise", 1, 388, 62)
    put(cv, backswimmer(0.5), 530, 140)
    dots(cv, { { 500, 118 }, { 494, 106 }, { 505, 98 } }, "#cfe8e2", 1)
    save(cv, path)
  end

  local HONEY = fine({ "#33200f", "#66431d", "#9d6e2f", "#cfa152", "#f0d490" }, 2)
  local function waterTiger(o)
    local c = new()
    local p = o.snap and { { -20, -68, 2 }, { -14, -50, 7 }, { 4, -24, 11 }, { 14, 2, 12 }, { 6, 24, 9 }, { -4, 34, 6 } } or { { 0, -76, 2 }, { 4, -56, 6 }, { 12, -26, 10 }, { 12, 6, 12 }, { -2, 32, 9 }, { -8, 40, 6 } }
    local pts, rad = smooth(p, 9) c.b:stroke(pts, rad, HONEY, 0)
    for i = 5, #pts - 4, 5 do c.b:line(pts[i][1] - rad[i] * 0.8, pts[i][2], pts[i][1] + rad[i] * 0.8, pts[i][2] + 1, HONEY[2]) end
    c:glow(8, -20, 4.5) c:glow(13, -4, 3.4) -- what it ate last, still shining through
    c:L({ { p[1][1], p[1][2], 1.2 }, { p[1][1] - 8, p[1][2] - 5, 0.8 } }, HONEY) c:L({ { p[1][1], p[1][2], 1.2 }, { p[1][1] + 8, p[1][2] - 5, 0.8 } }, HONEY)
    for i = 0, 2 do local y = 6 + i * 11 c:L({ { 10, y, 2 }, { 34, y + 4 - i * 2, 1.6 }, { 44, y + 16, 0.8 } }, HONEY, 0.1) c:L({ { 4, y, 2 }, { -22, y + 2, 1.6 }, { -34, y + 12, 0.8 } }, HONEY, -0.4) end
    c.x, c.y, c.r = o.snap and 0 or -14, o.snap and 42 or 46, o.snap and 1.2 or 2.5
    c:E(6, 0, 15, 12, HONEY, { bias = 0.1 }) c:eye(9, -7, 2.4) c:eye(9, 7, 2.4)
    local w = o.snap and 3 or 17
    for _, s in ipairs({ -1, 1 }) do c:S({ { 17, s * 7, 3.4 }, { 28, s * w, 2.8 }, { 42, s * (w * 0.55), 0.7 } }, { "#2c140c", "#6b2f18", "#b5602c", "#eab070" }, 0.1) end
    return c:done()
  end
  pictures["water-tiger"] = function(path)
    local cv = strip("#4e5648", "#26302a") grass(cv, 0, W, 54, 30, 50, 43) pool(cv, 0, W, 54)
    grass(cv, 0, W, 220, 40, 60, 47, ramp("#27544b #1f463f #193a36"))
    put(cv, waterTiger({}), 130, 134) shine(cv, 140, 122, 40, 0.5)
    frog(cv, "dash", 3, 240, 160, true)
    put(cv, waterTiger({ snap = true }), 390, 122) shine(cv, 400, 110, 40, 0.5)
    put(cv, waterTiger({}), 540, 134, true) shine(cv, 530, 122, 40, 0.5)
    save(cv, path)
  end

  local LEECH = fine({ "#1b1f14", "#333a22", "#535d33", "#7e874b", "#adb274" }, 2)
  local function leech(p, full)
    local c = new()
    local pts, rad = smooth(p, 10) c.b:stroke(pts, rad, LEECH, 0)
    for i = 2, #pts - 2 do -- the two rusty stripes along its back
      local dx, dy = pts[i + 1][1] - pts[i - 1][1], pts[i + 1][2] - pts[i - 1][2] local l = max(0.1, sqrt(dx * dx + dy * dy))
      for _, k in ipairs({ -0.45, 0.1 }) do c.b:set(pts[i][1] - dy / l * rad[i] * k, pts[i][2] + dx / l * rad[i] * k, i % 5 < 4 and "#c8702c" or "#1b1f14") end
      if full and i % 9 == 4 then c:E(pts[i][1], pts[i][2], rad[i] * 0.5, rad[i] * 0.5, GLOWS, { seam = false, bias = 0.3 }) end
    end
    local a, z = pts[1], pts[#pts] c:E(a[1], a[2] + 1, rad[1] + 3, 3, LEECH) c:E(z[1], z[2] + 1, rad[#rad] + 2, 3, LEECH)
    return c:done()
  end
  pictures["leech"] = function(path)
    local cv = strip("#3c4a48", "#1b2422") grass(cv, 0, W, 180, 44, 80, 53) ground(cv, 0, W, 180)
    put(cv, leech({ { -26, -2, 5 }, { -20, -20, 6 }, { 0, -34, 6 }, { 18, -18, 4.6 }, { 26, -2, 3 } }), 80, 182)
    put(cv, leech({ { -40, -2, 5 }, { -14, -7, 5.4 }, { 14, -10, 4.6 }, { 44, -22, 3 } }), 190, 182)
    frog(cv, "idle", 1, 330, 182) put(cv, leech({ { -26, 10, 3 }, { -20, -4, 6 }, { -6, -14, 7 }, { 8, -8, 5 }, { 12, 0, 3 } }, true), 322, 160) shine(cv, 318, 152, 40, 0.6) -- drinking your light
    put(cv, leech({ { -26, -4, 7 }, { -8, -12, 12 }, { 12, -12, 12 }, { 28, -4, 6 } }, true), 520, 180) shine(cv, 522, 168, 60, 0.7) -- full, and rolling off
    save(cv, path)
  end

  local PLATE = fine({ "#1f1a18", "#3b302a", "#5f4c3e", "#8d735b", "#bfa483" }, 2)
  local function claw(c, x, y, a, k, gape)
    local s = c.r local ox, oy = c:P(x, y) local px, py = c.x, c.y
    c.x, c.y, c.r = ox, oy, s + a
    c:E(14 * k, 0, 17 * k, 11 * k, PLATE, { bias = 0.05, color = function(lx, ly, nx, ny) if noise(lx * 0.12, ly * 0.4, 3) > 0.66 then return Kit.tone(PLATE, nx, ny, -0.6) end if hash(floor(lx / 3), floor(ly / 3)) > 0.86 then return Kit.tone(PAD, nx, ny, 0) end end })
    c:S({ { 24 * k, -6 * k, 6 * k }, { 40 * k, -(8 + gape) * k, 4.6 * k }, { 54 * k, -(1 + gape * 0.5) * k, 1 } }, PLATE, 0.15) c:S({ { 24 * k, 5 * k, 5 * k }, { 38 * k, (6 + gape * 0.4) * k, 3.8 * k }, { 50 * k, 2 * k, 1 } }, PLATE, -0.1)
    for i = 0, 2 do c:L({ { (32 + i * 6) * k, -(5 + gape * 0.7) * k, 1.4 }, { (33 + i * 6) * k, -(1 + gape * 0.5) * k, 0.6 } }, THORN) end
    c.x, c.y, c.r = px, py, s
  end
  local function crayfish(o)
    local c = new(o.rot)
    for i = 0, 3 do c:L({ { 6 - i * 9, -12, 2.6 }, { 14 - i * 13, -20, 2.2 }, { 16 - i * 15, 0, 1 } }, PLATE, -0.5) end
    c:L({ { 26, -16, 5 }, { 42, -28, 5 } }, PLATE, -0.4) claw(c, 40, -30, -0.35, 0.85, o.gape or 2)
    -- the tail: a fan of bark scales, stretched out or tucked under for the kick
    local t = o.flick and { { -30, -17 }, { -44, -14 }, { -54, -6 }, { -54, 4 }, { -46, 10 } } or { { -32, -17 }, { -46, -15 }, { -59, -12 }, { -71, -9 }, { -82, -6 } }
    local fan = o.flick and 0.5 or pi
    for i = -2, 2 do c:E(t[5][1] + cos(fan + i * 0.36) * 13, t[5][2] + sin(fan + i * 0.36) * 12, 11, 4.6, PLATE, { rot = fan + i * 0.36, bias = 0.15 }) end
    for i = 5, 1, -1 do c:E(t[i][1], t[i][2], 10.5, 12 - i * 1.1, PLATE, { bias = 0.05 }) end
    c:E(2, -19, 33, 15, PLATE, { rot = -0.06, color = function(lx, ly, nx, ny) if noise(lx * 0.07, ly * 0.35, 5) > 0.63 then return Kit.tone(PLATE, nx, ny, -0.55) end if ny < -0.5 and noise(lx * 0.12, 4) > 0.5 then return Kit.tone(PAD, nx, ny, -0.2) end if abs(lx - 4 - ly * 0.4) < 0.8 then return PLATE[1] end end })
    c:L({ { 30, -24, 4 }, { 48, -29, 0.8 } }, THORN, 0) c:L({ { 30, -25, 2 }, { 35, -29, 2 } }, PLATE) c:eye(36, -30, 3.2)
    c:S({ { 36, -20, 1.4 }, { 62, -46, 1 }, { 96, -54, 0.6 } }, RUST, 0.1) c:S({ { 36, -18, 1.4 }, { 70, -38, 1 }, { 106, -38, 0.6 } }, RUST, 0.1)
    for i = 0, 3 do c:L({ { 10 - i * 9, -10, 3 }, { 20 - i * 13, -16, 2.4 }, { 22 - i * 15, 0, 1 } }, PLATE, 0.05) end
    c:L({ { 24, -12, 6 }, { 38, -10, 6 } }, PLATE, 0) claw(c, 36, -10, o.up and -0.55 or -0.1, 1, o.gape or 2)
    return c:done()
  end
  pictures["crayfish"] = function(path)
    local cv = strip("#454b4c", "#211f1e") grass(cv, 0, W, 170, 40, 70, 59) ground(cv, 0, W, 170)
    put(cv, crayfish({ up = true, gape = 3 }), 122, 172) frog(cv, "idle", 1, 262, 172, true)
    put(cv, crayfish({ rot = 0.12, flick = true, gape = 10 }), 440, 160)
    dots(cv, { { 500, 170 }, { 516, 164 }, { 532, 168 }, { 548, 160 }, { 560, 167 } }, "#6a5a42", 2)
    cv.s = 1 for i = 0, 2 do for q = 0, 34 do cv:px(556 + q + i * 6, 118 + i * 14, hex("#cfcabb"), 0.5 * (1 - q / 35), 0.3) end end cv.s = 2
    for y = 0, 110 do for x = 158, 168 do cv:px(x + 2, y, MUD[clamp(floor(2 + abs(x - 160) / 3 + hash(x, y)), 1, 5)]) end end -- driven against the wall
    save(cv, path)
  end

  local FISH = fine({ "#132026", "#24404a", "#3f6c74", "#79a7a2", "#cfe3cf" }, 2)
  local BLUSH = { "#5a1a18", "#a3342a", "#dc5c3c", "#f7a070" }
  local function stickleback(rot)
    local c = new(rot)
    for i = -1, 1, 2 do c:S({ { -40, 0, 2.4 }, { -52, i * 8, 2.4 }, { -60, i * 14, 0.8 } }, FISH, 0.2) end
    for i, u in ipairs({ -10, 4, 17 }) do c:L({ { u, -12, 2.6 }, { u - 7, -30 + i * 1.5, 0.6 } }, THORN, 0.1) end -- three thorns
    c:S({ { -44, 0, 2.4 }, { -26, 0, 6 }, { 0, 0, 13 }, { 22, 0, 12 }, { 38, 1, 6 }, { 44, 2, 3 } }, FISH, 0)
    c:S({ { -14, 7, 3 }, { 8, 9, 5 }, { 28, 8, 4 }, { 38, 5, 2 } }, BLUSH, 0.1)
    for i = 0, 5 do c:L({ { -26 + i * 7, -7, 1.6 }, { -26 + i * 7, 3, 1 } }, FISH, -0.6) end
    c:E(30, -3, 5.6, 5.6, { "#123a44", "#2c8f9a", "#8fe6da" }) c:E(31, -3, 2.6, 2.6, { "#0b0906" }, { seam = false })
    c:L({ { 14, 4, 2 }, { 4, 9, 4 } }, FISH, 0.4) c:L({ { 43, 3, 1 }, { 37, 5, 0.8 } }, { "#0b0906" })
    return c:done()
  end
  pictures["stickleback"] = function(path)
    local cv = strip("#5a6a66", "#2c3c3d") grass(cv, 0, W, 110, 40, 90, 61) pool(cv, 0, W, 110) ground(cv, 0, W, 204, ramp("#38504a #263b39 #182a2b #101d20 #0c1518"))
    local n = new() -- the nest: a tunnel of weed with his lights in it
    for i = 0, 60 do local a = hash(i, 1) * 2 * pi local x, y = cos(a) * 34 * sqrt(hash(i, 2)), sin(a) * 15 * sqrt(hash(i, 2)) - 12 n:S({ { x - 9, y + 3, 1.4 }, { x, y - 3, 1.8 }, { x + 9, y + hash(i, 4) * 5, 1 } }, i % 3 == 0 and REED or PAD, -0.1) end
    n:E(4, -11, 13, 8, { "#0c1414" }) for _, p in ipairs({ { 0, -9 }, { 8, -11 }, { 4, -14 }, { 10, -7 } }) do n:glow(p[1], p[2], 2.6) end
    put(cv, n:done(), 110, 204) shine(cv, 114, 192, 50, 0.7)
    put(cv, stickleback(-0.05), 200, 156)
    put(cv, stickleback(-0.85), 330, 84) put(cv, stickleback(0.75), 520, 78)
    dots(cv, { { 300, 104 }, { 312, 96 }, { 292, 92 }, { 350, 104 }, { 548, 102 } }, "#cfe8e2", 2)
    cv.s = 1 for i = 0, 40 do local t = i / 40 if i % 4 < 2 then cv:px(340 + 180 * t, 66 - 140 * t * (1 - t), hex("#cfe8e2"), 0.8, 0.5) end end cv.s = 2
    frog(cv, "apex", 1, 430, 86)
    save(cv, path)
  end

  local NEWT = fine({ "#141416", "#26272a", "#3f4142", "#64665f", "#97988a" }, 2)
  local FLAME = { "#8a3410", "#cf6418", "#f19a2c", "#ffce66" }
  local function newt(rear)
    local c = new()
    local p = rear and { { -96, -4, 1.4 }, { -62, -8, 5 }, { -30, -14, 9 }, { -6, -28, 12 }, { 4, -52, 12 }, { 8, -74, 9 } } or { { -100, -14, 1.4 }, { -66, -8, 5 }, { -34, -15, 9 }, { 0, -18, 12 }, { 30, -20, 10 }, { 44, -22, 8 } }
    local pts, rad = smooth(p, 9)
    local function n(i) local a, z = pts[max(1, i - 1)], pts[min(#pts, i + 1)] local dx, dy = z[1] - a[1], z[2] - a[2] local l = sqrt(dx * dx + dy * dy) return dy / l, -dx / l end
    c:L(rear and { { 6, -58, 4 }, { 26, -68, 3 }, { 38, -78, 1.6 } } or { { 28, -14, 4 }, { 40, -8, 3 }, { 46, 0, 1.6 } }, NEWT, -0.5) c:L({ { -26, -10, 5 }, { -14, -4, 3.4 }, { -8, 0, 1.8 } }, NEWT, -0.5)
    for i = 6, #pts - 5 do local nx, ny = n(i) local h = 8 + (i % 4) * 4.4 c:L({ { pts[i][1] + nx * rad[i] * 0.6, pts[i][2] + ny * rad[i] * 0.6, 2.4 }, { pts[i][1] + nx * (rad[i] + h) - 3, pts[i][2] + ny * (rad[i] + h), 0.8 } }, i % 4 == 3 and { "#6b3a1c", "#b06a2a", "#e2a04a" } or NEWT, 0.1) end -- the crest, tipped like flames
    c.b:stroke(pts, rad, NEWT, 0)
    for i = 12, #pts - 2 do local nx, ny = n(i) c:E(pts[i][1] - nx * rad[i] * 0.45, pts[i][2] - ny * rad[i] * 0.45, rad[i] * 0.52, rad[i] * 0.52, FLAME, { seam = false, bias = 0.1 }) end
    for i = 13, #pts - 3, 4 do local nx, ny = n(i) c:E(pts[i][1] - nx * rad[i] * (0.3 + hash(i, 1) * 0.4), pts[i][2] - ny * rad[i] * (0.3 + hash(i, 1) * 0.4), 2.2, 1.8, { "#141416" }, { seam = false }) c:E(pts[i][1] + nx * rad[i] * 0.4, pts[i][2] + ny * rad[i] * 0.4, 1.8, 1.6, { "#141416" }, { seam = false }) end
    for i = 4, 14 do local nx, ny = n(i) c.b:set(pts[i][1], pts[i][2], "#cfe0dc") c.b:set(pts[i][1], pts[i][2] + 1, "#9fb8b8") end -- the silver streak on his tail
    c.x, c.y, c.r = rear and 14 or 56, rear and -86 or -24, rear and -0.45 or 0.05
    c:E(2, 0, 17, 9, NEWT) c:L({ { 18, 3, 1 }, { 2, 5, 1 }, { -8, 3, 0.8 } }, { "#141416" }) c:S({ { 14, 6, 1.6 }, { 0, 8, 2.4 } }, FLAME) c:E(7, -5, 4, 3.8, { "#7a4a0c", "#d8921f", "#ffd45a" }) c:E(8, -5, 1.6, 2.4, { "#0b0906" }, { seam = false })
    c.x, c.y, c.r = 0, 0, 0
    c:L(rear and { { 2, -54, 4.4 }, { 22, -56, 3.4 }, { 34, -48, 1.8 } } or { { 22, -14, 4.6 }, { 22, -6, 3.4 }, { 32, 0, 1.8 } }, NEWT, 0.1) c:L({ { -32, -10, 5.6 }, { -28, -4, 3.6 }, { -18, 0, 2 } }, NEWT, 0.1)
    return c:done()
  end
  pictures["crested-newt"] = function(path)
    local cv = strip("#4a4a52", "#201f24") grass(cv, 0, W, 170, 40, 80, 67) ground(cv, 0, W, 170)
    put(cv, newt(), 130, 172) put(cv, newt(true), 370, 172) frog(cv, "apex", 1, 548, 128, true)
    cv.s = 1 for x = 440, 610 do local h = 3 + noise(x * 0.09, 5) * 4 for q = 0, h do cv:px(x, 174 - q, hex(q > h - 1.2 and "#e6f28a" or (x + q) % 7 < 2 and "#b7d24a" or "#7f9f2c"), 0.85, 0.6) end end cv.s = 2 -- poison left on the ground
    for i = 1, 7 do dots(cv, { { 440 + i * 23, 160 - hash(i, 7) * 22 } }, "#c8dc5a", 1 + i % 2) end shine(cv, 524, 170, 90, 0.12)
    save(cv, path)
  end

  ---------------------------------------------------------------- in the air
  local GRIT = fine({ "#221f1c", "#403a33", "#6a6051", "#9a8c74", "#cdbf9f" }, 2)
  local function horsefly(rot, beat)
    local c = new(rot)
    for i = 0, 2 do c:L({ { 4 + i * 7, 8, 2 }, { 0 + i * 9, 20, 1.6 }, { -10 + i * 9, 27, 0.8 } }, GRIT, -0.2) end
    c:E(-22, 4, 27, 12, GRIT, { rot = -0.12, color = function(lx, ly, nx, ny) if (lx + 40) % 10 < 3 then return Kit.tone(GRIT, nx, ny, -0.55) end end })
    c:E(8, -1, 18, 15, GRIT, { color = function(lx, ly, nx, ny) if (ly + 40) % 7 < 2.4 then return Kit.tone(GRIT, nx, ny, 0.35) end end })
    c:E(29, 1, 13, 14, { "#143a30", "#1f6b4c", "#48a865", "#a5e08a" }, { color = function(lx, ly, nx, ny) if (ly + lx * 0.3 + 40) % 7 < 2.6 then return Kit.tone({ "#5a1a3c", "#9c3a5c", "#e07a7a" }, nx, ny, 0) end end }) -- banded eyes
    c:L({ { 34, 12, 3 }, { 44, 24, 2.4 }, { 56, 36, 0.6 } }, THORN, 0.1) c:L({ { 36, -10, 1.6 }, { 46, -14, 0.8 } }, GRIT)
    c.b:outline(OUT, 1)
    local x, y = c:P(4, -13)
    for k = 0, 1 do c.b:wing({ x + k * 5, y }, { x - 52 + k * 10, y - (beat and 4 or 40) - k * 8 }, 14, { rim = "#b9ae98", vein = "#7d7160", membrane = "#6f665a", alpha = 0.42 }) end
    return c.b
  end
  pictures["horsefly"] = function(path)
    local cv = strip("#6a6a58", "#37382f") grass(cv, 0, W, 190, 50, 100, 71) ground(cv, 0, W, 190)
    frog(cv, "idle", 1, 90, 192) put(cv, horsefly(0), 120, 86, true) -- you stand still, and it loses you
    cv.s = 1 for i = 0, 90 do if i % 6 < 3 then local a = i / 90 * 2 * pi cv:px(120 + cos(a) * 74, 80 + sin(a) * 26, hex("#d9cfae"), 0.55, 0.4) end end cv.s = 2
    put(cv, horsefly(0.42, true), 390, 92) frog(cv, "run", 3, 520, 192)
    cv.s = 1 for i = 0, 3 do for q = 0, 40 do cv:px(330 - q * 0.9, 62 + i * 9 - q * 0.4, hex("#d9cfae"), 0.6 * (1 - q / 41), 0.4) end end cv.s = 2
    save(cv, path)
  end

  local LACE = { "#6d6450", "#a59a78", "#d8cda4", "#f7f0cf" }
  local function mayfly(rot, k)
    local c = new(rot) k = k or 1
    for i = -1, 1 do c:S({ { -18 * k, 4 * k, 0.8 }, { -38 * k, (6 + i * 7) * k, 0.7 }, { -58 * k, (2 + i * 15) * k, 0.6 } }, LACE, 0.2) end
    c:S({ { -20 * k, 4 * k, 1.6 * k }, { -8 * k, 1 * k, 2.6 * k }, { 4 * k, -2 * k, 4 * k }, { 11 * k, -3 * k, 3 * k } }, LACE, 0) c:E(13 * k, -4 * k, 3 * k, 3 * k, EYE)
    c:glow(-2 * k, 0, 2.4 * k) c:L({ { 8 * k, -1 * k, 1 }, { 20 * k, 4 * k, 0.8 }, { 26 * k, 0, 0.6 } }, LACE)
    c.b:outline("#3a3428", 1)
    local x, y = c:P(2 * k, -5 * k)
    c.b:wing({ x, y }, { x - 12 * k, y - 38 * k }, 11 * k, { rim = "#f7f0cf", vein = "#d8cda4", membrane = "#e9e6c8", alpha = 0.3 }) c.b:wing({ x + 2, y }, { x + 8 * k, y - 36 * k }, 9 * k, { rim = "#d8cda4", vein = "#b9ae88", membrane = "#d8dcc8", alpha = 0.22, rimAlpha = 0.6 })
    return c.b
  end
  pictures["mayfly"] = function(path)
    local cv = strip("#7a6a62", "#333a48") grass(cv, 0, W, 190, 40, 80, 73, ramp("#48504f #3d4648 #333c42"))
    for i = 1, 46 do local x, y = 20 + hash(i, 1) * 600, 190 - hash(i, 2) * 180 dots(cv, { { x, y } }, "#f0dca0", 1) shine(cv, x, y, 14, 0.5) end
    for i, p in ipairs({ { 80, 160 }, { 190, 128 }, { 300, 106 }, { 410, 70 }, { 250, 168 }, { 480, 140 }, { 370, 150 } }) do put(cv, mayfly(-0.25 + hash(i, 5) * 0.4, i > 4 and 0.7 or 1), p[1], p[2]) shine(cv, p[1], p[2], 34, 0.4) end
    frog(cv, "rise", 1, 312, 60)
    put(cv, mayfly(1.2), 580, 160) -- the dance over
    save(cv, path, 190)
  end

  ---------------------------------------------------------------- friendly or neutral
  pictures["caddisfly-larva"] = function(path)
    local cv = strip("#46524a", "#22261f") grass(cv, 0, W, 170, 44, 80, 79) ground(cv, 0, W, 170)
    local GRUB = fine({ "#3c3420", "#6f6238", "#a5965a", "#d6c98a", "#f3ebc0" }, 2)
    local TW = { { "#2d2520", "#483a2f", "#675443", "#87705a", "#a98f74" }, { "#25301f", "#42552e", "#6b8142", "#9cb061" }, { "#3a3f3e", "#596160", "#808a84", "#b1b7ac" } }
    local function caddis(out, seed)
      local c = new()
      if out then
        for i = 0, 2 do c:L({ { 40 + i * 6, -14, 2 }, { 48 + i * 9, -8, 1.8 }, { 46 + i * 11, 0, 0.9 } }, GRUB, -0.2) end
        c:S({ { 30, -18, 9 }, { 48, -21, 8 }, { 60, -26, 7 } }, GRUB, 0) c:E(65, -29, 10, 9.5, GRUB, { bias = 0.1, color = function(lx, ly) if abs(lx * 0.6 + ly + 3) < 1.4 and ly < 2 then return "#5b4a24" end end })
        c:eye(69, -30, 3.4, { "#0b0906", "#2a2018" }) c:L({ { 72, -24, 1.4 }, { 67, -22, 1 } }, { "#5b4a24" })
        c:L({ { 50, -18, 2.4 }, { 66, -14, 2 }, { 76, -20, 1.2 } }, GRUB, 0.2)
      end
      c:S({ { -62, -10, 6 }, { -30, -16, 14 }, { 8, -19, 17 }, { 36, -18, 15 } }, TW[1], -0.3)
      for i = 0, 74 do local t = hash(i, seed) local u, w = -64 + t * 102, 8 + 10 * sin(pi * min(1, t * 0.62 + 0.1)) local v = -14 - t * 5 + (hash(i, seed + 1) * 2 - 1) * w local a = (hash(i, seed + 2) - 0.5) * 0.9 local l = 7 + hash(i, seed + 3) * 9
        c:L({ { u - cos(a) * l, v - sin(a) * l, 2 }, { u + cos(a) * l, v + sin(a) * l, 1.5 } }, TW[i % 7 == 0 and 2 or i % 5 == 0 and 3 or 1], (hash(i, 9) - 0.5) * 0.5 - (v + 18) * 0.02) end
      -- what it has picked up on the way: shells, a berry, a seed pod key, a lost light in a husk
      c:E(-22, -24, 8, 7.5, { "#5e4124", "#a37a45", "#dcbc80", "#f3e2b4" }, { color = function(lx, ly) if (sqrt(lx * lx + ly * ly) + math.atan2(ly, lx) + 20) % 4.4 < 1 then return "#5e4124" end end }) c:E(6, -10, 5, 5, { "#5a1420", "#b03038", "#f08a76" }) c:E(18, -28, 6, 7, { "#4a3420", "#8d6f42", "#d0ae72" }) c:glow(18, -27, 3) c:E(-42, -12, 5, 4, { "#6d7a80", "#b9c4c2", "#f1f4ea" })
      c:S({ { 26, -34, 1 }, { 34, -46, 1.2 }, { 46, -48, 1 } }, REED) c:E(48, -42, 4, 5, REED) -- a bell of seed husk on a reed
      return c:done()
    end
    put(cv, caddis(true, 5), 130, 172) shine(cv, 148, 145, 34, 0.7) frog(cv, "idle", 1, 268, 172, true)
    put(cv, caddis(false, 5), 390, 172) shine(cv, 408, 145, 34, 0.7) put(cv, caddis(true, 21), 540, 172) shine(cv, 558, 145, 34, 0.7)
    save(cv, path)
  end

  local SHELL = fine({ "#15191a", "#272e2b", "#3e4a40", "#5f6e57", "#8f9b78" }, 2)
  local HIDE = fine({ "#14171a", "#242a2c", "#3b4442", "#5e6a60", "#8f9a84" }, 2)
  local function turtle(dive)
    local c = new(dive and 0.42 or 0)
    local function spots(lx, ly) if hash(floor(lx / 3), floor(ly / 3)) > 0.8 then return "#e0c84e" end end
    c:L({ { -56, -10, 10 }, { -76, dive and -14 or -3, 7 }, { -86, dive and -18 or 0, 3 } }, HIDE, -0.4) c:L({ { 40, -10, 10 }, { 62, dive and 6 or -4, 7 }, { 72, dive and 12 or 0, 3 } }, HIDE, -0.4)
    c:S({ { 56, -20, 11 }, { 76, -28, 10 }, { 92, dive and -24 or -38, 11 } }, HIDE, 0) local hy = dive and -24 or -40
    c:E(98, hy, 15, 11, HIDE, { color = spots }) c:L({ { 112, hy + 4, 1 }, { 100, hy + 6, 1.2 }, { 90, hy + 4, 0.8 } }, { "#0c0f10" }) c:E(103, hy - 4, 4, 3.6, { "#8a5a12", "#e0a92c", "#ffe27a" }) c:E(104, hy - 4, 1.7, 1.9, { "#0b0906" }, { seam = false }) c:L({ { 98, hy - 8, 1.4 }, { 107, hy - 7, 1.4 } }, HIDE, 0.3)
    c:E(0, -14, 70, 12, { "#5a5030", "#8f8248", "#c2b46c" }, { bias = -0.3 })
    c:E(0, -28, 74, 34, SHELL, { bias = -0.05, color = function(lx, ly, nx, ny) if ly > 16 then return false end
      local g = abs(ly + 8) < 0.9 or (floor((lx + 200 + (ly > -8 and 14 or 0)) % 28) < 1) if g and ny > -0.9 then return SHELL[1] end
      if ny < -0.25 and noise(lx * 0.05, ly * 0.08, 7) > 0.46 then return Kit.tone(PAD, nx, ny, hash(lx, ly) * 0.4 - 0.3) end end })
    for i, m in ipairs({ { -40, -56 }, { -30, -60 }, { 36, -57 } }) do c:L({ { m[1], m[2] + 6, 1.8 }, { m[1], m[2] - 6, 1.6 } }, { "#8f866c", "#d8cfb0" }) c:E(m[1], m[2] - 8, 7 - i, 4, { "#7a4a2a", "#c0834a", "#eabf84" }, { color = function(_, ly) if ly > 1.4 then return false end end }) end -- mushrooms on his back
    c:S({ { 52, -48, 1.4 }, { 58, -62, 1.2 }, { 54, -76, 0.8 } }, PAD) c:E(50, -72, 6, 2.6, PAD, { rot = 0.4 }) c:E(60, -66, 6, 2.6, PAD, { rot = -0.5 })
    c:L({ { -42, -12, 12 }, { -50, -4, 9 }, { -42, dive and -4 or 0, 4 } }, HIDE, 0) c:L({ { 34, -12, 12 }, { 48, dive and 4 or -5, 9 }, { 60, dive and 12 or 0, 4 } }, HIDE, 0)
    return c:done()
  end
  pictures["pond-turtle"] = function(path)
    local cv = strip("#5b6a5c", "#2b3630") grass(cv, 0, W, 140, 44, 90, 83) pool(cv, 330, W, 140) ground(cv, 0, 330, 158)
    for x = 165, 319 do cv:px(x, 70, hex("#b7d6cc"), 0.7, 0.6) end
    put(cv, turtle(), 150, 160) frog(cv, "idle", 1, 150, 100)
    put(cv, turtle(true), 470, 150) frog(cv, "rise", 1, 560, 62)
    dots(cv, { { 414, 132 }, { 398, 122 }, { 566, 134 }, { 580, 124 }, { 546, 128 } }, "#cfe8e2", 2)
    save(cv, path)
  end

  return pictures
end

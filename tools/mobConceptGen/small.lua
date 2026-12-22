-- The regular mobs drawn from concept/mobs/wetland-creatures.md, one strip each with its key poses. Painted at the game's
-- scale and saved twice as large. main.lua hands over its helpers in e and gets the pictures back.
return function(e)
  local Cv, frog, mob, shine = e.Cv, e.frog, e.mob, e.shine
  local ramp, hex, clamp, hash = Cv.ramp, Cv.hex, Cv.clamp, Cv.hash
  local noise, floor, min, max, abs, sin, cos, sqrt, pi = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.pi
  local W, H = 640, 220
  local pictures = {}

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
  pictures["mole-cricket"] = function(path)
    local cv = strip("#3a4340", "#20211e") grass(cv, 0, W, 170, 40, 60, 3)
    ground(cv, 0, W, 170)
    mob(cv, "mole-cricket", "lamp", 3, 90, 171) shine(cv, 90, 158, 40, 0.5)
    frog(cv, "run", 3, 190, 172)
    mob(cv, "mole-cricket", "burst", 2, 330, 171)
    mob(cv, "mole-cricket", "dazzled", 3, 520, 172)
    shine(cv, 576, 149, 34, 0.7)
    save(cv, path)
  end

  pictures["bombardier-beetle"] = function(path)
    local cv = strip("#4a4638", "#24211b") grass(cv, 0, W, 170, 34, 70, 11) ground(cv, 0, W, 170)
    mob(cv, "bombardier-beetle", "walk", 1, 90, 172)
    mob(cv, "bombardier-beetle", "aim", 5, 232, 172, true) shine(cv, 246, 158, 46, 0.6) shine(cv, 286, 134, 26, 0.6) -- turned round, heating up
    mob(cv, "bombardier-beetle", "fire", 3, 420, 172, true)
    shine(cv, 500, 134, 60, 0.6) frog(cv, "rise", 1, 566, 96, true)
    save(cv, path)
  end

  pictures["grass-snake"] = function(path)
    local cv = strip("#46563f", "#1f271f") grass(cv, 0, W, 180, 60, 90, 17) ground(cv, 0, W, 180)
    mob(cv, "grass-snake", "sway", 2, 140, 182) frog(cv, "idle", 1, 272, 182, true)
    mob(cv, "grass-snake", "play dead", 3, 460, 182)
    save(cv, path)
  end

  pictures["water-shrew"] = function(path)
    local cv = strip("#3b4a4c", "#1e2422") grass(cv, 0, W, 170, 40, 80, 23) ground(cv, 0, W, 170)
    mob(cv, "water-shrew", "run", 3, 100, 172) dots(cv, { { 30, 166 }, { 16, 160 }, { 44, 158 } }, "#6a5a42", 2)
    mob(cv, "water-shrew", "bite", 2, 290, 172) frog(cv, "apex", 1, 402, 140, true)
    mob(cv, "water-shrew", "eat", 2, 520, 172) shine(cv, 591, 167, 22, 0.8)
    save(cv, path)
  end

  pictures["sundew"] = function(path)
    local cv = strip("#4b4048", "#231d22") grass(cv, 0, W, 180, 44, 60, 29) ground(cv, 0, W, 180, ramp("#5d6b3c #46502f #343a26 #26281e #1b1b17"))
    mob(cv, "sundew", "open", 1, 120, 182)
    for _, p in ipairs({ { 88, 140 }, { 178, 134 }, { 118, 100 } }) do shine(cv, p[1], p[2], 44, 0.3) end
    mob(cv, "sundew", "fold", 2, 330, 182)
    frog(cv, "fall", 3, 330, 116) -- caught
    mob(cv, "sundew", "shut", 1, 530, 182)
    save(cv, path)
  end

  ---------------------------------------------------------------- on and under the water
  pictures["whirligig-beetle"] = function(path)
    local cv = strip("#4d6268", "#2a3a40") grass(cv, 0, W, 150, 40, 90, 37, ramp("#42565a #394b50 #304146"))
    local WL = 150
    for i, p in ipairs({ { 96, 0 }, { 170, 1 }, { 236, 0 }, { 330, 0 }, { 402, 1 }, { 476, 0 }, { 556, 1 } }) do mob(cv, "whirligig-beetle", "circle", i % 4 + 1, p[1], WL + 1, p[2] == 1) end
    frog(cv, "dashDown", 1, 330, 104)
    cv.s = 1 for _, x in ipairs({ 60, 206, 440, 520 }) do for q = -16, 16 do cv:px(x + q, WL - 1, hex("#cfe8e2"), 0.7 * (1 - abs(q) / 17), 0.6) end end cv.s = 2
    save(cv, path, WL)
  end

  pictures["backswimmer"] = function(path)
    local cv = strip("#56625a", "#2b3a38") grass(cv, 0, W, 90, 40, 70, 41) pool(cv, 0, W, 90)
    mob(cv, "backswimmer", "hang", 1, 110, 110) frog(cv, "apex", 1, 118, 44)
    cv.s = 1 for q = -20, 20 do cv:px(118 + q, 91, hex("#0c1f22"), 0.6) end cv.s = 2
    mob(cv, "backswimmer", "strike", 4, 312, 84)
    frog(cv, "rise", 1, 388, 62)
    mob(cv, "backswimmer", "fall", 2, 530, 140)
    dots(cv, { { 500, 118 }, { 494, 106 }, { 505, 98 } }, "#cfe8e2", 1)
    save(cv, path)
  end

  pictures["water-tiger"] = function(path)
    local cv = strip("#4e5648", "#26302a") grass(cv, 0, W, 54, 30, 50, 43) pool(cv, 0, W, 54)
    grass(cv, 0, W, 220, 40, 60, 47, ramp("#27544b #1f463f #193a36"))
    mob(cv, "water-tiger", "hang", 2, 130, 56) shine(cv, 140, 112, 40, 0.5)
    frog(cv, "dash", 3, 240, 160, true)
    mob(cv, "water-tiger", "locked", 2, 380, 56) shine(cv, 388, 112, 40, 0.5)
    mob(cv, "water-tiger", "swing", 1, 540, 56, true) shine(cv, 530, 112, 40, 0.3)
    save(cv, path)
  end

  pictures["leech"] = function(path)
    local cv = strip("#3c4a48", "#1b2422") grass(cv, 0, W, 180, 44, 80, 53) ground(cv, 0, W, 180)
    mob(cv, "leech", "loop", 2, 70, 182)
    mob(cv, "leech", "reach", 2, 190, 182)
    frog(cv, "idle", 1, 336, 182) mob(cv, "leech", "drink", 4, 312, 182) shine(cv, 308, 160, 40, 0.6) -- drinking your light
    mob(cv, "leech", "roll", 1, 520, 182) shine(cv, 520, 168, 60, 0.7) -- full, and rolling off
    save(cv, path)
  end

  pictures["crayfish"] = function(path)
    local cv = strip("#454b4c", "#211f1e") grass(cv, 0, W, 170, 40, 70, 59) ground(cv, 0, W, 170)
    mob(cv, "crayfish", "walk", 1, 122, 172) frog(cv, "idle", 1, 268, 172, true)
    mob(cv, "crayfish", "flick", 2, 462, 146)
    dots(cv, { { 500, 170 }, { 516, 164 }, { 532, 168 }, { 548, 160 }, { 560, 167 } }, "#6a5a42", 2)
    cv.s = 1 for i = 0, 2 do for q = 0, 34 do cv:px(556 + q + i * 6, 118 + i * 14, hex("#cfcabb"), 0.5 * (1 - q / 35), 0.3) end end cv.s = 2
    for y = 0, 110 do for x = 158, 168 do cv:px(x + 2, y, MUD[clamp(floor(2 + abs(x - 160) / 3 + hash(x, y)), 1, 5)]) end end -- driven against the wall
    save(cv, path)
  end

  pictures["stickleback"] = function(path)
    local cv = strip("#5a6a66", "#2c3c3d") grass(cv, 0, W, 110, 40, 90, 61) pool(cv, 0, W, 110) ground(cv, 0, W, 204, ramp("#38504a #263b39 #182a2b #101d20 #0c1518"))
    mob(cv, "stickleback", "nest", 1, 110, 206) shine(cv, 112, 197, 50, 0.6)
    mob(cv, "stickleback", "swim", 1, 200, 150)
    mob(cv, "stickleback", "leap", 2, 330, 80) mob(cv, "stickleback", "leap", 5, 520, 78)
    dots(cv, { { 300, 104 }, { 312, 96 }, { 292, 92 }, { 350, 104 }, { 548, 102 } }, "#cfe8e2", 2)
    cv.s = 1 for i = 0, 40 do local t = i / 40 if i % 4 < 2 then cv:px(340 + 180 * t, 66 - 140 * t * (1 - t), hex("#cfe8e2"), 0.8, 0.5) end end cv.s = 2
    frog(cv, "apex", 1, 430, 86)
    save(cv, path)
  end

  pictures["crested-newt"] = function(path)
    local cv = strip("#4a4a52", "#201f24") grass(cv, 0, W, 170, 40, 80, 67) ground(cv, 0, W, 170)
    mob(cv, "crested-newt", "strut", 1, 120, 172) mob(cv, "crested-newt", "sway", 1, 350, 172) frog(cv, "apex", 1, 540, 128, true)
    mob(cv, "crested-newt", "poison", 1, 524, 172) shine(cv, 524, 170, 90, 0.12)
    save(cv, path)
  end

  ---------------------------------------------------------------- in the air
  pictures["horsefly"] = function(path)
    local cv = strip("#6a6a58", "#37382f") grass(cv, 0, W, 190, 50, 100, 71) ground(cv, 0, W, 190)
    frog(cv, "idle", 1, 90, 192) mob(cv, "horsefly", "look", 2, 120, 86, true) -- you stand still, and it loses you
    cv.s = 1 for i = 0, 90 do if i % 6 < 3 then local a = i / 90 * 2 * pi cv:px(120 + cos(a) * 74, 80 + sin(a) * 26, hex("#d9cfae"), 0.55, 0.4) end end cv.s = 2
    mob(cv, "horsefly", "dive", 1, 390, 100) frog(cv, "run", 3, 520, 192)
    cv.s = 1 for i = 0, 3 do for q = 0, 40 do cv:px(330 - q * 0.9, 62 + i * 9 - q * 0.4, hex("#d9cfae"), 0.6 * (1 - q / 41), 0.4) end end cv.s = 2
    save(cv, path)
  end

  pictures["mayfly"] = function(path)
    local cv = strip("#7a6a62", "#333a48") grass(cv, 0, W, 190, 40, 80, 73, ramp("#48504f #3d4648 #333c42"))
    for i = 1, 46 do local x, y = 20 + hash(i, 1) * 600, 190 - hash(i, 2) * 180 dots(cv, { { x, y } }, "#f0dca0", 1) shine(cv, x, y, 14, 0.5) end
    for i, p in ipairs({ { 80, 160 }, { 190, 128 }, { 300, 100 }, { 410, 70 }, { 250, 168 }, { 480, 140 }, { 370, 150 } }) do mob(cv, "mayfly", i == 3 and "bounced" or "rise", i == 3 and 1 or i % 6 + 1, p[1], p[2]) shine(cv, p[1], p[2], 34, 0.4) end
    frog(cv, "rise", 1, 312, 60)
    mob(cv, "mayfly", "drift", 1, 580, 160) -- the dance over
    save(cv, path, 190)
  end

  ---------------------------------------------------------------- friendly or neutral
  pictures["caddisfly-larva"] = function(path)
    local cv = strip("#46524a", "#22261f") grass(cv, 0, W, 170, 44, 80, 79) ground(cv, 0, W, 170)
    mob(cv, "caddisfly-larva", "peek", 4, 100, 172) shine(cv, 125, 150, 34, 0.7) frog(cv, "idle", 1, 252, 172, true)
    mob(cv, "caddisfly-larva", "shut", 1, 370, 172) shine(cv, 395, 150, 34, 0.7) mob(cv, "caddisfly-larva", "walk", 2, 540, 172) shine(cv, 565, 150, 34, 0.7)
    save(cv, path)
  end

  pictures["pond-turtle"] = function(path)
    local cv = strip("#5b6a5c", "#2b3630") grass(cv, 0, W, 140, 44, 90, 83) pool(cv, 330, W, 140) ground(cv, 0, 330, 158)
    for x = 165, 319 do cv:px(x, 70, hex("#b7d6cc"), 0.7, 0.6) end
    mob(cv, "pond-turtle", "bask", 1, 140, 160) frog(cv, "idle", 1, 134, 94)
    mob(cv, "pond-turtle", "dive", 2, 470, 142) frog(cv, "rise", 1, 560, 50)
    dots(cv, { { 414, 132 }, { 398, 122 }, { 566, 134 }, { 580, 124 }, { 546, 128 } }, "#cfe8e2", 2)
    save(cv, path)
  end

  return pictures
end

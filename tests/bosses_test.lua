-- The boss designs of concept/bosses against the real frog (libs/player.lua). For every move in their tables, in its slowest and
-- its fastest phase: the wrong thing gets hit, the answer given doesn't, there is time to see it coming (React), and the
-- opening is long enough to get there and land its hits. Then every chain (a → b), move by move. Then how long a clean fight takes, against the list.
-- BOSSES=1 luajit tests/run.lua   prints every number.
-- shortcut: bosses are plain boxes on a flat floor and a chain never starts from a wall; replace with the real ones as they are built
local Player, Input = require("libs.player"), require("libs.input")

-- a frog without its pictures
local graphics = love.graphics
local thing = setmetatable({}, { __index = function() return function() return 4000, 4000 end end })
love.graphics = setmetatable({}, { __index = function() return function() return thing end end })
love.filesystem.load = loadfile
local real, held, before = {}, {}, {}
for _, f in ipairs({ "down", "pressed", "axisX", "axisY" }) do real[f] = Input[f] end
Input.down = function(a) return held[a] or false end
Input.pressed = function(a) return held[a] and not before[a] or false end
Input.axisX = function() return held.x or 0 end
Input.axisY = function() return 0 end

local DT, FLOOR = 1 / 120, 1000
local REACH, POKE = 72, 0.32 -- how far from its middle a poke hits, and how often it can (Player's poke and pokeCooldown)
local BREAK = 2.2 + 0.8      -- a break, and getting up from it
local BREAK_HITS, PAUSE, PAUSES = 4, 0.35, { Tock = 0.2, Latch = 0.2, Rime = 0.25 }
local ABILITIES = { ["single jump"] = {}, ["double jump"] = { "doubleJump" }, ["+ cling"] = { "doubleJump", "wall" },
  ["+ dash"] = { "doubleJump", "wall", "dash" } }

---------------------------------------------------------------- the answers: what is held, t seconds after starting to

local A = {
  stay = function() end,
  jump = function(t, h) h.jump = t < 0.3 end,
  over = function(t, h) h.jump = t < 0.3 h.x = 1 end,
  double = function(t, h) h.jump = t < 0.3 or t > 0.32 and t < 0.6 end,
  toward = function(t, h) if t < 0.45 then h.x = 1 end end,
  follow = function(_, h) h.x = 1 end,
  away = function(t, h) if t < 1 then h.x = -1 end end,
  flee = function(_, h) h.x = -1 end,
  step = function(t, h) if t < 0.32 then h.x = -1 end end,
  dash = function(t, h) if t < 0.3 then h.x = 1 end h.dash = t < 0.05 end,
}

---------------------------------------------------------------- the attacks. The frog starts at 0, the boss is at x > 0, heights are over the floor
-- each: function(t, aim) -> boxes { x0, x1, y0, y1 }; t runs from the end of the tell, aim is where the frog was when it was fixed

local function run(d, v, w, h, y) -- a body going past
  return function(t) return { { d - v * t, d - v * t + w, y or 0, (y or 0) + h } } end
end
local function curve(a, b, c, d, u) local v = 1 - u return v * v * v * a + 3 * v * v * u * b + 3 * v * u * u * c + u * u * u * d end
local function strike(x0, x1, y0, y1, on) -- something swung, there for a moment
  return function(t) return t < (on or 0.12) and { { x0, x1, y0, y1 } } or {} end
end
local function drop(w, top, v, from) -- straight down where the frog was
  return function(t, aim)
    if t < (from or 0) then return {} end
    local y = math.max(0, top - v * (t - (from or 0)))
    return { { aim - w / 2, aim + w / 2, y, y + 80 } }
  end
end
local function rise(w, h, on) return function(t, aim) return t < (on or 0.25) and { { aim - w / 2, aim + w / 2, 0, h } } or {} end end
local function arc(d, w, h, peak, T, past) -- a leap onto where the frog was, or past it
  return function(t, aim)
    local u = math.min(1, t / T)
    local x, y = d + (aim - (past or 0) - d) * u, 4 * peak * u * (1 - u)
    return u < 1 and { { x - w / 2, x + w / 2, y, y + h } } or {}
  end
end
local function wave(x, v, h, from) -- both ways along the floor
  return function(t)
    t = t - (from or 0)
    if t < 0 then return {} end
    return { { x - v * t - 24, x - v * t + 24, 0, h }, { x + v * t - 24, x + v * t + 24, 0, h } }
  end
end
local function both(a, b)
  return function(t, aim)
    local l = {}
    for _, f in ipairs({ a, b }) do for _, x in ipairs(f(t, aim)) do l[#l + 1] = x end end
    return l
  end
end

-- what each move is, its answer, and where the boss is when it is over (to see if the opening can be reached), unless that is where the
-- move left it. wrong: what must get hit, if not standing still. lock: how long after the tell its aim is fixed
local MOVES = {
  ["Tock"] = {
    Charge = { run(200, 960, 104, 46), "jump" },
    Toss = { strike(-20, 60, 0, 110), "step", 50 },
    Hop = { arc(220, 104, 46, 130, 0.32, 180), "stay", wrong = "jump" },
    Dive = { function(t, aim) -- up in a curve, harmless, and down it from 240 behind the frog, 300 up
        local u = (t - 0.72) / 0.27
        if u < 0 or t > 1.04 then return {} end
        u = math.min(1, u)
        u = u * (0.4 + 0.6 * u)
        local x, y = aim + curve(240, 140, 95, 0, u), curve(300, 288, 115, 0, u)
        return { { x - 52, x + 52, y, y + 46 } }
      end, "sealed", lock = 0.44, lead = 0.37 },
    Keys = { function(t, _, x, st) -- three, let go of on his way over. Each settles on the frog, the last one on where it is going, waits, and flies there
        local l, v = {}, st.t and (x - st.x) / (t - st.t) or 0
        st.x, st.t = x, t
        for i, at in ipairs({ 0.22, 0.45, 0.68 }) do
          local since, u = t - at, at / 1.35
          if since >= 0.35 then st[i] = st[i] or x + (i == 3 and v * 0.5 or 0) end
          if since >= 0.55 then
            local kx, ky = curve(220, 280, -180, -180, u), curve(0, 360, 360, 0, u)
            local dx, dy = st[i] - kx, ky - 14
            local far = 1500 * (since - 0.55) / math.sqrt(dx * dx + dy * dy)
            if ky - dy * far > 0 then l[#l + 1] = { kx + dx * far - 11, kx + dx * far + 11, ky - dy * far - 11, ky - dy * far + 11 } end
          end
        end
        return l
      end, "turnBack", -400 },
    Toll = { wave(130, 680, 34), "jump" },
  },
  ["Latch"] = { -- one way through the room at a time. How they follow each other, and the ways that are free here, are in tests/latch_test.lua
    Run = { run(384, 1200, 324, 46), "over" }, -- all of him
    Vault = { function(t) local x = 384 - 960 * t return { { math.min(x, 100) - 30, math.min(x + 294, 100), 100, 160 } } end, "stay", wrong = "jump" }, -- what of him is up already
    Leap = { function(t) -- out of a high door, and down 190 behind the frog
        local u = t * 1090 / 590
        if u > 1 then return {} end
        local x, y = 400 - 590 * u, 238 * (1 - u ^ 2.2)
        return { { x - 30, x + 30, y, y + 46 } }
      end, "stay", wrong = "jump" },
    Plunge = { function(t) local x = 400 - 1200 * t return x < 270 and { { x - 30, math.min(x + 294, 270), 0, 46 } } or {} end, "over" },
    Column = { drop(60, 340, 1100), "away" },
    Cross = { 60, free = true }, Arch = { 60, free = true }, Skid = { 60, free = true },
    Drop = { drop(60, 340, 1180), "hatched", lead = 0.47 },
    Snap = { strike(-30, 58, 0, 90, 0.14), "step", 50 },
  },
  ["Rime"] = { -- the whole fight is in tests/rime_test.lua
    Swoop = { run(130, 865, 84, 84), "double" },
    Glide = { run(140, 925, 84, 58, 50), "stay", wrong = "jump" },
    Hail = { function(t, aim) -- over the frog and 112 to both sides, falling from the middle outward
        local l = {}
        for n = -3, 3 do
          local since = t - 0.08 - math.abs(n) * 0.07
          local y = 448 - 1300 * math.max(0, since) ^ 2 - 44
          if since > 0 and y > 0 then l[#l + 1] = { aim + n * 112 - 11, aim + n * 112 + 11, y, y + 44 } end
        end
        return l
      end, "aside" },
    Drop = { both(drop(84, 270, 1700), wave(0, 620, 34, 0.16)), "dusted", 0, lead = 0.35 },
    Wrap = { strike(-13, 78, 0, 100, 0.16), "step", 55 },
  },
  ["Hush"] = {
    Lash = { strike(-250, 170, 0, 24, 0.34), "jump", 170 },
    Swipe = { strike(-47, 263, 0, 150, 0.22), "step", 33 },
    Leap = { arc(300, 230, 170, 270, 0.95), "follow", at = 0 },
    Bellow = { function(t, _, x, st) -- four lights, each down where the frog was when it began to glimmer
        local l = {}
        for i = 1, 4 do
          local since = t - (i - 1) * 0.6
          if since >= 0 then st[i] = st[i] or x end
          if since > 0.6 and since < 0.82 then local y = 436 * (1 - (since - 0.6) / 0.22) l[#l + 1] = { st[i] - 17, st[i] + 17, y, y + 34 } end
        end
        return l
      end, "flee" },
    Swallow = { strike(53, 400, 0, 170, 0.12), "flee", 103, pull = 190, lasts = 1.32 },
  },
  ["Briar"] = { -- the whole fight is in tests/briar_test.lua
    Stoop = { function(t) local x, y = 280 - 609 * t, math.max(0, 206 - 448 * t) return { { x - 30, x + 30, y, y + 44 } } end, "toward" }, -- 760 along the slope
    Skim = { run(230, 560, 60, 44), "jump" },
    Cast = { function(t) -- over the frog, and home along the floor
        local l = {}
        for i = 0, 2 do
          if t < 0.6 then local x = 185 - 720 * t + i * 34 l[#l + 1] = { x - 18, x + 18, 52 + i * 13, 64 + i * 13 }
          elseif t > 1.02 then local x = -250 + 600 * (t - 1.02) - i * 34 l[#l + 1] = { x - 18, x + 18, 7, 19 } end
        end
        return l
      end, "jump", 185 },
    Bloom = { function(t) return t % 0.95 < 0.18 and { { -400, 400, 0, 26 } } or {} end, "twice", 185 },
    Wing = { strike(-19, 87, 0, 84, 0.15), "step", 57 },
  },
  ["Vesper"] = { -- tests/vesper_test.lua
    Low = { strike(-400, 215, 0, 24, 0.28), "jump", 182 },
    High = { strike(-400, 215, 46, 175, 0.5), "stay", 182, wrong = "jump" },
    Moon = { rise(88, 400, 0.3), "toward", 182 },
    Pounce = { both(arc(245, 66, 84, 150, 0.62), function(t, aim) return t >= 0.62 and { { aim - 105, aim + 105, 0, 30 } } or {} end), "follow", at = 0 },
    Cuff = { strike(-21, 90, 0, 100, 0.15), "step", 57 },
  },
  ["Molt"] = { -- she alone. Her skins, which do it all again, are in tests/molt_test.lua
    Rush = { run(151, 520, 78, 48), "jump" },
    Leap = { arc(190, 78, 48, 150, 0.62), "toward" },
    Hook = { strike(-13, 102, 0, 80, 0.14), "step", 63 },
    Wings = { run(151, 480, 78, 48, 48), "stay", wrong = "jump" },
    Pincer = { both(run(166, 520, 78, 48), function(t) return { { -244 + 520 * t, -166 + 520 * t, 0, 48 } } end), "jump" },
  },
  ["Stilt"] = { -- tests/stilt_test.lua
    Cage = { function(t, aim)
        if t < 0.16 then return { { aim - 95, aim - 61, 0, 400 }, { aim + 61, aim + 95, 0, 400 } } end
        return t >= 0.62 and { { aim - 17, aim + 17, 0, 400 } } or {}
      end, "late", 20 },
    Scythe = { run(200, 600, 46, 30), "jump", 120 },
    Rake = { strike(-400, 400, 0, 90, 0.45), "wall", 0, wall = true },
    Pin = { strike(-100, -54, 44, 330, 0.35), "toward", 60, wrong = "wall", wall = true },
    Drop = { drop(62, 239, 1050), "toward" },
  },
  ["The Weaver and the Suitor"] = { -- on the net. How they are reached is in tests/spiders_test.lua
    ["His dive"] = { drop(80, 300, 900), "toward" },
    ["His present"] = { rise(100, 150, 0.2), "flee", 100 },
    ["She throws him"] = { run(240, 620, 80, 44), "jump" },
    ["Her needle"] = { rise(60, 180), "toward", 0 },
    ["Her hem"] = { run(220, 480, 50, 60), "jump" },
    ["Her embrace"] = { strike(-30, 75, 0, 130, 0.2), "step", 60 },
    ["The skipping rope"] = { function(t) return t % 0.9 < 0.1 and { { -400, 400, 0, 24 } } or {} end, "skip", 60 },
    ["She tears it down"] = { run(220, 420, 130, 90), "double" },
    ["He falls up"] = { function(t) -- from the top of one bound to the next, landing at 0.3, and at 0.9 at the end
        local u = (t / 0.6 + 0.5) % 1
        local x, y = 260 - 300 * t, 4 * 260 * u * (1 - u)
        return { { x - 35, x + 35, y, y + 40 } }
      end, "toward" },
  },
  ["Withy"] = { -- the fights of these five are in tests/withy_test.lua and so on
    Arrow = { run(150, 860, 206, 22), "jump" },
    Topple = { function(t) -- on end 80 away, and over
        local l, a = {}, math.pi / 2 * math.min(1, t / 0.32) ^ 2
        if a > 0.3 then for s = 0, 200, 20 do local x, y = 80 - s * math.sin(a), s * math.cos(a) l[#l + 1] = { x - 8, x + 8, y - 8, y + 8 } end end
        return l
      end, "toward", 80 },
    Wheel = { function(t) -- her ends on the floor every 276, and one of them on the frog
        local l, x, a = {}, 200 - 330 * t, (200 - 330 * t) / 88
        for s = -88, 88, 16 do l[#l + 1] = { x + s * math.sin(a) - 8, x + s * math.sin(a) + 8, 88 + s * math.cos(a) - 8, 88 + s * math.cos(a) + 8 } end
        return l
      end, "toward" },
    Drop = { drop(176, 300, 1000), "toward" },
    Lash = { strike(-13, 75, 0, 112, 0.14), "step", 50 },
  },
  ["Snarl"] = {
    Wheel = { run(170, 500, 78, 78), "double" },
    Flail = { function(t, aim) -- thrown, lies there, and is dragged home
        local u = math.min(1, t / 0.5)
        local x, y = 250 + (aim - 250) * u + 560 * math.max(0, t - 0.72), 4 * 130 * u * (1 - u)
        return { { x - 28, x + 28, y, y + 38 } }
      end, "step", 216 },
    Heap = { function(t, aim) local y, l = math.max(0, 330 - 1050 * t), {} for i = -1, 1 do l[i + 2] = { aim + i * 172 - 30, aim + i * 172 + 30, y, y + 40 } end return l end, "toward", 34 },
    Tug = { both(run(300, 540, 56, 38), function(t) return { { -356 + 540 * t, -300 + 540 * t, 0, 38 } } end), "jump", 60 },
    Bite = { strike(-13, 72, 0, 58, 0.14), "step", 50 },
  },
  ["Eddy"] = {
    Slide = { run(170, 580, 80, 44), "jump" },
    Twirl = { run(170, 540, 80, 44, 52), "stay", wrong = "jump" },
    Rain = { function(t, aim) local x = aim + 165 * math.max(0, t - 0.3) return { { -4000, x - 68, 0, 400 }, { x + 68, 4000, 0, 400 } } end, "along", 330 },
    Spout = { rise(66, 400, 0.35), "toward", 0 },
    Slap = { strike(-13, 80, 0, 66, 0.15), "step", 55 },
  },
  ["Dirge"] = {
    Tune = { function(t) -- low, high, low
        local l = {}
        for i = 0, 2 do local x = 230 - 430 * (t - i * 0.82) if x <= 230 then l[#l + 1] = { x - 13, x + 13, i == 1 and 46 or 0, i == 1 and 104 or 24 } end end
        return l
      end, "sing", 189 },
    Pipes = { function(t)
        local l, odd = {}, t < 0.5 and 0 or 1
        if t % 0.85 < 0.3 then for i = -6, 6 do if i % 2 == odd then l[#l + 1] = { i * 64 - 32, i * 64 + 32, 0, 170 } end end end
        return l
      end, "pipes", 200 },
    Breath = { function() return { { -4000, 107, 0, 400 }, { 363, 4000, 0, 400 } } end, "near", 194 },
    Toll = { both(drop(82, 310, 1050), wave(0, 400, 24, 0.3)), "beside", 0 },
    Swat = { strike(-13, 82, 0, 92, 0.15), "step", 55 },
  },
  ["Cleave"] = { -- a cut opens for 0.16, 11 to each side
    Draw = { function(t) return t >= 0.5 and { { -400, 400, 6, 28 } } or {} end, "jump", -150 },
    Hem = { function(t) return t >= 0.5 and { { -77, -55, 0, 300 }, { 55, 77, 0, 300 }, { -66, 66, 55, 77 } } or {} end, "stay", 150, wrong = "jump" },
    Cross = { both(arc(190, 50, 92, 165, 0.5), function(t, aim) return t >= 0.92 and { { aim - 70, aim + 70, 0, 140 } } or {} end), "toward", 0 },
    Weave = { function(t, aim)
        local l = {}
        if t >= 0.62 then for i = -4, 4 do l[#l + 1] = { aim + i * 112 - 11, aim + i * 112 + 11, 0, 300 } end end
        return l
      end, "aside", 150 },
    ["At table"] = { free = true, 100 },
    Reap = { strike(-19, 85, 0, 108, 0.14), "step", 55 },
  },
  ["The heron"] = { -- the whole fight is in tests/heron_test.lua
    Stab = { rise(48, 150, 0.12), "toward", 40 },
    Stomp = { both(strike(28, 92, 0, 110), wave(60, 400, 30)), "stepJump", 40 },
    ["Wing gate"] = { run(-129, -442, 60, 66), "jump", 185 }, -- from behind
    Kick = { strike(-49, 195, 0, 90, 0.16), "step", 62 },
    ["The other one"] = { function(t, _, x, st) -- three, each where the frog was when it was marked
        local l = {}
        for i = 1, 3 do
          local since = t - (i - 1) * 0.55
          if since >= 0 then st[i] = st[i] or x end
          if since >= 0.52 and since < 0.76 then l[#l + 1] = { st[i] - 24, st[i] + 24, 0, 190 } end
        end
        return l
      end, "follow", 700 }, -- toward her
    ["Fly-by"] = { function(t) -- over the frog one way, and under the water the other
        if t < 0.95 then return {} end
        local x, back = 646 - 780 * (t - 0.95), -416 + 540 * (t - 2.45)
        return { { x - 74, x + 74, 58, 190 }, t > 2.45 and { back - 20, back + 20, 0, 40 } or nil }
      end, "fin", 150, wrong = "jump" },
    Dive = { function(t, aim) return t > 1.6 and t < 1.75 and { { aim - 44, aim + 44, 0, 230 } } or {} end, "toward", 0, lock = 1.25 },
  },
  ["The stoat"] = { -- the whole fight is in tests/fleet_test.lua
    Fling = { run(330, 760, 126, 44), "jump", 80 },
    ["Kick off"] = { run(330, 860, 126, 44, 58), "stay", wrong = "jump" },
    Dive = { arc(330, 126, 44, 200, 0.4), "toward" },
    Claws = { strike(-15, 60, 0, 90, 0.12), "step", 50 },
    Pounce = { arc(230, 126, 44, 170, 0.55), "toward" },
    Ring = { run(330, 800, 126, 44), "jump", 100 },
    Flurry = { arc(200, 126, 44, 200, 0.3), "toward" },
  },
  ["The Swallower"] = { -- the whole fight, on her coils, is in tests/swallower_test.lua
    Strike = { run(214, 1150, 112, 54), "jump", 85 },
    Weight = { function(t, aim) return t > 0.06 and t < 0.25 and { { aim - 60, aim + 60, math.max(0, 305 - 13500 * t * t), 400 } } or {} end, "toward", 60 },
    Gulp = { rise(112, 175, 0.6), "toward", 120 },
    Lump = { function(t) -- two, 0.8 apart, from her head at the other end of the room
        local l = {}
        for i = 0, 1 do local x = 560 - 430 * (t - 0.8 * i) l[#l + 1] = t > 0.8 * i and { x - 20, x + 20, 0, 34 } or nil end
        return l
      end, "hops", 300 }, -- one walks toward her between them
    Tail = { run(500, 900, 130, 92, 58), "stay", 100, wrong = "jump" },
    Noose = { function(t) -- a loop of her round the frog, pulled tight
        local d = math.max(16, 165 - 414 * t)
        return t < 0.52 and { { -d - 14, -d + 14, 0, 76 }, { d - 14, d + 14, 0, 76 } } or {}
      end, "double", 100 },
  },
}
-- answers with more than one part, timed from the tell's end (T) rather than from when they start
A.beside = function(t, h, t0, T) if t < 0.5 then h.x = 1 end h.jump = t + t0 > T + 0.33 and t + t0 < T + 0.63 end
A.dusted = function(t, h, t0, T) h.x = t0 < T * 0.6 and t + t0 < T * 0.6 + 0.1 and 1 or -1 h.jump = t + t0 > T * 1.2 and t + t0 < T * 1.2 + 0.3 end -- turns back once she stops, and jumps her dust
A.fin = function(t, h, t0, T) local u = (t + t0 - T) / T * 0.75 h.jump = u > 3.05 and u < 3.3 end -- its tell is 0.75
A.stepJump = function(t, h, t0, T) if t < 0.3 then h.x = -1 end h.jump = t + t0 > T + 0.02 and t + t0 < T + 0.32 end
A.skip = function(t, h, _, T) h.jump = t % (0.9 * T) < 0.25 end -- its tell is 1.0, so T is also how much faster it goes
A.twice = function(t, h, t0, T) local at, again = t + t0 - T + 0.17, 0.95 * T / 0.8 h.jump = at > 0 and at < 0.3 or at > again and at < again + 0.3 end -- its tell is 0.8
A.late = function(t, h, t0, T) if t + t0 > T + 0.2 and t + t0 < T + 0.5 then h.x = 1 end end
A.aside = function(t, h) if t < 0.22 then h.x = -1 end end
A.wall = function(t, h, _, _, p) h.x = -1 h.jump = t < 0.3 or p.wallSliding and p.vy > 100 end
A.columns = function(t, h, t0, T, p) local x = p.x + 13 local want = t + t0 < T + 0.12 and 80 or 160 if math.abs(x - want) > 6 then h.x = x < want and 1 or -1 end end
A.pipes = function(t, h, t0, T, p) local x = p.x + 13 local want = t + t0 < T + 0.32 * T and 64 or 128 if math.abs(x - want) > 6 then h.x = x < want and 1 or -1 end end -- its tell is 1.0
A.along = function(t, h, t0, T, p) local want = 165 * math.max(0, (t + t0 - T) / T - 0.3) if want - p.x - 13 > 5 then h.x = 1 end end -- so is this one's
A.sing = function(t, h, t0, T) local u = (t + t0 - T) / T * 0.85 h.jump = u > 0.28 and u < 0.42 or u > 1.9 and u < 2.04 end -- its tell is 0.85
A.hops = function(t, h, t0, T) local u = (t + t0 - T) / T * 1.1 h.jump = u > 1.02 and u < 1.3 or u > 1.82 and u < 2.1 end -- its tell is 1.1
A.hatched = function(t, h, t0, T) h.x = t + t0 < T * 0.6 + 0.1 and 1 or -1 end -- turns back 0.1 after the hatch stops
A.trapped = function(t, h, t0, T) local u = t + t0 - T - 1.3 * T / 0.55 h.x = u < 0.1 and -1 or u < 0.4 and 1 or 0 end -- and after the last trap shines. Its tell is 0.55
A.turnBack = function(t, h, t0, T) h.x = t + t0 < T + 2.1 * T and -1 or 1 end -- once the last key has settled. Its tell is 0.5
A.sealed = function(t, h, t0, T) h.x = t + t0 < T * 0.99 / 0.45 and 1 or -1 end -- turns back 0.1 after the seal stops. Its tell is 0.45
A.near = function(_, h, _, _, p) if p.x + 13 < 165 then h.x = 1 end end
A.column = function(_, h, _, _, p) if p.x + 13 < 116 then h.x = 1 end end

---------------------------------------------------------------- playing one

-- after: the frog as it was when the move before this one in a chain ended. Everything is measured from where it is then
local function play(boss, m, k, tell, lasts, answer, t0, after, wall)
  local p = after and setmetatable({}, getmetatable(after)) or Player(0, 0)
  for key, v in pairs(after or {}) do p[key] = v end
  p.x = -13
  if not after then
    p.y = FLOOR - 28
    p:setAbilities(boss.can)
  end
  held, before = {}, {}
  local solids = { { x = -4000, y = FLOOR, w = 8000, h = 200 } }
  if m.wall or wall then solids[2] = { x = (wall or -100) - 40, y = 0, w = 40, h = FLOOR } end
  local T, state, aim = tell * k, {}, 0
  local fixed = m.lock and (tell + m.lock) * k or T * 0.6
  for i = 0, math.ceil((T + lasts * k) / DT) do
    local t = i * DT
    before, held = held, {}
    if t >= t0 then answer(t - t0, held, t0, T, p) end
    if m.pull and t > T and t < T + m.lasts * k then p.x = p.x + m.pull * DT end
    p:update(solids, DT)
    if t <= fixed then aim = p.x + 13 + p.vx * (m.lead or 0) end
    local at = (t - T) / k
    if m.pull then at = at - m.lasts + 0.1 end -- the mouth shuts at the end
    if at >= 0 then
      for _, b in ipairs(m[1](at, aim, p.x + 13, state)) do
        local feet = FLOOR - p.y - 28
        if p.x + 26 > b[1] and p.x < b[2] and feet + 28 > b[3] and feet < b[4] then return true, p end
      end
    end
  end
  return false, p
end

---------------------------------------------------------------- reading the pages

local function cells(line)
  local out = {}
  for c in line:gmatch("|([^|]*)") do out[#out + 1] = c:match("^%s*(.-)%s*$") end
  return out
end
local bosses, order, pages = {}, {}, {}
for line in io.lines("concept/bosses/README.md") do
  local name, page = line:match("^| %[(.-)%]%((%a+%.md)#")
  if name then
    local c = cells(line)
    local n = function(i) return assert(tonumber(c[i]), name .. ": not a number: " .. tostring(c[i])) end
    bosses[name] = { can = assert(ABILITIES[c[3]], name .. ": has what?"), health = n(4), brk = n(5), faster = n(6), react = n(7), clean = n(8), moves = {}, chains = {} }
    order[#order + 1], pages[page] = name, true
  end
end
assert(#order == 17, "bosses in the list: " .. #order)
for page in pairs(pages) do
  local boss
  for line in io.lines("concept/bosses/" .. page) do
    local h = line:match("^## (.+)")
    if h then boss = bosses[h] end
    if boss and not line:find("^|") then
      for part in line:gsub("%b()", ""):gmatch("[^,.;:]+") do if part:find("→") then boss.chains[#boss.chains + 1] = part end end
    end
    local name = line:match("^| %*%*(.-)%*%*")
    if name and boss then
      local c = cells(line)
      boss.moves[#boss.moves + 1] = { name = name, tell = tonumber(c[3]), lasts = tonumber(c[4]), open = tonumber(c[5]), hits = tonumber(c[6]), late = c[1]:find("phase") }
    end
  end
end

---------------------------------------------------------------- the checks

-- the last moment an answer still works, how long it has worked by then, and the frog after one given well inside that time
local function window(boss, m, how, k, after)
  local last, width = nil, 0
  for i = math.ceil((m.tell + m.lasts) * k / DT), 0, -1 do
    if not play(boss, how, k, m.tell, m.lasts, A[how[2]], i * DT, after) then last = last or i * DT width = width + DT elseif last then break end
  end
  if not last then return nil, 0 end
  local _, p = play(boss, how, k, m.tell, m.lasts, A[how[2]], last - math.min(width, 0.3) / 2, after)
  return last, width, p
end

local wrong, show, played, chained = {}, os.getenv("BOSSES"), 0, 0
local function check(ok, ...) if not ok then wrong[#wrong + 1] = string.format(...) end end
for _, name in ipairs(order) do
  local boss, time, hits, attacks = bosses[name], 0, 0, 0
  for key in pairs(MOVES[name]) do
    local found
    for _, m in ipairs(boss.moves) do found = found or m.name == key end
    check(found, "%s: %s is not in its table", name, key)
  end
  for _, m in ipairs(boss.moves) do
    local how = MOVES[name][m.name]
    check(how, "%s: no shape for %s", name, m.name)
    time, hits, attacks = time + m.tell + m.lasts + m.open + (PAUSES[name] or PAUSE), hits + m.hits, attacks + 1
    if how then
      local edge, far = how.free and how[1] or how[3]
      if not edge then
        local b = how[1](m.lasts, 0, 0, {})[1] or { 0, 0 }
        edge, far = b[1], b[2]
      end
      if m.hits > 0 then -- from where the frog stands after the answer
        local x = 0
        if not how.free then local _, p = play(boss, how, 1, m.tell, m.lasts, A[how[2]], how.at and m.tell + how.at or m.tell * 0.4) x = p.x + 13 end
        local gap = far and math.max(edge - x, x - far) or math.abs(edge - x)
        local need = math.max(0, gap - REACH) / 260 + 0.1 + (m.hits - 1) * POKE
        check(need <= m.open + 0.001, "%s, %s: %d hits need %.2f, open %.2f", name, m.name, m.hits, need, m.open)
      end
      if not how.free then
        for _, k in ipairs(m.late and { boss.faster } or { 1, boss.faster }) do
          played = played + 1
          local ends, hurt = (m.tell + m.lasts) * k
          for t0 = 0, how.wrong and ends or 0, 0.05 do hurt = hurt or play(boss, how, k, m.tell, m.lasts, A[how.wrong or "stay"], t0) end
          check(hurt, "%s, %s: can't hurt anyone (x%.2f)", name, m.name, k)
          local last, width = window(boss, m, how, k)
          check(last and last >= boss.react - 0.001, "%s, %s: %.2f to react (x%.2f), wanted %.2f", name, m.name, last or -1, k, boss.react)
          check(width >= 0.12, "%s, %s: %.2f to get it right in (x%.2f)", name, m.name, width, k)
          if show then print(("%-26s %-20s x%.2f  react %.2f  window %.2f"):format(name, m.name, k, last or -1, width)) end
        end
      end
    end
  end
  -- no habit gets through a whole fight: something always hits a frog that only jumps, and one that only backs off
  for habit, does in pairs({ ["jumping"] = function(t, h) h.jump = t % 0.7 < 0.3 end, ["backing off"] = { A.flee, -80 } }) do -- it has a wall behind it before long
    local caught, wall = {}
    if type(does) == "table" then does, wall = does[1], does[2] end
    for _, m in ipairs(boss.moves) do
      local how, safe = MOVES[name][m.name], false
      if not how.free then
        for t0 = 0, 0.7, 0.05 do safe = safe or not play(boss, how, 1, m.tell, m.lasts, does, t0, nil, wall) end
        if not safe then caught[#caught + 1] = m.name end
      end
    end
    check(#caught > 0, "%s: %s beats every move", name, habit)
    if show then print(("%-26s %s is caught by: %s"):format(name, habit, table.concat(caught, ", "))) end
  end
  for _, chain in ipairs(boss.chains) do -- at the pace of the second phase
    local after, said = nil, {}
    for part in (chain:gsub("→", "\1")):gmatch("[^\1]+") do
      local m -- the longest name in it
      for _, x in ipairs(boss.moves) do if (" " .. part:lower() .. " "):find("[^%a]" .. x.name:lower():gsub("%-", "%%-") .. "[^%a]") and (not m or #x.name > #m.name) then m = x end end
      said[#said + 1] = m and m.name or "?"
      check(m, "%s: no move in '%s'", name, part)
      if m and not MOVES[name][m.name].free then
        local last, width, p = window(boss, m, MOVES[name][m.name], boss.faster, after)
        chained = chained + 1
        check(last and last >= boss.react - 0.001 and width >= 0.1, "%s, %s: %.2f to react, %.2f to get it right in", name, table.concat(said, " > "), last or -1, width)
        if show then print(("%-26s %-40s react %.2f  window %.2f"):format(name, table.concat(said, " > "), last or -1, width)) end
        after = p
      end
    end
  end
  local breaks = math.ceil((boss.health - boss.brk) / (boss.brk + BREAK_HITS)) -- hits in a break don't count toward the next
  local clean = (boss.health - breaks * BREAK_HITS) / (hits / attacks) * (time / attacks) + breaks * BREAK
  check(name == "Latch" or name == "Rime" or math.abs(clean - boss.clean) <= 5, "%s: a clean fight takes %.0f, the list says %d", name, clean, boss.clean)
end

love.graphics = graphics
love.filesystem.load = nil
for f, was in pairs(real) do Input[f] = was end
if show then print(played .. " attacks played alone, " .. chained .. " in chains") end
assert(#wrong == 0, #wrong .. " wrong:\n      " .. table.concat(wrong, "\n      "))

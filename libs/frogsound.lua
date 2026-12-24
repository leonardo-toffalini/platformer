-- The frog's own sounds, chosen by ear, as lists of samples: libs/sound.lua plays them in the game and
-- tools/soundGen/frog.lua writes them to files. Lengths follow the animations in libs/player.lua.
local RATE, TAU = 44100, math.pi * 2
local LEVEL = 1.25
local exp, sin, floor, max, min = math.exp, math.sin, math.floor, math.max, math.min
local function rnd() return math.random() * 2 - 1 end
local function vary(k) return 1 + rnd() * k end -- so no two takes are the same

local function new(length) local b = {} for i = 1, floor(length * RATE) do b[i] = 0 end return b end
-- adds f(t) from `at` on, for `length` seconds, with its last 3 ms faded so it never clicks
local function add(b, at, length, f)
  local o = floor(at * RATE)
  for i = 0, floor(length * RATE) - 1 do
    if b[o + i + 1] then local t = i / RATE b[o + i + 1] = b[o + i + 1] + f(t) * min(1, (length - t) / 0.003) end
  end
end

-- noise through a band-pass that moves: freq(t) in Hz, env(t) its loudness, q how narrow
local function air(b, at, length, freq, q, env)
  local s1, s2 = 0, 0
  add(b, at, length, function(t)
    local g = math.tan(math.pi * min(freq(t), 16000) / RATE)
    local k = 1 / q
    local a1 = 1 / (1 + g * (g + k))
    local v3 = rnd() - s2
    local v1 = a1 * s1 + g * a1 * v3
    local v2 = s2 + g * a1 * s1 + g * g * a1 * v3
    s1, s2 = 2 * v1 - s1, 2 * v2 - s2
    return v1 * k * env(t)
  end)
end
-- a tone sliding from f0 to f1, most of the way in `slide` seconds
local function tone(b, at, length, f0, f1, slide, env)
  local phase = 0
  add(b, at, length, function(t)
    phase = phase + (f1 + (f0 - f1) * exp(-t / slide)) / RATE
    return sin(TAU * phase) * env(t)
  end)
end
local function fixed(f) return function() return f end end
local function sweep(f0, f1, time) return function(t) return f0 * (f1 / f0) ^ min(1, t / time) end end
local function decay(gain, time, attack) attack = attack or 0.001 return function(t) return gain * min(1, t / attack) * exp(-t / time) end end
local function swell(gain, length, peak) -- up to its loudest at `peak` (0..1 of the length), and down
  return function(t) local u = min(1, t / length) return gain * (u < peak and sin(u / peak * math.pi / 2) or math.cos((u - peak) / (1 - peak) * math.pi / 2)) ^ 2 end
end

-- a drop, or a pad coming unstuck: air closing in water, so its note runs up
local function drop(b, at, f, gain, time) tone(b, at, time * 5, f, f * 2.1, time * 2.2, decay(gain, time, 0.002)) end
-- The frog is tiny and its skin is always wet. After a real frog letting go of a wall: each touch is one small slap of wet
-- skin on something hard, then a little water giving way; each release is a sticky peel. High and short, with no knock,
-- no wood and no air around it.
-- slap: the skin itself, squish: the water under it, stick: how long a foot clings before it lets go. Chosen by ear
local SKIN = { slap = 0.9, squish = 0.5, stick = 0.6 }
-- water squeezed or stretched: a few bubbles at uneven moments, from f0 to f1. env(u) is its loudness along the way
local function film(b, at, length, f0, f1, gain, env)
  local t = 0
  while t < length do
    local u = t / length
    local f, g = f0 * (f1 / f0) ^ u * vary(0.3), gain * env(u) * (0.25 + 0.75 * math.random() ^ 2)
    tone(b, at + t, 0.014, f, f * 1.5, 0.007, decay(g * 0.4, 0.003, 0.0012))
    air(b, at + t, 0.01, fixed(f * 1.2), 1.6, decay(g * 0.8, 0.0022, 0.001))
    t = t + 0.0015 + 0.0065 * math.random() ^ 1.5
  end
end
-- k: how hard, p: how high
local function touch(b, at, k, p)
  local s = SKIN.slap * k
  air(b, at, 0.03, sweep(1900 * p * vary(0.1), 1000 * p, 0.012), 1.3, decay(1.1 * s, 0.005, 0.002))
  tone(b, at, 0.03, 1050 * p * vary(0.08), 720 * p, 0.006, decay(0.2 * s, 0.005, 0.0016))
  film(b, at + 0.005, 0.012 + 0.03 * SKIN.squish, 2100 * p, 1200 * p, 0.6 * k * SKIN.squish, function(u) return 1 - 0.8 * u end)
end
local function leave(b, at, k, p)
  local length = 0.014 + 0.026 * SKIN.stick
  film(b, at, length, 1200 * p, 2500 * p, 0.45 * k, function(u) return 0.2 + 0.8 * u end)
  air(b, at + length, 0.02, sweep(1500 * p, 2800 * p, 0.006), 1.3, decay(0.6 * k, 0.003, 0.0012)) -- the skin lets go
  drop(b, at + length, 980 * p * vary(0.1), 0.14 * k, 0.006)
end

local sounds = {
  -- one bound of the run: both hands touch, both feet touch, and they peel off again into the next one
  step = { gain = 0.07, length = 0.35, make = function(b)
    touch(b, 0, 0.3 * vary(0.25), 1.2) touch(b, 0.016 * vary(0.4), 0.22 * vary(0.3), 1.28)
    touch(b, 0.06, 0.8 * vary(0.15), vary(0.05)) touch(b, 0.06 + 0.011 * vary(0.4), 0.45 * vary(0.3), 1.12)
    leave(b, 0.15 - 0.02 * SKIN.stick, 0.5 * vary(0.2), 1.1 * vary(0.06))
  end },
  -- both feet come unstuck, the second a little higher: up
  jump = { gain = 0.2, length = 0.35, make = function(b)
    local p = vary(0.05)
    leave(b, 0, 0.65, p) leave(b, 0.018 * vary(0.3), 0.8, 1.2 * p)
  end },
  -- k: how far it fell, 0 to 1. Feet first; after a long fall the belly pats down behind them, wide and wet but never low
  land = { gain = 0.38, length = 0.5, make = function(b, k)
    local p = vary(0.05) * (1.06 - 0.1 * k)
    touch(b, 0, 0.8, 1.08 * p) touch(b, 0.012 * vary(0.3), 0.5, 1.2 * p)
    if k > 0.5 then
      local at = 0.03 * vary(0.15)
      touch(b, at, 0.9 * k, 0.85 * p)
      film(b, at + 0.01, 0.04 + 0.04 * SKIN.squish, 1700 * p, 1000 * p, 0.4 * k * (0.3 + SKIN.squish), function(u) return (1 - u) ^ 1.5 end)
    end
    for i = 1, floor(3.5 * SKIN.squish * k) do drop(b, 0.08 + 0.04 * i * vary(0.4), (1200 + 900 * math.random()) * p, 0.09 / i, 0.007) end
  end },
  -- 0.14 s of dash: the peel of a hop, all at once, then only what so small a body stirs
  dash = { gain = 0.22, length = 0.4, make = function(b)
    local p = vary(0.05)
    leave(b, 0, 0.8, 1.05 * p) leave(b, 0.007, 0.7, 1.25 * p)
    film(b, 0.03, 0.12, 1500 * p, 2700 * p, 0.55, function(u) return 1 - 0.75 * u end)
    air(b, 0.02, 0.12, sweep(1800 * p, 2900 * p, 0.05), 1.5, swell(0.16, 0.11, 0.3))
  end },
  -- out by 0.02 s, full length until 0.07, home at 0.12
  poke = { gain = 0.22, length = 0.3, make = function(b)
    local p = vary(0.06)
    leave(b, 0, 0.35, 1.2 * p) touch(b, 0.118, 0.9, p) drop(b, 0.121, 1100 * p, 0.35, 0.008)
  end },
  -- a wide arc, 0.3 s: drawn back, across from 0.07 to 0.2, and home. The poke again, stretched, and a little wetter
  swipe = { gain = 0.25, length = 0.5, make = function(b)
    local p = vary(0.05)
    leave(b, 0.03, 0.35, 1.1 * p) film(b, 0.07, 0.12, 1300 * p, 2300 * p, 0.2, function(u) return u end)
    touch(b, 0.292, 1, 0.92 * p) drop(b, 0.296, 980 * p, 0.38, 0.009) drop(b, 0.35 * vary(0.05), 1700 * p, 0.12, 0.006)
  end },
}

-- how loud its loudest 50 ms are, with the lows a small speaker can't play taken off
local function loudness(b)
  local a, x1, y1, sum, best = 1 / (1 + TAU * 150 / RATE), 0, 0, 0, 0
  local e, w = {}, floor(0.05 * RATE)
  for i = 1, #b do
    y1 = a * (y1 + b[i] - x1) x1 = b[i]
    e[i] = y1 * y1
    sum = sum + e[i] - (e[i - w] or 0)
    best = max(best, sum)
  end
  return math.sqrt(best / w)
end
-- one take of a sound (gain, length, make), no two the same, as loud as it is in the game
local function render(s, k)
  local b = new(s.length)
  s.make(b, k or 1)
  local g = LEVEL * s.gain * 0.2 / loudness(b) * (k and 0.25 + 0.75 * k or 1)
  for i = 1, #b do b[i] = b[i] * g end
  return b
end

-- k: for land, how far it fell, 0 to 1
local function take(name, k) return render(sounds[name], k) end

-- the rest is what libs/forestsound.lua makes its sounds with
return { RATE = RATE, take = take, render = render, rnd = rnd, vary = vary, add = add, air = air, tone = tone, fixed = fixed, sweep = sweep,
  decay = decay, swell = swell, drop = drop, film = film, touch = touch, leave = leave }

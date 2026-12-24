-- Every sound that isn't the frog's own moves, as recipes for libs/sound.lua and tools/soundGen/forest.lua. Two layers:
--   the forest, which is real: chitin, wet skin, bark, soil, reeds, wings, water. What is big is slow and low, and far off
--   the light, which isn't: small glassy tones that never make a tune. Only what holds a light, or takes one, has them
-- gain: how loud, on the frog's scale (a step is 0.07, a long fall 0.38). takes: how many to choose from (3).
-- They are set against the music, by ear-weighted loudness: heavy blows stand some 6 dB over it, small sounds lie just under it, and steps, which never stop, far under
-- loop: seconds that blend from the end back into the start; those play for as long as something keeps them going.
local K = require("libs.frogsound")
local RATE, TAU = K.RATE, math.pi * 2
local add, air, tone, fixed, sweep, decay, swell, drop, film, touch, leave, vary, rnd =
  K.add, K.air, K.tone, K.fixed, K.sweep, K.decay, K.swell, K.drop, K.film, K.touch, K.leave, K.vary, K.rnd
local sin, exp, min, max, random = math.sin, math.exp, math.min, math.max, math.random
local function even(gain) return function() return gain end end

---------------------------------------------------------------- the forest

-- something struck: f its lowest note, bright 0..1 how much of the higher ones; wood rings longer than shell
local function knock(b, at, f, gain, time, bright)
  for i, m in ipairs({ 1, 2.32, 3.85, 6.1 }) do
    local g = gain * (i == 1 and 1 or bright / (i - 0.6))
    tone(b, at, time * 6 / i, f * m * vary(0.02), f * m, 0.01, decay(g, time / i ^ 0.8, 0.001))
  end
  air(b, at, 0.012, fixed(min(9000, f * 5)), 0.8, decay(gain * 0.9 * bright, 0.002, 0.0005))
end
local function shell(b, at, f, gain) knock(b, at, f, gain, 0.009, 1) end
-- loose stuff: leaves, soil, legs, scales. rate: bits a second, f: how high each sounds
local function grit(b, at, length, rate, f, gain, env, q)
  local t = 0
  while t < length do
    air(b, at + t, 0.02, fixed(f * vary(0.45)), q or 1.4, decay(gain * env(t / length) * random() ^ 1.5, 0.0035 * vary(0.5), 0.0008))
    t = t + (0.3 + 1.4 * random()) / rate
  end
end
-- wood or a taut thread under load, sticking and slipping: r0 to r1 slips a second, f the note of the wood
local function creak(b, at, length, r0, r1, f, gain)
  local t = 0
  while t < length do
    local u = t / length
    local g = gain * sin(math.pi * u) ^ 0.6 * (0.6 + 0.4 * random())
    tone(b, at + t, 0.05, f * vary(0.03), f, 0.01, decay(g, 0.008, 0.0008))
    tone(b, at + t, 0.03, f * 2.7 * vary(0.03), f * 2.7, 0.01, decay(g * 0.4, 0.004, 0.0005))
    t = t + vary(0.18) / (r0 + (r1 - r0) * u)
  end
end
-- wings: rate(t) beats a second, rough 0..1 how much air is in them
local function wings(b, at, length, rate, rough, env)
  local p, n = 0, 0
  add(b, at, length, function(t)
    p = p + rate(t) / RATE
    n = n + (rnd() - n) * 0.35
    local w = 0
    for i = 1, 7 do w = w + sin(TAU * p * i + i * i) / i ^ 0.9 end
    return (w * 0.3 * (1 - rough) + n * rough * (0.5 + 0.5 * sin(TAU * p)) * 1.6) * env(t)
  end)
end
-- weight: f0 falling to f1, felt more than heard
local function weight(b, at, f0, f1, gain, time) tone(b, at, time * 6, f0, f1, 0.03, decay(gain, time, 0.003)) end
-- bubbles rising through something thick
local function bubbles(b, at, length, rate, f, gain, env)
  local t = 0
  while t < length do
    drop(b, at + t, f * vary(0.45), gain * env(t / length) * (0.3 + 0.7 * random()), 0.012 * vary(0.5))
    t = t + (0.3 + 1.4 * random()) / rate
  end
end
-- a big place around a small frog: it comes back a few times, each duller
local function far(b, delay, gain)
  local d, low = math.floor(delay * RATE), 0
  for i = d + 1, #b do low = low + (b[i - d] - low) * 0.12 b[i] = b[i] + low * gain end
end

---------------------------------------------------------------- the light

-- one small light, touched: glass that isn't quite in tune with itself
local function light(b, at, f, gain, time)
  for i, m in ipairs({ 1, 1.004, 2.76, 5.4 }) do
    tone(b, at, time * 5 / i ^ 0.7, f * m, f * m, 1, decay(gain * ({ 0.5, 0.5, 0.35, 0.12 })[i], time / i ^ 0.7, 0.006))
  end
end
-- many of them, from f0 to f1
local function lights(b, at, length, n, f0, f1, gain, env, time)
  for i = 1, n do
    local u = (i - random()) / n
    light(b, at + u * length, f0 * (f1 / f0) ^ u * vary(0.16), gain * env(u) * (0.4 + 0.6 * random()), (time or 0.05) * vary(0.4))
  end
end
local function up(u) return 0.2 + 0.8 * u end
local function down(u) return 1 - 0.85 * u end
local function hill(u) return sin(math.pi * u) end
local function flat() return 1 end

local S = {}
local function def(name, gain, length, make, more)
  S[name] = more or {}
  S[name].gain, S[name].length, S[name].make = gain, length, make
end
local function loop(name, gain, length, make) def(name, gain, length + 0.6, make, { loop = 0.6, takes = 1 }) end

---------------------------------------------------------------- hits, and what bosses share

-- wet tongue on something alive, and the light knocked loose in it
local function hit(b, k)
  touch(b, 0, 1, 0.62 * vary(0.06)) touch(b, 0.006, 0.7, 0.85)
  weight(b, 0, 330, 165, 0.5 * k, 0.022)
  lights(b, 0.02, 0.1, 3 + 2 * k, 2100, 3000, 0.06 * k, down)
end
def("smack", 0.426, 0.35, function(b) hit(b, 0.8) end, { takes = 5 })
def("smackHard", 0.466, 0.55, function(b)
  hit(b, 1.3) shell(b, 0.004, 900 * vary(0.1), 0.35) weight(b, 0, 210, 95, 0.55, 0.04)
  lights(b, 0.05, 0.25, 7, 1500, 3300, 0.09, down)
end)
-- it comes apart, and its light runs off into the frog
def("beaten", 0.449, 0.8, function(b)
  hit(b, 1.2) grit(b, 0.01, 0.12, 160, 2400, 0.5, down)
  lights(b, 0.08, 0.4, 11, 1300, 3400, 0.1, hill, 0.07) film(b, 0.3, 0.1, 1100, 1900, 0.18, up)
end)
-- the last blow to an elite: a soft thump, the air drawn in, and a large light let go
def("snuff", 0.417, 1.6, function(b)
  weight(b, 0, 170, 58, 0.9, 0.07) touch(b, 0, 0.8, 0.6)
  air(b, 0.08, 0.34, sweep(300, 2200, 0.32), 1.2, swell(0.55, 0.33, 0.85))
  lights(b, 0.38, 0.8, 18, 700, 2900, 0.13, down, 0.13)
end)
def("block", 0.284, 0.25, function(b) shell(b, 0, 1750 * vary(0.05), 0.8) shell(b, 0.013, 2600, 0.35) tone(b, 0, 0.2, 3900 * vary(0.03), 3900, 1, decay(0.1, 0.035)) end)
-- a poke off spines, or off something springy
def("bounce", 0.293, 0.25, function(b) leave(b, 0, 0.7, 0.9) tone(b, 0, 0.16, 330 * vary(0.08), 620, 0.04, decay(0.45, 0.028, 0.002)) end)

def("thud", 0.44, 0.8, function(b)
  weight(b, 0, 120, 44, 1, 0.085) knock(b, 0, 150 * vary(0.06), 0.35, 0.035, 0.5)
  air(b, 0, 0.25, sweep(700, 160, 0.1), 0.7, decay(0.9, 0.04, 0.002)) grit(b, 0.04, 0.4, 60, 1500, 0.16, down)
end)
def("tap", 0.26, 0.2, function(b) knock(b, 0, 470 * vary(0.05), 0.7, 0.014, 0.6) end)
def("crack", 0.427, 0.6, function(b)
  for i, at in ipairs({ 0, 0.028, 0.075, 0.13 }) do knock(b, at * vary(0.15), (520 + 170 * i) * vary(0.1), 0.9 / i ^ 0.5, 0.016, 1) end
  grit(b, 0.01, 0.35, 130, 2300, 0.5, down)
end)
def("whip", 0.25, 0.3, function(b) air(b, 0, 0.2, sweep(700, 2300 * vary(0.1), 0.13), 1.6, swell(1, 0.2, 0.62)) grit(b, 0.1, 0.1, 90, 3000, 0.12, down) end)

---------------------------------------------------------------- the frog, beyond its first moves (libs/frogsound.lua)

-- the double jump pushes off from Tock's light, which gives a little under both feet
def("airJump", 0.185, 0.45, function(b) leave(b, 0, 0.7, 1.15) leave(b, 0.014, 0.6, 1.35) lights(b, 0.005, 0.12, 5, 1500, 2700, 0.12, up) end)
def("puff", 0.174, 0.3, function(b) -- the throat fills, and is tight
  air(b, 0, 0.12, sweep(500, 1300, 0.1), 2, swell(0.5, 0.12, 0.7)) film(b, 0.02, 0.1, 900, 1700, 0.5, up) tone(b, 0.1, 0.1, 520, 700, 0.03, decay(0.3, 0.02, 0.004))
end)
-- no croak: the breath knocked out of something very small
def("hurt", 0.338, 0.5, function(b)
  touch(b, 0, 1, 0.8) tone(b, 0.01, 0.14, 1500 * vary(0.05), 780, 0.05, swell(0.55, 0.13, 0.15)) air(b, 0.01, 0.12, sweep(2600, 1200, 0.1), 2, swell(0.4, 0.12, 0.2))
end)
def("lightOut", 0.222, 0.9, function(b) -- one of the fireflies stutters and is gone
  for i, at in ipairs({ 0, 0.09, 0.16, 0.3 }) do light(b, at, 1900 * 0.93 ^ i, 0.4 / i, 0.04) end
  air(b, 0.3, 0.3, sweep(2200, 700, 0.3), 1.5, swell(0.12, 0.3, 0.1))
end)
def("lightIn", 0.186, 0.7, function(b) light(b, 0, 1750 * vary(0.02), 0.3, 0.05) light(b, 0.07, 2350 * vary(0.02), 0.45, 0.09) end)
def("die", 0.304, 3, function(b) -- it turns over, and three lights leave it, one after another
  touch(b, 0.45, 0.5, 0.9) touch(b, 0.95, 0.9, 0.72) film(b, 0.96, 0.12, 1500, 800, 0.4, down)
  for i = 0, 2 do light(b, 1.05 + 0.35 * i, 1500 * 1.17 ^ i, 0.2, 0.2) air(b, 1.05 + 0.35 * i, 0.7, sweep(900, 2100, 0.6), 3, swell(0.12, 0.7, 0.3)) end
end, { takes = 1 })
def("gulp", 0.246, 0.3, function(b) tone(b, 0, 0.09, 760, 330, 0.03, swell(0.7, 0.09, 0.4)) drop(b, 0.075, 520, 0.6, 0.012) film(b, 0, 0.07, 1500, 900, 0.3, down) end)
loop("slide", 0.119, 1.5, function(b) film(b, 0, 2.1, 1500, 1500, 0.6, flat) air(b, 0, 2.1, fixed(1900), 1.6, even(0.12)) end) -- wet skin down a wall
def("splash", 0.37, 1.1, function(b)
  touch(b, 0, 0.8, 0.8) air(b, 0, 0.3, sweep(1100, 2600, 0.1), 0.8, decay(0.7, 0.05, 0.004))
  drop(b, 0.05, 330, 0.8, 0.03) bubbles(b, 0.06, 0.5, 40, 800, 0.45, down) bubbles(b, 0.35, 0.5, 14, 1500, 0.3, down)
end)
def("spiked", 0.309, 0.4, function(b) grit(b, 0, 0.08, 220, 3200, 0.9, down) touch(b, 0.004, 1, 0.75) creak(b, 0.02, 0.12, 60, 30, 700, 0.3) end)

---------------------------------------------------------------- mobs

-- the swamp beetle: dry shell on a ledge
loop("legs", 0.079, 1.2, function(b) grit(b, 0, 1.8, 34, 2600, 1, flat, 2.5) end)
def("caseOpen", 0.258, 0.3, function(b) shell(b, 0, 950 * vary(0.05), 0.5) grit(b, 0.01, 0.08, 200, 2600, 0.4, up) shell(b, 0.1, 1350, 0.9) end)
def("scrape", 0.225, 0.7, function(b) for i = 0, 3 do grit(b, i * 0.15, 0.11, 300, 1700 + 180 * i, 0.5 + 0.17 * i, down) knock(b, i * 0.15, 330, 0.15, 0.02, 0.4) end end)
loop("charge", 0.247, 1, function(b)
  for i = 0, 31 do knock(b, i * 0.05 * vary(0.01), 380 * vary(0.12), 0.5, 0.012, 0.7) end
  air(b, 0, 1.6, fixed(800), 1, even(0.12))
end)
def("skid", 0.202, 0.5, function(b) grit(b, 0, 0.38, 240, 1900, 0.8, down) air(b, 0, 0.35, sweep(1500, 600, 0.3), 1.4, swell(0.3, 0.35, 0.1)) end)
def("bonk", 0.392, 0.6, function(b) knock(b, 0, 210, 1, 0.04, 0.6) shell(b, 0.005, 800, 0.7) for i = 1, 3 do shell(b, 0.12 + 0.07 * i, 1100 + 60 * i, 0.25 / i) end end)
def("flung", 0.188, 0.6, function(b) for i = 0, 6 do air(b, i * 0.07, 0.07, fixed(1300 - 90 * i), 2, swell(0.6 * down(i / 7), 0.07, 0.5)) end end)

-- flies: small wings. The voice bends them by what the fly is up to (libs/voices.lua)
loop("buzz", 0.135, 1.4, function(b) wings(b, 0, 2, function(t) return 205 + 9 * sin(t * 11) + 6 * sin(t * 27) end, 0.25, function(t) return 0.7 + 0.3 * sin(t * 17) end) end)
loop("hum", 0.155, 1.8, function(b) wings(b, 0, 2.4, function(t) return 118 + 3 * sin(t * 7) end, 0.35, function(t) return 0.8 + 0.2 * sin(t * 9) end) end)
def("whine", 0.253, 0.65, function(b) -- the horsefly has seen something move, and its eye lights
  wings(b, 0, 0.55, function(t) return 125 + 420 * (t / 0.5) ^ 2 end, 0.15, swell(0.8, 0.55, 0.85)) lights(b, 0.1, 0.4, 7, 1500, 3000, 0.1, up)
end)
def("dive", 0.252, 0.5, function(b) wings(b, 0, 0.4, function(t) return 520 - 500 * t end, 0.4, swell(1, 0.4, 0.2)) air(b, 0, 0.35, sweep(2600, 900, 0.3), 1.5, swell(0.5, 0.35, 0.3)) end)
def("stick", 0.287, 0.5, function(b) knock(b, 0, 390, 0.8, 0.02, 0.8) tone(b, 0.01, 0.4, 150, 128, 0.2, function(t) return 0.5 * exp(-t / 0.09) * (0.6 + 0.4 * sin(t * 190)) end) end)

-- the leech: thick water, and the light it borrows
def("leechFeel", 0.219, 0.75, function(b) film(b, 0, 0.6, 600, 1500, 0.8, up) tone(b, 0, 0.62, 210, 430, 0.5, swell(0.3, 0.62, 0.85)) end)
def("leechReach", 0.247, 0.35, function(b) leave(b, 0, 1, 0.55) air(b, 0.02, 0.16, sweep(700, 1900, 0.1), 2, swell(0.6, 0.16, 0.4)) touch(b, 0.13, 0.6, 0.6) end)
def("drink", 0.284, 0.95, function(b) for i = 0, 3 do tone(b, i * 0.2, 0.12, 480 + 50 * i, 260, 0.04, swell(0.5, 0.12, 0.3)) drop(b, 0.1 + i * 0.2, 420, 0.4, 0.012) light(b, 0.08 + i * 0.2, 1500 * 1.12 ^ i, 0.16, 0.06) end end)
def("leechRoll", 0.21, 0.5, function(b) touch(b, 0, 0.9, 0.5) film(b, 0.02, 0.3, 900, 600, 0.6, down) lights(b, 0.05, 0.3, 4, 1600, 1300, 0.08, down) end)

-- mayflies: gauze and a very little light. They come up in swarms, so each is almost nothing
def("mayRise", 0.124, 1.1, function(b) wings(b, 0, 0.9, function(t) return 46 + 12 * t end, 0.9, swell(0.8, 0.9, 0.6)) lights(b, 0.1, 0.8, 9, 1900, 3300, 0.13, up, 0.09) end)
def("mayBounce", 0.214, 0.6, function(b) wings(b, 0, 0.22, function(t) return 85 - 90 * t end, 0.8, decay(0.9, 0.07, 0.006)) light(b, 0, 2100 * vary(0.08), 0.4, 0.1) light(b, 0.03, 2900 * vary(0.08), 0.25, 0.08) end)

-- the crested newt, who can't be hurried
def("newtRear", 0.248, 0.8, function(b) -- a slow, dry purr from a deep belly
  creak(b, 0, 0.55, 34, 62, 260, 0.9) air(b, 0, 0.5, sweep(400, 900, 0.45), 1.2, swell(0.3, 0.5, 0.7)) lights(b, 0.2, 0.3, 4, 900, 1300, 0.08, up)
end)
def("poison", 0.277, 1, function(b) bubbles(b, 0, 0.7, 32, 380, 0.8, down) air(b, 0, 0.6, sweep(600, 2600, 0.5), 1, swell(0.22, 0.6, 0.3)) end)
loop("fizz", 0.095, 1.6, function(b) bubbles(b, 0, 2.2, 22, 900, 0.5, flat) air(b, 0, 2.2, fixed(4300), 1, even(0.07)) end)

-- the water shrew, and a shell that is bigger inside than out
loop("patter", 0.111, 1, function(b) for i = 0, 26 do touch(b, i * 0.06 * vary(0.05), 0.5 * vary(0.4), 1.25 * vary(0.1)) end end)
def("sniff", 0.174, 0.42, function(b) for i = 0, 3 do air(b, i * 0.085, 0.05, sweep(2300 + 300 * i, 3500 + 300 * i, 0.04), 2.2, swell(0.8, 0.05, 0.5)) end end)
def("bite", 0.246, 0.35, function(b) tone(b, 0, 0.09, 2500, 3300, 0.03, swell(0.3, 0.09, 0.4)) shell(b, 0.07, 1900, 0.7) shell(b, 0.1, 2300, 0.4) air(b, 0, 0.2, sweep(1200, 2400, 0.1), 1.6, swell(0.5, 0.2, 0.4)) end)
def("crunch", 0.231, 0.9, function(b) for i = 0, 5 do local at = i * 0.13 * vary(0.05) grit(b, at, 0.05, 260, 2100, 0.7, down) shell(b, at, 1300 * vary(0.2), 0.35) end end)
def("shellIn", 0.275, 0.75, function(b) -- all of it goes in, down and round, into a room there is no room for
  tone(b, 0, 0.42, 1500, 190, 0.13, swell(0.45, 0.42, 0.5)) air(b, 0, 0.4, sweep(3200, 380, 0.36), 2, swell(0.8, 0.4, 0.6)) shell(b, 0.38, 620, 0.8) far(b, 0.047, 0.55)
end)
loop("whirl", 0.215, 1.2, function(b)
  local p = 0
  air(b, 0, 1.8, function(t) return 900 + 450 * sin(TAU * 7.5 * t) end, 2.2, function(t) return 0.6 + 0.35 * sin(TAU * 7.5 * t + 1) end)
  add(b, 0, 1.8, function(t) p = p + (560 + 60 * sin(TAU * 7.5 * t)) / RATE return sin(TAU * p) * 0.08 + sin(TAU * p * 2.76) * 0.04 end)
end)
def("shellTick", 0.292, 0.3, function(b) shell(b, 0, 720 * vary(0.06), 0.9) tone(b, 0, 0.2, 1480 * vary(0.03), 1480, 1, decay(0.18, 0.03)) end)
def("shellOut", 0.299, 0.9, function(b) tone(b, 0, 0.22, 230, 1100, 0.16, swell(0.35, 0.22, 0.7)) touch(b, 0.2, 1, 0.55) weight(b, 0.2, 180, 90, 0.6, 0.04) for i = 1, 4 do light(b, 0.3 + 0.11 * i, 1700 - 130 * i, 0.1, 0.04) end end)

-- the reed skater: a taut skin of water, and a thorn
loop("ripple", 0.079, 2, function(b) for i = 0, 8 do local at = i * 0.29 air(b, at, 0.26, sweep(900, 1700, 0.2), 2.4, swell(0.5, 0.26, 0.4)) drop(b, at + 0.05 * random(), 900 * vary(0.3), 0.3, 0.01) end end)
def("thornDraw", 0.24, 0.5, function(b) creak(b, 0, 0.42, 45, 150, 620, 0.8) film(b, 0, 0.4, 900, 1700, 0.25, up) end)
def("lunge", 0.259, 0.55, function(b) air(b, 0, 0.22, sweep(1100, 3300, 0.12), 1.5, swell(0.9, 0.22, 0.3)) bubbles(b, 0.03, 0.35, 45, 1100, 0.4, down) tone(b, 0, 0.12, 900, 2100, 0.05, decay(0.2, 0.03)) end)
def("sink", 0.279, 1.1, function(b) drop(b, 0, 240, 0.8, 0.04) bubbles(b, 0.1, 0.8, 26, 520, 0.6, down) lights(b, 0.1, 0.7, 5, 1500, 800, 0.07, down) end)

-- the grass snake: a long dry body, and a very good actor
local function hiss(b, at, length, gain, peak) air(b, at, length, fixed(5200), 0.9, swell(gain, length, peak)) air(b, at, length, fixed(2900), 1.6, swell(gain * 0.35, length, peak)) end
def("snakeRise", 0.228, 1, function(b) grit(b, 0, 0.5, 180, 1600, 0.6, hill) hiss(b, 0.12, 0.75, 0.8, 0.35) end)
def("snakeDraw", 0.237, 0.55, function(b) for i = 0, 9 do shell(b, 0.42 * (i / 10) ^ 0.8, 1300 + 90 * i, 0.4 + 0.04 * i) end grit(b, 0, 0.42, 240, 2400, 0.5, up) end)
def("snakeStrike", 0.31, 0.5, function(b) hiss(b, 0, 0.24, 1, 0.25) air(b, 0, 0.18, sweep(500, 2100, 0.1), 1.2, swell(0.9, 0.18, 0.4)) shell(b, 0.17, 1100, 0.7) weight(b, 0.17, 170, 90, 0.4, 0.03) end)
def("snakeFlop", 0.299, 0.8, function(b) weight(b, 0, 140, 60, 0.7, 0.05) weight(b, 0.13, 150, 70, 0.4, 0.04) grit(b, 0.02, 0.4, 140, 1500, 0.6, down) hiss(b, 0.25, 0.4, 0.15, 0.1) end)
def("snakeLeave", 0.224, 1.7, function(b) grit(b, 0, 1.5, 200, 1900, 0.8, down) hiss(b, 0, 1.2, 0.12, 0.2) end)
loop("hiss", 0.071, 1.8, function(b) hiss(b, 0, 2.4, 0.5, 0.5) air(b, 0, 2.4, fixed(5000), 0.9, even(0.35)) end)

-- whirligigs: the sky in a shell, skimming
loop("skim", 0.119, 1.4, function(b) for i = 0, 24 do air(b, i * 0.08, 0.1, sweep(1900, 2900, 0.08), 3, swell(0.5, 0.1, 0.5)) end lights(b, 0, 1.9, 9, 2600, 2600, 0.05, flat) end)
def("under", 0.277, 0.5, function(b) drop(b, 0, 520 * vary(0.1), 0.8, 0.022) bubbles(b, 0.05, 0.3, 40, 1100, 0.35, down) light(b, 0, 2500, 0.1, 0.05) end)

-- the bombardier: a kettle in a shell
def("turnTail", 0.255, 0.4, function(b) for i = 0, 4 do knock(b, i * 0.055, 300 + 25 * i, 0.5, 0.014, 0.8) end creak(b, 0.05, 0.2, 60, 100, 480, 0.3) end)
def("boil", 0.305, 0.8, function(b)
  bubbles(b, 0, 0.74, 60, 420, 0.7, up) tone(b, 0, 0.75, 160, 620, 0.55, swell(0.35, 0.75, 0.9)) air(b, 0.2, 0.55, sweep(900, 4200, 0.5), 2, swell(0.4, 0.55, 0.93)) lights(b, 0.1, 0.6, 8, 800, 2100, 0.1, up)
end)
def("jet", 0.402, 0.9, function(b)
  weight(b, 0, 190, 70, 1, 0.05) shell(b, 0, 600, 0.6)
  air(b, 0, 0.42, sweep(1500, 2600, 0.2), 0.7, swell(1.3, 0.42, 0.12)) for i = 0, 11 do weight(b, i * 0.03, 260, 150, 0.35, 0.012) end grit(b, 0.3, 0.5, 90, 3600, 0.3, down)
end)
def("steam", 0.167, 1.4, function(b) air(b, 0, 1.2, sweep(5200, 2400, 1.1), 1.1, swell(0.5, 1.2, 0.08)) for i = 0, 3 do air(b, 0.35 + 0.24 * i, 0.14, sweep(700, 1200, 0.1), 1.6, swell(0.4, 0.14, 0.4)) end end)

-- the mole cricket: the earth is its sea
loop("burrow", 0.203, 1.6, function(b) grit(b, 0, 2.2, 75, 620, 1, flat, 1) for i = 0, 10 do weight(b, i * 0.2 * vary(0.04), 105, 62, 0.35, 0.03) end end)
def("lampUp", 0.259, 0.6, function(b) -- its lamp comes up through the soil
  tone(b, 0, 0.45, 70, 130, 0.3, swell(0.7, 0.45, 0.8)) grit(b, 0, 0.42, 150, 900, 0.6, up, 1) lights(b, 0.02, 0.4, 8, 700, 1900, 0.16, up, 0.08)
end)
def("earthOut", 0.371, 0.9, function(b) weight(b, 0, 150, 55, 1, 0.06) grit(b, 0, 0.5, 260, 1100, 1, down, 1) wings(b, 0.05, 0.5, function() return 72 end, 0.5, swell(0.35, 0.5, 0.4)) end)
def("earthIn", 0.315, 0.8, function(b) weight(b, 0, 120, 48, 0.9, 0.06) grit(b, 0, 0.5, 170, 750, 0.9, down, 1) end)

-- the bagling: silk
def("silk", 0.193, 0.4, function(b) for i = 0, 6 do tone(b, i * 0.04, 0.05, 1300 * vary(0.1), 1500, 0.01, decay(0.35, 0.01)) end grit(b, 0, 0.27, 240, 3600, 0.5, flat) end)
def("silkRun", 0.186, 0.4, function(b) tone(b, 0, 0.32, 620, 2300, 0.25, swell(0.3, 0.32, 0.6)) air(b, 0, 0.32, sweep(1500, 4200, 0.3), 2.5, swell(0.7, 0.32, 0.7)) end)
def("bagLand", 0.283, 0.5, function(b) weight(b, 0, 230, 120, 0.6, 0.03) grit(b, 0, 0.15, 200, 1700, 0.8, down) for i = 1, 3 do light(b, 0.1 + 0.09 * i, 2300 - 200 * i, 0.09, 0.035) end end)
def("bagGlance", 0.232, 0.25, function(b) air(b, 0, 0.09, fixed(900), 1, decay(0.8, 0.018)) grit(b, 0, 0.08, 220, 2200, 0.5, down) end)

-- Hush, as large as a room. What he takes in is the air the whole place breathes
def("hushWake", 0.347, 2.6, function(b) weight(b, 1.3, 90, 38, 0.8, 0.12) tone(b, 0, 1.4, 48, 66, 0.9, swell(0.8, 1.4, 0.7)) bubbles(b, 0.1, 1.4, 22, 190, 0.5, hill) creak(b, 0.2, 1.1, 14, 26, 150, 0.4) end, { takes = 1 })
def("hushTell", 0.286, 0.7, function(b) tone(b, 0, 0.5, 62, 105, 0.35, swell(0.8, 0.5, 0.8)) creak(b, 0, 0.45, 20, 42, 170, 0.5) film(b, 0, 0.4, 400, 800, 0.3, up) end)
def("swell", 0.332, 1.2, function(b) tone(b, 0, 1, 50, 125, 0.8, swell(0.9, 1, 0.92)) creak(b, 0.1, 0.9, 25, 80, 210, 0.6) lights(b, 0.2, 0.8, 14, 600, 1500, 0.09, up, 0.12) end)
def("inhale", 0.333, 1.6, function(b) air(b, 0, 1.5, sweep(260, 1500, 1.4), 1, swell(1, 1.5, 0.8)) tone(b, 0, 1.5, 58, 88, 1, swell(0.45, 1.5, 0.8)) lights(b, 0.1, 1.2, 10, 1800, 700, 0.06, up) end)
def("letGo", 0.349, 4.2, function(b) tone(b, 0, 1.2, 60, 140, 0.8, swell(0.8, 1.2, 0.95)) air(b, 1.15, 1.6, sweep(420, 1100, 1.5), 0.9, swell(0.6, 1.6, 0.15)) lights(b, 1.2, 2.4, 40, 600, 2600, 0.12, hill, 0.2) far(b, 0.19, 0.4) end, { takes = 1 })

---------------------------------------------------------------- powers

-- the beetle's shield keeps a blow; full, it hums; and gives them all back
def("keep", 0.252, 0.5, function(b) shell(b, 0, 1150, 0.4) light(b, 0.02, 1320, 0.45, 0.09) end)
def("shieldFull", 0.284, 0.7, function(b) shell(b, 0, 800, 0.5) for i = 0, 2 do light(b, i * 0.1, 1320 * 1.2 ^ i, 0.3, 0.12) end tone(b, 0, 0.52, 110, 260, 0.4, swell(0.5, 0.52, 0.93)) end)
def("giveBack", 0.415, 1, function(b)
  weight(b, 0, 180, 60, 0.9, 0.06) air(b, 0, 0.42, sweep(700, 3000, 0.35), 0.9, swell(1, 0.42, 0.3)) lights(b, 0, 0.45, 20, 1000, 3000, 0.16, down, 0.08)
end)
-- suddenly there are three of the fly
def("many", 0.214, 0.5, function(b) for i = 0, 2 do wings(b, i * 0.05, 0.22, function(t) return 230 + 45 * i + 300 * t end, 0.2, swell(0.45, 0.22, 0.4)) light(b, i * 0.05, 1900 + 260 * i, 0.2, 0.05) end end)
-- the horsefly drinks movement: something slows down and stops; and starts again
def("sip", 0.286, 0.7, function(b) tone(b, 0, 0.45, 900, 110, 0.14, swell(0.5, 0.45, 0.2)) for i = 0, 6 do shell(b, 0.05 * i * (1 + 0.12 * i), 1300 - 110 * i, 0.4 * down(i / 7)) end end)
def("goesOn", 0.264, 0.6, function(b) tone(b, 0, 0.3, 150, 900, 0.18, swell(0.45, 0.3, 0.7)) for i = 0, 5 do shell(b, 0.3 * (i / 6) ^ 0.6, 700 + 110 * i, 0.3) end lights(b, 0.15, 0.3, 5, 1200, 2300, 0.1, down) end)
-- a leech becomes a frog, wetly
def("shape", 0.243, 0.8, function(b) film(b, 0, 0.55, 420, 1300, 0.9, hill) tone(b, 0, 0.5, 150, 340, 0.3, swell(0.35, 0.5, 0.7)) touch(b, 0.5, 0.7, 0.75) lights(b, 0.1, 0.4, 5, 900, 1700, 0.09, up) end)
def("lightBack", 0.25, 0.8, function(b) film(b, 0, 0.25, 1300, 700, 0.5, down) lights(b, 0.05, 0.5, 10, 1100, 2700, 0.2, down, 0.09) end)
-- a whole day, spent at once: the air itself gets thick
def("daySpent", 0.256, 2.2, function(b)
  tone(b, 0, 0.9, 420, 130, 0.5, swell(0.4, 0.9, 0.12)) air(b, 0, 1.8, sweep(1500, 240, 1.1), 1.8, swell(0.4, 1.8, 0.15)) lights(b, 0, 1.6, 14, 2700, 800, 0.13, down, 0.2)
end)
-- the newt's partner is made of green fire
local function flame(b, at, length, gain, peak)
  air(b, at, length, function(t) return 520 + 260 * sin(t * 23) + 160 * sin(t * 41) end, 0.8, swell(gain, length, peak)) grit(b, at, length, 45, 2600, gain * 0.5, hill)
end
def("partner", 0.291, 1.1, function(b) flame(b, 0, 0.8, 0.9, 0.35) lights(b, 0.05, 0.7, 12, 500, 1600, 0.13, up, 0.12) end)
def("dance", 0.254, 1.8, function(b) for i = 0, 5 do touch(b, i * 0.26, 0.6, 0.42) flame(b, i * 0.26, 0.24, 0.5, 0.4) light(b, i * 0.26, 620 * (i % 2 == 0 and 1 or 1.2), 0.2, 0.1) end end)
def("arch", 0.341, 1.1, function(b) air(b, 0, 0.26, sweep(500, 1900, 0.25), 1.3, swell(0.7, 0.26, 0.9)) flame(b, 0.25, 0.6, 1.3, 0.12) weight(b, 0.25, 150, 70, 0.5, 0.05) lights(b, 0.25, 0.5, 10, 1900, 800, 0.12, down) end)
def("partnerGone", 0.251, 1.1, function(b) air(b, 0, 0.7, sweep(1700, 350, 0.6), 1.2, swell(0.7, 0.7, 0.1)) lights(b, 0, 0.7, 9, 1500, 500, 0.13, down, 0.14) end)
-- the snake leaves its skin, and the skin gets up: paper, with nothing in it
def("skinSlip", 0.247, 0.9, function(b) grit(b, 0, 0.62, 330, 3300, 0.8, hill) film(b, 0, 0.5, 800, 1200, 0.3, down) hiss(b, 0.05, 0.55, 0.25, 0.5) end)
def("huskRise", 0.243, 0.7, function(b) grit(b, 0, 0.4, 260, 4200, 0.8, up) air(b, 0.05, 0.5, sweep(500, 900, 0.4), 4, swell(0.7, 0.5, 0.5)) end)
def("huskFall", 0.291, 1, function(b) for i = 0, 3 do knock(b, 0.05 * i, 900 - 90 * i, 0.4, 0.008, 1) end grit(b, 0, 0.7, 300, 3800, 0.9, down) lights(b, 0.1, 0.5, 5, 2300, 1200, 0.05, down) end)
-- the skater picks the water up like cloth
def("waveLift", 0.296, 0.8, function(b) air(b, 0, 0.6, sweep(180, 900, 0.5), 1, swell(1, 0.6, 0.85)) bubbles(b, 0, 0.55, 45, 420, 0.4, up) for i = 0, 4 do tone(b, 0.1 * i, 0.06, 1900 + 150 * i, 2300, 0.02, decay(0.2, 0.014)) end end)
loop("waveRide", 0.239, 1.5, function(b) air(b, 0, 2.1, function(t) return 600 + 160 * sin(TAU * t * 2) end, 0.7, even(0.8)) bubbles(b, 0, 2, 40, 800, 0.4, flat) end)
def("waveFall", 0.329, 1.2, function(b) weight(b, 0, 120, 50, 0.6, 0.06) air(b, 0, 0.7, sweep(1500, 420, 0.5), 0.7, swell(1.1, 0.7, 0.08)) bubbles(b, 0.1, 0.9, 40, 750, 0.5, down) end)
-- another sky under the water
def("wellOpen", 0.277, 1.8, function(b) tone(b, 0, 1.2, 130, 62, 0.4, swell(0.7, 1.2, 0.3)) bubbles(b, 0, 0.5, 40, 500, 0.4, down) lights(b, 0.1, 1.2, 16, 900, 2600, 0.12, hill, 0.18) far(b, 0.17, 0.4) end)
loop("well", 0.134, 2.4, function(b) tone(b, 0, 3, 66, 66, 1, even(0.4)) air(b, 0, 3, function(t) return 520 + 200 * sin(TAU * t / 1.2) end, 3, even(0.5)) lights(b, 0, 2.9, 12, 2000, 2000, 0.06, flat, 0.2) end)
def("wellThrow", 0.34, 1.1, function(b) air(b, 0, 0.35, sweep(300, 2600, 0.3), 1.2, swell(1, 0.35, 0.6)) bubbles(b, 0.1, 0.5, 45, 900, 0.5, down) lights(b, 0.05, 0.6, 14, 900, 3300, 0.12, up, 0.12) end)
-- the moth a bagling dreams of
def("dreamGather", 0.184, 1.2, function(b) lights(b, 0, 0.75, 14, 1300, 2300, 0.2, up, 0.16) air(b, 0, 0.8, sweep(400, 1100, 0.7), 4, swell(0.4, 0.8, 0.8)) end)
loop("dreamWings", 0.095, 1.8, function(b) wings(b, 0, 2.4, function() return 5 end, 1, even(0.7)) lights(b, 0, 2.3, 7, 1800, 1800, 0.07, flat, 0.2) end)
def("dreamFade", 0.181, 1, function(b) lights(b, 0, 0.6, 9, 2200, 1000, 0.2, down, 0.14) end)

---------------------------------------------------------------- what stands, swings and grows

def("creak", 0.1, 1.2, function(b) creak(b, 0, 1 * vary(0.1), 16, 30, 330 * vary(0.12), 1) end, { takes = 4 })
def("shiver", 0.221, 0.45, function(b) grit(b, 0, 0.38, 190, 2700, 0.8, up) creak(b, 0, 0.35, 40, 75, 520, 0.3) end)
def("bole", 0.395, 1.1, function(b) weight(b, 0, 95, 36, 1, 0.12) knock(b, 0, 115, 0.6, 0.06, 0.5) grit(b, 0.03, 0.7, 110, 1300, 0.4, down) far(b, 0.11, 0.3) end)
def("leafFold", 0.208, 0.5, function(b) air(b, 0, 0.22, sweep(1300, 380, 0.18), 1.1, swell(1, 0.22, 0.3)) grit(b, 0, 0.15, 130, 2100, 0.3, down) drop(b, 0.2, 1500, 0.12, 0.007) end)
def("petalsOpen", 0.155, 0.7, function(b) film(b, 0, 0.25, 900, 1600, 0.3, hill) lights(b, 0.02, 0.35, 6, 1100, 2100, 0.2, up, 0.09) end)
def("petalsShut", 0.166, 0.4, function(b) air(b, 0, 0.13, sweep(1700, 700, 0.1), 1.4, swell(0.8, 0.13, 0.5)) lights(b, 0, 0.2, 3, 1700, 1000, 0.15, down) end)
def("cap", 0.289, 0.6, function(b) -- thrown off the skin of a mushroom, in a puff of spores
  tone(b, 0, 0.24, 170, 430, 0.07, swell(0.8, 0.24, 0.12)) touch(b, 0, 0.6, 0.6) air(b, 0.03, 0.4, sweep(1500, 3800, 0.3), 1, swell(0.25, 0.4, 0.2)) lights(b, 0.04, 0.3, 5, 1500, 2600, 0.06, down)
end)
loop("roll", 0.158, 1.5, function(b) air(b, 0, 2.1, fixed(210), 1, even(0.9)) for i = 0, 8 do knock(b, i * 0.24 * vary(0.03), 190 * vary(0.1), 0.35, 0.03, 0.4) end end)
def("lashDraw", 0.207, 0.6, function(b) creak(b, 0, 0.48, 30, 110, 460, 1) end)
def("lash", 0.283, 0.4, function(b) air(b, 0, 0.2, sweep(500, 3100, 0.13), 1.7, swell(1, 0.2, 0.75)) knock(b, 0.18, 700, 0.5, 0.012, 1) grit(b, 0.18, 0.12, 200, 2600, 0.5, down) end)
def("swing", 0.193, 0.8, function(b) air(b, 0, 0.7, function(t) return 380 + 520 * sin(math.pi * min(1, t / 0.7)) end, 1.6, swell(1, 0.7, 0.5)) end)
def("stakes", 0.35, 0.5, function(b) for i = 0, 4 do knock(b, i * 0.012, 820 * vary(0.2), 0.7, 0.012, 1) end grit(b, 0, 0.2, 260, 1300, 0.9, down) air(b, 0, 0.08, sweep(900, 3000, 0.05), 1.5, swell(0.7, 0.08, 0.5)) end)
def("nutLand", 0.297, 0.35, function(b) knock(b, 0, 340 * vary(0.08), 0.9, 0.018, 0.7) grit(b, 0, 0.12, 200, 2700, 0.6, down) end)

-- a soul's cradle: the knot slips, the willow gives, and the light goes up
def("untie", 0.331, 2, function(b)
  grit(b, 0, 0.16, 240, 3100, 0.5, up) tone(b, 0.14, 0.25, 540, 480, 0.1, decay(0.3, 0.05)) creak(b, 0.15, 0.6, 24, 12, 380, 0.45) lights(b, 0.15, 1.5, 22, 800, 3200, 0.16, down, 0.16)
end)
def("rootsOpen", 0.364, 2, function(b) for i = 0, 5 do knock(b, i * 0.07 * vary(0.2), (300 + 90 * i) * vary(0.1), 0.7, 0.025, 0.8) end creak(b, 0.05, 0.7, 40, 14, 260, 0.6) lights(b, 0.3, 1.4, 18, 900, 2800, 0.14, down, 0.14) end)
def("farDoor", 0.266, 3.4, function(b) weight(b, 0.1, 75, 34, 0.8, 0.16) creak(b, 0.2, 1.9, 11, 5, 120, 1) weight(b, 1.9, 85, 34, 1, 0.14) far(b, 0.23, 0.6) end, { takes = 1 })
-- fireflies out of the reeds, into the lantern: nine of them, and it is lit
def("lanternLit", 0.293, 3, function(b)
  for i = 0, 8 do wings(b, i * 0.09, 0.9, function(t) return 60 + 45 * t end, 0.8, swell(0.05, 0.9, 0.7)) light(b, 0.9 + 0.09 * i * vary(0.2), 1000 * 1.1 ^ i, 0.14 + 0.02 * i, 0.12) end
  for _, f in ipairs({ 520, 783, 1180 }) do tone(b, 1.75, 1.2, f, f, 1, swell(0.13, 1.2, 0.15)) end
  air(b, 1.72, 0.7, sweep(500, 1600, 0.4), 1, swell(0.22, 0.7, 0.2))
end, { takes = 1 })
def("lanternPulse", 0.219, 1.3, function(b) for _, f in ipairs({ 520, 783, 1180 }) do tone(b, 0, 1.1, f, f, 1, swell(0.2, 1.1, 0.12)) end lights(b, 0, 0.5, 6, 1400, 2400, 0.08, down, 0.1) end)
def("deadLantern", 0.209, 4, function(b) for _, f in ipairs({ 415, 622 }) do tone(b, 0, 3.8, f, f * 0.985, 2, swell(0.3, 3.8, 0.3)) end creak(b, 2.4, 0.9, 9, 5, 420, 0.12) end, { takes = 1 })
loop("glow", 0.045, 3, function(b) -- a light at rest: near a lit lantern, a tied cradle, a soul
  lights(b, 0, 3.5, 16, 1500, 1500, 0.1, flat, 0.25) for _, f in ipairs({ 520, 523 }) do tone(b, 0, 3.6, f, f, 1, even(0.07)) end
end)
def("soul", 0.399, 3.2, function(b) -- a guardian's light is swallowed, and is the frog's
  tone(b, 0, 0.12, 640, 300, 0.04, swell(0.6, 0.12, 0.4)) weight(b, 0.12, 130, 65, 0.6, 0.12) lights(b, 0.1, 2.2, 34, 600, 3300, 0.14, hill, 0.2)
  for _, f in ipairs({ 392, 588, 885 }) do tone(b, 0.15, 2.8, f, f, 1, swell(0.13, 2.8, 0.25)) end
end, { takes = 1 })
def("wayDown", 0.251, 1.3, function(b) air(b, 0, 1.1, sweep(900, 180, 1), 1, swell(0.9, 1.1, 0.4)) weight(b, 0.3, 80, 40, 0.5, 0.12) grit(b, 0, 0.7, 40, 1300, 0.25, down) end, { takes = 1 })

---------------------------------------------------------------- boards, carvings and the map: small things done to wood

def("uiMove", 0.158, 0.12, function(b) knock(b, 0, 640 * vary(0.03), 0.6, 0.009, 0.5) end)
def("uiSlide", 0.191, 0.12, function(b) knock(b, 0, 820 * vary(0.02), 0.6, 0.008, 0.6) grit(b, 0, 0.03, 300, 2400, 0.4, down) end)
def("uiPick", 0.226, 0.3, function(b) knock(b, 0, 430, 0.8, 0.018, 0.5) light(b, 0.015, 1750, 0.16, 0.05) end)
def("uiOpen", 0.202, 0.4, function(b) knock(b, 0, 260, 0.6, 0.025, 0.5) knock(b, 0.07, 390, 0.7, 0.02, 0.5) grit(b, 0, 0.12, 160, 1900, 0.3, hill) end)
def("uiClose", 0.188, 0.4, function(b) knock(b, 0, 390, 0.6, 0.02, 0.5) knock(b, 0.06, 250, 0.7, 0.025, 0.4) end)
def("mapLeaf", 0.171, 0.4, function(b) air(b, 0, 0.22, sweep(1100, 2700, 0.18), 1.1, swell(0.8, 0.22, 0.6)) knock(b, 0.2, 330, 0.5, 0.018, 0.4) end)
def("carving", 0.208, 0.7, function(b) grit(b, 0, 0.3, 210, 1700, 0.5, hill) light(b, 0.12, 1180, 0.14, 0.12) end)

---------------------------------------------------------------- places (libs/ambience.lua)

-- air through leaves: never still, never the same. slow: how fast it comes and goes
local function gusts(slow, deep) local a, c = random() * 9, random() * 9 return function(t) return 1 - deep * (0.5 + 0.3 * sin(t * slow + a) + 0.2 * sin(t * slow * 2.3 + c)) end end
-- noise with its highs really gone, four times over: what is left of them sounds like static
local function breath(b, at, length, freq, env)
  local v, low = { 0, 0, 0, 0 }, 0
  add(b, at, length, function(t)
    local k, x = 1 - exp(-TAU * freq(t) / RATE), rnd()
    for i = 1, 4 do v[i] = v[i] + (x - v[i]) * k x = v[i] end
    low = low + (x - low) * 0.02
    return (x - low) * env(t)
  end)
end
loop("airLeaves", 0.055, 14, function(b) -- a breeze: only the air of it, no leaf against another
  local g = gusts(0.55, 0.85)
  breath(b, 0, 14.6, function(t) return 420 + 480 * g(t) end, function(t) return g(t) ^ 1.5 end)
end)
loop("airTree", 0.055, 9, function(b) -- inside something enormous that is alive
  local g = gusts(0.6, 0.6)
  air(b, 0, 9.6, function(t) return 230 + 80 * g(t) end, 1.6, g) air(b, 0, 9.6, fixed(520), 3, function(t) return 0.4 * g(t + 3) end) tone(b, 0, 9.6, 82, 82, 1, function(t) return 0.25 * g(t + 1) end)
end)
loop("airWater", 0.05, 12, function(b)
  bubbles(b, 0, 12.4, 3, 420, 0.5, flat)
  local g = gusts(0.8, 0.8)
  breath(b, 0, 12.6, function(t) return 380 + 260 * g(t) end, function(t) return 0.6 * g(t) end)
end)
loop("airFrogs", 0.05, 19, function(b) -- cousins, on the far side of the water: a few call, others answer, and then it is quiet again
  for _, c in ipairs({ { 0.6, 7, 980, 0.62 }, { 1.9, 5, 1110, 0.74 }, { 9.8, 8, 930, 0.68 }, { 11.4, 5.5, 1180, 0.8 } }) do
    local t = 0
    while t < c[2] do
      local u = t / c[2]
      tone(b, c[1] + t, 0.13, c[3] * 0.94, c[3] * vary(0.01), 0.05, swell(hill(u) * (0.6 + 0.4 * random()), 0.13, 0.4))
      t = t + c[4] * vary(0.12)
    end
  end
end)
loop("airReeds", 0.055, 9, function(b) -- stalks against stalks
  local g = gusts(1.1, 0.8)
  air(b, 0, 9.6, function(t) return 2300 + 900 * g(t) end, 0.7, function(t) return 0.7 * g(t) ^ 1.5 end) grit(b, 0, 9.5, 11, 1500, 0.8, function(u) return g(u * 9.5) end, 4)
end)
loop("airEarth", 0.055, 8, function(b) air(b, 0, 8.6, fixed(160), 1.2, gusts(0.5, 0.5)) grit(b, 0, 8.5, 3, 900, 0.6, flat) end)
loop("airNight", 0.03, 6, function(b) -- something small and far off, singing under the moon
  for i = 0, 13 do for k = 0, 5 do tone(b, i * 0.47 + k * 0.034, 0.026, 3150, 3150, 1, swell(0.5 * (0.6 + 0.4 * sin(i)), 0.026, 0.5)) end end
end)
loop("airCicadas", 0.026, 17, function(b) -- a few of them, far off in the warm leaves: one swells and dies away, and another answers
  for _, c in ipairs({ { 0.8, 6.5, 3350, 31 }, { 6.2, 5, 3720, 37 }, { 10.6, 5.6, 3480, 33 } }) do
    tone(b, c[1], c[2], c[3], c[3] * 0.985, 1, function(t) return hill(t / c[2]) ^ 2 * (0.55 + 0.45 * sin(TAU * c[4] * t)) end)
  end
end)
loop("wind", 0.2, 5, function(b) local g = gusts(2.1, 0.6) air(b, 0, 5.6, function(t) return 420 + 420 * g(t) end, 1.3, g) air(b, 0, 5.6, function(t) return 1500 + 900 * g(t) end, 1, function(t) return 0.4 * g(t) ^ 2 end) end)

local creaks = 0
def("farCreak", 0.06, 3.4, function(b) -- a long groan, two short ones, or only the wood settling, by turns
  local f = 140 * vary(0.35)
  creaks = creaks % 3 + 1
  if creaks == 1 then creak(b, 0, 1.7 * vary(0.3), 7 * vary(0.3), 13 * vary(0.3), f, 1)
  elseif creaks == 2 then creak(b, 0, 0.45 * vary(0.3), 14, 9, f * 1.2, 0.8) creak(b, 0.9 * vary(0.25), 0.7 * vary(0.3), 8, 12, f, 1)
  else knock(b, 0, f * 1.1, 0.8, 0.04, 0.25) knock(b, 0.5 * vary(0.4), f * 0.9, 0.5, 0.05, 0.2) end
  far(b, 0.21 * vary(0.2), 0.6)
end, { takes = 6 })
def("farCall", 0.07, 3.2, function(b) -- somebody large and lonely, a long way over the water
  local f = 330 * vary(0.12)
  tone(b, 0, 0.5, f, f * 0.94, 0.4, swell(0.7, 0.5, 0.4)) tone(b, 0.62, 0.8, f * 1.02, f * 0.82, 0.6, swell(1, 0.8, 0.3)) far(b, 0.27, 0.8)
end)
def("farLight", 0.05, 2.6, function(b) lights(b, 0, 1.2, 5, 1200, 2200, 0.3, hill, 0.25) far(b, 0.23, 0.7) end)
def("farChirp", 0.11, 2.4, function(b) -- something small on a twig: a few soft notes, and what the wood gives back of them
  local f, n = 2300 * vary(0.18), random(2, 4)
  for i = 0, n - 1 do local k = i == n - 1 and 0.86 or 1 tone(b, i * 0.17 * vary(0.08), 0.09, f * k * 1.05, f * k, 0.5, swell(0.8 - 0.12 * i, 0.09, 0.35)) end
  far(b, 0.23, 0.8)
end, { takes = 5 })
def("drip", 0.1, 1.4, function(b) drop(b, 0, 1050 * vary(0.25), 0.8, 0.016) far(b, 0.13, 0.6) end, { takes = 4 })
def("rustle", 0.09, 0.8, function(b) grit(b, 0, 0.55, 90, 2500, 1, hill) end)

return S

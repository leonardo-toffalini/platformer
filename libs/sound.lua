-- The few sounds the game has, made from noise and sine waves when it starts: nothing is loaded from disk.
local Sound = {}

-- how loud each kind is, in tenths: main goes over both others, and music is Hush's humming
Sound.levels = { main = 10, music = 10, effects = 10 }

local RATE = 44100
local TAU = math.pi * 2

-- f(t) gives the wave (-1..1) at t seconds
local function make(length, f)
  local n = math.floor(length * RATE)
  local data = love.sound.newSoundData(n, RATE, 16, 1)
  for i = 0, n - 1 do
    local t = i / RATE
    data:setSample(i, math.max(-1, math.min(1, f(t) * math.min(1, (length - t) * 200))))
  end
  return love.audio.newSource(data)
end
local function rnd() return love.math.random() * 2 - 1 end
-- noise with its highs taken off: k from 0 (dull) to 1 (bright)
local function dull(k) local v = 0 return function() v = v + (rnd() - v) * k return v end end

local makers = {
  -- the click beetle's snap: a dry crack with a short wooden ring
  click = function() return make(0.14, function(t)
    return rnd() * math.exp(-t * 420) * 0.9 + math.sin(TAU * 1900 * t) * math.exp(-t * 90) * 0.5 + math.sin(TAU * 720 * t) * math.exp(-t * 60) * 0.35 end) end,
  -- something heavy meets wood
  thud = function() local n = dull(0.08) return make(0.5, function(t)
    return math.sin(TAU * (48 + 70 * math.exp(-t * 22)) * t) * math.exp(-t * 9) * 0.8 + n() * math.exp(-t * 14) * 1.6 end) end,
  -- the tongue against bark
  tap = function() return make(0.08, function(t)
    return math.sin(TAU * 430 * t) * math.exp(-t * 70) * 0.5 + rnd() * math.exp(-t * 300) * 0.3 end) end,
  -- a bark plate or a cage breaking
  crack = function() local n = dull(0.5) return make(0.35, function(t)
    local snaps = (t < 0.03 or t > 0.06 and t < 0.08 or t > 0.13 and t < 0.145) and 1 or 0.18
    return n() * snaps * math.exp(-t * 9) * 1.1 end) end,
  -- the tongue hits something alive: a dry smack
  smack = function() local n = dull(0.6) return make(0.16, function(t)
    return n() * math.exp(-t * 60) * 1.3 + math.sin(TAU * (90 + 160 * math.exp(-t * 60)) * t) * math.exp(-t * 28) * 0.9 end) end,
  -- the final blow, and the light goes out of an elite: a soft thump, then a breath sucked in
  snuff = function() local n = dull(0.3) return make(0.42, function(t)
    return math.sin(TAU * (70 + 100 * math.exp(-t * 50)) * t) * math.exp(-t * 22) * 0.9 + n() * math.exp(-((t - 0.2) / 0.07) ^ 2) * 0.7
      + math.sin(TAU * (420 + 900 * t) * t) * math.exp(-((t - 0.24) / 0.07) ^ 2) * 0.12 end) end,
  -- a cane cutting the air
  whip = function() local n = dull(0.45) return make(0.2, function(t) return n() * math.sin(math.pi * t / 0.2) ^ 3 * 0.5 end) end,
  -- one claw drawn down a wall
  scratch = function() local n = dull(0.75) return make(0.16, function(t) return n() * math.sin(math.pi * t / 0.16) * 0.22 end) end,
}
local volume = { click = 0.7, thud = 0.8, tap = 0.4, crack = 0.6, scratch = 0.5, whip = 0.5, smack = 0.6, snuff = 0.7 }
local sources = {}

-- somebody humming a slow tune to herself, over and over: the notes, in half tones, one each beat (false: breath)
local TUNE = { 0, 3, 7, 5, 3, false, 2, 3, 0, false, -5, -2, 0, 3, 2, -2, 0, false, false, false }
local BEAT = 0.62
local hum, nearness = nil, 0
local function makeHum()
  local n = math.floor(#TUNE * BEAT * 22050)
  local data = love.sound.newSoundData(n, 22050, 16, 1)
  local phase, breath = 0, dull(0.2)
  for i = 0, n - 1 do
    local t = i / 22050
    local k = math.floor(t / BEAT) % #TUNE + 1
    local u, note = (t / BEAT) % 1, TUNE[k]
    local v = 0
    if note then
      phase = phase + 196 * 2 ^ (note / 12) * (1 + 0.006 * math.sin(TAU * 5.1 * t)) / 22050
      local a = math.min(1, u * 9) * math.min(1, (1 - u) * 5)
      v = (math.sin(TAU * phase) * 0.6 + math.sin(TAU * 2 * phase) * 0.16 + math.sin(TAU * 3 * phase) * 0.05 + breath() * 0.12) * a * 0.5
    end
    data:setSample(i, v)
  end
  local s = love.audio.newSource(data)
  s:setLooping(true)
  return s
end
-- how near the humming is, 0 (not heard) to 1
function Sound.hum(near)
  if not (love.audio and love.sound) or near == 0 and not hum then return end
  hum, nearness = hum or makeHum(), near
  hum:setVolume(near * 0.55 * Sound.levels.music / 10)
  if near > 0 and not hum:isPlaying() then hum:play() elseif near == 0 then hum:pause() end
end

function Sound.play(name, pitch)
  if not (love.audio and love.sound) then return end -- test tools run without them
  local s = sources[name]
  if not s then s = makers[name]() sources[name] = s end
  if s:isPlaying() then s = s:clone() end
  s:setVolume(volume[name] * Sound.levels.effects / 10)
  s:setPitch(pitch or 1)
  s:play()
end

function Sound.setLevel(kind, level)
  Sound.levels[kind] = math.max(0, math.min(10, level))
  if love.audio then love.audio.setVolume(Sound.levels.main / 10) end
  Sound.hum(nearness)
end

return Sound

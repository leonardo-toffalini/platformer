-- The few sounds the game has, made from noise and sine waves when it starts: nothing is loaded from disk.
local Sound = {}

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
  -- one claw drawn down a wall
  scratch = function() local n = dull(0.75) return make(0.16, function(t) return n() * math.sin(math.pi * t / 0.16) * 0.22 end) end,
}
local volume = { click = 0.7, thud = 0.8, tap = 0.4, crack = 0.6, scratch = 0.5 }
local sources = {}

function Sound.play(name, pitch)
  if not (love.audio and love.sound) then return end -- test tools run without them
  local s = sources[name]
  if not s then s = makers[name]() s:setVolume(volume[name]) sources[name] = s end
  if s:isPlaying() then s = s:clone() end
  s:setPitch(pitch or 1)
  s:play()
end

return Sound

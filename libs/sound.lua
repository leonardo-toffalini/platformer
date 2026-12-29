-- Plays the sounds the game has, all made from noise and sine waves (libs/frogsound.lua, libs/forestsound.lua). Only the music is loaded
-- from disk: libs/score.lua takes a minute to play it without the compiler, which LÖVE runs without on Apple's chips.
local Frog, Forest = require("libs.frogsound"), require("libs.forestsound")
local Sound = {}

-- how loud each kind is, in tenths: main goes over both others, and music is the score and Hush's humming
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
  -- a dew pearl is picked up: a drop into still water
  pearl = function() return make(0.2, function(t)
    return math.sin(TAU * (760 * t + 900 * t * t)) * math.exp(-t * 26) * 0.3 + math.sin(TAU * 2280 * t) * math.exp(-t * 60) * 0.06 end) end,
}
-- first, last: which of them
local function samples(b, first, last)
  local data = love.sound.newSoundData(last - first, RATE, 16, 1)
  for j = first + 1, last do data:setSample(j - first - 1, b[j]) end
  return data
end
-- the frog's: a few takes of each, so that repeats don't sound mechanical. from, to: which part of the take, in seconds
local function takes(name, n, k, from, to)
  return function()
    local list = {}
    for i = 1, n do
      local b = Frog.take(name, k)
      list[i] = love.audio.newSource(samples(b, math.floor((from or 0) * RATE), math.min(#b, math.floor((to or 9) * RATE))))
    end
    return list
  end
end
local frog = {
  step = takes("step", 6), jump = takes("jump", 4), dash = takes("dash", 3),
  landSoft = takes("land", 3, 0.2), land = takes("land", 4, 0.35), landHard = takes("land", 3, 0.9),
  -- the tongue in two parts, as how long it stays out varies: out, and home again
  poke = takes("poke", 3, nil, 0, 0.11), pokeHome = takes("poke", 3, nil, 0.115),
  swipe = takes("swipe", 3, nil, 0, 0.28), swipeHome = takes("swipe", 3, nil, 0.288),
}
local sources = {}
-- the takes of a sound of libs/forestsound.lua, as sound data
function Sound.make(name)
  local s, list = Forest[name], {}
  for i = 1, s.takes or 3 do
    local b = Frog.render(s)
    local n = #b
    if s.loop then -- its end runs on under its start
      local over = math.floor(s.loop * RATE)
      n = n - over
      for j = 1, over do local u = j / over * math.pi / 2 b[j] = b[j] * math.sin(u) + b[n + j] * math.cos(u) end
    end
    list[i] = samples(b, 0, n)
  end
  return list
end
local function forest(name, made)
  local list = {}
  for i, data in ipairs(made or Sound.make(name)) do
    list[i] = love.audio.newSource(data)
    if Forest[name].loop then list[i]:setLooping(true) end
  end
  sources[name] = list
  return list
end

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

-- Where what sounds next is: dx, dy from the frog, in pixels, and how far off it can still be heard. Without them it is
-- the frog's own, or everywhere
local here -- { how loud from there, how far to the right }
function Sound.from(dx, dy, reach)
  if not dx then here = nil return end
  here = { math.max(0, 1 - math.max(0, math.sqrt(dx * dx + dy * dy) - 180) / (reach or 620)) ^ 1.5, math.max(-0.7, math.min(0.7, dx / 600)) }
end
-- on a circle around the listener, so that only the side changes and not the loudness
local function pan(s, x) s:setPosition(x, 0, -math.sqrt(1 - x * x)) end

local made -- where the sounds come in from libs/soundthread.lua, in the first seconds of the game
local function start(name, pitch, loud, side)
  local s = sources[name]
  if not s then
    if makers[name] or frog[name] then s = (makers[name] or frog[name])() sources[name] = s
    elseif made then return -- not there yet: rather silent than holding the game up
    else s = forest(name) end
  end
  if not makers[name] then -- a take, but not the one just heard
    local list = s
    if #list > 1 then list.last = ((list.last or 1) - 1 + love.math.random(#list - 1)) % #list + 1 end
    s = list[list.last or 1]
  end
  if s:isPlaying() then s = s:clone() end
  s:setVolume((name == "click" and 0.7 or 1) * loud * Sound.levels.effects / 10)
  s:setPitch(pitch or 1)
  pan(s, side)
  s:play()
end

local heard = {} -- what sounded somewhere in this step: a swarm that does the same at once is heard as one, the nearest
function Sound.play(name, pitch)
  if not (love.audio and love.sound) then return end -- test tools run without them
  if not here then start(name, pitch, 1, 0)
  elseif here[1] > (heard[name] and heard[name].loud or 0) then heard[name] = { pitch = pitch, loud = here[1], side = here[2] } end
end

-- Keeps one of the loops of libs/forestsound.lua going, for as long as this is called every step. Each is heard once, from
-- whatever holds it loudest. level: 0 to 1
local wanted, loops = {}, {}
function Sound.hold(name, level, pitch)
  level = level * (here and here[1] or 1)
  if level > 0 and level > (wanted[name] and wanted[name].level or 0) then wanted[name] = { level = level, pitch = pitch or 1, pan = here and here[2] or 0 } end
end

-- The music of a level: music/<level>-intro.flac once, then music/<level>.flac over and over. The one follows the other
-- without a gap, as both go piece by piece into the same source.
local MUSIC = 0.4 -- how loud it is against the sounds. It makes room for the humming
local CALM = 0.8 -- how much of that a level has: its sounds are smaller than those of a fight
local song, quiet, fight -- of the level, whether it is still, and what is played instead
local playing, leaving = nil, {}
local room = 1 -- how much of it the humming leaves
function Sound.music(level) song = level end
-- still: it dies away, and starts anew afterwards. instead: what is played meanwhile, if anything
function Sound.still(yes, instead) quiet, fight = yes, instead end
local function open(level)
  local file = "music/" .. level
  if not love.filesystem.getInfo(file .. ".flac") then return end
  local intro, round = love.sound.newDecoder(file .. "-intro.flac", 65536), love.sound.newDecoder(file .. ".flac", 65536)
  return { name = level, part = intro, round = round, level = 1, loud = level == fight and 1 or CALM, source = love.audio.newQueueableSource(round:getSampleRate(), round:getBitDepth(), round:getChannelCount(), 8) }
end
local function feed(p)
  p.source:setVolume(MUSIC * p.loud * p.level * room * Sound.levels.music / 10)
  while p.source:getFreeBufferCount() > 0 do
    local piece = p.part:decode()
    if not piece then
      p.part = p.round
      p.part:seek(0)
      piece = p.part:decode()
    end
    p.source:queue(piece)
  end
  if not p.source:isPlaying() then p.source:play() end
end
local none = {} -- those without any
local function updateMusic(dt)
  local want = song
  if quiet then want = fight or nil end
  room = room + (1 - nearness - room) * math.min(1, 1.5 * dt)
  if playing and playing.name ~= want then leaving[#leaving + 1] = playing playing = nil end
  for i = #leaving, 1, -1 do
    local p = leaving[i]
    p.level = p.level - dt / 2.5
    if p.level <= 0 then p.source:stop() table.remove(leaving, i) else feed(p) end
  end
  if not playing and want and not none[want] and (quiet or #leaving == 0) then -- a fight doesn't wait for the last of the other
    playing = open(want)
    none[want] = not playing
  end
  if playing then feed(playing) end
end

-- once a step, also while the game waits: what isn't held any more fades out
function Sound.update(dt)
  if not (love.audio and love.sound) then return end
  updateMusic(dt)
  if not made and love.thread then
    made = love.thread.newChannel()
    for k = 0, 3 do love.thread.newThread("libs/soundthread.lua"):start(made, k, 4) end
  end
  local got = made and made:pop()
  if got then forest(got[1], got[2]) end
  for name, h in pairs(heard) do start(name, h.pitch, h.loud, h.side) end
  heard = {}
  for loop, w in pairs(wanted) do
    if not loops[loop] and sources[loop] then loops[loop] = { source = sources[loop][1], level = 0, pitch = w.pitch, pan = w.pan } end
  end
  for loop, l in pairs(loops) do
    local w = wanted[loop]
    local k = math.min(1, 7 * dt)
    l.level = l.level + ((w and w.level or 0) - l.level) * k
    if w then l.pitch, l.pan = l.pitch + (w.pitch - l.pitch) * k, l.pan + (w.pan - l.pan) * k end
    if not w and l.level < 0.01 then l.source:pause() loops[loop] = nil
    else
      l.source:setVolume(l.level * Sound.levels.effects / 10)
      l.source:setPitch(l.pitch)
      pan(l.source, l.pan)
      if not l.source:isPlaying() then l.source:play() end
    end
  end
  wanted = {}
end

-- makes the frog's sounds now, so that the first step or jump isn't held up by it
function Sound.prepareFrog()
  if not (love.audio and love.sound) then return end
  for name, make in pairs(frog) do sources[name] = sources[name] or make() end
end

function Sound.setLevel(kind, level)
  Sound.levels[kind] = math.max(0, math.min(10, level))
  if love.audio then love.audio.setVolume(Sound.levels.main / 10) end
  Sound.hum(nearness)
end

return Sound

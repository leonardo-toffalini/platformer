-- the music: its intro once, then round and round without a gap; it dies away in a fight and starts anew after it; a level without any is silent
package.path = "./?.lua;" .. package.path
love = love or {}
local was = { love.sound, love.audio, love.filesystem, love.thread }
local heard, free, on, volume = {}, 0, false, nil
love.thread = nil
love.filesystem = { getInfo = function(f) return f:find("hollow") ~= nil end }
love.sound = { newDecoder = function(f)
  local at = 0
  return { getSampleRate = function() return 44100 end, getBitDepth = function() return 16 end, getChannelCount = function() return 2 end,
    seek = function(_, to) at = to end, decode = function() at = at + 1 return at <= 2 and (f:find("intro") and "i" or "r") .. at or nil end }
end }
love.audio = { setVolume = function() end, newQueueableSource = function()
  return { getFreeBufferCount = function() return free end, queue = function(_, p) heard[#heard + 1] = p free = free - 1 end, setVolume = function(_, v) volume = v end,
    isPlaying = function() return on end, play = function() on = true end, pause = function() on = false end, stop = function() on = false end }
end }
package.loaded["libs.sound"] = nil
local Sound = require("libs.sound")
Sound.music("hollow") free = 7 Sound.update(1 / 60)
assert(table.concat(heard, " ") == "i1 i2 r1 r2 r1 r2 r1" and on, table.concat(heard, " "))
assert(math.abs(volume - 0.4) < 1e-9)
Sound.setLevel("music", 5) Sound.update(1 / 60) assert(math.abs(volume - 0.2) < 1e-9, "the setting turns it")
Sound.still(true) for _ = 1, 200 do Sound.update(1 / 60) end assert(not on and volume == 0, "a fight")
Sound.still(false) for _ = 1, 200 do Sound.update(1 / 60) end assert(on and volume > 0, "after it")
free = 1 Sound.update(1 / 60) assert(heard[8] == "i1", "from its intro")
Sound.still(true) Sound.update(1 / 60) Sound.still(false) for _ = 1, 200 do Sound.update(1 / 60) end
free = 1 Sound.update(1 / 60) assert(heard[9] == "i1", "also after a fight that was over before it had died away")
Sound.music("cradlewood") for _ = 1, 200 do Sound.update(1 / 60) end assert(not on, "no music there yet")
Sound.setLevel("music", 10)
love.sound, love.audio, love.filesystem, love.thread = was[1], was[2], was[3], was[4]
package.loaded["libs.sound"] = nil

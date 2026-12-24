-- the music: its intro once, then round and round without a gap; a fight breaks into it with its own, or with silence, and after it
-- it starts anew; a level without any is silent
package.path = "./?.lua;" .. package.path
love = love or {}
local was = { love.sound, love.audio, love.filesystem, love.thread }
local all = {}
love.thread = nil
love.filesystem = { getInfo = function(f) return f:find("hollow") ~= nil or f:find("tock") ~= nil end }
love.sound = { newDecoder = function(f)
  local at = 0
  return { getSampleRate = function() return 44100 end, getBitDepth = function() return 16 end, getChannelCount = function() return 2 end,
    seek = function(_, to) at = to end, decode = function() at = at + 1 return at <= 2 and f:match("/(%a)") .. (f:find("intro") and "i" or "r") .. at or nil end }
end }
love.audio = { setVolume = function() end, newQueueableSource = function()
  local s = { heard = {}, free = 7 }
  all[#all + 1] = s
  function s:getFreeBufferCount() return self.free end
  function s:queue(p) self.heard[#self.heard + 1] = p self.free = self.free - 1 end
  function s:setVolume(v) self.volume = v end
  function s:isPlaying() return self.on end
  function s:play() self.on = true end
  function s:stop() self.on = false end
  return s
end }
package.loaded["libs.sound"] = nil
local Sound = require("libs.sound")
local function wait(steps) for _ = 1, steps do Sound.update(1 / 60) end end
Sound.music("hollow") wait(1)
assert(table.concat(all[1].heard, " ") == "hi1 hi2 hr1 hr2 hr1 hr2 hr1" and all[1].on, table.concat(all[1].heard, " "))
assert(math.abs(all[1].volume - 0.32) < 1e-9)
Sound.setLevel("music", 5) wait(1) assert(math.abs(all[1].volume - 0.16) < 1e-9, "the setting turns it")
Sound.still(true, "tock") wait(1)
assert(all[2] and all[2].heard[1] == "ti1" and all[2].on and all[1].on, "a fight has its music at once, over the last of the other")
assert(math.abs(all[2].volume - 0.2) < 1e-9, "and louder than the level's")
wait(200) assert(not all[1].on and all[2].on)
Sound.still(true) wait(200) assert(not all[2].on and #all == 2, "he falls, and it is silent")
Sound.still(false) wait(1) assert(all[3].on and all[3].heard[1] == "hi1", "after it, from its intro")
Sound.still(true) wait(1) Sound.still(false) wait(1) assert(#all == 3, "first the old one dies away")
wait(200) assert(not all[3].on and all[4].on and all[4].heard[1] == "hi1", "also after a fight that was over before that")
Sound.music("tangle") wait(200) assert(not all[4].on and #all == 4, "no music there yet")
Sound.setLevel("music", 10)
love.sound, love.audio, love.filesystem, love.thread = was[1], was[2], was[3], was[4]
package.loaded["libs.sound"] = nil
-- which guardian plays what: never a table of its own that only has the same name (Dirge's notes), and the files are there
for name, theme in pairs({ tock = "tock", latch = "latch", rime = "rime", dirge = false }) do
  local kind = require("libs." .. name)
  local k = setmetatable({ state = "idle", song = {} }, { __index = kind })
  assert(k:music() == (theme or nil), name)
  k.state = "dying" assert(k:music() == nil, name)
  for _, part in ipairs(theme and { "-intro", "" } or {}) do assert(io.open("music/" .. theme .. part .. ".flac")):close() end
end

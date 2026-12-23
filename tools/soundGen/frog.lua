-- Writes the frog's sounds (libs/frogsound.lua) to concept/sound/frog/*.wav, to listen to them outside the game.
-- Plain LuaJIT, from the repo root:   luajit tools/soundGen/frog.lua
package.path = "./?.lua;" .. package.path
local Frog = require("libs.frogsound")
local OUT = "concept/sound/frog/"
math.randomseed(7)

local Wav = require("tools.soundGen.wav")
local new, mix = Wav.new, Wav.mix
local function write(name, b) Wav.write(OUT .. name, b) end

os.execute("mkdir -p " .. OUT)
-- each sound a few times over; the landings from a hop to a long fall
for i, name in ipairs({ "step", "jump", "land", "dash", "poke", "swipe" }) do
  local apart, n = name == "step" and 0.5 or 0.7, name == "step" and 6 or 3
  local b = new(n * apart + 0.3)
  for t = 1, n do mix(b, Frog.take(name, name == "land" and ({ 0.2, 0.6, 1 })[t] or nil), 0.1 + (t - 1) * apart) end
  write(i .. "-" .. name, b)
end
-- a few seconds of play, as loud against each other as they would be in the game
local b = new(7)
for _, e in ipairs({ { "step", 0 }, { "step", 0.5 }, { "step", 1 }, { "jump", 1.42 }, { "land", 1.92, 0.35 }, { "step", 2.3 }, { "jump", 2.72 }, { "dash", 2.98 },
  { "land", 3.5, 0.9 }, { "poke", 4.1 }, { "poke", 4.42 }, { "swipe", 5.1 }, { "jump", 5.75 }, { "poke", 5.95 }, { "land", 6.25, 0.35 } }) do
  mix(b, Frog.take(e[1], e[3]), 0.1 + e[2])
end
write("7-play", b)

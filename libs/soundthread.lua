-- One of a few threads that make the sounds of libs/forestsound.lua beside the game (libs/sound.lua): every one of them would
-- take 15 s in one go, as LÖVE runs without the compiler on Apple's chips, and with it here it takes longer still.
local out, k, of = ...
require("love.sound")
local Sound, names = require("libs.sound"), {}
for name in pairs(require("libs.forestsound")) do names[#names + 1] = name end
table.sort(names)
for i, name in ipairs(names) do if i % of == k then out:push({ name, Sound.make(name) }) end end

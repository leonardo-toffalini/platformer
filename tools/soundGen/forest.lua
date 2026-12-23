-- Writes the sounds of libs/forestsound.lua to concept/sound/*.wav, a group in each file, to listen to them outside the game,
-- and says when each is heard. Plain LuaJIT, from the repo root:   luajit tools/soundGen/forest.lua
package.path = "./?.lua;" .. package.path
local Frog, Forest, Wav = require("libs.frogsound"), require("libs.forestsound"), require("tools.soundGen.wav")
local OUT = "concept/sound/"
math.randomseed(7)

-- a take, or some seconds of what lasts, faded in and out. Played at a pitch as the game does
local function sound(name, pitch, seconds, loud)
  local s = Forest[name]
  local b = s and Frog.render(s) or Frog.take(name == "landSoft" and "land" or name, name == "landSoft" and 0.2 or name == "land" and 0.6 or nil)
  local n = s and s.loop and math.min(#b / (pitch or 1), (seconds or 2) * Frog.RATE) or #b / (pitch or 1)
  local out = {}
  for i = 1, math.floor(n) do
    local at = (i - 1) * (pitch or 1) + 1
    local k = math.floor(at)
    out[i] = ((b[k] or 0) + ((b[k + 1] or 0) - (b[k] or 0)) * (at - k)) * (loud or 1)
    if s and s.loop then out[i] = out[i] * math.min(1, i / 8000, (n - i) / 8000) end
  end
  return out
end

local GROUPS = {
  { "1-hits-and-frog", 0.35, { "hit", "smack", "smack", "smackHard" }, { "beaten", "beaten" }, { "elite beaten", "snuff" }, { "shield", "block" }, { "bounce", "bounce" }, { "double jump", "airJump", "airJump" },
    { "throat puff", "puff" }, { "wall slide", "slide" }, { "hurt", "hurt", "lightOut" }, { "thorns", "spiked" }, { "water", "splash" }, { "death", "die" } },
  { "2-beetle-flies-leech", 0.25, { "beetle", "legs", "caseOpen", "scrape", "charge", "bonk", "keep", "shieldFull", "giveBack" }, { "fly", "buzz", "many", "silkRun", "gulp" },
    { "horsefly", "hum", "whine", "dive", "stick", "sip", "goesOn" }, { "leech", "leechFeel", "leechReach", "drink", "shape", "lightBack" } },
  { "3-mayfly-newt-shrew-skater", 0.25, { "mayfly", "mayRise", "mayBounce", "daySpent" }, { "newt", "newtRear", "poison", "fizz", "partner", "dance", "arch", "partnerGone" },
    { "shrew", "patter", "sniff", "bite", "crunch", "shellIn", "whirl", "shellTick", "shellOut" }, { "skater", "ripple", "thornDraw", "lunge", "waveLift", "waveRide", "waveFall", "sink" } },
  { "4-snake-whirligig-bombardier-cricket", 0.25, { "snake", "snakeRise", "hiss", "snakeDraw", "snakeStrike", "snakeFlop", "skinSlip", "huskRise", "huskFall", "snakeLeave" },
    { "whirligig", "skim", "under", "wellOpen", "well", "wellThrow" }, { "bombardier", "turnTail", "boil", "jet", "steam" }, { "mole cricket", "burrow", "lampUp", "earthOut", "earthIn" },
    { "bagling", "silk", "silkRun", "bagLand", "dreamGather", "dreamWings", "dreamFade" }, { "Hush", "hushWake", "hushTell", "swell", "inhale", "letGo" } },
  { "5-thorns-and-wood", 0.3, { "lash", "lashDraw", "lash" }, { "reaper", "swing" }, { "stakes", "shiver", "stakes" }, { "chestnut", "shiver", "nutLand", "rustle" }, { "log", "creak" }, { "sinking bole", "bole" },
    { "rollers", "roll" }, { "leaf", "leafFold" }, { "night flower", "petalsOpen", "petalsShut" }, { "mushroom cap", "cap" } },
  { "6-lights", 0.4, { "lantern lit", "lanternLit" }, { "lantern again", "lanternPulse", "lightIn", "lightIn" }, { "near a light", "glow" }, { "cradle", "untie" }, { "knot", "rootsOpen", "farDoor" }, { "dead lantern", "deadLantern" },
    { "a guardian's light", "soul" }, { "the way down", "wayDown" } },
  { "7-menus", 0.35, { "open", "uiOpen" }, { "rows", "uiMove", "uiMove" }, { "slider", "uiSlide", "uiSlide", "uiSlide" }, { "choose", "uiPick" }, { "close", "uiClose" }, { "map page", "mapLeaf" }, { "carving", "carving" } },
}

os.execute("mkdir -p " .. OUT)
for _, g in ipairs(GROUPS) do
  local list, at, when = {}, 0.2, {}
  for i = 3, #g do
    when[#when + 1] = ("%s %d:%02d"):format(g[i][1], at / 60, at % 60)
    for j = 2, #g[i] do
      local b = sound(g[i][j])
      list[#list + 1] = { b, at }
      at = at + #b / Frog.RATE + g[2] * 0.5
    end
    at = at + g[2] + 0.3
  end
  local out = Wav.new(at)
  for _, e in ipairs(list) do Wav.mix(out, e[1], e[2]) end
  Wav.write(OUT .. g[1], out)
  print("  " .. table.concat(when, ", "))
end

-- the air of each kind of place, and what is far off in it
local air, places = Wav.new(38), { { "leaves", "airLeaves", "farCreak", "rustle" }, { "inside a tree", "airTree", "farCreak", "drip" }, { "willow water", "airWater", "farCall", "drip" }, { "reeds, wind", "airReeds", "wind", "farLight" }, { "burrow", "airEarth", "drip", "farLight" }, { "moonlight", "airNight", "airLeaves", "farCall" } }
for i, p in ipairs(places) do
  local t = (i - 1) * 6.2 + 0.2
  Wav.mix(air, sound(p[2], 1, 6), t)
  for j = 3, 4 do Wav.mix(air, sound(p[j], 1, 4), t + (j - 3) * 2.3 + 0.7) end
  io.write(("  %s 0:%02d"):format(p[1], t))
end
print() Wav.write(OUT .. "8-places", air)

-- half a minute of play, as loud against each other as in the game
local walk = Wav.new(34)
local function at(t, name, pitch, seconds, loud) Wav.mix(walk, sound(name, pitch, seconds, loud), t) end
for t = 0, 24, 8 do at(t, "airLeaves", 1, 9) end
for t = 0, 30, 5 do at(t, "airNight", 1, 5.5) end
local function steps(from, to) for t = from, to, 0.5 do at(t, "step") end end
at(1, "farCreak") steps(2, 4) at(4.4, "jump") at(4.75, "airJump") at(5.5, "land") at(5, "creak", 1, nil, 0.7) at(6.6, "rustle")
steps(6, 7) for t = 6.5, 9.5, 1.5 do at(t, "legs", 1, 1.8, 0.8) end
at(8, "caseOpen") at(8.15, "scrape") at(8.75, "charge", 1, 0.9) at(9, "jump") at(9.6, "bonk") at(9.7, "land")
at(10.2, "poke") at(10.27, "smack") at(10.6, "poke") at(10.67, "beaten") at(10.75, "flung")
for t = 11.6, 14.6, 1.5 do at(t, "buzz", 1, 1.8, 0.7) end
steps(11.5, 13) at(13.6, "whine", 1.7) at(14.2, "dive", 1.6) at(14.35, "hurt") at(14.4, "lightOut") at(14.8, "landSoft") at(15.6, "poke") at(15.65, "silkRun", 1.4) at(15.9, "beaten") at(16, "gulp")
at(17, "farCall") steps(17.5, 19) for t = 17, 26, 3 do at(t, "glow", 1, 3.4) end
at(19.6, "jump") at(19.9, "swipe") at(20, "untie") at(20.5, "land") at(22.5, "drip") steps(22, 24) at(24.4, "lanternLit") at(26.3, "lightIn", 1.1)
at(29, "dash") at(29.8, "farCreak")
Wav.write(OUT .. "0-a-walk", walk)

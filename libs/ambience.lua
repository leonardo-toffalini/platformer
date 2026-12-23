-- What a place sounds like: its air, all the time, and now and then something far off in it. The world around the frog is
-- slow, low and large; all of it is quiet enough for a click, or for a hum that stops, to be heard.
local Sound, Wind = require("libs.sound"), require("libs.wind")

local Ambience = {}

-- by look (libs/looks.lua): its air, how loud, what is heard in it, what sings there all the time and how far off the rest is.
-- Where there is music (libs/score.lua) the air is only just there
local BARK, OPEN, WET = { "farCreak", "farCreak", "drip", "farLight" }, { "farCreak", "rustle", "rustle", "farLight" }, { "farCall", "drip", "rustle", "farLight" }
local CROWN = { "farChirp", "farChirp", "farChirp", "farCreak", false, false, false, false } -- false: nothing, this time
local POND = { "farCall", "drip", "drip", "farChirp", false, false, false }
local TRUNK = { "drip", "drip", "farCreak", false, false }
local AIR = {
  canopy = { "airLeaves", 0.35, CROWN, "airCicadas", 480 }, boughs = { "airLeaves", 0.3, CROWN, "airCicadas", 480 }, trunk = { "airTree", 0.5, TRUNK, nil, 480 }, heart = { "airTree", 0.5, TRUNK, nil, 480 }, willows = { "airWater", 0.7, POND, "airFrogs", 480 },
  tops = { "airLeaves", 0.9, OPEN }, thicket = { "airLeaves", 0.6, OPEN }, burrow = { "airEarth", 1, BARK }, drowned = { "airWater", 1, WET },
  flags = { "airReeds", 0.8, OPEN }, ditch = { "airWater", 0.8, WET }, roots = { "airEarth", 1, BARK },
  bank = { "airWater", 0.8, WET }, heads = { "airReeds", 1, WET }, stand = { "airReeds", 0.8, WET }, straw = { "airReeds", 0.6, OPEN }, nest = { "airEarth", 0.8, BARK }, under = { "airWater", 1, WET },
}

local wait = 5
-- fight: a guardian is awake, and only it is to be listened to. song: its music, if it has any
function Ambience.update(dt, pane, fight, song)
  Sound.from()
  Sound.still(fight, song)
  local air = AIR[pane.look] or AIR.canopy -- the test rooms have no look
  Sound.hold(air[1], air[2] * (fight and 0.5 or 1))
  if air[4] and not fight then Sound.hold(air[4], 0.65) end
  if pane.water and air[1] ~= "airWater" then Sound.hold("airWater", 0.6) end
  if pane.moon and not fight then Sound.hold("airNight", 1) end
  Sound.hold("wind", math.abs(Wind.now) * select(2, Wind.at(Wind.t)) * (0.35 + 0.65 * Wind.at(Wind.t))) -- heard coming, as it is seen
  wait = wait - dt
  if wait > 0 or fight then return end
  wait = 7 + 11 * love.math.random()
  Sound.from((love.math.random() - 0.5) * 900, air[5] or 0, not air[5] and 1e5 or nil)
  local far = air[3][love.math.random(#air[3])]
  if far then Sound.play(far, 0.9 + 0.2 * love.math.random()) end
  Sound.from()
end

Ambience.AIR = AIR
return Ambience

-- What a place sounds like: its air, all the time, and now and then something far off in it. The world around the frog is
-- slow, low and large; all of it is quiet enough for a click, or for a hum that stops, to be heard.
local Sound, Wind = require("libs.sound"), require("libs.wind")

local Ambience = {}

-- by look (libs/looks.lua): its air, how loud, and what is heard in it
local BARK, OPEN, WET = { "farCreak", "farCreak", "drip", "farLight" }, { "farCreak", "rustle", "rustle", "farLight" }, { "farCall", "drip", "rustle", "farLight" }
local AIR = {
  canopy = { "airLeaves", 1, OPEN }, boughs = { "airLeaves", 0.7, OPEN }, trunk = { "airTree", 1, BARK }, heart = { "airTree", 0.8, BARK }, willows = { "airWater", 1, WET },
  tops = { "airLeaves", 0.9, OPEN }, thicket = { "airLeaves", 0.6, OPEN }, burrow = { "airEarth", 1, BARK }, drowned = { "airWater", 1, WET },
  flags = { "airReeds", 0.8, OPEN }, ditch = { "airWater", 0.8, WET }, roots = { "airEarth", 1, BARK },
  bank = { "airWater", 0.8, WET }, heads = { "airReeds", 1, WET }, stand = { "airReeds", 0.8, WET }, straw = { "airReeds", 0.6, OPEN }, nest = { "airEarth", 0.8, BARK }, under = { "airWater", 1, WET },
}

local wait = 5
-- fight: a guardian is awake, and only it is to be listened to
function Ambience.update(dt, pane, fight)
  Sound.from()
  local air = AIR[pane.look] or AIR.canopy -- the test rooms have no look
  Sound.hold(air[1], air[2] * (fight and 0.5 or 1))
  if pane.water and air[1] ~= "airWater" then Sound.hold("airWater", 0.6) end
  if pane.moon and not fight then Sound.hold("airNight", 1) end
  Sound.hold("wind", math.abs(Wind.now) * select(2, Wind.at(Wind.t)) * (0.35 + 0.65 * Wind.at(Wind.t))) -- heard coming, as it is seen
  wait = wait - dt
  if wait > 0 or fight then return end
  wait = 7 + 11 * love.math.random()
  Sound.from((love.math.random() - 0.5) * 900, 0, 1e5)
  Sound.play(air[3][love.math.random(#air[3])], 0.9 + 0.2 * love.math.random())
  Sound.from()
end

return Ambience

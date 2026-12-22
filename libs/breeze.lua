-- The breeze through the tree: one slow, gusting push that the lanterns, drifting motes, fireflies and mist all feel,
-- so they move together. Mostly a soft push one way, with gusts that travel along and now and then a lull.
local Breeze = { t = 0, gust = 0 } -- gust: what the wind of an open pane adds (libs/wind.lua), minus to the left

function Breeze.update(dt) Breeze.t = Breeze.t + dt end

-- how hard it blows at x (screen pixels, any frame): about -0.3 (a lull drawing back) to 1 (a gust)
function Breeze.at(x)
  local t = Breeze.t
  local g = math.sin(t * 0.31 - x * 0.0011) * 0.55 + math.sin(t * 0.83 - x * 0.0027 + 1.7) * 0.3
    + math.sin(t * 1.9 + x * 0.004) * 0.15
  return 0.35 + 0.65 * g + Breeze.gust
end

return Breeze

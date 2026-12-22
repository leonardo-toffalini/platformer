-- How each region of a level is dressed. A pane's place says what it is (open sky, tree, water: libs/room.lua goes by it);
-- its look only says what that is made of. The first three levels' places are their own looks; a later level has a table
-- in its layout, looks = { place = look, letters of a pane's id = look }, where the letters go before the place.
-- leaf: what grows, hangs and lies there by itself (libs/decor.lua), nil for nothing. kit: whose sheets the plants, obstacles
-- and hazards come from (0..2: the Tangle, the Flagmead, the Rushes), nil for the wood of the first levels. grey: that wood
-- as it is in the Cradlewood. shelf, trail, spikes: rows of the sheets of the wilds. tint: how far its background is pushed back.
-- stalk: what holds up a shelf that hangs in the air: "grow" from below, "silk" from above
local OPEN, WET, DARK = { 0.88, 0.94, 0.94 }, { 0.86, 0.94, 0.95 }, { 0.72, 0.8, 0.95 }
local Looks = {
  canopy = { leaf = "oak", tint = OPEN }, boughs = { leaf = "oak", tint = DARK }, trunk = { tint = DARK },
  willows = { leaf = "willow", grey = true, tint = WET }, heart = { tint = DARK },
  -- the Tangle
  tops = { kit = 0, leaf = "twig", shelf = 0, trail = 0, spikes = 0, tint = { 0.9, 0.92, 0.96 }, stalk = "silk" },
  thicket = { kit = 0, leaf = "twig", shelf = 0, trail = 0, spikes = 0, tint = { 0.8, 0.84, 0.95 }, stalk = "silk" },
  burrow = { kit = 0, shelf = 3, trail = 3, spikes = 0, tint = { 0.8, 0.84, 0.94 } },
  drowned = { kit = 0, shelf = 3, trail = 3, spikes = 0, tint = { 0.82, 0.9, 0.95 } },
  -- the Flagmead
  flags = { kit = 1, leaf = "grass", shelf = 1, trail = 1, spikes = 1, tint = { 0.94, 0.97, 0.96 }, stalk = "grow" },
  ditch = { kit = 1, leaf = "grass", shelf = 1, trail = 1, spikes = 1, tint = WET, stalk = "grow" },
  roots = { kit = 1, shelf = 3, trail = 3, spikes = 1, tint = { 0.82, 0.86, 0.95 } },
  -- the Rushes
  bank = { kit = 2, leaf = "grass", shelf = 2, trail = 1, spikes = 2, tint = WET, stalk = "grow" },
  heads = { kit = 2, leaf = "rush", shelf = 2, trail = 2, spikes = 2, tint = { 0.92, 0.96, 0.95 }, stalk = "grow" },
  stand = { kit = 2, leaf = "rush", shelf = 2, trail = 2, spikes = 2, tint = { 0.84, 0.92, 0.92 }, stalk = "grow" },
  straw = { kit = 2, leaf = "rush", shelf = 4, trail = 2, spikes = 2, tint = { 0.88, 0.9, 0.9 }, stalk = "grow" },
  nest = { kit = 2, shelf = 5, trail = 3, spikes = 2, tint = { 0.86, 0.86, 0.9 } },
  under = { kit = 2, shelf = 3, trail = 2, spikes = 2, tint = { 0.8, 0.9, 0.95 } },
}

-- the name of the look of a pane of a layout
function Looks.of(layout, def)
  local own = layout.looks or {}
  local name = own[def.id:match("^%a+")] or own[def.place] or def.place
  assert(type(Looks[name]) == "table", ("pane %s: no look %s"):format(def.id, tostring(name)))
  return name
end

return Looks

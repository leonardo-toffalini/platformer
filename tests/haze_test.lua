-- The light and fog of the first level: the mist lies on its floors, but not by thorns, and gives way to the frog
local Haze = require("libs.haze")
for name, k in pairs(Haze.K) do assert(k >= 0 and k <= 2, name) end

-- every screen of the level belongs to a part that has all it needs, and its look isn't a later level's
local parts = {}
for _, def in ipairs(dofile("maps/hollow/layout.lua").panes) do
  local a = Haze.AREAS[Haze.areaOf(def)]
  parts[Haze.areaOf(def)] = true
  for _, k in ipairs({ "by", "dim", "bank", "beams", "halo", "mist", "edges" }) do assert(a[k] >= 0 and a[k] <= 1, k) end
end
for name in pairs(Haze.AREAS) do assert(parts[name], "no screen is part of the " .. name) end

-- how far down the floor is, and that thorns and their neighbors stay free of mist
local rows = {
  "..........",
  "..........",
  "..........",
  ".......^..",
  "####..####",
  "####..####",
}
local down, free = {}, {}
Haze.floors(10, 6, function(c, r) return rows[r + 1] and rows[r + 1]:sub(c + 1, c + 1) or "" end, function(c, r, red, green) down[r .. "," .. c], free[r .. "," .. c] = red * 8, green end)
assert(down["4,0"] == 0 and down["3,0"] == 1 and down["0,0"] == 4)
assert(down["5,4"] == 8 and down["0,4"] == 8, "there is no floor under a gap")
assert(free["3,7"] == 0 and free["3,6"] == 0 and free["2,8"] == 0 and free["3,0"] == 1 and free["3,5"] == 1)

-- the way through the mist: a place every few steps, one that closes again, and a bigger heap where it lands
local h = Haze.new(960, 640)
for x = 0, 400, 4 do h:follow(1 / 60, x, 100, true, 0) end
assert(#h.trail > 5 and #h.trail < 10, "a trail of " .. #h.trail)
local ran = h.trail[#h.trail].heap
for _ = 1, 20 do h:follow(1 / 60, 400, 60, false, 600) end
h:follow(1 / 60, 400, 100, true, 0)
assert(h.trail[#h.trail].heap > ran, "landing throws up no more than running")
for _ = 1, 200 do h:follow(1 / 60, 400, 100, true, 0) end
assert(#h.trail == 0, "it never closes")
h:follow(1 / 60, 440, 100, true, 0)
h:follow(1 / 60, 9000, 100, true, 0)
assert(#h.trail == 1, "a jump to somewhere else leaves no trail")

-- a level without it, and before anything was loaded: it does nothing
h:enter({ name = "cradlewood" })
h:update(1 / 60)
h:frame(true)
h:at("under")
h:shine()

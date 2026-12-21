-- One-way logs catch the frog only from above (Player:solidAt)
local Player = require("libs.player")

local log = { x = 0, y = 100, w = 200, h = 10, oneway = true }
local top = log.y - 28 -- y of a frog (28 tall) standing on the log
local function frog(y, vy)
  return setmetatable({ x = 80, y = y, w = 26, h = 28, vy = vy, dashTimer = 0, dropTimer = 0 }, { __index = Player })
end

-- rising through a log with the feet a hair below its top: moving sideways or up must not snap
-- the frog to the log's end or underside (the double jump + turn glitch)
local p = frog(top + 0.3, -300)
p:moveX({ log }, 2)
assert(p.x == 82, "sideways move snapped to x=" .. p.x)
assert(not p:moveY({ log }, -2), "upward move was blocked")

-- falling onto it from above still lands
p = frog(top - 1, 300)
assert(p:moveY({ log }, 3) and p.y == top, "did not land, y=" .. p.y)

-- jumping into it from below still passes through
p = frog(105, -300)
assert(not p:moveY({ log }, -3), "blocked from below")

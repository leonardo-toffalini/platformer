-- The wind: it can be seen before it pushes, it moves the frog in the air more than on its feet, and not at all on a wall, in a dash or
-- in a pane without any.
local Wind = require("libs.wind")
local seenFirst
for i = 0, 700 do
  local blow, seen = Wind.at(i / 60)
  assert(blow >= 0 and blow <= 1 and seen >= blow, "it pushes harder than it shows")
  if seen > 0 and not seenFirst then seenFirst = i assert(blow == 0, "no warning") end
end
local function blown(strength, more)
  local p = { x = 0, dashTimer = 0, moveX = function(self, _, d) self.x = self.x + d end }
  for k, v in pairs(more or {}) do p[k] = v end
  Wind.t = 0
  for _ = 1, 360 do Wind.update(1 / 60, strength, p, {}) end
  return p.x
end
assert(blown(1) > 150 and blown(1) < 260, "one gust blows the frog " .. blown(1))
assert(math.abs(blown(-0.5) + blown(1) / 2) < 1, "to the left, half as strong")
assert(blown(1, { grounded = true }) < blown(1) / 4, "it is steadier on its feet")
assert(blown(1, { wallSliding = true }) == 0 and blown(1, { dashTimer = 0.1 }) == 0 and blown(nil) == 0)

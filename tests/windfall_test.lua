-- Windfall (libs/windfall.lua): it shuts the way until it has been hit three times, by whichever side, a swipe counts as two, and it stays open
-- until the game is started again. In the levels it fills its whole opening, so that nobody slips past it.
package.loaded["libs.sound"] = { play = function() end }
package.loaded["libs.decor"] = { sprite = function() end }
local random = math.random
love.math.random = function(...) return random(...) end
local Windfall = require("libs.windfall")

local function cells(rows) local t = {} for r = 0, 19 do t[r] = {} for c = 0, 29 do t[r][c] = (rows[r + 1] or ("."):rep(30)):sub(c + 1, c + 1) end end return t end
local rows = {}
for r = 1, 20 do rows[r] = (r >= 6 and r <= 8) and "....$$" .. ("."):rep(24) or ("#"):rep(30) end
local list = Windfall.find(cells(rows))
assert(#list == 1 and list[1].x == 128 and list[1].y == 160 and list[1].w == 64 and list[1].h == 96, "it isn't where its letters are")
rows[8] = nil
assert(not pcall(Windfall.find, cells(rows)), "a size without art has to be refused")

local ground = { { x = 0, y = 256, w = 960, h = 64 } }
local function frog(x, damage) return { x = x, y = 228, w = 26, h = 28, attackDamage = function() return damage end } end
for _, x in ipairs({ 90, 210 }) do
  local block = {}
  local w = Windfall(list[1], block)
  for _ = 1, 2 do assert(w:hit(frog(x, 1)) == "wood" and w:isSolidToPlayer(), "it opened too early") end
  assert(w.dir == (x < 160 and 1 or -1), "it is knocked away from the frog")
  assert(w:hit(frog(x, 1)) == "open" and not w:isSolidToPlayer(), "three pokes open it")
  for _ = 1, 60 * 2 do w:update(ground, 1 / 60) for _, b in ipairs(w.bits) do assert(b.x < 0 or b.x > 960 or b.y <= 256, "a piece fell through the ground") end end
  for _ = 1, 60 * 3 do w:update(ground, 1 / 60) end
  assert(#w.bits == 0 and #w.dust == 0 and w.open, "the pieces go, and the way stays open")
  w:reset()
  assert(w:isSolidToPlayer() and w.taken == 0)
  assert(w:hit(frog(x, 2)) == "wood" and w:hit(frog(x, 2)) == "open", "two swipes open it")
end

-- in the levels: wood right over it and under it
local n = 0
for _, level in ipairs({ "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse" }) do
  for _, p in ipairs(dofile("maps/" .. level .. "/layout.lua").panes) do
    local at = cells(p.rows)
    for _, o in ipairs(Windfall.find(at)) do
      n = n + 1
      for c = o.x / 32, o.x / 32 + 1 do
        assert(at[o.y / 32 - 1][c] == "#" and at[o.y / 32 + 3][c] == "#", p.id .. ": the frog could get past the fallen trunk")
      end
    end
  end
end
assert(n > 0)

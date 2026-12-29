-- The grotto's pictures (tools/spriteGen/grotto.py) fit the level and the speeds they slide at (libs/grotto.lua), so that no edge comes into view
local Grotto = require("libs.grotto")
local layout = dofile("maps/grotto/layout.lua")
local world = #layout.panes * 960
local last = 1
for _, list in ipairs(Grotto.LAYERS) do for _, l in ipairs(list) do
  local f = assert(io.open("sprites/grotto/" .. l[1] .. ".png", "rb"), "no picture for " .. l[1])
  local head = f:read(24) f:close()
  local function int(i) local a, b, c, d = head:byte(i, i + 3) return ((a * 256 + b) * 256 + c) * 256 + d end
  assert(int(21) == 640 and math.abs(int(17) - (960 + (world - 960) * (1 - l[2]))) <= 1, ("%s is %d wide: paint it again (grotto.py)"):format(l[1], int(17)))
  assert(l[2] <= last, l[1] .. " is nearer than the one after it")
  last = l[2]
end end
for _, p in ipairs(layout.panes) do assert(#p.rows == 20) for _, r in ipairs(p.rows) do assert(#r == 30) end end
print("grotto: every layer as wide as it has to be")

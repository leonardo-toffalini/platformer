-- No longer used: tools/spriteGen/cradle.js draws the cradles, and running this would replace them with their old look.
-- Generates the cradles of the Cradlewood from creatures.lua (which the concept art uses too).
-- Run from the repository root: love tools/cradlewoodGen
--
-- sprites/cradlewood/cradle.png    96x100 cells, origin (48, 16), the middle of its top: tied, open
-- The game's skater and bagling come from tools/spriteGen; creatures.lua still has their old look, for the concept art.
package.path = "tools/?.lua;tools/cradlewoodGen/?.lua;" .. package.path
local Kit, H = require("bugKit"), require("creatures")

local function cradle(o)
  local b = Kit.cell(96, 100, 48, 16)
  H.cradle(b, 0, 0, 22, o)
  b:outline("#0a0b0e", 1)
  return b
end

function love.load()
  Kit.write("sprites/cradlewood/cradle.png", { { cradle({}), cradle({ open = true }) } })
  love.event.quit()
end

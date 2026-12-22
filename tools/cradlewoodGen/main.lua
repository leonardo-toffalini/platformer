-- Generates the creatures and cradles of the Cradlewood from creatures.lua (which the concept art uses too).
-- Run from the repository root: love tools/cradlewoodGen
--
-- sprites/cradlewood/cradle.png    96x100 cells, origin (48, 16), the middle of its top: tied, open
-- sprites/cradlewood/skater.png   260x90 cells, origin (120, 70), its middle on the water: 4 gliding, dipped, winding up
--                                 and lunging (both without the lance, which the game aims), then the lance alone held
--                                 at the origin. Faces right
-- sprites/cradlewood/bagling.png  120x130 cells, origin (60, 40), its neck: shut, out, dazed twice. Faces right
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
  Kit.write("sprites/cradlewood/skater.png", { { H.skater({ step = 0 }), H.skater({ step = 0.25 }), H.skater({ step = 0.5 }), H.skater({ step = 0.75 }), H.skater({ dip = true }), H.skater({ pull = -30, held = false }), H.skater({ step = 0.5, pull = 14, held = false }), H.skaterLance() } })
  Kit.write("sprites/cradlewood/bagling.png", { { H.bagling({ seed = 4 }), H.bagling({ seed = 4, out = true }), H.bagling({ seed = 4, out = true, rot = 0.5 }), H.bagling({ seed = 4, out = true, rot = 0.25 }) } })
  love.event.quit()
end

-- The tock's old look, no longer used by the game: tools/spriteGen draws it now. This writes only to concept/.
-- Generates Tock's sheet: one row per number of bark plates left (0 to 3), one column per pose in the order
-- of poses() below, which libs/tock.lua relies on. Run from the repository root: love tools/tockGen
--
-- concept/mobs/before-after/old-tock.png  240x132 cells, 1 art pixel = 1 screen pixel; origin (114, 112): his middle, on the ground
-- He faces right, but on his back (turned over) his head is on the left.
package.path = "tools/?.lua;tools/tockGen/?.lua;" .. package.path
local Kit, Tock = require("bugKit"), require("tock")

local PI = math.pi
local function back(o) o.rot, o.legsUp, o.cy, o.keys = PI, true, o.cy or -22, false return o end
local function poses()
  local list = {
    { droop = 2 }, { droop = 4, cy = -33 },                                         -- 1-2 standing, breathing
    { droop = 9, bow = 6, cy = -32 },                                               -- 3 asleep on his feet
    { claw = 0.5 }, { claw = 1, droop = -4 },                                       -- 4-5 the claw raised in greeting
    { bow = 7, droop = 3, cy = -30, arch = -0.3 }, { bow = 8, droop = 1, cy = -29, arch = -0.4 }, -- 6-7 bracing
  }
  for i = 0, 5 do list[#list + 1] = { step = i / 6, bow = 5, droop = 6, cy = -32 + (i % 3 == 0 and 1 or 0) } end -- 8-13
  list[#list + 1] = { bow = 9, droop = 14, cy = -31, rot = 0.05 }                   -- 14-15 dazed
  list[#list + 1] = { bow = 10, droop = 11, cy = -31, rot = -0.03 }
  list[#list + 1] = back({ kick = 1 })                                             -- 16-17 on his back, flailing
  list[#list + 1] = back({ kick = -1 })
  list[#list + 1] = back({ arch = 1, cy = -25 })                                   -- 18 bent like a bow: about to click
  list[#list + 1] = { tuck = true, arch = -0.2, keys = false }                     -- 19 in the air
  list[#list + 1] = { cy = -27, bow = 6, droop = 12 }                              -- 20 landed hard
  list[#list + 1] = { arch = 1, cy = -29, bow = 3 }                                -- 21 on his feet, about to click
  list[#list + 1] = back({ dead = true, droop = 8 })                               -- 22 still
  return list
end

function love.load()
  local rows = {}
  for plates = 0, 3 do
    local row = {}
    for i, o in ipairs(poses()) do o.plates = plates row[i] = Tock(o) end
    rows[#rows + 1] = row
  end
  Kit.write("concept/mobs/before-after/old-tock.png", rows)
  love.event.quit()
end

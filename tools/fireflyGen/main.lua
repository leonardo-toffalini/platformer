-- Generates the firefly used for health. Run from the repository root:   love tools/fireflyGen
--
-- sprites/hud/firefly.png  44x36 cells, 1 art pixel = 1 screen pixel; origin (21, 20): the body's middle
--   columns: 4 wing positions (up, half, down, half)
--   rows: 1 the firefly with its lantern out, 2 only the lit lantern (faded in over it),
--         3-4 the same, smaller: the fireflies leaving a dead frog
-- It faces left, its lantern to the right.
package.path = "tools/?.lua;" .. package.path
local Kit = require("bugKit")

local OUT = "#0b0a0e"
local HEAD = { "#17131a", "#251f28", "#3a313c", "#574a58" }
local SHIELD = { "#7a2c14", "#a8431c", "#d9652a", "#f58f46", "#ffc488" }
local CASE = { "#1d171c", "#2c2328", "#403238", "#5c484c", "#846a68" }
local EDGE = "#b98a50" -- the wing case's pale edge
local BELLY = { "#241c20", "#362a2c", "#4c3c3a" }
local DARK = { "#3a3826", "#4c4a32", "#615e42", "#7c7856" }
local LIT = { "#a9cc2c", "#d2ee48", "#f0ff7c", "#fbffc0" }
local LEG = "#2c242a"
local WING = { membrane = "#c8d8e4", vein = "#8da2b4", rim = "#b0c4d2", alpha = 0.4, rimAlpha = 0.8 }
local FAR_WING = { membrane = "#9fb0c0", vein = "#76889a", rim = "#8a9eae", alpha = 0.28, rimAlpha = 0.55, veinAlpha = 0.4 }

-- k: size. Coordinates are for the full size
local function firefly(k, near, far)
  local b, lit = Kit.cell(44, 36, 21, 20), Kit.cell(44, 36, 21, 20)
  -- the lantern: three segments, a seam between them
  local function lantern(cell, ramp)
    cell:ellipse(8 * k, 2.6 * k, 8 * k, 5 * k, ramp, { rot = 0.22, color = function(lx, _, nx, ny)
      lx = lx / k
      if math.abs(lx + 1.6) < 0.5 / k or math.abs(lx - 2.8) < 0.5 / k then return Kit.tone(ramp, nx, ny, -0.6) end
    end })
  end
  for _, l in ipairs({ { -5, -7, 9 }, { -1, -2, 10 }, { 3, 4, 9.5 } }) do -- legs
    b:line(l[1] * k, 3 * k, (l[2] - 1) * k, 6.5 * k, LEG) b:line((l[2] - 1) * k, 6.5 * k, l[2] * k, l[3] * k, LEG)
  end
  lantern(b, DARK)
  b:ellipse(-1 * k, 1.4 * k, 6.5 * k, 3.6 * k, BELLY)
  -- head, feeler, eye
  b:ellipse(-11.6 * k, 1.4 * k, 3.4 * k, 3 * k, HEAD)
  -- the orange shield over its neck, with a dark blotch
  b:ellipse(-7.6 * k, -0.4 * k, 4 * k, 4.2 * k, SHIELD, { seam = OUT, color = function(lx, ly)
    if (lx / k + 0.4) ^ 2 + (ly / k - 0.6) ^ 2 < 1.9 then return SHIELD[1] end
  end })
  -- the raised wing case, its pale edge along the bottom
  b:ellipse(1.5 * k, -3.4 * k, 8 * k, 3 * k, CASE, { rot = -0.36, seam = OUT, color = function(_, ly)
    if ly / k > 1.7 then return EDGE end
  end })
  b:set(-12.6 * k, 0.8 * k, "#e8e0d0")
  b:outline(OUT, 1)
  b:line(-13 * k, -2 * k, -16 * k, -6 * k, LEG) b:line(-16 * k, -6 * k, -18.5 * k, -6.5 * k, LEG)
  b:wing({ 0, -5 * k }, { near[1] * k, near[2] * k }, 4.4 * k, WING)
  b:wing({ -2 * k, -5 * k }, { far[1] * k, far[2] * k }, 3.8 * k, FAR_WING)
  -- the lit lantern, only where it shows
  lantern(lit, LIT)
  local ref = Kit.cell(44, 36, 21, 20)
  lantern(ref, DARK)
  for i in pairs(lit.px) do if b.px[i] ~= ref.px[i] or i % 44 - 21 < 1 then lit.px[i] = nil end end
  return b, lit
end

function love.load()
  local beats = { { { 8, -18 }, { -1, -19 } }, { { 15, -14 }, { 7, -18 } }, { { 19, -7 }, { 15, -13 } }, { { 14, -15 }, { 5, -18 } } }
  local rows = { {}, {}, {}, {} }
  for i, t in ipairs(beats) do
    rows[1][i], rows[2][i] = firefly(1, t[1], t[2])
    rows[3][i], rows[4][i] = firefly(0.62, t[1], t[2])
  end
  Kit.write("sprites/hud/firefly.png", rows)
  love.event.quit()
end

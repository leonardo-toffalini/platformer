-- The fly's old look, no longer used by the game: tools/spriteGen draws it now. This writes only to concept/.
-- Generates the bog fly enemy. Run from the repository root:   love tools/flyGen
--
-- concept/mobs/before-after/old-fly.png  44x44 cells, 1 art pixel = 1 screen pixel; origin (22, 25): the body's middle
--   1-4 wing beat (up, half, down, half), 5 caught on the tongue (wings crumpled, legs curled),
--   6 wings swept back (its swoop), 7-9 settled with its feet 12 px below the origin: still, then rubbing its front
--   legs; 10 settled but wary, wings lifted
-- Everything faces right; the game mirrors it for facing left.
-- Wings are translucent and go in after the outline so they stay light and airy.
package.path = "tools/?.lua;" .. package.path
local Kit = require("bugKit")

local OUT = "#0c0a10"
local BODY = { "#17151f", "#211f2e", "#302e44", "#4a4a66", "#74759a" }
local BAND = { "#1f4a42", "#2f6a5c", "#4c9480", "#7cc8aa", "#b4f0d4" } -- iridescent abdomen
local HEAD = { "#17151f", "#242233", "#36344c", "#50506c" }
local EYE = { "#7a3410", "#b85c18", "#ec8e28", "#ffb84a", "#ffd888" }
local LEG, LEG_FAR, HAIR = "#5c5878", "#34314a", "#3c3a52"

local WING = { membrane = "#cfdcff", vein = "#8fa4dc", rim = "#b4c4f4" }
local FAR_WING = { membrane = "#9fb0e0", vein = "#7486bc", rim = "#8fa0d4", alpha = 0.28, rimAlpha = 0.6, veinAlpha = 0.4 }

-- curl: legs drawn in; stand: planted on a surface, "still" or its front legs rubbing, "rub1" or "rub2"
local function body(curl, stand)
  local b = Kit.cell(44, 44, 22, 25)
  -- abdomen: banded, tapering down to the tail
  b:ellipse(-7, 2.4, 8, 5, BODY, { rot = -0.22, color = function(lx, ly, nx, ny)
    if math.abs(ly) > 5 * (1 - math.max(0, -lx - 1) * 0.07) then return false end
    local s = (lx - ly * ly * 0.05 + 20) % 4
    if s < 2.2 then return Kit.tone(BAND, nx, ny) end
  end })
  -- head under the hump, with a short sucking mouth
  b:stroke({ { 9, 5 }, { 10.5, 8 } }, { 1.1, 0.8 }, HEAD)
  b:set(10, 9, LEG) b:set(11, 9, LEG) b:set(12, 9, LEG)
  b:ellipse(9, 2, 4.4, 4.4, HEAD, { seam = OUT })
  -- humped thorax with a pale stripe
  b:ellipse(1.5, -0.6, 6.2, 5.8, BODY, { seam = OUT, color = function(lx, ly)
    if math.abs(ly + 2.4 - lx * lx * 0.03) < 0.5 and math.abs(lx) < 4 then return BODY[5] end
  end })
  -- the big compound eye: facets in a checker, a dark rim and a glint
  b:ellipse(10, 1, 3.7, 4.2, EYE, { rot = -0.15, color = function(lx, ly, nx, ny)
    if (nx * nx + ny * ny) > 0.82 then return EYE[1] end
    if (math.floor(lx + 20.5) + math.floor(ly + 20.5)) % 2 == 0 then return Kit.tone(EYE, nx, ny, -0.3) end
  end })
  b:set(9, -1, "#fff4d0") b:set(10, -1, "#fff4d0") b:set(9, 0, "#fff4d0")
  b:outline(OUT, 1)
  -- thin legs, behind the body
  local function leg(x, kx, ky, fx, fy, c)
    b:line(x, 4, kx, ky, c, true) b:line(kx, ky, fx, fy, c, true)
    if not curl then b:set(fx + 1, fy, c) end
  end
  if curl then
    leg(-1, -3, 7, 1, 8, LEG) leg(2, 1, 8, 5, 8, LEG) leg(5, 6, 7, 8, 5, LEG)
  elseif stand then
    leg(0, -4, 5, -7, 12, LEG_FAR) leg(3, 3, 7, 2, 12, LEG_FAR)
    leg(-1, -7, 5, -10, 12, LEG) leg(2, 0, 7, -2, 12, LEG)
    if stand == "still" then leg(6, 10, 6, 11, 12, LEG_FAR) leg(5, 8, 7, 8, 12, LEG)
    else -- held out in front of the mouth, one sliding over the other
      local k = stand == "rub1" and 0 or 2
      leg(6, 12, 11, 17, 8 + k, LEG_FAR) leg(5, 11, 12, 17, 10 - k, LEG)
    end
  else -- dangling, two joints each
    leg(0, -4, 6, -5, 11, LEG_FAR) leg(3, 2, 8, 3, 12, LEG_FAR) leg(6, 9, 6, 10, 11, LEG_FAR)
    leg(-1, -6, 7, -8, 11, LEG) leg(2, -1, 8, -1, 13, LEG) leg(5, 6, 8, 7, 12, LEG)
  end
  -- bristles and feelers
  for _, h in ipairs({ { -3, -6, -4, -8 }, { 1, -7, 0, -9 }, { -13, 1, -15, 0 }, { -12, 6, -14, 7 } }) do
    b:line(h[1], h[2], h[3], h[4], HAIR)
  end
  b:line(12, -3, 14, -5, HAIR)
  return b
end

-- near and far wing from the hump to their tips
local function beat(near, far, w)
  local b = body()
  b:wing({ 0, -4 }, near, w, WING)
  b:wing({ 3, -4 }, far, w - 0.8, FAR_WING)
  return b
end

function love.load()
  local up = beat({ -11, -20 }, { -2, -22 }, 4.6)
  local half = beat({ -18, -11 }, { -11, -17 }, 4.2)
  local down = beat({ -20, -1 }, { -18, -6 }, 3.6)
  local half2 = beat({ -17, -13 }, { -9, -18 }, 3.6)
  local caught = body(true)
  caught:wing({ 0, -3 }, { -16, -3 }, 2.8, WING)
  caught:wing({ 1, -4 }, { -12, -9 }, 2.2, FAR_WING)
  local swept = body(true)
  swept:wing({ 0, -4 }, { -20, -7 }, 3, WING)
  swept:wing({ 2, -5 }, { -17, -11 }, 2.4, FAR_WING)
  local function settled(stand)
    local b = body(false, stand)
    b:wing({ 1, -5 }, { -17, -4 }, 3, WING)
    b:wing({ 3, -5 }, { -14, -8 }, 2.4, FAR_WING)
    return b
  end
  local wary = body(false, "still")
  wary:wing({ 0, -4 }, { -15, -15 }, 3.6, WING)
  wary:wing({ 3, -4 }, { -8, -19 }, 3, FAR_WING)
  Kit.write("concept/mobs/before-after/old-fly.png", { { up, half, down, half2, caught, swept, settled("still"), settled("rub1"), settled("rub2"), wary } })
  love.event.quit()
end

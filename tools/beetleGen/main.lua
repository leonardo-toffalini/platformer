-- The beetle's old look, no longer used by the game: tools/spriteGen draws it now. This writes only to concept/.
-- Generates the swamp beetle enemy. Run from the repository root:   love tools/beetleGen
--
-- concept/mobs/before-after/old-beetle.png  80x60 cells, 1 art pixel = 1 screen pixel; origin (40, 54): the middle
-- of the beetle, on the ground
--   1-8 crawl cycle, 9 dazed by a poke, 10-11 on its back, legs flailing (knocked out),
--   12 raising its wing cases, 13-14 behind them, scraping the ground, 15-18 charging behind them
-- Everything faces right; the game mirrors it for facing left.
-- The shell carries glowing spots so the beetle reads in the dark swamp.
package.path = "tools/?.lua;" .. package.path
local Kit = require("bugKit")

local OUT = "#0b0814"
local SHELL = { "#1a1533", "#251e45", "#33295c", "#473a7c", "#6352a4", "#8f7fd2" }
local PLATE = { "#1b1634", "#2b2350", "#3f3470", "#5a4b94", "#8473c0" } -- the neck shield
local HEAD = { "#1c1730", "#2c2446", "#42375f", "#5f5180" }
local LEG = { "#2a2342", "#43386a", "#5f5190", "#8375b4" }
local FAR = { "#151126", "#1d1834", "#272044", "#272044" }
local HORN = { "#5e3f24", "#936638", "#c49a62", "#ecd09a" }
local BELLY = { "#2c2446", "#3b3160", "#4f437a", "#695b98" }
local SPOT, SPOT_HOT, SPOT_EDGE = "#c9dc4a", "#fbffb0", "#6f8430"

local function newCell() return Kit.cell(80, 60, 40, 54) end

-- a jointed leg: thick thigh, thin shin, clawed foot
local function leg(b, hip, knee, foot, far)
  local ramp = far and FAR or LEG
  b:stroke({ hip, knee }, { 1.9, 1.5 }, ramp)
  b:stroke({ knee, foot }, { 1.3, 0.8 }, ramp)
  b:set(foot[1] + 1, foot[2], ramp[3]) b:set(foot[1] + 2, foot[2], ramp[2])
end

local function spot(b, x, y, r)
  x, y = math.floor(x + 0.5), math.floor(y + 0.5)
  for dy = -4, 4 do for dx = -4, 4 do
    local d = math.sqrt(dx * dx + dy * dy)
    if d <= r + 0.9 and b:get(x + dx, y + dy) then
      b:set(x + dx, y + dy, d > r and SPOT_EDGE or (d < r * 0.55 and SPOT_HOT or SPOT))
    end
  end end
end

--[[ the head and neck shield, at hx, hy: droop lowers the antenna, wave moves it, eye "open" or "dazed" ]]
local function head(b, hx, hy, wave, droop, dazed)
  -- antenna: elbowed, with a clubbed tip
  local ax, ay = hx + 2, hy - 4
  local mx, my = ax + 4, ay - 5 + droop * 5
  local tx, ty = mx + 6, my + 0.5 + wave + droop * 4
  b:line(ax, ay, mx, my, LEG[3]) b:line(mx, my, tx, ty, LEG[3])
  b:ellipse(tx, ty, 1.6, 1.3, HORN)
  -- mandibles: two hooked jaws
  b:stroke({ { hx + 4, hy + 2 }, { hx + 8, hy + 1.5 }, { hx + 10.4, hy - 1.4 } }, { 1.7, 1.2, 0.7 }, HORN)
  b:stroke({ { hx + 3.5, hy + 3.4 }, { hx + 7, hy + 4 }, { hx + 9.6, hy + 2 } }, { 1.4, 1.1, 0.6 }, HORN, -0.5)
  b:ellipse(hx, hy, 5.4, 4.6, HEAD, { seam = OUT })
  -- eye
  if dazed then
    for d = -1, 1 do b:set(hx + 2 + d, hy - 1 + d, "#ffd9a0") b:set(hx + 2 + d, hy - 1 - d, "#ffd9a0") end
  else
    b:ellipse(hx + 2, hy - 1, 2.1, 2.1, { "#b4521c", "#ff9a3a", "#ffb860" })
    b:set(hx + 1, hy - 2, "#fff0cc")
  end
end

-- bob raises the body; phase 0..1 through the crawl cycle
local function crawler(phase, o)
  o = o or {}
  local b = newCell()
  local turn = phase * 2 * math.pi
  local bob = o.dazed and -1.5 or 0.5 - 0.5 * math.cos(turn * 2)
  local cx, cy = -4, -8.5 - bob

  -- tripod gait: each near leg is half a cycle away from its far twin
  local function walk(hipX, rest, ph, far)
    local swing = math.cos(ph * 2 * math.pi) * 4.5
    local lift = math.max(0, math.sin(ph * 2 * math.pi)) * 3 -- swings forward in the air, pushes back on the ground
    swing = -swing
    if o.dazed then swing, lift = rest * 0.7, 0 end
    local fx, fy = hipX + rest + swing, -lift
    local kx, ky = hipX + rest * 0.7 + swing * 0.45, cy + 1.2 - lift * 0.4
    leg(b, { hipX, cy + 1 }, { kx, ky }, { fx, fy }, far)
  end
  for i, l in ipairs({ { -11, -4 }, { -2, 0.5 }, { 7, 4 } }) do walk(l[1] + 2, l[2], phase + i * 0.5 + 0.5, true) end
  -- belly
  b:ellipse(cx + 1, cy, 13.5, 3.2, BELLY, { bias = -0.3 })
  for i, l in ipairs({ { -12, -4 }, { -3, 0.5 }, { 6, 4 } }) do walk(l[1], l[2], phase + i * 0.5, false) end

  local nod = o.dazed and 2 or math.sin(turn) * 0.5
  head(b, 15, cy - 1.5 + nod, math.sin(turn) * 1.2, o.dazed and 1 or 0, o.dazed)

  -- neck shield between the head and the shell
  b:ellipse(9, cy - 2, 5.6, 7, PLATE, { seam = OUT, color = function(_, ly)
    if ly > 4 then return false end
    if ly > 2.9 then return PLATE[1] end
  end })
  -- wing case: a dome cut flat underneath, ridged along its length, with a pale lip
  b:ellipse(cx, cy + 0.5, 15.4, 14, SHELL, { seam = OUT, color = function(lx, ly, nx, ny)
    if ly > 1 then return false end
    if ly > -0.6 then return SHELL[4] end
    if ly > -1.8 then return SHELL[1] end
    -- grooves that follow the dome from the front to the tail
    local u = ly / math.sqrt(math.max(0.02, 1 - (lx / 15.4) ^ 2))
    for _, g in ipairs({ -4.6, -8.6, -11.8 }) do
      if math.abs(u - g) < 0.5 and math.abs(lx) < 13 then return Kit.tone(SHELL, nx, ny, -0.55) end
    end
  end })
  -- glossy highlight
  for i = 0, 5 do b:set(cx - 8 + i, cy - 9.6 - i * 0.45, "#cabffa") end
  b:set(cx - 9, cy - 8, "#b3a6ec") b:set(cx - 0.5, cy - 12, "#b3a6ec")
  spot(b, cx - 8, cy - 5, 1.5) spot(b, cx, cy - 8, 2.3) spot(b, cx + 8, cy - 5, 1.5)
  b:outline(OUT, 2)
  return b
end

-- knocked onto its back: shell down, legs flailing up; kick -1 or 1
local function flipped(kick)
  local b = newCell()
  local cx, cy = -3, -17
  b:ellipse(cx + 18, cy + 2, 5, 4.4, HEAD)
  b:stroke({ { cx + 21, cy }, { cx + 25, cy - 1 }, { cx + 26.5, cy + 2 } }, { 1.6, 1.1, 0.6 }, HORN)
  for d = -1, 1 do b:set(cx + 20 + d, cy + 3 + d, "#ffd9a0") b:set(cx + 20 + d, cy + 3 - d, "#ffd9a0") end
  b:ellipse(cx + 12, cy + 1.5, 5.4, 6, PLATE, { seam = OUT, color = function(_, ly) if ly < -3 then return false end end })
  b:ellipse(cx, cy, 15.4, 11.5, SHELL, { seam = OUT, bias = 0.15, color = function(lx, ly)
    if ly < -1 then return false end
    if ly < 0.6 then return SHELL[4] end
  end })
  -- the segmented belly
  b:ellipse(cx, cy, 13.6, 3.6, BELLY, { color = function(lx) if (lx + 40) % 5 < 1 then return BELLY[1] end end })
  for i, l in ipairs({ { -11, -5, -3 }, { -2, -2, 3 }, { 6, 4, 4 } }) do
    local k = kick * ((i % 2 == 0) and -1 or 1)
    b:stroke({ { l[1], cy }, { l[1] + l[2] + k, cy - 7 } }, { 1.6, 1.2 }, LEG)
    b:stroke({ { l[1] + l[2] + k, cy - 7 }, { l[1] + l[2] + l[3] + 2.5 * k, cy - 13 + k } }, { 1.1, 0.7 }, LEG)
  end
  spot(b, cx - 7, cy + 5, 1.5) spot(b, cx + 1, cy + 7, 1.5) spot(b, cx + 8, cy + 5, 1.5)
  b:outline(OUT, 2)
  return b
end

-- shielding: head tilted down and tucked in, the wing cases swung up in front of it (tilt, radians), the flight wings
-- folded on the bare back behind them. phase: 0..1 through a running stride; rake: a front leg lifted to scrape
local function shield(tilt, o)
  o = o or {}
  local b = newCell()
  local cx, cy = -4, -6.5 - (o.phase and 0.5 - 0.5 * math.cos(o.phase * 4 * math.pi) or 0)
  -- legs braced wide, claws dug in; running, they swing as in the crawl; rake: the near front leg lifted to scrape
  local function brace(hipX, out, ph, far, rake)
    local swing, lift = 0, 0
    if o.phase then swing, lift = -math.cos(ph * 2 * math.pi) * 5, math.max(0, math.sin(ph * 2 * math.pi)) * 3 end
    if rake then swing, lift = 5, 3.5 end
    leg(b, { hipX, cy + 1 }, { hipX + out * 0.5 + swing * 0.45, cy - 2.5 - lift * 0.4 }, { hipX + out * 1.4 + swing, -lift }, far)
  end
  for i, l in ipairs({ { -7, -9 }, { 2, 1 }, { 11, 7 } }) do brace(l[1], l[2], (o.phase or 0) + i * 0.5 + 0.5, true) end
  b:ellipse(cx + 1, cy, 13.5, 3.2, BELLY, { bias = -0.3 })
  -- the head, tilted down and drawn in under the neck shield, jaws to the ground
  local hx, hy = 14, cy + 0.5
  b:stroke({ { hx + 3, hy + 2 }, { hx + 5.5, hy + 4 }, { hx + 6, hy + 5 } }, { 1.7, 1.2, 0.7 }, HORN)
  b:stroke({ { hx + 1.5, hy + 3 }, { hx + 3.5, hy + 4.6 }, { hx + 3.6, hy + 5 } }, { 1.4, 1.1, 0.6 }, HORN, -0.5)
  b:ellipse(hx, hy, 5.4, 4.6, HEAD, { seam = OUT, rot = 0.7 })
  b:ellipse(hx + 2.4, hy + 1.6, 1.9, 1.9, { "#b4521c", "#ff9a3a", "#ffb860" }) b:set(hx + 2, hy + 1, "#fff0cc")
  -- the neck shield, tipped forward over the head like a visor
  b:ellipse(10, cy - 2.5, 5.8, 7.2, PLATE, { seam = OUT, rot = 0.55, color = function(_, ly)
    if ly > 4 then return false end
    if ly > 2.9 then return PLATE[1] end
  end })
  for i, l in ipairs({ { -10, -9 }, { -1, 1 }, { 8, 7 } }) do brace(l[1], l[2], (o.phase or 0) + i * 0.5, false, o.rake and i == 3) end
  -- the soft back the wing cases usually cover: a ribbed abdomen with the folded flight wings on it
  b:ellipse(cx - 1, cy - 1, 13.5, 6.5, BELLY, { seam = OUT, color = function(lx, ly, nx, ny)
    if ly > 1.5 then return false end
    if (lx + 40) % 4.5 < 1 then return BELLY[1] end
  end })
  -- the flight wings, folded along the back as in a beetle about to take off: milky, see-through membrane (darker
  -- where the body shows through it), a stiff dark vein along the leading edge, a few branching veins, creased where
  -- the tip is folded, the tip reaching past the end of the abdomen. The far wing is a step dimmer
  local WING = { "#5d5a7c", "#9a9cb8", "#c4c8da", "#dfe3ee", "#f3f5fa" }
  local VEIN = "#3a3352"
  local function foldedWing(dx, dy, dim)
    local x0, y0 = cx + 11 + dx, cy - 6 + dy -- the root, under the hinge of the wing case
    local tipX, tipY = cx - 19 + dx, cy - 6.5 + dy
    local function c(k) return WING[math.max(1, k - dim)] end
    -- the membrane: a long leaf, its upper (leading) edge nearly straight, its lower edge bellied
    b:ellipse((x0 + tipX) / 2, y0 + 0.6, (x0 - tipX) / 2, 2.8, WING, { seam = OUT, color = function(lx, ly)
      if ly < -2.0 then return false end
      if lx < -5 and ly > 2.8 - (-5 - lx) * 0.42 then return false end -- the lower edge sweeps up to a point
      local over = lx > -13 -- over the body, which shows through
      if ly < 0 then return over and c(4) or c(5) end
      return over and c(3) or c(4)
    end })
    b:line(x0, y0 - 1.4, tipX + 2, tipY - 0.6, VEIN) -- the stiff leading edge
    if dim == 0 then
      b:line(x0 - 2, y0, x0 - 16, y0 + 1, VEIN) b:line(x0 - 16, y0 + 1, x0 - 21, y0 + 2.6, VEIN) -- a vein, branching
      b:line(x0 - 16, y0 + 1, x0 - 20, y0 - 0.5, VEIN)
      b:line(tipX + 7, y0 - 1, tipX + 5, y0 + 2.5, c(2)) -- the fold at the tip
    end
  end
  foldedWing(-3, -2.4, 1)
  foldedWing(0, 0.4, 0)
  -- the wing cases, swung up from their hinge behind the neck until they stand before the head, dome forward
  local px, py = cx + 13, cy - 1
  local ca, sa = math.cos(tilt), math.sin(tilt)
  local function turn(x, y) local dx, dy = x - px, y - py return px + dx * ca - dy * sa + (o.shift or 4), py + dx * sa + dy * ca end
  local ex, ey = turn(cx, cy + 0.5)
  b:ellipse(ex, ey, 15.4, 14, SHELL, { seam = OUT, rot = tilt, color = function(lx, ly, nx, ny)
    if ly > 1 then return false end
    if ly > -0.6 then return SHELL[4] end
    if ly > -1.8 then return SHELL[1] end
    local u = ly / math.sqrt(math.max(0.02, 1 - (lx / 15.4) ^ 2))
    for _, g in ipairs({ -4.6, -8.6, -11.8 }) do
      if math.abs(u - g) < 0.5 and math.abs(lx) < 13 then return Kit.tone(SHELL, nx, ny, -0.55) end
    end
  end })
  local sx, sy = turn(cx - 8, cy - 5) spot(b, sx, sy, 1.5)
  sx, sy = turn(cx, cy - 8) spot(b, sx, sy, 2.3)
  sx, sy = turn(cx + 8, cy - 5) spot(b, sx, sy, 1.5)
  b:outline(OUT, 2)
  return b
end

function love.load()
  local row = {}
  for i = 0, 7 do row[i + 1] = crawler(i / 8) end
  row[9] = crawler(0.2, { dazed = true })
  row[10], row[11] = flipped(1), flipped(-1)
  row[12] = shield(0.6)
  row[13], row[14] = shield(1.0), shield(1.0, { rake = true })
  for i = 0, 3 do row[15 + i] = shield(1.0, { phase = i / 4 }) end
  Kit.write("concept/mobs/before-after/old-beetle.png", { row })
  love.event.quit()
end

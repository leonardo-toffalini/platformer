-- Hush's sheet, from the drawings the concept art uses (tools/cradlewoodGen/creatures.lua): a stand-in until she is
-- drawn in tools/spriteGen like the others. Run from the repository root: love tools/hushGen
--
-- sprites/cradlewood/hush.png   420x440 cells. Rows: with 3, 2 and 1 layers of her bag, and without it.
--   in the bag, origin (190, 110), her neck: hushing, reaching, spent, rocking a cradle (3 layers only)
--   without it, origin (170, 220): crawling, clinging, holding the last cradle
package.path = "tools/?.lua;tools/cradlewoodGen/?.lua;" .. package.path
local Kit, H = require("bugKit"), require("creatures")
local sin, max, pi = math.sin, math.max, math.pi

local function bare(o) -- into a cell as large as the others
  local b = H.bare(o)
  local c = Kit.cell(420, 440, 170, 220)
  for k, s in pairs(b.px) do
    local i = math.floor(k / b.w) * 420 + k % b.w
    c.px[i], c.a[i] = s, b.a[k]
  end
  return c
end

function love.load(args)
  local rows = {}
  for layers = 3, 1, -1 do
    rows[#rows + 1] = { H.hush({ pose = "shh", layers = layers }), H.hush({ pose = "reach", layers = layers }), H.hush({ pose = "spent", layers = layers, bend = 10 }) }
  end
  rows[1][4] = H.hush({ pose = "rock" })
  rows[4] = {
    bare({ side = 1, headRot = 0.05, hx = 16, hy = -12,
      body = function(t) return -120 + t * 190, 20 - 26 * max(0, sin((t - 0.12) * 4.4)) - max(0, t - 0.75) * 60 end,
      near = { { { 60, 4 }, { 74, 22 }, { 88, 34 } }, { { 40, 10 }, { 52, 26 }, { 64, 36 } }, { { 72, -8 }, { 104, 4 }, { 120, 22 } } } }),
    bare({ side = -1, headRot = -0.5, hx = 12, hy = -14,
      body = function(t) return -2 + 20 * sin(t * 3.4) + max(0, t - 0.6) * 30, 96 - t * 150 end,
      far = { { { 14, -44 }, { -10, -84 }, { -40, -96 }, curl = -1.4 } },
      near = { { { 10, -30 }, { -14, -48 }, { -38, -40 }, curl = 1.6 }, { { 16, -42 }, { 52, -30 }, { 74, -58 }, curl = -0.6 } } }),
    bare({ side = -1, headRot = 0.42, hx = 10, hy = 2,
      body = function(t) return -92 + 24 * sin(t * 2.2) + t * 68, 92 - t * 128 + sin(t * pi) * -14 end,
      far = { { { -24, -22 }, { -78, -66 }, { -128, -92 }, curl = -1.6 } },
      near = { { { -14, -12 }, { 34, 14 }, { 82, -12 }, curl = -0.4 }, { { -24, 4 }, { 24, 46 }, { 76, 34 }, curl = -0.3 } } }),
  }
  Kit.write(args[1] or "sprites/cradlewood/hush.png", rows)
  love.event.quit()
end

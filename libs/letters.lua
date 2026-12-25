-- Words over the picture, in the alphabet of the signs (libs/carving.lua): the title, the names of places, what a light teaches, the
-- death screen. Pale letters with a dark edge, so that they can be read over anything.
local Carving = require("libs.carving")

local Letters = {}

local made = {} -- by the words: { image, w (art pixels), dots }

-- the words as a picture. bare: every i has lost its dot (the title puts a light there); dots says where they were
local function make(text, bare)
  local w, points, dots = Carving.widthOf(text), {}, {}
  local x = 0
  for ch in text:gmatch(".") do
    if ch == " " then x = x + 4 else
      local g = Carving.GLYPHS[ch]
      for j = 2, #g do for q = 1, #g[j] do if g[j]:sub(q, q) == "#" then
        if bare and ch == "i" and j == 2 then dots[#dots + 1] = { x + 1.5, 1.5 } else points[#points + 1] = { x + q, g[1] + j - 1 } end
      end end end
      x = x + #g[2] + 1
    end
  end
  local img, px = Carving.blank(w + 2, 12)
  for _, p in ipairs(points) do for dx = -1, 1 do for dy = -1, 1 do px(p[1] + dx, p[2] + dy, { 0, 0, 0 }, 0.7) end end end
  for _, p in ipairs(points) do px(p[1], p[2], { 1, 1, 1 }) end
  return { image = Carving.finish(img), w = w + 2, dots = dots }
end

-- what the alphabet has of the words
local function clean(text) return (text:lower():gsub(".", function(ch) return (ch == " " or Carving.GLYPHS[ch]) and ch or "" end)) end

-- cx: their middle; y: the top; s: screen pixels per art pixel; color, a: which and how visible.
-- Returns the left edge and what make says of them
function Letters.draw(text, cx, y, s, color, a, bare)
  local key = text .. (bare and "\n" or "")
  made[key] = made[key] or make(clean(text), bare)
  local m = made[key]
  local x = math.floor(cx - m.w * s / 2)
  love.graphics.setColor(color[1], color[2], color[3], a)
  love.graphics.draw(m.image, x, math.floor(y), 0, s, s)
  love.graphics.setColor(1, 1, 1)
  return x, m
end

return Letters

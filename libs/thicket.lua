-- What lies between the eye and the solid wood of the first level, so that nobody looks at the plain inside of a wall: great leaves, fern
-- fronds, curled ferns, roots, husks and ivy (tools/spriteGen/thicket.js), over each other in three layers. The nearer one is, the larger, the
-- darker and the further from the edge of the wood it stays, so that a wall goes from its lit edge through leaves that can still be made out
-- to black ones out of focus. All of it points at the open, and none of it ever covers any of that. A dim glow deep in the wood sets the
-- layers off from one another. Laid along with the moss (libs/moss.lua), one SpriteBatch for each layer of a pane.
local Air = require("libs.air")

local Thicket = {}

local CELL, COLS, ROWS = 32, 30, 20
-- lag, up: as in libs/moss.lua. c: its color over the pieces' own. every: pixels from one to the next along an edge. fill: the same deep in the wood. from, to: how far its
-- tips stay from the edge. size: the largest and the smallest. blur: how far out of focus
local LAYERS = {
  deep = { lag = -0.05, up = -0.01, bright = 3.8, c = { 0.36, 0.42, 0.43 }, every = 58, fill = 84, from = 12, to = 44, size = { 0.78, 0.4 }, blur = 0.7 },
  mid = { lag = -0.15, up = -0.02, bright = 4, c = { 0.14, 0.18, 0.2 }, every = 84, fill = 170, from = 46, to = 92, size = { 1.05, 0.55 }, blur = 1.3 },
  close = { lag = -0.36, up = -0.03, bright = 1, c = { 0.05, 0.075, 0.085 }, every = 180, fill = 340, from = 84, to = 140, size = { 1.5, 0.8 }, blur = 3 },
}
local ORDER = { "deep", "mid", "close" }
for _, l in pairs(LAYERS) do Air.depth(l) end
-- first: its frame. many: its variants. half: how far it reaches to the sides, high: from its foot to its tips
local KINDS = {
  fan = { first = 0, many = 3, half = 122, high = 186 }, frond = { first = 3, many = 2, half = 126, high = 200 }, crook = { first = 5, many = 3, half = 92, high = 212 },
  roots = { first = 8, many = 2, half = 122, high = 212 }, mound = { first = 10, many = 2, half = 120, high = 170 }, husk = { first = 12, many = 1, half = 112, high = 146 },
  shelves = { first = 13, many = 1, half = 90, high = 194 }, ivy = { first = 14, many = 3, half = 122, high = 216, hangs = true }, tendrils = { first = 17, many = 1, half = 114, high = 212, hangs = true },
}
for name, k in pairs(KINDS) do k.name = name end
-- what grows toward the open above it, beside it and below it; one named twice comes twice as often
local WOOD = {
  up = { "fan", "frond", "crook", "mound", "fan", "frond", "roots", "crook", "husk", "shelves" }, side = { "fan", "frond", "roots", "crook", "mound" },
  down = { "ivy", "ivy", "tendrils", "ivy" }, tint = { 1, 1, 1 },
}
local OF = { canopy = WOOD, boughs = WOOD, trunk = {
  up = { "shelves", "roots", "crook", "husk", "roots", "frond" }, side = { "roots", "crook", "roots", "fan" }, down = { "tendrils", "tendrils", "ivy" }, tint = { 0.86, 0.9, 1.06 },
} }

local floor, max, min = math.floor, math.max, math.min
local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - floor(v)
end

-- where every piece goes: lists by layer of { frame, x, y, turned by, scale, flipped, r, g, b, and what it covers wherever it slides: x0, x1, y0, y1 },
-- the last ones on top, in glow { x, y, size }, and in light where the clearings are. The rest as for Moss.plan
function Thicket.plan(p, at, hidden, shown, rest)
  local of, out = OF[p.look], { light = {}, glow = {}, deep = {}, mid = {}, close = {} }
  if not of then return out end
  rest = rest or function() end
  local X, Y = p.gx * COLS * CELL, p.gy * ROWS * CELL
  -- how many wood cells there are in the rectangle from the first one looked at, so that any box is four look-ups
  local C0, C1, R0, R1 = -14, COLS + 13, -10, ROWS + 9
  local sum = { [R0 - 1] = {} }
  for c = C0 - 1, C1 do sum[R0 - 1][c] = 0 end
  for r = R0, R1 do
    rest()
    sum[r] = { [C0 - 1] = 0 }
    local row = 0
    for c = C0, C1 do
      if at(c, r) == "#" and not (hidden and hidden(c, r)) then row = row + 1 end
      sum[r][c] = sum[r - 1][c] + row
    end
  end
  local function wood(c, r) return sum[r][c] - sum[r - 1][c] - sum[r][c - 1] + sum[r - 1][c - 1] == 1 end
  local function buried(x0, x1, y0, y1)
    local c0, c1, r0, r1 = floor(x0 / CELL), floor(x1 / CELL), floor(y0 / CELL), floor(y1 / CELL)
    if c0 < C0 or c1 > C1 or r0 < R0 or r1 > R1 then return false end
    return sum[r1][c1] - sum[r0 - 1][c1] - sum[r1][c0 - 1] + sum[r0 - 1][c0 - 1] == (c1 - c0 + 1) * (r1 - r0 + 1)
  end
  local function clear(x0, x1, y0, y1)
    if shown then for y = y0, y1, 20 do for x = x0, x1, 20 do if shown(x + X, y + Y) then return false end end end end
    return true
  end
  -- one whose tips are at x, y and point toward dx, dy. It is made smaller until it fits
  local function put(name, x, y, dx, dy, seed, dim)
    local l = LAYERS[name]
    local kinds = dx ~= 0 and of.side or dy < 0 and of.up or of.down
    local h = hash(x + X, y + Y, seed)
    for try = 0, 1 do
      local k = KINDS[kinds[1 + floor((h * 31 + try * 0.37) % 1 * #kinds)]]
      for step = 0, 4 do
        local s = l.size[1] + (l.size[2] - l.size[1]) * step / 4
        local wide, long = k.half * s, k.high * s
        local x0, x1 = min(x, x - dx * long), max(x, x - dx * long)
        local y0, y1 = min(y, y - dy * long), max(y, y - dy * long)
        if dx ~= 0 then y0, y1 = y - wide, y + wide else x0, x1 = x - wide, x + wide end
        x0, x1, y0, y1 = x0 - l.drift, x1 + l.drift, y0 - l.rise, y1 + l.rise
        if buried(x0, x1, y0, y1) and clear(x0, x1, y0, y1) then
          -- what hangs has its hold where others have their foot, and points down as it is
          local turn = dx ~= 0 and dx * math.pi / 2 or (dy > 0 and not k.hangs) and math.pi or 0
          local v = (dim or 1) * (0.8 + 0.4 * (h * 13 % 1))
          out[name][#out[name] + 1] = { k.first + floor(h * 7 % 1 * k.many), x - dx * long, y - dy * long, turn, s, h * 5 % 1 > 0.5,
            l.c[1] * v * of.tint[1], l.c[2] * v * of.tint[2], l.c[3] * v * of.tint[3], x0, x1, y0, y1 }
          return true
        end
      end
    end
  end

  -- clearings deep in the wood, where a dim light falls on the furthest leaves, and the nearer ones stand round it as a dark frame
  local spots = {}
  for a = 0, 7 do for b = 0, 4 do spots[#spots + 1] = { (a + hash(a + X, b + Y, 545)) * 120, (b + hash(a + X, b + Y, 546)) * 128, hash(a + X, b + Y, 547) } end end
  table.sort(spots, function(a, b) return a[3] < b[3] end)
  local function near(x, y, far)
    for _, q in ipairs(out.light) do if (q[1] - x) ^ 2 + (1.3 * (q[2] - y)) ^ 2 < far * far then return true end end
    return false
  end
  for _, q in ipairs(spots) do
    rest()
    if buried(q[1] - 110, q[1] + 110, q[2] - 84, q[2] + 84) and not near(q[1], q[2], 330) then out.light[#out.light + 1] = q end
  end

  for i, name in ipairs(ORDER) do
    local l = LAYERS[name]
    -- deep in the wood, where no edge is near: over all of it, so that there is no hole. These lie under those along the edges
    local step = l.fill
    for a = 0, floor(COLS * CELL / step) do for b = 0, floor(ROWS * CELL / step) do
      rest()
      local x, y = (a + hash(a + X, b + Y, i)) * step, (b + hash(a + X, b + Y, i + 3)) * step
      local c, r = floor(x / CELL), floor(y / CELL)
      if c < COLS and r < ROWS and wood(c, r) and buried(x - 90, x + 90, y - 70, y + 70) and (name == "deep" or not near(x, y, name == "mid" and 130 or 260)) then
        put(name, x, y - 60, 0, -1, 500 + i, name == "close" and 1 or 1.7)
      end
    end end
    -- along the edges, pointing out
    for _, way in ipairs({ { 0, 1 }, { 1, 0 }, { -1, 0 }, { 0, -1 } }) do
      local dx, dy = way[1], way[2]
      for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
        if wood(c, r) and not wood(c + dx, r + dy) then
          rest()
          local world = dx ~= 0 and r * CELL + Y or c * CELL + X
          local n = floor(world / l.every)
          local spot = (n + hash(n, (dx ~= 0 and c + X / CELL or r + Y / CELL), 510 + i)) * l.every -- where along the edge the one of this stretch is
          if spot >= world and spot < world + CELL then
            local deep = l.from + (l.to - l.from) * hash(n, c + r, 520 + i)
            local x = dx ~= 0 and (dx > 0 and (c + 1) * CELL or c * CELL) - dx * deep or spot - X
            local y = dy ~= 0 and (dy > 0 and (r + 1) * CELL or r * CELL) - dy * deep or spot - Y
            put(name, x, y, dx, dy, 530 + i)
          end
        end
      end end
    end
  end
  for a = 0, 9 do for b = 0, 6 do -- the glow
    rest()
    local x, y = (a + hash(a + X, b + Y, 541)) * 96, (b + hash(a + X, b + Y, 542)) * 92
    if buried(x - 60, x + 60, y - 50, y + 50) and hash(a + X, b + Y, 543) < 0.75 then out.glow[#out.glow + 1] = { x, y, 3 + 2 * hash(a + X, b + Y, 544) } end
  end end
  return out
end

local SIZE, FOOT, HOLD, WIDE = 256, 232, 16, 6
local GLOW = 0.3 -- how strong the glow is
-- their feet, and what the ivy hangs from, fade away, or every piece would end in a straight cut
local FADE = ([[
  vec2 cell = floor(p / %d.0);
  float y = p.y - cell.y * %d.0;
  return cell.y * %d.0 + cell.x >= %d.0 ? smoothstep(%d.0, %d.0, y) : 1.0 - smoothstep(%d.0, %d.0, y);]]):format(SIZE, SIZE, WIDE, KINDS.ivy.first, HOLD, HOLD + 60, FOOT - 64, FOOT)
local sheets, quads
local function load()
  sheets, quads = {}, {}
  for name, l in pairs(LAYERS) do sheets[name] = Air.soften("sprites/places/thicket.png", l.blur, FADE) end
  local w, h = sheets.deep:getDimensions()
  for i = 0, w / SIZE * h / SIZE - 1 do quads[i] = love.graphics.newQuad(i % WIDE * SIZE, floor(i / WIDE) * SIZE, SIZE, SIZE, w, h) end
end

-- adds its batches to those of a pane
function Thicket.lay(batches, plan, look, rest)
  batches["thicket light"] = plan.light
  if not sheets then load() end
  for name, list in pairs(plan) do if #list > 0 and name ~= "light" then
    rest(true)
    local b = love.graphics.newSpriteBatch(name == "glow" and Air.puff() or sheets[name], #list, "static")
    for _, v in ipairs(list) do
      rest()
      if name == "glow" then
        local c = Air.FOG[look]
        b:setColor(c[1], c[2], c[3], GLOW)
        b:add(v[1], v[2], 0, v[3], v[3] * 0.8, 32, 32)
      else
        local x, y = Air.put(LAYERS[name], v[2], v[3])
        b:setColor(v[7], v[8], v[9])
        b:add(quads[v[1]], floor(x + 0.5), floor(y + 0.5), v[4], v[6] and -v[5] or v[5], v[5], SIZE / 2, v[1] >= KINDS.ivy.first and HOLD or FOOT)
      end
    end
    batches["thicket " .. name] = b
  end end
end

-- p: the pane. ex, ey: how far the eye is from where the pane fills the view
function Thicket.draw(p, name, ex, ey)
  local b, l = p.moss.batches and p.moss.batches["thicket " .. name], LAYERS[name]
  if not b then return end
  local k = l and l.bright or 1
  love.graphics.setColor(k, k, k)
  if l then love.graphics.draw(b, Air.move(l, ex, ey)) else love.graphics.draw(b) end
  love.graphics.setColor(1, 1, 1)
end

-- adds the light of a pane's clearings. add(light): with its place in the pane
function Thicket.lights(p, add)
  local c = Air.FOG[p.look]
  for _, q in ipairs(p.moss.batches and p.moss.batches["thicket light"] or {}) do
    local k = Thicket.LIGHT * (0.75 + 0.5 * (q[3] * 17 % 1))
    add({ x = q[1], y = q[2], radius = 210, color = { c[1] * k, c[2] * k, c[3] * k } })
  end
end

Thicket.LIGHT = 0.75 -- how strong it is: the wood has to stay darker than the open, or it looks like a way through
Thicket.LAYERS, Thicket.KINDS, Thicket.ORDER = LAYERS, KINDS, ORDER
return Thicket

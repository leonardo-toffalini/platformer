-- What lies between the eye and the solid wood of the first level, so that nobody looks at the plain inside of a wall. Three layers, one
-- before the other, each the shape of the wall itself, only further in: a dark mass, roots that run along its edge, and plants that grow out
-- from behind them toward the open, one kind to a stretch. The nearer a layer is, the larger, the darker and the further from the open it
-- stays, so that a wall is a row of frames, one inside the other, from its lit edge to black. In thick wood the frames close round a clearing
-- with a few plants in a dim light, set together. None of it ever covers any of the open. The plants: tools/spriteGen/thicket.js; the roots:
-- tools/spriteGen/moss.js. Laid along with the moss (libs/moss.lua).
local Air = require("libs.air")

local Thicket = {}

local CELL, COLS, ROWS = 32, 30, 20
local HALF = CELL / 2
-- lag, up: as in libs/moss.lua. edge: how far in from the open the layer begins. mass: its color. c: the color over its plants', roots: over its
-- roots'. every: pixels from one plant to the next. size: of its plants, the largest and the smallest. thick: of its roots, in pixels. blur: how far out of focus
local LAYERS = {
  deep = { lag = -0.05, up = -0.01, bright = 6, edge = 44, mass = { 0.035, 0.075, 0.074 }, c = { 0.42, 0.5, 0.5 }, roots = { 0.3, 0.33, 0.33 }, every = 34, size = { 0.52, 0.26 }, thick = 6, blur = 0.7 },
  mid = { lag = -0.15, up = -0.02, bright = 6, edge = 104, mass = { 0.018, 0.04, 0.043 }, c = { 0.24, 0.32, 0.33 }, roots = { 0.2, 0.23, 0.24 }, every = 56, size = { 0.86, 0.4 }, thick = 10, blur = 1.2 },
  close = { lag = -0.3, up = -0.03, bright = 2, edge = 190, mass = { 0.006, 0.013, 0.015 }, c = { 0.035, 0.05, 0.058 }, roots = { 0.03, 0.04, 0.045 }, every = 92, size = { 1.3, 0.6 }, thick = 16, blur = 2.6 },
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
-- no shelves in a clearing: they look like something to stand on. What a stretch can be of: grown on what lies below the open, beside it and over it. middle: what stands in a clearing, beside: to both sides of that
local WOOD = {
  up = { "fan", "frond", "mound" }, side = { "frond", "fan" }, down = { "ivy", "ivy", "tendrils" }, middle = { "crook", "husk", "crook" }, beside = { "frond", "fan" }, tint = { 1, 1, 1 },
}
local OF = { canopy = WOOD, boughs = WOOD, trunk = {
  up = { "roots", "frond", "crook" }, side = { "roots", "frond" }, down = { "tendrils", "tendrils", "ivy" }, middle = { "crook", "roots", "husk" }, beside = { "crook", "frond" }, tint = { 0.86, 0.9, 1.06 },
} }
local STRETCH = 380 -- pixels, about

local floor, max, min = math.floor, math.max, math.min
local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - floor(v)
end

-- the lines along which a field has the value v, each a list of { x, y } in pixels, evened out. field: its values at the corners of the half
-- cells by [row][column], from c0, r0 to c1, r1
local function contours(field, v, c0, c1, r0, r1, rest)
  local starts, count = {}, 0
  local function key(c, r, down) return (r * 512 + c) * 2 + (down and 1 or 0) end -- an edge between two corners
  local points, links = {}, {}
  local function cross(c, r, down)
    local k = key(c - c0, r - r0, down)
    if not points[k] then
      local a, b = field[r][c], down and field[r + 1][c] or not down and field[r][c + 1]
      local t = (v - a) / (b - a)
      points[k], links[k] = { (c + (down and 0 or t)) * HALF, (r + (down and t or 0)) * HALF }, {}
      starts[#starts + 1] = k
    end
    return k
  end
  local function join(a, b) links[a][#links[a] + 1] = b links[b][#links[b] + 1] = a count = count + 1 end
  for r = r0, r1 - 1 do
    rest()
    local above, below = field[r], field[r + 1]
    local b, e = above[c0] > v, below[c0] > v
    for c = c0, c1 - 1 do
      local a, d = b, e
      b, e = above[c + 1] > v, below[c + 1] > v
      if not (a == b and b == d and d == e) then
        local cut = {}
        if a ~= b then cut[#cut + 1] = cross(c, r) end
        if b ~= e then cut[#cut + 1] = cross(c + 1, r, true) end
        if d ~= e then cut[#cut + 1] = cross(c, r + 1) end
        if a ~= d then cut[#cut + 1] = cross(c, r, true) end
        if #cut == 2 then join(cut[1], cut[2]) elseif #cut == 4 then join(cut[1], cut[2]) join(cut[3], cut[4]) end
      end
    end
  end
  local lines, seen = {}, {}
  local function walk(k)
    local line, from = {}, nil
    while k and not seen[k] do
      seen[k] = true
      line[#line + 1] = points[k]
      local on
      for _, q in ipairs(links[k]) do if q ~= from and not seen[q] then on = q end end
      from, k = k, on
    end
    return line, from
  end
  for _, only in ipairs({ true, false }) do for _, k in ipairs(starts) do -- the open ones from their ends, then those that close
    if not seen[k] and (not only or #links[k] == 1) then
      local line, last = walk(k)
      local closed = false
      if not only then for _, q in ipairs(links[last]) do closed = closed or q == k end end
      if #line > 5 then
        for _ = 1, 5 do
          rest()
          local even, n = {}, #line
          for i = 1, n do
            local a, b, d = line[i - 1] or closed and line[n] or line[i], line[i], line[i + 1] or closed and line[1] or line[i]
            even[i] = { (a[1] + 2 * b[1] + d[1]) / 4, (a[2] + 2 * b[2] + d[2]) / 4 }
          end
          line = even
        end
        if closed then line[#line + 1] = line[1] end
        lines[#lines + 1] = line
      end
    end
  end end
  return lines
end

-- what a pane has, by layer: { plants, roots, field }. plants: { frame, x, y, turned by, scale, flipped, r, g, b, and for the tests half its width, its
-- height }; roots: { x, y, how thick, how light }; field: how far into the layer a corner of the half cells is, by [row][column]. And in light the
-- clearings, { x, y, how large }. The rest as for Moss.plan
function Thicket.plan(p, at, hidden, shown, rest)
  local of, out = OF[p.look], { light = {} }
  for _, name in ipairs(ORDER) do out[name] = { plants = {}, roots = {} } end
  if not of then return out end
  rest = rest or function() end
  local X, Y = p.gx * COLS * CELL, p.gy * ROWS * CELL
  local PAD = 26 -- half cells looked at past the edges of the pane
  local depth = Air.depths(function(c, r) return at(c, r) == "#" and not (hidden and hidden(c, r)) end, rest, PAD)
  if shown then -- what has to stay in sight is as good as open
    for r = -PAD, 2 * ROWS + PAD do rest() for c = -PAD, 2 * COLS + PAD do
      if depth[r][c] > 0 and shown(c * HALF + X, r * HALF + Y) then
        for y = max(-PAD, r - 6), min(2 * ROWS + PAD, r + 6) do for x = max(-PAD, c - 6), min(2 * COLS + PAD, c + 6) do
          depth[y][x] = min(depth[y][x], HALF * math.sqrt((x - c) ^ 2 + (y - r) ^ 2))
        end end
      end
    end end
  end
  local function deep(x, y) -- how far in a place is
    local c, r = x / HALF, y / HALF
    local i, j = floor(c), floor(r)
    if i < -PAD or j < -PAD or i >= 2 * COLS + PAD or j >= 2 * ROWS + PAD then return 0 end
    local a, b, u, v = depth[j], depth[j + 1], c - i, r - j
    return (a[i] * (1 - u) + a[i + 1] * u) * (1 - v) + (b[i] * (1 - u) + b[i + 1] * u) * v
  end

  -- the clearings: where the wood is thickest, in every second quarter of a pane. By places in the world, so that the panes beside this one
  -- know of the same
  local W2, H2 = COLS * CELL, ROWS * CELL
  for a = -1, 2 do for b = -1, 2 do if (a + b) % 2 == 0 then
    rest()
    local best, bx, by = 135, nil, nil
    for i = 0, 6 do for j = 0, 4 do
      local x, y = (a + 1 / 6 + i / 9) * W2 / 2, (b + 1 / 6 + j / 6) * H2 / 2
      local d = min(deep(x, y), 260) + 14 * hash(x + X, y + Y, 7)
      if d > best then best, bx, by = d, x, y end
    end end
    if bx then out.light[#out.light + 1] = { bx, by, min(1, (best - 50) / 120) } end
  end end end

  for i, name in ipairs(ORDER) do
    local l = LAYERS[name]
    -- how far into the layer: into the wood, less round a clearing, and not quite even
    local field, NEAR = {}, i == 1 and 8 or 18 -- as far past the pane as the parts of it reach
    local some = false
    for r = -NEAR, 2 * ROWS + NEAR do
      rest()
      field[r] = {}
      local row = depth[r]
      for c = -NEAR, 2 * COLS + NEAR do
        local d = row[c] - l.edge
        if d > -20 then
          local x, y = c * HALF, r * HALF
          d = d - 9 - 9 * math.sin((x + X) / 71 + i * 2) * math.sin((y + Y) / 63 + i)
          if i > 1 then for _, q in ipairs(out.light) do
            local wide = (i == 2 and 150 or 225) * q[3]
            d = min(d, (math.sqrt((x - q[1]) ^ 2 + (1.45 * (y - q[2])) ^ 2) / wide - 1) * wide * 0.8)
          end end
        end
        field[r][c] = d > -60 and d or -60
        some = some or d > -7
      end
    end
    if i > 1 and some then -- no small islands: only what lies near a place that is well inside the layer, with round ends
      local core, near, R = {}, math.sqrt(2) * HALF, 150
      for y = -NEAR, 2 * ROWS + NEAR do core[y] = {} for x = -NEAR, 2 * COLS + NEAR do core[y][x] = field[y][x] >= 60 and 0 or 1e4 end end
      for _, way in ipairs({ 1, -1 }) do
        for y = way == 1 and -NEAR or 2 * ROWS + NEAR, way == 1 and 2 * ROWS + NEAR or -NEAR, way do
          rest()
          local row, above = core[y], core[y - way] or {}
          for x = way == 1 and -NEAR or 2 * COLS + NEAR, way == 1 and 2 * COLS + NEAR or -NEAR, way do
            local v = row[x]
            if v > 0 then row[x] = min(v, (row[x - way] or 1e4) + HALF, (above[x] or 1e4) + HALF, (above[x - 1] or 1e4) + near, (above[x + 1] or 1e4) + near) end
          end
        end
      end
      for y = -NEAR, 2 * ROWS + NEAR do for x = -NEAR, 2 * COLS + NEAR do field[y][x] = min(field[y][x], max(-60, R - core[y][x])) end end
    end
    out[name].field = field
    local function toward(x, y) -- the way out of the layer from there
      local c, r = max(-7, min(2 * COLS + 7, floor(x / HALF + 0.5))), max(-7, min(2 * ROWS + 7, floor(y / HALF + 0.5)))
      local dx, dy = field[r][c - 1] - field[r][c + 1], field[r - 1][c] - field[r + 1][c]
      local n = math.sqrt(dx * dx + dy * dy)
      if n < 0.01 then return 0, -1 end
      return dx / n, dy / n
    end
    -- whether a plant covers only wood wherever it slides. a: where it points
    local function fits(k, x, y, a, s)
      local ux, uy = math.cos(a), math.sin(a)
      for _, q in ipairs({ { 0, 1 }, { 0.62, 0.84 }, { -0.62, 0.84 }, { 1, 0.5 }, { -1, 0.5 }, { 0.9, 0.12 }, { -0.9, 0.12 } }) do
        local px, py = x + ux * k.high * s * q[2] - uy * k.half * s * q[1], y + uy * k.high * s * q[2] + ux * k.half * s * q[1]
        if deep(px - l.drift, py) < l.rise + 3 or deep(px + l.drift, py) < l.rise + 3 or deep(px, py) < l.rise + 3 then return false end
      end
      return true
    end
    local function plant(kind, x, y, a, s, light, seed)
      local k, h = KINDS[kind], hash(floor(x + X), floor(y + Y), seed)
      for _ = 1, 5 do
        if fits(k, x, y, a, s) then
          local v = light * (0.88 + 0.24 * (h * 13 % 1))
          out[name].plants[#out[name].plants + 1] = { k.first + floor(h * 7 % 1 * k.many), x, y, a + (k.hangs and -math.pi / 2 or math.pi / 2), s, h * 5 % 1 > 0.5,
            l.c[1] * v * of.tint[1], l.c[2] * v * of.tint[2], l.c[3] * v * of.tint[3], k.half * s, k.high * s, a }
          return true
        end
        s = s * 0.84
        if s < l.size[2] then return false end
      end
    end

    for _, line in ipairs(some and contours(field, 0, -8, 2 * COLS + 8, -8, 2 * ROWS + 8, rest) or {}) do
      local gone, next = 0, l.every * 0.5
      for n = 2, #line do
        rest()
        local a, b = line[n - 1], line[n]
        local dx, dy = b[1] - a[1], b[2] - a[2]
        local long = math.sqrt(dx * dx + dy * dy)
        -- two roots that wind about each other along the edge, thicker here and thinner there
        local step = l.thick * 0.7
        for t = 0, long - 0.01, step do
          local x, y = a[1] + dx * t / long, a[2] + dy * t / long
          if x >= 0 and x < W2 and y >= 0 and y < H2 then
            local s = (x + X) * 0.8 + (y + Y) * 0.6 -- by its place in the world, so that it goes on in the next pane
            for w = 0, 1 do
              local off = math.sin(s / (l.thick * 7) + w * 2.6 + i) * l.thick * 0.95
              local r = l.thick * (0.62 + 0.38 * math.sin(s / (l.thick * 11) + w * 1.9)) * (w == 0 and 1 or 0.66)
              out[name].roots[#out[name].roots + 1] = { x - dy / long * off, y + dx / long * off, max(r, l.thick * 0.2), w == 0 and 1 or 0.72 }
            end
          end
        end
        while gone + long >= next do -- the plants, evenly, larger in the middle of a stretch than at its ends
          local t = (next - gone) / long
          local x, y = a[1] + dx * t, a[2] + dy * t
          if x >= 0 and x < W2 and y >= 0 and y < H2 then
            local ux, uy = toward(x, y)
            local kinds = uy > 0.45 and of.down or uy < -0.45 and of.up or of.side
            local sx, sy = floor((x + X) / STRETCH), floor((y + Y) / STRETCH)
            local kind = kinds[1 + floor(hash(sx, sy, 20 + i) * #kinds)]
            local swell = math.sin(((x + X) / STRETCH % 1) * math.pi) * 0.5 + math.sin(((y + Y) / STRETCH % 1) * math.pi) * 0.5
            local s = l.size[2] + (l.size[1] - l.size[2]) * (0.35 + 0.65 * swell) * (0.85 + 0.15 * hash(floor(x + X), floor(y + Y), 5))
            -- they grow up as much as out, and what hangs hangs straight down
            local turn = KINDS[kind].hangs and math.pi / 2 or math.atan2(uy * 0.8 - 0.55, ux)
            local tuck = KINDS[kind].high * s * 0.42 -- how much of it stays behind the edge
            plant(kind, x - math.cos(turn) * tuck, y - math.sin(turn) * tuck, turn, s, 1, 30 + i)
          end
          next = next + l.every
        end
        gone = gone + long
      end
    end

    out[name].behind = #out[name].plants -- the rest stands before the mass
    if i == 1 then for _, q in ipairs(out.light) do if q[1] >= 0 and q[1] < W2 and q[2] >= 0 and q[2] < H2 then -- what stands in a clearing: something tall, and plants that bow away from it
      local function ground(x) -- where it's rooted: in the frame below the clearing, or in the edge of the wood
        for y = q[2], q[2] + 240, 6 do
          local d = deep(x, y)
          if d < l.edge + 12 or y > q[2] + 112 * q[3] and d > LAYERS.mid.edge + 30 then return y + 10 end
        end
        return q[2] + 240
      end
      local x, s, h = q[1], q[3], hash(floor(q[1] + X), floor(q[2] + Y), 3)
      local beside = of.beside[1 + floor(h * 5 % 1 * #of.beside)]
      for _, side in ipairs({ -1, 1 }) do
        plant(beside, x + side * 104 * s, ground(x + side * 104 * s), -math.pi / 2 + side * 0.12, 0.62 * s, 1.15, 40)
        plant("fan", x + side * 54 * s, ground(x + side * 54 * s) + 6, -math.pi / 2 + side * 0.2, 0.44 * s, 1.35, 41)
      end
      plant(of.middle[1 + floor(h * 3 % 1 * #of.middle)], x, ground(x), -math.pi / 2, 0.8 * s, 1.25, 42)
    end end end
  end
  return out
end

local SIZE, FOOT, HOLD, WIDE = 256, 232, 16, 6
local BRANCH = { 20, 4 } -- the pieces roots are laid of, in sprites/places/moss.png: the first, how many
-- their feet, and what the ivy hangs from, fade away, or every piece would end in a straight cut
local FADE = ([[
  vec2 cell = floor(p / %d.0);
  float y = p.y - cell.y * %d.0;
  return cell.y * %d.0 + cell.x >= %d.0 ? smoothstep(%d.0, %d.0, y) : 1.0 - smoothstep(%d.0, %d.0, y);]]):format(SIZE, SIZE, WIDE, KINDS.ivy.first, HOLD, HOLD + 60, FOOT - 64, FOOT)
local sheets, quads, bark, barks
local function load()
  sheets, quads, bark, barks = {}, {}, {}, {}
  for name, l in pairs(LAYERS) do sheets[name], bark[name] = Air.soften("sprites/places/thicket.png", l.blur, FADE), Air.soften("sprites/places/moss.png", l.blur) end
  local w, h = sheets.deep:getDimensions()
  for i = 0, w / SIZE * h / SIZE - 1 do quads[i] = love.graphics.newQuad(i % WIDE * SIZE, floor(i / WIDE) * SIZE, SIZE, SIZE, w, h) end
  w, h = bark.deep:getDimensions()
  for i = 0, BRANCH[2] - 1 do
    local n = BRANCH[1] + i
    barks[i] = love.graphics.newQuad(n * 64 % w, floor(n * 64 / w) * 64, 64, 64, w, h)
  end
end

-- adds its layers to those of a pane
function Thicket.lay(batches, plan, look, rest)
  if not sheets then load() end
  local of = OF[look]
  batches["thicket light"] = plan.light
  for _, name in ipairs(ORDER) do if plan[name].field then
    local l, q = LAYERS[name], plan[name]
    rest(true)
    local set = {}
    for n, v in ipairs(q.plants) do
      rest()
      local which = n > q.behind and "stand" or "plants"
      if not set[which] then set[which] = love.graphics.newSpriteBatch(sheets[name], #q.plants, "static") end
      local x, y = Air.put(l, v[2], v[3])
      set[which]:setColor(v[7], v[8], v[9])
      set[which]:add(quads[v[1]], floor(x + 0.5), floor(y + 0.5), v[4], v[6] and -v[5] or v[5], v[5], SIZE / 2, v[1] >= KINDS.ivy.first and HOLD or FOOT)
    end
    if #q.roots > 0 then
      rest(true)
      set.roots = love.graphics.newSpriteBatch(bark[name], #q.roots, "static")
      for k = 2, 1, -1 do for n = k, #q.roots, 2 do -- the thinner one first
        rest()
        local v = q.roots[n]
        local x, y = Air.put(l, v[1], v[2])
        set.roots:setColor(l.roots[1] * v[4] * of.tint[1], l.roots[2] * v[4] * of.tint[2], l.roots[3] * v[4] * of.tint[3])
        set.roots:add(barks[floor(n / 2) % BRANCH[2]], x, y, 0, v[3] / 13, v[3] / 13, 32, 32)
      end end
    end
    -- the mass: its edge is soft, and lies under the roots
    rest(true)
    local w, h, some = 2 * COLS + 1, 2 * ROWS + 1, false
    local data = love.image.newImageData(w, h)
    for r = 0, h - 1 do
      rest()
      for c = 0, w - 1 do
        local a = max(0, min(1, (q.field[r][c] + 7) / 14))
        some = some or a > 0
        data:setPixel(c, r, l.mass[1] * of.tint[1], l.mass[2] * of.tint[2], l.mass[3] * of.tint[3], a)
      end
    end
    if some then
      set.mass = love.graphics.newImage(data)
      set.mass:setFilter("linear", "linear")
    end
    batches["thicket " .. name] = set
  end end
end

-- one layer of all the panes in view, each part of it for all of them before the next, or a pane would cover what reaches into it from beside.
-- each(draw): calls draw(pane, how far the eye is from where the pane fills the view, across and down) for each
function Thicket.draw(name, each)
  local l, lg = LAYERS[name], love.graphics
  local k = l.bright
  lg.setColor(k, k, k)
  for _, part in ipairs({ "plants", "mass", "stand", "roots" }) do
    each(function(p, ex, ey)
      local set = p.moss.batches and p.moss.batches["thicket " .. name]
      if not (set and set[part]) then return end
      local x, y = Air.move(l, ex, ey)
      if part == "mass" then
        lg.draw(set.mass, x + (Air.put(l, 0, 0)) - HALF / 2 * (1 - l.lag), y - HALF / 2, 0, HALF * (1 - l.lag), HALF)
      else
        lg.draw(set[part], x, y)
      end
    end)
  end
  lg.setColor(1, 1, 1)
end

-- adds the light of a pane's clearings. add(light): with its place in the pane
function Thicket.lights(p, add)
  local c = Air.FOG[p.look]
  for _, q in ipairs(p.moss.batches and p.moss.batches["thicket light"] or {}) do
    if q[1] >= 0 and q[1] < COLS * CELL and q[2] >= 0 and q[2] < ROWS * CELL then
      local k = Thicket.LIGHT
      add({ x = q[1], y = q[2], radius = 300 * q[3], color = { c[1] * k, c[2] * k, c[3] * k } })
    end
  end
end

Thicket.LIGHT = 1.6 -- how strong it is: the wood has to stay darker than the open, or it looks like a way through
Thicket.LAYERS, Thicket.KINDS, Thicket.ORDER = LAYERS, KINDS, ORDER
return Thicket

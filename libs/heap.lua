-- What the first level is made of to the eye. Its ground, walls and ceilings are no dark wood with plants on it but are themselves a heap: cushions
-- of moss, oak leaves and dry ones, logs, roots, mushrooms and stones, one before the other, down to the edge of the view and only deep inside
-- lost in the dark. The same heaps stand behind, pale in the fog; before it all are a few black limbs and leaves. It is all seen as by a camera
-- focused on where the frog is: how blurred a layer is grows with how much faster or slower than the ground it goes by, to both sides alike
-- (LENS). All of it follows from the rows of a layout. The study it comes from: libs/grotto.lua. The pieces: tools/spriteGen/heap.py.
-- Laid along with the moss (libs/moss.lua), one SpriteBatch a layer.
local Air = require("libs.air")
local Thorns = require("libs.thorns")
local Sheet = require("libs.heapsheet")

local Heap = {}

local CELL, COLS, ROWS = 32, 30, 20
local W, H = COLS * CELL, ROWS * CELL
local LENS = 9 -- pixels of blur for what goes by at twice the ground's speed; the same in tools/spriteGen/grotto.py, which blurs the black ones
-- lag, up, fog: as in libs/moss.lua. c: its color over the pieces'. bright: turned by the debug panel. down: how far under the edge of the ground it begins
local LAYERS = {
  back = { lag = 0.3, up = 0.1, fog = 0.42, c = 0.95, bright = 1 }, near = { lag = 0.15, up = 0.04, fog = 0.18, c = 0.85, bright = 1 },
  ground = { c = 1, bright = 2.3 },
  lip = { lag = -0.05, up = -0.01, c = 0.74, bright = 2.3, down = 46 }, lip2 = { lag = -0.12, up = -0.02, c = 0.44, bright = 2.3, down = 92 },
  black = { lag = -0.34, up = -0.05, bright = 1, front = true }, close = { lag = -0.7, up = -0.08, bright = 1, front = true },
}
for _, l in pairs(LAYERS) do if l.lag then Air.depth(l) end end
Heap.BEHIND, Heap.BEFORE = { "back", "near" }, { "lip", "lip2", "black", "close" }
local BARE = { V = true, H = true, j = true, I = true, s = true, S = true, D = true, B = true, z = true } -- no limb crosses these; the first four stay on bare wood, like thorns
local WOOD = { V = true, H = true, j = true, I = true }
-- by look, what lies on top, what is further in, what stands behind and hangs down. A stretch of a few cells is mostly of one kind
local RARE = { stump = 520, husk = 460, root = 330, broad = 170, fern = 130, grass = 200, bloom = 170, twigs = 260 } -- how far apart, in pixels
local LARGE = { husk = true, root = true, stump = true, knot = true, twigs = true } -- these need thick wood around them
local OF = {
  canopy = { top = { "oak", "moss", "ivy", "bloom", "oak", "olive", "moss", "log" },
    deep = { "oak", "fern", "stone", "ivy", "moss", "knot", "broad", "dry", "olive", "root", "pebbles", "oak", "log", "bloom", "twigs", "stump" },
    back = { "oak", "moss", "ivy" }, hang = { "drape", "tail", "vine", "drape" }, tint = { 1, 1, 1 } },
  boughs = { top = { "moss", "oak", "olive", "bloom", "ivy", "moss", "dry", "log" },
    deep = { "moss", "fern", "olive", "stone", "broad", "husk", "ivy", "dry", "root", "moss", "grass", "log", "pebbles", "knot", "stump", "caps" },
    back = { "moss", "oak", "olive", "ivy" }, hang = { "drape", "tail", "vine", "drape" }, tint = { 0.96, 1, 1 } },
  trunk = { top = { "dry", "caps", "olive", "dry", "log", "caps", "ivy" },
    deep = { "dry", "knot", "caps", "stone", "twigs", "root", "olive", "log", "stump", "dry", "husk", "fern", "pebbles", "knot", "grass" },
    back = { "dry", "caps", "olive" }, hang = { "tail", "tail", "drape" }, tint = { 0.86, 0.92, 1.06 } },
}

local floor, max, min = math.floor, math.max, math.min
local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - floor(v)
end
local function noise(x, seed)
  local i = floor(x)
  local t = x - i
  t = t * t * (3 - 2 * t)
  return hash(i, seed) * (1 - t) + hash(i + 1, seed) * t
end

-- What it is made of: the pieces, their pictures and how they are used. The new first level has a kit of its own (libs/underwood.lua)
Heap.KIT = { sheet = Sheet, layers = LAYERS, rare = RARE, large = LARGE, of = OF, painted = "sprites/places/heap.png", front = "sprites/places/heapfront.png" }

function Heap.has(look) return OF[look] ~= nil end

-- where every piece goes: lists by layer of { kind, which, x, y, scale x, scale y, how light, order }, x, y where it is held. What lies over a secret
-- is in a list of its own, by the secret. at, hidden, shown, rest: as for Moss.plan
function Heap.plan(p, at, hidden, shown, rest, kit)
  kit = kit or Heap.KIT
  local Sheet, LAYERS, RARE, LARGE, OF = kit.sheet, kit.layers, kit.rare, kit.large, kit.of
  rest = rest or function() end
  local of, out = OF[p.look], {}
  for name in pairs(LAYERS) do out[name] = {} end
  if not of then return out end
  local X, Y = p.gx * W, p.gy * H
  local PAD = 8
  local wood, bare, secret, line = {}, {}, {}, {}
  for r = -PAD, ROWS + PAD do
    rest()
    wood[r], bare[r], secret[r], line[r] = {}, {}, {}, {}
    for c = -PAD, COLS + PAD do
      local ch, h = at(c, r), hidden and hidden(c, r) or nil
      wood[r][c] = ch == "#" or h ~= nil and h ~= false
      secret[r][c] = h
      bare[r][c] = not h and (Thorns.is(ch) or WOOD[ch]) or false
      line[r][c] = not h and (Thorns.is(ch) or BARE[ch]) or false
    end
  end
  local function solid(c, r) return wood[max(-PAD, min(ROWS + PAD, r))][max(-PAD, min(COLS + PAD, c))] end
  -- which piece of a kind: the one whose twins, in the same layer, are furthest off, so that no two alike are seen side by side
  local used = {}
  local function pick(layer, kind, x, y, h)
    local n, all = #(Sheet.heap[kind] or Sheet.front[kind]), used[layer] or {}
    used[layer] = all
    local best, most = 1, -1
    for i = 1, n do
      local near = 1e9
      for _, u in ipairs(all[kind .. i] or {}) do near = min(near, (u[1] - x) ^ 2 + (u[2] - y) ^ 2) end
      near = min(1100, math.sqrt(near)) + 160 * hash(floor(h * 9999), i, 51)
      if near > most then best, most = i, near end
    end
    return best
  end
  -- whether a box is all wood, no secret and nothing that has to stay in sight
  local function within(x0, x1, y0, y1)
    for r = floor(y0 / CELL), floor(y1 / CELL) do for c = floor(x0 / CELL), floor(x1 / CELL) do
      if c < -PAD or c > COLS + PAD or r < -PAD or r > ROWS + PAD or not wood[r][c] or secret[r][c] then return false end
    end end
    if shown then for y = y0, y1 + 15, 16 do for x = x0, x1 + 15, 16 do if shown(x + X, y + Y) then return false end end end end
    return true
  end
  local function crowded(layer, kind, x, y) -- whether there is one of the kind close by, of those that catch the eye
    if not RARE[kind] then return false end
    for i = 1, #Sheet.heap[kind] do for _, u in ipairs(used[layer] and used[layer][kind .. i] or {}) do if (u[1] - x) ^ 2 + (u[2] - y) ^ 2 < RARE[kind] ^ 2 then return true end end end
    return false
  end
  local function hides(kind, i, x, y, s) -- whether a piece would lie over what has to stay in sight
    if not shown then return false end
    local f = Sheet.heap[kind][i]
    for b = y - f[6] * s, y + (f[4] - f[6]) * s, 14 do for a = x - f[5] * s + 10, x + (f[3] - f[5]) * s - 10, 14 do if shown(a + X, b + Y, true) then return true end end end
    return false
  end
  -- how far it is from a place in the wood to the air, up to six cells
  local function far(x, y, dx, dy)
    local c, r = floor(x / CELL), floor(y / CELL)
    for k = 1, 6 do
      if not solid(c + dx * k, r + dy * k) then
        if dy < 0 then return y - (r - k + 1) * CELL elseif dy > 0 then return (r + k) * CELL - y elseif dx < 0 then return x - (c - k + 1) * CELL end
        return (c + k) * CELL - x
      end
    end
    return 200
  end
  local function kindOf(list, wx, wy, seed) -- the same along a stretch, with a stray now and then
    local h = hash(floor(wx), floor(wy), seed)
    local i = h < 0.5 and floor(noise(wx / 170 + floor(wy / 150) * 7.3, seed) * 1.6 * #list) or floor(h * 97 % 1 * #list)
    return list[1 + i % #list]
  end
  -- in a kit with `mass` a place is all of one material for some screens' width, with here and there a group of something else in it, so that it is one
  -- growth and no pile of things
  local function matter(first, wx, wy, seed, plain)
    if not of.mass then return kindOf(first, wx, wy, seed) end
    local i, j = floor(wx / 330), floor(wy / 230)
    if not plain then for b = j - 1, j + 1 do for a = i - 1, i + 1 do
      local h = hash(a, b, 91)
      if h < 0.6 then
        local dx, dy = wx - (a + 0.2 + 0.6 * hash(a, b, 92)) * 330, wy - (b + 0.2 + 0.6 * hash(a, b, 93)) * 230
        if dx * dx + dy * dy * 2 < 75 ^ 2 then return of.accent[1 + floor(h / 0.6 * #of.accent)] end
      end
    end end end
    local n = noise(wx / 900 + 3.7 * noise(wy / 700, 94), 95)
    return of.mass[1 + min(#of.mass - 1, floor(max(0, min(0.999, (n - 0.5) * 1.5 + 0.5)) * #of.mass))]
  end
  local function put(list, kind, i, x, y, s, light, order, high)
    if list == out.ground and hides(kind, i, x, y, s) then return end
    local all = used[list]
    if not all then all = {} used[list] = all end
    local twins = all[kind .. i] or {}
    all[kind .. i] = twins
    twins[#twins + 1] = { x, y }
    list[#list + 1] = { kind, i, x, y, hash(floor(x), floor(y), 52) > 0.5 and -s or s, s * (high or 1), light, order }
  end

  -- the wood itself, laid at places in the world, so that it goes on from pane to pane
  local SX, SY = 46, 30
  for j = floor(Y / SY), floor((Y + H - 1) / SY) + 1 do for i = floor(X / SX) - 1, floor((X + W) / SX) + 1 do
    rest()
    local h, g = hash(i, j, 1), hash(i, j, 2)
    local x, y = (i + 0.5) * SX + (h - 0.5) * 26 - X, (j + 0.5) * SY - Y
    if x >= 0 and x < W and y >= 0 and y < H and solid(floor(x / CELL), floor(y / CELL)) then
      local up, down, left, right = far(x, y, 0, -1), far(x, y, 0, 1), far(x, y, -1, 0), far(x, y, 1, 0)
      local wx, wy = x + X, y + Y
      local clear, area = true, nil
      for r = floor(y / CELL) - 2, floor(y / CELL) + 2 do for c = floor(x / CELL) - 2, floor(x / CELL) + 2 do
        if bare[r] and bare[r][c] and math.abs(r - y / CELL + 0.5) < 2.2 and math.abs(c - x / CELL + 0.5) < 2.2 then clear = false end
        area = area or secret[r] and secret[r][c] or nil
      end end
      local list = out.ground
      if area then out[area] = out[area] or {} list = out[area] end
      if clear or kit.bare and not area then
        local wide = left + right
        local hangs = down < up and down < 90
        local kind
        if up < SY then kind = matter(of.top, wx, wy - up, 3) elseif hangs then kind = of.mass and matter(nil, wx, wy) or kindOf(of.back, wx, wy, 4) else kind = matter(of.deep, wx + 40 * g, wy, 5) end
        if not clear then kind = kindOf(kit.bare, wx, wy, 73) end
        if kind == "log" and (wide < 190 or up >= SY and up < 60) or LARGE[kind] and (up < 70 or wide < 220) or crowded(list, kind, x, y) then kind = of.back[1 + floor(g * #of.back)] end
        local lit -- light on the edge of the wood, and dark further in
        if of.mass then
          local d = min(1, max(0, min(up, down * 1.3, left * 1.3, right * 1.3) - 24) / 150)
          lit = (1 - 0.7 * d * (2 - d)) * (0.84 + 0.28 * g)
        end
        local which = pick(list, kind, x, y, h)
        local f = Sheet.heap[kind][which]
        -- as large as there is room for, and never far out over the edge of the wood
        local s = (up < SY and 0.62 or 0.82) + 0.3 * g
        s = min(s, (wide + 14) / (f[3] - 24))
        local half = (f[3] / 2 - 12) * s
        x = max(x - left + half - 6, min(x + right - half + 6, x))
        local body = (f[6] - 12) * s -- from its foot up
        local under = of.mass and matter(nil, wx, wy, 0, true)
        if under and under ~= kind then -- what stands in the mass has it behind it
          local n = pick(list, under, x, y, g)
          local u = Sheet.heap[under][n]
          local k = min(0.8, (wide + 10) / (u[3] - 24))
          local w = (u[3] / 2 - 12) * k
          put(list, under, n, max(x - left + w - 5, min(x + right - w + 5, x)), (up < SY and y - up - 4 or y - 14) + (u[6] - 12) * k, k, lit * 0.85, up < SY and 1e4 + y - up - 1 or hangs and 5e3 - y - 1 or 1e4 + y - 24)
        end
        if up < SY then
          local top = y - up
          put(list, kind, which, x, top - 5 + body + 5 * g, s, lit or 0.86 + 0.2 * g, 1e4 + top)
        elseif hangs then
          put(list, kind, which, x, min(y + body * 0.5, y + down + 4 - (f[4] - f[6]) * s * 0.4), s, 0.5 + 0.2 * g, 5e3 - y)
          if down < SY and g < 0.62 and clear then
            local k = kindOf(of.hang, wx, wy, 6)
            put(list, k, pick(list, k, x, y, g), x, y + down - 16, 0.5 + 0.5 * hash(i, j, 7), 0.62 + 0.16 * h, 5e3 - y - 6)
          end
        elseif up > 60 or hash(i, j, 8) < 0.7 then
          put(list, kind, which, x, y + body * 0.62, s, lit or (0.74 + 0.26 * g) * (1 - 0.0011 * min(up, 200)), 1e4 + y)
        end
        if not clear then for k = max(1, #list - 1), #list do if list[k][1] == kind and list[k][2] == which then list[k][7] = list[k][7] * 0.5 end end end
      end
    end
  end end

  -- a post one cell wide is all cushions, one on the other
  if kit.post then for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    if wood[r][c] and not secret[r][c] and not bare[r][c] and not wood[r][c - 1] and not wood[r][c + 1] then for k = 0, 1 do
      rest()
      local x, y, h = (c + 0.5) * CELL, (r + k / 2) * CELL, hash(c + X / CELL, r * 2 + k + Y / CELL * 2, 71)
      local kind = kindOf(kit.post, x + X, y + Y, 72)
      local which = pick(out.ground, kind, x, y, h)
      local f = Sheet.heap[kind][which]
      local s = (42 + 8 * h) / (f[3] - 24)
      put(out.ground, kind, which, x + (h - 0.5) * 6, y + (f[6] - 12) * s - 4 + (wood[r - 1][c] and 0 or 3 * k), s, 0.7 + 0.3 * h, 1e4 + y)
    end end
  end end end

  -- the same again before it, further and further in
  for n, name in ipairs({ "lip", "lip2" }) do
    local l = LAYERS[name]
    local sx, sy, k = 64 + 20 * n, 40 + 10 * n, 0.95 + 0.25 * n
    for j = floor(Y / sy), floor((Y + H - 1) / sy) + 1 do for i = floor(X / sx) - 1, floor((X + W) / sx) + 1 do
      rest()
      local h, g = hash(i, j, 10 + n), hash(i, j, 20 + n)
      local x, y = (i + h) * sx - X, (j + g) * sy - Y
      if x >= 0 and x < W and y >= 0 and y < H then
        local kind = matter(of.deep, x + X, y + Y, 11 + n)
        if crowded(out[name], kind, x, y) then kind = of.back[1 + floor(g * #of.back)] end
        local which = pick(out[name], kind, x, y, h)
        local f, s = Sheet.heap[kind][which], k * (0.85 + 0.3 * g)
        local half, high = (f[3] / 2 - 10) * s + l.drift, (f[6] - 10) * s
        local low = kit.bare and (f[4] - f[6]) * s or 0 -- what of it hangs under where it is held
        if within(x - half, x + half, y - l.down, min(H + CELL * 4, y + high + low)) then put(out[name], kind, which, x, y + high, s, 0.8 + 0.3 * g, y) end
      end
    end end
  end

  -- behind: what rises from every floor and hangs from every ceiling
  local function stand(name, step, tall, scale, seed)
    local l = LAYERS[name]
    for r = -1, ROWS do for i = floor(-CELL / step), floor((W + CELL) / step) do
      rest()
      local x = (i + 0.5) * step
      local c = floor(x / CELL)
      if solid(c, r) and not solid(c, r - 1) then
        local room = 1
        while room < 14 and r - room - 1 >= -PAD and not solid(c, r - room - 1) do room = room + 1 end
        local edge = 999 -- how far the end of the ledge
        for k = 1, 5 do for _, s in ipairs({ -1, 1 }) do if c + s * k >= -PAD and c + s * k <= COLS + PAD and not solid(c + s * k, r) and not solid(c + s * k, r - 1) then edge = min(edge, (k - 0.5) * CELL) end end end
        local n = noise((x + X) / 210, seed + r + Y / CELL) * 0.75 + noise((x + X) / 80, seed + 5) * 0.25
        local high = min(tall * max(0, 1.7 * n - 0.32), room * CELL * 0.62) * max(0, min(1, (edge - 20) / 110))
        if name ~= "near" and not solid(c, r + 5) then high = 0 end -- so large a heap needs thick ground, or its foot is seen under it
        if name == "near" then for k = -1, 1 do if bare[r - 1] and bare[r - 1][c + k] then high = 0 end end end
        if high > 14 then
          local kind = of.mass and of.mass[1 + floor(noise((x + X) / 1100, seed) * 0.999 * #of.mass)] or kindOf(of.back, x + X, r * CELL + Y, seed)
          local y = high
          while y > -40 do
            local h = hash(i + X / step, floor(y / 40), seed)
            local which = pick(out[name], kind, x, r * CELL - y, h)
            local f, s = Sheet.heap[kind][which], scale * (0.8 + 0.45 * h)
            put(out[name], kind, which, x + (h - 0.5) * step * 0.9, r * CELL - y + (f[6] - 12) * s, s, (0.72 + 0.4 * hash(i, floor(y / 40), seed + 1)) * (1 - 0.18 * min(1, (high - y) / 200)), r * CELL - y)
            y = y - 44 * scale
          end
        end
      end
      if name == "back" and solid(c, r) and not solid(c, r + 1) and not solid(c, r + 2) and not solid(c, r + 5) and hash(i, r, seed + 3) < 0.3 then
        local k = of.hang[1 + floor(hash(i, r, seed + 4) * #of.hang)]
        put(out[name], k, pick(out[name], k, x, r * CELL, hash(i, r, seed)), x, (r + 1) * CELL - 40, 1 + 0.5 * hash(i, r, seed + 6), 0.7, -1e4)
      end
    end end
  end
  if LAYERS.far and not p.boss then stand("far", 96, 330, 2.1, 80) end
  if not p.boss then stand("back", 62, p.moonlit and 120 or 250, 1.3, 40) stand("near", 54, 84, 0.86, 60) end

  -- the black limbs: at most one to a pane, where it crosses nothing one has to see in time
  if not p.boss and not p.shop then
    local l, seed = LAYERS.black, p.gx * 23 + p.gy * 7
    local function plain(c0, c1, r0, r1) -- nothing there that has to be seen
      for r = max(-PAD, r0), min(ROWS + PAD, r1) do for c = max(-PAD, c0), min(COLS + PAD, c1) do
        if line[r][c] then return false end
        if shown and shown(c * CELL + X, r * CELL + Y) then return false end
      end end
      return true
    end
    -- a level one climbs through has shelves and ceilings everywhere: there they hang only at the top of the view, over nothing but air
    local function free(c, r)
      if not kit.tufts then return true end
      if r > 6 then return false end
      for y = r + 1, min(ROWS + PAD, r + 9) do for x = max(-PAD, c - 6), min(COLS + PAD, c + 6) do local ch = at(x, y) if ch ~= "." and ch ~= "#" or ch == "#" and math.abs(x - c) < 5 then return false end end end
      return true
    end
    local done = false
    for k = 0, 9 do
      local c = 5 + floor(hash(seed, k, 35) * 20)
      local r = 0
      while r < ROWS - 7 and not (solid(c, r) and not solid(c, r + 1)) do r = r + 1 end
      if not done and solid(c - 4, r) and solid(c + 4, r) and solid(c, r) and not solid(c, r + 1) and not solid(c, r + 6) and free(c, r) and hash(seed, 36) < 0.7 and plain(c - 9, c + 9, r - 1, r + 5) then
        local h, x, y = hash(seed, k), (c + 0.5) * CELL, (r + 1) * CELL
        if hash(seed, 37) < (kit.swags or 0.3) then put(out.black, "swag", pick(out.black, "swag", x, y, h), x, y - 40, 1.05 + 0.35 * h, 1, 1, 0.8)
        else for n = -1, 1 do put(out.black, "fringe", pick(out.black, "fringe", x, y, hash(seed, k, n + 5)), x + n * 104 + 30 * h, y - 26 - 12 * math.abs(n), 0.72 + 0.25 * hash(seed, n + 2), 1, 1) end end
        done = true
      end
    end
    -- and right before the eye, over thick wood only
    for j = 0, ROWS - 1, 3 do for i = 0, 4 do
      rest()
      local h = hash(i + p.gx * 5, j + p.gy * ROWS, 41)
      local x, y = (i + h) * W / 5, (j + 1.5) * CELL
      if solid(floor(x / CELL), floor(y / CELL)) then
        local up, down = far(x, y, 0, -1), far(x, y, 0, 1)
        if kit.tufts then -- a smaller one, but never over the air, below it either: here the ground can be thin
          if h < kit.tufts and up > 90 and up < 200 and within(x - 100, x + 100, y - 20, y + 110) and within(x - LAYERS.close.drift, x + LAYERS.close.drift, y, y + 90) then put(out.close, "tuft", pick(out.close, "tuft", x, y, h), x, y + 110, 0.6, 1, y) end
        elseif h < 0.3 and up > 120 and up < 200 and within(x - 90, x + 90, y - 20, y + 60) and within(x - LAYERS.close.drift, x + LAYERS.close.drift, y, y + 20) then put(out.close, "tuft", pick(out.close, "tuft", x, y, h), x, y + 190, 1, 1, y)
        end
        if h > 0.74 and free(floor(x / CELL), floor(y / CELL)) and down < 40 and up > 130 and within(x - 120, x + 120, y - 60, y) then put(out.close, "fringe", pick(out.close, "fringe", x, y, h), x, y - 96, 0.9, 1, y) end
      end
    end end
  end

  for _, list in pairs(out) do rest(true) for i, v in ipairs(list) do v[9] = i end table.sort(list, function(a, b) if a[8] ~= b[8] then return a[8] < b[8] end return a[9] < b[9] end) end
  return out
end

local function load(kit)
  local sheets, quads, LAYERS, Sheet = {}, {}, kit.layers, kit.sheet
  kit.sheets, kit.quads = sheets, quads
  local painted = love.image.newImageData(kit.painted) -- once for all layers: reading it is the slow part
  for name, l in pairs(LAYERS) do
    if l.front then
      sheets.front = sheets.front or love.graphics.newImage(kit.front)
      sheets.front:setFilter("linear", "linear")
      sheets[name] = sheets.front
    elseif l.lag and math.abs(l.lag) > (kit.lens and 0.01 or 0.1) then sheets[name] = Air.soften(painted, 2 * (kit.lens or LENS) * math.abs(l.lag), nil, 0.5)
    elseif l.lag then -- less than a pixel of blur, which this alone gives
      sheets[name] = love.graphics.newImage(painted)
      sheets[name]:setFilter("linear", "linear")
    else
      sheets[name] = love.graphics.newImage(painted)
      sheets[name]:setFilter("nearest", "nearest")
    end
  end
  for name, group in pairs(Sheet) do
    local w, h = sheets[name == "front" and "front" or "ground"]:getDimensions()
    for kind, frames in pairs(group) do
      quads[kind] = {}
      for i, f in ipairs(frames) do quads[kind][i] = love.graphics.newQuad(f[1] - 3, f[2] - 3, f[3] + 6, f[4] + 6, w, h) end
    end
  end
end

-- adds its layers to those of a pane
function Heap.lay(batches, plan, look, rest, kit)
  kit = kit or Heap.KIT
  if not kit.sheets then load(kit) end
  local sheets, quads, LAYERS, Sheet, of = kit.sheets, kit.quads, kit.layers, kit.sheet, kit.of[look]
  for layer, list in pairs(plan) do if #list > 0 then
    rest(true)
    local l = LAYERS[layer] or LAYERS.ground
    local b = love.graphics.newSpriteBatch(sheets[LAYERS[layer] and layer or "ground"], #list, "static")
    for _, v in ipairs(list) do
      rest()
      local f, x, y = (Sheet.heap[v[1]] or Sheet.front[v[1]])[v[2]], v[3], v[4]
      if l.lag then x, y = Air.put(l, x, y) end
      if not l.front then
        local k = v[7] * l.c
        local warm = (hash(floor(v[3]), floor(v[4]), 53) - 0.5) * (of.mass and 0.06 or 0.2) -- no two quite of one color
        b:setColor(of.tint[1] * k * (1 + warm), of.tint[2] * k, of.tint[3] * k * (1 - warm))
      end
      b:add(quads[v[1]][v[2]], floor(x + 0.5), floor(y + 0.5), 0, v[5], v[6], f[5] + 3, f[6] + 3)
    end
    batches[LAYERS[layer] and "heap " .. layer or layer] = b
  end end
end

-- p: the pane. ex, ey: how far the eye is from where the pane fills the view
function Heap.draw(p, layer, ex, ey)
  local b, l = p.moss.batches and p.moss.batches["heap " .. layer], LAYERS[layer]
  if not b or l.lag and not Air.reaches(l, ex, ey) then return end
  if l.fog then Air.begin(p.look, l.fog) end
  love.graphics.setColor(l.bright, l.bright, l.bright)
  if l.lag then love.graphics.draw(b, Air.move(l, ex, ey)) else love.graphics.draw(b) end
  love.graphics.setShader()
  love.graphics.setColor(1, 1, 1)
end

Heap.LAYERS, Heap.LENS, Heap.OF = LAYERS, LENS, OF
return Heap

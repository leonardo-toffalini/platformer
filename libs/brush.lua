-- What grows and lies close around the frog in the first level: sprigs, grass, ferns, stones, roots, fallen branches, mushrooms, vines.
-- Five layers: two just behind the ground the frog walks on (low, back), and three before it. The first (front) grows over the edge of the
-- ground at the frog's feet, the next (lower) looks out from behind the last (near), which frames the pane close to the eye and stands dark before the lit edge of the ground.
-- The nearer to the eye, the darker and the faster. They come in clumps, with bare wood between. Pieces from tools/spriteGen/brush.js, one
-- SpriteBatch for each layer of a pane; a shader picks how each is bent by the breeze, so that they cost one draw. Laid along with the moss (libs/moss.lua).
local Thorns = require("libs.thorns")
local Breeze = require("libs.breeze")
local Air = require("libs.air")

local Brush = {}

local CELL, COLS, ROWS = 32, 30, 20
-- lag, up, fog: as in libs/moss.lua. c: its color over the pieces' own
local LAYERS = {
  back = { lag = 0.07, up = 0.02, fog = 0.16, bright = 1, c = { 0.36, 0.5, 0.52 } },
  low = { lag = 0.035, up = 0.01, fog = 0.03, bright = 1, c = { 0.62, 0.7, 0.72 } },
  front = { lag = -0.06, up = -0.012, bright = 1, c = { 0.66, 0.7, 0.7 } },
  lower = { lag = -0.18, up = -0.035, bright = 1, c = { 0.24, 0.33, 0.35 } },
  near = { lag = -0.42, up = -0.03, bright = 1, c = { 0.035, 0.055, 0.064 } }, -- out of focus
}
for _, l in pairs(LAYERS) do Air.depth(l) end
-- first: its frame. many: its variants. half: how far it reaches to the sides, high: up from its foot, or down from where it hangs.
-- way: how it sways: up from its foot, down from where it hangs, or not at all
local UP, DOWN, STILL = 1, 0.8, 0.6
local KINDS = {
  sprig = { first = 0, many = 4, half = 36, high = 74, way = UP }, dock = { first = 4, many = 2, half = 42, high = 44, way = UP },
  grass = { first = 6, many = 3, half = 50, high = 46, way = UP }, fern = { first = 9, many = 2, half = 58, high = 58, way = UP },
  caps = { first = 11, many = 2, half = 34, high = 40, way = STILL }, stone = { first = 13, many = 2, half = 48, high = 18, way = STILL },
  log = { first = 15, many = 1, half = 60, high = 27, way = STILL }, root = { first = 16, many = 2, half = 60, high = 26, way = STILL },
  heap = { first = 18, many = 3, half = 62, high = 14, way = STILL }, vine = { first = 21, many = 3, half = 32, high = 88, way = DOWN },
  dangle = { first = 24, many = 2, half = 38, high = 74, way = DOWN }, drape = { first = 26, many = 2, half = 58, high = 56, way = DOWN },
  bells = { first = 28, many = 2, half = 36, high = 54, way = UP },
}
for name, k in pairs(KINDS) do k.name = name end
-- what grows where; one named twice comes twice as often
local WOOD = {
  back = { "sprig", "fern", "fern", "dock", "grass", "sprig" }, low = { "grass", "sprig", "stone", "bells", "dock", "fern", "log", "caps", "grass" },
  front = { "grass", "stone", "root", "dock", "sprig", "grass", "log", "bells", "fern" }, lower = { "dock", "fern", "sprig", "grass", "fern", "bells" },
  near = { "fern", "dock", "fern", "grass" }, hang = { "vine", "vine", "drape", "dangle" }, tint = { 1, 1, 1 }, cover = 0.62,
}
local OF = { canopy = WOOD, boughs = WOOD, trunk = {
  back = { "caps", "root", "caps", "fern" }, low = { "caps", "root", "stone", "log", "caps" },
  front = { "root", "stone", "caps", "log", "root" }, lower = { "caps", "root", "fern", "caps" },
  near = { "root", "dock", "fern" }, hang = { "dangle", "dangle", "vine" }, tint = { 0.86, 0.92, 1.08 }, cover = 0.45,
} }
-- what may stand behind a plant in front: air, other plants, things to play with, and what walks by
local PLAIN = {}
for ch in (".gfrwkhTmo0123BFP"):gmatch(".") do PLAIN[ch] = true end
-- what has to stay easy to make out, so nothing stands right behind it
local CLEAR = {}
for ch in ("VHjIEsSDc67qCX5J"):gmatch(".") do CLEAR[ch] = true end

local floor, max, min = math.floor, math.max, math.min
local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - floor(v)
end
local function noise(x, seed) -- 0..1, smooth, along a line
  local i = floor(x)
  local t = x - i
  t = t * t * (3 - 2 * t)
  return hash(i, seed) * (1 - t) + hash(i + 1, seed) * t
end

-- where every piece goes: lists by layer of { frame, x, y, scale x, scale y, r, g, b, way, kind }, the last ones on top. x, y: its foot, or
-- where it hangs. The rest as for Moss.plan
function Brush.plan(p, at, hidden, shown, rest)
  local of, out = OF[p.look], { back = {}, low = {}, front = {}, lower = {}, near = {} }
  if not of then return out end
  rest = rest or function() end
  local X, Y = p.gx * COLS * CELL, p.gy * ROWS * CELL
  local function wood(c, r) return at(c, r) == "#" end
  local function known(c, r) return not (hidden and hidden(c, r)) end
  local function air(c, r) local ch = at(c, r) return ch ~= "#" and ch ~= "=" and not Thorns.is(ch) and not CLEAR[ch] and known(c, r) end
  -- a caterpillar is low enough to disappear behind a stone, so nothing stands before the ground it inches over
  local function crawled(c, r) for d = -3, 3 do if at(c + d, r) == "z" then return true end end end
  local function plain(c, r) return PLAIN[at(c, r)] and known(c, r) and not crawled(c, r) end
  -- whether ok is true of every cell from x0 to x1 and y0 to y1 (pixels)
  local function all(ok, x0, x1, y0, y1)
    for r = floor(y0 / CELL), floor(y1 / CELL) do for c = floor(x0 / CELL), floor(x1 / CELL) do if not ok(c, r) then return false end end end
    return true
  end
  local function put(layer, kind, x, y, size, dim, seed)
    local k, h, c = KINDS[kind], hash(x + X, y + Y, seed), LAYERS[layer].c
    dim = dim * (0.9 + 0.2 * (h * 13 % 1))
    local list = out[layer]
    list[#list + 1] = { k.first + floor(h * k.many), x, y, h * 7 % 1 > 0.5 and -size or size, size, c[1] * dim * of.tint[1], c[2] * dim * of.tint[2], c[3] * dim * of.tint[3], k.way, kind }
  end
  local function pick(kinds, a, b) return kinds[1 + floor(hash(a, b, 5) * #kinds)] end

  -- along the ground. every: pixels from one place to the next. thick: how much of the ground has some. fits(kind, x, y, half): whether it may be there
  local function along(layer, r, every, seed, thick, size, peek, fits)
    local kinds, drift, heaps = of[layer], LAYERS[layer].drift, {}
    for i = 0, floor(COLS * CELL / every) - 1 do
      rest()
      local x = (i + 0.2 + 0.6 * hash(i + X, r + Y, seed)) * every
      local n = noise((x + X) / 150, seed + r + Y / CELL)
      if wood(floor(x / CELL), r) and not wood(floor(x / CELL), r - 1) and n < thick then
        for try = 0, 2 do
          local kind = pick(kinds, i + X + try * 7, r + Y + seed)
          local k = KINDS[kind]
          local s = size * (0.85 + 0.3 * hash(x + X, r, seed + 2))
          local top = peek(k, s, hash(x + X, r, seed + 3)) -- how far it stands out over the ground
          local rooted = k.way ~= UP or top < 0 or top > k.high * s - 10 -- else its foot can be seen, and goes into a heap
          local half = (rooted and k.half * s or max(k.half * s, KINDS.heap.half * size)) + drift
          if fits(x, half, top) then
            local y = r * CELL + k.high * s - top
            put(layer, kind, x, y, s, 1, seed)
            if not rooted then heaps[#heaps + 1] = { x, y } end
            break
          end
        end
      end
    end
    for _, h in ipairs(heaps) do put(layer, "heap", h[1], h[2] + 4, size, 0.86, seed) end
  end
  local function hang(layer, r, every, seed, thick, size, tuck, fits)
    for i = 0, floor(COLS * CELL / every) - 1 do
      rest()
      local x = (i + 0.2 + 0.6 * hash(i + X, r + Y, seed)) * every
      local kind = pick(of.hang, i + X, r + Y + seed)
      local s = size * (0.8 + 0.4 * hash(x + X, r, seed + 2))
      if noise((x + X) / 130, seed + r + Y / CELL) < thick and fits(x, KINDS[kind].half * s + LAYERS[layer].drift, KINDS[kind].high * s) then put(layer, kind, x, (r + 1) * CELL - tuck, s, 1, seed) end
    end
  end

  for r = 0, ROWS - 1 do
    local function under(deep) return function(c, q) return at(c, q) == "#" and known(c, q) and q < r + deep end end
    if not p.boss then
      -- behind: they stand in the ground, which hides their feet
      for _, l in ipairs({ { "back", 58, 1.25, 310 }, { "low", 46, 1, 330 } }) do
        along(l[1], r, l[2], l[4], of.cover + 0.1, l[3], function(k, s) return k.high * s - 7 end, function(x, half, top)
          return all(function(c, q) return wood(c, q) and known(c, q) end, x - half, x + half, r * CELL, r * CELL) and all(air, x - half * 0.7, x + half * 0.7, r * CELL - min(top, 64), r * CELL - 1)
        end)
      end
      hang("back", r, 62, 350, of.cover, 1.1, 8, function(x, half, long)
        return all(function(c, q) return wood(c, q) and known(c, q) end, x - half, x + half, r * CELL, r * CELL) and all(air, x - half * 0.7, x + half * 0.7, (r + 1) * CELL, (r + 1) * CELL + long)
      end)
    end
    -- before: they grow out of the face of the wood, and reach no higher than the frog's feet; only a thin sprig does now and then
    along("front", r, 52, 390, of.cover + 0.14, 1, function(k, s, h) return k.name == "sprig" and k.high * s * 0.55 or 3 + 9 * h end, function(x, half)
      return all(under(ROWS), x - half, x + half, r * CELL, r * CELL + 2 * CELL - 1) and all(plain, x - half, x + half, (r - 1) * CELL, r * CELL - 1)
    end)
    -- and large, dark ones whose tips stay just under the edge of the ground, before the part of the wood that has light on it: there
    -- they can be seen to go by faster than it
    for _, l in ipairs({ { "lower", 44, 1.35, 430 }, { "near", 58, 1.9, 440 } }) do
      along(l[1], r, l[2], l[4], 0.8, l[3], function(k, s, h) return -LAYERS[l[1]].rise - 2 - 16 * h end, function(x, half)
        return all(under(ROWS), max(-5 * CELL, x - half), min((COLS + 5) * CELL - 1, x + half), r * CELL, min(ROWS, r + 4) * CELL - 1)
      end)
    end
  end

  -- nearest: two rows at the foot and the top of the pane, large, the further one looking out over the other. Only where there is wood
  -- behind them wherever they drift, secrets left out
  local function buried(c, r) return wood(c, r) and known(c, r) end
  -- every: pixels from one to the next. off: how far in from the edge of the pane it stands. size, more: how large, at least, and by how much more
  local function frame(layer, way, every, off, size, more, dim, seed)
    for i = 0, floor(COLS * CELL / every) - 1 do
      rest()
      local x = (i + hash(i + X, way + Y, seed)) * every
      local k, deep = KINDS[pick(way > 0 and of[layer] or of.hang, i + X, way + seed + Y)], 0
      local half = k.half * (size + more) * (layer == "near" and 0.85 or 1) + LAYERS[layer].drift
      while deep < 7 do
        local r = way > 0 and ROWS - 1 - deep or deep
        if not all(buried, max(-5 * CELL, x - half), min((COLS + 5) * CELL - 1, x + half), r * CELL, r * CELL) then break end
        deep = deep + 1
      end
      local s = min(size + more * hash(i, X + Y, seed + 1), (deep * CELL - 10 - off - LAYERS[layer].rise) / (k.high + 4))
      if s > 0.75 then put(layer, k.name, x, way > 0 and ROWS * CELL - off or off, s, dim, seed) end
    end
  end
  for _, way in ipairs({ 1, -1 }) do
    frame("lower", way, 34, way > 0 and 44 or 18, 1.1, 0.5, 0.8, 370)
    frame("lower", way, 46, way > 0 and 26 or 6, 1, 0.4, 1, 375)
    frame("near", way, 64, -30, 2.1, 0.6, 1, 411)
    frame("near", way, 64, -30, 1.5, 0.5, 1, 412)
  end
  -- and here and there something large hangs into the open from the wood above, high over all that can be stood on
  for r = 0, ROWS - 1 do for i = 0, 5 do
    rest()
    local x = (i + hash(i + X, r + Y, 420)) * 5 * CELL
    local k = KINDS[pick(of.hang, i + X, r + Y + 420)]
    local s = 1.5 + 0.7 * hash(x + X, r, 421)
    local half, long = k.half * s * 0.85 + LAYERS.near.drift, k.high * s
    if not p.boss and hash(x + X, r + Y, 422) < 0.8 and r >= 2 and all(buried, x - half * 0.5, x + half * 0.5, (r - 2) * CELL, r * CELL)
      and all(function(c, q) return c >= -5 and c <= COLS + 4 and (at(c, q) == "#" and not (q > r - 1 and air(c, q - 1)) or air(c, q)) end, x - half, x + half, (r - 1) * CELL, min((ROWS + 5) * CELL - 1, (r + 1) * CELL + long + 2 * CELL))
      and all(air, x - 24, x + 24, (r + 1) * CELL, (r + 4) * CELL) then put("near", k.name, x, (r + 1) * CELL - 34, s, 1, 423) end
  end end
  if shown then -- what has to stay in sight does
    for _, layer in ipairs({ "front", "lower", "near" }) do for i = #out[layer], 1, -1 do
      local v = out[layer][i]
      local k = KINDS[v[10]]
      local wide, up = layer == "near" and k.half * v[5] + LAYERS.near.drift or k.half, k.way == DOWN and -1 or 1
      for dx = -wide, wide, 14 do for dy = 0, k.high * v[5], 14 do if out[layer][i] == v and shown(v[2] + dx + X, v[3] - up * dy + Y) then table.remove(out[layer], i) end end end
    end end
  end
  return out
end

local W, H, FOOT, WIDE = 128, 128, 96, 6
-- Each piece that sways is drawn in this many ways, from bent over to the left to bent over to the right (tools/spriteGen/brush.js): the shader
-- picks one for each. Only the nearest layer, which is out of focus and has no edges to break, is pushed over as it is
local POSES, SWAYING = 15, 20 -- so many pieces do, a row of the sheet each; those that lie still come after them
local BLOWN = ([[
    // the breeze (libs/breeze.lua) as it is at x
    float blown(float x) {
      float g = sin(t * 0.31 - x * 0.0011) * 0.55 + sin(t * 0.83 - x * 0.0027 + 1.7) * 0.3 + sin(t * 1.9 + x * 0.02) * 0.2;
      return 0.35 + 0.65 * g + gust;
    }]])
local sheet, soft, quads, softQuads, sway, push
local function load()
  local lg = love.graphics
  sheet, quads, softQuads = lg.newImage("sprites/places/brush-sway.png"), {}, {}
  sheet:setFilter("nearest", "nearest")
  soft = Air.soften("sprites/places/brush.png", 2.4)
  local w, h = sheet:getDimensions()
  for _, k in pairs(KINDS) do for i = k.first, k.first + k.many - 1 do
    -- in this sheet those that lie still, frames 11 to 20, come last
    local cell = i < 11 and i * POSES or i < 21 and SWAYING * POSES + i - 11 or (i - 10) * POSES
    quads[i] = lg.newQuad(cell % POSES * W, floor(cell / POSES) * H + 1, W, H - 2, w, h)
  end end
  local sw, sh = soft:getDimensions()
  -- a pixel less at the top and the foot, so that the shader can tell them apart
  for i = 0, sw / W * sh / H - 1 do softQuads[i] = lg.newQuad(i % WIDE * W, floor(i / WIDE) * H + 1, W, H - 2, sw, sh) end
  sway = lg.newShader(Air.EFFECT, "uniform float t, gust, left;\nattribute vec2 Stands; // where, and 1 or -1 if it is turned around; 0 if it lies still\n" .. BLOWN .. ([[
    vec4 position(mat4 view, vec4 v) {
      float pose = floor(clamp(blown(Stands.x + left) * Stands.y / 1.2, -1.0, 1.0) * %d.0 + 0.5);
      VaryingTexCoord.x += abs(Stands.y) * (pose + %d.0) * %f;
      return view * v;
    }]]):format((POSES - 1) / 2, (POSES - 1) / 2, W / w))
  -- how it sways is in the alpha of its color
  push = lg.newShader(Air.EFFECT, "uniform float t, gust, left;\n" .. BLOWN .. ([[
    vec4 position(mat4 view, vec4 v) {
      float down = fract(VertexTexCoord.y * %d.0), way = VertexColor.a;
      float far = way > 0.9 ? 1.0 - down : way > 0.7 ? down : 0.0;
      v.x += far * 7.0 * blown(v.x + left);
      VaryingColor.a = ConstantColor.a;
      return view * v;
    }]]):format(sh / H))
end

-- adds its batches to those of a pane
function Brush.lay(batches, plan, rest)
  if not sheet then load() end
  for layer, list in pairs(plan) do if #list > 0 then
    rest(true)
    local near = layer == "near"
    local b, stands = love.graphics.newSpriteBatch(near and soft or sheet, #list, "static"), {}
    for _, v in ipairs(list) do
      rest()
      local x, y = Air.put(LAYERS[layer], v[2], v[3])
      b:setColor(v[6], v[7], v[8], near and v[9] or 1)
      b:add((near and softQuads or quads)[v[1]], floor(x + 0.5), floor(y + 0.5), 0, v[4], v[5], W / 2, v[9] == DOWN and FOOT - 84 - 1 or FOOT - 1)
      local stand = { x, v[9] == STILL and 0 or v[4] < 0 and -1 or 1 }
      for _ = 1, 4 do stands[#stands + 1] = stand end -- its corners
    end
    if not near then b:attachAttribute("Stands", love.graphics.newMesh({ { "Stands", "float", 2 } }, stands, "points", "static")) end
    batches["brush " .. layer] = b
  end end
end

-- p: the pane. ex, ey: how far the eye is from where the pane fills the view
function Brush.draw(p, layer, ex, ey)
  local b, l = p.moss.batches and p.moss.batches["brush " .. layer], LAYERS[layer]
  if not b then return end
  local shader = layer == "near" and push or sway
  shader:send("t", Breeze.t) shader:send("gust", Breeze.gust) shader:send("left", p.gx * COLS * CELL)
  Air.begin(p.look, l.fog, shader)
  love.graphics.setColor(l.bright, l.bright, l.bright)
  love.graphics.draw(b, Air.move(l, ex, ey))
  love.graphics.setShader()
  love.graphics.setColor(1, 1, 1)
end

Brush.LAYERS, Brush.KINDS = LAYERS, KINDS
return Brush

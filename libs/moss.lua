-- The moss of the first level, and the masses of leaves behind it that give the view its depth. From the furthest: two hazy, pale masses
-- (haze, far), twisted branches (branches), a dark mass close behind the frog (mid), and moss on the ground, walls and undersides themselves
-- (ground), in patches, with bare wood between. The nearer a layer is, the darker and the faster. Each is laid of hundreds of small pieces
-- (tools/spriteGen/moss.js), one SpriteBatch for each pane, so that it costs one draw a frame. Nothing grows round thorns and stakes. Moss
-- over a false wall goes away with it. What grows close around the frog is laid along with it: libs/brush.lua.
local Thorns = require("libs.thorns")
local Brush = require("libs.brush")
local Thicket = require("libs.thicket")
local Air = require("libs.air")

local Moss = {}
Moss.__index = Moss

local CELL, COLS, ROWS = 32, 30, 20
-- bright: turned by the debug panel, over the colors the pieces are laid in. lag, up: how far a layer stays behind the eye, to the sides and up and down (Air.depth); below 0 it goes by faster.
-- fog: how much of it lies before the layer (libs/air.lua)
local LAYERS = { haze = { bright = 1, lag = 0.42, up = 0.16, fog = 0.5 }, trunks = { bright = 1, lag = 0.35, up = 0.13, fog = 0.44 },
  mist = { bright = 1, lag = 0.3, up = 0.11 }, far = { bright = 1, lag = 0.25, up = 0.09, fog = 0.14 },
  branches = { bright = 1, lag = 0.17, up = 0.05, fog = 0.1 }, haar = { bright = 1, lag = 0.14, up = 0.04 },
  mid = { bright = 1, lag = 0.1, up = 0.025, fog = 0.03 }, ground = { bright = 1 } }
for _, l in pairs(LAYERS) do if l.lag then Air.depth(l) end end
local CLUMP, TASSEL, FAR, STONE, FARTASSEL, BRANCH = { 0, 8 }, { 8, 4 }, { 12, 4 }, { 16, 2 }, { 18, 2 }, { 20, 4 } -- first frame, how many
local BARE = { V = true, H = true, j = true, I = true } -- what must stand out, besides thorns
-- by look: thick: how deep it grows. tall: how high behind. tint: its color. glow: the light in the haze (libs/lighting.lua)
local OF = {
  canopy = { thick = 1, tall = 1, tint = { 1, 1, 1 }, glow = { 0.2, 0.42, 0.24 } },
  boughs = { thick = 1, tall = 1, tint = { 0.94, 1, 1 }, glow = { 0.2, 0.46, 0.27 } },
  trunk = { thick = 0.45, tall = 0.42, tint = { 0.66, 0.84, 0.92 }, glow = { 0.1, 0.24, 0.2 } },
}

local floor, max, min = math.floor, math.max, math.min
local function hash(a, b)
  local v = math.sin(a * 127.1 + b * 311.7) * 43758.5453
  return v - floor(v)
end
local function noise(x, seed) -- 0..1, smooth, along a line
  local i = floor(x)
  local t = x - i
  t = t * t * (3 - 2 * t)
  return hash(i, seed) * (1 - t) + hash(i + 1, seed) * t
end

-- where every clump goes: lists by layer of { frame, x, y, scale x, scale y, r, g, b, how light }. at(c, r): the letter in a cell of the pane,
-- also past its edges. hidden(c, r): the secret it is part of (an area of libs/room.lua), which is wood to the eye until it is found; what
-- grows over one is in a list of its own, by that area. shown(x, y): whether something runs there, in pixels of the world, that the moss
-- has to leave in sight. rest(): called often on the way, so that the work can be spread over many steps
function Moss.plan(p, at, hidden, shown, rest)
  rest = rest or function() end
  local of, out = OF[p.look], { haze = {}, trunks = {}, mist = {}, far = {}, branches = {}, haar = {}, mid = {}, ground = {} }
  if not of then return out end
  local X, Y = p.gx * COLS * CELL, p.gy * ROWS * CELL
  local solids, bares = {}, {}
  for r = -5, ROWS + 4 do
    solids[r], bares[r] = {}, {}
    for c = -5, COLS + 4 do
      local ch, h = at(c, r), hidden and hidden(c, r)
      solids[r][c] = ch == "#" or h ~= nil and h ~= false
      bares[r][c] = not h and (Thorns.is(ch) or BARE[ch]) or false
    end
  end
  local function solid(c, r) return solids[r][c] end
  local function bare(c, r) return bares[r][c] end
  local function put(layer, kind, x, y, scale, tint, light, blue, seed)
    if shown and LAYERS[layer] and not LAYERS[layer].lag and shown(x + X, y + Y) then return end
    local h = hash(x + X + seed, y + Y)
    out[layer] = out[layer] or {}
    local list, t = out[layer], of.tint
    list[#list + 1] = { kind[1] + floor(h * kind[2]), x, y, h * 7 % 1 > 0.5 and -scale or scale, scale, t[1] * light * tint[1], t[2] * light * tint[2], t[3] * (light * tint[3] + (blue or 0)), light }
  end
  -- how much moss there is at a place, 0..1: it comes in patches, with bare wood between
  local function patch(wx, wy) return max(0, min(1, (noise(wx / 190 + wy / 700, 31) * 0.6 + noise(wy / 170 + wx / 900, 37) * 0.4 - 0.5) / 0.12)) end
  local PLAIN, DUSK = { 1, 1, 1 }, { 0.8, 0.95, 1.1 }

  -- on the wood: deep under a top, less down a side, least up from an underside
  local STEP = 14
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do if solid(c, r) then
    rest()
    local up, down, left, right -- how many cells of wood until the air
    for k = 1, 3 do
      if not up and not solid(c, r - k) then up = k - 1 if bare(c, r - k) then up = nil break end end
    end
    if not solid(c, r + 1) then down = 0 elseif not solid(c, r + 2) then down = 1 end
    if not solid(c - 1, r) then left = 0 elseif not solid(c - 2, r) then left = 1 end
    if not solid(c + 1, r) then right = 0 elseif not solid(c + 2, r) then right = 1 end
    if down and bare(c, r + down + 1) then down = nil end
    if left and bare(c - left - 1, r) then left = nil end
    if right and bare(c + right + 1, r) then right = nil end
    local clear = true
    for dr = -1, 1 do for dc = -1, 1 do if bare(c + dc, r + dr) then clear = false end end end
    if clear and (up or down or left or right) then
      local secret
      if hidden then for dr = -1, 1 do for dc = -1, 1 do secret = secret or hidden(c + dc, r + dr) end end end
      local layer = secret or "ground"
      for i = 0, 2 do for j = 0, 2 do
        local n = hash((c + X / CELL) * 3 + i, (r + Y / CELL) * 3 + j)
        local dx, dy = (i + 0.5) * CELL / 3 + (n - 0.5) * 8, (j + 0.5) * CELL / 3 + (n * 13 % 1 - 0.5) * 8
        local x, y = c * CELL + dx, r * CELL + dy
        local wx, wy, light = x + X, y + Y, 0
        local much = patch(wx, wy)
        if much > 0 then
        if up then
          local d = (up * CELL + dy) / ((26 + 58 * noise(wx / 58, 3)) * of.thick * much)
          if d < 1 then light = 0.95 - 0.8 * d end
        end
        local side = min(left and left * CELL + dx or 999, right and right * CELL + CELL - dx or 999)
        local d = side / ((14 + 30 * noise(wy / 44, floor(wx / 300))) * of.thick * much)
        if d < 1 then light = max(light, 0.56 - 0.42 * d) end
        if down then
          d = (down * CELL + CELL - dy) / ((12 + 24 * noise(wx / 50, 9)) * of.thick * much)
          if d < 1 then light = max(light, 0.4 - 0.26 * d) end
        end
        if light > 0 then put(layer, CLUMP, x, y + 3, 0.62 + 0.3 * n, light < 0.45 and DUSK or PLAIN, light, 0, 1) end
        end
      end end
      if up == 0 then -- the lip that the frog walks on
        for i = 0, 2 do
          local x = c * CELL + (i + 0.5) * CELL / 3
          local n = hash(x + X, r + Y)
          if patch(x + X, r * CELL + Y) > 0.25 then put(layer, CLUMP, x + (n - 0.5) * 6, r * CELL + 7 + n * 3, 0.55 + 0.2 * n, PLAIN, 0.9 + 0.1 * n, 0, 2) end
        end
        if of.thick == 1 and patch((c + 0.5) * CELL + X, r * CELL + Y) > 0.5 and hash(c + X, r + Y + 5) < 0.09 then put(layer, STONE, (c + 0.5) * CELL, r * CELL + 18 + 12 * hash(c, r), 0.9, PLAIN, 0.6, 0, 3) end
      end
      if down == 0 then for i = 0, 1 do -- it hangs from the undersides
        local x = (c + (i + 0.5) / 2) * CELL
        local n = noise((x + X) / 70, 21) * 0.75 + hash(x + X, r) * 0.4
        if n > 0.35 and patch(x + X, r * CELL + Y) > 0.3 then put(layer, TASSEL, x, (r + 1) * CELL + 14 * n, 0.55 + 0.6 * n, DUSK, 0.5, 0, 4) end
      end end
    end
  end end end
  -- behind: along every floor and ceiling, higher in the corners, never at the end of a ledge
  local function mass(layer, kind, tassel, step, scale, tall, seed, fromLight, toLight, tint)
    for r = -1, ROWS do for i = floor(-CELL / step), floor((COLS + 1) * CELL / step) do
      local x = (i + 0.5) * step
      local c = floor(x / CELL)
      rest()
      for _, way in ipairs({ 1, -1 }) do -- 1: on the ground r, up; -1: under the wood r, down
        if solid(c, r) and not solid(c, r - way) then
          local room = 1
          while room < 12 and r - way * (room + 1) >= -5 and r - way * (room + 1) <= ROWS + 4 and not solid(c, r - way * (room + 1)) do room = room + 1 end
          local edge = 999 -- how far the end of the ledge, or the foot of a wall
          local wall = 999
          for k = 1, 4 do for _, s in ipairs({ -1, 1 }) do
            local q = c + s * k
            if q >= -5 and q <= COLS + 4 then
              local d = s > 0 and q * CELL - x or x - (q + 1) * CELL
              if solid(q, r - way) then wall = min(wall, d) elseif not solid(q, r) then edge = min(edge, d) end
            end
          end end
          local n = noise((x + X) / 130, seed + r + Y / CELL) * 0.7 + noise((x + X) / 47, seed + 5) * 0.3
          local high = tall * of.tall * (0.35 + 0.95 * n) * (way > 0 and 1 or 0.62) + 70 * of.tall * max(0, 1 - wall / 90)
          high = min(high, room * CELL * (0.36 + 0.34 * n)) * max(0, min(1, (edge - 8) / 80))
          if layer == "mid" and (bare(c, r - way) or bare(c - 1, r - way) or bare(c + 1, r - way)) then high = high * 0.25 end
          local base = (way > 0 and r or r + 1) * CELL
          local deep = 1 -- it goes on behind the wood, for when it slides
          while deep < 3 and solid(c, max(-5, min(ROWS + 4, r + way * deep))) do deep = deep + 1 end
          if high > 10 then
            for k = -floor(min(LAYERS[layer].rise, deep * CELL - 20) / step), floor(high / (step * 0.95)) do
              local t = max(0, k * step * 0.95 / high)
              local h = hash(i + X / step, k + r * 31 + seed)
              -- it swells here and hollows there, lit from above, so that it is no flat wall
              local wy = base - way * k * step + Y
              local lobe = noise((x + X) / (step * 3.4) + noise(wy / 60, seed + 2) * 1.5, floor(wy / (step * 3)) + seed) - noise((x + X) / (step * 3.4) + noise(wy / 60, seed + 2) * 1.5, floor(wy / (step * 3)) + 1 + seed)
              put(layer, kind, x + (h - 0.5) * step, base - way * (k * step * 0.95 + (h * 7 % 1) * 6), scale * (0.85 + 0.35 * h), tint,
                (way > 0 and fromLight + (toLight - fromLight) * t or fromLight + (toLight - fromLight) * 0.3) * (0.92 + 0.16 * h) * (1 + 0.3 * lobe), 0, seed)
            end
            if way < 0 and hash(i, r + seed) > 0.4 then put(layer, tassel, x, base + high + 14 * scale, scale * 0.95, tint, fromLight * 0.95, 0, seed + 1) end
          end
        end
      end
    end end
  end
  if not p.moonlit then mass("haze", FAR, FARTASSEL, 30, 1.8, 300, 20, 0.62, 1, { 0.86, 1.04, 1.12 }) end -- which would hide the moon
  mass("far", FAR, FARTASSEL, 24, 1.35, 165, 40, 0.2, 0.52, { 0.88, 1, 0.92 })
  if not p.boss then mass("mid", CLUMP, TASSEL, 17, 0.95, 60, 60, 0.2, 0.44, DUSK) end

  -- mist that lies on every floor: before the far masses, and again behind the dark one
  if not p.boss then for r = 0, ROWS do for i = 0, floor(COLS * CELL / 80) - 1 do
    local x = (i + hash(i + X, r + Y)) * 80
    local c = floor(x / CELL)
    if solid(c, r) and not solid(c, r - 1) and not solid(c, r - 2) and not solid(c, r - 3) then
      local h = hash(x + X, r + Y + 3)
      put("mist", CLUMP, x, r * CELL - 50, 4 + 2 * h, PLAIN, 1, 0, 70)
      if h > 0.4 then put("haar", CLUMP, x, r * CELL - 24, 3 + 2 * h, PLAIN, 1, 0, 71) end
    end
  end end end
  -- great trunks far off in the haze, from a floor up to the wood over it, or until they are lost in the mist
  for i = 0, 2 do
    local seed = p.gx * 23 + p.gy * 7 + i
    local c = 1 + i * 10 + floor(hash(seed, 14) * 8)
    local r = ROWS + 1
    while r > 7 and not (solid(c, r) and not solid(c, r - 1)) do r = r - 1 end
    local top = r - 1
    while top > -4 and not solid(c, top - 1) do top = top - 1 end
    local lost = not solid(c, top - 1)
    if not p.boss and not p.moonlit and r > 7 and r - top >= 6 and hash(seed, 15) < 0.75 then
      local x, y0, y1, wide = (c + 0.5) * CELL, r * CELL + 44, top * CELL - 44, 1.5 + 1.5 * hash(seed, 16)
      local n = floor((y0 - y1) / (wide * 5))
      for k = 0, n do
        local t = k / n
        local w = wide * (1 + 0.9 * max(0, 1 - t * 5) ^ 2 + 0.25 * (noise(t * 6, seed) - 0.5))
        put("trunks", BRANCH, x + 34 * math.sin(t * 2.6 + seed) + (noise(t * 5, seed + 1) - 0.5) * 24, y0 + (y1 - y0) * t, w, PLAIN, 1.5, 0, seed)
        out.trunks[#out.trunks][9] = 0
        if lost then out.trunks[#out.trunks][11] = min(1, (1 - t) * 1.6) ^ 2 end -- how much of it can be seen
      end
    end
  end

  -- twisted branches that fork on their way up from the floor, with moss on them
  local function branch(x0, y0, x1, y1, r0, r1, bow, seed, tint, crown)
    local long = math.sqrt((x1 - x0) ^ 2 + (y1 - y0) ^ 2)
    local n = floor(long / 5)
    for k = 0, n do
      local t = k / n
      local x = x0 + (x1 - x0) * t + bow * math.sin(t * math.pi) + 9 * math.sin(t * long / 38 + seed) * math.sin(t * math.pi)
      local y = y0 + (y1 - y0) * t
      local rad = (r0 + (r1 - r0) * t) * (0.86 + 0.28 * noise(t * long / 22, seed))
      put("branches", BRANCH, x, y, rad / 13, PLAIN, 0.9, 0, seed)
      out.branches[#out.branches][9] = 0 -- in the order they are laid
      local h = hash(k, seed)
      if h < 0.13 then put("branches", CLUMP, x, y - rad * 0.7, 0.4 + 0.3 * hash(k, seed + 1), tint, 0.42, 0, seed) elseif h > 0.94 then put("branches", TASSEL, x, y + 24, 0.6, tint, 0.36, 0, seed) end
    end
    if crown then for k = 0, 34 do -- the leaves at its end, darkest underneath
      local a, d, h = hash(k, seed + 2) * 2 * math.pi, math.sqrt(hash(k, seed + 3)), hash(k, seed + 4)
      local dy = math.sin(a) * d
      put("branches", CLUMP, x1 + math.cos(a) * d * 54, y1 + dy * 42, 0.7 + 0.35 * h, tint, 0.36 - 0.14 * dy, 0, seed)
      out.branches[#out.branches][9] = 0.36 - 0.14 * dy
    end end
  end
  for i = 0, 1 do
    local seed = p.gx * 17 + p.gy * 5 + i
    local c = 3 + i * 14 + floor(hash(seed, 4) * 10)
    local r = ROWS - 1
    while r > 7 and not (solid(c, r) and not solid(c, r - 1)) do r = r - 1 end
    local top = r - 1
    while top > -4 and not solid(c, top - 1) do top = top - 1 end
    local open = not solid(c, top - 1) -- nothing up there to grow into: it ends as a small tree, in thin tips under leaves
    if open then top = max(top, r - 11 - floor(hash(seed, 10) * 3)) end
    if not p.boss and r > 7 and r - top >= 6 and hash(seed, 5) < 0.8 * of.thick then
      local x, y0, y1, s = (c + 0.5) * CELL, r * CELL + 20, top * CELL - 20, hash(seed, 6) > 0.5 and 1 or -1
      local fork = y0 + (y1 - y0) * (0.35 + 0.2 * hash(seed, 7))
      branch(x, y0, x + s * 22, fork, 15, 11, -s * 14, seed * 3, DUSK)
      branch(x + s * 22, fork, x + s * (70 + 70 * hash(seed, 8)), y1, 10, open and 2 or 6, s * 26, seed * 3 + 1, DUSK, open)
      branch(x + s * 22, fork, x - s * (40 + 80 * hash(seed, 9)), y1, 9, open and 2 or 5, -s * 22, seed * 3 + 2, DUSK, open)
    end
  end

  for _, list in pairs(out) do rest(true) for i, v in ipairs(list) do v[10] = i end table.sort(list, function(a, b) if a[9] ~= b[9] then return a[9] < b[9] end return a[10] < b[10] end) end -- the light ones lie on top
  return out
end

local sheet, soft, dim, quads -- soft: the same picture, smoothed as it is drawn larger, for what is far away. dim: a little out of focus, for what is just behind
function Moss.new(p, at, hidden, shown) return setmetatable({ at = at, hidden = hidden, shown = shown, pane = p }, Moss) end

local function load()
  sheet, quads = love.graphics.newImage("sprites/places/moss.png"), {}
  sheet:setFilter("nearest", "nearest")
  soft, dim = Air.soften("sprites/places/moss.png", 2), Air.soften("sprites/places/moss.png", 1.1)
  local w, h = sheet:getDimensions()
  for i = 0, w / 64 * h / 64 - 1 do quads[i] = love.graphics.newQuad(i * 64 % w, floor(i * 64 / w) * 64, 64, 64, w, h) end
end

local SOFT, DIM, MIST = { haze = true, trunks = true, far = true }, { branches = true, mid = true }, { mist = 0.3, haar = 0.2 } -- what is out of focus, and how thick the mist is
local function lay(self, rest)
  local batches = {}
  for layer, list in pairs(Moss.plan(self.pane, self.at, self.hidden, self.shown, rest)) do if #list > 0 then
    rest(true)
    local b = love.graphics.newSpriteBatch(SOFT[layer] and soft or DIM[layer] and dim or MIST[layer] and Air.puff() or sheet, #list, "static")
    local l = LAYERS[layer]
    for _, v in ipairs(list) do
      rest()
      local x, y, k = v[2], v[3], SOFT[layer] and 1 - l.lag * 0.7 or 1 -- what is far off is smaller, too
      if l and l.lag then x, y = Air.put(l, x, y) end
      b:setColor(v[6], v[7], v[8], v[11] or 1)
      if MIST[layer] then
        local c = Air.FOG[self.pane.look]
        b:setColor(c[1], c[2], c[3], MIST[layer])
        b:add(x, y, 0, v[4], v[5] * 0.36, 32, 32)
      else b:add(quads[v[1]], floor(x + 0.5), floor(y + 0.5), 0, v[4] * k, v[5] * k, 32, 32) end
    end
    batches[layer] = b
  end end
  Brush.lay(batches, Brush.plan(self.pane, self.at, self.hidden, self.shown, rest), rest)
  Thicket.lay(batches, Thicket.plan(self.pane, self.at, self.hidden, self.shown, rest), self.pane.look, rest)
  -- the inside of the wood, and what more of it there is while a secret isn't found
  local at, hidden, secret = self.at, self.hidden, nil
  for r = 0, ROWS - 1 do for c = 0, COLS - 1 do secret = secret or hidden and hidden(c, r) or nil end end
  local now = Air.depths(function(c, r) return at(c, r) == "#" end, rest)
  self.inside = Air.inside(now, nil, rest)
  if secret then
    self.secret = secret
    self.over = Air.inside(Air.depths(function(c, r) return at(c, r) == "#" or hidden(c, r) ~= nil end, rest), now, rest)
  end
  self.batches = batches
end

-- lays it, once. budget: how many seconds it may take now, to go on at the next call; without one it is finished at once. Returns whether
-- there was something to do
function Moss:grow(budget)
  if self.batches then return false end
  if not OF[self.pane.look] then self.batches = {} return false end
  if not sheet then load() end
  self.work = self.work or coroutine.create(lay)
  local till, n = budget and love.timer.getTime() + budget, 0
  local function rest(now) -- now: a longer piece of work comes next
    n = n + 1
    if self.till and (now or n % 8 == 0) and love.timer.getTime() > self.till then coroutine.yield() end
  end
  self.till = till
  repeat
    local ok, err = coroutine.resume(self.work, self, rest)
    if not ok then error(err, 0) end
  until budget or self.batches
  if self.batches then self.work, self.born = nil, budget and love.timer.getTime() end
  return true
end

-- nothing is drawn of one that isn't grown yet. layer: one of LAYERS. ex, ey: how far the eye is from where the pane fills the view
function Moss:draw(layer, ex, ey)
  local b, l = self.batches and self.batches[layer], LAYERS[layer]
  if b and (not l.lag or Air.reaches(l, ex, ey)) then
    if l.fog then Air.begin(self.pane.look, l.fog) end
    -- the edge of a pane that has just been laid may already be in view, far off: it comes out of the haze
    local k = self.born and l.lag and min(1, (love.timer.getTime() - self.born) / 0.7) or 1
    love.graphics.setColor(l.bright, l.bright, l.bright, k)
    if l.lag then love.graphics.draw(b, Air.move(l, ex, ey)) else love.graphics.draw(b) end
    love.graphics.setShader()
    love.graphics.setColor(1, 1, 1)
  end
  if layer == "ground" and self.inside then Air.drawInside(self.inside, 1) end
end

-- what grows over the secrets that aren't found yet
function Moss:drawCovers()
  for a, b in pairs(self.batches or {}) do if type(a) == "table" and a.k < 1 then
    local k = LAYERS.ground.bright
    love.graphics.setColor(k, k, k, 1 - a.k)
    love.graphics.draw(b)
  end end
  if self.over and self.secret.k < 1 then Air.drawInside(self.over, 1 - self.secret.k) end
  love.graphics.setColor(1, 1, 1)
end

-- the color of the light in the haze behind a pane, or nil
function Moss.glow(p) return OF[p.look] and OF[p.look].glow end

Moss.LAYERS = LAYERS
return Moss

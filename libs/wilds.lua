-- The paint of the three levels past the great tree: the Tangle (woven twigs, burrows, drowned roots), the Flagmead (turf
-- over peat, the open sky, ditches, iris roots) and the Rushes (walls that are cattail stems, the paper nest, the water
-- below). Part of libs/terrain.lua, which hands over its tools (t) and gets back { STYLE, BACKS }. Like everything there it
-- is placed by world position alone, so that panes flow into each other, and may only use love.math and love.image.
return function(t)
  local ffi = require("ffi")
  local noise, floor, min, max, abs, sin, cos, sqrt, exp = love.math.noise, math.floor, math.min, math.max, math.abs, math.sin, math.cos, math.sqrt, math.exp
  local ramp, hash, clamp, clump, reach, moons = t.ramp, t.hash, t.clamp, t.clump, t.reach, t.moons
  local W, H, B, MW, M, folds = t.W, t.H, t.B, t.MW, t.M, t.folds
  local STYLE, BACKS = {}, {}

  local function shade(set, l) return set[clamp(floor(l + 0.5), 1, #set)] end
  local function round(f) return abs(f - 0.36) end -- how dark a round stem is across it, f 0..1, lit from the left

  ---------------------------------------------------------------- the ground

  -- fn(x, y, wx, wy, depth, under open air, to the left air, to the right, to the air below, grit) gives a color
  local function each(cv, job, sh, fn)
    local left, right, below = reach(sh)
    for y = 0, H - 1 do for x = 0, W - 1 do
      local i = (y + B) * MW + x + B
      if sh.solid[i] == 1 then
        local wx, wy = job.wx + x, job.wy + y
        cv:px(x, y, fn(wx, wy, sh.depth[i], sh.under[i], left[i], right[i], below[i], hash(wx, wy)))
      end
    end end
  end

  -- twigs bound along every edge, and behind them a thicket of others crossing, darker and darker
  local function weave(cv, job, sh, st)
    local layers = { { 0.55, 12, 3.4 }, { -0.7, 14, 3 }, { 1.32, 17, 2.6 }, { -0.12, 13, 2.4 } }
    each(cv, job, sh, function(wx, wy, d, u, a, b, down, grit)
      local q = min(a, b)
      local function twig(across, along, n) -- a bundle lying along an edge
        local v = across + sin(along * 0.045 + n) * 1.6 + noise(along * 0.02, n) * 3
        local id = floor(v / 3.7)
        local set = st.twigs[1 + floor(hash(id, floor(along / 190) + n) * #st.twigs)]
        return set, 1.7 + round(v / 3.7 - id) * 5 + (noise(along * 0.09, id * 3.1) - 0.5) * 1.6
      end
      if u > 0 and u <= 11 then
        local set, l = twig(u, wx, 1)
        if u <= 1.5 then return shade(st.top, 1 + grit * 1.4) elseif u <= 3 then return shade(st.top, 2.4 + grit) end
        return shade(set, l + u * 0.09)
      elseif q <= 9 then
        local set, l = twig(a < b and a or 9 - b, wy, 2)
        if q <= 1.5 then l = 6.5 elseif b < a then l = l + 1 end
        return shade(set, l)
      elseif down <= 8 then
        local set, l = twig(down, wx, 3)
        return shade(set, down <= 1.5 and 7 or l + 2)
      end
      local far = min(d, 46) / 46
      local shadow = 0
      for k, L in ipairs(layers) do
        local s, c = sin(L[1]), cos(L[1])
        local along = wx * c + wy * s
        local across = wy * c - wx * s + (noise(along * 0.009, k * 7.7) - 0.5) * 17
        local id = floor(across / L[2])
        local v = across - id * L[2] - L[3] * 1.6
        if hash(id, k * 31) < 0.8 then
          if abs(v) < L[3] then
            local set = st.twigs[1 + floor(hash(id, k + 60) * #st.twigs)]
            return shade(set, 2.2 + k * 0.62 + far * 1.5 + round((v + L[3]) / L[3] / 2) * 2.6 + shadow + (grit - 0.5) * 0.5)
          elseif v > 0 and v < L[3] + 2.4 then shadow = shadow + 0.8 end
        end
      end
      return grit > 0.985 and st.fleck[1] or shade(st.gap, 1 + far * 1.6 + grit * 0.6)
    end)
  end

  -- soil in layers, with stones and roots in it, and turf or trodden earth on top
  local function earth(cv, job, sh, st)
    each(cv, job, sh, function(wx, wy, d, u, a, b, down, grit)
      local q = min(a, b)
      if u > 0 then
        local fringe = st.fringe * (0.35 + hash(floor(wx / 2), 5) * 0.8 + noise(wx * 0.05, 7) * 0.5)
        if u <= 2 then return shade(st.turf, 1 + grit * 1.2 + (u > 1 and 0.7 or 0)) end
        if u <= fringe then return shade(st.turf, 2.4 + u / fringe * 3.4 + (hash(floor(wx / 2), 9) - 0.5) * 2) end
        if u <= fringe + 1.5 then return shade(st.body, 7) end
      end
      if min(q, down) <= 1.4 then return shade(st.body, 7) end
      -- roots, paler than the soil, thinner the deeper they go
      local n = noise(wx * 0.024, wy * 0.006, 41) - 0.5
      if abs(n) < 0.05 and d > 4 then
        local gx, gy = noise(wx * 0.024 + 0.024, wy * 0.006, 41) - 0.5 - n, noise(wx * 0.024, wy * 0.006 + 0.006, 41) - 0.5 - n
        local steep = sqrt(gx * gx + gy * gy) + 0.0012
        -- they go down: one that turns level thins out and ends
        local w = 3.4 * noise(wx * 0.012, wy * 0.008, 42) - 0.7 - 3 * max(0, 0.85 - abs(gx) / steep)
        local off = n / steep -- in pixels
        if abs(off) < w then return shade(st.root, 1.5 + abs(off / w + 0.3) * 2.2 + min(d, 50) / 50 * 2.2) end
      end
      -- stones
      local cx, cy = floor(wx / 27), floor(wy / 23)
      if hash(cx, cy) < st.stones * 1.7 * noise(wx * 0.004, wy * 0.006, 47) then
        local r = 2 + hash(cy, cx) ^ 2 * 7
        local dx, dy = (wx - (cx + 0.5) * 27 - (hash(cx, cy + 9) - 0.5) * 10) / r / 1.25, (wy - (cy + 0.5) * 23 - (hash(cx + 9, cy) - 0.5) * 8) / r
        local e = dx * dx + dy * dy
        if e < 1 and d > 3 then return shade(st.stone, 2.8 + dx * 1.2 + dy * 2.2 + min(d, 60) / 60 * 1.4 + (e > 0.75 and 0.8 or 0)) end
        if e < 1.5 and dy > 0 and d > 3 then return shade(st.body, 7) end
      end
      local layer = noise(wx * 0.006, wy * 0.055 + noise(wx * 0.012, 3) * 2, 43) - 0.5
      local l = 2.6 + min(d, 46) / 46 * 2.6 + layer * 3.4 + (noise(wx * 0.11, wy * 0.16, 44) - 0.5) * 1.6 + (grit - 0.5) * 1.1
      if q <= 5 then l = l + (a < b and -0.6 or 0.8) end
      if down <= 6 then l = l + 1 end
      return shade(st.body, l)
    end)
  end

  -- one stem of a stand, across: 0..wide, along: its length from any fixed point
  local function culm(st, id, across, wide, along, grit)
    local kind = hash(id, 17)
    local set = kind < st.dead and st.straw or st.green
    local gap = 58 + hash(id, 3) * 44
    local node = (along + hash(id, 4) * 100) % gap
    local f = across / wide
    local l = 1.5 + round(f) * 6 + (noise(across * 0.9, along * 0.012, id) - 0.5) * 1.6 + (grit - 0.5) * 0.4
    if node < 1.5 then l = l + 2 elseif node < 3.5 then l = l - 1.2 elseif node < 24 and f < 0.75 - node / 60 then l = l - 0.8 end -- the sheath of a leaf
    if f < 0.09 or f > 0.93 then l = 6.7 end
    return set, l
  end
  -- walls that are cattail stems standing side by side; a thin slab is a bundle of them, bent over and lying; on top of the
  -- stand (st.heads) whatever is wider than its stem is the brown head of one
  local function stems(cv, job, sh, st)
    each(cv, job, sh, function(wx, wy, d, u, a, b, down, grit)
      local wide, high = a + b - 1, u > 0 and u + down - 1 or 999
      if st.heads and wide > 22 and wide < 64 and (u == 0 or u < 200) then
        local f = a / wide
        if min(a, b) <= 1.4 then return shade(st.velvet, 7) end
        if u > 0 and u <= 2 then return shade(st.fluff, 1 + grit * 1.5) elseif u > 0 and u <= 5 then return shade(st.fluff, 2.5 + grit * 2) end
        return shade(st.velvet, 1.6 + round(f) * 5.4 + (hash(floor(wx / 2), floor(wy / 2)) - 0.5) * 1.3 + (noise(wx * 0.03, wy * 0.03, 5) - 0.5) + (down < 7 and 1.4 or 0))
      end
      if high <= 20 and wide > 22 then -- lying
        local v = u + sin(wx * 0.03) * 0.8
        local id = floor(v / 5.6)
        local set, l = culm(st, id + 40, v - id * 5.6, 5.6, wx, grit)
        if u <= 2 then return shade(st.fluff, 1.3 + grit * 1.6) end
        return shade(set, down <= 1.4 and 7 or l + u * 0.06)
      end
      if u > 0 and u <= 7 and wide > 22 then -- trodden litter over cut stems
        if u <= 2 then return shade(st.fluff, 1.3 + grit * 1.5) end
        return shade(st.straw, 2 + u * 0.5 + (noise(wx * 0.12, u * 0.6, 8) - 0.5) * 3)
      end
      local id = floor(wx / 8)
      local across = wx - id * 8
      local set, l = culm(st, id, across + 0.5, 8, wy, grit)
      if wide <= 22 then -- a wall of two: rounder, brighter
        if min(a, b) <= 1.2 then l = 6.7 end
        if u > 0 and u <= 2 then return shade(st.fluff, 1 + grit) end
      else
        l = l + min(max(0, d - 4), 40) / 40 * 2.4 + hash(id, 8) * 0.8
        if down <= 10 then l = l + 0.8 + (down < hash(id, 6) * 8 and 6 or 0) end
      end
      return shade(set, l)
    end)
  end

  -- wasps' paper: scales laid over each other, each in stripes of what was chewed for it; deep in, the comb
  local function paper(cv, job, sh, st)
    each(cv, job, sh, function(wx, wy, d, u, a, b, down, grit)
      if u > 0 and u <= 2 then return shade(st.edge, 1 + grit * 1.2) end
      if min(a, b, down) <= 1.4 then return shade(st.body, 7) end
      if d > 27 then -- the comb
        local row = floor(wy / 9)
        local x = (wx + row % 2 * 5.5) % 11 - 5.5
        local y = wy % 9 - 4.5
        local e = max(abs(x) * 0.9, abs(x) * 0.45 + abs(y))
        local lit = hash(floor((wx + row % 2 * 5.5) / 11), row)
        if e > 3.9 then return shade(st.body, 5 + (grit - 0.5)) end
        return lit > 0.9 and shade(st.glow, 1 + e * 0.7) or shade(st.comb, 1 + (3.9 - e) * 0.5 + grit * 0.5)
      end
      local sag = noise(wx * 0.012, wy * 0.012, 51) * 14
      local best, id, dist = nil, 0, 0
      for k = 0, 2 do -- the scale that lies on top here: the lowest row whose arc covers this point
        local row = floor((wy + sag) / 13) - k + 1
        local at = wx + (row % 2) * 15 + hash(row, 2) * 8
        local col = floor(at / 30)
        local dx, dy = (at - col * 30 - 15) / 19, ((wy + sag) - row * 13 + 9) / 25
        local r = sqrt(dx * dx + dy * dy)
        if r < 1 and dy > 0 then best, id, dist = true, row * 57 + col, r break end
      end
      if not best then return shade(st.body, 5.6 + grit) end
      local band = floor(dist * 11 + noise(wx * 0.09, wy * 0.09, id) * 2.4)
      local tone = hash(band, id)
      local l = 2.2 + tone * 2.1 + (1 - dist) * 1.6 + min(d, 27) / 27 * 1.4 + (grit - 0.5) * 0.6
      if dist > 0.93 then l = 1.4 elseif dist > 0.86 then l = l - 0.5 end
      if b < a and b < 9 then l = l + 1 end
      return shade(tone > 0.8 and st.stain or st.body, l)
    end)
  end

  local WINE, UMBER, OLIVE = ramp("#cf8f84 #a8625e #7f444b #5d303d #432333 #2f1a2a #1f1322"), ramp("#c0a07a #94724f #6e5140 #503a35 #3a2a2d #291e25 #1b151d"), ramp("#a8a678 #7f8257 #5e6446 #464c3b #333a33 #252b2a #191d21")
  local TWIGTOP = ramp("#f0d2a8 #d2a67c #a5735a")
  STYLE.tops = { paint = weave, twigs = { WINE, UMBER, WINE, OLIVE }, top = TWIGTOP, gap = ramp("#2a1a2b #211524 #18101d"), fleck = ramp("#7d8a4c") }
  STYLE.thicket = { paint = weave, twigs = { WINE, UMBER, UMBER, OLIVE }, top = ramp("#dcc09c #b8906e #8c6350"), gap = ramp("#241826 #1c131f #140e18"), fleck = ramp("#66743f") }
  STYLE.burrow = { paint = earth, body = ramp("#a87f5c #86614a #69493e #503636 #3c282e #2b1d25 #1c131a"), turf = ramp("#d8b488 #b48c64 #8c684e #6c4e42 #503a38 #3c2b2e"), root = ramp("#c8a47c #9c7658 #745344 #543c38 #3c2b2e"),
    stone = ramp("#a49a90 #7f756f #605856 #474145 #332f36"), stones = 0.34, fringe = 5 }
  STYLE.drowned = { paint = earth, body = ramp("#7f8a80 #627069 #4b5959 #38454b #29343d #1d262f #131a22"), turf = ramp("#b4c4a4 #8ea288 #6c8272 #50645e #3c4e4e #2c3b40"), root = ramp("#b0a894 #867e74 #625e5e #46464c #32343c"),
    stone = ramp("#8c9a98 #6c7a7c #525f64 #3c484f #2c363e"), stones = 0.24, fringe = 7 }
  STYLE.flags = { paint = earth, body = ramp("#9a7c58 #7c6048 #60493d #493735 #37292e #281e27 #1a141d"), turf = ramp("#dcea9c #aecb70 #7fa556 #577d47 #3c5c3f #2a4237"), root = ramp("#d8c49c #a89070 #7a6654 #584a44 #403638"),
    stone = ramp("#b4aa94 #8c8476 #6a645e #4e4a4c #38363c"), stones = 0.2, fringe = 13 }
  STYLE.ditch = { paint = earth, body = ramp("#7e7a66 #636253 #4c4e47 #3a3e3f #2b3036 #1f242b #141820"), turf = ramp("#c0cf98 #92a874 #6b8459 #4c6449 #364b3e #263832"), root = ramp("#c8bea0 #988f78 #6e695c #4e4d49 #37393b"),
    stone = ramp("#94968a #72766e #565b58 #404648 #2f353a"), stones = 0.3, fringe = 10 }
  STYLE.roots = { paint = earth, body = ramp("#8f7560 #70594d #564341 #413337 #30262e #221b25 #15111a"), turf = ramp("#d6c4a4 #ac9680 #82705f #60524c #46393d #332a31"), root = ramp("#eee2c8 #c2b29a #8f8376 #665d5c #494449"),
    stone = ramp("#a09a94 #7a7472 #5a5659 #423f46 #302e36"), stones = 0.16, fringe = 5 }
  STYLE.bank = { paint = earth, body = ramp("#86765c #69604e #514b43 #3d3a3a #2d2c32 #202129 #14161d"), turf = ramp("#ccd894 #9cb26c #728a52 #506845 #394e3c #283a32"), root = ramp("#ccbc94 #9a8c70 #706656 #504b46 #393739"),
    stone = ramp("#9c9a8a #7a786c #5c5b56 #444547 #323439"), stones = 0.22, fringe = 11 }
  local GREEN, STRAW = ramp("#a8bc82 #7c9666 #587550 #3f5a44 #2d443a #1f312f #132023"), ramp("#ecd49a #c4a46c #977c52 #6e5a42 #4e4038 #362d2d #211c22")
  local FLUFF = ramp("#f4e6bc #d8c08c #ac9264 #7e6a4c")
  STYLE.stand = { paint = stems, lump = 0.12, green = GREEN, straw = STRAW, dead = 0.22, fluff = FLUFF }
  STYLE.heads = { paint = stems, lump = 0.12, heads = true, green = GREEN, straw = STRAW, dead = 0.3, fluff = FLUFF, velvet = ramp("#c08a5c #966244 #714638 #533232 #3c252b #2a1b23 #1a121a") }
  STYLE.straw = { paint = stems, lump = 0.12, green = ramp("#c8b884 #9c8e64 #756a4e #554d40 #3d3834 #2a282a #1a1a1f"), straw = STRAW, dead = 0.7, fluff = FLUFF }
  STYLE.under = { paint = earth, body = ramp("#5e7870 #48605e #364b4e #283a41 #1d2c35 #142029 #0d161f"), turf = ramp("#a4c49c #7a9f84 #587c6c #3f5e58 #2d4748 #203438"), root = ramp("#a8b094 #7c8674 #58645c #3e4a4a #2c363a"),
    stone = ramp("#7e9492 #5f7476 #46595e #334349 #243137"), stones = 0.26, fringe = 8 }
  STYLE.nest = { paint = paper, body = ramp("#d8d2c4 #b0aaa0 #8a857f #68646a #4b4852 #343340 #21202b"), stain = ramp("#d8c4a0 #b09a7c #88765f #66584f #4a4044 #353039 #221f28"), edge = ramp("#f4eedc #d4ccba #a8a094"),
    comb = ramp("#3a3238 #2c262e #201c25 #17141c"), glow = ramp("#ffd890 #dc9c54 #96623c #5c3c30") }

  ---------------------------------------------------------------- the distance

  -- a gradient down the world: from its first row of panes, over so many of them
  local function sky(cv, job, set, from, rows, wild)
    local n, top = #set, job.at((50 + from) * H)
    local tall = job.at((50 + from + rows) * H) - top
    for y = -M, H + M - 1 do for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local l = 1 + (wy - top) / tall * (n - 1) + (noise(wx * 0.005, wy * 0.018, 2) - 0.5) * (wild or 2) + (hash(wx, wy) - 0.5) * 0.55
      cv:px(x, y, shade(set, l))
    end end
  end
  -- great slow clouds with the light on their heads
  local function clouds(cv, job, lit, body, cut, a)
    local function at(x, y) return noise(x * 0.0042, y * 0.0105, 5) * 0.62 + noise(x * 0.014, y * 0.028, 6) * 0.27 + noise(x * 0.05, y * 0.08, 7) * 0.11 end
    for y = -M, H + M - 1 do for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local c = at(wx, wy)
      if c > cut then
        local edge = at(wx - 3, wy - 9)
        local k = clamp((c - cut) * 9, 0, 1) * a
        if hash(wx, wy) < 0.35 + k then cv:px(x, y, edge < cut and lit or body, edge < cut and min(0.8, k + 0.35) or k) end
      end
    end end
  end
  local function stars(cv, job, c)
    for y = -M, H + M - 1 do for x = -M, W + M - 1 do local h = hash(job.wx + x, job.wy + y) if h > 0.9991 then cv:px(x, y, c, 0.35 + (h - 0.9991) * 600) end end end
  end
  -- one narrow leaf
  local function leaf(cv, x, y, a, len, c1, c2)
    local dx, dy = cos(a), sin(a)
    for q = 0, len do
      cv:px(x + dx * q, y + dy * q, c1)
      if q > 0 and q < len - 1 then cv:px(x + dx * q, y + dy * q + 1, c2) end
    end
  end
  -- fn(k, x) for everything planted every gap pixels that can reach the pane
  local function planted(job, gap, margin, seed, fn)
    for k = floor((job.wx - margin - M) / gap), floor((job.wx + W + margin + M) / gap) do fn(k, (k + 0.5 + (hash(k, seed) - 0.5) * 0.8) * gap - job.wx) end
  end
  local function scattered(job, gap, margin, seed, fn)
    margin = margin + M
    for gy = floor((job.wy - margin) / gap), floor((job.wy + H + margin) / gap) do for gx = floor((job.wx - margin) / gap), floor((job.wx + W + margin) / gap) do
      fn(gx, gy, (gx + hash(gx, gy + seed)) * gap - job.wx, (gy + hash(gy, gx + seed * 3)) * gap - job.wy)
    end end
  end
  -- a spider's old web, only where the light catches it
  local function web(cv, x0, y0, r, s, c)
    local n = 11
    for k = 1, n do local a = k / n * 6.283 + hash(k, s) * 0.3
      for q = 0, r * (0.8 + hash(k, s + 1) * 0.4) do if q % 3 ~= 0 then cv:px(x0 + cos(a) * q, y0 + sin(a) * q, c, 0.32) end end
      local b = (k + 1) / n * 6.283 + hash(k % n + 1, s) * 0.3
      for ring = 1, 6 do local q = r * (0.16 + ring * 0.12)
        if hash(k * 7 + ring, s) < 0.82 then for m = 0, 9 do local f = m / 9 local sag = 1 - sin(f * 3.14) * 0.1
          cv:px(x0 + (cos(a) * (1 - f) + cos(b) * f) * q * sag, y0 + (sin(a) * (1 - f) + sin(b) * f) * q * sag, c, 0.3) end end
      end
    end
  end

  -- the Tangle's open air: shrubs arching over one another, and stems wound round each other going up through it all
  function BACKS.tops(cv, job)
    local set = ramp("#46497a #565387 #6d6093 #8c719a #b0889c #d2a69c #efd6b2")
    if job.depth == 1 then
    sky(cv, job, set, 0, 3.3)
    moons(cv, job, set)
    clouds(cv, job, set[7], set[5], 0.56, 0.4)
    stars(cv, job, set[7])
    scattered(job, 330, 560, 3, function(gx, gy, x, y) -- her threads, from nowhere to nowhere
      if hash(gx, gy + 5) < 0.55 then local len, dy = 240 + hash(gx, gy + 6) * 260, (hash(gx, gy + 7) - 0.5) * 190
        for q = 0, len do local f = q / len
          local yy = y + dy * f + sin(f * 3.14) * 24
          cv:px(x + q, yy, set[7], q % 23 == 0 and 0.75 or 0.22)
        end end
    end)
    end
    local base = job.at(53.15 * H) - job.wy
    for n, L in ipairs({
      { gap = 92, h = 250, w = 70, r = 1.6, wood = ramp("#8a7090 #7a6386"), leaf = ramp("#8f8f9c #81838f #747684 #686a7b #5f6073 #57586b #505164") },
      { gap = 150, h = 330, w = 110, r = 2.6, wood = ramp("#6e5070 #5b4163"), leaf = ramp("#7b8a72 #6a7a69 #5b6a61 #4e5b5a #445052 #3c474b #353f46") },
      { gap = 250, h = 420, w = 160, r = 4, wood = ramp("#6a3c4c #4c2c40"), leaf = ramp("#7c8f58 #66794d #526445 #42523e #354338 #2b3733 #232d2d") },
    }) do if job.depth == n + 1 then
      planted(job, L.gap, 230, n * 13, function(k, x0)
        local h = L.h * (0.6 + 0.6 * hash(k, n * 17))
        for s = 0, 8 do
          local lean, tall = (s / 8 - 0.5) * 2 + (hash(k, s + n * 19) - 0.5) * 0.4, h * (0.65 + 0.35 * hash(k * 3 + s, n))
          local function at(f) return x0 + lean * L.w * f ^ 1.5, base - tall * sin(f * (1.5 + abs(lean) * 0.6)) end
          cv:stroke(at, L.r, 0.6, L.wood, floor(tall * 0.8))
          for m = 5, 14 do local x, y = at(m / 14)
            if m > 6 then
              for q = 0, 2 + n * 2 do
                local a, r = hash(q + m * 9, k * 7 + s) * 6.283, hash(q, m + s * 5 + k) * (5 + n * 4)
                local tone = min(5, 1 + floor(hash(q, k + m) * 2.2 + (sin(a) + 1) * 1.1))
                leaf(cv, x + cos(a) * r * 1.4, y + sin(a) * r, 0.5 + (hash(q + 3, m + k) - 0.5) * 1.6 + (cos(a) < 0 and 2.1 or 0), 4 + n * 1.7, L.leaf[tone], L.leaf[tone + 2])
              end
            else leaf(cv, x, y, (m % 2 == 0 and -0.4 or 3.5), 5 + n * 2, L.leaf[2], L.leaf[4]) end
          end
        end
      end)
    end end
    if job.depth < 5 then return end
    -- the great stems: five vines wound into one
    local greens = ramp("#8a9c60 #6f8252 #566847 #3c4a3a")
    local wood = ramp("#8a5a58 #6e4349 #54323f #402734 #301e2c #231723")
    planted(job, 620, 160, 71, function(k, x0)
      for y = -M, H + M - 1 do
        local wy = job.wy + y
        local mid = x0 + sin(wy * 0.0065 + k) * 16
        local strands = {}
        for s = 1, 5 do local a = wy * (0.016 + s * 0.0004) + s * 1.257 + k strands[s] = { cos(a), sin(a), s } end
        table.sort(strands, function(p, q) if p[1] ~= q[1] then return p[1] < q[1] end return p[3] < q[3] end)
        for _, s in ipairs(strands) do
          local cx, r = mid + s[2] * 15, 7 + s[3] * 0.7 + (noise(wy * 0.03, s[3] * 9 + k) - 0.5) * 3
          for x = floor(cx - r), floor(cx + r) do
            local f = (x - cx + r) / r / 2
            cv:px(x, y, shade(wood, 2.6 + round(f) * 5 - s[1] * 0.9 + (noise((x - cx) * 0.5, wy * 0.03, s[3]) - 0.5) * 2))
          end
        end
        if floor(wy) % 13 == 0 then local side = hash(floor(wy), k) > 0.5 and 1 or -1
          for m = 0, 5 do leaf(cv, mid + side * (17 + m * 3), y + (hash(floor(wy), m) - 0.5) * 16, (side > 0 and 0.4 or 2.7) + (hash(m, floor(wy)) - 0.5) * 1.2, 11, greens[1 + m % 3], greens[4]) end
        end
      end
    end)
  end

  -- inside the shrubs: stem behind arching stem, and the last light coming through violet
  function BACKS.thicket(cv, job)
    local haze = ramp("#94708a #7e6079 #685069 #54415a #43354c #352b3f #292333")
    if job.depth == 1 then sky(cv, job, haze, 2.6, 6, 3) end
    for n, L in ipairs({
      { gap = 46, r = 1.5, len = 170, wood = ramp("#7f6a84 #705c78"), leaf = ramp("#8a8a8c #74767d") },
      { gap = 70, r = 3, len = 250, wood = ramp("#6b4f66 #573f58 #48344b"), leaf = ramp("#76805f #5b6553") },
      { gap = 122, r = 6, len = 330, wood = ramp("#6d3f48 #52303f #3c2434 #2c1b29"), leaf = ramp("#75824a #525f3e") },
    }) do if job.depth == n + 1 then
      scattered(job, L.gap, L.len + 20, n * 11, function(gx, gy, x, y)
        local dir, len = hash(gx, gy + n * 23) > 0.5 and 1 or -1, L.len * (0.6 + 0.5 * hash(gx, gy + n * 29))
        local rise, bow = 0.35 + hash(gx, gy + n * 31) * 0.8, 0.5 + hash(gx, gy + n * 37) * 0.7
        local function at(f) return x + dir * len * f, y - len * rise * f + len * bow * f * f + sin(f * 9 + gx) * 3 end
        local thick = L.r * (0.6 + 0.5 * hash(gy, gx))
        cv:stroke(function(f) return at(0.3 - 0.3 * f) end, thick, 0.6, L.wood, floor(len * 0.3)) -- thin at both ends: nothing is seen to hold it
        cv:stroke(function(f) return at(0.3 + 0.7 * f) end, thick, 0.6, L.wood, floor(len * 0.6))
        if n > 1 then for side = -1, 1, 2 do local bx, by = at(0.5 + side * 0.12) -- shoots standing up off it
          cv:stroke(function(f) return bx + dir * side * f * 14, by - f * (30 + 40 * hash(gx + side, gy)) end, thick * 0.4, 0.5, L.wood, 40) end end
        for m = 1, 15 do if hash(m + gx * 5, gy + n) < 0.75 then
          local lx, ly = at(m / 15)
          local a = m % 2 == 0 and -0.9 or 1.1
          leaf(cv, lx, ly, dir > 0 and a or 3.14 - a, 4 + n * 2.6 * hash(m, gx), L.leaf[1], L.leaf[2])
          if n > 1 then leaf(cv, lx, ly, dir > 0 and -a * 0.8 or 3.14 + a * 0.8, 3 + n * 2, L.leaf[2], L.leaf[2]) end
        end end
      end)
      if n == 2 then scattered(job, 250, 90, 91, function(gx, gy, x, y) if hash(gx, gy + 92) < 0.4 then web(cv, x, y, 34 + hash(gy, gx) * 34, gx * 5 + gy, ramp("#d8cfd8")[1]) end end) end
    end end
  end

  -- under the ground: the far wall of a hollow, and roots coming down through it. p: haze (7 steps), roots = { gap, w, set, wander }
  local function under(p) return function(cv, job)
    if job.depth == 1 then
    for y = -M, H + M - 1 do for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local l = 3.7 + (noise(wx * 0.006, wy * 0.014, 2) - 0.5) * 4.6 + (noise(wx * 0.012, wy * 0.07, 3) - 0.5) * 2 + (hash(wx, wy) - 0.5) * 0.7
      local cx, cy = floor(wx / 44), floor(wy / 36)
      if hash(cx, cy + 3) < 0.3 then
        local r = 4 + hash(cy, cx) * 8
        local dx, dy = (wx - (cx + 0.5) * 44) / r / 1.3, (wy - (cy + 0.5) * 36) / r
        local e = dx * dx + dy * dy
        if e < 1 then l = 3.2 + dx + dy * 1.6 elseif e < 1.4 and dy > 0 then l = l + 1.2 end
      end
      cv:px(x, y, shade(p.haze, l))
    end end
    end
    for n, L in ipairs(p.roots) do if job.depth == n + 2 then
      planted(job, L.gap, 150, n * 13, function(k, x0)
        local seed = k * 3.7 + n
        local function mid(wy) return x0 + (noise(wy * 0.0042, seed) - 0.5) * L.wander + (noise(wy * 0.017, seed + 50) - 0.5) * L.w * 1.2 end
        for y = -M, H + M - 1 do
          local wy = job.wy + y
          local r = L.w * (0.45 + 1.1 * noise(wy * 0.004, seed + 20)) - 0.2 * L.w
          local x1 = mid(wy)
          if r > 0.4 then for x = floor(x1 - r), floor(x1 + r) do
            cv:px(x, y, shade(L.set, 1.3 + round((x - x1 + r) / r / 2) * 5 + (noise((x - x1) * 0.4, wy * 0.035, seed) - 0.5) * 2 + (floor(wy * 0.12 + seed) % 7 == 0 and 0.7 or 0)))
          end end
        end
        for b = floor((job.wy - 130 - M) / 62), floor((job.wy + H + M) / 62) do -- rootlets, out and down
          local by = (b + hash(b, k + n)) * 62
          local dir, len = hash(b * 3, k + n) > 0.5 and 1 or -1, (30 + 70 * hash(b, k * 5 + n)) * (0.5 + n * 0.25)
          local x1 = mid(by)
          cv:stroke(function(f) return x1 + dir * len * f ^ 0.8 * 0.7, by - job.wy + len * f ^ 1.6 + sin(f * 8 + b) * 2 end, L.w * 0.3, 0.5, L.set, floor(len))
        end
      end)
      if p.mist then for y = -M, H + M - 1 do for x = -M, W + M - 1 do
        local m = 0.16 + (noise((job.wx + x) * 0.008, (job.wy + y) * 0.02, n * 5) - 0.5) * 0.4
        if m > 0.03 then cv:px(x, y, p.mist, m) end
      end end end
    end end
  end end
  BACKS.burrow = under({ haze = ramp("#6b5148 #5a4440 #4a3839 #3c2e33 #30252c #261d25 #1d161e"), roots = {
    { gap = 58, w = 2, wander = 90, set = ramp("#7a6054 #66504a #544140") }, { gap = 130, w = 5, wander = 120, set = ramp("#8a6a55 #6c5047 #503b3b #3b2c31") } } })
  BACKS.drowned = under({ haze = ramp("#5d7f83 #4d6d74 #3f5b65 #334a56 #293c48 #20303b #18252f"), mist = ramp("#6c9092")[1], roots = {
    { gap = 50, w = 3, wander = 120, set = ramp("#66858a #56727a #48616a") }, { gap = 105, w = 7, wander = 170, set = ramp("#55666c #44535b #35434c #2a353f") }, { gap = 190, w = 15, wander = 130, set = ramp("#5a4e58 #453c48 #342f3a #26232d #1c1b24") } } })
  BACKS.roots = under({ haze = ramp("#5b4b4d #4b3e43 #3d333a #312931 #272129 #1e1a22 #16131b"), roots = {
    { gap = 46, w = 2.2, wander = 70, set = ramp("#8d8078 #756962 #5d5350") }, { gap = 112, w = 6, wander = 70, set = ramp("#b8ab98 #94887c #6f6562 #514a4c") }, { gap = 270, w = 15, wander = 90, set = ramp("#e2d6bc #b9ac98 #8d8278 #665d5d #484247") } } })

  -- a stand of tall stems with long leaves. p: haze, from, rows (what it fades over), foot (the world height it ends at),
  -- layers = { gap, w, set, leaf (how many leaves), head, broken }, curtain (a ramp: roots and grass from above), shafts
  local moonlight = {} for i = 1, 7 do moonlight[i] = ramp("#eef2d8")[1] end
  local function stand(p) return function(cv, job)
    local woods = job.woods or { from = p.from, to = p.from + p.rows - 1 }
    local h0 = job.at((50 + woods.from) * H)
    local foot = p.foot and 1e9 or job.at((50 + woods.to) * H) + H - 44
    if job.depth == 1 then
    sky(cv, job, p.haze, woods.from + (p.shift or 0), p.over or (woods.to - woods.from + 1), 2.6)
    moons(cv, job, moonlight)
    if p.shafts then for y = -M, H + M - 1 do for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local s = noise((wx + wy * 0.45) * 0.014, 5.5) - 0.62
      if s > 0 then cv:px(x, y, p.haze[1], min(0.7, s * 4) * clamp(1.3 - (wy - job.at(56 * H)) / (1.7 * H), 0.1, 1)) end
    end end end
    end
    for n, L in ipairs(p.layers) do if job.depth == n + 1 then
      planted(job, L.gap, 170, n * 13, function(k, x0)
        local top = h0 - 60 + hash(k, n * 17) ^ 2 * (p.short or 260)
        if p.foot then top = -1e9 end
        local tilt = (hash(k, n * 19) - 0.5) * (L.broken and 0.16 or 0.07)
        local function mid(wy) return x0 + tilt * ((wy - h0) % 1600 - 500) + (noise(wy * 0.004, k + n * 9) - 0.5) * L.w * 3 end
        for y = max(-M, floor(top - job.wy)), min(H + M - 1, foot - job.wy) do
          local wy = job.wy + y
          local x1, r = mid(wy), L.w * 0.5 * clamp((wy - top + 4) / 70, 0.15, 1)
          local node = (wy + hash(k, n) * 90) % (64 + n * 14)
          for x = floor(x1 - r), floor(x1 + r) do
            cv:px(x, y, shade(L.set, 1.2 + round((x - x1 + r + 0.01) / (2 * r + 0.02)) * 5 + (node < 1.5 and 2 or node < 4 and -0.6 or 0) + hash(k, 5) * 0.8))
          end
        end
        local step = 480 / L.leaf
        for b = floor((job.wy - 200 - M) / step), floor((job.wy + H + 240 + M) / step) do
          local by = (b + hash(b, k + n * 7)) * step
          if by > top + 30 and by < foot - 20 then
            local dir, len = hash(b * 5, k + n) > 0.5 and 1 or -1, (46 + 60 * hash(b, k * 3 + n)) * (0.6 + n * 0.4)
            local x1, fall = mid(by), 0.35 + hash(b, k + 70) * 1.1
            if L.broken and hash(b, k + 80) < 0.35 then -- snapped, its end hanging
              cv:stroke(function(f) return x1 + dir * len * 0.8 * f, by - job.wy - len * (f < 0.4 and f * 0.7 or 0.28 - (f - 0.4) * 1.5) end, L.w * 0.26, 0.6, L.set, floor(len * 1.4))
            else
              cv:stroke(function(f) return x1 + dir * len * 0.55 * f ^ 1.3, by - job.wy - len * 1.5 * f + len * fall * 1.3 * f * f * f end, L.w * 0.34, 0.5, L.set, floor(len * 1.3))
            end
          end
        end
        if L.head and not p.foot and hash(k, n + 90) < 0.75 then
          local x1 = mid(top)
          cv:stroke(function(f) return x1, top - job.wy - 14 * f end, 0.7, 0.5, L.set, 14)
          cv:ball(x1, top - job.wy + 8 + n * 4, L.w * 0.75 + 0.6, 8 + n * 5, L.head)
        end
      end)
      if p.curtain then
        planted(job, 7 - n, 4, n * 41, function(k, x)
          for gy = floor((job.wy - 130 - M) / 160), floor((job.wy + H + M) / 160) do
            if noise(k * 0.045, gy * 3.1, n) > 0.52 then
              local y0, len = (gy + hash(floor(k / 9), gy)) * 160 - job.wy, 20 + 90 * hash(k, gy + n) ^ 1.6
              for q = 0, len do cv:px(x + sin(q * 0.05 + k) * 1.5, y0 + q, p.curtain[clamp(4 - n + floor(q / len * 2), 1, #p.curtain)], 0.85) end
            end
          end
        end)
      end
      local thick = p.mist or 0.5
      for y = -M, H + M - 1 do for x = -M, W + M - 1 do -- mist between them, thicker down by the water
        local wx, wy = job.wx + x, job.wy + y
        local m = clamp(1 - (foot - wy) / 260, 0, 1) * thick + 0.06 + (noise(wx * 0.008, wy * 0.025, n * 5) - 0.5) * 0.34
        if m > 0.03 then cv:px(x, y, p.haze[3], min(m * (1.2 - n * 0.25), 0.55)) end
      end end
    end end
  end end
  local HEAD = ramp("#8a6a50 #6c5044 #523c3a #3c2c30")
  BACKS.stand = stand({ from = 1, rows = 5, haze = ramp("#a8c4a4 #7fa294 #5f8480 #48696b #365358 #294147 #1e3238"), layers = {
    { gap = 15, w = 2.4, leaf = 3, set = ramp("#7d9e90 #6b8b82 #5b7873"), head = ramp("#7c8478 #6a726a") },
    { gap = 31, w = 4.6, leaf = 4, set = ramp("#66856a #527059 #405b4c #334a42"), head = ramp("#7c6c58 #64564a #504540") },
    { gap = 84, w = 9, leaf = 6, set = ramp("#5e7a4c #48623f #354c37 #273a30 #1b2b28"), head = HEAD } } })
  BACKS.straw = stand({ from = 1, rows = 5, haze = ramp("#b8bc9c #94a08c #76867c #5c6e6c #48595c #374649 #29363b"), layers = {
    { gap = 19, w = 2.4, leaf = 3, set = ramp("#9ca08a #888e7d #757c70"), broken = true, head = ramp("#8c887a #78756a") },
    { gap = 40, w = 5, leaf = 4, set = ramp("#a89a70 #8a7f60 #6e6652 #565046"), broken = true, head = HEAD },
    { gap = 105, w = 9, leaf = 5, set = ramp("#b89c62 #91794f #6c5b42 #4d4238 #353030"), broken = true, head = HEAD } } })
  BACKS.bank = stand({ from = 0, rows = 5, over = 4, haze = ramp("#a4c4b4 #7ea4a0 #60878a #4a6d74 #395660 #2c444d #20343c"), short = 420, layers = {
    { gap = 22, w = 2.4, leaf = 4, set = ramp("#7d9e94 #6c8c86 #5c7976"), head = ramp("#7c8478 #6a726a") },
    { gap = 52, w = 4, leaf = 6, set = ramp("#66886c #52725a #405c4c #334b42"), head = ramp("#7c6c58 #64564a #504540") } } })
  BACKS.under = stand({ from = 6, rows = 2, foot = true, shift = 0, over = 2.4, shafts = true, haze = ramp("#5f9a92 #467e7e #346469 #274e56 #1c3b45 #142c36 #0e2029"), layers = {
    { gap = 26, w = 3, leaf = 1, set = ramp("#4c8480 #3f7070 #345e60") },
    { gap = 60, w = 6, leaf = 1, set = ramp("#3f6a5e #31564f #254442 #1b3436") },
    { gap = 170, w = 12, leaf = 2, set = ramp("#3b5a44 #2c4638 #1f342f #152625 #0f1c1e") } }, mist = 0 })
  BACKS.ditch = stand({ from = 3, rows = 4, haze = ramp("#9db8a4 #7a9890 #5f7c7b #4a6467 #384f55 #2b3f46 #203138"), curtain = ramp("#8a8a72 #6c6f60 #52584f #3e4543"), layers = {
    { gap = 30, w = 3.4, leaf = 5, set = ramp("#7f9c88 #6c8879 #5b756b") },
    { gap = 64, w = 6, leaf = 7, set = ramp("#6b8a5c #557149 #425a40 #334836") },
    { gap = 150, w = 10, leaf = 8, set = ramp("#64803e #4c6636 #384e31 #28392b #1c2a25") } } })

  -- over the heads of the reeds: the moon, and the tops of the stand going on as far as there is light
  function BACKS.heads(cv, job)
    local set = ramp("#2f4a66 #3c5f78 #51798a #6d9698 #92b4a4 #bed0b0 #eef0d0")
    if job.depth == 1 then
    sky(cv, job, set, -0.1, 1.25)
    moons(cv, job, set)
    clouds(cv, job, set[7], set[5], 0.55, 0.45)
    if job.wy < 50.6 * H then stars(cv, job, set[7]) end
    end
    local rows = {
      { y = 128, gap = 5, r = 1, len = 6, head = ramp("#86a098 #7a948f"), stem = ramp("#7a9890 #6f8c86"), fill = 0.5 },
      { y = 158, gap = 9, r = 1.7, len = 10, head = ramp("#74807a #66716d"), stem = ramp("#64837c #58756f"), fill = 0.55 },
      { y = 196, gap = 16, r = 2.6, len = 17, head = ramp("#7d6c5c #675850 #524745"), stem = ramp("#537263 #446054"), fill = 0.6 },
      { y = 246, gap = 34, r = 4.4, len = 28, head = ramp("#8a6448 #6c4c3e #523a36 #3c2b2e"), stem = ramp("#4e6a48 #3c5440 #2d4137"), fill = 0.35 },
    }
    for n, L in ipairs(rows) do if job.depth == n + 1 then
      planted(job, L.gap, 60, n * 13, function(k, x0)
        local top = 50 * H + L.y + (noise(k * 0.13, n * 5) - 0.5) * 46 + (hash(k, n * 17) - 0.5) * 24 - job.wy
        local tilt = 0.05 + (hash(k, n * 19) - 0.5) * 0.14
        for y = max(-M, floor(top)), H + M - 1 do
          local r = max(0.5, L.r * 0.42)
          for x = floor(x0 - tilt * (y - top) - r), floor(x0 - tilt * (y - top) + r) do cv:px(x, y, L.stem[x > x0 - tilt * (y - top) and 2 or 1]) end
        end
        if top > -60 and top < H + 60 then
          if hash(k, n * 23) < 0.8 then
            cv:stroke(function(f) return x0 + tilt * 10 * f, top - L.len * 0.7 * f end, 0.7, 0.5, L.stem, floor(L.len))
            cv:ball(x0 - tilt * L.len * 0.5, top + L.len * 0.5, L.r, L.len * 0.5, L.head)
          end
          for b = 1, 2 do local dir, len = b == 1 and 1 or -1, L.len * (2 + hash(k, b) * 2)
            cv:stroke(function(f) return x0 + dir * len * 0.5 * f ^ 1.4, top + len * 1.2 - len * 1.5 * f + len * 0.7 * f ^ 3 end, L.r * 0.4, 0.5, L.stem, floor(len)) end
        end
      end)
      local line = 50 * H + L.y + 26
      for y = max(-M, floor(line - job.wy)), H + M - 1 do for x = -M, W + M - 1 do
        local m = clamp((job.wy + y - line) / 90, 0, 1) * L.fill + (noise((job.wx + x) * 0.01, (job.wy + y) * 0.03, n) - 0.5) * 0.2
        if m > 0.02 then cv:px(x, y, set[4 - floor(n / 2)], m) end
      end end
    end end
  end

  -- inside the nest: the sheets of its walls curving away, lit from somewhere behind them
  function BACKS.nest(cv, job)
    local wall, warm = ramp("#75706c #625e5e #504d50 #403e44 #323139 #26262e #1c1c24"), ramp("#ffd48a #e0a45c #aa7448 #74523f #4a3b3c")
    if job.depth > 1 then return folds(cv, job, wall, { { depth = 3, gap = 110, w = 11, up = 1 }, { depth = 5, gap = 330, w = 19, up = -1 } }) end
    for y = -M, H + M - 1 do for x = -M, W + M - 1 do
      local wx, wy = job.wx + x, job.wy + y
      local sag = noise(wx * 0.004, wy * 0.004, 51) * 60
      local row = floor((wy + sag) / 58)
      local at = wx + row % 2 * 80
      local col = floor(at / 160)
      local dx, dy = (at - col * 160 - 80) / 80, ((wy + sag) - row * 58) / 58
      local edge = dy - (1 - dx * dx) * 0.55 -- each sheet hangs in a bow over the next
      if edge > 0.3 then row = row + 1 end
      local fold = edge > 0.3 and edge - 0.3 or edge + 0.7
      local band = noise((wy + sag - (1 - dx * dx) * 32) * 0.22, wx * 0.008, row)
      local l = 2.4 + fold * 2.8 + (band - 0.5) * 2 + (hash(wx, wy) - 0.5) * 0.5
      if edge > 0.3 and edge < 0.34 then l = 1.6 elseif edge <= 0.3 and edge > 0.24 then l = 6.6 end
      cv:px(x, y, shade(wall, l))
      local g = noise(wx * 0.0065, wy * 0.0075, 53) - 0.5
      if g > 0 then cv:px(x, y, shade(warm, l * 0.7), min(0.9, g * 4.5)) end
    end end
  end

  -- the Flagmead: a sky as wide as it is, and stalks going up into it out of the grass
  function BACKS.flags(cv, job)
    local set = ramp("#3c66a6 #4b80bc #629ccd #82b9d8 #a6d3dc #cde8da #fbf8dc")
    if job.depth == 1 then
    sky(cv, job, set, -0.2, 3)
    stars(cv, job, set[7])
    moons(cv, job, set)
    clouds(cv, job, set[7], set[6], 0.52, 0.6)
    end
    local ground = job.at(52 * H)
    for n, L in ipairs({ { y = 128, a = 30, c = ramp("#86bcc6 #7ab0bd") }, { y = 146, a = 24, c = ramp("#66a199 #5b938f") } }) do if job.depth == 2 then -- the far trees
      for x = -M, W + M - 1 do local wx = job.wx + x
        local top = ground + L.y - noise(wx * 0.013, n * 7) * L.a - abs(sin(wx * 0.07 + noise(wx * 0.02, n) * 9)) * 9 - noise(wx * 0.2, n) * 4
        for y = max(-M, floor(top - job.wy)), H + M - 1 do cv:px(x, y, L.c[(hash(wx, job.wy + y) > 0.6 or job.wy + y < top + 3) and 1 or 2]) end
      end
    end end
    local gold = ramp("#fff0a0 #f0cc58 #c89a3c")
    for n, L in ipairs({
      { y = 158, gap = 3, len = 16, r = 0.5, set = ramp("#93b688 #84a87e #769a76"), iris = 0.05 },
      { y = 178, gap = 4, len = 30, r = 0.8, set = ramp("#7ca262 #6a915a #587f52"), iris = 0.07 },
      { y = 206, gap = 7, len = 52, r = 1.4, set = ramp("#668f48 #527842 #40623c #304c36"), iris = 0.09 },
      { y = 250, gap = 15, len = 92, r = 2.4, set = ramp("#547a3a #416434 #304e30 #233c2c"), iris = 0.12 },
    }) do if job.depth == max(3, n + 1) then
      for x = -M, W + M - 1 do for y = max(-M, floor(ground + L.y - 4 + noise((job.wx + x) * 0.04, n) * 8 - job.wy)), H + M - 1 do
        cv:px(x, y, shade(L.set, 2 + (job.wy + y - ground - L.y) / 40 + hash(job.wx + x, job.wy + y))) end end
      planted(job, L.gap, 60, n * 13, function(k, x0)
        local y0, len = ground + L.y + 8 - job.wy, L.len * (0.55 + 0.7 * noise(k * 0.09, n * 3))
        if y0 > -20 and y0 - len < H + 20 then
          local lean = 0.12 + (hash(k, n * 17) - 0.5) * 0.7
          cv:stroke(function(f) return x0 + lean * len * f * f, y0 - len * f end, L.r, 0.5, L.set, floor(len))
          if hash(k, n * 19) < L.iris then
            local x, y = x0 + lean * len, y0 - len
            for q = -1, 1 do cv:ball(x + q * L.r * 1.7, y + abs(q) * L.r * 1.3, L.r * 1.2 + 0.7, L.r * 1.6 + 0.8, gold) end
          end
        end
      end)
    end end
    if job.depth ~= 4 then return end
    -- the tall ones: they go up through every pane of the sky, fewer the higher
    local pale = ramp("#c4c89c #98a882 #72886c #546c5c")
    planted(job, 118, 90, 77, function(k, x0)
      local top = ground + 60 - hash(k, 78) ^ 1.3 * 2.7 * H
      local function mid(wy) return x0 + (noise(wy * 0.0028, k) - 0.5) * 70 end
      for y = max(-M, floor(top - job.wy)), H + M - 1 do
        local x, r = mid(job.wy + y), min(2.4, 0.6 + (job.wy + y - top) * 0.006)
        for q = floor(x - r), floor(x + r) do cv:px(q, y, shade(pale, 1.6 + (q - x + r) / (2 * r) * 2.2)) end
      end
      for b = floor((job.wy - 90 - M) / 95), floor((job.wy + H + 90 + M) / 95) do local by = (b + hash(b, k)) * 95
        if by > top + 60 then local dir, len, x = hash(b, k + 9) > 0.5 and 1 or -1, 40 + hash(b, k + 8) * 50, mid(by)
          cv:stroke(function(f) return x + dir * len * 0.6 * f ^ 1.2, by - job.wy - len * f + len * 0.8 * f ^ 3 end, 1.9, 0.5, pale, floor(len)) end
      end
      local x, y = mid(top), top - job.wy
      if y > -40 and y < H + 40 then
        if hash(k, 79) < 0.5 then -- a clock of seeds
          for s = 1, 46 do local a, r = s * 2.4, 13 * sqrt(s / 46) for q = r * 0.3, r, 2 do cv:px(x + cos(a) * q, y + sin(a) * q, set[7], 0.3) end cv:px(x + cos(a) * r, y + sin(a) * r, set[7], 0.9) end
        else -- a plume of grass
          for s = 0, 13 do local d = s % 2 == 0 and 1 or -1 cv:stroke(function(f) return x + d * 9 * f + f * 4, y + s * 4 - 10 + f * f * 8 end, 1.2, 0.5, pale, 9) end
        end
      end
    end)
  end

  return STYLE, BACKS
end

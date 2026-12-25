-- The air between the layers of the first level, which makes them look far from one another: what is far fades into a pale fog and loses its
-- lines, what is close to the eye is out of focus, and the inside of the wood falls to black, so that the ground is no flat slab.
local Air = {}

local CELL, COLS, ROWS = 32, 30, 20
-- the fog's color, by look
Air.FOG = { canopy = { 0.36, 0.66, 0.5 }, boughs = { 0.32, 0.64, 0.54 }, trunk = { 0.22, 0.42, 0.48 } }
-- how black the inside of the wood gets, and between which depths (pixels from the air) it gets there
Air.SHADE = { dark = 0.94, from = 20, to = 92 }

-- how far something d pixels off is drawn, that may be at most far off: it slows down toward that
function Air.slide(d, far)
  d = d / far
  return math.floor(far * d / math.sqrt(1 + d * d) + 0.5)
end

-- the picture at path, blurred once and for all. reach: how far, in its own pixels
function Air.soften(path, reach)
  local lg = love.graphics
  local img = lg.newImage(path)
  img:setFilter("linear", "linear")
  local w, h = img:getDimensions()
  local blur = lg.newShader([[
    uniform vec2 reach;
    vec4 effect(vec4 color, Image t, vec2 at, vec2 screen) {
      vec4 sum = vec4(0.0);
      float all = 0.0;
      for (int y = -3; y <= 3; y++) for (int x = -3; x <= 3; x++) {
        float k = exp(-float(x * x + y * y) / 4.5);
        vec4 c = Texel(t, at + reach * vec2(float(x), float(y)) / 3.0);
        sum += vec4(c.rgb * c.a, c.a) * k;
        all += k;
      }
      return vec4(sum.rgb / max(sum.a, 0.001), sum.a / all);
    }]])
  local canvas = lg.newCanvas(w, h, { dpiscale = 1 })
  lg.push("all")
  lg.reset()
  lg.setCanvas(canvas)
  lg.setBlendMode("replace", "premultiplied")
  blur:send("reach", { reach / w, reach / h })
  lg.setShader(blur)
  lg.draw(img)
  lg.pop()
  local out = lg.newImage(canvas:newImageData())
  out:setFilter("linear", "linear")
  return out
end

-- what every layer's shader ends with. fog: its color, and how much of it lies before the layer
Air.EFFECT = [[
  uniform vec4 fog;
  vec4 effect(vec4 color, Image t, vec2 at, vec2 screen) {
    vec4 c = Texel(t, at) * color;
    return vec4(mix(c.rgb, fog.rgb, fog.a), c.a);
  }]]
local shader
function Air.begin(look, much, sway)
  shader = shader or love.graphics.newShader(Air.EFFECT)
  local s, c = sway or shader, Air.FOG[look]
  s:send("fog", { c[1], c[2], c[3], much or 0 })
  love.graphics.setShader(s)
end

-- a round, soft puff, to lay the mist of
local puff
function Air.puff()
  if puff then return puff end
  local d = love.image.newImageData(64, 64)
  d:mapPixel(function(x, y)
    local r = math.min(1, math.sqrt((x - 31.5) ^ 2 + (y - 31.5) ^ 2) / 31)
    return 1, 1, 1, (1 - r * r) ^ 2
  end)
  puff = love.graphics.newImage(d)
  puff:setFilter("linear", "linear")
  return puff
end

-- how far from the air every half cell of a pane lies, in pixels: a list by [row][column], 0 to 2 * ROWS and COLS, at the corners of the
-- half cells. solid(c, r): whether a cell is wood, from -5 on to 4 past the edges
local HALF = CELL / 2
function Air.depths(solid, rest)
  local d, far = {}, 999
  local r0, r1, c0, c1 = -8, 2 * ROWS + 8, -8, 2 * COLS + 8
  for r = r0, r1 do
    rest()
    d[r] = {}
    for c = c0, c1 do
      -- a corner lies in the air if any of the cells around it does
      local a, b, e, f = math.floor((c - 1) / 2), math.floor(c / 2), math.floor((r - 1) / 2), math.floor(r / 2)
      d[r][c] = solid(a, e) and solid(b, e) and solid(a, f) and solid(b, f) and far or 0
    end
  end
  local S, D = HALF, HALF * 1.414
  for r = r0, r1 do rest() for c = c0, c1 do
    local up, v = d[r - 1], d[r][c]
    if v > 0 then
      if up then v = math.min(v, up[c] + S, (up[c - 1] or far) + D, (up[c + 1] or far) + D) end
      d[r][c] = math.min(v, (d[r][c - 1] or far) + S)
    end
  end end
  for r = r1, r0, -1 do rest() for c = c1, c0, -1 do
    local down, v = d[r + 1], d[r][c]
    if v > 0 then
      if down then v = math.min(v, down[c] + S, (down[c - 1] or far) + D, (down[c + 1] or far) + D) end
      d[r][c] = math.min(v, (d[r][c + 1] or far) + S)
    end
  end end
  return d
end
local function shade(v)
  local t = math.max(0, math.min(1, (v - Air.SHADE.from) / (Air.SHADE.to - Air.SHADE.from)))
  return t * t * (3 - 2 * t)
end
-- the black inside of a pane's wood. beside: the depths as they are now, where this is only what more there is while a secret is still wood
function Air.inside(depths, beside, rest)
  local w, h = 2 * COLS + 1, 2 * ROWS + 1
  local data = love.image.newImageData(w, h)
  for r = 0, h - 1 do
    rest()
    for c = 0, w - 1 do
      local a = shade(depths[r][c]) * Air.SHADE.dark
      if beside then a = 1 - (1 - a) / (1 - shade(beside[r][c]) * Air.SHADE.dark) end
      data:setPixel(c, r, 0.012, 0.022, 0.03, math.max(0, a))
    end
  end
  local img = love.graphics.newImage(data)
  img:setFilter("linear", "linear")
  return img
end
function Air.drawInside(img, k)
  love.graphics.setColor(1, 1, 1, k)
  love.graphics.draw(img, -HALF / 2, -HALF / 2, 0, HALF)
  love.graphics.setColor(1, 1, 1)
end

return Air

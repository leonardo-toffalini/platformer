-- The air between the layers of the first level, which makes them look far from one another: what is far fades into a pale fog and loses its
-- lines, what is close to the eye is out of focus, and the inside of the wood falls to black, so that the ground is no flat slab.
local Air = {}

local CELL, COLS, ROWS = 32, 30, 20
-- the fog's color, by look
Air.FOG = { canopy = { 0.36, 0.66, 0.5 }, boughs = { 0.32, 0.64, 0.54 }, trunk = { 0.22, 0.42, 0.48 } }
-- how black the inside of the wood gets, and between which depths (pixels from the air) it gets there
Air.SHADE = { dark = 0.72, from = 110, to = 265 }

-- Every layer stands at one distance from the eye, as before a real camera: the whole of it goes by at one speed, whatever the frog does and
-- in whichever pane. lag is that distance: at 0 it goes with the ground, at 0.4 it does 0.6 of the way, at -0.4 it does 1.4. up: the same up and
-- down. So a layer is drawn together (or spread out) toward the middle of its pane, just enough that it goes on into the next one without a
-- step. Works out how far off its place a piece can be while it is in view: drift to the sides, rise up and down
function Air.depth(l)
  local lag, up = math.abs(l.lag), math.abs(l.up)
  l.drift = math.ceil(COLS * CELL / 2 * lag / (l.lag > 0 and 1 - lag or 1 + lag))
  l.rise = math.ceil(ROWS * CELL / 2 * up / (l.up > 0 and 1 - up or 1 + up))
  return l
end
-- where in the layer something stands that belongs to x, y of the pane. What is before the frog keeps its height, to frame the view
function Air.put(l, x, y)
  local mx, my = COLS * CELL / 2, ROWS * CELL / 2
  return mx + (1 - l.lag) * (x - mx), l.up > 0 and my + (1 - l.up) * (y - my) or y
end
-- how far the layer is moved. ex, ey: how far the eye is from where the pane fills the view
function Air.move(l, ex, ey) return math.floor(l.lag * ex + 0.5), math.floor(l.up * ey + 0.5) end
-- whether any of a pane's part of the layer can be in view
function Air.reaches(l, ex, ey)
  return math.abs(ex) * (1 - l.lag) < COLS * CELL / 2 * (2 - l.lag) + 200 and math.abs(ey) * (1 - l.up) < ROWS * CELL / 2 * (2 - l.up) + 200
end

-- the picture at path, blurred once and for all. reach: how far, in its own pixels. fade: GLSL that says how much is left of a pixel at p
-- picture: a path, or what love.image.newImageData gave for one. small: kept at this part of its size, which is enough for what is well out of
-- focus and much quicker; the quads for the whole picture fit it too
function Air.soften(picture, reach, fade, small)
  local lg = love.graphics
  local img = lg.newImage(picture)
  img:setFilter("linear", "linear")
  local w, h = img:getDimensions()
  local blur = lg.newShader([[
    uniform vec2 reach;
    float left(vec2 p) { ]] .. (fade or "return 1.0;") .. [[ }
    vec4 effect(vec4 color, Image t, vec2 at, vec2 screen) {
      vec4 sum = vec4(0.0);
      float all = 0.0;
      for (int y = -3; y <= 3; y++) for (int x = -3; x <= 3; x++) {
        float k = exp(-float(x * x + y * y) / 4.5);
        vec4 c = Texel(t, at + reach * vec2(float(x), float(y)) / 3.0);
        sum += vec4(c.rgb * c.a, c.a) * k;
        all += k;
      }
      return vec4(sum.rgb / max(sum.a, 0.001), sum.a / all * left(screen));
    }]])
  local cw, ch = math.ceil(w * (small or 1)), math.ceil(h * (small or 1))
  local canvas = lg.newCanvas(cw, ch, { dpiscale = 1 })
  lg.push("all")
  lg.reset()
  lg.setCanvas(canvas)
  lg.setBlendMode("replace", "premultiplied")
  blur:send("reach", { reach / w, reach / h })
  lg.setShader(blur)
  lg.draw(img, 0, 0, 0, cw / w, ch / h)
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
function Air.begin(look, much, sway) -- look: or a color
  shader = shader or love.graphics.newShader(Air.EFFECT)
  local s, c = sway or shader, type(look) == "table" and look or Air.FOG[look]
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
-- half cells. solid(c, r): whether a cell is wood, also past the edges. pad: how many half cells past them, 8 if not given
local HALF = CELL / 2
function Air.depths(solid, rest, pad)
  local d, far = {}, 999
  pad = pad or 8
  local r0, r1, c0, c1 = -pad, 2 * ROWS + pad, -pad, 2 * COLS + pad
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

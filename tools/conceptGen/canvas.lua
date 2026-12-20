-- A picture for concept art: pixels with a color, lit by soft lights like the game's (libs/lighting.lua), and still water
-- that mirrors what is above it. s is the size of a drawn pixel: 2 for scenery, 1 for creatures, as in the game.
local ffi = require("ffi")
local noise, floor, min, max, sin, cos, sqrt, abs = love.math.noise, math.floor, math.min, math.max, math.sin, math.cos, math.sqrt, math.abs
local Cv = {}
Cv.__index = Cv

local function hex(s) return { tonumber(s:sub(2, 3), 16) / 255, tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255 } end
local function ramp(s) local t = {} for h in s:gmatch("#%x+") do t[#t + 1] = hex(h) end return t end -- light to dark
local function clamp(v, a, b) return max(a, min(b, v)) end
local function hash(a, b) local v = sin(a * 127.1 + (b or 0) * 311.7) * 43758.5453 return v - floor(v) end
Cv.hex, Cv.ramp, Cv.clamp, Cv.hash = hex, ramp, clamp, hash

function Cv.new(W, H)
  local n = W * H
  return setmetatable({ W = W, H = H, s = 2, c = ffi.new("float[?]", n * 3), lum = ffi.new("float[?]", n), on = ffi.new("uint8_t[?]", n), lights = {}, glows = {} }, Cv)
end

-- a: how much it covers; lum: how much of its own light it has (1 = the lights around it don't matter)
function Cv:px(x, y, c, a, lum)
  local s, W, H = self.s, self.W, self.H
  x, y, a, lum = floor(x) * s, floor(y) * s, a or 1, lum or 0
  for yy = max(0, y), min(H - 1, y + s - 1) do for xx = max(0, x), min(W - 1, x + s - 1) do
    local i = yy * W + xx
    if self.on[i] == 0 then a = 1 end
    for k = 0, 2 do self.c[i * 3 + k] = self.c[i * 3 + k] * (1 - a) + c[k + 1] * a end
    self.lum[i] = self.lum[i] * (1 - a) + lum * a
    self.on[i] = 1
  end end
end
function Cv:ball(cx, cy, rx, ry, rmp, lum)
  for y = floor(cy - ry), floor(cy + ry + 1) do for x = floor(cx - rx), floor(cx + rx + 1) do
    local u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
    if u * u + v * v <= 1 then
      self:px(x, y, rmp[clamp(floor((0.45 + 0.28 * u + 0.5 * v + (hash(x, y) - 0.5) * 0.1) * #rmp) + 1, 1, #rmp)], 1, lum)
    end
  end end
end
function Cv:stroke(f, r0, r1, rmp, n, lum)
  for i = 0, n or 40 do
    local t = i / (n or 40)
    local x, y = f(t)
    local r = r0 + (r1 - r0) * t
    if r <= 0.8 then self:px(x, y, rmp[2], 1, lum) else self:ball(x, y, r, r, rmp, lum) end
  end
end
-- lights and glows are placed in screen pixels
function Cv:light(x, y, r, c, glow, gc) self.lights[#self.lights + 1] = { x, y, r, c } if glow then self:glow(x, y, glow, gc or c) end end
function Cv:glow(x, y, r, c, k) self.glows[#self.glows + 1] = { x, y, r, c, k or 1 } end

-- a creature drawn with tools/bugKit.lua; x, y: where its origin goes
function Cv:kit(b, x, y, flip, lum)
  local s = self.s self.s = 1
  for k, h in pairs(b.px) do
    local bx, by = k % b.w - b.ox, floor(k / b.w) - b.oy
    self:px(x + (flip and -bx or bx), y + by, hex(h), b.a[k], type(lum) == "function" and lum(h) or lum)
  end
  self.s = s
end
-- a cell of an image on disk
function Cv:sprite(img, sx, sy, w, h, x, y, flip)
  local s = self.s self.s = 1
  for yy = 0, h - 1 do for xx = 0, w - 1 do
    local r, g, b, a = img:getPixel(sx + xx, sy + yy)
    if a > 0.1 then self:px(x + (flip and w - 1 - xx or xx), y + yy, { r, g, b }, a) end
  end end
  self.s = s
end

-- the lit picture, as floats
function Cv:render(ambient)
  local W, H = self.W, self.H
  local out, L = ffi.new("float[?]", W * H * 3), ffi.new("float[?]", W * H * 3)
  for i = 0, W * H - 1 do for k = 0, 2 do L[i * 3 + k] = ambient[k + 1] end end
  local function soft(list, buf, power)
    for _, l in ipairs(list) do
      local lx, ly, r, c, a = l[1], l[2], l[3], l[4], l[5] or 1
      for y = max(0, floor(ly - r)), min(H - 1, floor(ly + r)) do for x = max(0, floor(lx - r)), min(W - 1, floor(lx + r)) do
        local d = sqrt((x - lx) ^ 2 + (y - ly) ^ 2) / r
        if d < 1 then
          local v, i = (1 - d) ^ power * a, (y * W + x) * 3
          buf[i], buf[i + 1], buf[i + 2] = buf[i] + c[1] * v, buf[i + 1] + c[2] * v, buf[i + 2] + c[3] * v
        end
      end end
    end
  end
  soft(self.lights, L, 1.35)
  for i = 0, W * H - 1 do for k = 0, 2 do
    local l, u = min(1.5, L[i * 3 + k]), self.lum[i]
    out[i * 3 + k] = self.c[i * 3 + k] * (l * (1 - u) + u)
  end end
  soft(self.glows, out, 2.4)
  return out
end

-- still water from y = level down: what is above it, upside down, darker and drawn out, with a few slow ripples
function Cv:water(out, level, x0, x1, tint)
  local W, H = self.W, self.H
  for y = level, H - 1, 2 do
    local d = y - level
    for x = x0, x1 - 1, 2 do
      local wob = (noise(x * 0.004, y * 0.05, 5) - 0.5) * (4 + d * 0.16) + sin(d * 0.32 + noise(x * 0.006, 2) * 9) * min(5, d * 0.035)
      local sx = clamp(floor((x + wob) / 2) * 2, x0, x1 - 1)
      local r, g, b = 0, 0, 0
      for q = 0, 3 do -- drawn out downward
        local sy = clamp(level - 2 - floor(d * 1.04 / 2) * 2 + q * 4, 0, level - 2)
        local i = (sy * W + sx) * 3
        r, g, b = r + out[i] / 4, g + out[i + 1] / 4, b + out[i + 2] / 4
      end
      local k = 0.74 - 0.34 * d / (H - level)
      local line = noise(x * 0.006 + 3, y * 0.21, 9)
      local glint = line > 0.8 and (line - 0.8) * 0.5 or 0
      r, g, b = r * k * 0.86 + tint[1] + glint * 0.5, g * k * 0.95 + tint[2] + glint * 0.75, b * k + tint[3] + glint * 0.8
      if d < 2 then r, g, b = r + 0.1, g + 0.14, b + 0.15 end
      for yy = y, min(H - 1, y + 1) do for xx = x, min(W - 1, x + 1) do
        local i = (yy * W + xx) * 3
        out[i], out[i + 1], out[i + 2] = r, g, b
      end end
    end
  end
end

-- lays another lit canvas over this picture where it has been drawn on
function Cv.over(out, cv, lit)
  for i = 0, cv.W * cv.H - 1 do
    if cv.on[i] == 1 then for k = 0, 2 do out[i * 3 + k] = lit[i * 3 + k] end end
  end
end
function Cv:save(out, path)
  local W = self.W
  local img = love.image.newImageData(W, self.H)
  img:mapPixel(function(x, y)
    local i = (y * W + x) * 3
    return min(1, max(0, out[i])), min(1, max(0, out[i + 1])), min(1, max(0, out[i + 2])), 1
  end)
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString()) f:close()
  print("wrote " .. path)
end
return Cv

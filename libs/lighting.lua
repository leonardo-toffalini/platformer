-- Moody 2D lighting: the world is drawn to a canvas, then multiplied by a light map
-- that starts at a dim ambient colour and has soft coloured lights added to it.
-- Bright glows are added on top afterwards so flames read as light sources.
local Lighting = {}
Lighting.__index = Lighting

-- Light sources taken from map tiles, keyed by tile index (gid - 1). Offsets are tile pixels.
local tileLights = {
  [48] = { ox = 8, oy = 3, radius = 230, color = { 1.6, 0.82, 0.34 }, flicker = 0.14, glow = 30, glowColor = { 1, 0.55, 0.2 }, embers = true },
  [46] = { ox = 8, oy = 10, radius = 150, color = { 1.4, 1.0, 0.5 }, flicker = 0.06, glow = 26, glowColor = { 1, 0.7, 0.3 } },
  [50] = { ox = 8, oy = 11, radius = 90, color = { 0.35, 1.2, 1.2 }, flicker = 0.04, glow = 16, glowColor = { 0.4, 1, 0.95 } },
  [47] = { ox = 8, oy = 8, radius = 70, color = { 0.55, 0.75, 0.25 }, flicker = 0.3, glow = 12, glowColor = { 0.8, 1, 0.4 } },
}

-- the lights of a painted level (libs/terrain.lua), by their character in the layout. y offsets are screen pixels
local placeLights = {
  T = { oy = -40, radius = 210, color = { 1.45, 0.95, 0.45 }, flicker = 0.06, glow = 30, glowColor = { 1, 0.72, 0.32 } },
  L = { oy = -14, radius = 230, color = { 1.25, 0.95, 0.5 }, flicker = 0.05, glow = 30, glowColor = { 1, 0.75, 0.35 } },
  m = { oy = -14, radius = 120, color = { 0.35, 1.15, 1.05 }, flicker = 0.03, glow = 20, glowColor = { 0.4, 1, 0.9 } },
  -- far cradles among the willows, from the furthest to the nearest
  far1 = { oy = 6, radius = 50, color = { 0.4, 0.24, 0.1 }, flicker = 0.02, glow = 14, glowColor = { 0.6, 0.38, 0.16 } },
  far2 = { oy = 8, radius = 64, color = { 0.55, 0.32, 0.13 }, flicker = 0.02, glow = 20, glowColor = { 0.8, 0.5, 0.2 } },
  far3 = { oy = 11, radius = 80, color = { 0.7, 0.4, 0.16 }, flicker = 0.02, glow = 28, glowColor = { 0.9, 0.58, 0.24 } },
  c = { oy = -22, radius = 170, color = { 0.95, 1.1, 0.4 }, flicker = 0.12, glow = 26, glowColor = { 0.75, 1, 0.35 } },
}

local function makeGradient(size, power)
  local data = love.image.newImageData(size, size)
  local r = size / 2
  for y = 0, size - 1 do
    for x = 0, size - 1 do
      local d = math.sqrt((x + 0.5 - r) ^ 2 + (y + 0.5 - r) ^ 2) / r
      local a = math.max(0, 1 - d) ^ power
      data:setPixel(x, y, 1, 1, 1, a)
    end
  end
  local img = love.graphics.newImage(data)
  img:setFilter("linear", "linear")
  return img
end

function Lighting.new(w, h, ambient)
  local self = setmetatable({}, Lighting)
  self.w, self.h = w, h
  self.ambient = ambient or { 0.3, 0.34, 0.46 }
  self.scene = love.graphics.newCanvas(w, h)
  -- an HDR light map lets lights push lit areas brighter than the raw art
  local fmt = love.graphics.getCanvasFormats()["rgba16f"] and "rgba16f" or "normal"
  self.lightmap = love.graphics.newCanvas(w, h, { format = fmt })
  self.compose = love.graphics.newShader([[
    uniform Image lightmap;
    uniform vec3 ambient;
    uniform vec2 size;
    uniform float waterY; // still water from here down, wherever the scene was left see-through; past the screen: none
    uniform float time;
    vec3 lit(Image tex, vec2 uv) {
      vec4 c = Texel(tex, uv);
      vec3 l = min(Texel(lightmap, uv).rgb * 2.0, vec3(1.45)); // stored at half scale: colours clamp at 1
      // light scattered by the swamp haze, so even near-black areas get a warm pool
      vec3 haze = max(l - ambient, 0.0) * 0.1;
      return c.rgb * l + haze;
    }
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 sc) {
      vec3 c = lit(tex, uv);
      float solid = Texel(tex, uv).a;
      vec2 p = floor(uv * size / 2.0) * 2.0 + 1.0;
      float d = p.y - waterY;
      if (d > 0.0 && solid < 0.995) { // what is above, upside down, dimmer, with slow ripples
        // ripples are already a whole art pixel strong at the surface, so what stands on the water (reed skaters) wavers too
        float w = sin(d * 0.36 + time * 1.5 + p.x * 0.011) * min(4.0, 2.2 + d * 0.06) + sin(d * 0.13 - time * 0.8 + p.x * 0.02) * d * 0.03;
        vec3 m = lit(tex, vec2(clamp(p.x + w, 1.0, size.x - 1.0), waterY - 1.0 - d * 1.05) / size);
        m = m * (0.78 - 0.0032 * d) * vec3(0.82, 0.94, 1.0) + vec3(0.012, 0.026, 0.034);
        m += vec3(0.07, 0.1, 0.11) * step(d, 2.0);
        m += vec3(0.035, 0.05, 0.055) * step(0.985, sin(d * 1.9 + floor(d / 8.0) * 4.0) * sin(p.x * 0.012 + time * 0.22 + floor(d / 8.0) * 2.3));
        c = mix(m, c, solid);
      }
      return vec4(c, 1.0) * color;
    }
  ]])
  self.soft = makeGradient(256, 1.35)  -- light falloff
  self.glowImg = makeGradient(64, 2.4) -- tight glows
  self.lights = {}
  self.time = 0
  return self
end

function Lighting:addLight(def, x, y)
  local l = {}
  for k, v in pairs(def) do l[k] = v end
  l.x, l.y = x, y
  l.seed = #self.lights * 7.31
  table.insert(self.lights, l)
  return l
end

function Lighting:clear()
  self.lights = {}
end

-- adds the light for a tile if it is a light source; x, y is the tile's top-left on screen
function Lighting:addTile(tile, x, y, scale)
  local def = tileLights[tile]
  if def then self:addLight(def, x + def.ox * scale, y + def.oy * scale) end
end

function Lighting:addPlaced(kind, x, y)
  local def = placeLights[kind]
  return self:addLight(def, x, y + def.oy)
end

-- scans every tile layer of an STI map for light-emitting tiles
function Lighting:addFromMap(map, scale)
  local tw, th = map.tilewidth, map.tileheight
  for _, layer in ipairs(map.layers) do
    if layer.type == "tilelayer" and layer.data then
      for y, row in pairs(layer.data) do
        for x, tile in pairs(row) do
          local def = tileLights[tile.gid - 1]
          if def then
            self:addLight(def, ((x - 1) * tw + def.ox) * scale, ((y - 1) * th + def.oy) * scale)
          end
        end
      end
    end
  end
end

function Lighting:update(dt)
  self.time = self.time + dt
end

-- Each light flickers once every FLICKER_PERIOD seconds: a quick dip and recovery, at its own point
-- in the cycle so the lights don't pulse together. In between it only sways very slowly.
local FLICKER_PERIOD = 2
local FLICKER_TIME = 0.28

function Lighting:intensity(l)
  if l.flicker == 0 then return 1 end
  local sway = (love.math.noise(self.time * 0.25 + l.seed, l.seed) - 0.5) * l.flicker * 0.6
  local t = (self.time + l.seed * 0.37) % FLICKER_PERIOD
  local dip = 0
  if t < FLICKER_TIME then dip = math.sin(math.pi * t / FLICKER_TIME) * l.flicker * 2 end
  return 1 + sway - dip
end

function Lighting:beginScene()
  self.target = love.graphics.getCanvas() -- whatever we were drawing to (normally the screen)
  love.graphics.setCanvas(self.scene)
  love.graphics.clear(0, 0, 0, 1)
end

-- extra: dynamic lights for this frame, e.g. one following the player
function Lighting:endScene(ox, oy, extra)
  local lg = love.graphics
  lg.setCanvas(self.lightmap)
  lg.clear(self.ambient[1] / 2, self.ambient[2] / 2, self.ambient[3] / 2, 1)
  lg.setBlendMode("add")
  local function drawLight(l, k)
    local r = l.radius * k
    lg.setColor(l.color[1] * k / 2, l.color[2] * k / 2, l.color[3] * k / 2, 1)
    lg.draw(self.soft, l.x + ox - r, l.y + oy - r, 0, 2 * r / 256, 2 * r / 256)
  end
  for _, l in ipairs(self.lights) do drawLight(l, self:intensity(l)) end
  for _, l in ipairs(extra or {}) do drawLight(l, 1) end
  lg.setBlendMode("alpha")
  lg.setCanvas(self.target)

  lg.setColor(1, 1, 1, 1)
  self.compose:send("lightmap", self.lightmap)
  self.compose:send("ambient", self.ambient)
  self.compose:send("size", { self.w, self.h })
  self.compose:send("waterY", self.waterY or 1e6) -- set by main.lua where there is a mirror
  self.compose:send("time", self.time)
  lg.setShader(self.compose)
  lg.draw(self.scene)
  lg.setShader()
end

-- bright halos around the sources themselves; call after endScene
function Lighting:drawGlows(ox, oy)
  local lg = love.graphics
  lg.setBlendMode("add")
  for _, l in ipairs(self.lights) do
    local k = self:intensity(l)
    local r = l.glow * k
    lg.setColor(l.glowColor[1], l.glowColor[2], l.glowColor[3], 0.55)
    lg.draw(self.glowImg, l.x + ox - r, l.y + oy - r, 0, 2 * r / 64, 2 * r / 64)
  end
  lg.setBlendMode("alpha")
  lg.setColor(1, 1, 1, 1)
end

-- draws a small additive glow, for particles
function Lighting:glowAt(x, y, radius, r, g, b, a)
  love.graphics.setColor(r, g, b, a)
  love.graphics.draw(self.glowImg, x - radius, y - radius, 0, 2 * radius / 64, 2 * radius / 64)
end

return Lighting

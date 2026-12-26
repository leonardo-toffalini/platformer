-- The light and fog of the first level: beams of moonlight through the leaves, light that moves over the ground, fog in banks with a color
-- for each part of the tree, mist on the floors that the frog runs through, and light on the air around lanterns and glowing mushrooms.
-- All of it is worked out on a picture of half the size, one dot to each pixel of the art, which stays put on the world and not on the
-- screen. It fades in a few steps with a dither between them, so that it looks painted like the rest.
-- main.lua calls Haze:at where each part has to go between the layers. Where it hides or lights something is told from what was drawn since:
-- what changed after the background was finished is near (the picture `near`: red all that is near, green the frog).
local Haze = {}
Haze.__index = Haze

-- how strong each part is, 0 for none; dim is how much darker the background gets. The debug panel turns these
Haze.K = { beams = 0.4, dapple = 0, halo = 0.8, edges = 0, fog = 1, mist = 0.3, colors = 0.6, dim = 1, spores = 0.45, lantern = 1 }

-- The parts of the tree. dark, light: the colors its background goes from and to, and by: how far it goes there. dim: how bright the background
-- stays, so that lamps and the frog are the brightest there. fog: the fog's color.
-- Each part has one thing of its own besides that, as all of it at once is too much and too bright: beams of moonlight under the crown,
-- halos around the lanterns in the boughs, mist on the floors of the hall. edges: the moon on the rims of things
Haze.AREAS = {
  crown = { dark = { 0.02, 0.05, 0.14 }, light = { 0.42, 0.62, 0.95 }, by = 0.66, dim = 0.8, fog = { 0.26, 0.37, 0.52 }, bank = 0.65, beams = 0.85, halo = 0.3, mist = 0, edges = 1 },
  sky = { dark = { 0.02, 0.05, 0.14 }, light = { 0.42, 0.62, 0.95 }, by = 0.45, dim = 0.85, fog = { 0.26, 0.37, 0.52 }, bank = 0.4, beams = 0, halo = 0.3, mist = 0, edges = 1 },
  boughs = { dark = { 0.03, 0.09, 0.02 }, light = { 0.44, 0.7, 0.36 }, by = 0.4, dim = 0.6, fog = { 0.2, 0.36, 0.28 }, bank = 0.7, beams = 0, halo = 0.8, mist = 0, edges = 0.5 },
  hall = { dark = { 0.035, 0.03, 0.075 }, light = { 0.36, 0.36, 0.58 }, by = 0.8, dim = 1, fog = { 0.27, 0.3, 0.44 }, bank = 0.7, beams = 0, halo = 0.4, mist = 1, edges = 0.5 },
  amber = { dark = { 0.09, 0.035, 0.01 }, light = { 0.86, 0.54, 0.2 }, by = 0.75, dim = 0.8, fog = { 0.46, 0.28, 0.11 }, bank = 0.6, beams = 0, halo = 0.4, mist = 0, edges = 0.3 },
  trunk = { dark = { 0.02, 0.05, 0.08 }, light = { 0.4, 0.55, 0.6 }, by = 0, dim = 0.8, fog = { 0.27, 0.38, 0.42 }, bank = 0.4, beams = 0, halo = 0.4, mist = 0, edges = 0.3 },
}
function Haze.areaOf(def)
  if def.id and def.id:match("^W%d") then return "hall" end
  if def.id and def.id:match("^Z%d") then return "amber" end
  if def.place == "canopy" then return def.id and def.id:match("^V%d") and "sky" or "crown" end
  return def.place == "trunk" and "trunk" or "boughs"
end

local CELL, COLS, ROWS = 32, 30, 20
local PW, PH = COLS * CELL, ROWS * CELL
local TRAIL = 10       -- how many places it keeps where the frog went through the mist
local CLOSES = 1.6     -- seconds until the mist has closed there
local CLEAR = 420      -- how far a lit lantern clears the fog
local LANTERNS = 4     -- how many of those count at once
local SPORES = 7      -- to each patch of glowing mushrooms
local floor, max, min = math.floor, math.max, math.min

---------------------------------------------------------------- what the mist lies on

-- The floors of the whole level, a dot to a cell: red how many cells down the floor is (of 8; 0 in wood, 8 where there is none near),
-- green how much mist may lie there: none by thorns, so that they are seen. at(c, r): the letter in a cell of the level. put(c, r, red, green)
local HARM = { ["^"] = true, ["v"] = true, ["<"] = true, [">"] = true, V = true, H = true }
function Haze.floors(w, h, at, put)
  local by = {}
  for c = 0, w - 1 do
    for r = 0, h - 1 do if HARM[at(c, r)] then
      for y = r - 1, r + 1 do for x = c - 1, c + 1 do by[y * w + x] = true end end
    end end
  end
  for c = 0, w - 1 do
    local down = 8
    for r = h - 1, 0, -1 do
      down = at(c, r) == "#" and 0 or min(8, down + 1)
      put(c, r, down / 8, by[r * w + c] and 0 or 1)
    end
  end
end

---------------------------------------------------------------- the shaders

local PRE = [[
  uniform vec2 corner;  // the world's pixel at the picture's top left
  uniform vec2 size;    // the picture's, in the world's pixels
  uniform float time;
  uniform Image noise;
  uniform Image areas;  // a row for each kind of color, a dot to a pane
  uniform vec4 panes;   // the first pane's column and row, how many there are
  float lump(vec2 p) { return Texel(noise, p / 32.0).r; }  // 0..1, soft lumps about one wide
  float grain(vec2 d) {
    vec2 p = mod(d, 4.0), q = floor(p / 2.0);
    vec2 a = mod(p, 2.0);
    return ((mod(a.x + a.y, 2.0) * 2.0 + a.y) * 4.0 + mod(q.x + q.y, 2.0) * 2.0 + q.y + 0.5) / 16.0;
  }
  float steps(float v, float n, vec2 world) { return clamp(floor(v * n + 0.25 + grain(floor(world / 2.0)) * 0.5) / n, 0.0, 1.0); }
  // what the pane there says in a row of `areas`; close to its edges it goes over into the next one's
  vec4 area(vec2 world, float row) {
    vec2 u = world / vec2(960.0, 640.0) - panes.xy - 0.5;
    vec2 i = floor(u);
    u = clamp(i + smoothstep(0.2, 0.8, u - i), vec2(0.0), panes.zw - 1.0);
    return Texel(areas, vec2((u.x + 0.5) / panes.z, (u.y + 0.5 + row * panes.w) / (panes.w * 4.0)));
  }
]]
local BEAM = [[
  // slanted shafts, as the moon stands high on the right. They come and go slowly, as leaves move before it
  float beam(vec2 w) {
    float u = w.x + w.y * 0.62 + corner.x * 0.12, v = w.x + w.y * 0.7 + corner.x * 0.12;
    float n = lump(vec2(u * 0.0072, 3.0 + time * 0.03)), m = lump(vec2(v * 0.027, 9.0 + time * 0.05));
    return clamp(smoothstep(0.5, 0.68, n) * (0.5 + 0.7 * m) + 0.3 * smoothstep(0.55, 0.7, m) * smoothstep(0.38, 0.55, n), 0.0, 1.0);
  }
]]
local SOURCE = {
  -- lumps on lumps, that go on at the edges of the picture
  noise = [[
    float at(vec2 p, float n) { p = mod(p, n); p = fract(p * vec2(0.1031, 0.1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
    float soft(vec2 p, float n) {
      vec2 i = floor(p), f = fract(p);
      f = f * f * (3.0 - 2.0 * f);
      return mix(mix(at(i, n), at(i + vec2(1.0, 0.0), n), f.x), mix(at(i + vec2(0.0, 1.0), n), at(i + vec2(1.0, 1.0), n), f.x), f.y);
    }
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 p = s / 16.0;
      return vec4(vec3(soft(p, 32.0) * 0.56 + soft(p * 2.0 + 7.0, 64.0) * 0.27 + soft(p * 4.0 + 3.0, 128.0) * 0.17), 1.0);
    }]],
  near = [[
    uniform Image back;
    uniform Image world;
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec3 a = Texel(t, uv).rgb, d = abs(a - Texel(back, uv).rgb), e = abs(a - Texel(world, uv).rgb);
      return vec4(step(0.012, max(d.r, max(d.g, d.b))), step(0.012, max(e.r, max(e.g, e.b))), 0.0, 1.0);
    }]],
  -- the color of each part of the tree, over the finished background
  colors = PRE .. [[
    uniform float k;
    uniform float dim;
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec4 a = Texel(t, uv);
      vec2 w = corner + uv * size;
      vec4 dark = area(w, 0.0), light = area(w, 1.0);
      return vec4(mix(a.rgb, mix(dark.rgb, light.rgb, smoothstep(0.02, 0.62, dot(a.rgb, vec3(0.3, 0.5, 0.2)))), dark.a * k) * clamp(1.0 - (1.0 - light.a) * dim, 0.1, 1.0), a.a);
    }]],
  fog = PRE .. [[
    uniform vec4 bank;            // how large, from where on it is fog, how soft, which
    uniform float k;
    uniform float slide;          // how much it lags behind the world
    uniform vec4 lanterns[4];     // x, y, how much of the fog is gone there, how much more there is
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 w = corner + floor(uv * size / 2.0) * 2.0 + 1.0;
      vec2 p = (w - corner * slide) * bank.x * vec2(0.42, 1.0) + bank.w;
      float n = lump(p + vec2(lump(p * 0.8 + time * 0.03), lump(p * 0.8 + 13.0)) * 1.6 + vec2(time * 0.06, 0.0));
      vec4 tone = area(w, 2.0);
      float a = tone.a * k, more = 0.0;
      for (int i = 0; i < 4; i++) {
        float r = length((w - lanterns[i].xy) * vec2(0.85, 1.0)) + 90.0 * (n - 0.5);
        a *= 1.0 - lanterns[i].z * (1.0 - smoothstep(130.0, 420.0, r));
        more = max(more, lanterns[i].w * (1.0 - smoothstep(200.0, 520.0, r)));
      }
      tone.rgb = mix(tone.rgb, vec3(0.24, 0.34, 0.42), more * 0.7);
      return vec4(tone.rgb, clamp(a * (1.0 + 0.5 * more), 0.0, 0.85) * steps(smoothstep(bank.y, bank.y + bank.z, n + 0.06 * more), 8.0, w));
    }]],
  beams = PRE .. BEAM .. [[
    uniform float k;
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 w = corner + floor(uv * size / 2.0) * 2.0 + 1.0;
      float b = beam(w) * (1.0 - 0.75 * smoothstep(0.34, 0.8, uv.y)) * area(w, 3.0).r * k;
      return vec4(mix(vec3(0.62, 0.95, 0.86), area(w, 1.0).rgb + 0.25, 0.4) * 0.34 * steps(b, 8.0, w), 1.0);
    }]],
  mist = PRE .. [[
    uniform Image floors;
    uniform vec2 cells;           // how many there are
    uniform float k;
    uniform vec4 trail[10];       // where the frog went through it: x, y, how open it still is, how much it heaped up
    float over(vec2 w) {          // how far over the floor, 0 in wood
      vec2 c = floor(w / 32.0);
      float d = Texel(floors, (c - panes.xy * vec2(30.0, 20.0) + 0.5) / cells).r * 8.0;
      return d < 0.5 ? 0.0 : d > 5.5 ? 160.0 : min(160.0, d * 32.0 - (w.y - c.y * 32.0));
    }
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 w = corner + floor(uv * size / 2.0) * 2.0 + 1.0;
      float h = over(w);
      if (h <= 0.0) return vec4(0.0);
      float sum = h * 0.4, all = 0.4;
      for (int i = 1; i <= 5; i++) { // it slopes off at a ledge, and up at a wall
        float k = 1.0 - float(i) / 6.0;
        sum += k * (over(w - vec2(float(i) * 9.0, 0.0)) + over(w + vec2(float(i) * 9.0, 0.0)));
        all += 2.0 * k;
      }
      h = sum / all;
      // how much may lie here: from the dots around, by hand, as wood and air must not run into each other above
      vec2 f = w / 32.0 - 0.5 - panes.xy * vec2(30.0, 20.0), i = floor(f);
      f -= i;
      float free = mix(mix(Texel(floors, (i + 0.5) / cells).g, Texel(floors, (i + vec2(1.5, 0.5)) / cells).g, f.x),
        mix(Texel(floors, (i + vec2(0.5, 1.5)) / cells).g, Texel(floors, (i + 1.5) / cells).g, f.x), f.y);
      float n = lump(vec2(w.x * 0.011 + time * 0.07, w.y * 0.02)), m = lump(vec2(w.x * 0.03 - time * 0.1, w.y * 0.04 + 9.0 + time * 0.05));
      float top = 26.0 + 74.0 * n + 24.0 * (m - 0.5), open = 0.0;
      for (int j = 0; j < 10; j++) {
        vec2 d = w - trail[j].xy;
        float level = 1.0 - smoothstep(60.0, 110.0, abs(d.y));
        open = max(open, trail[j].z * exp(-pow(d.x / 44.0, 4.0)) * level);
        top += trail[j].w * (0.4 + m) * exp(-pow((abs(d.x) - 58.0) / 24.0, 2.0)) * level;
      }
      top *= 1.0 - 0.92 * open;
      float v = (1.0 - smoothstep(top * 0.3, top + 1.0, h)) * (0.72 + 0.6 * m) * free * area(w, 3.0).g * k;
      return vec4(mix(area(w, 2.0).rgb, vec3(0.66, 0.84, 0.88), 0.6), 0.8 * steps(clamp(v, 0.0, 1.0), 7.0, w)) * c;
    }]],
  -- the moonlight on what is near, added to the lit picture: where beams land, the moving patches, the rims. t: the picture before it was lit
  lit = PRE .. BEAM .. [[
    uniform Image near;
    uniform vec3 ks;              // beams, patches, rims
    float Near(vec2 uv) { return Texel(near, uv).r; }
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 w = corner + floor(uv * size / 2.0) * 2.0 + 1.0, px = 2.0 / size;
      vec2 m = Texel(near, uv).rg;
      vec3 a = Texel(t, uv).rgb, sum = vec3(0.0);
      vec4 how = area(w, 3.0);
      vec3 moon = mix(vec3(0.62, 0.95, 0.86), area(w, 1.0).rgb + 0.25, 0.4);
      float low = 1.0 - smoothstep(0.78, 0.94, uv.y);
      float open = 0.0; // how much air there is over it, toward the moon
      if (m.r > 0.5) for (int i = 1; i <= 8; i++) open += (1.0 - Near(uv + px * vec2(float(i), -float(i) * 2.0))) / 8.0;
      float b = beam(w) * how.r * ks.x;
      sum += moon * 0.12 * steps(b, 6.0, w) * (1.0 - 0.8 * m.r) * (1.0 - smoothstep(0.4, 0.85, uv.y));
      sum += m.r * a * moon * steps(b, 6.0, w) * (0.25 + 1.0 * open) * low;
      // dust in the beams
      vec2 q = w + vec2(sin(time * 0.3) * 16.0, -time * 5.0), g = floor(q / 26.0);
      vec2 r = fract(sin(vec2(dot(g, vec2(12.9, 78.2)), dot(g, vec2(39.3, 11.1)))) * 4375.5);
      vec2 at = g * 26.0 + 3.0 + floor(r * 10.0) * 2.0;
      if (r.x * r.y > 0.42 && m.r < 0.5 && max(abs(q.x - at.x), abs(q.y - at.y)) <= 1.0) sum += vec3(0.6, 0.75, 0.66) * smoothstep(0.2, 0.6, b) * low;
      // patches of light, as through moving leaves
      vec2 p = vec2(w.x + w.y * 0.5, w.y * 1.5);
      p += (vec2(lump(p * 0.02 + time * 0.12), lump(p * 0.02 + 13.0 - time * 0.09)) - 0.5) * 34.0;
      float d = smoothstep(0.52, 0.66, lump(p * 0.026)) * how.r * ks.y * (m.r > 0.5 ? smoothstep(0.0, 0.5, open) : 0.0);
      sum += (a * vec3(1.1, 1.35, 1.1) + vec3(0.02, 0.035, 0.03)) * steps(d, 5.0, w) * low;
      // the rims toward the moon: a dot wide, and mostly what is there, only lighter
      if (m.r > 0.5) {
        vec2 up = uv + px * vec2(1.0, -1.0);
        float e = (1.0 - Near(up)) * smoothstep(0.35, 0.9, open);
        if (m.g > 0.5) e = max(e, 1.0 - Texel(near, up).g);
        sum += (a * vec3(0.5, 0.58, 0.66) + vec3(0.03, 0.045, 0.06)) * e * how.b * ks.z * low;
      }
      return vec4(sum, 1.0);
    }]],
  -- the light a lantern throws on the fog around it. at: where, how far
  halo = PRE .. [[
    uniform Image near;
    uniform vec3 at;
    vec4 effect(vec4 c, Image t, vec2 uv, vec2 s) {
      vec2 half2 = floor(s) * 2.0 + 1.0, w = corner + half2;
      float r = length((w - at.xy) * vec2(1.0, 1.08)) / at.z;
      if (r > 1.0) return vec4(0.0, 0.0, 0.0, 1.0);
      float v = pow(1.0 - r, 1.7) * (0.45 + lump(w * 0.014 + vec2(time * 0.05, 0.0))) + 0.3 * pow(1.0 - r, 7.0);
      return vec4(c.rgb * steps(v, 10.0, w) * mix(1.0, area(w, 3.0).a, c.a) * mix(1.0, 0.42, Texel(near, half2 / size).r), 1.0);
    }]],
}

---------------------------------------------------------------- the frog in the mist

-- its way through it, newest last: { x, y, age, heap }, in the world's pixels
local function follow(self, dt, x, y, grounded, speed)
  local list, last = self.trail, self.last
  for i = #list, 1, -1 do
    list[i].age = list[i].age + dt
    if list[i].age > CLOSES then table.remove(list, i) end
  end
  if last and (math.abs(last.x - x) > PW or math.abs(last.y - y) > PH) then list, last = {}, nil self.trail = list end -- it was put somewhere else
  local landed = grounded and not self.grounded and self.fell or 0
  self.fell, self.grounded = grounded and 0 or max(0, speed or 0), grounded
  if grounded and (not last or math.abs(last.x - x) >= 34 or landed > 200) then
    self.last = { x = x, y = y }
    list[#list + 1] = { x = x, y = y, age = 0, heap = landed > 200 and min(56, landed * 0.08) or 20 }
    if #list > TRAIL - 1 then table.remove(list, 1) end -- one is for where it is now
  end
end
Haze.follow = follow

---------------------------------------------------------------- the pictures

function Haze.new(w, h)
  return setmetatable({ w = w, h = h, trail = {}, time = 0, warm = {} }, Haze)
end

-- made when first needed, as only the first level does
local function make(self)
  local lg = love.graphics
  local w, h = self.w / 2 + 1, self.h / 2 + 1 -- one more, for a view that stands between two dots
  self.sw, self.sh = w, h
  self.shaders = {}
  for name, code in pairs(SOURCE) do self.shaders[name] = lg.newShader(code) end
  local white = love.image.newImageData(1, 1)
  white:setPixel(0, 0, 1, 1, 1, 1)
  self.white = lg.newImage(white)
  local function canvas() local c = lg.newCanvas(w, h, { dpiscale = 1 }) c:setFilter("nearest", "nearest") return c end
  self.back, self.world, self.scene, self.near, self.small = canvas(), canvas(), canvas(), canvas(), canvas()
  self.whole = lg.newCanvas(self.w, self.h, { dpiscale = 1 })
  self.noise = lg.newCanvas(512, 512, { dpiscale = 1, format = lg.getCanvasFormats()["rgba16f"] and "rgba16f" or "normal" })
  self.noise:setFilter("linear", "linear")
  self.noise:setWrap("repeat", "repeat")
  lg.push("all")
  lg.reset()
  lg.setCanvas(self.noise)
  lg.setShader(self.shaders.noise)
  lg.draw(self.white, 0, 0, 0, 512, 512)
  lg.pop()
end

-- the level was loaded, also after it was changed in the editor
function Haze:enter(room)
  self.room, self.floors, self.trail, self.last, self.warm = nil, nil, {}, nil, {}
  if room.name ~= "hollow" then return end
  local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
  local by = {}
  for _, p in pairs(room.byId) do
    x0, y0, x1, y1 = min(x0, p.gx), min(y0, p.gy), max(x1, p.gx), max(y1, p.gy)
    by[p.gx .. "," .. p.gy] = p
  end
  local w, h = x1 - x0 + 1, y1 - y0 + 1
  self.room, self.panes = room, { x0, y0, w, h }
  -- the colors, a dot to a pane; where there is none, those of the nearest
  local data = love.image.newImageData(w, h * 4)
  for y = 0, h - 1 do for x = 0, w - 1 do
    local p, best = by[(x + x0) .. "," .. (y + y0)], math.huge
    if not p then for _, q in pairs(by) do
      local d = (q.gx - x - x0) ^ 2 + (q.gy - y - y0) ^ 2 + q.gx * 0.001 + q.gy * 0.0001
      if d < best then p, best = q, d end
    end end
    local a = Haze.AREAS[Haze.areaOf({ id = p.id, place = p.look })]
    local calm = p.boss and 0.4 or 1 -- a fight has to be seen
    data:setPixel(x, y, a.dark[1], a.dark[2], a.dark[3], a.by)
    data:setPixel(x, y + h, a.light[1], a.light[2], a.light[3], a.dim)
    data:setPixel(x, y + 2 * h, a.fog[1], a.fog[2], a.fog[3], a.bank * calm)
    data:setPixel(x, y + 3 * h, a.beams * calm, a.mist * calm, a.edges, a.halo)
  end end
  self.areas = love.graphics.newImage(data)
  self.areas:setFilter("nearest", "nearest")
  local cells = love.image.newImageData(w * COLS, h * ROWS)
  Haze.floors(w * COLS, h * ROWS, function(c, r)
    local p = by[(floor(c / COLS) + x0) .. "," .. (floor(r / ROWS) + y0)]
    return p and not room:areaAt(p, c % COLS, r % ROWS) and p.cells[r % ROWS][c % COLS] or "#" -- a hidden place is wood: mist would give it away
  end, function(c, r, red, green) cells:setPixel(c, r, red, green, 0, 1) end)
  self.floors = love.graphics.newImage(cells)
  self.floors:setFilter("nearest", "nearest")
  self.floors:setWrap("clamp", "clamp")
end

-- px, py: the frog's feet in its pane, vy: how fast it falls. near: the panes around, for their shrines
function Haze:update(dt, pane, player, near)
  if not self.room then return end
  self.time = self.time + dt
  follow(self, dt, player.x + player.w / 2 + pane.gx * PW, player.y + player.h + pane.gy * PH, player.grounded, player.vy)
  for _, n in ipairs(near) do for _, sh in ipairs(n.pane.shrines) do -- the air clears slowly, and stays clear
    local to = sh:known() and 1 or 0
    local now = self.warm[sh] or to
    self.warm[sh] = now + (to - now) * min(1, dt * 1.4)
  end end
end

-- before each frame. on: whether to draw any of it. x, y: the view's top left in the world. shake: what the picture is moved by.
-- lights: those of the view (libs/lighting.lua), ox, oy: where they are on screen
function Haze:frame(on, x, y, near, lights, ox, oy, player, pane)
  self.on = on and self.room ~= nil
  if not self.on then return end
  if not self.shaders then make(self) end
  self.x, self.y = floor(x / 2) * 2, floor(y / 2) * 2
  self.dx, self.dy = self.x - x, self.y - y -- where the small picture goes on the screen: 0 or -1
  self.lights, self.ox, self.oy = lights, ox, oy
  self.frog = { player.x + player.w / 2 + pane.gx * PW, player.y + player.h + pane.gy * PH }
  self.shrines = {}
  for _, n in ipairs(near) do for _, sh in ipairs(n.pane.shrines) do
    local sx, sy = sh:lanternPos()
    self.shrines[#self.shrines + 1] = { sx + n.pane.gx * PW, sy + n.pane.gy * PH, self.warm[sh] or 0, sh.glow }
  end end
  local mx, my = x + self.w / 2, y + self.h / 2
  table.sort(self.shrines, function(a, b) return (a[1] - mx) ^ 2 + (a[2] - my) ^ 2 < (b[1] - mx) ^ 2 + (b[2] - my) ^ 2 end)
end

local function send(self, name, values)
  local s = self.shaders[name]
  values.corner, values.size, values.time, values.noise = { self.x, self.y }, { self.sw * 2, self.sh * 2 }, self.time, self.noise
  values.areas, values.panes = self.areas, self.panes
  for k, v in pairs(values) do if s:hasUniform(k) then
    if type(v) == "table" and type(v[1]) == "table" then s:send(k, unpack(v)) else s:send(k, v) end
  end end
  love.graphics.setShader(s)
end

-- what is drawn so far, into one of the small pictures
local function copy(self, from, to)
  local lg = love.graphics
  lg.push("all")
  lg.reset()
  lg.setCanvas(to)
  lg.setBlendMode("replace", "premultiplied")
  lg.draw(from, -self.dx / 2, -self.dy / 2, 0, 0.5)
  lg.pop()
end

-- a shader over all of the small picture, and that onto the scene. The scene is moved by nothing then
local function lay(self, name, values, blend, front)
  local lg, target = love.graphics, love.graphics.getCanvas()
  lg.push("all")
  lg.reset()
  lg.setCanvas(self.small)
  lg.clear(0, 0, 0, 0)
  lg.setBlendMode("replace", "premultiplied")
  lg.setColor(1, 1, 1, front or 1)
  send(self, name, values)
  lg.draw(self.white, 0, 0, 0, self.sw, self.sh)
  lg.setShader()
  lg.setCanvas(target)
  lg.setColor(1, 1, 1, 1)
  lg.setBlendMode(blend or "alpha")
  lg.draw(self.small, self.dx, self.dy, 0, 2)
  lg.pop()
end

local BANKS = { -- of fog, from the furthest. at: what is drawn next. bank: as in the shader. slide: as `lag` in libs/moss.lua
  { at = "mist", bank = { 0.0085, 0.44, 0.2, 3 }, k = 0.62, slide = 0.32 },
  { at = "under", bank = { 0.0115, 0.49, 0.17, 41 }, k = 0.36, slide = 0.08 },
}

-- place: which layer comes next in main.lua: "mist" and "branches" (libs/moss.lua), "under" (the background is finished, the plants and
-- the ground come next), "frog", "over" (what is in front of it)
function Haze:at(place)
  if not self.on then return end
  local lg, K = love.graphics, Haze.K
  local scene = lg.getCanvas()
  if place == "over" then copy(self, scene, self.scene) end -- before the fog in front, which is not a thing to light
  if place == "branches" and K.beams > 0 then lay(self, "beams", { k = K.beams }, "add") end
  if K.fog > 0 then for _, b in ipairs(BANKS) do if b.at == place then
    local lanterns = {}
    for i = 1, LANTERNS do
      local s = self.shrines[i]
      lanterns[i] = s and { s[1], s[2], s[3] * min(1, K.lantern), (1 - s[3]) * min(1, K.lantern) } or { 0, 0, 0, 0 }
    end
    lay(self, "fog", { bank = b.bank, k = b.k * K.fog, slide = b.slide, lanterns = lanterns })
  end end end
  if place == "under" and (K.colors > 0 or K.dim > 0) then
    lg.push("all")
    lg.reset()
    lg.setBlendMode("replace", "premultiplied")
    lg.setCanvas(self.whole)
    lg.draw(scene)
    lg.setCanvas(scene)
    local s = self.shaders.colors
    send(self, "colors", { k = min(1.25, K.colors), dim = K.dim })
    s:send("corner", { self.x - self.dx, self.y - self.dy })
    s:send("size", { self.w, self.h })
    lg.draw(self.whole)
    lg.pop()
  end
  if (place == "under" or place == "over") and K.mist > 0 then
    local trail = { { self.frog[1], self.frog[2], 1, 0 } }
    for i = 2, TRAIL do
      local t = self.trail[i - 1]
      local left = t and 1 - t.age / CLOSES or 0
      trail[i] = t and { t.x, t.y, left, t.heap * math.sin(math.pi * min(1, t.age / CLOSES + 0.12)) } or { 0, -9999, 0, 0 }
    end
    lay(self, "mist", { floors = self.floors, cells = { self.panes[3] * COLS, self.panes[4] * ROWS }, k = K.mist, trail = trail }, nil, place == "over" and 0.3 or 1)
  end
  if place == "under" then copy(self, scene, self.back)
  elseif place == "frog" then copy(self, scene, self.world) end
end

-- the light on it all, after the scene was lit (libs/lighting.lua), before the glows
function Haze:shine()
  if not self.on then return end
  local lg, K = love.graphics, Haze.K
  local target = lg.getCanvas()
  lg.push("all")
  lg.reset()
  lg.setCanvas(self.near)
  lg.setBlendMode("replace", "premultiplied")
  self.shaders.near:send("back", self.back)
  self.shaders.near:send("world", self.world)
  lg.setShader(self.shaders.near)
  lg.draw(self.scene)
  lg.setCanvas(self.small)
  send(self, "lit", { near = self.near, ks = { K.beams, K.dapple, K.edges } })
  lg.draw(self.scene)
  lg.setBlendMode("add")
  local function halo(x, y, far, r, g, b)
    if x < -far or y < -far or x > self.w + far or y > self.h + far then return end
    lg.setColor(r, g, b)
    send(self, "halo", { near = self.near, at = { x + self.x - self.dx, y + self.y - self.dy, far } })
    lg.rectangle("fill", (x - far) / 2, (y - far) / 2, far, far)
  end
  for _, l in ipairs(self.lights) do
    local x, y = l.x + self.ox, l.y + self.oy
    local shown = l.area and l.area.k or 1 -- in a place not found yet (libs/room.lua)
    if l.air == "halo" and K.halo > 0 then halo(x, y, 230, 0.32 * K.halo * shown, 0.18 * K.halo * shown, 0.06 * K.halo * shown) end
  end
  for _, s in ipairs(self.shrines) do
    local k = s[4] * K.lantern
    if k > 0.01 then halo(s[1] - self.x + self.dx, s[2] - self.y + self.dy, 330, 0.42 * k, 0.25 * k, 0.08 * k) end
  end
  lg.setShader()
  if K.spores > 0 then for i, l in ipairs(self.lights) do if l.air == "spores" then
    local x, y, k = l.x + self.ox - self.dx, l.y + self.oy - self.dy, (l.area and l.area.k or 1) * min(1, K.spores)
    local own = (l.x * 0.37 + l.y * 0.11) % 7 -- the same whatever other lights there are
    if x > -80 and x < self.w + 80 and y > -20 and y < self.h + 200 then for n = 1, SPORES do
      local a = math.sin(n * 12.9 + 1) * 43.7 % 1
      local up = (self.time * (0.045 + 0.03 * a) + n / SPORES + a) % 1
      local sx = x + (a - 0.5) * 84 * (0.4 + up) + math.sin(self.time * 0.7 + n * 2.4 + own) * 9 * up
      local sy = y + 4 - up * 170
      local f = min(1, up * 8) * (1 - up) ^ 0.7 * k
      local px, py = floor(sx / 2), floor(sy / 2)
      lg.setColor(0.1 * f, 0.36 * f, 0.36 * f) -- a soft cross, and the spore in it
      lg.rectangle("fill", px - 1, py, 3, 1)
      lg.rectangle("fill", px, py - 1, 1, 3)
      lg.setColor(0.5 * f, 0.62 * f, 0.58 * f)
      if n % 4 == 0 then lg.rectangle("fill", px, py, 2, 2) else lg.rectangle("fill", px, py, 1, 1) end
    end end
  end end end
  lg.setColor(1, 1, 1, 1)
  lg.setCanvas(target)
  lg.setBlendMode("screen", "premultiplied") -- and not added: what is bright already gets hardly brighter
  lg.draw(self.small, self.dx, self.dy, 0, 2)
  lg.pop()
end

return Haze

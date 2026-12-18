-- Drawing helpers shared by the small creature generators (beetleGen, flyGen, fireflyGen). Like the frog,
-- these creatures have twice the map's pixel density: 1 art pixel is 1 screen pixel.
-- Coordinates are pixels from the cell's origin: x right, y down.
local Kit = {}
Kit.__index = Kit

local function clamp(v, a, b) return math.max(a, math.min(b, v)) end

-- an empty w x h cell whose origin is at ox, oy
function Kit.cell(w, h, ox, oy) return setmetatable({ w = w, h = h, ox = ox, oy = oy, px = {}, a = {} }, Kit) end

function Kit:set(x, y, c, alpha)
  x, y = math.floor(x + 0.5) + self.ox, math.floor(y + 0.5) + self.oy
  if x < 0 or y < 0 or x >= self.w or y >= self.h then self.clipped = true return end
  self.px[y * self.w + x], self.a[y * self.w + x] = c, alpha or 1
end
function Kit:get(x, y)
  x, y = math.floor(x + 0.5) + self.ox, math.floor(y + 0.5) + self.oy
  if x < 0 or y < 0 or x >= self.w or y >= self.h then return nil end
  return self.px[y * self.w + x], self.a[y * self.w + x]
end

-- picks from a ramp (dark to light) for a surface normal, lit from above and a little behind
local function tone(ramp, nx, ny, bias)
  local v = -ny * 0.85 - nx * 0.25 + (bias or 0)
  return ramp[clamp(math.floor((v + 1) / 2 * #ramp) + 1, 1, #ramp)]
end
Kit.tone = tone

-- a shaded ellipse turned by rot; color(lx, ly, nx, ny) may override a pixel (lx, ly unturned), or
-- return false to leave it empty. Where it overlaps something it gets a seam around it
function Kit:ellipse(cx, cy, rx, ry, ramp, o)
  o = o or {}
  local ca, sa = math.cos(o.rot or 0), math.sin(o.rot or 0)
  local R = math.ceil(math.max(rx, ry)) + 2
  for y = math.floor(cy) - R, math.ceil(cy) + R do
    for x = math.floor(cx) - R, math.ceil(cx) + R do
      local dx, dy = x - cx, y - cy
      local lx, ly = dx * ca + dy * sa, -dx * sa + dy * ca
      local ux, uy = lx / rx, ly / ry
      local d = math.sqrt(ux * ux + uy * uy)
      if d < 0.995 then
        local nx, ny = ux * ca - uy * sa, ux * sa + uy * ca
        local c
        if o.color then c = o.color(lx, ly, nx, ny) end
        if c == nil then c = tone(ramp, nx, ny, o.bias) end
        if c then self:set(x, y, c, o.alpha) end
      elseif o.seam and (d - 1) * math.min(rx, ry) < 1 and self:get(x, y)
        and not (o.color and o.color(lx, ly, 0, 0) == false) then
        self:set(x, y, o.seam)
      end
    end
  end
end

-- a tapering stroke through the points; radii per point
function Kit:stroke(pts, radii, ramp, bias)
  for i = 1, #pts - 1 do
    local a, b, ra, rb = pts[i], pts[i + 1], radii[i], radii[i + 1]
    local vx, vy = b[1] - a[1], b[2] - a[2]
    local l2 = math.max(1e-6, vx * vx + vy * vy)
    local m = math.max(ra, rb) + 1
    for y = math.floor(math.min(a[2], b[2]) - m), math.ceil(math.max(a[2], b[2]) + m) do
      for x = math.floor(math.min(a[1], b[1]) - m), math.ceil(math.max(a[1], b[1]) + m) do
        local t = clamp(((x - a[1]) * vx + (y - a[2]) * vy) / l2, 0, 1)
        local qx, qy = x - a[1] - vx * t, y - a[2] - vy * t
        local r = ra + (rb - ra) * t
        if qx * qx + qy * qy <= r * r then self:set(x, y, tone(ramp, qx / r, qy / r, bias)) end
      end
    end
  end
end

-- a one pixel line; behind: only where nothing is drawn yet
function Kit:line(x0, y0, x1, y1, c, behind)
  local n = math.max(1, math.ceil(math.max(math.abs(x1 - x0), math.abs(y1 - y0))))
  for i = 0, n do
    local x, y = x0 + (x1 - x0) * i / n, y0 + (y1 - y0) * i / n
    if not (behind and self:get(x, y)) then self:set(x, y, c) end
  end
end

function Kit:outline(c, n)
  for _ = 1, n or 1 do
    local add = {}
    for y = -self.oy, self.h - self.oy - 1 do
      for x = -self.ox, self.w - self.ox - 1 do
        if not self:get(x, y) and (self:get(x + 1, y) or self:get(x - 1, y) or self:get(x, y + 1) or self:get(x, y - 1)) then
          add[#add + 1] = { x, y }
        end
      end
    end
    for _, p in ipairs(add) do self:set(p[1], p[2], c) end
  end
end

--[[ an insect wing: a see-through blade from root to tip with a pale rim and veins, drawn behind
     whatever is already there. bow bends it, width is its half width at the widest ]]
function Kit:wing(root, tip, width, o)
  local vx, vy = tip[1] - root[1], tip[2] - root[2]
  local len = math.sqrt(vx * vx + vy * vy)
  vx, vy = vx / len, vy / len
  -- half width along the wing: narrow at the root, widest past the middle, round at the tip
  local function half(t) return t < 0 and -1 or t > 1 and -1 or width * math.sin(math.pi * t ^ 0.75) ^ 0.7 end
  local R = math.ceil(len + width) + 1
  for y = math.floor(root[2]) - R, math.ceil(root[2]) + R do
    for x = math.floor(root[1]) - R, math.ceil(root[1]) + R do
      local dx, dy = x - root[1], y - root[2]
      local s, v = dx * vx + dy * vy, -dx * vy + dy * vx
      local t = s / len
      local w = half(t)
      if w >= 0 and math.abs(v) <= w and not self:get(x, y) then
        local rim = math.abs(v) > w - 0.95 or t > 0.96
        local vein = math.abs(v - w * 0.1) < 0.5 and t < 0.85
          or math.abs(v + w * 0.45) < 0.5 and t > 0.3
          or math.abs(v - w * 0.9 * (t - 0.45) * 2) < 0.5 and t > 0.45
        if rim then self:set(x, y, o.rim, o.rimAlpha or 0.85)
        elseif vein then self:set(x, y, o.vein, o.veinAlpha or 0.6)
        else self:set(x, y, o.membrane, o.alpha or 0.38) end
      end
    end
  end
end

-- writes rows of cells as one sheet; run from the repository root
function Kit.write(path, rows)
  local w, h, cols = rows[1][1].w, rows[1][1].h, 0
  for _, r in ipairs(rows) do cols = math.max(cols, #r) end
  local img = love.image.newImageData(w * cols, h * #rows)
  for r, row in ipairs(rows) do
    for c, cell in ipairs(row) do
      if cell.clipped then print(("WARNING: %s row %d cell %d is cut off at its edge"):format(path, r, c)) end
      for k, s in pairs(cell.px) do
        img:setPixel((c - 1) * w + k % w, (r - 1) * h + math.floor(k / w), tonumber(s:sub(2, 3), 16) / 255,
          tonumber(s:sub(4, 5), 16) / 255, tonumber(s:sub(6, 7), 16) / 255, cell.a[k])
      end
    end
  end
  local f = assert(io.open(path, "wb"), "run this from the repository root")
  f:write(img:encode("png"):getString())
  f:close()
  print("wrote " .. path)
end

return Kit

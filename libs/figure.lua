-- Plays the sheets of the bosses (tools/spriteGen/build.py): few keys, and many pictures drawn between them. A boss says which key
-- it is at, and may be anywhere between two (POUNCE + 0.4); the picture for that is found here, and the join when it goes over into
-- another animation.
local Smooth = require("libs.smooth")

local Figure = {}
Figure.__index = Figure
local JOIN_TIME = 0.1
local loaded = {}

function Figure.load(name)
  if loaded[name] then return loaded[name] end
  local s = setmetatable(love.filesystem.load("sprites/enemies/" .. name .. ".lua")(), Figure)
  s.image, s.quads, s.byKey, s.keys = love.graphics.newImage("sprites/enemies/" .. name .. ".png"), {}, {}, {}
  for _, t in ipairs(s.tags) do
    s.keys[t[1]] = t[2]
    for k = t[2], t[2] + t[3] - 1 do s.byKey[k] = t end
  end
  loaded[name] = s
  return s
end

-- the picture for this key now. who: a table that remembers what it showed before; clock: seconds, that stand still with the game
function Figure:frame(who, key, clock)
  local whole = math.floor(key + 1e-6)
  local tag = self.byKey[whole]
  if who.tag ~= tag then who.from, who.tag, who.since = who.tag, tag, clock end
  if who.from then
    local i = math.floor((clock - who.since) / JOIN_TIME * self.joined)
    local there, back = self.joins[who.from[1] .. ">" .. tag[1]], self.joins[tag[1] .. ">" .. who.from[1]]
    if i >= 0 and i < self.joined and (there or back) then return there and there + i or back + self.joined - 1 - i end
    who.from = nil
  end
  local at, keys, first, drawn = key - tag[2], tag[3], tag[4], tag[5]
  if tag[6] then return first + (keys > 1 and math.floor(math.min(1, math.max(0, at / (keys - 1))) * (drawn - 1) + 0.5) or 0) end
  return first + math.floor(at / keys * drawn + 1e-6) % drawn
end

local function piece(self, i, row)
  local at = (row or 0) * self.count + i
  local j, quad = (at - 1) * 6, self.quads[at]
  if not quad then
    quad = love.graphics.newQuad(self.at[j + 1], self.at[j + 2], self.at[j + 3], self.at[j + 4], self.image:getDimensions())
    self.quads[at] = quad
  end
  return quad, self.at[j + 5], self.at[j + 6], j
end

-- as love.graphics.draw would draw that picture in its whole cell. row: which of the sheet's sets of pictures, from 0
function Figure:draw(i, x, y, r, sx, sy, ox, oy, row)
  local quad, left, top = piece(self, i, row)
  sx, sy = sx or 1, sy or 1
  Smooth.draw(self.image, sx, sy, love.graphics.draw, self.image, quad, x, y, r or 0, sx, sy, (ox or self.ox) - left, (oy or self.oy) - top)
end

-- that picture upside down, sunk into the floor (y) by so many pixels
local rest
function Figure:sunk(i, x, y, by)
  local _, left, top, j = piece(self, i)
  local cut = math.max(0, math.floor(by + 0.5) - (top - self.oy)) -- the rows of it below the floor
  local w, h = self.at[j + 3], self.at[j + 4] - cut
  if h <= 0 then return end
  rest = rest or love.graphics.newQuad(0, 0, 1, 1, 1, 1)
  rest:setViewport(self.at[j + 1], self.at[j + 2] + cut, w, h, self.image:getDimensions())
  love.graphics.draw(self.image, rest, x, y + math.floor(by + 0.5), 0, 1, -1, self.ox - left, self.oy - top - cut)
end

return Figure

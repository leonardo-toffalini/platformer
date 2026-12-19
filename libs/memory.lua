local Input = require("libs.input")
local Sound = require("libs.sound")

-- What the frog sees when it swallows Tock's light, in three pictures and no words: the two of them by a lit
-- lantern; the frog leaving through a dark doorway and the first scratch on the wall; the stool empty, the wall full.
local Memory = {}
Memory.__index = Memory

local S = 2
local W, H = 480, 200                   -- art pixels; shown between two dark bands
local TOP = 120                         -- screen y of the picture
local FLOOR = 340                       -- screen y, inside the picture, that they stand on
local TIMES = { 4.2, 5.2, 5.4 }
local FADE = 0.7

local noise, floor = love.math.noise, math.floor
local images, tock, tockQuads, frog, frogArt, lantern, lanternQuads

local function px(img, x, y, c, k)
  if x >= 0 and y >= 0 and x < W and y < H then img:setPixel(x, y, c[1] * k, c[2] * k, c[3] * k, 1) end
end

local function load()
  if images then return end
  images = {}
  for n = 1, 2 do -- without and with the doorway
    local d = love.image.newImageData(W, H)
    for y = 0, H - 1 do for x = 0, W - 1 do
      if y < 168 then
        local g = math.sin((x + math.sin(y * 0.03) * 3 + noise(x * 0.03, y * 0.01) * 8) * 0.5) + (noise(x * 0.5, y * 0.04, 3) - 0.5) * 1.6
        px(d, x, y, g > 0.95 and { 0.34, 0.24, 0.15 } or g < -0.4 and { 0.17, 0.12, 0.08 } or { 0.24, 0.17, 0.11 }, 1)
      else
        local r = math.sqrt((x - 230) ^ 2 + ((y - 184) * 7) ^ 2) % 15
        px(d, x, y, y < 170 and { 0.63, 0.48, 0.31 } or r < 2 and { 0.3, 0.2, 0.12 } or { 0.5, 0.37, 0.23 }, 1)
      end
    end end
    if n == 2 then
      for y = 62, 167 do for x = 384, 448 do
        local u = (x - 416) / 32
        if y > 62 + 34 * (1 - math.sqrt(math.max(0, 1 - u * u))) then px(d, x, y, { 0.02, 0.03, 0.04 }, 1) end
      end end
    end
    -- the stool
    for x = -15, 15 do for y = -3, 3 do if (x / 15) ^ 2 + (y / 3.4) ^ 2 < 1 then px(d, 290 + x, 150 + y, { 0.7, 0.53, 0.34 }, y < 0 and 1 or 0.65) end end end
    for _, x in ipairs({ -10, -9, 8, 9 }) do for y = 153, 168 do px(d, 290 + x, y, { 0.32, 0.23, 0.15 }, x % 2 == 0 and 1 or 0.7) end end
    images[n] = love.graphics.newImage(d)
  end
  tock = love.graphics.newImage("sprites/enemies/tock.png")
  tockQuads = {}
  for _, p in ipairs({ 0, 3 }) do
    tockQuads[p] = {}
    for _, c in ipairs({ 1, 2, 3 }) do tockQuads[p][c] = love.graphics.newQuad((c - 1) * 240, p * 132, 240, 132, tock:getDimensions()) end
  end
  frogArt = require("sprites.player.frog")
  frog = love.graphics.newImage("sprites/player/frog_bare.png")
  lantern = love.graphics.newImage("sprites/shrine/lantern.png")
  lanternQuads = {}
  for i = 1, 4 do lanternQuads[i] = love.graphics.newQuad((i - 1) * 48, 0, 48, 64, lantern:getDimensions()) end
end

function Memory.new()
  load()
  return setmetatable({ scene = 1, t = 0, scratched = 0 }, Memory)
end

-- how many five-stroke tallies are on the wall at this moment: one line in the second picture, then more and more
local COLS, ROWS = 16, 6
function Memory:tallies()
  if self.scene == 1 then return 0 end
  if self.scene == 2 then return self.t > 3.9 and 1 or 0 end
  return 1 + floor(math.min(1, math.max(0, self.t - 0.7) / 2.6) ^ 2 * (COLS * ROWS * 5 - 1))
end

-- true once it is over. Jump skips it after the first second
function Memory:update(dt)
  self.t = self.t + dt
  local marks = self:tallies()
  if marks > self.scratched and self.t - (self.lastScratch or -1) > 0.07 then
    Sound.play("scratch", 0.9 + love.math.random() * 0.3)
    self.lastScratch = self.t
  end
  self.scratched = marks
  if Input.pressed("jump") and (self.scene > 1 or self.t > 1) then return true end
  if self.t > TIMES[self.scene] then
    if self.scene == 3 then return true end
    self.scene, self.t, self.lastScratch = self.scene + 1, 0, nil
  end
  return false
end

local function drawFrog(anim, frame, x, y, facing)
  local a = frogArt.anims[anim]
  local q = love.graphics.newQuad((frame % a.frames) * frogArt.cellW, (a.row - 1) * frogArt.cellH, frogArt.cellW, frogArt.cellH, frog:getDimensions())
  love.graphics.draw(frog, q, x, y, 0, facing * S, S, frogArt.originX, frogArt.originY)
end

function Memory:draw(lighting)
  local lg, n, t = love.graphics, self.scene, self.t
  local lit = n == 1 and 1 or n == 2 and math.max(0, 1 - t / 3.2) or 0
  local ambient, lights = lighting.ambient, lighting.lights
  lighting.ambient = ({ { 0.5, 0.36, 0.24 }, { 0.24 + 0.2 * lit, 0.22 + 0.1 * lit, 0.24 }, { 0.44, 0.48, 0.56 } })[n]
  lighting.lights = {}
  lighting:beginScene()
  lg.push()
  lg.translate(0, TOP)
  lg.setColor(1, 1, 1)
  lg.draw(images[n == 1 and 1 or 2], 0, 0, 0, S, S)
  local marks = self:tallies()
  for i = 0, marks - 1 do
    local five, m = floor(i / 5), i % 5
    local x, y = 350 + (five % COLS) * 26, 40 + floor(five / COLS) * 24
    if n == 2 then x, y = 520, 130 end
    lg.setColor(0.86, 0.68, 0.43)
    if m < 4 then lg.rectangle("fill", x + m * 4, y, 2, 14)
    else for k = 0, 8 do lg.rectangle("fill", x - 4 + k * 2.5, y + 11 - k, 3, 2) end end
  end
  lg.setColor(1, 1, 1)
  if n < 3 then
    lg.draw(lantern, lanternQuads[1], 640, FLOOR - 128, 0, S, S)
    lg.draw(lantern, lanternQuads[2], 640, FLOOR - 128, 0, S, S)
    lg.setColor(1, 1, 1, lit)
    lg.draw(lantern, lanternQuads[4], 640, FLOOR - 128, 0, S, S)
    lg.setColor(1, 1, 1)
  end
  local pose = n == 3 and (floor(t * 0.8) % 2 == 0 and 2 or 3) or floor(t * 1.2) % 2 + 1
  lg.draw(tock, tockQuads[n == 3 and 3 or 0][pose], 300, FLOOR, 0, S, S, 114, 112)
  if n == 1 then drawFrog("idle", floor(t * 5), 580, 303, -1)
  elseif n == 2 and t < 3 then
    local u = t / 3
    lg.setColor(1, 1, 1, math.min(1, (1 - u) * 5))
    drawFrog("run", floor(t * 12), 620 + u * 220, FLOOR, 1)
    lg.setColor(1, 1, 1)
  end
  lg.pop()
  local extra = {}
  if lit > 0 then extra[1] = { x = 708, y = TOP + FLOOR - 68, radius = 190 + 260 * lit, color = { 1.15 * lit, 0.78 * lit, 0.36 * lit } } end
  if n == 3 then extra[1] = { x = 520, y = TOP + 130, radius = 420, color = { 0.4, 0.4, 0.34 } } end
  lighting:endScene(0, 0, extra)
  if lit > 0 then
    lg.setBlendMode("add")
    lighting:glowAt(708, TOP + FLOOR - 68, 60, 1, 0.8, 0.4, 0.5 * lit)
    lg.setBlendMode("alpha")
  end
  lighting.ambient, lighting.lights = ambient, lights
  -- the dark bands, and the fade between pictures
  lg.setColor(0.01, 0.01, 0.015)
  lg.rectangle("fill", 0, 0, 960, TOP)
  lg.rectangle("fill", 0, TOP + H * S, 960, 640 - TOP - H * S)
  local a = math.max(1 - t / FADE, 1 - (TIMES[n] - t) / FADE, 0)
  lg.setColor(0.01, 0.01, 0.015, math.min(1, a))
  lg.rectangle("fill", 0, TOP, 960, H * S)
  lg.setColor(1, 1, 1)
end

return Memory

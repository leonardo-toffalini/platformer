-- Pictures with one byte to a pixel: a number in the colors of the thing they show, a quarter of what others take (tools/spriteGen/shop/build.py
-- writes them, and says what is in the files). They are read on a thread of their own and handed to the graphics card a page at a time,
-- so that the game doesn't stand still when it comes near them.
local Pictures = {}
Pictures.__index = Pictures

local READ = [[
  require("love.image") require("love.data") require("love.filesystem")
  local jobs, done = ...
  for job in function() return jobs:pop() end do
    local all, at = love.data.decompress("string", "zlib", assert(love.filesystem.read(job.file))), 1
    for i = 1, job.pages do
      local h = math.ceil(math.min(job.n - (i - 1) * job.across * job.down, job.across * job.down) / job.across) * job.h
      local size = job.w * job.across * h
      done:push({ name = job.name, page = i, data = love.image.newImageData(job.w * job.across, h, "r8", all:sub(at, at + size - 1)) })
      at = at + size
    end
  end
]]
local COLORED = [[
  uniform Image colors;
  vec4 effect(vec4 tint, Image pages, vec2 at, vec2 screen) {
    return Texel(colors, vec2((floor(Texel(pages, at).r * 255.0 + 0.5) + 0.5) / 256.0, 0.5)) * tint;
  }]]
local shader

-- folder: where pictures.lua and the files are
function Pictures.new(folder)
  local self = setmetatable({ things = love.filesystem.load(folder .. "/pictures.lua")(), folder = folder, left = 0 }, Pictures)
  self.ms, self.things.ms = self.things.ms, nil
  for _, t in pairs(self.things) do t.pages, t.looks = {}, {} end
  return self
end

-- starts reading them, if nobody has yet
function Pictures:read()
  if self.thread then return end
  local jobs = love.thread.newChannel()
  self.done, self.thread = love.thread.newChannel(), love.thread.newThread(READ)
  for name, t in pairs(self.things) do
    local pages = math.ceil(t.n / (t.across * t.down))
    self.left = self.left + pages
    jobs:push({ name = name, file = self.folder .. "/" .. name .. ".pics", pages = pages, n = t.n, w = t.w, h = t.h, across = t.across, down = t.down })
  end
  self.thread:start(jobs, self.done)
end

-- takes the next page that has been read. wait: until there is one
function Pictures:take(wait)
  if self.left == 0 then return end
  local got = wait and self.done:demand(1) or self.done:pop()
  if not got then
    if self.thread:getError() then error(self.thread:getError()) end
    return
  end
  local image = love.graphics.newImage(got.data)
  image:setFilter("nearest", "nearest")
  self.things[got.name].pages[got.page] = image
  self.left = self.left - 1
end

-- for when they come into view: all of them, now
function Pictures:ready()
  self:read()
  while self.left > 0 do self:take(true) end
end

-- the colors of a thing: k is how bright, and the rest of the way they go toward { r, g, b } (0 to 255), as for what is further off
local function look(t, k, toward)
  local data, i = love.image.newImageData(256, 1), 0
  for r, g, b, a in t.colors:gmatch("(%x%x)(%x%x)(%x%x)(%x%x)") do
    local c = { tonumber(r, 16), tonumber(g, 16), tonumber(b, 16) }
    for n = 1, 3 do if k then c[n] = math.floor(c[n] * k + toward[n] * (1 - k) * 0.6) end end
    data:setPixel(i, 0, c[1] / 255, c[2] / 255, c[3] / 255, tonumber(a, 16) / 255)
    i = i + 1
  end
  local image = love.graphics.newImage(data)
  image:setFilter("nearest", "nearest")
  return image
end

-- draws picture f, from 0, with its origin at x, y. flip: turned around. k, toward: see look
function Pictures:draw(name, f, x, y, flip, k, toward)
  local lg, t = love.graphics, self.things[name]
  shader = shader or lg.newShader(COLORED)
  t.looks[k or 1] = t.looks[k or 1] or look(t, k, toward)
  t.quad = t.quad or lg.newQuad(0, 0, t.w, t.h, 1, 1)
  local on = t.across * t.down
  local page, i = t.pages[math.floor(f / on) + 1], f % on
  t.quad:setViewport(i % t.across * t.w, math.floor(i / t.across) * t.h, t.w, t.h, page:getDimensions())
  local before = lg.getShader()
  lg.setShader(shader)
  shader:send("colors", t.looks[k or 1])
  lg.draw(page, t.quad, flip and x + 1 or x, y, 0, flip and -1 or 1, 1, t.x, t.y)
  lg.setShader(before)
end

return Pictures

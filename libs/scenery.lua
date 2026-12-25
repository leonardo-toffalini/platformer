-- Keeps what libs/terrain.lua has painted, in LÖVE's save folder, as painting is slow: LÖVE runs without the compiler on Apple's
-- chips. A pane has one file, scenery/<level>/<column>,<row>, which starts with a key made from all it was painted from: its
-- job (libs/room.lua) and the painters' own code. When either changes the key no longer fits, and the pane is painted and
-- written again. The folder can be deleted at any time.
-- Runs on the painter threads (libs/terrainThread.lua).
local Scenery = {}

local PAINTERS = { "libs/terrain.lua", "libs/wilds.lua", "libs/bigtree.lua", "libs/terrainThread.lua", "libs/scenery.lua" }
local KEY = 32 -- letters of a key, and of the sum over the pictures that finds a damaged file

local function hash(s) return love.data.encode("string", "hex", love.data.hash("md5", s)) end

-- a value written out, always in the same order
local function write(v, out)
  if type(v) ~= "table" then
    out[#out + 1] = type(v) == "number" and ("%.17g"):format(v) or type(v) .. ":" .. tostring(v)
    out[#out + 1] = ";"
    return
  end
  local names = {}
  for name in pairs(v) do names[#names + 1] = name end
  table.sort(names, function(a, b)
    if type(a) ~= type(b) then return type(a) == "number" end
    return a < b
  end)
  out[#out + 1] = "{"
  for _, name in ipairs(names) do write(name, out) write(v[name], out) end
  out[#out + 1] = "}"
end

local painters -- the painters' code
function Scenery.key(job)
  if not painters then
    painters = {}
    for i, file in ipairs(PAINTERS) do painters[i] = assert(love.filesystem.read(file)) end
    painters = table.concat(painters)
  end
  local out = {}
  write(job, out)
  return hash(painters .. table.concat(out))
end

-- The file: the key, the sum, and packed the pictures: a line that lists them ("front 0 480 320,depth 1.5 544 384,..."), then
-- their pixels one after another

-- what was painted with this key: { front, depths, covers } as image data, or nil
function Scenery.load(file, key)
  local all = love.filesystem.read(file)
  if not all or all:sub(1, KEY) ~= key then return nil end
  local packed = all:sub(2 * KEY + 1)
  if hash(packed) ~= all:sub(KEY + 1, 2 * KEY) then return nil end
  local data = love.data.decompress("string", "zlib", packed)
  local list, at = data:match("^([^\n]*)\n()")
  local got = { depths = {}, covers = {} }
  for kind, n, w, h in list:gmatch("(%a+) (%S+) (%d+) (%d+)") do
    w, h, n = tonumber(w), tonumber(h), tonumber(n)
    local picture = love.image.newImageData(w, h, "rgba8", data:sub(at, at + w * h * 4 - 1))
    at = at + w * h * 4
    if kind == "front" then got.front = picture elseif kind == "depth" then got.depths[n] = picture else got.covers[n] = picture end
  end
  return got
end

-- when it can't be written, a full disk say, the pane is just painted again the next time
function Scenery.save(file, key, got)
  local list, pixels = {}, {}
  local function add(kind, n, picture)
    list[#list + 1] = ("%s %s %d %d"):format(kind, n, picture:getDimensions())
    pixels[#pixels + 1] = picture:getString()
  end
  add("front", 0, got.front)
  for n, picture in pairs(got.depths) do if picture then add("depth", n, picture) end end
  for n, picture in pairs(got.covers) do add("cover", n, picture) end
  local packed = love.data.compress("string", "zlib", table.concat(list, ",") .. "\n" .. table.concat(pixels))
  love.filesystem.createDirectory(file:match("^(.*)/"))
  love.filesystem.write(file, key .. hash(packed) .. packed)
end

return Scenery

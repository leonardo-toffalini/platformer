-- a painted pane is kept until something it was painted from changes, and a damaged file is never used
local Scenery = require("libs.scenery")
local files, code = {}, "code"
local function sum(s) local h = 7 for i = 1, #s do h = (h * 31 + s:byte(i)) % 2 ^ 40 end return ("%032d"):format(h) end
local function picture(w, h, s) return { s = s, getDimensions = function() return w, h end, getString = function() return s end } end
love.data = { hash = function(_, s) return sum(s) end, encode = function(_, _, s) return s end, compress = function(_, _, s) return s end, decompress = function(_, _, s) return s end }
love.filesystem = { read = function(f) if f:find("%.lua$") then return code end return files[f] end, write = function(f, s) files[f] = s end, createDirectory = function() end }
love.image = { newImageData = function(w, h, _, s) assert(#s == w * h * 4) return picture(w, h, s) end }

local function job() return { rows = { "..#", "###" }, wx = 480, areas = { { 1, 2, 1 } }, above = { false, true, false }, place = "canopy" } end
local key = Scenery.key(job())
assert(key == Scenery.key(job()), "the same pane has the same key")
for name, value in pairs({ rows = { "..#", "#.#" }, wx = 960, areas = {}, above = { true, true, false }, place = "trunk", tallies = true }) do
  local j = job()
  j[name] = value
  assert(Scenery.key(j) ~= key, name .. " changes the key")
end

local file = "scenery/hollow/0,0"
assert(not Scenery.load(file, key), "nothing is there yet")
Scenery.save(file, key, { front = picture(1, 2, "\n1234,67"), depths = { [1] = picture(1, 1, "aaaa"), [1.5] = picture(1, 1, "bbbb"), [2] = false }, covers = { picture(1, 1, "cccc") } })
local got = Scenery.load(file, key)
assert(got.front.s == "\n1234,67" and got.depths[1].s == "aaaa" and got.depths[1.5].s == "bbbb" and not got.depths[2] and got.covers[1].s == "cccc", "it comes back as it was")
assert(not Scenery.load(file, sum("another")), "with another key it is painted again")
local whole = files[file]
files[file] = whole:sub(1, -3) assert(not Scenery.load(file, key), "a file cut short is not used")
files[file] = whole:sub(1, 10) assert(not Scenery.load(file, key), "not even one with half a key")

-- What tools/soundGen/frog.lua and forest.lua share: putting sounds together and writing them as .wav
local RATE = require("libs.frogsound").RATE
local floor, max = math.floor, math.max

local function new(length) local b = {} for i = 1, floor(length * RATE) do b[i] = 0 end return b end
local function mix(into, from, at)
  local o = floor(at * RATE)
  for i = 1, #from do if into[o + i] then into[o + i] = into[o + i] + from[i] end end
end
local function write(path, b)
  local peak = 0
  for i = 1, #b do peak = max(peak, math.abs(b[i])) end
  assert(peak < 1, path .. " clips")
  local ffi = require("ffi")
  local pcm = ffi.new("int16_t[?]", #b)
  for i = 1, #b do pcm[i - 1] = b[i] * 32767 end
  local function u32(n) return string.char(n % 256, floor(n / 256) % 256, floor(n / 65536) % 256, floor(n / 16777216)) end
  local f = assert(io.open(path .. ".wav", "wb"))
  f:write("RIFF", u32(36 + #b * 2), "WAVEfmt ", u32(16), "\1\0\1\0", u32(RATE), u32(RATE * 2), "\2\0\16\0data", u32(#b * 2), ffi.string(pcm, #b * 2))
  f:close()
  print(("%-22s %5.2f s"):format(path:match("[^/]+$"), #b / RATE))
end

return { new = new, mix = mix, write = write }

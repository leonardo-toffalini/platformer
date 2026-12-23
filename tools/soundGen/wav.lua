-- What tools/soundGen/frog.lua and forest.lua share: putting sounds together and writing them as .wav
local RATE = require("libs.frogsound").RATE
local floor, max = math.floor, math.max

local function new(length) local b = {} for i = 1, floor(length * RATE) do b[i] = 0 end return b end
local function mix(into, from, at)
  local o = floor(at * RATE)
  for i = 1, #from do if into[o + i] then into[o + i] = into[o + i] + from[i] end end
end
local function write(path, b, right) -- right: the other side, if it is in stereo
  local peak, sides = 0, right and 2 or 1
  for i = 1, #b do peak = max(peak, math.abs(b[i]), right and math.abs(right[i]) or 0) end
  assert(peak < 1, path .. " clips")
  local ffi = require("ffi")
  local pcm = ffi.new("int16_t[?]", #b * sides)
  for i = 1, #b do
    pcm[(i - 1) * sides] = b[i] * 32767
    if right then pcm[i * 2 - 1] = right[i] * 32767 end
  end
  local function u32(n) return string.char(n % 256, floor(n / 256) % 256, floor(n / 65536) % 256, floor(n / 16777216)) end
  local f = assert(io.open(path .. ".wav", "wb"))
  f:write("RIFF", u32(36 + #b * 2 * sides), "WAVEfmt ", u32(16), "\1\0" .. string.char(sides) .. "\0", u32(RATE), u32(RATE * 2 * sides), string.char(sides * 2) .. "\0\16\0data", u32(#b * 2 * sides), ffi.string(pcm, #b * 2 * sides))
  f:close()
  print(("%-22s %5.2f s"):format(path:match("[^/]+$"), #b / RATE))
end

return { new = new, mix = mix, write = write }

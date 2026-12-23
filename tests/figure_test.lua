-- the sheets with in-betweens (libs/figure.lua): every key and every join has its pictures, and nothing shows a wrong one
local made = {}
love = {
  filesystem = { load = function(p) return assert(loadfile(p)) end },
  graphics = { newImage = function() return { getDimensions = function() return 4096, 8192 end } end },
}
local Figure = require("libs.figure")
local Boss = require("libs.boss")
local n = 0
for file in io.popen("ls sprites/enemies/*.lua"):lines() do
  local name = file:match("([^/]+)%.lua$")
  if name ~= "cells" then
    n = n + 1
    local f = Figure.load(name)
    local rows = #f.at / 6 / f.count
    assert(rows == math.floor(rows) and rows >= 1, name .. ": pictures are missing")
    local names = {}
    for _, t in ipairs(f.tags) do
      names[t[1]] = true
      local who = {}
      local function shows(key, clock) return f:frame(who, key, clock) end
      assert(shows(t[2], 0) == t[4], name .. ": " .. t[1] .. " doesn't start with its first picture")
      if t[6] then assert(shows(t[2] + t[3] - 1, 1) == t[4] + t[5] - 1, name .. ": " .. t[1] .. " doesn't end with its last picture") end
      for i = 0, 400 do -- a loop at any speed stays inside its own animation
        local p = shows(t[2] + Boss.around(i / 60, 7.3, t[3]), i / 60)
        assert(p >= t[4] and p < t[4] + t[5], name .. ": " .. t[1] .. " shows a picture of another animation")
      end
      assert(shows(t[2] + Boss.around(1 / 12 - 1e-12, 24, t[3]), 9) < t[4] + t[5], name .. ": " .. t[1] .. " runs over")
    end
    for j, at in pairs(f.joins) do
      local a, b = j:match("^(.-)>(.*)$")
      assert(names[a] and names[b] and at + f.joined - 1 <= f.count, name .. ": a join that isn't there, " .. j)
    end
  end
end
assert(n >= 4)
-- a join is played once, and backwards if only the other way is drawn
local f, who = Figure.load("hush"), {}
f:frame(who, f.keys.sit, 0)
assert(f:frame(who, f.keys.crouch, 1) == f.joins["sit>crouch"] and f:frame(who, f.keys.crouch, 1.2) == f.byKey[f.keys.crouch][4])
assert(f:frame(who, f.keys.sit, 2) == f.joins["sit>crouch"] + f.joined - 1)

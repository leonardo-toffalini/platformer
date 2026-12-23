-- The settings: up and down go round the rows, jump uses the chosen one, left and right move a volume
local Input = require("libs.input")
local Settings = require("libs.settings")
local Sound = require("libs.sound")

local full, quit, held = false, false, nil
love.window = { getFullscreen = function() return full end, setFullscreen = function(v) full = v end }
love.system = { getOS = function() return "Linux" end }
love.event = { quit = function() quit = true end }
Input.override = function(action) return action == held end

local s = Settings.new()
local function press(action)
  held = action Input.update() s:update(1 / 60)
  held = nil Input.update() s:update(1 / 60)
end

press("jump")
assert(not full, "closed, it does nothing")
s:toggle()
press("jump") assert(full, "the first row turns full screen on")
press("jump") assert(not full, "and off")
for _, kind in ipairs({ "main", "music", "effects" }) do
  press("down")
  press("right") assert(Sound.levels[kind] == 10, kind .. " stops at full")
  press("left") assert(Sound.levels[kind] == 9, kind .. " goes down one step a press")
  press("jump") assert(not full and not quit, "jump does nothing on a slider")
  held = "left" for _ = 1, 120 do Input.update() s:update(1 / 60) end
  assert(Sound.levels[kind] == 0, "held, it goes on down to silence and stops there")
  press("right") assert(Sound.levels[kind] == 1, kind .. " comes up again")
end
press("down") press("jump") assert(quit and not full, "the last row quits")
quit = false
press("down") press("jump") assert(full and not quit, "down from the last row is the first")
press("up") press("jump") assert(quit, "up from the first row is the last")

-- what is heard: the hum follows music, an effect follows effects, main goes over everything
local main, last
local function source()
  local v = { isPlaying = function() return false end }
  function v:setVolume(x) self.volume = x last = self end
  for _, f in ipairs({ "setLooping", "setPitch", "setPosition", "play", "pause" }) do v[f] = function() end end
  return v
end
love.sound = { newSoundData = function() return { setSample = function() end } end }
love.audio = { newSource = source, setVolume = function(v) main = v end }
local function near(a, b) return math.abs(a - b) < 1e-9 end
Sound.setLevel("music", 10) Sound.setLevel("effects", 5)
Sound.hum(1) local hum = last
Sound.play("tap") assert(near(last.volume, 0.5), "effects at half")
assert(near(hum.volume, 0.55), "the hum doesn't follow effects")
Sound.setLevel("music", 0) assert(hum.volume == 0, "the hum goes quiet at once")
Sound.setLevel("main", 3) assert(near(main, 0.3))
love.sound, love.audio = nil, nil
for kind in pairs(Sound.levels) do Sound.levels[kind] = 10 end

-- they are kept between runs
local disk
full = false
love.filesystem.read = function() return disk end
love.filesystem.write = function(_, text) disk = text end
Settings.new():load() assert(Sound.levels.main == 10 and not full, "nothing saved yet: as it was")
Sound.setLevel("main", 0) Sound.setLevel("music", 4) full = true
s.open = true s:toggle() assert(disk, "closing the menu saves")
Sound.setLevel("main", 10) Sound.setLevel("music", 10) full = false
Settings.new():load()
assert(Sound.levels.main == 0 and Sound.levels.music == 4 and Sound.levels.effects == 10 and full, "and all of it comes back")
full = false
disk = "main 99\nbogus 3\nmusic x\nfull 0" Settings.new():load()
assert(Sound.levels.main == 10 and Sound.levels.music == 4 and Sound.levels.bogus == nil and not full, "a damaged file does no harm")
love.filesystem.read, love.filesystem.write = nil, nil
for kind in pairs(Sound.levels) do Sound.levels[kind] = 10 end

Input.override = nil

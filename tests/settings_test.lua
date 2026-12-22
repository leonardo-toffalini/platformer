-- The settings: up and down go round the rows, and jump uses the chosen one
local Input = require("libs.input")
local Settings = require("libs.settings")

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
press("down") press("jump") assert(quit and not full, "the second row quits")
quit = false
press("down") press("jump") assert(full and not quit, "down from the last row is the first")
press("up") press("jump") assert(quit, "up from the first row is the last")

Input.override = nil

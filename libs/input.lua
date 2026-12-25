-- Action-based input: keyboard and gamepad map onto the same actions.
-- Call Input.update() once per frame, before anything reads input.
local Input = {}

local keys = {
  left  = { "a", "left" },
  right = { "d", "right" },
  up    = { "w", "up" },
  down  = { "s", "down" },
  jump  = { "space", "z", "k", "c" },
  dash  = { "lshift", "rshift", "x", "j" },
  attack = { "return", "kpenter", "l", "v" },
  spit = { "f", "u" },
  map = { "m", "tab" },
  interact = { "e" },
  zoomIn = { "e", "=", "kp+" }, -- the map's
  zoomOut = { "q", "-", "kp-" },
}

local padButtons = {
  left  = { "dpleft" },
  right = { "dpright" },
  up    = { "dpup" },
  down  = { "dpdown" },
  jump  = { "a" },
  dash  = { "x", "b", "rightshoulder" },
  attack = { "y", "leftshoulder" },
  spit = {},
  map = { "back" },
  interact = { "dpup" },
  zoomIn = { "rightshoulder" },
  zoomOut = { "leftshoulder" },
}

local stickDeadzone = 0.4
local stickAxis = {
  left  = { "leftx", -1 },
  right = { "leftx", 1 },
  up    = { "lefty", -1 },
  down  = { "lefty", 1 },
  spit  = { "triggerleft", 1 },
}

-- true while the last thing pressed was on a gamepad, so the signs can show its buttons
Input.pad = false

local current, previous = {}, {}

-- Set to a function(action) -> bool to drive the game from a script
-- (used for recording demos). nil means real devices.
Input.override = nil

local function rawDown(action)
  if Input.override then return Input.override(action) and true or false end
  if love.keyboard.isDown(unpack(keys[action])) then Input.pad = false return true end
  for _, js in ipairs(love.joystick.getJoysticks()) do
    if js:isGamepad() then
      for _, b in ipairs(padButtons[action]) do
        if js:isGamepadDown(b) then Input.pad = true return true end
      end
      local axis = stickAxis[action]
      if axis and js:getGamepadAxis(axis[1]) * axis[2] > stickDeadzone then Input.pad = true return true end
    end
  end
  return false
end

function Input.update()
  for action in pairs(keys) do
    previous[action] = current[action] or false
    current[action] = rawDown(action)
  end
end

-- runs fn as if nothing were pressed: the world behind the title
function Input.without(fn)
  local a, b = current, previous
  current, previous = {}, {}
  fn()
  current, previous = a, b
end

function Input.down(action) return current[action] or false end
function Input.pressed(action) return current[action] and not previous[action] end
function Input.released(action) return previous[action] and not current[action] end

function Input.axisX()
  return (current.right and 1 or 0) - (current.left and 1 or 0)
end

function Input.axisY()
  return (current.down and 1 or 0) - (current.up and 1 or 0)
end

return Input

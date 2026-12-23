local Carving = require("libs.carving")
local Input = require("libs.input")
local Sound = require("libs.sound")

-- The settings: a carved board like the signs and the map. Esc or the gamepad's Start button opens and closes it, and
-- the game waits meanwhile. Up and down choose a row, jump or attack uses it, left
-- and right move a slider. They are kept between runs in FILE, in LÖVE's save folder.
local Settings = {}
Settings.__index = Settings

local FILE = "settings.txt" -- a line for each: its name and a number
local QUIET = os.getenv("QUIET") -- a test window (tools/quiet.sh) leaves the player's settings alone

local S = 3 -- screen pixels per art pixel
local LIFE, SEED = 2, 17
local W, TOP, ROW = 154, 22, 16 -- art pixels
local BAR = W - 55 -- where the sliders start; each tenth is 4 wide
local WARM, PALE = { 1, 0.78, 0.3 }, { 0.87, 0.71, 0.49 }
local floor = math.floor

-- LÖVE doesn't notice when the green button of a macOS window changes it, so there the size tells
-- shortcut: 50 px is more than a notch takes and less than the menu bar with a title bar; ask Cocoa if that ever changes
local function isFull()
  if love.system.getOS() ~= "OS X" then return love.window.getFullscreen() end
  local w, h = love.window.getMode()
  local dw, dh = love.window.getDesktopDimensions(select(3, love.window.getPosition()))
  return w == dw and dh - h < 50
end

local function toggleFull()
  local full = isFull()
  love.window.setFullscreen(full) -- first what it already is: LÖVE ignores a change it believes was made
  love.window.setFullscreen(not full)
end

local ROWS = {
  { "full screen", use = toggleFull, on = isFull },
  { "main volume", level = "main" },
  { "music volume", level = "music" },
  { "effects volume", level = "effects" },
  { "quit", use = function() love.event.quit() end },
}
local H = TOP + #ROWS * ROW + 6

function Settings.new() return setmetatable({ open = false, fade = 0, row = 1, wait = 0 }, Settings) end

function Settings:toggle()
  self.open, self.row = not self.open, 1
  Sound.play(self.open and "uiOpen" or "uiClose")
  if not self.open then self:save() end
end

function Settings:load()
  if QUIET then return end
  for name, value in (love.filesystem.read(FILE) or ""):gmatch("(%a+) (%d+)") do
    if Sound.levels[name] then Sound.setLevel(name, tonumber(value))
    elseif name == "full" and value == "1" then love.window.setFullscreen(true) end
  end
end

function Settings:save()
  if QUIET then return end
  local lines = { "full " .. (isFull() and 1 or 0) }
  for name, level in pairs(Sound.levels) do lines[#lines + 1] = name .. " " .. level end
  love.filesystem.write(FILE, table.concat(lines, "\n"))
end

function Settings:update(dt)
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
  if not self.open then return end
  if Input.pressed("up") then self.row = (self.row - 2) % #ROWS + 1 end
  if Input.pressed("down") then self.row = self.row % #ROWS + 1 end
  if Input.pressed("up") or Input.pressed("down") then Sound.play("uiMove") end
  local row, dir = ROWS[self.row], Input.axisX()
  if row.use and (Input.pressed("jump") or Input.pressed("attack")) then Sound.play("uiPick") row.use() end
  self.wait = self.wait - dt
  local tapped = Input.pressed("left") or Input.pressed("right")
  if row.level and dir ~= 0 and (tapped or self.wait <= 0) then -- held, it keeps moving
    self.wait = tapped and 0.35 or 0.08
    Sound.setLevel(row.level, Sound.levels[row.level] + dir)
    if row.level ~= "music" then Sound.play("uiSlide") end -- to hear how loud it is now
  end
end

local function carve()
  local img, px = Carving.blank(W + 4, H + 4)
  Carving.planks(px, LIFE, W, { TOP - 4, H }, SEED)
  local cuts = {}
  local function cut(x, y) cuts[#cuts + 1] = { x + 2, y + 2 } end
  Carving.write(cut, "settings", floor((W - Carving.widthOf("settings")) / 2), 5, SEED, 0)
  for i, row in ipairs(ROWS) do
    local y = TOP + (i - 1) * ROW
    Carving.write(cut, row[1], 20, y + 2, SEED, i)
    if row.on then -- a box, filled in while it is on
      for q = 0, 8 do cut(W - 22 + q, y + 1) cut(W - 22 + q, y + 9) cut(W - 22, y + 1 + q) cut(W - 14, y + 1 + q) end
    elseif row.level then -- a groove, filled in as far as it is turned up
      for q = 0, 41 do cut(BAR + q, y + 3) cut(BAR + q, y + 7) end
      for q = 4, 6 do cut(BAR, y + q) cut(BAR + 41, y + q) end
    end
  end
  Carving.carve(px, LIFE, cuts)
  return Carving.finish(img)
end

function Settings:draw(width, height)
  if self.fade <= 0 then return end
  self.board = self.board or carve()
  local lg, a = love.graphics, self.fade
  lg.setColor(0.01, 0.02, 0.03, 0.74 * a)
  lg.rectangle("fill", 0, 0, width, height)
  local x, y = floor((width - W * S) / 2), floor((height - H * S) / 2 + (1 - a) * 20)
  lg.setColor(0, 0, 0, 0.5 * a)
  lg.draw(self.board, x - 2 * S + 8, y - 2 * S + 12, 0, S)
  lg.setColor(0.94, 0.9, 0.84, a)
  lg.draw(self.board, x - 2 * S, y - 2 * S, 0, S)
  for i, row in ipairs(ROWS) do
    local ry = y + (TOP + (i - 1) * ROW) * S
    if row.on and row.on() then
      lg.setColor(WARM[1], WARM[2], WARM[3], a)
      lg.rectangle("fill", x + (W - 20) * S, ry + 3 * S, 5 * S, 5 * S)
    end
    if row.level then
      local full = Sound.levels[row.level] * 4
      lg.setColor(WARM[1], WARM[2], WARM[3], a)
      lg.rectangle("fill", x + (BAR + 1) * S, ry + 4 * S, full * S, 3 * S)
      lg.setColor(PALE[1], PALE[2], PALE[3], a)
      lg.rectangle("fill", x + (BAR + full) * S, ry + S, 2 * S, 9 * S)
    end
    if i == self.row then -- an arrow beside the chosen row
      lg.setColor(PALE[1], PALE[2], PALE[3], a)
      for q = 0, 3 do lg.rectangle("fill", x + (11 + q) * S, ry + (2 + q) * S, S, (7 - 2 * q) * S) end
    end
  end
  lg.setColor(1, 1, 1)
end

return Settings

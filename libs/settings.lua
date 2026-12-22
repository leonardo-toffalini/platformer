local Carving = require("libs.carving")
local Input = require("libs.input")

-- The settings: a carved board like the signs and the map. Esc or the gamepad's Start button opens and closes it, and
-- the game waits meanwhile. Up and down choose a row, jump or attack uses it.
local Settings = {}
Settings.__index = Settings

local S = 3 -- screen pixels per art pixel
local LIFE, SEED = 2, 17
local W, TOP, ROW = 110, 22, 16 -- art pixels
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
  { "quit", use = function() love.event.quit() end },
}
local H = TOP + #ROWS * ROW + 6

function Settings.new() return setmetatable({ open = false, fade = 0, row = 1 }, Settings) end

function Settings:toggle() self.open, self.row = not self.open, 1 end

function Settings:update(dt)
  self.fade = math.max(0, math.min(1, self.fade + (self.open and 7 or -7) * dt))
  if not self.open then return end
  if Input.pressed("up") then self.row = (self.row - 2) % #ROWS + 1 end
  if Input.pressed("down") then self.row = self.row % #ROWS + 1 end
  if Input.pressed("jump") or Input.pressed("attack") then ROWS[self.row].use() end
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
    if i == self.row then -- an arrow beside the chosen row
      lg.setColor(PALE[1], PALE[2], PALE[3], a)
      for q = 0, 3 do lg.rectangle("fill", x + (11 + q) * S, ry + (2 + q) * S, S, (7 - 2 * q) * S) end
    end
  end
  lg.setColor(1, 1, 1)
end

return Settings

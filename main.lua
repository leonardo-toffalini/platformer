local Player = require("libs.player")
local Platform = require("libs.platform")
local Input = require("libs.input")
-- local Background = require("libs.background")
local sti = require("libs.sti")

local scale = 2
local windowWidth, windowHeight = 960, 640

function love.load()
  -- set the default resizing properties
  love.graphics.setDefaultFilter("nearest", "nearest")

  platforms = {}
  gameMap = sti("maps/gameMap.lua")

  love.window.setMode(windowWidth, windowHeight)

  if gameMap.layers["platforms"] then
    for _, obj in pairs(gameMap.layers["platforms"].objects) do
      platforms[#platforms+1] = Platform(scale * obj.x, scale * obj.y, scale * obj.width, scale * obj.height, {255, 0, 0})
    end
    gameMap.layers["platforms"].visible = false
  end
  -- the screen edges are solid walls (and can be wall-jumped off)
  platforms[#platforms+1] = Platform(-100, -2000, 100, 2000 + windowHeight, {255, 0, 0})
  platforms[#platforms+1] = Platform(windowWidth, -2000, 100, 2000 + windowHeight, {255, 0, 0})

  player = Player(40, 349) -- standing on the left ledge (top at y = 385.7)
  -- background = Background()
end

function love.update(dt)
  -- a long frame (window drag, breakpoint) must not launch the player through walls
  dt = math.min(dt, 1 / 30)
  Input.update()
  player:update(platforms, dt)
end

function love.draw()
  -- background:draw()
  local sx, sy = player:getShake()
  love.graphics.clear(20 / 255, 23 / 255, 43 / 255) -- wall colour, so screen shake shows no black edges
  love.graphics.setColor(1, 1, 1)
  gameMap:draw(sx, sy, scale, scale)
  love.graphics.push()
  love.graphics.translate(sx, sy)
  if player.showHitbox then
    for _, platform in ipairs(platforms) do
      platform:draw()
    end
  end
  player:draw()
  love.graphics.pop()
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  elseif key == "f1" then
    player.showHitbox = not player.showHitbox
  elseif key == "r" then
    player:respawn()
  end
end

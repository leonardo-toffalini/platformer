local Player = require("libs.player")
local Platform = require("libs.platform")
local Input = require("libs.input")
local Lighting = require("libs.lighting")
local Atmosphere = require("libs.atmosphere")
local Beetle = require("libs.beetle")
local Fly = require("libs.fly")
local sti = require("libs.sti")

local scale = 2
local windowWidth, windowHeight = 960, 640

local lighting, atmosphere
local backLayers, frontLayers = {}, {}
local enemies = {}
local hitstop = 0 -- the whole game freezes for a moment when the tongue connects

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
  -- enemies are points in the "enemies" object layer: beetles at their feet, flies at the middle of
  -- where they hover
  if gameMap.layers["enemies"] then
    for _, obj in pairs(gameMap.layers["enemies"].objects) do
      if obj.type == "beetle" then enemies[#enemies + 1] = Beetle(scale * obj.x, scale * obj.y)
      elseif obj.type == "fly" then enemies[#enemies + 1] = Fly(scale * obj.x, scale * obj.y) end
    end
    gameMap.layers["enemies"].visible = false
  end
  -- the screen edges are solid walls (and can be wall-jumped off)
  platforms[#platforms+1] = Platform(-100, -2000, 100, 2000 + windowHeight, {255, 0, 0})
  platforms[#platforms+1] = Platform(windowWidth, -2000, 100, 2000 + windowHeight, {255, 0, 0})

  -- the water is drawn between the background layers and the ground
  for _, layer in ipairs(gameMap.layers) do
    if layer.type == "tilelayer" and layer.visible then
      table.insert(layer.name == "foreground" and frontLayers or backLayers, layer)
    end
  end

  lighting = Lighting.new(windowWidth, windowHeight, { 0.36, 0.4, 0.52 })
  lighting:addFromMap(gameMap, scale)
  atmosphere = Atmosphere.new(windowWidth, windowHeight, lighting)

  player = Player(40, 357) -- standing on the left ledge (top at y = 385.7)
end

local function overlaps(ax, ay, aw, ah, b)
  return ax < b.x + b.w and ax + aw > b.x and ay < b.y + b.h and ay + ah > b.y
end

-- the tongue hits each enemy at most once per swipe; touching a live enemy hurts the frog
local function combat()
  local tx, ty, tw, th = player:getTongueHitbox()
  for _, e in ipairs(enemies) do
    if tx and e:isSolidToPlayer() and e.lastSwipe ~= player.swipeId and overlaps(tx, ty, tw, th, e) then
      e.lastSwipe = player.swipeId
      if e:hit(player) then
        player:tongueHit(e.x + e.w / 2, e.y + e.h / 2)
        atmosphere:burst(e.x + e.w / 2, e.y + e.h / 2)
        hitstop = 0.07
      end
    elseif e:isSolidToPlayer() and overlaps(player.x, player.y, player.w, player.h, e) then
      if player:hurt(e.x + e.w / 2) and e.stung then e:stung(player) end
    end
  end
end

function love.update(dt)
  -- dt is always 1/60 (see love.run below); the clamp only guards other callers
  dt = math.min(dt, 1 / 30)
  if hitstop > 0 then
    -- frozen frame: input keeps its previous state, so presses made now still count afterwards
    hitstop = hitstop - dt
    lighting:update(dt)
    return
  end
  Input.update()
  local wasAbove = player.y + player.h < atmosphere.waterY
  player:update(platforms, dt)
  if wasAbove and player.y + player.h >= atmosphere.waterY then
    atmosphere:splash(player.x + player.w / 2)
  end
  for _, e in ipairs(enemies) do e:update(platforms, dt, player) end
  combat()
  lighting:update(dt)
  atmosphere:update(dt)
end

local function drawLayers(layers, ox, oy)
  love.graphics.push()
  love.graphics.translate(ox, oy)
  love.graphics.scale(scale)
  for _, layer in ipairs(layers) do gameMap:drawLayer(layer) end
  love.graphics.pop()
end

function love.draw()
  local sx, sy = player:getShake()
  sx, sy = math.floor(sx + 0.5), math.floor(sy + 0.5)

  lighting:beginScene()
  -- the background is pushed back: darker and cooler, so the frog and the ground stand out
  love.graphics.setColor(0.72, 0.8, 0.95)
  drawLayers(backLayers, sx, sy)
  love.graphics.setColor(1, 1, 1)
  love.graphics.push()
  love.graphics.translate(sx, sy)
  atmosphere:drawWater()
  love.graphics.pop()
  drawLayers(frontLayers, sx, sy)

  love.graphics.push()
  love.graphics.translate(sx, sy)
  for _, e in ipairs(enemies) do e:draw() end
  player:draw()
  atmosphere:drawMist()
  love.graphics.pop()

  -- a faint light around the frog keeps it readable in the dark
  local px, py = player.x + player.w / 2 + sx, player.y + player.h / 2 + sy
  lighting:endScene(sx, sy, {
    { x = px - sx, y = py - sy, radius = 100, color = { 0.75, 0.72, 0.62 } },
  })
  lighting:drawGlows(sx, sy)
  love.graphics.setBlendMode("add")
  for _, e in ipairs(enemies) do e:drawGlow(lighting, sx, sy) end
  love.graphics.setBlendMode("alpha")
  atmosphere:drawGlowing(sx, sy)

  if player.showHitbox then
    love.graphics.push()
    love.graphics.translate(sx, sy)
    for _, platform in ipairs(platforms) do
      platform:draw()
    end
    for _, e in ipairs(enemies) do e:drawDebug() end
    player:drawDebug()
    love.graphics.pop()
  end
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

-- Locked frame rate: the game always steps at exactly 60 updates per second, so movement
-- feels the same on every machine, and it only redraws after a step.
local STEP = 1 / 60
function love.run()
  if love.load then love.load(love.arg.parseGameArguments(arg), arg) end
  love.timer.step()
  local acc = 0
  return function()
    love.event.pump()
    for name, a, b, c, d, e, f in love.event.poll() do
      if name == "quit" then
        if not love.quit or not love.quit() then return a or 0 end
      end
      love.handlers[name](a, b, c, d, e, f)
    end
    -- never try to catch up more than a few steps (window drag, breakpoint)
    acc = math.min(acc + love.timer.step(), STEP * 4)
    local stepped = false
    while acc >= STEP do
      love.update(STEP)
      acc = acc - STEP
      stepped = true
    end
    if stepped and love.graphics.isActive() then
      love.graphics.origin()
      love.graphics.clear(love.graphics.getBackgroundColor())
      love.draw()
      love.graphics.present()
    end
    love.timer.sleep(0.001)
  end
end

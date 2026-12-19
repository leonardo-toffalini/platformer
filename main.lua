local Player = require("libs.player")
local Input = require("libs.input")
local Lighting = require("libs.lighting")
local Atmosphere = require("libs.atmosphere")
local Beetle = require("libs.beetle")
local Fly = require("libs.fly")
local Room = require("libs.room")
local HUD = require("libs.hud")
local Death = require("libs.death")
local Marker = require("libs.marker")
local Shrine = require("libs.shrine")

local scale = 2
local windowWidth, windowHeight = 960, 640

local room, pane       -- the room, and the pane (screen) the frog is in
local solids = {}      -- what the frog and enemies collide with in this pane
local lighting, atmosphere
local enemies = {}
local hitstop = 0      -- the whole game freezes for a moment when the tongue connects
local safe             -- last solid ground the frog stood on, for coming back from thorns and water
local fall             -- falling-into-thorns-or-water sequence: { t = time left, phase = "out"/"in" }
local fadeAlpha = 0
local caption = { text = "", t = 0 }
local seenPane = {}
local font, captionFont
local hud
local marker           -- points at the frog while it is above the screen
local death            -- the death sequence while it plays, else nil
local deaths = 0       -- shown only on the death screen
local checkpoint       -- where dying brings the frog back: the last shrine touched, or the start
local atShrine = false -- touching a shrine right now (it acts once per touch)

-- for test tools: the current pane, its collision, enemies and whether a fall is under way
function GAMESTATE() return pane, solids, enemies, fall end

local function enterPane(p)
  pane = p
  solids = room:collisionFor(p)
  enemies = {}
  for _, sp in ipairs(p.spawns) do
    enemies[#enemies + 1] = (sp.type == "beetle" and Beetle or Fly)(sp.x, sp.y)
  end
  for _, e in ipairs(enemies) do e.appear = 0 end
  lighting:clear()
  for _, t in ipairs(p.lightTiles) do lighting:addTile(t.tile, t.x, t.y, scale) end
  atmosphere:reset(room:neighbour(p, 0, 1) == nil) -- water only where nothing lies below
  for _, sign in ipairs(p.signs) do sign.alpha = 0 end
  if not seenPane[p.id] then
    seenPane[p.id] = true
    caption.text, caption.t = p.title, 2.6
  end
end

-- for test tools: put the frog at x, y (feet) in the pane with this id
function PLACE(id, x, y)
  for _, p in pairs(room.panes) do
    if p.id == id then enterPane(p) player:placeAt(x, y) safe = { pane = p, x = x, y = y } end
  end
end

local startPane, startAt -- where the game (and R) starts: the P marker, or a pane given on the command line

local function restart()
  local p = startPane
  if lighting then enterPane(p) end
  player:placeAt(startAt.x, startAt.y)
  player:restoreHealth()
  safe = { pane = p, x = startAt.x, y = startAt.y }
  checkpoint = safe
  fall, fadeAlpha, death = nil, 0, nil
end

-- args[1] names the pane to start in (its id or a word of its title, e.g. "chimney"), or "demo"
function love.load(args)
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.window.setMode(windowWidth, windowHeight)
  font = love.graphics.newFont(16)
  captionFont = love.graphics.newFont(28)

  room = Room.new("maps/intro/layout.lua")
  for _, p in pairs(room.panes) do
    for i, sh in ipairs(p.shrines) do p.shrines[i] = Shrine.new(sh.x, sh.y) end
  end
  lighting = Lighting.new(windowWidth, windowHeight, { 0.36, 0.4, 0.52 })
  atmosphere = Atmosphere.new(windowWidth, windowHeight, lighting)
  local name = args and args[1]
  if name and name ~= "" and name ~= "demo" then
    startPane = room:findPane(name)
    if not startPane then error(("no pane named %q: use a pane id (A-F) or a word of its title"):format(name)) end
    startAt = room:spawnIn(startPane)
  else
    startPane = room:startPane()
    startAt = startPane.start
  end
  player = Player(startAt.x - 13, startAt.y - 28)
  hud = HUD.new(lighting)
  marker = Marker.new(player)
  restart()
end

local function overlaps(ax, ay, aw, ah, b)
  return ax < b.x + b.w and ax + aw > b.x and ay < b.y + b.h and ay + ah > b.y
end

-- out of health: the frog lies where it died; fallen into the water, it floats on the surface
local function startDeath()
  deaths = deaths + 1
  player.vx, player.vy, player.invuln, player.attacking = 0, 0, 0, false
  if atmosphere.water and player.y + player.h > atmosphere.waterY then
    player.x = math.max(20, math.min(windowWidth - 20 - player.w, player.x))
    player.y = atmosphere.waterY - player.h + 4
    atmosphere:splash(player.x + player.w / 2)
  end
  player.shake = 0.2
  death = Death.new(player.x + player.w / 2, player.y + player.h / 2, deaths, lighting,
    { text = font, title = captionFont })
end

-- try again: back at the checkpoint with full health, fading in from black
local function respawnFromDeath()
  death = nil
  enterPane(checkpoint.pane)
  player:placeAt(checkpoint.x, checkpoint.y)
  player:restoreHealth()
  safe = { pane = checkpoint.pane, x = checkpoint.x, y = checkpoint.y }
  fall, fadeAlpha = { t = 0.3, phase = "in" }, 1
end

-- thorns or water: a jolt, a fade to black, and the frog is back on the last safe ground.
-- It costs a health; the last one is a death instead
local function startFall(x, y)
  if fall or death then return end
  if player:loseHealth() then startDeath() return end
  fall = { t = 0.45, phase = "out" }
  player.shake = 0.16
  player.vx, player.vy = 0, 0
  atmosphere:burst(x, y)
end

local function updateFall(dt)
  fall.t = fall.t - dt
  if fall.phase == "out" then
    fadeAlpha = math.min(1, math.max(0, 1 - (fall.t - 0.1) / 0.3))
    if fall.t <= 0 then
      if safe.pane ~= pane then enterPane(safe.pane) end
      player:placeAt(safe.x, safe.y)
      player.invuln = 0.8
      fall = { t = 0.3, phase = "in" }
    end
  else
    fadeAlpha = math.max(0, fall.t / 0.3)
    if fall.t <= 0 then fall = nil fadeAlpha = 0 end
  end
end

-- the tongue hits each enemy at most once per attack; touching a live enemy hurts the frog
local function combat()
  local tx, ty, tw, th = player:getTongueHitbox()
  for _, e in ipairs(enemies) do
    if tx and e:isSolidToPlayer() and e.lastSwipe ~= player.swipeId and overlaps(tx, ty, tw, th, e) then
      e.lastSwipe = player.swipeId
      if e:hit(player) then
        player:tongueHit(e.x + e.w / 2, e.y + e.h / 2)
        atmosphere:burst(e.x + e.w / 2, e.y + e.h / 2)
        hitstop = player.attackKind == "swipe" and 0.07 or 0.035
      end
    elseif e:isSolidToPlayer() and overlaps(player.x, player.y, player.w, player.h, e) then
      if player:hurt(e.x + e.w / 2) then
        if e.stung then e:stung(player) end
        if player:loseHealth() then startDeath() return end
      end
    end
  end
  -- a downward poke or swipe bounces off thorns too
  local down = player.attackDir == "down" or player.attackDir == "downForward"
  for _, hz in ipairs(pane.hazards) do
    if tx and down and not player.grounded and hz.lastSwipe ~= player.swipeId and overlaps(tx, ty, tw, th, hz) then
      hz.lastSwipe = player.swipeId
      local hx = math.max(hz.x, math.min(player.x + player.w / 2, hz.x + hz.w))
      player:tongueHit(hx, hz.y)
      hitstop = player.attackKind == "swipe" and 0.05 or 0.03
    end
  end
  for _, hz in ipairs(pane.hazards) do
    if overlaps(player.x, player.y + 4, player.w, player.h - 4, hz) then
      startFall(player.x + player.w / 2, player.y + player.h)
    end
  end
end

local LEDGE_ROOM = 48 -- solid ground needed on both sides of the frog for a spot to count as safe

-- remember solid ground well away from thorns and ledges as the place to come back to
local function trackSafeGround()
  if not player.grounded or player.stun > 0 or player:onOneWayOnly(solids) then return end
  for _, hz in ipairs(pane.hazards) do
    if overlaps(player.x - 40, player.y - 40, player.w + 80, player.h + 80, hz) then return end
  end
  if player.x < 0 or player.x + player.w > windowWidth then return end
  -- near a ledge the last safe spot stays, so the frog comes back a few steps before where it fell
  local function ground(x)
    for _, s in ipairs(solids) do
      if not s.oneway and overlaps(x, player.y + player.h, 1, 1, s) then return true end
    end
  end
  if not (ground(player.x - LEDGE_ROOM) and ground(player.x + player.w + LEDGE_ROOM)) then return end
  safe = { pane = pane, x = player.x + player.w / 2, y = player.y + player.h }
end

-- touching a shrine makes it the checkpoint and refills health
local function checkShrines()
  local touching = false
  for _, sh in ipairs(pane.shrines) do
    local r = sh:rect()
    if overlaps(player.x, player.y, player.w, player.h, r) then
      touching = true
      if not atShrine then
        local healed = player.hp < player.maxHp
        if not (checkpoint and checkpoint.shrine == sh) then
          -- a new checkpoint: the last one dims, this one fills with fireflies
          if checkpoint and checkpoint.shrine then checkpoint.shrine:dim() end
          sh:light()
          caption.text, caption.t = "The lantern is lit", 2.6
        elseif healed then
          sh:pulse()
        end
        checkpoint = { pane = pane, x = sh.x, y = sh.y, shrine = sh }
        player:restoreHealth()
      end
    end
  end
  atShrine = touching
end

-- walking off the screen edge enters the neighbouring pane
local function checkPaneExit()
  local cx, cy = player.x + player.w / 2, player.y + player.h / 2
  local dx, dy = 0, 0
  if cx < 0 then dx = -1 elseif cx >= windowWidth then dx = 1
  elseif cy < 0 then dy = -1 elseif cy >= windowHeight then dy = 1 end
  if dx == 0 and dy == 0 then return end
  local n = room:neighbour(pane, dx, dy)
  if not n then
    -- fell off the bottom with nothing below: into the water
    if dy == 1 and player.y > windowHeight + 20 then startFall(cx, windowHeight) end
    return
  end
  player:shift(-dx * windowWidth, -dy * windowHeight)
  -- going up: a little lift so the frog clears the edge instead of dropping straight back
  if dy == -1 then player.vy = math.min(player.vy, -560) end
  enterPane(n)
end

function love.update(dt)
  -- dt is always 1/60 (see love.run below); the clamp only guards other callers
  dt = math.min(dt, 1 / 30)
  caption.t = math.max(0, caption.t - dt)
  hud:update(dt, player.hp, player.maxHp)
  if death then
    -- the world stays frozen; only the death sequence moves
    Input.update()
    lighting:update(dt)
    player.shake = math.max(player.shake - dt, 0)
    if death:update(dt) then respawnFromDeath() end
    return
  end
  if hitstop > 0 then
    -- frozen frame: input keeps its previous state, so presses made now still count afterwards
    hitstop = hitstop - dt
    lighting:update(dt)
    return
  end
  Input.update()
  if fall then
    updateFall(dt)
    player.shake = math.max(player.shake - dt, 0)
  else
    local wasAbove = player.y + player.h < atmosphere.waterY
    player:update(solids, dt)
    if atmosphere.water and wasAbove and player.y + player.h >= atmosphere.waterY then
      atmosphere:splash(player.x + player.w / 2)
    end
    checkPaneExit()
  end
  for _, e in ipairs(enemies) do e:update(solids, dt, player) end
  if not fall then
    combat()
    if not death and not fall then
      checkShrines()
      trackSafeGround()
    end
  end
  for _, sign in ipairs(pane.signs) do
    local near = math.abs(player.x + player.w / 2 - sign.x) < 70 and math.abs(player.y + player.h - sign.y) < 80
    sign.alpha = math.max(0, math.min(1, sign.alpha + (near and 6 or -4) * dt))
  end
  marker:update(dt, player, not fall)
  lighting:update(dt)
  for _, sh in ipairs(pane.shrines) do sh:update(dt) end
  atmosphere:update(dt)
end

local function drawSigns()
  love.graphics.setFont(font)
  for _, sign in ipairs(pane.signs) do
    if sign.alpha > 0 then
      local tw = 0
      local lines = select(2, font:getWrap(sign.text, 600))
      for _, l in ipairs(lines) do tw = math.max(tw, font:getWidth(l)) end
      local th = #lines * font:getHeight()
      local w, h = tw + 28, th + 18
      local x = math.floor(math.max(8, math.min(windowWidth - w - 8, sign.x - w / 2)))
      local y = math.floor(sign.y - 64 - h)
      love.graphics.setColor(0.04, 0.06, 0.08, 0.82 * sign.alpha)
      love.graphics.rectangle("fill", x, y, w, h, 6, 6)
      love.graphics.setColor(0.95, 0.78, 0.45, 0.7 * sign.alpha)
      love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1, 6, 6)
      love.graphics.setColor(0.93, 0.95, 0.88, sign.alpha)
      love.graphics.printf(sign.text, x + 14, y + 9, tw, "center")
    end
  end
end

local function drawCaption()
  if caption.t <= 0 then return end
  local a = math.min(1, caption.t / 0.8, (2.6 - caption.t) / 0.4)
  love.graphics.setFont(captionFont)
  love.graphics.setColor(0, 0, 0, 0.6 * a)
  love.graphics.printf(caption.text, 2, 58, windowWidth, "center")
  love.graphics.setColor(0.98, 0.86, 0.6, a)
  love.graphics.printf(caption.text, 0, 56, windowWidth, "center")
end

function love.draw()
  local sx, sy = player:getShake()
  sx, sy = math.floor(sx + 0.5), math.floor(sy + 0.5)

  lighting:beginScene()
  love.graphics.push()
  love.graphics.translate(sx, sy)
  -- the background is pushed back: darker and cooler, so the frog and the ground stand out
  love.graphics.setColor(0.72, 0.8, 0.95)
  room:drawBack(pane)
  love.graphics.setColor(1, 1, 1)
  if atmosphere.water then atmosphere:drawWater() end
  room:drawFront(pane)
  for _, e in ipairs(enemies) do e:draw() end
  for _, sh in ipairs(pane.shrines) do sh:draw() end
  if death then player:drawDead(death:pose())
  elseif not (fall and fall.phase == "in" and fadeAlpha > 0.95) then player:draw() end
  atmosphere:drawMist()
  love.graphics.pop()

  -- a faint light around the frog keeps it readable in the dark
  local px, py = player.x + player.w / 2, player.y + player.h / 2
  local lights = {
    { x = px, y = py, radius = 100 * (death and 1 - death:darkness() or 1), color = { 0.75, 0.72, 0.62 } },
  }
  for _, sh in ipairs(pane.shrines) do lights[#lights + 1] = sh:lightSource() end
  lighting:endScene(sx, sy, lights)
  lighting:drawGlows(sx, sy)
  love.graphics.setBlendMode("add")
  for _, e in ipairs(enemies) do e:drawGlow(lighting, sx, sy) end
  love.graphics.setBlendMode("alpha")
  for _, sh in ipairs(pane.shrines) do sh:drawGlow(lighting, sx, sy) end
  love.graphics.setBlendMode("add")
  love.graphics.setBlendMode("alpha")
  atmosphere:drawGlowing(sx, sy)

  if player.showHitbox then
    love.graphics.push()
    love.graphics.translate(sx, sy)
    for _, s in ipairs(solids) do s:draw() end
    for _, hz in ipairs(pane.hazards) do hz:draw() end
    for _, e in ipairs(enemies) do e:drawDebug() end
    player:drawDebug()
    love.graphics.pop()
  end

  drawSigns()
  drawCaption()
  if not death then marker:draw(windowWidth, hud:right()) end
  if fadeAlpha > 0 then
    love.graphics.setColor(0.01, 0.02, 0.03, fadeAlpha)
    love.graphics.rectangle("fill", 0, 0, windowWidth, windowHeight)
  end
  -- over the fade, so a lost firefly is seen going out
  hud:draw(death and 1 - death:darkness() or 1)
  if death then death:draw(windowWidth, windowHeight) end
  love.graphics.setColor(1, 1, 1, 1)
end

function love.keypressed(key)
  if key == "escape" then
    love.event.quit()
  elseif key == "f1" then
    player.showHitbox = not player.showHitbox
  elseif key == "r" then
    restart()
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

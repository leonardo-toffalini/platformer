-- before all else: until this runs, the window has LÖVE's own icon. tools/iconGen draws it. On a Mac the name in the Dock is
-- in tools/froggy.sh
love.window.setIcon(love.image.newImageData("sprites/icon.png"))
love.window.setTitle("froggy")

local Player = require("libs.player")
local Input = require("libs.input")
local Lighting = require("libs.lighting")
local Atmosphere = require("libs.atmosphere")
local Cradle = require("libs.cradle")
local Knot = require("libs.knot")
local Windfall = require("libs.windfall")
local Shop = require("libs.shop")
local Kept = require("libs.kept")
local Lantern = require("libs.lantern")
local Toy = require("libs.toy")
local Veil = require("libs.veil")
local Grove = require("libs.grove")
local Moss = require("libs.moss")
local Heap = require("libs.heap")
local Decor = require("libs.decor")
local Obstacle = require("libs.obstacle")
local Blade = require("libs.blade")
local Mayfly = require("libs.mayfly")
local Breeze = require("libs.breeze")
local Wind = require("libs.wind")
local Sound = require("libs.sound")
local Voices = require("libs.voices")
local Ambience = require("libs.ambience")
local Room = require("libs.room")
local HUD = require("libs.hud")
local Death = require("libs.death")
local Marker = require("libs.marker")
local Shrine = require("libs.shrine")
local BOSSES = { tock = require("libs.tock"), hush = require("libs.hush"), spiders = require("libs.spiders"), latch = require("libs.latch"), rime = require("libs.rime"),
  briar = require("libs.briar"), vesper = require("libs.vesper"), molt = require("libs.molt"), stilt = require("libs.stilt"),
  withy = require("libs.withy"), snarl = require("libs.snarl"), eddy = require("libs.eddy"), dirge = require("libs.dirge"), cleave = require("libs.cleave"),
  heron = require("libs.heron"), fleet = require("libs.fleet"), swallower = require("libs.swallower"), standin = require("libs.standin") } -- by the name in the layout (boss)
local Map = require("libs.map")
local Spit = require("libs.spit")
local Settings = require("libs.settings")
local Looks = require("libs.looks")
local Platform = require("libs.platform")
local Camera = require("libs.camera")
local DebugPanel = require("libs.debugpanel")
local Editor = require("libs.editor")
local Sketch = require("libs.sketch")
local Grotto = require("libs.grotto")
local Underwood = require("libs.underwood")
local Pearls = require("libs.pearls")

local T = {
  frogLight = 100, farLight = 170, -- how far the faint light around the frog reaches; the second with a gift
  frogGlow = 1,                    -- and how strong it is
  lean = 0.25,                     -- how much of the way the frog is from the middle of the view the eye goes with it
}

local scale = 2
local windowWidth, windowHeight = 960, 640
local frame -- the finished picture, always windowWidth x windowHeight; love.run scales it to the window

local room, pane       -- the room, and the pane the frog is in
-- The frog's pane and the up to 8 around it are live: { pane, ox, oy }, where (ox, oy) is that pane's top-left
-- in the coordinates of the frog's pane. Each pane keeps its own coordinates: its enemies (pane.enemies) and
-- collision (pane.collision) live in them, and the frog is moved into them while they deal with it (inPane).
local near = {}
-- the live panes the camera can show: the frog's, those through an opening in its edges, and the corners between two
-- such. A pane behind solid wood is live but never drawn or lit, so no place shows that the frog can't see into
local seen = {}
local solids = {}      -- what the frog collides with: its pane's collision and the live panes' around it
local PW, PH = Room.paneW, Room.paneH
local cam = Camera.new(PW, PH) -- cam.x, cam.y: the view's top-left, in the coordinates of the frog's pane
cam.leanX, cam.leanY = 0, 0
local lighting, atmosphere
local map               -- the map of the panes seen so far
local settings = Settings.new()
local panel = DebugPanel.new() -- F2
local editor = Editor.new()    -- F5
local purse = Pearls.new(PW, PH) -- the money: how much the frog has, and what lies about
local hitstop = 0      -- the whole game freezes for a moment when the tongue connects
local safe             -- last solid ground the frog stood on, for coming back from thorns and water
local fall             -- falling-into-thorns-or-water sequence: { t = time left, phase = "out"/"in" }; also going to a lantern from the map (to)
local fadeAlpha = 0
local caption = { text = "", t = 0 }
local seenPane = {}
local font, captionFont
local hud
local Carving = require("libs.carving")
local stall = require("libs.stall").new() -- what the snail sells: the game waits while it is open
local reading = { open = false, k = 0, t = 0, visit = 0 } -- the close-up of a carved sign: the game waits while it is open
local marker           -- points at the frog while it is above the screen
local death            -- the death sequence while it plays, else nil
local spit = Spit.new() -- the light the frog has let go of, if any
local deaths = 0       -- shown only on the death screen
local checkpoint       -- where dying brings the frog back: the last shrine touched, or the start
local abilities        -- the moves the frog has now, a list of names
local boss             -- the boss of the last room entered that has one (libs/boss.lua); each room keeps its own (keeper)
local carried = {}     -- the small gifts of optional bosses from the levels before
local soul             -- the guardian's light, which teaches a move: { pane, x, y, t }, nil once swallowed
local wake = 0         -- the dead lantern's glow when the frog comes back: it flares once, then goes out
local woke = false
local atShrine = false -- touching a shrine right now (it acts once per touch)

-- for test tools: the current pane, the frog's collision, the pane's enemies and whether a fall is under way
function GAMESTATE() return pane, solids, pane.enemies, fall end

-- runs fn with the frog moved into the coordinates of a live pane n
local function inPane(n, fn)
  player:shift(-n.ox, -n.oy)
  local a, b, c = fn()
  player:shift(n.ox, n.oy)
  return a, b, c
end

-- the frog collides with its own pane (walls included) and the ground and logs of the live panes around it.
-- still: only what doesn't move
local function gatherSolids(still)
  local all = {}
  for _, n in ipairs(near) do
    for _, s in ipairs(n.pane.collision) do
      if still and s.moving then -- left out
      elseif n.ox == 0 and n.oy == 0 then all[#all + 1] = s
      elseif not s.edge then
        local c = Platform(s.x + n.ox, s.y + n.oy, s.w, s.h, s.c or { 0, 255, 255 })
        c.oneway, c.slick, c.moving = s.oneway, s.slick, s.moving
        all[#all + 1] = c
      end
    end
  end
  return all
end

-- how many knots are open, and whether that is enough for the doors they hold
local function knotsOpen()
  local n = 0
  for _, q in pairs(room.panes) do for _, k in ipairs(q.knots) do if k.open then n = n + 1 end end end
  return n, n >= room.knots
end

-- whether the held doors are still shut. One held by roots stands until its last root has come down
local function doorsHeld()
  if room.rootDoor then return room.rootDoor:shut() end
  return not select(2, knotsOpen())
end

-- whether the knot in the pane with this id is
local function knotOpen(id)
  for _, k in ipairs(room.byId[id].knots) do if not k.open then return false end end
  return true
end

-- a pane coming to life: fresh enemies, its cradles as they were left
local function wakePane(p)
  p.collision = room:collisionFor(p)
  for _, s in ipairs(room:bolts(p)) do p.collision[#p.collision + 1] = s end
  p.movers = {}
  for i, o in ipairs(p.moverSpots) do
    p.movers[i] = Obstacle.new(o)
    p.collision[#p.collision + 1] = p.movers[i].solid
  end
  p.blades = {}
  for i, o in ipairs(p.bladeSpots) do p.blades[i] = Blade.new(o) end
  p.toys = Toy.new(p.toySpots, p.gx * PW)
  p.water = room:neighbour(p, 0, 1) == nil and not p.dry -- water only where nothing lies below
  p.enemies = {}
  for _, q in ipairs(p.perches) do q.by = nil end
  for _, sp in ipairs(p.spawns) do
    local e = require("libs." .. sp.type)(sp.x, sp.y, sp.top)
    e.plain, e.steady, e.kind = room.plain, p.steady, sp.type
    p.enemies[#p.enemies + 1] = e
  end
  for _, e in ipairs(p.enemies) do e.appear = 0 end
  for _, k in ipairs(p.knots or {}) do p.enemies[#p.enemies + 1] = k end
  for _, f in ipairs(p.windfalls or {}) do
    p.enemies[#p.enemies + 1] = f
    if not f.open then p.collision[#p.collision + 1] = f.block end
  end
  if p.doors[1] and doorsHeld() then
    for _, d in ipairs(p.doors) do
      local s = Platform(d.x, d.y, d.w, d.h, { 255, 0, 0 })
      s.held = true
      p.collision[#p.collision + 1] = s
    end
  end
  local Guardian = p.boss and BOSSES[p.guardian]
  if Guardian and not room.sketch and not player.can[Guardian.gives] then -- whoever has its light has already met it. In a sketch it is only words
    p.keeper = p.keeper or Guardian(p.boss, p.cages, p.arena.door, p.arena)
    if not p.keeper:isDead() then p.keeper:reset() end
  end
  local k = p.keeper
  if k then
    p.enemies[1], k.kind, k.movers, k.mouths = k, p.guardian, p.movers, p.mouths
    for _, c in ipairs(k.coils or {}) do p.movers[#p.movers + 1], p.collision[#p.collision + 1] = c, c.solid end -- what of it can be stood on
    for _, part in ipairs(k.parts or {}) do p.enemies[#p.enemies + 1] = part end -- what else of it can be hit
  end
  for _, c in ipairs(p.cradles) do
    c:settle()
    p.enemies[#p.enemies + 1] = c
    if c.open then p.collision[#p.collision + 1] = c.solid end
  end
end

-- the lights of the panes that can be seen
local function lightPanes()
  lighting:clear()
  for _, n in ipairs(seen) do
    local q, ox, oy = n.pane, n.ox, n.oy
    if q.moon then
      local l = lighting:addLight({ radius = 210, color = { 0.62, 0.72, 0.8 }, flicker = 0, glow = 80, glowColor = { 0.16, 0.2, 0.22 } }, q.moon[1] * scale + ox, q.moon[2] * scale + oy)
      l.far = { q, 1, l.x, l.y }
    end
    if q.spill then
      lighting:addLight({ radius = 330, color = { 1.7, 0.72, 0.1 }, flicker = 0, glow = 230, glowColor = { 1, 0.5, 0.08 } }, (q.spill[1] + 0.5) * 32 + ox, (q.spill[2] + 0.5) * 32 + oy)
    end
    local placed = {}
    for i, l in ipairs(q.lights) do
      placed[i] = lighting:addPlaced(l.kind, l.x + ox, l.y + oy)
      if l.depth then placed[i].far = { q, l.depth, placed[i].x, placed[i].y } end
      placed[i].area = room:areaAt(q, math.floor(l.x / 32), math.floor((l.y - 1) / 32))
    end
    for _, lt in ipairs(q.lanterns or {}) do lt:carry(placed[lt.spot.light]) end
    local haze = Moss.glow(q)
    if haze then for _, c in ipairs({ 7, 22 }) do if q.cells[10][c] ~= "#" then
      lighting:addLight({ radius = 430, color = haze, flicker = 0, glow = 0, glowColor = haze }, (c + 0.5) * 32 + ox, 340 + oy).area = room:areaAt(q, c, 10)
    end end end
  end
end

-- while the view still glides away from where the frog came from, it shows panes that can't be seen from the frog's: those
-- are drawn and lit too until it has left them
local function seeInView()
  local listed, changed = {}, false
  for i = #seen, 1, -1 do
    local n = seen[i]
    listed[n] = true
    if n.passing and not cam:shows(n.ox, n.oy) then table.remove(seen, i) n.passing, changed = nil, true end
  end
  for _, n in ipairs(near) do
    if not listed[n] and cam:shows(n.ox, n.oy) then seen[#seen + 1] = n n.passing, changed = true, true end
  end
  if changed then lightPanes() end
end

-- the frog is now in pane p. seamless: it walked in, and the panes that stay live keep going as they are;
-- otherwise (a respawn, a restart) every live pane starts fresh and the camera jumps to the frog
local function enterPane(p, seamless)
  pane = p
  map:visit(p)
  local old, live = near, {}
  near, seen = {}, {}
  for dy = -1, 1 do
    for dx = -1, 1 do
      local q = room:neighbour(p, dx, dy) or room:fillAt(p, dx, dy)
      if q then
        if not (seamless and q.enemies) then wakePane(q) end
        near[#near + 1] = { pane = q, ox = dx * PW, oy = dy * PH }
        live[q] = true
        if (dx == 0 or room:opensTo(p, dx, 0)) and (dy == 0 or room:opensTo(p, 0, dy)) then seen[#seen + 1] = near[#near] end
      end
    end
  end
  for _, n in ipairs(old) do if not live[n.pane] then n.pane.enemies = nil end end
  boss = p.keeper or boss
  if not seamless then cam.snap = true spit:clear() end
  lightPanes()
  if seamless then atmosphere.water = p.water else atmosphere:reset(p.water, room.waterY) end
  Sound.hum(boss and boss:isDead() and 0 or p.hum)
  for _, sign in ipairs(p.signs) do sign.alpha = 0 end
  reading.open, reading.k, reading.visit = false, 0, 0
  if p.title ~= "" and not seenPane[p.id] then -- no title: the other half of a hall
    seenPane[p.id] = true
    caption.text, caption.t = (room.sketch and p.id:find(",") and p.id .. "  " or "") .. p.title, 2.6
  end
  -- a boss of a sketch: whoever comes into its room has what beating it gives. p.reward: words in place of what isn't decided yet
  local Guardian = room.sketch and p.boss and BOSSES[p.guardian]
  if Guardian and (p.reward or not player.can[Guardian.gives]) then
    if not p.reward then
      abilities = abilities or {}
      abilities[#abilities + 1] = Guardian.gives
      player:setAbilities(abilities)
    end
    caption.text, caption.t = p.reward or Guardian.learn, 5
  end
end

-- for test tools: put the frog at x, y (feet) in the pane with this id
function PLACE(id, x, y)
  for _, p in pairs(room.panes) do
    if p.id == id then enterPane(p) player:placeAt(x, y) safe = { pane = p, x = x, y = y } end
  end
end

local leaving            -- walking through the way down into the next level: seconds until it is dark
local startPane, startAt -- where the game (and R) starts: the P marker, or a pane given on the command line

local function restart()
  local p = startPane
  boss, soul, leaving = nil, nil, nil
  purse:clear()
  stall:reset()
  for _, q in pairs(room.panes) do q.keeper = nil for _, sh in ipairs(q.shrines) do sh:reset() end for _, h in ipairs(q.hoards) do Pearls.refill(h) end for _, c in ipairs(q.cradles) do c:reset() end for _, k in ipairs(q.knots) do k:reset() end for _, f in ipairs(q.windfalls) do f:reset() end for _, s in ipairs(q.solids) do s.torn = nil end end
  for _, root in ipairs(room.roots) do root:reset() end
  if room.rootDoor then room.rootDoor:reset() end
  map:reset()
  room:hideAreas()
  player:placeAt(startAt.x, startAt.y)
  player:restoreHealth()
  safe = { pane = p, x = startAt.x, y = startAt.y }
  checkpoint = safe
  if room.abilities then
    abilities = { unpack(p.abilities or room.abilities) }
    for _, a in ipairs(carried) do abilities[#abilities + 1] = a end
    player:setAbilities(abilities)
  end
  enterPane(p)
  wake, woke = 0, false
  fall, fadeAlpha, death = nil, 0, nil
end

-- what is alive in a pane for as long as the level is loaded
-- the scenery of a pane of a sketch, to be laid when it comes near
local function dress(p)
  local top, bottom = 1e9, -1e9
  for _, q in pairs(room.byId) do top, bottom = math.min(top, q.gy), math.max(bottom, q.gy) end
  p.dress = Underwood.new(p, Underwood.lookOf(p, top, bottom), function(c, r) return room:cellAt(p, c, r) or "#" end, function(c, r) return room:areaAt(p, c, r) end, function(x, y, ground) -- ground: for what words can be written over
    local q = room:neighbour(p, math.floor(x / PW) - p.gx, math.floor(y / PH) - p.gy) or p
    x, y = x - q.gx * PW, y - q.gy * PH
    local s = q.shop
    return not ground and Sketch.written(q, x, y) or s and y > s.y - 7 * 32 and (y < s.y or math.abs(x - s.pool) < 120) and s:clear(x, y) or false
  end)
end

local function furnish(p)
  for i, sh in ipairs(p.shrines) do p.shrines[i] = Shrine.new(sh.x, sh.y) end
  p.cradles = {}
  for i, c in ipairs(p.cradleSpots) do p.cradles[i] = Cradle(c.x, c.tied, c.rest, c.top, c.sink) end
  p.knots = {}
  local kept
  for _, root in ipairs(room.roots) do if root.knot == p.id then kept = root.kept end end
  for i, k in ipairs(p.knotSpots) do p.knots[i] = Knot(k.x, k.y, k.top, Looks[p.look].kit, kept) end
  p.windfalls = {}
  for i, o in ipairs(p.windfallSpots) do p.windfalls[i] = Windfall(o, Platform(o.x, o.y, o.w, o.h, { 255, 0, 0 })) end
  p.shop = p.def.shop and (p.shop or Shop.new(p.def.shop, p.raw))
  p.lanterns = {}
  for i, l in ipairs(p.lanternSpots or {}) do
    p.lanterns[i] = Lantern.new(l.x, l.y, l.top, p.gx * PW + l.x, Looks[p.look].kit)
    p.lanterns[i].spot = l
  end
end

-- reads a level and puts the frog at its start, or in the pane named
local function loadLevel(level, name)
  room = Room.new("maps/" .. level .. "/layout.lua", editor:layoutOf(level))
  editor:opened(level, room.layout)
  Sound.music(level)
  room.plain = level == "hollow" or room.sketch -- there the beetles and flies have no powers yet: it is where they are met first
  for _, p in pairs(room.panes) do furnish(p) end
  map = Map.new(room)
  seenPane = {}
  if name and name ~= "" and name ~= "demo" then
    startPane = room:findPane(name)
    if not startPane then error(("no pane named %q: use a pane id (a letter) or a word of its title"):format(name)) end
    startAt = room:spawnIn(startPane)
  else
    startPane = room:startPane()
    startAt = startPane.start
  end
  room:startPainting(startPane)
  if lighting then lighting.haze:enter(room) end -- at the start there is none yet: love.load does it
  if room.sketch then -- nothing grows in it, but one with a few screens gets its scenery, which follows from its rows
    if Underwood.dresses(room.layout) then for _, p in pairs(room.byId) do dress(p) end end
    return
  end
  local rooted = {} -- where the roots that hold the door run, 16 pixels to a place, and a place around them
  for _, root in ipairs(room.roots) do for i = 1, #root.points, 6 do
    local x, y = math.floor(root.points[i].x / 16), math.floor(root.points[i].y / 16)
    for dx = -1, 1 do for dy = -1, 1 do rooted[x + dx .. "," .. y + dy] = true end end
  end end
  -- the plants behind and before the frog, of all the panes now and not as it comes near: that held the game up at the edges of the panes
  for _, p in pairs(room.byId) do
    local function at(c, r) return room:cellAt(p, c, r) or "#" end
    for dx = -1, 1 do local q = room:neighbour(p, dx, 0) p.moonlit = p.moonlit or q and q.moon ~= nil end -- the moon can be seen from it
    p.veil = Heap.has(p.look) and Veil.none() or Veil.new(p, at)
    p.grove = Grove.new(p, at, function(c, r) return room:areaAt(p, c, r) ~= nil or p.raw[r] and p.raw[r][c] == "_" end)
    p.moss = Moss.new(p, at, function(c, r) return room:areaAt(p, c, r) end, function(x, y)
      return rooted[math.floor(x / 16) .. "," .. math.floor(y / 16)] or p.shop and p.shop:clear(x % PW, y % PH)
    end)
  end
end

-- for the debug panel: the frog at the start of a pane, whatever lies between, and back there if it dies. A guardian there is
-- as if never met, so the frog loses the move he gives: whoever has it doesn't meet him
local function goTo(p)
  local Guardian = p.boss and BOSSES[p.guardian]
  p.keeper, boss, soul, leaving, death, fall, fadeAlpha, hitstop = nil, nil, nil, nil, nil, nil, 0, 0
  if Guardian then panel.game.setMove(Guardian.gives, false) end
  if map.open then map:toggle() end
  stall.open = false
  enterPane(p)
  local at = room:spawnIn(p)
  player.vx, player.vy = 0, 0
  player:placeAt(at.x, at.y)
  player:restoreHealth()
  safe = { pane = p, x = at.x, y = at.y }
  checkpoint = safe
end

-- for the editor, while the game stands still: the panes around p, all of them drawn, and the frog left where it is in the world
local function look(p)
  local dx, dy = (p.gx - pane.gx) * PW, (p.gy - pane.gy) * PH
  player:shift(-dx, -dy)
  cam.x, cam.y, cam.leanX, cam.leanY = cam.x - dx, cam.y - dy, 0, 0
  local old, live = near, {}
  pane, near, seen = p, {}, {}
  for gy = -1, 1 do for gx = -1, 1 do
    local q = room:neighbour(p, gx, gy)
    if q then
      if not q.enemies then wakePane(q) end
      live[q] = true
      near[#near + 1] = { pane = q, ox = gx * PW, oy = gy * PH }
      seen[#seen + 1] = near[#near]
    end
  end end
  for _, n in ipairs(old) do if not live[n.pane] then n.pane.enemies = nil end end
  atmosphere.water = p.water
  caption.t = 0
  lightPanes()
end

-- for the editor: a pane whose layout was changed, made anew
local function rework(p)
  local ok, why = room:rework(p)
  if not ok then return nil, why end
  p.keeper = nil
  furnish(p)
  if p.dress then for dy = -1, 1 do for dx = -1, 1 do local q = room:neighbour(p, dx, dy) if q then dress(q) end end end end -- the scenery reaches over the edges
  if p.enemies then wakePane(p) lightPanes() end
  return true
end

-- the game goes on after the editor, with the frog's feet at x, y of a pane. changed: the level isn't the one that was loaded any more
local function resume(id, x, y, changed)
  if soul then soul.pane.keeper = nil end -- its light would be lost: the fight can be had again
  boss, soul, leaving, death, fall, fadeAlpha, hitstop = nil, nil, nil, nil, nil, 0, 0
  if changed then loadLevel(room.name, not room.sketch and not (startPane.start and startAt == startPane.start) and startPane.id or nil) end
  for _, q in pairs(room.panes) do q.enemies = nil end -- those that were only looked at don't stay awake
  local p = room.byId[id]
  enterPane(p)
  local at = { x = x, y = y }
  for _, s in ipairs(p.solids) do -- not inside the wood
    if x + 13 > s.x and x - 13 < s.x + s.w and y > s.y + 1 and y - 28 < s.y + s.h then at = room:spawnIn(p) or at break end
  end
  player.vx, player.vy = 0, 0
  player:placeAt(at.x, at.y)
  player:restoreHealth()
  safe = { pane = p, x = at.x, y = at.y }
  checkpoint = safe
  caption.t = 0
end

-- for the editor: the level made anew after a screen was added to a sketch or taken away, with the view where it is
local function remake()
  local was = pane.id
  loadLevel(room.name)
  look(room.byId[was] or startPane)
end

local LEVELS = { "hollow", "cradlewood", "tangle", "meadow", "reeds", "sparse" } -- in the order they are played; "level 2" is the second

local portrait, drawBoxes -- below, with the rest of the drawing

-- what the debug panel can see and do of the game
local function connectPanel()
  panel:connect({
    player = player, lighting = lighting, atmosphere = atmosphere, T = T, bosses = BOSSES, levels = LEVELS,
    panes = function() return room.panes end, goTo = goTo,
    level = function(name) carried = {} loadLevel(name) restart() end,
    setMove = function(name, on)
      player.can[name] = on or nil
      for i = #(abilities or {}), 1, -1 do if abilities[i] == name then table.remove(abilities, i) end end
      if abilities and on then abilities[#abilities + 1] = name end
    end,
    edit = function() if not death and not fall and not leaving and not map.open and not stall.open and not settings.open then editor:toggle() end end,
  })
  editor:connect({
    panel = panel, cam = cam, player = player, look = look, rework = rework, resume = resume, portrait = function(p) portrait(p) end, boxes = function(list) drawBoxes(list) end, remake = remake,
    room = function() return room end, pane = function() return pane end, near = function() return near end,
    sample = function(rows) local p = room:sample(pane, rows) furnish(p) wakePane(p) return p end,
  })
end

-- args: "level" and its number, or "intro" first for the old training room, "cradlewood" for the second level, "tangle" for the third, "meadow", "reeds" and "sparse" for the drafts of the fourth, fifth and sixth, "thorntest" and "platformtest" for the
-- test rooms, else the Hollow; then the pane to
-- start in (its id or a word of its title, e.g. "thorns"), or "demo" for the start. "sketch" and a name: a level of plain shapes, opened in the editor
function love.load(args)
  love.graphics.setDefaultFilter("nearest", "nearest")
  love.window.setMode(windowWidth, windowHeight, { resizable = true, minwidth = windowWidth / 2, minheight = windowHeight / 2 })
  settings:load()
  frame = love.graphics.newCanvas(windowWidth, windowHeight)
  frame:setFilter("linear", "linear") -- the window is rarely a whole multiple, and nearest would make the text uneven
  font = love.graphics.newFont(16)
  captionFont = love.graphics.newFont(28)

  args = args or {}
  local explored = args[1] == "map" and table.remove(args, 1) -- "map" before all else: opens on the map, with everything found
  local level = "hollow"
  local sketch = args[1] == "sketch"
  if sketch then
    level = args[2]
    local layout, text = Sketch.open(level)
    if not layout then print(text) os.exit(1) end
    editor:opened(level, layout, text)
    table.remove(args, 1) table.remove(args, 1)
  elseif args[1] == "level" then
    level = LEVELS[tonumber(args[2])]
    if not level then
      print(("No such level (%s): they go from 1 to %d."):format(args[2] or "no number given", #LEVELS))
      os.exit(1)
    end
    table.remove(args, 1) table.remove(args, 1)
  elseif args[1] == "intro" or args[1] == "cradlewood" or args[1] == "tangle" or args[1] == "meadow" or args[1] == "reeds" or args[1] == "sparse" or args[1] == "thorntest" or args[1] == "platformtest" or args[1] == "grotto" then level = table.remove(args, 1) end
  loadLevel(level, args[1])
  lighting = Lighting.new(windowWidth, windowHeight, { 0.234, 0.26, 0.338 })
  lighting.haze:enter(room)
  atmosphere = Atmosphere.new(windowWidth, windowHeight, lighting)
  player = Player(startAt.x - 13, startAt.y - 28)
  hud = HUD.new(lighting)
  marker = Marker.new(player)
  restart()
  connectPanel()
  if sketch then editor:toggle() editor:whole() end
  if explored then
    for _, a in ipairs(room.areas) do room:reveal(a, true) end
    for _, p in pairs(room.panes) do map:visit(p) end
    enterPane(pane) -- more of the panes around can be seen now
    map:toggle(pane, player.x + player.w / 2, player.y + player.h / 2)
  end
end

local function overlaps(ax, ay, aw, ah, b)
  return ax < b.x + b.w and ax + aw > b.x and ay < b.y + b.h and ay + ah > b.y
end

-- the frog touching what hurts on an enemy: its own test if it has one (a skater's thorn in a lunge), else its box
local function touches(p, e)
  if e.hurts then return e:hurts(p) end
  return overlaps(p.x, p.y, p.w, p.h, e)
end

-- whether anything that hurts is at a place the frog falls through, in the coordinates of the pane it is in (Player:aboutToLand).
-- A little room all round: what hurts moves too. In a boss's fight anything may come, so there it always is.
-- thornsOnly: leaves creatures out, for the push back from hitting one (Player:recoils)
local function danger(x, y, w, h, thornsOnly)
  if atmosphere.water and y + h > atmosphere.waterY then return true end
  x, y, w, h = x - 12, y - 12, w + 24, h + 24
  for _, n in ipairs(near) do
    local q, px, py = n.pane, x - n.ox, y - n.oy
    for _, hz in ipairs(q.hazards) do if overlaps(px, py, w, h, hz) then return true end end
    for _, b in ipairs(q.blades) do if overlaps(px, py, w, h, b:reach()) then return true end end
    for _, e in ipairs(thornsOnly and {} or q.enemies) do
      if e:isSolidToPlayer() and not (e.isHarmless and e:isHarmless()) and (e == boss or not e.x or not e.w or overlaps(px, py, w, h, e)) then return true end
    end
  end
  return false
end

-- out of health: the frog lies where it died; fallen into the water, it floats on the surface
local function startDeath()
  deaths = deaths + 1
  Sound.play("die")
  player.vx, player.vy, player.invuln, player.attacking = 0, 0, 0, false
  if atmosphere.water and player.y + player.h > atmosphere.waterY then
    player.x = math.max(20, math.min(windowWidth - 20 - player.w, player.x))
    player.y = atmosphere.waterY - player.h + 4
    atmosphere:splash(player.x + player.w / 2)
  end
  player.shake = 0.2
  death = Death.new(player.x + player.w / 2 - cam.x, player.y + player.h / 2 - cam.y, deaths, lighting,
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
      if fall.to then safe, atShrine = fall.to, false end -- arriving counts as touching the lantern
      if safe.pane ~= pane then enterPane(safe.pane) end
      player:placeAt(safe.x, safe.y)
      player.invuln = 0.8
      cam.snap = true
      fall = { t = 0.3, phase = "in" }
    end
  else
    fadeAlpha = math.max(0, fall.t / 0.3)
    if fall.t <= 0 then fall = nil fadeAlpha = 0 end
  end
end

-- the frog in a guardian's room with its door shut: there is no way out, by the map either
local function shutIn()
  for _, n in ipairs(near) do if n.pane.keeper and n.pane.keeper.wall then return true end end
  return false
end

-- from the map to the lantern chosen on it: the frog goes up in sparks, it gets dark, and it stands there
local function goToLantern()
  local l = map.pick
  if not l then return end
  map:toggle()
  Sound.play("lanternPulse")
  atmosphere:burst(player.x + player.w / 2, player.y + player.h / 2)
  fall = { t = 0.45, phase = "out", to = { pane = l.pane, x = l.shrine.x, y = l.shrine.y } }
end

local function openDoors()
  for _, q in ipairs(near) do
    for i = #q.pane.collision, 1, -1 do if q.pane.collision[i].held then table.remove(q.pane.collision, i) end end
  end
end

-- the last knot needed lets the held doors go, near or far; a pane that wakes later finds them open. p: the knot's pane.
-- Where roots hold the door they show it themselves, and nothing is said
local function knotOpened(p)
  if room.rootDoor then
    for _, root in ipairs(room.roots) do if root.knot == p.id then root:cut() room.rootDoor:cutBy(root) end end
    Sound.play("farDoor", 1.3)
    return
  end
  local n, enough = knotsOpen()
  if n > room.knots then return end
  Sound.play("farDoor", enough and 1 or 1.3)
  caption.text, caption.t = enough and "Far away, a door lets go" or "Far away, a root lets go", 3.5
  if enough then openDoors() end
end

-- the roots, the lights that were freed, and the door they held
local function updateRoots(dt)
  local door = room.rootDoor
  if not door then return end
  local fx, fy = pane.gx * PW + player.x + player.w / 2, pane.gy * PH + player.y + player.h / 2
  local held = pane.doors[1]
  for _, root in ipairs(room.roots) do
    root:update(dt)
    if root.freed:update(dt, fx, fy, held ~= nil) then
      for _, q in pairs(room.panes) do if q.doors[1] and q.shrines[1] then q.shrines[1]:welcome() end end
      if held then Sound.play("lanternPulse") end
    end
  end
  local shut = door:shut()
  local what = door:update(dt, held and math.max(0, player.x - held.x - held.w))
  if what == "creaks" then Sound.play("rootsOpen") elseif what == "falls" then Sound.play("farDoor") end
  if shut and not door:shut() then
    openDoors()
    player.shake = math.max(player.shake, 0.2)
    if held then for i = 0, 2 do atmosphere:burst(held.x + held.w * i / 2, held.y + held.h - 8) end end
  end
end

-- a dash into silk tears it, and gives back the dash and the jump in the air, so that a long way through is one flight
local function tearSilk()
  if player.dashTimer <= 0 then return end
  for _, n in ipairs(near) do
    for i = #n.pane.collision, 1, -1 do
      local s = n.pane.collision[i]
      if s.silk and overlaps(player.x - 6 - n.ox, player.y - 6 - n.oy, player.w + 12, player.h + 12, s) then
        s.torn = true
        table.remove(n.pane.collision, i)
        player.canDash, player.airJumps, player.dashCooldown = true, 1, 0
        atmosphere:burst(player.x + player.w / 2, player.y)
        Sound.play("crack", 1.5)
      end
    end
  end
end

-- the tongue hits each enemy at most once per attack; touching a live enemy hurts the frog.
-- Runs with the frog in the coordinates of the live pane n; returns "death", or "fall" and where
local frozenBy -- the attack that last froze the game for a creature: only its first hit does so in full
local function combatIn(n)
  local q = n.pane
  local tx, ty, tw, th = player:getTongueHitbox()
  for _, e in ipairs(q.enemies) do
    local at = tx and e:isSolidToPlayer() and e.lastSwipe ~= player.swipeId -- where it is hit: one of its pieces, if it has any (hitAt, as in libs/latch.lua)
    if at then if e.hitAt then at = e:hitAt(tx, ty, tw, th) else at = overlaps(tx, ty, tw, th, e) and e end end
    if at then
      e.lastSwipe = player.swipeId
      local what = e:hit(player)
      if what == "blocked" then -- turned away by a beetle's shield: a spark, and the frog is pushed back
        atmosphere:hitMark((player.facing > 0 and e.x or e.x + e.w) + n.ox, ty + th / 2 + n.oy)
        Sound.play("block")
        player:pushBack()
      elseif what == "wood" or what == "open" then -- windfall: nothing alive, so no light to drink
        player:tongueHit(math.max(at.x, math.min(tx + tw / 2, at.x + at.w)), math.max(at.y, math.min(ty + th / 2, at.y + at.h)))
        hitstop = math.max(hitstop, what == "open" and Windfall.T.burst or Windfall.T.freeze)
        if what == "open" then
          player.shake = math.max(player.shake, Windfall.T.quake)
          for i = #q.collision, 1, -1 do if q.collision[i] == e.block then table.remove(q.collision, i) end end
        end
      elseif what then
        local poke = player.attackKind == "poke"
        player:tongueHit(at.x + at.w / 2, at.y + at.h / 2, poke)
        -- the marker goes where the tongue meets the mob: the point of the mob nearest the tongue's middle
        local mx = math.max(at.x, math.min(tx + tw / 2, at.x + at.w))
        local my = math.max(at.y, math.min(ty + th / 2, at.y + at.h))
        local killed = e.hp and e.hp <= 0
        if poke then -- its light runs back into the frog
          local dx, dy = player:pokeDirection()
          atmosphere.undertow:hit(mx + n.ox, my + n.oy, dx, dy, player.facing)
        end
        if killed then player:killed() end
        local stop = atmosphere.impact.STOP[poke and "poke" or "swipe"]
        if (e.hp or e.elite) and what ~= "bounced" then -- a creature, and hurt (libs/impact.lua)
          local dx, dy = at.x + at.w / 2 - player.x - player.w / 2, at.y + at.h / 2 - player.y - player.h / 2
          local d = math.max(1, math.sqrt(dx * dx + dy * dy))
          dx, dy = dx / d, dy / d
          if poke then dx, dy = player:pokeDirection() end
          local heavy, final = killed or what == "heavy", e.elite and (killed or what == "final")
          local again = hitstop <= 0 and frozenBy == player.swipeId -- further along the same poke or swipe
          if again or poke then stop = 0 end
          stop = math.max(stop, atmosphere.impact:land(e, q, mx + n.ox, my + n.oy, dx, dy, heavy, again, final))
          frozenBy = player.swipeId
          Sound.play(final and "snuff" or killed and "beaten" or heavy and "smackHard" or "smack", 0.94 + 0.12 * love.math.random())
        elseif not poke then atmosphere:hitMark(mx + n.ox, my + n.oy) end
        if what == "bounced" then Sound.play("bounce") end
        hitstop = math.max(hitstop, stop)
        if e.is and e:is(Knot) then knotOpened(q) end
        if e.solid then q.collision[#q.collision + 1] = e.solid end -- an opened cradle can be stood on
      end
    elseif e:isSolidToPlayer() and not (e.isHarmless and e:isHarmless()) and touches(player, e) then
      if player:hurt(e.touchX or e.x + e.w / 2) then
        if e.stung then e:stung(player) end
        if player:loseHealth() then return "death" end
      end
    end
  end
  if boss and boss == q.enemies[1] then
    local cage = boss:cageHits(player.x, player.y, player.w, player.h)
    if cage and player:hurt(cage.x) then
      boss:stung()
      if player:loseHealth() then return "death" end
    end
  end
  -- thorns can be bounced off in the air: floor thorns with a downward poke or swipe, wall thorns with one aimed down
  -- and toward them, which also pushes the frog off the wall. Ceiling thorns can't
  local down = player.attackDir == "down" or player.attackDir == "downForward"
  local diagonal = player.attackDir == "downForward" and player.facing
  local function bounceOff(hz, box, wall)
    if not tx or player.grounded or hz.lastSwipe == player.swipeId or not overlaps(tx, ty, tw, th, box) then return end
    hz.lastSwipe = player.swipeId
    local hx = math.max(box.x, math.min(tx + tw / 2, box.x + box.w))
    local hy = math.max(box.y, math.min(ty + th / 2, box.y + box.h))
    player:tongueHit(hx, hy)
    Sound.play("bounce")
    if wall then player:kickOff(-wall) end
    atmosphere:hitMark(hx + n.ox, hy + n.oy)
    hitstop = player.attackKind == "swipe" and 0.05 or 0.03
    return true
  end
  for _, b in ipairs(q.blades) do
    local box = down and b:bounceBox()
    if box and bounceOff(b, box) then b:bounced() end
  end
  for _, hz in ipairs(q.hazards) do
    local wall = (hz.grows == ">" and -1) or (hz.grows == "<" and 1) -- which side of the frog they are on
    local bounces = (hz.grows == "^" and down) or (wall and diagonal == wall)
    if bounces then bounceOff(hz, hz, wall) end
  end
  for _, hz in ipairs(q.hazards) do
    -- floor thorns hurt from the frog's feet up as before; the others give a 2 px grace all round
    local hurt = hz.grows == "^" and overlaps(player.x, player.y + 4, player.w, player.h - 4, hz)
      or hz.grows ~= "^" and overlaps(player.x + 2, player.y + 2, player.w - 4, player.h - 4, hz)
    if hurt then
      return "fall", player.x + player.w / 2 + n.ox, player.y + player.h + n.oy
    end
  end
  for _, b in ipairs(q.blades) do
    if b:hurts(player) then return "fall", player.x + player.w / 2 + n.ox, player.y + player.h / 2 + n.oy end
  end
end

local function combat()
  for _, n in ipairs(near) do
    local what, x, y = inPane(n, function() return combatIn(n) end)
    if what == "death" then startDeath() return end
    if what == "fall" and not player.unhurt then Sound.play("spiked") startFall(x, y) return end
  end
end

local LEDGE_ROOM = 48 -- solid ground needed on both sides of the frog for a spot to count as safe

-- remember solid ground well away from thorns and ledges as the place to come back to
local function trackSafeGround()
  if not player.grounded or player.stun > 0 or player:onOneWayOnly(solids) then return end
  for _, hz in ipairs(pane.hazards) do
    if overlaps(player.x - 40, player.y - 40, player.w + 80, player.h + 80, hz) then return end
  end
  for _, b in ipairs(pane.blades) do
    if overlaps(player.x - 24, player.y - 24, player.w + 48, player.h + 48, b:reach()) then return end
  end
  if player.x < 0 or player.x + player.w > windowWidth then return end
  -- near a ledge the last safe spot stays, so the frog comes back a few steps before where it fell
  local function ground(x)
    for _, s in ipairs(solids) do
      if not s.oneway and not s.moving and overlaps(x, player.y + player.h, 1, 1, s) then return true end
    end
  end
  if not (ground(player.x - LEDGE_ROOM) and ground(player.x + player.w + LEDGE_ROOM)) then return end
  safe = { pane = pane, x = player.x + player.w / 2, y = player.y + player.h }
end

-- the money: cups the tongue spills, what beaten creatures leave, and what the frog picks up (libs/pearls.lua)
local function updateMoney(dt)
  local frog = not fall and not death and player or nil
  for _, n in ipairs(near) do inPane(n, function()
    purse:cups(n.pane, dt, frog)
    if frog then for _, e in ipairs(n.pane.enemies) do if e ~= n.pane.keeper then purse:leave(n.pane, e) end end end
  end) end
  purse:update(dt, near, pane, frog)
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
          Sound.play("lanternLit")
          caption.text, caption.t = "The lantern is lit", 2.6
        elseif healed then
          sh:pulse()
          Sound.play("lanternPulse")
        end
        checkpoint = { pane = pane, x = sh.x, y = sh.y, shrine = sh }
        player:restoreHealth()
      end
    end
  end
  atShrine = touching
end

-- a beaten guardian's light rises; swallowing it gives its move, and opens the room
local function updateSoul(dt)
  if boss and boss.justDied then
    boss.justDied = false
    local x, y = boss:soulAt()
    soul = { pane = pane, x = x, y = y, t = 0, of = boss }
    for _, n in ipairs(near) do if n.pane.keeper == boss then soul.pane = n.pane end end -- the frog may be in the other half of its hall
    Sound.hum(0)
  end
  if soul then
    soul.t = soul.t + dt
    Sound.hold("glow", 1)
    local ox, oy
    for _, n in ipairs(near) do if n.pane == soul.pane then ox, oy = n.ox, n.oy end end
    if soul.t > 1.2 and ox and overlaps(player.x, player.y, player.w, player.h, { x = soul.x + ox - 22, y = soul.y + oy - 22, w = 44, h = 80 }) then
      atmosphere:burst(soul.x + ox, soul.y + oy)
      player:gulp("soul")
      local of = soul.of
      soul = nil
      player.flash = 0.4
      abilities[#abilities + 1] = of.gives
      if of.gives == "doubleJump" then for _, q in pairs(room.panes) do for _, sh in ipairs(q.shrines) do sh.souls = 0 end end end -- they have gone up: the first star
      player:setAbilities(abilities)
      caption.text, caption.t = of.learn, 5
      of:release()
    end
  end
  -- back at the dead lantern with a light inside: it glows, and goes out
  local d = pane.deadLantern
  if d and player.can.doubleJump and not woke and math.abs(player.x - d.x) < 360 then woke, wake = true, 4 Sound.play("deadLantern") end
  wake = math.max(0, wake - dt)
end

-- how brightly the dead lantern glows right now, 0..1
local function wakeGlow() return math.min(1, (4 - wake) / 1.2, wake / 2) end

-- walking over the edge of the pane enters the neighbouring pane
local function checkPaneExit()
  local cx, cy = player.x + player.w / 2, player.y + player.h / 2
  if atmosphere.mirror and atmosphere.water and player.y > atmosphere.waterY - 4 then startFall(cx, atmosphere.waterY) return end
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
  player:shift(-dx * PW, -dy * PH)
  cam:shift(-dx * PW, -dy * PH)
  atmosphere:shift(-dx * PW, -dy * PH)
  spit:shift(-dx * PW, -dy * PH)
  enterPane(n, true)
  solids = gatherSolids() -- the rest of this step works in the new pane's coordinates
end

-- going into a false wall finds it and what is behind it: the cover fades, and the camera may look there
local function findHidden()
  for _, x in ipairs({ player.x + 4, player.x + player.w - 4 }) do
    for _, y in ipairs({ player.y + 4, player.y + player.h - 4 }) do
      local a = room:areaAt(pane, math.floor(x / 32), math.floor(y / 32))
      if a and not a.found then
        room:reveal(a, cam.snap)
        map:found()
        enterPane(pane, true) -- more of the panes around can be seen now
      end
    end
  end
  -- one that is hard as wood from its other side gives way as the frog comes up to it from this one
  local a = room:boltNear(pane, math.floor((player.x + player.w / 2) / 32), math.floor((player.y + player.h / 2) / 32))
  if a then
    room:reveal(a)
    map:found()
    for _, n in ipairs(near) do
      for i = #n.pane.collision, 1, -1 do if n.pane.collision[i].bolt == a then table.remove(n.pane.collision, i) end end
    end
    enterPane(pane, true)
    Sound.play("crack")
  end
end

-- the way down to the next level: the frog walks in, it gets dark, and it comes out on the other side
local LEAVE = 0.7
local function updateLeaving(dt)
  local d = pane.wayDown
  if not leaving and d and d.open and room.next and player.grounded and math.abs(player.x + player.w / 2 - d.x) < 14 then leaving = LEAVE Sound.play("wayDown") end
  if not leaving then return end
  leaving = leaving - dt
  fadeAlpha = math.min(1, 1 - leaving / LEAVE)
  if leaving <= 0 then
    local hp, money = player.hp, purse.count
    carried = {}
    for _, a in ipairs(abilities) do if Player.GIFTS[a] then carried[#carried + 1] = a end end
    loadLevel(room.next)
    restart()
    player.hp, purse.count = hp, money
    fall, fadeAlpha = { t = 0.3, phase = "in" }, 1
  end
end

-- the carved sign the frog stands by, if any
local function signInReach()
  for _, n in ipairs(near) do
    for _, sign in ipairs(n.pane.signs) do if sign.carving and sign.near then return sign end end
  end
end

-- a boss's hall that goes on in the next pane (arenaAround in libs/room.lua), if the frog is in one: where the view stands in it. It moves
-- only as far as it must to have a wall at its edge when the frog gets there, so as much of the hall as can be is seen
local HALL = 72 -- so much of the wall is seen
local function hallView(cx, cy)
  if cy < 0 or cy > PH then return end
  for _, n in ipairs(near) do
    local a = n.pane.arena
    if a and a.wide and n.oy == 0 and cx > a.x0 + n.ox - PW / 4 and cx < a.x1 + n.ox + PW / 4 then
      local u = math.max(0, math.min(1, (cx - a.x0 - n.ox) / (a.x1 - a.x0)))
      return a.x0 + n.ox - HALL + (a.x1 - a.x0 + 2 * HALL - PW) * u, 0
    end
  end
end

-- where the view goes is in libs/camera.lua
local function updateCamera(dt)
  local cx, cy = player.x + player.w / 2, player.y + player.h / 2
  local snap, held = cam.snap, nil
  local hx, hy = hallView(cx, cy)
  if hx then held = { hx, hy }
  elseif boss and boss.wall and boss == pane.enemies[1] then held = { 0, 0 } end -- a fight: the whole room, so that no warning is out of sight
  cam:update(dt, player, function(dx, dy) return room:openings(pane, dx, dy) end, held)
  seeInView()
  -- the distance also shifts a little with the frog, as the view itself stands still in most panes
  local k = snap and 1 or math.min(1, 6 * dt)
  cam.leanX, cam.leanY = cam.leanX + ((cx - PW / 2 - cam.x) * T.lean - cam.leanX) * k, cam.leanY + ((cy - PH / 2 - cam.y) * T.lean - cam.leanY) * k
end

-- where the eye that sees the distance is, in the world
local function eye() return pane.gx * PW + cam.x + cam.leanX, pane.gy * PH + cam.y + cam.leanY end

-- without this LÖVE says nothing when a painter or sound thread breaks: panes or sounds would only be missing
function love.threaderror(_, err) error(err, 0) end

function love.update(dt)
  -- dt is always 1/60 (see love.run below); the clamp only guards other callers
  dt = math.min(dt, 1 / 30)
  Sound.update(dt)
  if settings.open then Input.update() end -- the game waits while the settings are open
  settings:update(dt)
  if settings.open then return end
  if editor.open then editor:update(dt) return end -- and while the level is edited
  map:update(dt)
  if map.open then
    -- the game waits while the map is open
    Input.update()
    if Input.pressed("map") then map:toggle() return end
    local x, y, zoom = Input.axisX(), Input.axisY(), (Input.down("zoomIn") and 1 or 0) - (Input.down("zoomOut") and 1 or 0)
    if x ~= 0 or y ~= 0 then map:pan(x * 800 * dt, y * 800 * dt) end
    if zoom ~= 0 then map:zoomBy(math.exp(zoom * 2 * dt)) end
    if Input.pressed("jump") then map:home() end
    if Input.pressed("nextLantern") then map:nextLantern() end
    if Input.pressed("attack") then goToLantern() end
    return
  end
  stall:update(dt)
  if stall.open then
    Input.update()
    if Input.pressed("interact") then stall:shut(pane.shop)
    elseif Input.pressed("attack") or Input.pressed("jump") then stall:buy(purse)
    elseif Input.pressed("left") then stall:choose(-1)
    elseif Input.pressed("right") then stall:choose(1) end
    return
  end
  hud:update(dt, player.hp, player.maxHp)
  reading.k = math.max(0, math.min(1, reading.k + (reading.open and 6 or -8) * dt)) -- the close-up comes up or goes away
  -- at one sign, the firefly of the life that carved it leaves the row to look at the mark
  reading.t = reading.open and reading.sign.carving.firefly and reading.t + dt or 0
  reading.visit = math.max(0, math.min(1, reading.visit + (reading.t > 1 and 0.7 or -1.8) * dt))
  if reading.open then
    Input.update()
    if Input.pressed("interact") or Input.pressed("jump") or Input.pressed("attack") then reading.open = false Sound.play("uiClose") end
    return
  end
  caption.t = math.max(0, caption.t - dt)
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
    atmosphere.impact:update(dt, true, player:lips())
    lighting:update(dt)
    return
  end
  local mx, my = player:lips()
  atmosphere.impact:update(dt, false, mx, my, solids)
  dt = dt * atmosphere.impact:speed()
  updateLeaving(dt)
  if leaving then return end
  Input.update()
  if Input.pressed("map") and not fall then map:toggle(pane, player.x + player.w / 2, player.y + player.h / 2, shutIn()) return end
  if Input.pressed("interact") and not fall and signInReach() then
    reading.sign, reading.open = signInReach(), true
    Sound.play("carving")
    return
  end
  if Input.pressed("interact") and not fall and pane.shop and pane.shop:serves(player) then stall:toggle() return end
  local world = Mayfly.pace(dt) -- slower for a moment after a mayfly has spent its day; the frog is not
  if not fall then -- first, so that the frog moves on from where they carried it
    local still = gatherSolids(true)
    for _, n in ipairs(near) do for _, o in ipairs(n.pane.movers) do if not o.stopped then o:update(world, player, still, n.ox, n.oy) end end end -- stopped: by a horsefly
    for _, n in ipairs(near) do inPane(n, function() for _, b in ipairs(n.pane.blades) do b:update(world, player) end end) end
    Wind.update(dt, pane.wind, player, still)
  end
  solids = gatherSolids()
  if fall then
    updateFall(dt)
    player.shake = math.max(player.shake - dt, 0)
  else
    local wasAbove = player.y + player.h < atmosphere.waterY
    player.deep = pane.shop and pane.shop:depth(player)
    player.danger = danger
    player:update(solids, dt)
    tearSilk()
    if player.can.spit and player.stun <= 0 and Input.pressed("spit") then spit:throw(player, Input.down("up")) end
    local bud = spit:update(dt, player, near, atmosphere.water and atmosphere.waterY)
    if bud then
      Sound.play("leafFold", 0.8) Sound.play("lanternLit", 1.2)
      for i = 0, math.floor((bud.w + bud.h) / 48) do local k = 48 * i atmosphere:burst(bud.x + math.min(bud.w / 2, k), bud.y + math.min(bud.h, k)) end
    end
    if atmosphere.water and wasAbove and player.y + player.h >= atmosphere.waterY then
      atmosphere:splash(player.x + player.w / 2)
    end
    checkPaneExit()
    findHidden()
  end
  room:update(dt)
  updateRoots(dt)
  for _, n in ipairs(near) do
    inPane(n, function() for _, e in ipairs(n.pane.enemies) do Voices.from(e, player) e:update(n.pane.collision, world * (e.tempo or 1), player, n.pane.perches, n.pane.enemies, n.pane.movers) end end)
    inPane(n, function() Voices.pane(n.pane, player) end)
  end
  Ambience.update(dt, pane, boss and boss.wall, boss and boss:music())
  if boss and boss.quake then player.shake, boss.quake = math.max(player.shake, boss.quake), nil end
  if not fall then
    combat()
    if not death and not fall then
      checkShrines()
      updateSoul(dt)
      trackSafeGround()
    end
  end
  for _, n in ipairs(near) do
    for _, sign in ipairs(n.pane.signs) do
      sign.near = math.abs(player.x + player.w / 2 - sign.x - n.ox) < 70 and math.abs(player.y + player.h - sign.y - n.oy) < 80
      sign.alpha = math.max(0, math.min(1, sign.alpha + (sign.near and 6 or -4) * dt))
    end
    for _, sh in ipairs(n.pane.shrines) do sh:update(dt) end
  end
  updateMoney(dt)
  for _, n in ipairs(near) do if n.pane.shop then n.pane.shop:update(dt, n.pane == pane and not fall and not death and player or nil) end end
  Breeze.update(dt)
  if not room.sketch then for _, n in ipairs(near) do if n.pane.moss:grow(0.001) then break end end
  elseif pane.dress and not editor.open then for _, n in ipairs(near) do if n.pane.dress:grow(0.001) then break end end end -- a little every step, before it comes into view
  for _, n in ipairs(near) do inPane(n, function() -- what only gives way to the frog
    local frog = not fall and not death and player or nil
    n.pane.toys:update(dt, frog)
    Decor.update(n.pane.decor, dt, frog)
    if n.pane.grove then n.pane.grove:update(dt, frog) end
    for _, lt in ipairs(n.pane.lanterns or {}) do lt:touch(frog) end
  end) end
  for _, n in ipairs(seen) do for _, lt in ipairs(n.pane.lanterns or {}) do lt:update(dt) end end
  updateCamera(dt)
  marker:update(dt, player, not fall, -math.floor(cam.x), -math.floor(cam.y))
  lighting:update(dt)
  lighting.haze:update(dt, pane, player, near)
  atmosphere:update(dt, cam.x, cam.y)
  atmosphere.undertow:update(dt, player.x + player.w / 2, player.y + player.h / 2, player:lips())
end

-- the plain signs of the training room; the levels' are carved (libs/carving.lua). ox, oy: the world on screen
local function drawSigns(ox, oy)
  love.graphics.setFont(font)
  local lh = font:getHeight()
  for _, n in ipairs(seen) do
    for _, sign in ipairs(n.pane.signs) do
      if sign.alpha > 0 and not sign.carving then
        local tw, lines = font:getWrap(sign.text, 600)
        local w, h = tw + 28, #lines * lh + 18
        local x = math.floor(math.max(8, math.min(windowWidth - w - 8, sign.x + n.ox + ox - w / 2)))
        local y = math.floor(sign.y + n.oy + oy - 64 - h)
        love.graphics.setColor(0.04, 0.06, 0.08, 0.82 * sign.alpha)
        love.graphics.rectangle("fill", x, y, w, h, 6, 6)
        love.graphics.setColor(0.95, 0.78, 0.45, 0.7 * sign.alpha)
        love.graphics.rectangle("line", x + 0.5, y + 0.5, w - 1, h - 1, 6, 6)
        love.graphics.setColor(0.93, 0.95, 0.88, sign.alpha)
        love.graphics.printf(sign.text, x + 14, y + 9, tw, "center")
      end
    end
  end
end

local function drawCaption()
  if caption.t <= 0 then return end
  local a = math.min(1, caption.t / 0.8)
  love.graphics.setFont(captionFont)
  love.graphics.setColor(0, 0, 0, 0.6 * a)
  love.graphics.printf(caption.text, 2, 58, windowWidth, "center")
  love.graphics.setColor(0.98, 0.86, 0.6, a)
  love.graphics.printf(caption.text, 0, 56, windowWidth, "center")
end

-- draws fn(n) for every live pane n in view (or in list), moved to where that pane is
local function eachPane(fn, list)
  for _, n in ipairs(list or seen) do
    love.graphics.push()
    love.graphics.translate(n.ox, n.oy)
    fn(n)
    love.graphics.pop()
  end
end

-- where a live pane lies, or nil
local function offsetOf(q)
  for _, n in ipairs(seen) do if n.pane == q then return n.ox, n.oy end end
end

-- what stands behind a pane's ground, and what is over it
local function drawUnder(q)
  if q.shop then q.shop:drawBack() end
  for _, th in ipairs(room.golden) do th:draw(q.gx * PW, q.gy * PH, PW, PH, knotOpen(th.knot)) end
  Decor.draw(q.decor, "under", q.solids, q.areas)
  q.toys:draw()
  for _, o in ipairs(q.movers) do o:draw() end
  for _, b in ipairs(q.blades) do b:draw() end
end
local function drawOver(q)
  Decor.draw(q.decor, "over", nil, q.areas)
  for _, lt in ipairs(q.lanterns or {}) do lt:draw() end
  for _, sign in ipairs(q.signs) do if sign.carving then sign.carving:draw() end end
  if q.deadLantern then Shrine.drawDead(q.deadLantern, wakeGlow()) end
  if q.tally then Kept.tally(unpack(q.tally)) love.graphics.setColor(1, 1, 1) end
  Pearls.drawCups(q)
  if room.rootDoor then for _, d in ipairs(q.doors) do room.rootDoor:draw(d) end
  elseif q.doors[1] and not select(2, knotsOpen()) then for _, d in ipairs(q.doors) do Knot.drawDoor(d) end end
  if q.shop then q.shop:draw() end
end

-- for the editor, seen from far away: a pane by itself, with what reaches into it from the panes around it
function portrait(p)
  local lg, around = love.graphics, {}
  for dy = -1, 1 do for dx = -1, 1 do
    local q = room:neighbour(p, dx, dy)
    if q then
      if not q.enemies then wakePane(q) end
      around[#around + 1] = { pane = q, ox = dx * PW, oy = dy * PH }
    end
  end end
  lg.setColor(Looks[p.look].tint)
  room:drawDepths(p, p.gx * PW, p.gy * PH)
  if p.water and room.waterY then
    lg.setColor(0.05, 0.11, 0.11, 0.92)
    lg.rectangle("fill", 0, room.waterY, PW, PH - room.waterY)
  end
  lg.setColor(1, 1, 1)
  lg.push()
  lg.translate(-p.gx * PW, -p.gy * PH)
  for _, root in ipairs(room.roots) do root:draw() end
  lg.pop()
  eachPane(function(n) drawUnder(n.pane) end, around)
  editor:drawFront(p)
  eachPane(function(n) drawOver(n.pane) end, around)
  eachPane(function(n) for _, e in ipairs(n.pane.enemies) do e:draw() end end, around)
  eachPane(function(n) for _, sh in ipairs(n.pane.shrines) do sh:draw() end end, around)
  room:drawCovers(p)
  eachPane(function(n) n.pane.toys:draw(true) end, around)
  lg.setColor(1, 1, 1)
end

-- a sketch: the panes of list as plain shapes, and what is alive in them
function drawBoxes(list, dressed) -- dressed: with the scenery of libs/underwood.lua
  eachPane(function(n) if not n.pane.enemies then wakePane(n.pane) end if not dressed then Sketch.air() end end, list)
  eachPane(function(n) if n.pane.shop then n.pane.shop:drawBack() end end, list)
  if dressed then eachPane(function(n) n.pane.dress:drawBody() n.pane.dress:draw("ground") end, near) end
  eachPane(function(n) Sketch.draw(n.pane, dressed) end, list)
  eachPane(function(n) Sketch.boss(n.pane) Sketch.words(n.pane) Pearls.drawCups(n.pane) n.pane.toys:draw() if n.pane.shop then n.pane.shop:draw() end end, list)
  local open, enough = knotsOpen()
  if not enough then eachPane(function(n) Sketch.drawDoors(n.pane.doors, open, room.knots) end, list) end
  eachPane(function(n) for _, e in ipairs(n.pane.enemies) do atmosphere.impact:drawEnemy(e) end end, list)
  eachPane(function(n) Sketch.drawCovers(n.pane, dressed) if dressed then n.pane.dress:drawCovers() end end, list)
  love.graphics.setColor(1, 1, 1)
end

-- the light a beaten guardian leaves, hovering until the frog swallows it
local function soulY() return soul.y + math.sin(soul.t * 2) * 5 end
local function drawSoul(wx, wy)
  local ox, oy
  if soul then ox, oy = offsetOf(soul.pane) end
  if not ox then return end
  local x, y = soul.x + ox + wx, soulY() + oy + wy
  love.graphics.setBlendMode("add")
  lighting:glowAt(x, y, 46 + 4 * math.sin(soul.t * 3), 0.8, 1, 0.5, 0.6)
  lighting:glowAt(x, y, 16, 1, 1, 0.9, 1)
  for i = 1, 6 do
    local a = soul.t * 1.3 + i * math.pi / 3
    lighting:glowAt(x + math.cos(a) * 34, y + math.sin(a * 1.4) * 20, 6, 0.9, 1, 0.5, 0.8)
  end
  love.graphics.setBlendMode("alpha")
end

local function drawSketch(wx, wy)
  local painted = room.layout.scene == "grotto" and not editor.open
  local vx, vy = pane.gx * PW - wx, pane.gy * PH - wy -- where the view is in the level
  if painted then Grotto.behind(vx, vy, lighting.time) end
  local dressed, fog = pane.dress and not editor.open, nil
  local ex, ey = eye()
  local function layers(l) eachPane(function(n) n.pane.dress:draw(l, ex - n.pane.gx * PW, ey - n.pane.gy * PH, fog) end, near) end
  local function each(list) love.graphics.push() love.graphics.translate(wx, wy) for _, l in ipairs(list) do if panel.show.shapes or not Underwood.LAYERS[l].front then layers(l) end end love.graphics.pop() end
  if dressed then
    eachPane(function(n) if cam:shows(n.ox, n.oy, 160) then n.pane.dress:grow() end end, near) -- no time left to spread it
    local k = (ey - pane.gy * PH) / PH -- how far toward the pane below, or above
    local q = k ~= 0 and room:neighbour(pane, 0, k > 0 and 1 or -1)
    fog = Underwood.fog(pane.dress.look, q and q.dress.look, math.min(1, math.abs(k)))
    if panel.show.distance then Underwood.drawFar(vx, vy, windowWidth, windowHeight, fog) else love.graphics.clear(fog) end
    if panel.show.behind then each(Underwood.BEHIND) end
  end
  love.graphics.push()
  love.graphics.translate(wx, wy)
  if not painted then drawBoxes(seen, dressed) end
  purse:draw(pane)
  if death then player:drawDead(death:pose())
  elseif not (fall and fall.phase == "in" and fadeAlpha > 0.95) then player:draw() end
  eachPane(function(n) n.pane.toys:draw(true) if n.pane.shop then n.pane.shop:drawWater() end end)
  love.graphics.pop()
  if dressed and panel.show.front then each(Underwood.BEFORE) end
  if painted then Grotto.before(vx, vy, lighting.time) end
  if painted or dressed then Lighting.vignette(windowWidth, windowHeight) end
  love.graphics.setBlendMode("add")
  for _, n in ipairs(seen) do if n.pane.shop then n.pane.shop:drawGlow(lighting, wx + n.ox, wy + n.oy) end end
  spit:glow(lighting, wx, wy)
  for _, n in ipairs(seen) do for _, e in ipairs(n.pane.enemies) do e:drawGlow(lighting, wx + n.ox, wy + n.oy) end end
  love.graphics.setBlendMode("alpha")
  drawSoul(wx, wy)
  atmosphere:drawGlowing(wx, wy, true)
  if not death then
    atmosphere.impact:draw(lighting, wx, wy, offsetOf)
    player:drawPokeLight(wx, wy)
    atmosphere.undertow:draw(lighting, player.x + player.w / 2, player.y + player.h / 2, wx, wy)
  end
end

local drawOverWorld -- what lies over the world, the same in every level
function love.draw()
  if editor:far() then
    room:receive()
    editor:drawFar()
    settings:draw(windowWidth, windowHeight)
    love.graphics.setColor(1, 1, 1, 1)
    return
  end
  local sx, sy = player:getShake()
  local jx, jy = atmosphere.impact:jolt()
  sx, sy = math.floor(sx + jx + 0.5), math.floor(sy + jy + 0.5)
  -- the world's offset on screen: the camera, whole pixels, plus the shake
  local wx, wy = sx - math.floor(cam.x), sy - math.floor(cam.y)
  if room.sketch then drawSketch(wx, wy) return drawOverWorld(wx, wy, sx, sy) end
  room:receive()
  for _, n in ipairs(seen) do room:ready(n.pane) end
  local ex, ey = eye()
  for _, l in ipairs(lighting.lights) do if l.far then -- the lights in the distance go with it
    local x, y = room:shift(l.far[1], l.far[2], ex, ey)
    l.x, l.y = l.far[3] + x, l.far[4] + y
  end end

  lighting:beginScene()
  lighting.haze:frame(panel.show.air, pane.gx * PW - wx, pane.gy * PH - wy, seen, lighting.lights, wx, wy, player, pane)
  love.graphics.push()
  love.graphics.translate(wx, wy)
  eachPane(function(n)
    -- the background is pushed back: darker and cooler, so the frog and the ground stand out
    -- (less so under open sky, where the haze is the light)
    love.graphics.setColor(Looks[n.pane.look].tint)
    love.graphics.setScissor(n.ox + wx, n.oy + wy, PW, PH)
    if panel.show.distance then room:drawDepths(n.pane, ex, ey) end
  end)
  love.graphics.setScissor()
  love.graphics.setColor(1, 1, 1)
  eachPane(function(n) if n.pane.water then atmosphere:drawWater() end end)
  if not editor.open then eachPane(function(n) if cam:shows(n.ox, n.oy, 160) then n.pane.moss:grow() end end) end -- no time left to spread it: it comes into view
  local function heap(layer, list) eachPane(function(n) Heap.draw(n.pane, layer, ex - n.pane.gx * PW, ey - n.pane.gy * PH) end, list) end
  for _, layer in ipairs(panel.show.behind and { "haze", "trunks", "mist", "back", "branches", "haar", "near" } or {}) do -- those of the panes all around: what is far off is seen from further
    lighting.haze:at(layer)
    if Heap.LAYERS[layer] then heap(layer, near) else eachPane(function(n) n.pane.moss:draw(layer, ex - n.pane.gx * PW, ey - n.pane.gy * PH) end, near) end
  end
  lighting.haze:at("under")
  -- the roots that hold the door, behind everything that stands or grows
  love.graphics.push()
  love.graphics.translate(-pane.gx * PW, -pane.gy * PH)
  for _, root in ipairs(room.roots) do root:draw() end
  love.graphics.pop()
  if panel.show.behind then eachPane(function(n) n.pane.grove:draw(ex - n.pane.gx * PW) end) end
  -- all the plants before any ground, and what lies over it after all of it: they reach into the panes beside theirs
  eachPane(function(n) drawUnder(n.pane) end)
  if editor.open then eachPane(function(n) editor:drawFront(n.pane) end)
  else
    eachPane(function(n) room:drawFront(n.pane) end)
    heap("ground")
    eachPane(function(n) n.pane.moss:drawInside() end)
  end
  eachPane(function(n) drawOver(n.pane) end)
  eachPane(function(n) for _, e in ipairs(n.pane.enemies) do atmosphere.impact:drawEnemy(e) end end)
  eachPane(function(n) for _, sh in ipairs(n.pane.shrines) do sh:draw() end end)
  eachPane(function(n) room:drawCovers(n.pane) n.pane.moss:drawCovers() end)
  purse:draw(pane)
  atmosphere:drawMotes(0, 0) -- inside the world's transform
  lighting.haze:at("frog")
  if death then player:drawDead(death:pose())
  elseif not (fall and fall.phase == "in" and fadeAlpha > 0.95) then player:draw() end
  eachPane(function(n) n.pane.toys:draw(true) if n.pane.shop then n.pane.shop:drawWater() end end) -- the reeds nearest to us
  lighting.haze:at("over")
  if panel.show.front then
    heap("lip") heap("lip2")
  end
  if panel.show.leaves then eachPane(function(n)
    local q = n.pane
    q.veil:draw(ex - q.gx * PW, ey - q.gy * PH, n.oy - cam.y, cam.x % 1, cam.y % 1)
  end, near) end
  love.graphics.pop()
  love.graphics.push()
  love.graphics.translate(sx, sy)
  if panel.show.mist then atmosphere:drawMist() end
  love.graphics.pop()

  -- a faint light around the frog keeps it readable in the dark
  local px, py = player.x + player.w / 2, player.y + player.h / 2
  local lights = {
    { x = px, y = py, radius = (player.can.farsight and T.farLight or T.frogLight) * (death and 1 - death:darkness() or 1), color = { 0.75 * T.frogGlow, 0.72 * T.frogGlow, 0.62 * T.frogGlow } },
  }
  local function add(l, ox, oy, k)
    k = k or 1
    lights[#lights + 1] = { x = l.x + ox, y = l.y + oy, radius = l.radius, color = { l.color[1] * k, l.color[2] * k, l.color[3] * k } }
  end
  for _, n in ipairs(seen) do
    local q, ox, oy = n.pane, n.ox, n.oy
    for _, sh in ipairs(q.shrines) do local l = sh:lightSource() if l then add(l, ox, oy, room:shown(q, sh.x, sh.y - 1)) end end
    if q.deadLantern and wake > 0 then
      local k = wakeGlow()
      lights[#lights + 1] = { x = q.deadLantern.x + 20 + ox, y = q.deadLantern.y - 68 + oy, radius = 60 + 240 * k, color = { 1.5 * k, 0.95 * k, 0.45 * k } }
    end
    for _, hz in ipairs(q.hazards) do -- a faint, still light on the thorns, so they are seen in time
      local long, k = math.max(hz.w, hz.h), room:shown(q, hz.x + hz.w / 2, hz.y + hz.h / 2)
      local m = math.max(1, math.floor(long / 90 + 0.5))
      for i = 1, m do
        local t = (i - 0.5) / m
        local x, y = hz.w >= hz.h and hz.x + t * hz.w or hz.x + hz.w / 2, hz.w >= hz.h and hz.y + hz.h / 2 or hz.y + t * hz.h
        lights[#lights + 1] = { x = x + ox, y = y + oy, radius = 72, color = { 0.5 * k, 0.42 * k, 0.34 * k } }
      end
    end
    for _, o in ipairs(q.movers) do local l = o:light() add(l, ox, oy, room:shown(q, l.x, l.y)) end
    for _, b in ipairs(q.blades) do local l = b:light() add(l, ox, oy, room:shown(q, l.x, l.y)) end
    local glows = {}
    q.toys:addLights(glows)
    for _, l in ipairs(glows) do add(l, ox, oy, room:shown(q, l.x, l.y)) end
    for _, h in ipairs(q.hoards) do local l = Pearls.light(h) if l then add(l, ox, oy, room:shown(q, h.x, h.y - 1)) end end
    if q.shop then
      local lamps = {}
      q.shop:addLights(lamps)
      for _, l in ipairs(lamps) do add(l, ox, oy) end
    end
    for _, e in ipairs(q.enemies) do
      local k = room:shown(q, e.x + e.w / 2, e.y + e.h / 2)
      if e.addLights then
        local own = {}
        e:addLights(own)
        for _, l in ipairs(own) do add(l, ox, oy, k) end
      elseif e:isSolidToPlayer() then -- a dimmer light than the frog's, so they stand out from what is behind them
        lights[#lights + 1] = { x = e.x + e.w / 2 + ox, y = e.y + e.h / 2 + oy, radius = 66, color = { 0.6 * k, 0.62 * k, 0.54 * k } }
      end
    end
    for _, sign in ipairs(q.signs) do
      local c = sign.carving
      if c then -- enough light to notice it, more once the frog stands by it
        local k = (0.3 + 0.35 * sign.alpha) * room:shown(q, sign.x, sign.y - 1)
        lights[#lights + 1] = { x = c.x + ox, y = c.y - 36 + oy, radius = 80, color = { 0.95 * k, 0.88 * k, 0.72 * k } }
      end
    end
  end
  purse:addLights(lights, pane)
  for _, root in ipairs(room.roots) do -- the freed lights light their way
    local l = root.freed:light()
    if l then add(l, -pane.gx * PW, -pane.gy * PH) end
  end
  local sox, soy
  if soul then sox, soy = offsetOf(soul.pane) end
  lights[#lights + 1] = spit:source()
  if sox then lights[#lights + 1] = { x = soul.x + sox, y = soulY() + soy, radius = 260, color = { 1.2, 1.3, 0.8 } } end
  -- the still water's reflection: the frog's pane's water, else the nearest live pane's
  -- shortcut: one water line for the whole view, while room.waterY is one height for the level; split it if panes
  -- with water ever show at two heights at once
  lighting.waterY = nil
  if room.waterY then
    for _, n in ipairs(seen) do
      if n.pane.water and (n.pane == pane or not lighting.waterY) then lighting.waterY = room.waterY + n.oy - math.floor(cam.y) end
    end
  end
  if panel.show.dark then lighting:endScene(wx, wy, lights) lighting.haze:shine() else lighting:plainScene() end
  lighting:drawGlows(wx, wy)
  local dark = atmosphere.impact:dark()
  if dark > 0 and not death and not fall then -- the final blow to an elite: only it and the frog are lit
    love.graphics.setColor(0.01, 0.015, 0.04, dark)
    love.graphics.rectangle("fill", 0, 0, windowWidth, windowHeight)
    love.graphics.setColor(1, 1, 1)
    love.graphics.push()
    love.graphics.translate(wx, wy)
    player:draw()
    love.graphics.pop()
  end
  love.graphics.setBlendMode("add")
  spit:glow(lighting, wx, wy)
  for _, n in ipairs(seen) do for _, e in ipairs(n.pane.enemies) do if room:shown(n.pane, e.x + e.w / 2, e.y + e.h / 2) > 0 then e:drawGlow(lighting, wx + n.ox, wy + n.oy) end end end
  local worldX, worldY = wx - pane.gx * PW, wy - pane.gy * PH
  for _, root in ipairs(room.roots) do
    root:drawGlow(lighting.time, lighting, worldX, worldY, windowWidth, windowHeight)
    root.freed:drawGlow(lighting, worldX, worldY)
  end
  local open, enough = knotsOpen()
  for _, n in ipairs(seen) do
    local x, y = n.pane.gx * PW, n.pane.gy * PH
    for _, th in ipairs(room.golden) do
      if not knotOpen(th.knot) then th:drawGlow(x, y, PW, PH, lighting.time, lighting, wx + n.ox - x, wy + n.oy - y) end
    end
    if room.rootDoor then for _, d in ipairs(n.pane.doors) do room.rootDoor:drawGlow(d, lighting.time, lighting, wx + n.ox, wy + n.oy) end
    elseif not enough then for _, d in ipairs(n.pane.doors) do Knot.drawDoorGlow(d, open, lighting, wx + n.ox, wy + n.oy) end end
  end
  love.graphics.setBlendMode("alpha")
  for _, n in ipairs(seen) do for _, sh in ipairs(n.pane.shrines) do if room:shown(n.pane, sh.x, sh.y - 1) > 0 then sh:drawGlow(lighting, wx + n.ox, wy + n.oy) end end end
  for _, n in ipairs(seen) do
    local q = n.pane
    if q.moon and room.abilities and player.can.doubleJump and q.cells[3][6] ~= "#" then -- the freed souls passed through: the first star
      local x, y, k = 196 + wx + n.ox, 118 + wy + n.oy, 0.8 + 0.2 * math.sin(lighting.time * 2.3)
      love.graphics.setBlendMode("add")
      lighting:glowAt(x, y, 26 * k, 0.7, 0.85, 1, 0.55)
      love.graphics.setColor(0.95, 0.98, 1, k)
      love.graphics.rectangle("fill", x - 2, y - 2, 4, 4)
      love.graphics.setColor(0.8, 0.9, 1, 0.55 * k)
      love.graphics.rectangle("fill", x - 8, y - 1, 16, 2)
      love.graphics.rectangle("fill", x - 1, y - 8, 2, 16)
      love.graphics.setBlendMode("alpha")
    end
  end
  drawSoul(wx, wy)
  for _, n in ipairs(seen) do if n.pane.shop then n.pane.shop:drawGlow(lighting, wx + n.ox, wy + n.oy) end end
  atmosphere:drawGlowing(wx, wy)
  Wind.draw(windowWidth, windowHeight, cam.x, cam.y)
  love.graphics.push()
  love.graphics.translate(wx, wy)
  if panel.show.shapes then heap("black", near) heap("close", near) end
  for i = 1, panel.show.shapes and Veil.LAYERS or 0 do -- the furthest of all the panes first
    eachPane(function(n) n.pane.veil:drawFront(i, ex - n.pane.gx * PW, ey - n.pane.gy * PH, n.oy - cam.y, cam.x % 1, cam.y % 1) end, near)
  end
  love.graphics.pop()
  Lighting.vignette(windowWidth, windowHeight)
  if not death then
    atmosphere.impact:draw(lighting, wx, wy, offsetOf)
    player:drawPokeLight(wx, wy)
    atmosphere.undertow:draw(lighting, player.x + player.w / 2, player.y + player.h / 2, wx, wy)
  end
  drawOverWorld(wx, wy, sx, sy)
end

function drawOverWorld(wx, wy, sx, sy)
  if player.showHitbox then
    love.graphics.push()
    love.graphics.translate(wx, wy)
    for _, s in ipairs(solids) do s:draw() end
    eachPane(function(n)
      for _, hz in ipairs(n.pane.hazards) do hz:draw() end
      for _, b in ipairs(n.pane.blades) do b:drawDebug() end
      for _, e in ipairs(n.pane.enemies) do e:drawDebug() end
    end)
    player:drawDebug()
    love.graphics.pop()
  end

  drawSigns(wx - sx, wy - sy)
  love.graphics.push()
  love.graphics.translate(wx - sx, wy - sy)
  eachPane(function(n)
    for _, sign in ipairs(n.pane.signs) do
      if sign.carving and sign.alpha > 0 then sign.carving:drawPrompt(sign.alpha * (1 - reading.k), lighting.time) end
    end
  end)
  if pane.shop and pane.shop.key > 0 then Carving.drawKey(pane.shop.tent, pane.shop.y - 262, pane.shop.key * (1 - stall.fade), lighting.time) end
  love.graphics.pop()
  if map.fade == 0 then drawCaption() end
  if not death then marker:draw(windowWidth, hud:right()) end
  if fadeAlpha > 0 then
    love.graphics.setColor(0.01, 0.02, 0.03, fadeAlpha)
    love.graphics.rectangle("fill", 0, 0, windowWidth, windowHeight)
  end
  if reading.k > 0 then reading.x, reading.y = reading.sign.carving:drawClose(reading.k, windowWidth, windowHeight) end
  -- over the fade, so a lost firefly is seen going out
  local visit
  if reading.visit > 0 then visit = { slot = reading.sign.carving.life, x = reading.x, y = reading.y, k = reading.visit } end
  if panel.show.hud then local k = (death and 1 - death:darkness() or 1) * (1 - stall.fade) hud:draw(k, visit) purse:drawCount(k) end
  if death then death:draw(windowWidth, windowHeight) end
  local function glow(...)
    love.graphics.setBlendMode("add")
    lighting:glowAt(...)
    love.graphics.setBlendMode("alpha")
  end
  map:draw(function(sh) return checkpoint and checkpoint.shrine == sh end, glow)
  stall:draw(room, purse, glow, windowWidth, windowHeight)
  editor:draw(near)
  settings:draw(windowWidth, windowHeight)
  love.graphics.setColor(1, 1, 1, 1)
end

-- closes what is open, else opens the settings
local function back()
  if map.open then map:toggle() elseif stall.open then stall:shut(pane.shop) elseif reading.open then reading.open = false Sound.play("uiClose") else settings:toggle() end
end

-- also when the window is closed, or full screen was changed with the window's own button
function love.quit()
  settings:save() panel:save()
  return editor:keepsOpen()
end

function love.gamepadpressed(_, button)
  if button == "start" then back() end
end

function love.keypressed(key)
  if key == "f5" then panel.game.edit() return end
  if editor.open and not settings.open and editor:pressedKey(key) then return end
  if panel:slow() then Input.note(key) end
  if key == "escape" then
    back()
  elseif key == "f1" then
    player.showHitbox = not player.showHitbox
  elseif key == "f2" then panel:toggle()
  elseif key == "f3" then panel.paused = not panel.paused
  elseif key == "f4" then panel:step()
  elseif key == "r" and not settings.open then
    restart()
  end
end

-- how the picture lies in the window: its scale, as large as fits, and its top-left corner, centred
local function fitted()
  local w, h = love.graphics.getDimensions()
  w = w - panel:width() - editor:width() -- which is beside it, so that it hides nothing
  local k = math.min(w / windowWidth, h / windowHeight)
  return k, (w - windowWidth * k) / 2, (h - windowHeight * k) / 2
end

-- the mouse drags the map and its wheel zooms it; a click on a lit lantern, without dragging, goes there
local dragged -- how far since the button went down on the map, nil if it didn't
function love.mousepressed(x, y, button)
  if editor.open and not settings.open then local k, left, top = fitted() editor:pressed((x - left) / k, (y - top) / k, button, x, y) return end
  if panel:pressed(x, y, button) then return end
  if button == 1 then dragged = map.open and not settings.open and 0 or nil end
end
function love.mousemoved(x, y, dx, dy)
  if editor.open and not settings.open then local k, left, top = fitted() editor:moved((x - left) / k, (y - top) / k, dx / k, dy / k, x, y) return end
  if panel:moved(x, y) then return end
  if not map.open or settings.open then return end
  local k, left, top = fitted()
  if not love.mouse.isDown(1) then map:point((x - left) / k, (y - top) / k) return end
  if dragged then dragged = dragged + math.abs(dx) + math.abs(dy) end
  map:pan(-dx / k, -dy / k)
end
function love.mousereleased(x, y, button)
  if editor.open then editor:released(button) return end
  if panel:released() then return end
  if button ~= 1 then return end
  local clicked = dragged and dragged < 6
  dragged = nil
  if not clicked or not map.open or settings.open then return end
  local k, left, top = fitted()
  if map:point((x - left) / k, (y - top) / k) then goToLantern() end
end
function love.wheelmoved(x, y)
  if editor.open then editor:wheel(x, y) return end
  if panel:wheel(y) then return end
  if not map.open then return end
  local k, left, top = fitted()
  map:zoomBy(1.15 ^ y, (love.mouse.getX() - left) / k, (love.mouse.getY() - top) / k)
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
    local pace = (settings.open or map.open or stall.open or editor.open) and 1 or panel:pace() -- the debug panel's slow motion takes the same steps, only fewer
    acc = math.min(acc + love.timer.step() * pace, STEP * 4)
    if panel:takeStep() then acc = STEP end
    local stepped, from = false, love.timer.getTime()
    while acc >= STEP do
      love.update(STEP)
      acc = acc - STEP
      stepped = true
    end
    if (stepped or panel:due()) and love.graphics.isActive() then
      local between = love.timer.getTime()
      love.graphics.origin()
      love.graphics.clear(love.graphics.getBackgroundColor())
      local k, left, top = fitted() -- the rest stays black
      if editor:far() then -- straight into the window, as sharp as that is
        editor.k = k
        love.graphics.push()
        love.graphics.setScissor(left, top, windowWidth * k, windowHeight * k)
        love.graphics.translate(left, top)
        love.graphics.scale(k)
        love.draw()
        love.graphics.setScissor()
        love.graphics.pop()
      else
        love.graphics.setCanvas(frame)
        love.graphics.clear(love.graphics.getBackgroundColor())
        love.draw()
        love.graphics.setCanvas()
        love.graphics.draw(frame, left, top, 0, k, k)
      end
      panel:timed(between - from, love.timer.getTime() - between)
      panel:draw()
      editor:drawList()
      love.graphics.present()
    end
    love.timer.sleep(0.001)
  end
end

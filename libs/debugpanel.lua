-- The debug panel: F2 opens it beside the picture, and the game goes on meanwhile, so a change is felt at once. It is used with the
-- mouse only, as the keys still move the frog. F3 stops time and lets it go on, F4 goes on by a single step.
-- Its sliders turn the numbers the game itself uses (mostly the T tables at the top of the files), so nothing has to ask the panel for
-- them. What was changed is kept between runs in FILE until it is reset; "copy changes" puts it on the clipboard, to be written into the
-- code. Once the code has another number than the one that was changed, the code's counts. The switches and buttons aren't kept.
-- To add a slider: a line in Panel:build.
local Panel = {}
Panel.__index = Panel

local FILE = "debug.txt"         -- a line for each: its name, the code's numbers, the value; with tabs between
local QUIET = os.getenv("QUIET") -- a test window (tools/quiet.sh) keeps away from the player's
local WIDE, HEAD, FOOT = 300, 34, 104
local HIGH = { group = 28, slider = 42, switch = 24, button = 24, title = 24 }
local BAR0, BAR1 = 34, WIDE - 34 -- where a slider's bar starts and ends
local GOLD, PALE, DIM = { 1, 0.78, 0.3 }, { 0.9, 0.9, 0.84 }, { 0.58, 0.62, 0.62 }
local floor, max, min = math.floor, math.max, math.min

function Panel.new()
  return setmetatable({ open = false, paused = false, speed = 1, steps = 0, scroll = 0, groups = {}, sliders = {}, frames = {}, meter = false,
    -- what is drawn; main.lua asks
    show = { distance = true, behind = true, front = true, leaves = true, shapes = true, mist = true, air = true, hud = true, dark = true } }, Panel)
end

function Panel:width() return self.open and WIDE or 0 end

---------------------------------------------------------------- time, for love.run

function Panel:pace() return self.paused and 0 or self.speed end
function Panel:slow() return self.paused or self.speed < 1 end
function Panel:step() self.paused, self.steps = true, 1 end
function Panel:takeStep()
  local step = self.steps > 0
  self.steps = 0
  return step
end
-- whether to draw although the game didn't move: the panel does, and in slow motion the picture has to stay
function Panel:due() return (self.open or self:slow()) and love.timer.getTime() - (self.drawn or 0) >= 1 / 60 end

-- how long the last update and drawing took, in seconds
function Panel:timed(update, draw)
  local now = love.timer.getTime()
  local f = self.frames
  f[#f + 1] = { update = update, draw = draw, gap = now - (self.drawn or now) }
  if #f > 120 then table.remove(f, 1) end
  self.drawn = now
end

---------------------------------------------------------------- what it holds

local function group(self, name) self.groups[#self.groups + 1] = { name = name, rows = {} } end
local function add(self, row)
  local g = self.groups[#self.groups]
  g.rows[#g.rows + 1] = row
  return row
end
local function title(self, text) add(self, { kind = "title", label = text }) self.under = text .. ", " end
local function button(self, label, hint, run) add(self, { kind = "button", label = label, hint = hint, run = run }) end
local function switch(self, label, hint, get, set) add(self, { kind = "switch", label = label, hint = hint, get = get, set = set }) end

-- targets: { table, key } each; a number is one more word for the file it is in. times: the slider multiplies them all instead of being the number
local function slide(self, label, hint, targets, lo, hi, step, where, times, whole)
  local g, first, sig = self.groups[#self.groups], {}, {}
  for i, t in ipairs(targets) do first[i] = t[1][t[2]] sig[i] = ("%g"):format(first[i]) end
  local row = add(self, { kind = "slider", label = label, hint = hint, targets = targets, lo = lo, hi = hi, step = step, where = where, times = times, whole = whole,
    first = first, sig = table.concat(sig, ","), default = times and 1 or first[1], full = (self.under or "") .. label })
  row.value, row.id = row.default, g.name .. "/" .. row.full
  self.sliders[#self.sliders + 1] = row
end
local function one(self, label, hint, t, key, lo, hi, step, where) slide(self, label, hint, { { t, key } }, lo, hi, step, where .. ", " .. key) end
local function times(self, label, hint, targets, lo, hi, where, whole) slide(self, label, hint, targets, lo, hi, 0.05, where, true, whole) end

function Panel.set(row, value)
  if math.abs(value - row.default) < 1e-9 then value = row.default end
  row.value = value
  for i, t in ipairs(row.targets) do
    local v = row.times and row.first[i] * value or value
    if value == row.default then v = row.first[i] elseif row.whole then v = max(1, floor(v + 0.5)) end
    t[1][t[2]] = v
  end
end
local function changed(row) return row.value ~= row.default end
function Panel:changes()
  local list = {}
  for _, row in ipairs(self.sliders) do if changed(row) then list[#list + 1] = row end end
  return list
end

-- to the nearest step from the lowest value, but the code's own number wherever that is nearest
local function snap(row, v)
  v = max(row.lo, min(row.hi, v))
  local s = row.lo + floor((v - row.lo) / row.step + 0.5) * row.step
  if math.abs(v - row.default) < row.step / 2 then return row.default end
  return max(row.lo, min(row.hi, tonumber(("%.6g"):format(s))))
end
local function shown(row, v) return (row.times and "x" or "") .. ("%.4g"):format(v) end

local function all(list, key)
  local out = {}
  for _, t in ipairs(list) do out[#out + 1] = { t, key } end
  return out
end
local function channels(...) -- of colors, each table once
  local out, seen = {}, {}
  for _, c in ipairs({ ... }) do if not seen[c] then seen[c] = true for i = 1, 3 do out[#out + 1] = { c, i } end end end
  return out
end

-- of a boss's numbers: those that say how long its warnings are, and its openings
local function warnings(T, out)
  for _, v in pairs(T) do if type(v) == "table" and v.tell then out[#out + 1] = { v, "tell" } end end
  for _, k in ipairs({ "warn", "first" }) do if type(T[k]) == "number" then out[#out + 1] = { T, k } end end -- Latch's doors, Hush's lights
end
local function openings(T, out)
  for _, v in pairs(T) do if type(v) == "table" and v.open then out[#out + 1] = { v, "open" } end end
  for _, k in ipairs({ "open", "long", "dazed" }) do if type(T[k]) == "number" then out[#out + 1] = { T, k } end end
end
-- in the same order every run, so that the numbers kept in FILE can be compared
local function sorted(list)
  table.sort(list, function(a, b)
    if a[1][a[2]] ~= b[1][b[2]] then return a[1][a[2]] < b[1][b[2]] end
    return tostring(a[2]) < tostring(b[2])
  end)
  return list
end

function Panel:build()
  local game = self.game
  local Player, Camera, Impact = require("libs.player"), require("libs.camera"), require("libs.impact")
  local P, C, L = Player.T, Camera.T, "libs/player.lua"

  group(self, "Attacks") self.under = nil
  one(self, "dive speed", "How fast the diagonal down attack throws the frog.", P, "diveSpeed", 200, 900, 10, L)
  one(self, "dive length", "Seconds the dive lasts. Longer goes further.", P, "diveTime", 0.04, 0.4, 0.01, L)
  one(self, "speed after a dive", "Sideways speed kept when the dive hit nothing.", P, "diveEndSpeed", 0, 700, 10, L)
  one(self, "bounce height", "How hard the frog bounces up off what it hit below it.", P, "pogoVel", 300, 1100, 10, L)
  one(self, "drift in the flip", "How fast the frog drifts forward over what the dive hit.", P, "flipCarry", 0, 400, 10, L)
  one(self, "flip length", "Seconds the front flip lasts beyond the wait between pokes. The next poke is ready as it ends.", P, "flipRest", 0, 0.5, 0.01, L)
  one(self, "wait between pokes", "Seconds after a poke before the next one.", P, "pokeCooldown", 0, 0.6, 0.01, L)
  one(self, "early attack", "Attack pressed this many seconds before the tongue is free still counts.", P, "attackBuffer", 0, 0.6, 0.01, L)
  one(self, "late aim", "Seconds after attack in which a poke forward still turns to a direction you press.", P, "aimLate", 0, 0.12, 0.01, L)
  one(self, "push back on a hit", "How fast a hit straight ahead pushes the frog back, on the ground.", P, "recoilSpeed", 0, 400, 10, L)
  one(self, "push back length", "Seconds that push lasts.", P, "recoilTime", 0, 0.2, 0.01, L)
  one(self, "poke forgiveness", "Pixels around the tongue that still hit.", P, "pokePad", 0, 30, 1, L)
  one(self, "hold for a swipe", "Seconds attack is held until the swipe is ready.", P, "chargeTime", 0.05, 0.8, 0.01, L)
  one(self, "wait between swipes", "Seconds after a swipe before the next.", P, "swipeCooldown", 0, 1, 0.01, L)
  one(self, "lift on an air hit", "The small hop when the tongue hits something in the air.", P, "hitHop", 0, 600, 10, L)
  one(self, "safe after a hit", "Seconds of blinking in which the frog can't be hurt again.", P, "invulnTime", 0.2, 3, 0.05, L)

  one(self, "hits to break a trunk", "Pokes until fallen wood gives way. A swipe counts as two.", require("libs.windfall").T, "hits", 1, 8, 1, "libs/windfall.lua")

  group(self, "Movement")
  one(self, "run speed", "Top speed on the ground.", P, "runSpeed", 120, 500, 5, L)
  one(self, "getting going", "How quickly the frog reaches full speed.", P, "runAccel", 400, 6000, 100, L)
  one(self, "stopping", "How quickly it stops. Low is slippery.", P, "runDecel", 200, 6000, 100, L)
  one(self, "jump strength", "How high a jump goes. The levels are built around 720.", P, "jumpVel", 500, 1000, 5, L)
  one(self, "double jump strength", "The same for the jump in the air.", P, "airJumpVel", 400, 900, 5, L)
  one(self, "short hop", "How much of the jump is left when jump is let go early. Low makes small hops smaller.", P, "jumpCut", 0, 1, 0.05, L)
  one(self, "pull at the top", "Gravity at the top of a jump while jump is held. Lower floats longer.", P, "apexMult", 0.1, 1.5, 0.05, L)
  one(self, "length of the top", "How much of the jump counts as its top. Higher floats for longer.", P, "apexThreshold", 0, 300, 5, L)
  one(self, "gravity going up", "Higher makes jumps lower and quicker.", P, "gravity", 1200, 4000, 50, L)
  one(self, "gravity coming down", "Higher drops faster after the top.", P, "fallGravity", 1200, 6000, 50, L)
  one(self, "fastest fall", "The fall never gets faster than this.", P, "maxFall", 300, 1200, 10, L)
  one(self, "late jump help", "Seconds after leaving a ledge in which a jump still works (coyote time).", P, "coyoteTime", 0, 0.3, 0.01, L)
  one(self, "early jump help", "Seconds before landing in which pressing jump still counts (jump buffer).", P, "jumpBuffer", 0, 0.3, 0.01, L)
  one(self, "jump kept for landing", "With a double jump left: jump pressed this many seconds before landing waits for the ground. 0 always double jumps.", P, "landSave", 0, 0.12, 0.01, L)
  one(self, "stopping in the air", "How quickly the frog stops in a jump when no direction is held. Low drifts on.", P, "airDecel", 200, 6000, 100, L)
  one(self, "steering at the top", "How much better the frog steers at the top of a jump while jump is held. 1 is no better.", P, "apexSteer", 1, 3, 0.1, L)
  one(self, "dash speed", "Speed during the dash. The levels are built around 760.", P, "dashSpeed", 400, 1300, 10, L)
  one(self, "dash length", "Seconds the dash lasts.", P, "dashTime", 0.05, 0.35, 0.01, L)
  one(self, "wait between dashes", "Seconds from the start of a dash until the next can start.", P, "dashCooldown", 0, 1, 0.01, L)
  one(self, "wall slide speed", "How fast the frog slides down a wall.", P, "wallSlideSpeed", 20, 400, 10, L)
  one(self, "wall jump push", "How hard a wall jump pushes away from the wall.", P, "wallJumpX", 100, 700, 10, L)

  group(self, "Camera")
  local V = "libs/camera.lua"
  one(self, "slack to the sides", "Pixels the frog can go from the middle before the view follows. Small follows early.", C, "aside", 0, 400, 10, V)
  one(self, "slack on the ground", "The same up and down, while it stands. Shelves are 96 apart.", C, "standing", 0, 280, 5, V)
  one(self, "slack in a fall", "How far it falls before the view goes down with it.", C, "below", 0, 280, 5, V)
  one(self, "slack in a jump", "How far it rises before the view goes up with it.", C, "above", 0, 280, 5, V)
  one(self, "catch-up time", "About how many seconds the view takes to get there. Small is snappy, large is lazy.", C, "glide", 0.05, 1.5, 0.05, V)
  one(self, "catch-up in a fall", "The same while it follows a fall.", C, "fallGlide", 0.05, 1, 0.01, V)

  group(self, "Hit impact")
  local I = "libs/impact.lua"
  one(self, "freeze: poke", "Seconds the game stands still when a poke hurts something.", Impact.WOUND, "freeze", 0, 0.3, 0.01, I .. " WOUND")
  one(self, "freeze: swipe", "The least a swipe freezes the game.", Impact.STOP, "swipe", 0, 0.3, 0.01, I .. " STOP")
  one(self, "freeze: kill", "When a hit kills, or turns a boss over.", Impact.HEAVY, "freeze", 0, 0.4, 0.01, I .. " HEAVY")
  one(self, "freeze: boss's end", "On the last blow to a boss or an elite.", Impact.FINAL, "freeze", 0, 0.8, 0.01, I .. " FINAL")
  one(self, "jolt: hit", "Pixels the screen jolts on a normal hit.", Impact.WOUND, "kick", 0, 30, 1, I .. " WOUND")
  one(self, "jolt: kill", "The same for a kill.", Impact.HEAVY, "kick", 0, 40, 1, I .. " HEAVY")
  one(self, "slow motion: kill", "Seconds the game runs slowly after the freeze of a kill.", Impact.HEAVY, "slow", 0, 0.8, 0.02, I .. " HEAVY")
  one(self, "slow motion: boss's end", "The same for the last blow to a boss.", Impact.FINAL, "slow", 0, 1.5, 0.02, I .. " FINAL")
  one(self, "drops of light: hit", "How many burst out.", Impact.WOUND, "drops", 0, 40, 1, I .. " WOUND")
  one(self, "drops of light: kill", "The same for a kill.", Impact.HEAVY, "drops", 0, 60, 1, I .. " HEAVY")

  group(self, "Depth and mood")
  local Looks, Moss, Grove, Veil = require("libs.looks"), require("libs.moss"), require("libs.grove"), require("libs.veil")
  times(self, "light everywhere", "How bright it is where no lamp shines. Lower is darker.", channels(game.lighting.ambient), 0.2, 2.5, "main.lua, Lighting.new")
  one(self, "frog's light: reach", "How far the faint light around the frog reaches.", game.T, "frogLight", 0, 400, 5, "main.lua")
  one(self, "frog's light: strength", "How bright it is.", game.T, "frogGlow", 0, 2.5, 0.05, "main.lua")
  times(self, "mist", "How thick the drifting mist is.", all(game.atmosphere.mist, "alpha"), 0, 5, "libs/atmosphere.lua, mist")
  times(self, "distance: brightness", "How bright the far background is, in the Hollow and the Cradlewood.",
    channels(Looks.canopy.tint, Looks.boughs.tint, Looks.trunk.tint, Looks.willows.tint), 0.2, 1.6, "libs/looks.lua, tint")
  one(self, "distance: sway", "How much the background shifts as the frog moves within a still view.", game.T, "lean", 0, 1, 0.05, "main.lua")
  local Blur = require("libs.room").BLUR
  one(self, "blur: farthest", "How far out of focus the farthest background is.", Blur, "far", 0, 3, 0.05, "libs/room.lua, BLUR")
  one(self, "blur: nearest", "The same for the nearest part of the background.", Blur, "near", 0, 3, 0.05, "libs/room.lua, BLUR")
  one(self, "vignette", "How dark the corners of the view are.", require("libs.lighting").VIGNETTE, "corner", 0, 1, 0.05, "libs/lighting.lua, VIGNETTE")
  local M = Moss.LAYERS
  for _, l in ipairs({ { "haze", "moss, farthest", "The pale mass furthest back." }, { "trunks", "far trunks", "The great trunks in the haze." }, { "mist", "mist, far", "What lies before the far trunks." }, { "far", "moss, far", "The mass before it." }, { "branches", "branches", "The twisted branches." },
    { "haar", "mist, close", "What lies behind the dark mass." }, { "mid", "moss, close behind", "The dark mass right behind the frog." }, { "ground", "moss on the ground", "What covers the ground, walls and undersides." } }) do
    local where = "libs/moss.lua, LAYERS." .. l[1]
    one(self, l[2] .. ": brightness", l[3] .. " 1 is as it was painted.", M[l[1]], "bright", 0, 3, 0.05, where)
    if M[l[1]].lag then times(self, l[2] .. ": slide", "How much it slides against the ground as you move. Edges of screens only fit again after a restart.", { { M[l[1]], "lag" } }, 0, 3, where) end
    if M[l[1]].fog then one(self, l[2] .. ": fog", "How much of the pale fog lies before it. More looks further away.", M[l[1]], "fog", 0, 1, 0.01, where) end
  end
  local B = require("libs.brush").LAYERS
  for _, l in ipairs({ { "back", "brush, behind", "Plants and stones a little behind the ground." }, { "low", "brush, right behind", "Those right behind the frog." },
    { "front", "brush, at the feet", "What grows over the edge of the ground, before the frog." }, { "lower", "brush, under that", "The darker plants on the face of the wood." },
    { "near", "brush, nearest", "The large dark leaves that hang into a screen." } }) do
    local where = "libs/brush.lua, LAYERS." .. l[1]
    one(self, l[2] .. ": brightness", l[3] .. " 1 is as it was painted.", B[l[1]], "bright", 0, 3, 0.05, where)
    times(self, l[2] .. ": slide", "How much it slides against the ground as you move. Edges of screens only fit again after a restart.", { { B[l[1]], "lag" } }, 0, 3, where)
  end
  local Thicket = require("libs.thicket")
  for _, l in ipairs({ { "deep", "walls, furthest leaves", "The large leaves and roots over the wood." }, { "mid", "walls, darker leaves", "Those before them." }, { "close", "walls, black leaves", "The nearest, out of focus." } }) do
    times(self, l[2] .. ": brightness", l[3], { { Thicket.LAYERS[l[1]], "bright" } }, 0, 3, "libs/thicket.lua, LAYERS." .. l[1])
  end
  one(self, "walls: light in the clearings", "The dim light deep in the walls.", Thicket, "LIGHT", 0, 4, 0.05, "libs/thicket.lua")
  times(self, "plants behind: brightness", "The ferns, foxgloves and mushrooms just behind the frog.", channels(Grove.TINT), 0, 2, "libs/grove.lua, TINT")
  times(self, "plants behind: slide", "How much they slide against the ground as you move.", { { Grove.LAG, "behind" } }, 0, 6, "libs/grove.lua, LAG.behind")
  local colors = {}
  for i, row in ipairs(Veil.LEAVES) do colors[i] = row.c end
  times(self, "dark leaves: brightness", "The dark leaves and roots at the top and foot of the screen.", channels(unpack(colors)), 0, 4, "libs/veil.lua, ROWS_OF")
  times(self, "dark leaves: slide", "How much they slide as you move.", all(Veil.LEAVES, "lag"), 0, 2.5, "libs/veil.lua, ROWS_OF")
  colors = {}
  for i, row in ipairs(Veil.FRONT) do colors[i] = row.c end
  times(self, "black shapes: brightness", "The nearest shapes of all, before the eye.", channels(unpack(colors)), 0, 8, "libs/veil.lua, LAYERS")
  times(self, "black shapes: slide", "How much they slide as you move.", all(Veil.FRONT, "lag"), 0, 2.5, "libs/veil.lua, LAYERS")

  group(self, "Light and fog")
  local K, where = require("libs.haze").K, "libs/haze.lua, K"
  for _, l in ipairs({ { "beams", "moonbeams", "The slanted light through the leaves, in the Hollow like all of these. 0 is none." }, { "dapple", "dappled light", "Patches of light that move over the ground." },
    { "halo", "lantern halos", "The light of the hanging lanterns on the fog." }, { "edges", "moonlit edges", "The light on the rims of things." }, { "fog", "fog banks", "The fog that drifts between the layers." },
    { "mist", "ground mist", "What lies on the floors, and gives way to the frog." }, { "colors", "color of each area", "Blue under the crown, green in the boughs, dim violet in the hall." },
    { "dim", "darker background", "How much darker what is behind the frog gets. 0 is as it was." }, { "spores", "glowing spores", "What rises from the blue mushrooms." }, { "lantern", "lit lanterns clear the air", "How much the fog goes away, and how far they shine on it." } }) do
    one(self, l[2], l[3], K, l[1], 0, 2, 0.05, where)
  end

  group(self, "Bosses")
  local Boss = require("libs.boss")
  local later, laterBosses = {}, {}
  for name in pairs(game.bosses) do later[#later + 1] = name end
  table.sort(later)
  for _, name in ipairs({ "tock", "latch", "rime" }) do
    local boss, file = game.bosses[name], "libs/" .. name .. ".lua"
    local warn, open = {}, {}
    warnings(boss.T, warn) openings(boss.T, open)
    if name == "rime" then for _, k in ipairs({ "swoop", "glide", "hail", "drop", "wrap" }) do warn[#warn + 1] = { boss.T.beat, k } end end -- her attacks follow each other by that
    title(self, name:sub(1, 1):upper() .. name:sub(2))
    times(self, "warning time", "How long you get to see each attack coming.", sorted(warn), 0.4, 2.5, file .. ", the tells")
    times(self, "opening time", "How long it stays open to hits after its attacks.", sorted(open), 0.3, 3, file .. ", the openings")
    slide(self, "health", "Hits to beat it. Counts from the next time the fight starts.", { { boss.T, "health" } }, 5, 150, 1, file .. ", health", nil, true)
    boss.tempo = 1
    one(self, "speed", "How fast it does everything, warnings too.", boss, "tempo", 0.3, 2, 0.05, file)
  end
  local warn, open, health = {}, {}, {}
  for _, name in ipairs(later) do if name ~= "tock" and name ~= "latch" and name ~= "rime" then
    local T = game.bosses[name].T
    laterBosses[#laterBosses + 1] = name
    warnings(T, warn) openings(T, open)
    for _, k in ipairs({ "health", "him", "her" }) do if type(T[k]) == "number" then health[#health + 1] = { T, k } end end
  end end
  title(self, "Bosses of later levels")
  times(self, "warning time", "How long you get to see each attack coming.", sorted(warn), 0.4, 2.5, "the later bosses, the tells")
  times(self, "opening time", "How long they stay open to hits after their attacks.", sorted(open), 0.3, 3, "the later bosses, the openings")
  times(self, "health", "Counts from the next time the fight starts.", sorted(health), 0.2, 3, "the later bosses, health", true)
  Boss.tempo = 1
  one(self, "speed", "How fast they do everything.", Boss, "tempo", 0.3, 2, 0.05, "libs/boss.lua")
  title(self, "All bosses")
  one(self, "time on its back", "Seconds a boss lies there after you turn it over.", Boss.R, "broken", 0.5, 6, 0.1, "libs/boss.lua")
  one(self, "mercy after it hits you", "Extra seconds it waits before the next attack.", Boss.R, "mercy", 0, 3, 0.05, "libs/boss.lua")

  group(self, "Regular enemies")
  local Beetle, Fly, Mob = require("libs.beetle"), require("libs.fly"), require("libs.mob")
  Beetle.tempo, Fly.tempo, Mob.tempo = 1, 1, 1
  local B, F = "libs/beetle.lua", "libs/fly.lua"
  title(self, "Beetle")
  one(self, "speed", "How fast it does everything.", Beetle, "tempo", 0.2, 2.5, 0.05, B)
  one(self, "sees ahead", "Pixels in front of it at which it notices you.", Beetle.T, "seeFar", 0, 600, 10, B)
  one(self, "sees behind", "Pixels behind it.", Beetle.T, "seeBehind", 0, 600, 10, B)
  one(self, "warning before a charge", "Seconds it scrapes the ground.", Beetle.T, "scrapeTime", 0.1, 2, 0.05, B)
  one(self, "charge speed", "You run at 260.", Beetle.T, "chargeSpeed", 80, 600, 10, B)
  one(self, "dazed at a wall", "Seconds, after it ran into one.", Beetle.T, "stunTime", 0.2, 5, 0.1, B)
  one(self, "hits it takes", "For beetles that come from now on.", Beetle.T, "health", 1, 10, 1, B)
  local Caterpillar = require("libs.caterpillar")
  local C = "libs/caterpillar.lua"
  Caterpillar.tempo = 1
  title(self, "Caterpillar")
  one(self, "speed", "How fast it inches along.", Caterpillar, "tempo", 0.2, 2.5, 0.05, C)
  one(self, "how far it goes", "Pixels to each side of its spot. A step is 14.", Caterpillar.T, "range", 0, 300, 14, C)
  one(self, "hits it takes", "For caterpillars that come from now on.", Caterpillar, "health", 1, 10, 1, C)
  title(self, "Fly")
  one(self, "speed", "How fast it does everything.", Fly, "tempo", 0.2, 2.5, 0.05, F)
  slide(self, "notices you", "Pixels away at which it comes for you. It doesn't go far from its home for that.", { { Fly.T, "aggroRange" } }, 0, 500, 10, F .. ", aggroRange")
  one(self, "warning before a dart", "Seconds it pulls back.", Fly.T, "aimTime", 0.1, 1.5, 0.05, F)
  one(self, "dart speed", "How fast it shoots at you.", Fly.T, "dartSpeed", 100, 1000, 10, F)
  one(self, "tired after a dart", "Seconds it hangs still: the time to catch it.", Fly.T, "tiredTime", 0.1, 4, 0.1, F)
  one(self, "hits it takes", "For flies that come from now on.", Fly.T, "health", 1, 10, 1, F)
  local Weevil, Nuthatch = require("libs.weevil"), require("libs.nuthatch")
  local W, N = "libs/weevil.lua", "libs/nuthatch.lua"
  Weevil.tempo, Nuthatch.tempo = 1, 1
  title(self, "Acorn weevil")
  one(self, "speed", "How fast it does everything.", Weevil, "tempo", 0.2, 2.5, 0.05, W)
  one(self, "notices you", "Pixels to the side of being right under it. A square is 32.", Weevil.T, "see", 0, 400, 8, W)
  one(self, "warning before it drops", "Seconds it wiggles.", Weevil.T, "warnTime", 0.05, 1.5, 0.05, W)
  one(self, "stuck in the ground", "Seconds: the time to hit it.", Weevil.T, "stuckTime", 0.2, 4, 0.1, W)
  one(self, "speed on the ground", "Pixels a second, if you missed it.", Weevil.T, "groundSpeed", 0, 200, 5, W)
  one(self, "hits it takes", "For weevils that come from now on.", Weevil, "health", 1, 10, 1, W)
  title(self, "Nuthatch")
  one(self, "speed", "How fast it does everything.", Nuthatch, "tempo", 0.2, 2.5, 0.05, N)
  one(self, "warning before a lunge", "Seconds for both taps.", Nuthatch.T, "tapTime", 0.2, 1.5, 0.05, N)
  one(self, "lunge speed", "You run at 260.", Nuthatch.T, "lungeSpeed", 200, 1000, 20, N)
  one(self, "beak stuck", "Seconds: the time to hit it.", Nuthatch.T, "stuckTime", 0.2, 4, 0.1, N)
  one(self, "rest between lunges", "Seconds, until half its health is gone.", Nuthatch.T, "restTime", 0, 3, 0.1, N)
  one(self, "drops seeds from", "This much health on.", Nuthatch.T, "half", 0, 10, 1, N)
  one(self, "hits it takes", "For nuthatches that come from now on.", Nuthatch, "health", 1, 20, 1, N)
  title(self, "Enemies of later levels")
  local tempo, sight, tough = { { Mob, "tempo" } }, {}, {}
  for _, m in ipairs({ { "bombardier", "see" }, { "cricket", "feel" }, { "leech", "see" }, { "newt", "see" }, { "shrew", "see" }, { "snake", "wakes" }, { "snake", "strikes" },
    { "skater", "notice" }, { "horsefly", "notice" }, { "bagling", "sense" } }) do sight[#sight + 1] = { require("libs." .. m[1]).T, m[2] } end
  for _, name in ipairs({ "bombardier", "skater", "bagling" }) do
    local M = require("libs." .. name)
    M.tempo = 1
    tempo[#tempo + 1], tough[#tough + 1] = { M, "tempo" }, { M.T, "health" }
  end
  for _, name in ipairs({ "cricket", "leech", "newt", "shrew", "horsefly", "snake" }) do
    local M = require("libs." .. name)
    M.health = M.health -- its own, also where it has that of Mob
    tough[#tough + 1] = { M, "health" }
  end
  times(self, "speed", "How fast they do everything.", tempo, 0.2, 2.5, "libs/mob.lua and those of the mobs")
  times(self, "notices you", "How far away.", sight, 0, 3, "each mob's file")
  times(self, "hits they take", "For those that come from now on.", tough, 0.2, 5, "each mob's file", true)

  group(self, "Cheats")
  switch(self, "can't be hurt", "Enemies, bosses and thorns do nothing. Water still puts you back, but costs nothing.",
    function() return game.player.unhurt end, function(on) game.player.unhurt = on end)
  button(self, "refill health", nil, function() game.player:restoreHealth() end)
  title(self, "Moves the frog has")
  for _, m in ipairs({ { "doubleJump", "double jump" }, { "wall", "cling to walls" }, { "dash", "dash" }, { "spit", "spit" }, { "swipe", "swipe" } }) do
    switch(self, m[2], "A boss that gives a move isn't there if you already have it.", function() return game.player.can[m[1]] end, function(on) game.setMove(m[1], on) end)
  end
  self.goGroup = #self.groups + 1
  group(self, "Go to a screen")
  group(self, "Level editor")
  button(self, "edit this level (F5)", "Change the wood, the platforms and everything else with the mouse, and try it at once.", function() self:toggle() game.edit() end)

  group(self, "Time")
  self.under = nil
  add(self, { kind = "slider", label = "game speed", hint = "1 is normal. Slow motion shows the same steps, only fewer of them.", lo = 0.1, hi = 2, step = 0.05, default = 1, value = 1, loose = true,
    turn = function(v) self.speed = v end })
  switch(self, "pause (F3)", "Everything stands still. F3 works with the panel closed too.", function() return self.paused end, function(on) self.paused = on end)
  button(self, "one frame on (F4)", "A sixtieth of a second, then it stands still again.", function() self:step() end)

  group(self, "Show or hide")
  for _, s in ipairs({ { "distance", "far background" }, { "behind", "moss and plants behind the frog" }, { "front", "plants and stones in front of the frog" }, { "leaves", "dark leaves at the edges" },
    { "shapes", "black shapes in front" }, { "mist", "mist" }, { "air", "light and fog", "All that is under Light and fog, in the Hollow." }, { "hud", "health" }, { "dark", "darkness and light", "Off shows the art as it was painted." } }) do
    switch(self, s[2], s[3], function() return self.show[s[1]] end, function(on) self.show[s[1]] = on end)
  end
  switch(self, "hitboxes (F1)", "What collides, hurts and gets hit.", function() return game.player.showHitbox end, function(on) game.player.showHitbox = on end)
  switch(self, "speed readout", "How long each frame takes. Lag shows as a slowest frame well over 17 ms.", function() return self.meter end, function(on) self.meter = on end)
end

-- the buttons that go somewhere: made again when another level is loaded
function Panel:places()
  local g, panes = self.groups[self.goGroup], self.game.panes()
  if self.placesOf == panes then return end
  self.placesOf, g.rows = panes, {}
  local fights, rest = {}, {}
  for _, p in pairs(panes) do if p.id and p.title and p.title ~= "" then
    local list = p.boss and self.game.bosses[p.guardian] and fights or rest
    list[#list + 1] = p
  end end
  local function put(name, list)
    if not list[1] then return end
    g.rows[#g.rows + 1] = { kind = "title", label = name }
    table.sort(list, function(a, b)
      local ar, ac = a.id:match("^(-?%d+),(-?%d+)$")
      local br, bc = b.id:match("^(-?%d+),(-?%d+)$")
      if ar and br then -- the screens of a sketch: by row and column
        if ar ~= br then return tonumber(ar) < tonumber(br) end
        return tonumber(ac) < tonumber(bc)
      end
      local al, an, bl, bn = a.id:match("%a+") or "", tonumber(a.id:match("%d+")) or 0, b.id:match("%a+") or "", tonumber(b.id:match("%d+")) or 0
      if al ~= bl then return al < bl end
      if an ~= bn then return an < bn end
      return a.id < b.id
    end)
    for _, p in ipairs(list) do g.rows[#g.rows + 1] = { kind = "button", label = p.id .. "   " .. (list == fights and p.guardian:sub(1, 1):upper() .. p.guardian:sub(2) .. ": " or "") .. p.title, run = function() self.game.goTo(p) end,
      hint = p.boss and "Starts the fight fresh, without the move this boss gives. Dying starts it over." or "Dying brings you back there." } end
  end
  put("Boss fights", fights)
  put("Screens", rest)
  g.rows[#g.rows + 1] = { kind = "title", label = "Levels" }
  for i, name in ipairs(self.game.levels) do
    g.rows[#g.rows + 1] = { kind = "button", label = i .. "   " .. name, hint = "Starts that level from its beginning. It takes a moment to load.", run = function() self.game.level(name) end }
  end
end

-- game: what main.lua lets it see and do
function Panel:connect(game)
  self.game = game
  self:build()
  self:load()
end

---------------------------------------------------------------- kept between runs

function Panel:load()
  if QUIET then return end
  local byId = {}
  for _, row in ipairs(self.sliders) do byId[row.id] = row end
  for id, sig, value in (love.filesystem.read(FILE) or ""):gmatch("([^\t\n]+)\t([^\t\n]+)\t([^\t\n]+)") do
    local row, v = byId[id], tonumber(value)
    if row and v and v == v and row.sig == sig then Panel.set(row, max(row.lo, min(row.hi, v))) end
  end
end

function Panel:save()
  if QUIET then return end
  local lines = {}
  for i, row in ipairs(self:changes()) do lines[i] = ("%s\t%s\t%.6g"):format(row.id, row.sig, row.value) end
  love.filesystem.write(FILE, table.concat(lines, "\n"))
end

-- the changes as text
function Panel:report()
  local lines = { "Debug panel changes:" }
  for _, row in ipairs(self:changes()) do lines[#lines + 1] = ("- %s: %s -> %s (%s)"):format(row.id:gsub("/", ", "), shown(row, row.default), shown(row, row.value), row.where) end
  return #lines > 1 and table.concat(lines, "\n") or "Debug panel: nothing is changed."
end

function Panel:toggle()
  self.open, self.drag, self.over = not self.open, nil, nil
  if not self.open then self:save() end
end

---------------------------------------------------------------- the mouse

-- the rows in sight and out of it: { row or group, y in the list }, and how high all of it is
function Panel:list()
  self:places()
  local out, y = {}, 0
  for _, g in ipairs(self.groups) do
    out[#out + 1] = { group = g, kind = "group", y = y }
    y = y + HIGH.group
    if g.open then
      for _, row in ipairs(g.rows) do out[#out + 1] = { row = row, kind = row.kind, y = y } y = y + HIGH[row.kind] end
      y = y + 6
    end
  end
  return out, y
end

local function size() return love.graphics.getDimensions() end
function Panel:room() return select(2, size()) - HEAD - FOOT end -- how high the part of the list is that can be seen
function Panel:clampScroll()
  local _, high = self:list()
  self.scroll = max(0, min(self.scroll, high - self:room()))
end

local function turn(row, v)
  if row.turn then row.value = v row.turn(v) else Panel.set(row, v) end
end
local function toBar(row, x) turn(row, snap(row, row.lo + (row.hi - row.lo) * (x - BAR0) / (BAR1 - BAR0))) end

-- what is at x, y of the panel
function Panel:at(x, y)
  if y < HEAD or y >= HEAD + self:room() then return end
  y = y - HEAD + self.scroll
  for _, it in ipairs(self:list()) do if y >= it.y and y < it.y + HIGH[it.kind] then return it, y - it.y end end
end

function Panel:pressed(x, y, button)
  local w, h = size()
  x = x - (w - WIDE)
  if not self.open or x < 0 then return false end
  if button ~= 1 then return true end
  if y >= h - 32 then
    if x < WIDE / 2 then
      love.system.setClipboardText(self:report())
      self.copied = love.timer.getTime()
    elseif self.undo then
      for row, v in pairs(self.undo) do Panel.set(row, v) end
      self.undo = nil
      self:save()
    elseif #self:changes() > 0 then
      self.undo = {}
      for _, row in ipairs(self:changes()) do self.undo[row] = row.value Panel.set(row, row.default) end
      self:save()
    end
    return true
  end
  local it, down = self:at(x, y)
  if not it then return true end
  local row = it.row
  if it.group then it.group.open = not it.group.open self:clampScroll()
  elseif it.kind == "button" then row.run()
  elseif it.kind == "switch" then row.set(not row.get())
  elseif it.kind == "slider" then
    if not row.loose then self.undo = nil end
    if down < 20 then
      if changed(row) and x > WIDE - 112 and x < WIDE - 62 then turn(row, row.default) self:save() end
    elseif x < BAR0 - 8 then turn(row, snap(row, row.value - row.step)) self:save()
    elseif x > BAR1 + 8 then turn(row, snap(row, row.value + row.step)) self:save()
    else self.drag = row toBar(row, x) end
  end
  return true
end

function Panel:moved(x, y)
  if not self.open then return false end
  x = x - (size() - WIDE)
  if self.drag then toBar(self.drag, x) return true end
  self.over = x >= 0 and self:at(x, y) or nil
  return x >= 0
end

function Panel:released()
  if not self.drag then return false end
  self.drag = nil
  self:save()
  return true
end

function Panel:wheel(y)
  if not self.open or love.mouse.getX() < size() - WIDE then return false end
  self.scroll = self.scroll - y * 36
  self:clampScroll()
  return true
end

---------------------------------------------------------------- drawing

local function color(c, a) love.graphics.setColor(c[1], c[2], c[3], a or 1) end

local function drawSlider(row, y, font)
  local lg = love.graphics
  local new = changed(row)
  color(new and GOLD or PALE)
  lg.print(row.label, 12, y + 4)
  lg.printf(row.times and shown(row, row.value) or ("%.4g"):format(row.value), WIDE - 62, y + 4, 50, "right")
  if new then color(DIM) lg.printf("reset", WIDE - 112, y + 4, 50, "center") end
  color(PALE, 0.8)
  lg.printf("-", 8, y + 20, 18, "center")
  lg.printf("+", WIDE - 26, y + 20, 18, "center")
  local function bar(v) return floor(BAR0 + (BAR1 - BAR0) * max(0, min(1, (v - row.lo) / (row.hi - row.lo)))) end
  color(DIM, 0.45) lg.rectangle("fill", BAR0, y + 27, BAR1 - BAR0, 3)
  local a, b = bar(row.default), bar(row.value)
  color(GOLD, 0.8) lg.rectangle("fill", min(a, b), y + 27, math.abs(a - b), 3)
  color(DIM) lg.rectangle("fill", a - 1, y + 23, 2, 11) -- the code's own number
  color(new and GOLD or PALE) lg.rectangle("fill", b - 4, y + 21, 8, 15, 2, 2)
end

local function average(list, key)
  local sum, most = 0, 0
  for _, f in ipairs(list) do sum, most = sum + f[key], max(most, f[key]) end
  return sum / max(1, #list) * 1000, most * 1000
end

-- small words over the picture, for what is on while the panel is shut too
function Panel:drawNotes(w, h)
  local lg, notes = love.graphics, {}
  if self.paused then notes[#notes + 1] = "paused: F3 goes on, F4 one frame" elseif self.speed ~= 1 then notes[#notes + 1] = ("speed x%.4g"):format(self.speed) end
  if self.game.player.unhurt then notes[#notes + 1] = "can't be hurt" end
  local n = #self:changes()
  if n > 0 and not self.open then notes[#notes + 1] = n .. (n == 1 and " number" or " numbers") .. " changed (F2)" end
  local function put(text, x, align)
    lg.setColor(0, 0, 0, 0.8) lg.printf(text, x + 1, h - 21, w - 20, align)
    color(GOLD, 0.9) lg.printf(text, x, h - 22, w - 20, align)
  end
  if notes[1] then put(table.concat(notes, "   "), 10, "right") end
  if self.meter then
    local update, draw, gap = average(self.frames, "update"), average(self.frames, "draw"), average(self.frames, "gap")
    local _, slowest = average(self.frames, "gap")
    put(("%.0f fps   game %.1f ms   drawing %.1f ms   slowest %.0f ms"):format(1000 / max(gap, 0.001), update, draw, slowest), 10, "left")
  end
end

function Panel:draw()
  local lg = love.graphics
  self.font = self.font or lg.newFont(12)
  lg.setFont(self.font)
  local w, h = size()
  self:drawNotes(w - self:width(), h)
  if not self.open then lg.setColor(1, 1, 1) return end
  lg.push("all")
  lg.translate(w - WIDE, 0)
  lg.setColor(0.07, 0.09, 0.1) lg.rectangle("fill", 0, 0, WIDE, h)
  color(GOLD) lg.print("Debug panel", 12, 10)
  color(DIM) lg.printf("F2 closes it", 0, 10, WIDE - 12, "right")
  self:clampScroll()
  local room = self:room()
  lg.setScissor(w - WIDE, HEAD, WIDE, max(0, room))
  local items, high = self:list()
  for _, it in ipairs(items) do
    local y, tall = HEAD + it.y - self.scroll, HIGH[it.kind]
    if y + tall > HEAD and y < HEAD + room then
      local row, over = it.row, self.over and (self.over.row or self.over.group) == (it.row or it.group)
      if it.group then
        lg.setColor(0.14, 0.18, 0.19) lg.rectangle("fill", 6, y + 2, WIDE - 16, tall - 4, 3, 3)
        local n = 0
        for _, r in ipairs(it.group.rows) do if r.kind == "slider" and changed(r) then n = n + 1 end end
        color(over and GOLD or PALE) lg.print((it.group.open and "-  " or "+  ") .. it.group.name, 14, y + 7)
        if n > 0 then color(GOLD) lg.printf(n .. " changed", 0, y + 7, WIDE - 20, "right") end
      elseif it.kind == "title" then color(DIM) lg.print(row.label, 12, y + 7)
      elseif it.kind == "slider" then drawSlider(row, y)
      elseif it.kind == "switch" then
        color(over and GOLD or PALE)
        lg.rectangle("line", 14.5, y + 5.5, 12, 12)
        if row.get() then color(GOLD) lg.rectangle("fill", 17, y + 8, 7, 7) end
        color(over and GOLD or PALE) lg.print(row.label, 36, y + 4)
      else
        lg.setColor(0.17, 0.22, 0.23) lg.rectangle("fill", 12, y + 2, WIDE - 30, tall - 4, 3, 3)
        color(over and GOLD or PALE) lg.print(row.label, 20, y + 5)
      end
    end
  end
  lg.setScissor()
  if high > room then color(DIM, 0.6) lg.rectangle("fill", WIDE - 5, HEAD + room * self.scroll / high, 3, room * room / high) end
  lg.setColor(0.1, 0.13, 0.14) lg.rectangle("fill", 0, h - FOOT, WIDE, FOOT)
  local row = self.drag or self.over and self.over.row
  color(DIM) lg.printf(row and row.hint or "Point at something to see what it does. Drag a slider, or use - and + for small steps.", 12, h - FOOT + 8, WIDE - 24)
  local function foot(text, x, on)
    lg.setColor(0.17, 0.22, 0.23) lg.rectangle("fill", x, h - 30, WIDE / 2 - 12, 24, 3, 3)
    color(on and PALE or DIM) lg.printf(text, x, h - 25, WIDE / 2 - 12, "center")
  end
  local some = #self:changes() > 0
  foot(self.copied and love.timer.getTime() - self.copied < 1.5 and "copied" or "copy changes", 8, some)
  foot(self.undo and "undo reset" or "reset all", WIDE / 2 + 4, some or self.undo)
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Panel

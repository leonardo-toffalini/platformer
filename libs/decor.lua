-- What grows, hangs and stands in the places: leafy shelves, thorns, plants, boughs, doors. Sprites from sprites/places
-- (tools/spriteGen), put where the layout has them, and a scatter of moss, shoots and hanging twigs of its own where it
-- has nothing. Most are drawn before the ground, which hides their roots, so they grow out of it. Plants lean with the breeze.
local Thorns = require("libs.thorns")
local Breeze = require("libs.breeze")
local Looks = require("libs.looks")
local Nudge = require("libs.nudge")

local Decor = {}

local CELL, COLS, ROWS = 32, 30, 20

-- the sheets, as in build.py: the size of a cell and its origin
local SHEETS = {
  flora = { w = 96, h = 96, ox = 48, oy = 72, poses = 15 }, shelf = { w = 64, h = 56, ox = 16, oy = 10 },
  trail = { w = 72, h = 112, ox = 36, oy = 6 }, thorns = { w = 200, h = 200, ox = 100, oy = 100 }, blades = { w = 232, h = 232, ox = 116, oy = 116 },
  hanging = { w = 64, h = 72, ox = 32, oy = 10 }, bough = { w = 152, h = 112, ox = 76, oy = 22 },
  gates = { w = 144, h = 144, ox = 72, oy = 132 }, obstacles = { w = 176, h = 160, ox = 88, oy = 40 },
  windfall = { w = 240, h = 184, ox = 120, oy = 140 },
  ["obstacles-moves"] = { w = 176, h = 160, ox = 88, oy = 40 },
  stakes = { w = 72, h = 88, ox = 36, oy = 64 }, teasel = { w = 96, h = 112, ox = 48, oy = 56 }, pods = { w = 96, h = 64, ox = 48, oy = 20 }, cagehalves = { w = 128, h = 72, ox = 64, oy = 10 }, cutreeds = { w = 88, h = 88, ox = 44, oy = 44 },
  grove = { w = 192, h = 184, ox = 96, oy = 112, poses = 15 }, veil = { w = 112, h = 96, ox = 56, oy = 48 }, front = { w = 240, h = 340, ox = 120, oy = 170 },
}
-- How far a plant leans in each of its pictures, as in tools/spriteGen/kit.js: 0 upright, 1 in a gust, more when something runs into it,
-- minus to the left. Each is drawn anew, so nothing is sheared. The sheets without poses have four that lean more and more
local LEANS = { -3, -2.2, -1.5, -1, -0.75, -0.5, -0.25, 0, 0.25, 0.5, 0.75, 1, 1.5, 2.2, 3 }
local SWINGS = { -0.75, -0.56, -0.4, -0.28, -0.19, -0.13, -0.09, -0.06, -0.03, 0, 0.03, 0.06, 0.09, 0.13, 0.19, 0.28, 0.4, 0.56, 0.75 } -- the same for a pod: its angle
local SPLIT = 0.06 -- and a half of a cage is so much further open in each picture than in the last
-- plants: the first of their variants in the sheet, and how many there are
local FLORA = {
  T = { 0, 2 }, m = { 2, 2 }, o = { 4, 2 }, r = { 6, 2 }, f = { 8, 3 }, w = { 11, 3 }, g = { 14, 3 }, k = { 17, 2 }, h = { 19, 2 },
  edge = { 21, 2 }, cover = { 23, 3 },
}
local WILLOW = { f = { 26, 2 }, g = { 28, 3 }, edge = { 31, 2 }, cover = { 33, 3 } } -- the same, as they look in the Cradlewood
-- past the great tree: the same in flora-wilds, eighteen for each kit of libs/looks.lua
local WILD = { T = { 0, 1 }, m = { 1, 1 }, o = { 2, 1 }, r = { 3, 1 }, f = { 4, 2 }, w = { 6, 3 }, g = { 9, 3 }, k = { 12, 1 }, h = { 13, 1 }, edge = { 14, 2 }, cover = { 16, 2 } }
local TRAIL = { oak = { 3, 2 }, willow = { 0, 3 } }
local GATES = { Z = 0, X = 1, x = 1, J = 2, q = 3 }
local BOARD, THREADS = 4, 5
local POD, CAGE = 0, 4
-- what things hang from, by kit: silk, plaited grass, rush
local CORDS = { [0] = { 0.6, 0.56, 0.58 }, { 0.36, 0.5, 0.26 }, { 0.42, 0.46, 0.32 } }
local STEM = { { 0.16, 0.34, 0.24 }, { 0.32, 0.52, 0.32 } } -- what holds a shelf up from below, its dark and its light side
local SHELF = { oak = 0, willow = 5 }
local BARE = 10

Decor.LEANS = LEANS
local function load(name)
  local s = SHEETS[name]
  if not s then -- a sheet of the wilds, laid out in cells like the one it is named after
    local as = SHEETS[name:gsub("%-wilds$", "")]
    s = { w = as.w, h = as.h, ox = as.ox, oy = as.oy }
    SHEETS[name] = s
  end
  if not s.image then
    s.image, s.quads = love.graphics.newImage("sprites/places/" .. name .. ".png"), {}
    s.image:setFilter("nearest", "nearest")
    local w, h = s.image:getDimensions()
    for i = 0, w / s.w * h / s.h - 1 do s.quads[i] = love.graphics.newQuad(i * s.w % w, math.floor(i * s.w / w) * s.h, s.w, s.h, w, h) end
  end
  return s
end
Decor.load = load -- for what shouldn't wait until it is first seen

-- how many pictures of each plant a sheet has
function Decor.poses(sheet) return SHEETS[sheet] and SHEETS[sheet].poses or 4 end

-- which of a list of numbers, that go up, comes closest to v: 0 for the first
function Decor.nearest(list, v)
  local best = 1
  for i = 2, #list do if math.abs(list[i] - v) < math.abs(list[best] - v) then best = i end end
  return best - 1
end

local function hash(a, b, c)
  local v = math.sin(a * 127.1 + b * 311.7 + (c or 0) * 74.7) * 43758.5453
  return v - math.floor(v)
end

-- what the thorn cells of a pane are, by its spikes: emberthorn if it doesn't say
local SPIKES = { splinters = 27, cutgrass = 54 }

-- what a pane holds: under is drawn before the ground, over after it. at(c, r) gives a cell, looking into the panes around;
-- nil past the edge of the world
function Decor.place(p, at)
  local under, over = {}, {}
  local look = Looks[p.look or p.place]
  local leaf, kit = look.leaf, look.kit
  local wild = kit and "-wilds" or ""
  local wc, wr = p.gx * COLS, p.gy * ROWS
  local on -- the false wall (its cell) that what is put now grows on
  local function put(list, sheet, frame, x, y, more)
    local it = more or {}
    it.sheet, it.frame, it.x, it.y, it.seed, it.on = sheet, frame, x, y, (x + p.gx * COLS * CELL) * 0.013 + y * 0.007, on
    list[#list + 1] = it
  end
  local function rnd(c, r, s) return hash(c + wc, r + wr, s) end
  local function plant(list, kind, c, r, x, y, flip)
    local k = kit and WILD[kind] or leaf == "willow" and WILLOW[kind] or FLORA[kind]
    put(list, "flora" .. wild, ((kit or 0) * 18 + k[1] + math.floor(rnd(c, r, 1) * k[2])) * Decor.poses("flora" .. wild), x, y, { sway = true, flip = flip })
  end
  local function solid(c, r) local ch = at(c, r) return ch == nil or ch == "#" end
  local function thorny(c, r) for d = -1, 1 do if (Thorns.is(at(c + d, r) or "") or at(c + d, r) == "V") then return true end end end
  local function eachCell(fn) for r = 0, ROWS - 1 do for c = 0, COLS - 1 do
    on = p.raw and p.raw[r][c] == "7" and r * COLS + c or nil
    local dx, dy = Nudge.at(p.cells, p.nudges, c, r)
    fn(p.cells[r][c], c, r, (c + 0.5) * CELL + dx, (r + 1) * CELL + dy)
  end end on = nil end

  if leaf ~= "oak" and (leaf or look.trail) then eachCell(function(ch, c, r, x) -- hanging from the undersides, where there is room; in the oak it is the moss that does (libs/moss.lua)
    if ch == "#" and not solid(c, r + 1) and rnd(c, r, 2) < ((leaf == "willow" or leaf == "rush") and 0.42 or 0.2) then
      for d = 1, 4 do if (at(c, r + d) or "#") ~= "." then return end end
      local k = kit and { look.trail * 2, 2 } or TRAIL[leaf]
      put(under, "trail" .. wild, (k[1] + math.floor(rnd(c, r, 3) * k[2])) * 4, x, (r + 1) * CELL - 4, { sway = true, flip = rnd(c, r, 4) > 0.5 })
    end
  end) end
  eachCell(function(ch, c, r, x, y)
    if GATES[ch] then put(under, "gates", GATES[ch], x, y)
    elseif ch == "|" then put(under, "gates" .. wild, (kit and kit * 2 or THREADS) + (c + wc) % 2, x, y, { silk = true })
    elseif ch == "s" and type(p.signTexts[1]) == "string" then put(under, "gates", BOARD, x, y) -- not carved: the training room
    elseif ch == "c" then
      local top = r
      while not solid(c, top - 1) do top = top - 1 end
      put(under, "hanging", CAGE, x, y - 48, { alive = true, kit = kit, top = top * CELL - 8 })
    elseif ch == "i" then -- from the ground below, else out of a wall beside it (Room:build puts a fly's feet on it)
      local tip = y - 10
      for k = 1, 3 do if solid(c, r + k) then put(under, "bough" .. wild, (kit or 0) * 6 + k - 1, x, tip, { flip = rnd(c, r, 5) > 0.5 }) return end end
      for k = 1, 3 do for _, d in ipairs({ -1, 1 }) do
        if solid(c + d * k, r) then put(under, "bough" .. wild, (kit or 0) * 6 + 2 + k, x, tip, { flip = d > 0 }) return end
      end end
    end
  end)
  if leaf then eachCell(function(ch, c, r, x) -- on the ground: moss, now and then a shoot, and leaves over the corners
    if ch ~= "#" or solid(c, r - 1) or thorny(c, r - 1) then return end
    local y, above = r * CELL, at(c, r - 1)
    if rnd(c, r, 6) < 0.5 and solid(c - 1, r) and solid(c + 1, r) then plant(under, "cover", c, r, x, y, rnd(c, r, 7) > 0.5) end
    if above == "." and rnd(c, r, 8) < 0.12 and solid(c - 1, r) and solid(c + 1, r) then plant(under, "g", c, r, x, y, rnd(c, r, 9) > 0.5) end
    for d = -1, 1, 2 do
      if not solid(c + d, r) and not solid(c + d, r - 1) then plant(over, "edge", c, r, x + d * CELL / 2, y, d < 0) end
    end
  end) end
  eachCell(function(ch, c, r, x, y)
    if FLORA[ch] then plant(under, ch, c, r, x, y, ch ~= "T" and rnd(c, r, 10) > 0.5) end
  end)
  local function begins(c, r) return p.nudges ~= nil and p.nudges[r * COLS + c] ~= nil end -- a ledge right beside another
  if look.stalk then for r = 0, ROWS - 1 do for c = 0, COLS - 1 do -- what holds the shelves that hang in the air
    if p.cells[r][c] == "=" and (at(c - 1, r) ~= "=" or begins(c, r)) then
      local e, dx, dy = c, Nudge.at(p.cells, p.nudges, c, r)
      while at(e + 1, r) == "=" and not begins(e + 1, r) do e = e + 1 end
      if not solid(c - 1, r) and not solid(e + 1, r) then
        local up, k = look.stalk == "silk", r
        local d = up and -1 or 1
        while k + d >= 0 and k + d < ROWS and at(c, k + d) ~= "#" do k = k + d end
        local loose = not solid(c, k + d)
        for i, cc in ipairs(c == e and { c } or { c, math.min(e, COLS - 1) }) do
          local x = cc * CELL + (c == e and 16 or i == 1 and 20 or 12) + dx
          local lean = (rnd(cc, r, 14) - 0.5) * 24
          local foot, bend = (c + e + 1) * CELL / 2 + dx + (i * 2 - 3) * 4 + (rnd(c, r, 15) - 0.5) * 60, (rnd(cc, r, 16) - 0.5) * 44 -- from one root
          if up then under[#under + 1] = { vine = { x + lean, k * CELL - 8, x, r * CELL + 4 + dy, CORDS[kit], loose and "top" } }
          else for s = 1, 2 do under[#under + 1] = { vine = { x + s * 2, r * CELL + 4 + dy, foot + s * 2, (k + 1) * CELL + 6, STEM[s], loose and "foot", bend } } end end
        end
      end
    end
  end end end
  for r = 0, ROWS - 1 do
    for c = 0, COLS - 1 do if p.cells[r][c] == "=" then
      local dx, dy = Nudge.at(p.cells, p.nudges, c, r)
      local piece = (at(c - 1, r) ~= "=" or begins(c, r)) and 0 or (at(c + 1, r) ~= "=" or begins(c + 1, r)) and 4 or 1 + math.floor(rnd(c, r, 11) * 3)
      put(under, "shelf" .. wild, (kit and look.shelf * 5 or SHELF[leaf] or BARE) + piece, c * CELL + dx, r * CELL + dy)
    end end
  end
  for _, b in ipairs(Thorns.find(function(c, r) return p.cells[r] and p.cells[r][c] end, 0, COLS - 1, 0, ROWS - 1)) do
    -- shortcut: drawn up to three cells tall, like the tallest there are; draw a taller one if a layout ever has it
    local tall = (math.min(3, b.n) - 1) * 3 + (kit and look.spikes * 27 or SPIKES[p.spikes] or 0)
    local thorns = "thorns" .. wild
    for i = 0, b.len - 1 do
      local variant = math.floor(rnd(b.c + i, b.r + i, 12) * 3)
      local along = (i + 0.5) * CELL
      if b.ch == "^" then put(under, thorns, tall + variant, b.c * CELL + along, (b.r + 1) * CELL, { flip = rnd(i, b.c, 13) > 0.5 })
      elseif b.ch == "v" then put(under, thorns, 9 + tall + variant, b.c * CELL + along, b.r * CELL, { flip = rnd(i, b.c, 13) > 0.5 })
      elseif b.ch == ">" then put(under, thorns, 18 + tall + variant, b.c * CELL, b.r * CELL + along)
      else put(under, thorns, 18 + tall + variant, (b.c + 1) * CELL, b.r * CELL + along, { flip = true }) end
    end
  end
  for _, o in ipairs(p.obstacles or {}) do put(under, o.sheet, o.frame, o.x + o.w / 2, o.y) end -- the moving ones: libs/obstacle.lua
  return { under = under, over = over, wx = p.gx * COLS * CELL }
end

-- how far the breeze leans a plant as it passes, with a flutter of its own: 0 upright, 1 in a gust
local function blown(wx, seed) return Breeze.at(wx) * 0.8 + 0.12 + 0.14 * math.sin(Breeze.t * 3.1 + seed * 40) end
-- the same as one of the four pictures of a sheet without poses, 0..3
function Decor.lean(wx, seed) return math.max(0, math.min(3, math.floor(blown(wx, seed) * 4))) end

-- which of its 15 pictures a plant shows, 0..14, and how far that one leans. push: how far something pushes it over to the right, as a slope
function Decor.pose(wx, seed, push, flip)
  local by = math.max(-0.4, math.min(1.2, blown(wx, seed))) + (push or 0) * 8
  local i = Decor.nearest(LEANS, flip and -by or by)
  return i, LEANS[i + 1]
end

-- a spring pushed toward `to` (o.push, and its speed o.v): what makes a stalk give way, and tremble after
function Decor.spring(o, to, dt)
  o.v = (o.v + (to - o.push) * 150 * dt) * (1 - math.min(1, 7 * dt))
  o.push = math.max(-0.8, math.min(0.8, o.push + o.v * dt))
end

-- how the frog leans on what stands at x, y, half as wide and so tall: -1..1, or nil if it isn't there. player: nil if it can't touch anything
function Decor.pressed(player, x, y, half, tall)
  if not player then return end
  local dx, feet = player.x + player.w / 2 - x, player.y + player.h
  if math.abs(dx) > half + player.w / 2 or feet < y - tall or player.y > y then return end
  return math.abs(player.vx) > 30 and math.max(-1, math.min(1, player.vx / 260)) or (dx > 0 and -0.35 or 0.35)
end

-- the tongue's box if it hits this one, once for each attack
function Decor.struck(o, player, x, y, w, h)
  if not player then return end
  local tx, ty, tw, th = player:getTongueHitbox()
  if not tx or o.lastSwipe == player.swipeId or tx > x + w or tx + tw < x or ty > y + h or ty + th < y then return end
  o.lastSwipe = player.swipeId
  return tx, ty, tw, th
end

-- the plants of a pane give way to the frog and its tongue
function Decor.update(decor, dt, player)
  for _, list in ipairs({ decor.under, decor.over }) do for _, it in ipairs(list) do
    if it.sway and (it.push or player and math.abs(player.x - it.x) < 110) then
      it.push, it.v = it.push or 0, it.v or 0
      local foot = it.sheet:find("^trail") and it.y + 46 or it.y
      local by = Decor.pressed(player, it.x, foot, 8, 40)
      if Decor.struck(it, player, it.x - 9, foot - 42, 18, 42) then it.v = it.v + player.facing * 4 end
      Decor.spring(it, by and by * 0.28 or 0, dt)
      if not by and math.abs(it.push) + math.abs(it.v) < 0.004 then it.push = nil end
    end
  end end
end

-- from where it is tied to where it hangs
-- fade: "top" or "foot", the end that thins out over nothing, where there is nothing to hold it
Decor.CORDS = CORDS
-- bend: how far its middle stands off the straight line
function Decor.vine(x0, y0, x1, y1, color, fade, bend)
  local c = color or { 0.36, 0.27, 0.22 }
  for y = y0, y1, 2 do
    love.graphics.setColor(c[1], c[2], c[3], fade and math.min(1, (fade == "top" and y - y0 or y1 - y) / 160) or 1)
    local t = (y - y0) / math.max(1, y1 - y0)
    love.graphics.rectangle("fill", math.floor((x0 + (x1 - x0) * t + (bend or 0) * math.sin(t * math.pi)) / 2) * 2 - 1, y, 2, 2)
  end
  love.graphics.setColor(1, 1, 1)
end

-- roots grown across a door d (x, y, w, h), from above and below by turns. shut: how far, 0..1
function Decor.roots(d, shut)
  local lg, S = love.graphics, 2
  for i = 0, math.floor(d.w / 5) - 1 do
    local x = d.x + 1 + i * 5
    local len = d.h * math.min(1, shut * 1.25 - (i % 3) * 0.12)
    for k = 0, math.max(0, len), S do
      local y = i % 2 == 0 and d.y + k or d.y + d.h - k - S
      local xx = x + math.floor(math.sin(k * 0.07 + i * 1.8) * 3) * S
      lg.setColor(0.07, 0.05, 0.04) lg.rectangle("fill", xx - S, y, 5 * S, S)
      lg.setColor(0.36, 0.25, 0.16) lg.rectangle("fill", xx, y, 3 * S, S)
      lg.setColor(0.56, 0.41, 0.26) lg.rectangle("fill", xx, y, S, S)
    end
  end
  lg.setColor(1, 1, 1)
end

-- a branch of the wheel (libs/obstacle.lua), from its hub to a log
function Decor.spoke(x0, y0, x1, y1, color)
  local n = math.max(math.abs(x1 - x0), math.abs(y1 - y0)) / 2
  for pass = 1, 2 do
    if pass == 1 then love.graphics.setColor(0.12, 0.07, 0.125) else love.graphics.setColor(color or { 0.4, 0.27, 0.2 }) end
    for i = 0, n do love.graphics.rectangle("fill", math.floor(x0 + (x1 - x0) * i / n) - 4 + pass, math.floor(y0 + (y1 - y0) * i / n) - 4 + pass, 8 - 2 * pass, 8 - 2 * pass) end
  end
  love.graphics.setColor(1, 1, 1)
end

local part
-- one frame of a sheet, its origin at x, y. push: how far it leans over, as a slope; high: draw only so much of it above y
function Decor.sprite(sheet, frame, x, y, flip, angle, push, size, high)
  size = size or 1
  local s = load(sheet)
  if high and high < s.oy then
    local qx, qy = s.quads[frame]:getViewport()
    part = part or love.graphics.newQuad(0, 0, 1, 1, 1, 1)
    part:setViewport(qx, qy + s.oy - high, s.w, s.h - s.oy + high, s.image:getDimensions())
    love.graphics.draw(s.image, part, math.floor(x + 0.5) - s.ox, math.floor(y + 0.5) - high)
    return
  end
  love.graphics.draw(s.image, s.quads[frame], math.floor(x + 0.5), math.floor(y + 0.5), angle or 0, flip and -size or size, size, s.ox, s.oy, (push or 0) * (flip and -1 or 1))
end

-- the lit pod (libs/lantern.lua) and the cage of roots (also libs/tock.lua), hanging from x, y; their lights move with time
function Decor.pod(x, y, seed, angle, kit)
  local light = math.floor(Breeze.t * 5 + seed) % 4
  if kit then Decor.sprite("hanging-wilds", kit * 8 + POD + light, x, y, false, angle)
  else Decor.sprite("pods", Decor.nearest(SWINGS, angle) * 4 + light, x, y) end
end
function Decor.cage(x, y, seed, top, kit)
  if top then Decor.vine(x, top, x, y, CORDS[kit]) end
  Decor.sprite(kit and "hanging-wilds" or "hanging", (kit or 0) * 8 + CAGE + math.floor(Breeze.t * 5 + seed) % 4, x, y)
end

-- one side (-1 the left, 1 the right) of such a cage, turned outward by angle about where it hangs: see libs/kept.lua
function Decor.cageHalf(side, x, y, angle)
  Decor.sprite("cagehalves", (side > 0 and 16 or 0) + math.max(0, math.min(15, math.floor(angle / SPLIT + 0.5))), x, y)
end

local function torn(it, solids)
  for _, s in ipairs(solids) do if s.torn and it.x > s.x and it.x < s.x + s.w and it.y > s.y and it.y <= s.y + s.h then return true end end
end

-- list: a pane's under or over. solids: the pane's, whose torn silk isn't drawn
-- the mouth of a tunnel in the wall behind, around x, y: dark, with a worn rim that catches the light from above
function Decor.mouth(x, y)
  local lg = love.graphics
  for j = -36, 34, 2 do
    local wide = math.sqrt(math.max(0, 1 - (j / 29) ^ 2)) * 34 + 1.5 * math.sin(j * 0.25 + x)
    local out = math.sqrt(math.max(0, 1 - (j / 37) ^ 2)) * 44
    local function row(w, r, g, b) w = math.floor(w / 2) * 2 lg.setColor(r, g, b) lg.rectangle("fill", x - w, y + j, 2 * w, 2) end
    if j < 0 then row(out, 0.85, 0.7, 0.58) else row(out, 0.5, 0.4, 0.38) end
    if math.abs(j) < 34 then row(out - 4, 0.42, 0.32, 0.3) end
    if math.abs(j) < 31 then row(wide + 3, 0.2, 0.15, 0.17) end
    if math.abs(j) < 29 then row(wide, 0.02, 0.015, 0.03) end
  end
  lg.setColor(1, 1, 1)
end

-- areas: the pane's (libs/room.lua); what grows on a false wall goes with it
function Decor.draw(decor, list, solids, areas)
  for _, it in ipairs(decor[list]) do
    love.graphics.setColor(1, 1, 1, it.on and areas and 1 - areas[it.on].k or 1)
    if it.silk and solids and torn(it, solids) then -- gone
    elseif it.mouth then Decor.mouth(it.mouth[1], it.mouth[2])
    elseif it.vine then Decor.vine(unpack(it.vine))
    elseif it.alive then Decor.cage(it.x, it.y, it.seed, it.top, it.kit)
    elseif it.sway and Decor.poses(it.sheet) == #LEANS then
      Decor.sprite(it.sheet, it.frame + Decor.pose(it.x + decor.wx, it.seed, it.push, it.flip), it.x, it.y, it.flip)
    else Decor.sprite(it.sheet, it.frame + (it.sway and Decor.lean(it.x + decor.wx, it.seed) or 0), it.x, it.y, it.flip, 0, it.push and it.push * (it.sheet:find("^trail") and 1 or -1)) end
  end
  love.graphics.setColor(1, 1, 1)
end

return Decor

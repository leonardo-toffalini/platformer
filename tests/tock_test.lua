-- Tock's fight (libs/tock.lua), played by the real frog with a single jump: whoever gives the answers of concept/bosses/hollow.md
-- wins, and whoever only stands, jumps or backs off doesn't. TOCK=1 luajit tests/run.lua prints how the fights went.
local Player, Input, Tock, Sound = require("libs.player"), require("libs.input"), require("libs.tock"), require("libs.sound")
local graphics, play, random, real = love.graphics, Sound.play, love.math.random, {}
love.math.random = math.random -- another test may have left its own
local thing = setmetatable({}, { __index = function() return function() return 4000, 4000 end end })
love.graphics = setmetatable({}, { __index = function() return function() return thing end end })
love.filesystem.load = loadfile
Sound.play = function() end
for _, f in ipairs({ "down", "pressed", "axisX", "axisY" }) do real[f] = Input[f] end
local held, before = {}, {}
Input.down = function(a) return held[a] or false end
Input.pressed = function(a) return held[a] and not before[a] or false end
Input.axisX = function() return held.x or 0 end
Input.axisY = function() return 0 end

local DT = 1 / 60
local ARENA = { x0 = 64, x1 = 864, floor = 480, wake = 794, exit = 464 }
local function touching(p, x, y, w, h) return p.x < x + w and p.x + p.w > x and p.y < y + h and p.y + p.h > y end

local function room()
  local f = { solids = { { x = 0, y = 480, w = 960, h = 160 }, { x = 0, y = 0, w = 64, h = 480 }, { x = 864, y = 0, w = 96, h = 480 } }, t = 0, lost = 0, by = {} }
  f.tock = setmetatable({ home = { x = 272, y = 480 }, door = { x = 864, y = 320, w = 32, h = 96 }, arena = ARENA, w = 104, h = 46,
    cageSpots = { { x = 272, y = 128 }, { x = 144, y = 160 }, { x = 752, y = 160 }, { x = 240, y = 224 }, { x = 656, y = 256 }, { x = 784, y = 288 } } }, { __index = Tock })
  f.tock:reset()
  f.frog = Player(700, 452)
  f.frog:setAbilities({})
  held, before = {}, {}
  return f
end

-- one step, as main.lua does it
local function step(f, does)
  before, held = held, {}
  if does then does(f, held) end
  local p, k = f.frog, f.tock
  p:update(f.solids, DT)
  k:update(f.solids, DT, p)
  f.t = f.t + DT
  local x, y, w, h = p:getTongueHitbox()
  local function hurt(from) if p:hurt(from) then p:loseHealth() f.lost = f.lost + 1 f.by[#f.by + 1] = (from == k:middle() and k.state or "cage") .. (k.chained and "+" or "") .. (" %.2f"):format(k.t) k:stung() end end
  if x and k:isSolidToPlayer() and k.lastSwipe ~= p.swipeId and touching({ x = x, y = y, w = w, h = h }, k.x, k.y, k.w, k.h) then
    k.lastSwipe = p.swipeId
    f.said = k:hit(p)
    if f.said then p:tongueHit(k:middle(), k.y, true) end
  elseif k:isSolidToPlayer() and not k:isHarmless() and k:hurts(p) then hurt(k:middle()) end
  local cage = k:cageHits(p.x, p.y, p.w, p.h)
  if cage then hurt(cage.x) end
end

-- the answers
local function answers(f, h)
  local p, k = f.frog, f.tock
  local px, mid, st = p.x + 13, k:middle(), k.state
  local gap, toward = math.abs(px - mid) - 65, px < mid and 1 or -1
  local cage
  for _, c in ipairs(k.cages) do if (c.state == "shake" or c.state == "fall") and math.abs(c.x - px) < 45 then cage = c end end
  local function poke() if gap < 45 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end end
  if st == "sleep" then h.x = 1
  elseif st == "charge" then h.jump = p.grounded and gap < 85 or p.vy < 0
  elseif st == "tossTell" or st == "toss" then if k.t > 0.3 and gap < 110 then h.x = -toward end
  elseif st == "rise" or st == "hang" or st == "slam" or st == "coil" or st == "bent" then
    if st == "coil" or st == "bent" then f.way = gap < 20 and -toward or 0 -- not through him: he isn't soft yet
    elseif st == "rise" and k.t < 0.03 or not f.way or f.way == 0 then f.way = px < 464 and 1 or -1 end
    if st == "slam" or st == "hang" and k.t > 0.27 then -- the shadow has stopped: not under it
      f.way = px < (k.goal and k.goal + 52 or mid) and -1 or 1
      if px < 150 then f.way = 1 elseif px > 778 then f.way = -1 end
    end
    h.x = f.way
  elseif st == "back" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif k:isHarmless() and st ~= "wake" and st ~= "flip" then poke()
  elseif st == "gap" and gap < 25 then h.x = -toward end
  if cage and st ~= "charge" then h.x = px < cage.x and -1 or 1 if px < 130 then h.x = 1 elseif px > 800 then h.x = -1 end end
end

local function fight(does, limit)
  local f = room()
  while f.tock.state ~= "dead" and f.frog.hp > 0 and f.t < (limit or 240) do step(f, does) end
  return f
end

-- the break: every 8 health a plate, on his back and harmless, then up again
local f = room()
f.tock.met = true
step(f)
f.frog.x = 600
f.tock:go("open") f.tock.move = "toss"
f.frog.attackKind = "poke"
for i = 1, 7 do assert(f.tock:hit(f.frog) == true and f.tock.plates == 3, "seven pokes only wound him, at " .. i) end
f.frog.hp = 2
assert(f.tock:hit(f.frog) == "heavy" and f.tock.plates == 2 and f.tock.state == "flip", "the eighth turns him over")
while f.tock.state == "flip" do step(f) end
assert(f.tock.state == "back" and f.tock:isHarmless() and f.tock.light, "he lies there, and a light comes loose when the frog is hurt")
f.frog.x = f.tock.light.x - 13
f.frog.y = 452
step(f)
assert(f.frog.hp == 3 and not f.tock.light, "swallowing the light heals one")
f.tock.move = "hop"
f.tock:turnOver(f.frog)
while f.tock.state == "flip" do step(f) end
assert(not f.tock.light, "no light for a frog that isn't hurt")
while f.tock.state == "back" do step(f) end
assert(f.tock.state == "bent" and f.tock.move == "slam", "he gets up with a slam")

-- a wall close behind the frog stops his charge, open floor doesn't; and he never hops with no room to land
for _, c in ipairs({ { 700, "open" }, { 800, "dazed" } }) do
  f = room()
  f.frog.x, f.tock.x, f.tock.move = c[1], 400, "charge"
  f.frog.invuln = 99
  f.tock:start("charge") f.tock.after = nil
  if c[1] == 700 then f.frog.x = 560 end
  while f.tock.state == "chargeTell" or f.tock.state == "charge" do step(f) end
  assert(f.tock.state == c[2], "a charge should end in " .. c[2] .. ", got " .. f.tock.state)
end
f.tock.x, f.frog.x = 500, 800
assert(not f.tock:fits("hop", f.frog), "no hop against a wall")

-- after hurting the frog he waits, and a beaten Tock can't be hit
f = room()
f.tock.met = true
f.tock:stung() f.tock:go("gap")
for _ = 1, 50 do step(f) end
assert(f.tock.state == "gap", "he lets a hurt frog get up")
f.tock.hp = 1
assert(f.tock:hit(f.frog) == "heavy" and f.tock.hp == 0 and not f.tock:hit(f.frog), "the last blow is the last")
f.tock:reset()
assert(f.tock.hp == 56 and f.tock.plates == 3 and f.tock.met, "a new try starts whole, but he has greeted you already")

-- whole fights
local show, wins, lost, time, seen = os.getenv("TOCK"), 0, 0, 0, {}
local start = Tock.start
Tock.start = function(self, m, chained) seen[m .. (chained and "+" or "")] = (seen[m .. (chained and "+" or "")] or 0) + 1 return start(self, m, chained) end
local N = 40
for seed = 1, N do
  math.randomseed(seed)
  f = fight(answers)
  if f.tock.state == "dead" then wins = wins + 1 end
  if show then print(seed, f.tock.state, "health " .. f.tock.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
  lost, time = lost + f.lost, time + f.t
end
if show then for m, n in pairs(seen) do print(m, n) end print("wins", wins, "lights lost each", lost / N, "seconds each", time / N) end
assert(wins == N and lost <= N / 2, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 45 and time / N < 75, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "charge", "toss", "hop", "slam", "hop+", "slam+" }) do assert(seen[m], "he never does: " .. m) end

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  jumping = function(g, h) h.jump = g.t % 0.7 < 0.3 h.attack = g.t % 0.4 < 0.05 end,
  ["backing off"] = function(g, h) h.x = g.frog.x + 13 < g.tock:middle() and -1 or 1 end,
}) do
  for seed = 1, 10 do
    math.randomseed(seed)
    f = room()
    while f.tock.state == "sleep" do step(f, function(_, h) h.x = 1 end) end
    while f.frog.hp > 0 and f.tock.state ~= "dead" and f.t < 120 do step(f, does) end
    if show then print(habit, "lost " .. f.lost, "health " .. f.tock.hp, ("%.0f s"):format(f.t)) end
    assert(f.frog.hp == 0, habit .. " should lose")
  end
end

Tock.start = start
love.graphics, love.filesystem.load, Sound.play, love.math.random = graphics, nil, play, random
for name, was in pairs(real) do Input[name] = was end

-- Tock's fight (libs/tock.lua), played by the real frog with a single jump: whoever gives the answers of concept/bosses/hollow.md
-- wins, and whoever only stands, jumps or backs off doesn't. TOCK=1 luajit tests/run.lua prints how the fights went.
local Tock, F = require("libs.tock"), require("tests.fight")
F.begin()
local step = F.step

local ARENA = { x0 = 64, x1 = 864, floor = 480, wake = 794, exit = 464 }

local function room()
  local f = { solids = { { x = 0, y = 480, w = 960, h = 160 }, { x = 0, y = 0, w = 64, h = 480 }, { x = 864, y = 0, w = 96, h = 480 } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 272, y = 480 }, door = { x = 864, y = 320, w = 32, h = 96 }, arena = ARENA, w = 104, h = 46,
    cageSpots = { { x = 272, y = 128 }, { x = 144, y = 160 }, { x = 752, y = 160 }, { x = 240, y = 224 }, { x = 656, y = 256 }, { x = 784, y = 288 } } }, { __index = Tock })
  f.boss:reset()
  f.frog = F.frog(700, 452, {})
  return f
end

-- the answers
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st = p.x + 13, k:middle(), k.state
  local gap, toward = math.abs(px - mid) - 65, px < mid and 1 or -1
  local cage
  for _, c in ipairs(k.cages) do if (c.state == "shake" or c.state == "fall") and math.abs(c.x - px) < 45 then cage = c end end
  local function poke() if gap < 45 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end end
  if st == "sleep" then h.x = 1
  elseif st == "charge" then h.jump = p.grounded and gap < 85 or p.vy < 0
  elseif st == "tossTell" or st == "toss" then if k.t > 0.25 and gap < 110 then h.x = -toward end
  elseif st == "climb" or st == "dive" or st == "coil" or st == "bent" then
    if st == "coil" or st == "bent" then f.way = gap < 20 and -toward or 0 -- not through him: he isn't soft yet
    elseif st == "climb" and k.t < 0.03 or not f.way or f.way == 0 then f.way = px < 464 and 1 or -1 end
    if st == "dive" or k.locked and st == "climb" then -- the seal has stopped: not on it
      f.way = px < k.mark and -1 or 1
      if px < 150 then f.way = 1 elseif px > 778 then f.way = -1 end
    end
    h.x = f.way
  elseif st == "tollTell" then if gap < 90 then h.x = -toward end
  elseif st == "keys" or k.keys[1] then -- never stops, clears the spot a key is meant for, and turns before the walls
    if st == "keys" and k.t < 0.03 or not f.way or f.way == 0 then f.way = px < 464 and 1 or -1 end
    if k.keys[1] and k.keys[1].toX then f.way = px < k.keys[1].toX and -1 or 1 end
    if px < 150 then f.way = 1 elseif px > 778 then f.way = -1 end
    h.x = f.way
  elseif st == "back" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif k:isHarmless() and st ~= "wake" and st ~= "flip" then poke()
  elseif st == "gap" and gap < 25 then h.x = -toward end
  for _, w in ipairs(k.waves) do -- over the marks on the floor
    local d = (px - w.x) * w.dir
    if d > -30 and d < 75 then h.jump = p.grounded or p.vy < 0 end
  end
  if cage and st ~= "charge" then h.x = px < cage.x and -1 or 1 if px < 130 then h.x = 1 elseif px > 800 then h.x = -1 end end
end

local function fight(does, limit)
  local f = room()
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < (limit or 240) do step(f, does) end
  return f
end

-- the break: every 8 health a plate, on his back and harmless, then up again
local f = room()
f.boss.met = true
step(f)
f.frog.x = 600
f.boss:go("open") f.boss.move = "toss"
f.frog.attackKind = "poke"
for i = 1, 7 do assert(f.boss:hit(f.frog) == true and f.boss.plates == 3, "seven pokes only wound him, at " .. i) end
f.frog.hp = 2
assert(f.boss:hit(f.frog) == "heavy" and f.boss.plates == 2 and f.boss.state == "flip", "the eighth turns him over")
while f.boss.state == "flip" do step(f) end
assert(f.boss.state == "back" and f.boss:isHarmless() and f.boss.light, "he lies there, and a light comes loose when the frog is hurt")
f.frog.x = f.boss.light.x - 13
f.frog.y = 452
step(f)
assert(f.frog.hp == 3 and not f.boss.light, "swallowing the light heals one")
f.boss.move = "hop"
f.boss:turnOver(f.frog)
while f.boss.state == "flip" do step(f) end
assert(not f.boss.light, "no light for a frog that isn't hurt")
while f.boss.state == "back" do step(f) end
assert(f.boss.state == "bent" and f.boss.move == "dive", "he gets up with a dive")

-- a dive is one curve: he never stands still in the air, nor jumps from one place to another
f = room()
f.boss.met = true
step(f)
f.frog.invuln = 99
for _, bare in ipairs({ false, true }) do
  for _, m in ipairs({ "dive", "keys" }) do
    f.boss.x, f.boss.y, f.boss.plates = 300, 434, bare and 0 or 3
    f.boss:start(m) f.boss.after = nil
    local flown = 0
    while f.boss.state ~= "open" do
      local x, y = f.boss.x, f.boss.y
      step(f, function(_, h) h.x = f.t % 1 < 0.5 and 1 or -1 end)
      if f.boss.FLYING[f.boss.state] then
        flown = flown + 1
        local d = math.sqrt((f.boss.x - x) ^ 2 + (f.boss.y - y) ^ 2) * 60
        assert(d < 2300 and (d > 30 or flown < 3), ("%s: %.0f px/s in the air"):format(m, d))
      end
    end
    assert(flown > 30, "he should fly")
  end
end

-- walking away from the seal, or on under his keys, isn't enough: both end where the frog is going. Turning round when they settle is
for _, c in ipairs({ { "dive", 3 }, { "dive", 0 }, { "keys", 3 }, { "keys", 0 } }) do
  for _, turns in ipairs({ false, true }) do
    f = room()
    f.boss.met = true
    step(f)
    f.boss.plates, f.boss.x, f.frog.x = c[2], 72, 230
    f.boss:start(c[1]) f.boss.after = nil
    local way = 1
    while (f.boss.state ~= "open" or f.boss.keys[1]) and f.frog.hp == 3 do
      if turns and (f.boss.state == "climb" and f.boss.locked or f.boss.keys[1] and f.boss.keys[1].leads and f.boss.keys[1].toX) then way = -1 end
      step(f, function(_, h) h.x = way end)
    end
    assert((f.frog.hp == 3) == turns, ("%s with %d plates, %s: %d lights left"):format(c[1], c[2], turns and "turning" or "walking on", f.frog.hp))
  end
end

-- a break puts out his magic
f.boss.keys, f.boss.waves = { { x = 1, y = 1 } }, { { x = 1 } }
f.boss:turnOver(f.frog)
assert(#f.boss.keys == 0 and #f.boss.waves == 0, "nothing of his flies on while he lies there")

-- a wall close behind the frog stops his charge, open floor doesn't; and he never hops with no room to land
for _, c in ipairs({ { 700, "open" }, { 800, "dazed" } }) do
  f = room()
  f.frog.x, f.boss.x, f.boss.move = c[1], 400, "charge"
  f.frog.invuln = 99
  f.boss:start("charge") f.boss.after = nil
  if c[1] == 700 then f.frog.x = 560 end
  while f.boss.state == "chargeTell" or f.boss.state == "charge" do step(f) end
  assert(f.boss.state == c[2], "a charge should end in " .. c[2] .. ", got " .. f.boss.state)
end
f.boss.x, f.frog.x = 500, 800
assert(not f.boss:fits("hop", f.frog), "no hop against a wall")

-- after hurting the frog he waits, and a beaten Tock can't be hit
f = room()
f.boss.met = true
f.boss:stung() f.boss:go("gap")
for _ = 1, 45 do step(f) end
assert(f.boss.state == "gap", "he lets a hurt frog get up")
f.boss.hp = 1
assert(f.boss:hit(f.frog) == "heavy" and f.boss.hp == 0 and not f.boss:hit(f.frog), "the last blow is the last")
f.boss:reset()
assert(f.boss.hp == 56 and f.boss.plates == 3 and f.boss.met, "a new try starts whole, but he has greeted you already")

-- whole fights
local show, wins, lost, time, seen = os.getenv("TOCK"), 0, 0, 0, {}
local start = Tock.start
Tock.start = function(self, m, chained) seen[m .. (chained and "+" or "")] = (seen[m .. (chained and "+" or "")] or 0) + 1 return start(self, m, chained) end
local N = 40
for seed = 1, N do
  math.randomseed(seed)
  f = fight(answers)
  if f.boss.state == "dead" then wins = wins + 1 end
  if show then print(seed, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
  lost, time = lost + f.lost, time + f.t
end
if show then for m, n in pairs(seen) do print(m, n) end print("wins", wins, "lights lost each", lost / N, "seconds each", time / N) end
assert(wins == N and lost <= N / 2, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 45 and time / N < 75, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "charge", "toss", "hop", "toll", "keys", "dive", "hop+", "dive+" }) do assert(seen[m], "he never does: " .. m) end

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  jumping = function(g, h) h.jump = g.t % 0.7 < 0.3 h.attack = g.t % 0.4 < 0.05 end,
  ["backing off"] = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and -1 or 1 end,
}) do
  for seed = 1, 10 do
    math.randomseed(seed)
    f = room()
    while f.boss.state == "sleep" do step(f, function(_, h) h.x = 1 end) end
    while f.frog.hp > 0 and f.boss.state ~= "dead" and f.t < 120 do step(f, does) end
    if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
    assert(f.frog.hp == 0, habit .. " should lose")
  end
end

Tock.start = start
F.done()

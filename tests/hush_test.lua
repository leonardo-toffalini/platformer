-- Hush's fight (libs/hush.lua), played by the real frog with the double jump: whoever gives the answers of
-- concept/bosses/cradlewood.md wins, and whoever only stands, jumps or backs off doesn't.
-- HUSH=1 luajit tests/run.lua prints how the fights went.
local Hush, Cradle, F = require("libs.hush"), require("libs.cradle"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 64, x1 = 896, floor = 480, wake = 174 }

local function room()
  local f = { solids = { { x = 0, y = 480, w = 960, h = 160 }, { x = 0, y = 0, w = 64, h = 320 }, { x = 896, y = 0, w = 64, h = 480 } }, t = 0, lost = 0, by = {} }
  f.boss = Hush({ x = 496, y = 480 }, nil, { x = 32, y = 320, w = 32, h = 160 }, ARENA, { Cradle(272, 224, 384, 32, 64), Cradle(688, 224, 384, 32, 64) })
  f.frog = F.frog(90, 452, { "doubleJump" })
  return f
end

-- walking, and over the holes; stay: not over them
local function go(f, h, dir, stay)
  local p, px = f.frog, f.frog.x + 13
  h.x = dir
  for _, o in ipairs(f.boss.holes) do
    local near = dir > 0 and o.x - px or px - o.x - 96
    if near > -96 and near < 24 and p.grounded then
      if stay then h.x = near < 10 and -dir or 0 else h.jump, f.leap = true, dir end
    elseif near > -110 and near < 45 and not p.grounded then h.x = px < o.x + 48 and -1 or 1 end -- in the air: back to where the floor is
  end
end
local function to(f, h, x, stay) if math.abs(x - f.frog.x - 13) > 8 then go(f, h, x > f.frog.x + 13 and 1 or -1, stay) end end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, st = p.x + 13, k.state
  local gap, toward = k:gapTo(p), px < k:middle() and 1 or -1
  local dash = k.T[st:gsub("Tell", "")] -- how long until a dash gets here
  local eta = type(dash) == "table" and ((st:find("Tell") and dash.tell * k:pace() - k.t or 0) + math.max(0, gap - (st:find("Tell") and 50 or 0)) / 700)
  if p.grounded then f.jumped, f.leap = 0, nil else f.jumped = (f.jumped or 0) + F.DT end
  local function poke() if gap < 42 and (p.grounded or #k.holes == 0) then if p.facing ~= toward and p.grounded then h.x = toward end h.attack = f.t % 0.1 < 0.05 else go(f, h, toward, (st == "back" and 2.2 or k:openFor()) - k.t < 0.9) end end
  for _, o in ipairs(k.holes) do if o.t < 0.7 and px > o.x - 20 and px < o.x + 116 then go(f, h, px < o.x + 48 and -1 or 1) return end end
  if f.leap then -- on the way over a hole
    h.x, h.jump = f.leap, p.vy < 0
    for _, o in ipairs(k.holes) do 
      local lands = px + f.leap * 260 * (452 - p.y) / 640
      if p.vy > 300 and p.y > 370 and lands > o.x - 6 and lands < o.x + 102 then h.jump = true end
    end
    return
  end
  if st == "sleep" then h.x = 1
  elseif st == "way" and k.arrive == "highTell" or st == "highTell" or st == "high" then -- under her, away from where she lands
    local from = st == "way" and k.to[1] or k.dir > 0 and 64 or 896
    local x = from < 480 and 150 or 810
    to(f, h, x, true)
  elseif st == "lowTell" and (px - k:middle()) * k.dir < 160 then to(f, h, k:middle() + k.dir * 20, true) -- close under her
  elseif st == "low" then
    if (px - k:middle()) * k.dir > 60 or not p.grounded then
      h.jump = p.grounded and gap < 120 and k.by > 420 or p.vy < 0 and f.jumped < 0.3 or f.jumped > 0.33 and f.jumped < 0.6
    end
  elseif st:find("haul") or st:find("scuttle") then h.jump = p.grounded and (px - k:middle()) * k.dir > 0 and eta < 0.13 or p.vy < 0
  elseif st == "way" and k.arrive == "swingTell" or st == "swingTell" or st == "swing" then to(f, h, px < 480 and 205 or 755)
  elseif st == "clawsTell" or st == "claws" then if k.t > 0.25 and gap < 105 then go(f, h, -toward, true) end
  elseif st == "letgoTell" or st == "letgo" then if (k.t > 0.33 or st == "letgo") and math.abs(px - k:middle()) < 90 then go(f, h, px < 130 and 1 or px > 830 and -1 or -toward) end
  elseif st == "back" and k.light and k.t < 1.7 then to(f, h, k.light.x)
  elseif st == "hold" then
    local c = k.cradles[1]
    if math.abs(px - c.cx + 45) > 10 then to(f, h, c.cx - 45) elseif p.facing < 0 then h.x = 1 else h.jump = f.t % 0.9 < 0.4 h.attack = f.t % 0.2 < 0.1 end
  elseif st == "open" or st == "back" then poke()
  elseif st == "gap" and gap < 40 then go(f, h, -toward, true) end
end

local function fight(does, draw)
  local f = room()
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < 240 do
    if draw then f.boss:draw() end
    step(f, does)
    if draw then f.boss:draw() end
    local px, ok = f.frog.x + 13, f.frog.grounded
    for _, o in ipairs(f.boss.holes) do if px > o.x - 60 and px < o.x + 156 then ok = false end end
    if ok then f.safe = px end
  end
  return f
end

local show, wins, lost, time, seen, why = os.getenv("HUSH"), 0, 0, 0, {}, {}
local start = Hush.start
Hush.start = function(self, m, chained) local n = m .. (chained and "+" or "") seen[n] = (seen[n] or 0) + 1 return start(self, m, chained) end
local N = 40
for seed = 1, N do
  math.randomseed(seed)
  local f = fight(answers, seed == 1)
  if f.boss.state == "dead" then wins = wins + 1 end
  if show then print(seed, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), #f.boss.holes .. " holes", table.concat(f.by, ", ")) end
  for _, w in ipairs(f.by) do w = w:gsub(" .*", "") why[w] = (why[w] or 0) + 1 end
  lost, time = lost + f.lost, time + f.t
end
if show then
  for m, n in pairs(seen) do print(m, n) end
  for w, n in pairs(why) do print("hurt by " .. w, n) end
  print("wins", wins, "lights lost each", lost / N, "seconds each", time / N)
end
assert(wins == N and lost <= N / 2, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 55 and time / N < 95, ("a clean fight should take a bit over a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "crossing", "haul", "swing", "claws", "scuttle", "letgo", "haul+", "scuttle+" }) do assert(seen[m], "she never does: " .. m) end
Hush.start = start

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  jumping = function(g, h) h.jump = g.t % 0.7 < 0.3 h.attack = g.t % 0.4 < 0.05 end,
  ["backing off"] = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and -1 or 1 end,
}) do
  for seed = 1, 10 do
    math.randomseed(seed)
    local f = fight(function(g, h) if g.boss.state == "sleep" then h.x = 1 else does(g, h) end end)
    if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
    assert(f.frog.hp == 0, habit .. " should lose")
  end
end

-- the breaks: three layers of the bag, and half as big without it
math.randomseed(1)
local f = room()
local k, p = f.boss, f.frog
k:go("gap")
p.x, p.attackKind, p.invuln = 700, "poke", 1e9
for layer = 2, 0, -1 do
  for i = 1, 5 do assert(k:hit(p) == true, "five pokes only wound her, at " .. i) end
  p.hp = 2
  assert(k:hit(p) == "heavy" and k.layers == layer, "the sixth takes a layer")
  local before = k.hp
  while k.state ~= "back" do step(f) end
  assert(k.light and k:safeX(k.light.x) == k.light.x, "a light comes loose, and not over a hole")
  k:hit(p)
  assert(k.hp == before - 1 and k.toBreak == 6, "a hit in a break hurts, and doesn't count toward the next")
  while k.state == "back" do step(f) end
  -- the next low crossing tears the floor, with a warning
  k:start("crossing")
  while k.state ~= "open" and k.state ~= "scuttleTell" do step(f) end
  assert(#k.holes == 3 - layer and k.holes[#k.holes].t < 0.1, "one hole for each break")
  for _ = 1, 50 do step(f) end
  local o = k.holes[#k.holes]
  for _, s in ipairs(f.solids) do assert(not (s.y == 480 and s.x < o.x + 48 and s.x + s.w > o.x + 48), "no floor over the hole") end
  k:go("gap")
end
step(f)
assert(k:fast() and k.w < 100, "out of the bag she is smaller")

-- she ties what the frog let down, going over it
k.cradles[1]:hit(p)
step(f)
k:start("crossing")
while k.state ~= "lowTell" do step(f) end
step(f)
assert(not k.cradles[1].open, "the cradle is tied again")
for _, s in ipairs(f.solids) do assert(s ~= k.cradles[1].solid, "and can't be stood on") end

-- the end: no last blow, and nothing but the knot ends it
k:go("gap")
while not k:beaten() do k:hit(p) end
while k.state ~= "hold" do step(f) end
assert(not k:hit(p), "hitting her does nothing any more")
for _ = 1, 300 do step(f) end
assert(k.dir == 1 and k.state == "hold" and k:isHarmless(), "she waits")
k.cradles[1]:hit(p)
while k.state ~= "dead" do step(f) end
assert(k.justDied, "her light is left")
k:release()
for _ = 1, 60 do step(f) end
assert(k.cradles[2].open and not k.wall, "the cradles and the door open")
k:reset()
assert(k.hp == 48 and k.layers == 3 and #k.holes == 0 and not k.cradles[1].open and k.cradles[1].cx == 272, "a new try starts whole")
F.done()

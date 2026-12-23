-- Latch's fight (libs/latch.lua), played by the real frog with a single jump: whoever gives the answers of
-- concept/bosses/hollow.md wins, and whoever only stands, jumps, backs off or chases doesn't. LATCH=1 luajit tests/run.lua prints how they went.
local Latch, F = require("libs.latch"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 96, x1 = 864, floor = 512, top = 160, wake = 206 }

local function room()
  local f = { solids = { { x = 0, y = 512, w = 960, h = 128 }, { x = 0, y = 0, w = 96, h = 512 }, { x = 864, y = 0, w = 96, h = 512 }, { x = 0, y = 0, w = 960, h = 160 } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 592, y = 512 }, door = { x = 64, y = 416, w = 32, h = 96 }, arena = ARENA, w = 90, h = 46 }, { __index = Latch })
  f.boss:reset()
  f.frog = F.frog(150, 484, {})
  return f
end

-- the answers
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st, a = p.x + 13, k:middle(), k.state, k.arena
  local gap, toward = math.abs(px - mid) - 58, px < mid and 1 or -1
  local function off(x) -- not there: to the side with more room
    if math.abs(px - x) < 75 then
      if not f.way then f.way = px < x and -1 or 1 if x < a.x0 + 100 then f.way = 1 elseif x > a.x1 - 100 then f.way = -1 end end
      h.x = f.way
    else f.way = nil end
  end
  if st == "sleep" then h.x = 1
  elseif st == "hall" then h.jump = p.grounded and math.abs(px - mid) < 150 and (px - mid) * k.dir > 0 or p.vy < 0
  elseif st == "hatchTell" or st == "hatch" then if k.gate and (st == "hatch" or k.t > k.T.hatch.tell * k:pace() * 0.6) then off(k.gate.x) end
  elseif st == "traps" and k.count == 3 then off(k.spots[3]) -- the last one shines ahead
  elseif st == "traps" then -- keeps walking one way, and turns before the walls
    if k.t < 0.03 or not f.walk then f.walk = px < 480 and 1 or -1 end
    if px < a.x0 + 60 then f.walk = 1 elseif px > a.x1 - 60 then f.walk = -1 end
    h.x = f.walk
  elseif st == "snapTell" or st == "snap" then if k.t > 0.25 and gap < 110 then h.x = -toward end
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif k:isHarmless() and st ~= "wake" and st ~= "flip" then
    if gap < 45 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end
  elseif st == "gap" and gap < 25 then h.x = -toward end
end

local function fight(does, limit)
  local f = room()
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < (limit or 240) do step(f, does) end
  return f
end

-- he can be in two places at once: his head out of one door while the end of him still goes in at another
local f = room()
f.boss.met, f.frog.invuln = true, 99
while f.boss.state ~= "gap" do step(f, answers) end
f.boss:start("hall")
while f.boss.state == "hallTell" do step(f) end
for _ = 1, 20 do step(f) end
local heads = f.boss:ringAt(0)
assert(heads > 96 and not f.boss.hidden, "his head is out")
for i = 1, 11 do local x, y = f.boss:ringAt(i) assert(x == x and y == y and x > 0 and x < 960, "a ring of his is nowhere") end

-- every move from everywhere: he ends on the floor, inside the room, and what he shows is where he comes out
for _, m in ipairs({ "hall", "lintel", "hatch", "traps", "snap" }) do
  for x = 100, 820, 60 do
    f = room()
    f.boss.met, f.frog.invuln = true, 99
    while f.boss.state ~= "gap" do step(f, answers) end
    f.frog.x, f.frog.vx, f.frog.invuln = x, 0, 99
    if f.boss:fits(m, f.frog) then
      f.boss:start(m) f.boss.after = nil
      local n = 0
      while f.boss.state ~= "open" do step(f) n = n + 1 assert(n < 300, m .. " never ends") end
      for _ = 1, 20 do step(f) end
      local b = f.boss
      assert(b.x >= ARENA.x0 - 1 and b.x + 90 <= ARENA.x1 + 1 and math.abs(b.y + 47 - 512) < 2, ("%s from %d ends at %.0f, %.0f"):format(m, x, b.x, b.y))
      assert(not b.hidden and b:isSolidToPlayer(), "an opening is somewhere to hit")
    end
  end
end

-- the second break makes him faster, and a light comes loose when the frog is hurt
f = room()
f.boss.met = true
f.frog.attackKind, f.frog.hp = "poke", 2
f.boss.move = "snap"
for n = 1, 2 do
  assert(not f.boss:fast(), "not yet")
  for _ = 1, 8 do f.boss:go("open") f.boss:hit(f.frog) end
  assert(f.boss.breaks == n and f.boss.state == "flip", "every eighth poke turns him over")
end
while f.boss.state == "flip" do step(f) end
assert(f.boss:fast() and f.boss.light and f.boss:isHarmless(), "over, harmless, and a light loose")

-- walking on under the hatch or past the last trap isn't enough: both open where the frog is going. Turning back when they have settled is
for _, c in ipairs({ { "hatch", 0 }, { "hatch", 3 }, { "traps", 0 }, { "traps", 3 } }) do
  for _, turns in ipairs({ false, true }) do
    f = room()
    f.boss.met = true
    while f.boss.state ~= "gap" do step(f, answers) end
    f.boss.breaks, f.boss.x, f.frog.x, f.frog.vx, f.frog.hp = c[2], 700, 130, 0, 3
    f.boss:start(c[1]) f.boss.after = nil
    local way = 1
    while f.boss.state ~= "open" and f.frog.hp == 3 do
      local b = f.boss
      if turns and (b.state == "hatchTell" and b.t > b.T.hatch.tell * b:pace() * 0.6 or b.state == "traps" and b.count == 3) then way = -1 end
      step(f, function(_, h) h.x = way end)
    end
    assert((f.frog.hp == 3) == turns, ("%s after %d breaks, %s: %d lights left"):format(c[1], c[2], turns and "turning" or "walking on", f.frog.hp))
  end
end

-- whole fights
local show, wins, lost, time, seen = os.getenv("LATCH"), 0, 0, 0, {}
local start = Latch.start
Latch.start = function(self, m, chained) seen[m .. (chained and "+" or "")] = (seen[m .. (chained and "+" or "")] or 0) + 1 return start(self, m, chained) end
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
assert(time / N > 40 and time / N < 75, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "hall", "lintel", "hatch", "traps", "snap", "lintel+", "hatch+", "hall+" }) do assert(seen[m], "he never does: " .. m) end

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  jumping = function(g, h) h.jump = g.t % 0.7 < 0.3 h.attack = g.t % 0.4 < 0.05 end,
  ["backing off"] = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and -1 or 1 end,
  chasing = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and 1 or -1 h.attack = g.t % 0.4 < 0.05 end,
}) do
  local won = 0
  for seed = 1, 10 do
    math.randomseed(seed)
    f = room()
    while f.boss.state == "sleep" do step(f, function(_, h) h.x = 1 end) end
    while f.frog.hp > 0 and f.boss.state ~= "dead" and f.t < 180 do step(f, does) end
    if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
    if f.frog.hp > 0 then won = won + 1 end
  end
  assert(won == 0, habit .. " should lose, but lasted " .. won .. " of 10")
end

-- each piece of him is drawn for 24 directions, and mirrored when his legs are on the other side
assert(Latch.way(0, 1) == 0 and Latch.way(math.pi, -1) == 0, "he walks right, and left, on the same picture")
assert(Latch.way(math.pi / 2, 1) == 6 and Latch.way(math.pi / 2, -1) == 6 and Latch.way(-math.pi / 2, 1) == 18, "down, and up")
assert(Latch.way(-0.01, 1) == 0 and Latch.way(2 * math.pi, 1) == 0, "all the way round is where he began")

Latch.start = start
F.done()

-- Latch's fight (libs/latch.lua), played by the real frog with a single jump: whoever gives the answers of
-- concept/bosses/hollow.md wins, and whoever only stands, jumps, backs off or chases doesn't. LATCH=1 luajit tests/run.lua prints how they went.
local Latch, F = require("libs.latch"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 96, x1 = 864, floor = 512, top = 160, wake = 206 }

local function room()
  local f = { solids = { { x = 0, y = 512, w = 960, h = 128 }, { x = 0, y = 0, w = 96, h = 512 }, { x = 864, y = 0, w = 96, h = 512 }, { x = 0, y = 0, w = 960, h = 160 } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 592, y = 512 }, door = { x = 64, y = 416, w = 32, h = 96 }, arena = ARENA, w = 60, h = 46 }, { __index = Latch })
  f.boss:reset()
  f.frog = F.frog(150, 484, {})
  return f
end

-- the answers. f.after: which of his rings the frog goes for, if not the nearest piece of him
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st, a = p.x + 13, k:middle(), k.state, k.arena
  local function off(x0, x1) -- not between these: out on the nearer side, if there is room
    x0, x1 = x0 - 56, x1 + 56
    if px <= x0 or px >= x1 then f.way = nil return end
    if not f.way then
      f.way = px - x0 < x1 - px and -1 or 1
      if x0 < a.x0 + 14 then f.way = 1 elseif x1 > a.x1 - 14 then f.way = -1 end
    end
    h.x = f.way
  end
  if st == "sleep" then h.x = 1 return
  elseif st == "hall" then h.jump = p.grounded and math.abs(px - mid) < 130 and (px - mid) * k.dir > 0 or p.vy < 0 return
  elseif st == "lintel" then return
  elseif st == "hatchTell" or st == "hatch" then if k.spot and (st == "hatch" or k.t > k.T.hatch.tell * k:pace() * 0.6) then off(k.spot, k.spot) return end
  elseif st == "traps" then
    if k.count == 3 then local s = k.spots[3] off(math.min(s.x, s.gate.x), math.max(s.x, s.gate.x)) return end -- the last one is ahead
    if k.t < 0.03 or not f.walk then f.walk = px < 480 and 1 or -1 end -- keeps walking one way
    h.x = f.walk
    return
  elseif st == "snapTell" or st == "snap" then
    if k.t > 0.2 and math.abs(px - mid) < 160 then h.x = px < mid and -1 or 1 end
    return
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1 return
  elseif st == "wake" or st == "flip" or st == "dying" then return end
  local best -- whatever of him lies there
  for _, b in ipairs({ k, k.other }) do
    for _, r in ipairs(k:pieces(b)) do
      local d = math.abs(r.x - px)
      if r.y > a.floor - 60 and (not f.after or k.other or f.after >= k.n or r.i == f.after) and (not best or d < math.abs(best.x - px)) then best = r end
    end
  end
  if not best then return end
  local toward, d = best.x > px and 1 or -1, math.abs(best.x - px)
  if d < 14 then h.x = px < 480 and 1 or -1 elseif d > 60 or p.facing ~= toward then h.x = toward end
  h.attack = d < 75 and f.t % 0.1 < 0.05
end

local function fight(does, limit, after)
  local f = room()
  f.after = after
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
      assert(b.x >= ARENA.x0 - 1 and b.x + 60 <= ARENA.x1 + 1 and math.abs(b.y + 47 - 512) < 2, ("%s from %d ends at %.0f, %.0f"):format(m, x, b.x, b.y))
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
  local caught = {}
  for _, turns in ipairs({ false, true }) do
    caught[turns] = 0
    for x = 100, 260, 20 do
      f = room()
      f.boss.met = true
      while f.boss.state ~= "gap" do step(f, answers) end
      f.boss.breaks, f.boss.x, f.frog.x, f.frog.vx, f.frog.hp = c[2], 700, x, 0, 3
      f.boss:start(c[1]) f.boss.after = nil
      local way = 1
      while f.boss.state ~= "open" and f.frog.hp == 3 do
        local b = f.boss
        if turns and (b.state == "hatchTell" and b.t > b.T.hatch.tell * b:pace() * 0.6 or b.state == "traps" and b.count == 3) then way = -1 end
        step(f, function(_, h) h.x = way end)
      end
      if f.frog.hp < 3 then caught[turns] = caught[turns] + 1 end
    end
  end
  assert(caught[false] >= 6 and caught[true] == 0, ("%s after %d breaks: caught %d of 9 walking on, %d turning back"):format(c[1], c[2], caught[false], caught[true]))
end

-- what is seen of him is what can be hit, all along him, and what hurts, but only while he attacks. He is drawn where he can be hit
f = room()
f.boss.met, f.frog.invuln = true, 99
while f.boss.state ~= "gap" do step(f, answers) end
f.boss:go("open") f.boss.move = "hall"
local b = f.boss
for i = 0, b.n do
  local x, y, hidden = b:ringAt(i)
  assert(hidden or b:hitAt(x - 2, y - 2, 4, 4), "a piece of him can't be hit: " .. i)
  assert(hidden or b:hurts({ x = x - 2, y = y - 2, w = 4, h = 4 }), "a piece of him can't hurt: " .. i)
end
assert(b:isHarmless(), "not in an opening")

-- a ring in the middle broken: two of him, with what health was left between them. Either can go first, and the other fights on
local function broken(ring)
  local g = room()
  g.boss.met, g.frog.invuln, g.frog.attackKind = true, 99, "poke"
  while g.boss.state ~= "gap" do step(g, answers) end
  g.boss:go("open") g.boss.move = "hall"
  for _ = 1, 6 do g.boss.found = { of = g.boss, i = ring } g.boss:hit(g.frog) end
  return g, g.boss
end
local _, whole = broken(1)
assert(not whole.other and whole.hp == Latch.T.health - 6, "a ring behind the head only takes health")
for _, second in ipairs({ false, true }) do
  local g, k = broken(6)
  local o = k.other
  assert(o and k.n == 5 and o.n == 4 and k.life + o.life == k.hp and k.state == "flip", "two of him")
  while k.state ~= "gap" and k.state ~= "hall" do step(g) end
  local doomed = second and k or k.other
  while doomed.life > 0 do k.found = { of = doomed, i = 0 } if doomed ~= k and doomed ~= k.other then break end k:hit(g.frog) doomed = k.other and (second and k or k.other) or { life = 0 } end
  assert(not k.other and k.hp > 0 and k.life == k.hp and #k.husks == 1, "one goes, and the other is still there")
  for _ = 1, 600 do step(g) end
  assert(k.state ~= "dead" and k.state ~= "dying", "and fights on")
end

-- knocked down with his head behind a door already, he is thrown back out of it: whole, or as one of two
for _, ring in ipairs({ 8, 7 }) do
  local g = room()
  local k = g.boss
  k.met, g.frog.invuln, g.frog.attackKind = true, 99, "poke"
  while k.state ~= "gap" do step(g, answers) end
  k:start("hall") k.after = nil
  while not k.hidden do step(g) end
  k.toBreak = 6
  for _ = 1, 6 do k.found = { of = k, i = ring } k:hit(g.frog) end
  assert(k.state == "flip" and (k.other ~= nil) == (ring == 7), "down, and cut in two only by a ring in the middle")
  while k.state ~= "down" do step(g) end
  assert(not k.hidden and k:height() < ARENA.floor and k:hitAt(k:middle() - 2, k:height() - 2, 4, 4), "his head lies there to be hit")
end

-- whole fights
local show, wins, lost, time, seen = os.getenv("LATCH"), 0, 0, 0, {}
local start = Latch.start
Latch.start = function(self, m, chained) seen[m .. (chained and "+" or "")] = (seen[m .. (chained and "+" or "")] or 0) + 1 return start(self, m, chained) end
local N = 40
local split = 0
for seed = 1, N do -- a third of them hit whatever is nearest, a third go for his head, a third for his middle
  math.randomseed(seed)
  f = fight(answers, nil, ({ false, 0, 6 })[seed % 3 + 1])
  if f.boss.state == "dead" then wins = wins + 1 end
  if f.boss.n < 11 then split = split + 1 end
  if show then print(seed, seed % 3, f.boss.n, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
  lost, time = lost + f.lost, time + f.t
end
if show then for m, n in pairs(seen) do print(m, n) end print("wins", wins, "lights lost each", lost / N, "seconds each", time / N) end
if show then print("split", split) end
assert(split > N / 3 and split < N, "sometimes there are two of him, and sometimes not: " .. split)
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

-- Latch's fight (libs/latch.lua), played by the real frog with a single jump: whoever gives the answers of
-- concept/bosses/hollow.md wins, and whoever only stands, jumps, backs off or chases doesn't. LATCH=1 luajit tests/run.lua prints how they went.
local Latch, F = require("libs.latch"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 96, x1 = 1248, floor = 512, top = 96, wake = 208 }

local function room()
  local f = { solids = { { x = 0, y = 512, w = 1600, h = 128 }, { x = 0, y = 0, w = 96, h = 512 }, { x = 1248, y = 0, w = 352, h = 512 }, { x = 0, y = 0, w = 1600, h = 96 } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 688, y = 512 }, door = { x = 64, y = 416, w = 32, h = 96 }, arena = ARENA, w = 60, h = 46 }, { __index = Latch })
  f.boss:reset()
  f.frog = F.frog(150, 484, {})
  return f
end

-- the answers. f.after: which of his rings the frog goes for, if not the nearest piece of him
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st, a = p.x + 13, k:middle(), k.state, k.arena
  if st == "sleep" then h.x = 1 return
  elseif st == "weave" or st == "weaveTell" then
    local ban -- the way the frog can't go now, for what is on its way there
    local function go(way) if way ~= ban then h.x = way end end
    if f.leaps then if p.vy > 75 or p.grounded and f.t > f.leaps + 0.05 then f.leaps = nil else h.jump = true end end -- a whole jump
    for _, r in ipairs(k.passes) do -- those that shine or are under way, the first one first
      local since, x, y, dx, ahead = k.now - r.launch
      if since > 0 then
        local s = k.along(r, since)
        x, y, dx = k.point(r, s)
        ahead = (px - x) * r.side - math.max(0, s - r.len) -- of his head, or how far it is past
      end
      local settled = since > -k.T.warn * (1 - k.T.settled)
      if r.crouch and since < 0 then go(r.side) break -- farther back, to have time to jump
      elseif r.kind == "column" or r.kind == "cross" then
        if since < (r.len + 270) / r.speed then
          local low, high = r.out, r.into
          if low.side ~= "floor" then low, high = high, low end
          local out, free = high.x > low.x and -1 or 1, 70 -- off the trapdoor, and farther if he leans that way
          local to = px < low.x and -1 or 1
          if r.kind == "cross" then to = (px - low.x) * out > -20 and out or -out if to ~= out then free = 120 end end
          if to == ban then to, free = -to, 120 end
          if (px - low.x) * to < free then go(to) break end
          if (px - low.x) * to < free + 30 then ban = -to end
        end
      elseif r.kind == "arch" and since < (r.fast or 0) / r.speed + 0.3 then -- back under him
        if settled then
          if (px - r.ring) * r.side > -75 then go(-r.side) break end
          ban = r.side
        end
      elseif r.kind == "drop" then
        if settled then
          if f.ring ~= r then f.ring, f.way = r, nil end
          f.way = f.way or (math.abs(px - r.ring) > 40 or not ban) and (px < r.ring and -1 or 1) or -ban
          if r.ring < a.x0 + 90 then f.way = 1 elseif r.ring > a.x1 - 90 then f.way = -1 end
          if (px - r.ring) * f.way < 75 then go(f.way) end
          break
        end
      elseif r.kind == "vault" then -- over his head: stay down
      elseif since > 0 and y > a.floor - 70 and ahead > -300 then -- he comes along the floor
        if ahead > 60 and ahead < 0.18 * r.speed / k:pace() and p.grounded and not f.up then f.leaps, h.jump = f.t, true end
        if not p.grounded then -- over him, toward his tail, but not onto the trapdoor or the ring that shines already
          local lean = -r.side
          for _, c in ipairs(k.passes) do
            local d = (c.kind == "column" or c.kind == "cross") and (c.out.side == "floor" and c.out.x or c.into.x) - px or c.kind == "drop" and k.now - c.launch > -k.T.warn * (1 - k.T.settled) and c.ring - px
            if d and d * lean > -20 and d * lean < 190 then lean = -lean break end
          end
          go(lean)
        end
        if ahead > 0.16 * r.speed and (r.side < 0 and px < a.x0 + 110 or r.side > 0 and px > a.x1 - 110) then go(-r.side) end -- out of the corner
        if ahead < 200 then break end
      end
    end
    f.up = h.jump
    return
  elseif st == "snapTell" or st == "snap" then
    if (k.t > 0.2 or k.bites > 0) and math.abs(px - mid) < 200 then h.x = px < mid and -1 or 1 end
    return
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
  if d < 14 then h.x = px < 672 and 1 or -1 elseif d > 60 or p.facing ~= toward then h.x = toward end
  h.attack = d < 75 and f.t % 0.1 < 0.05
end

local function fight(does, limit, after)
  local f = room()
  f.after = after
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < (limit or 240) do step(f, does) end
  return f
end

-- awake, with the frog there, unhurt so far. kind: the only way he goes, before he stops
local function awake(x, breaks, kind, times)
  local f = room()
  f.boss.met = true
  while f.boss.state ~= "gap" do step(f, answers) end
  f.boss.breaks, f.boss.x, f.frog.x, f.frog.vx, f.frog.hp, f.lost = breaks or 0, x < 672 and 1100 or 250, x, 0, 3, 0
  if kind then
    f.boss.pick = function(self, px, vx, last)
      local r
      repeat r = Latch.pick(self, px, vx, last) until last or r.kind == kind
      self.before = nil
      return r
    end
    f.boss:start("weave") f.boss.left, f.boss.whole = times or 1, false
  end
  return f
end

-- each way through the room, from everywhere and at any pace: the answer gets the frog by, the wrong one doesn't, and at the end he lies there to be hit
local WAYS = { run = "stand", plunge = "stand", vault = "jump", leap = "jump", column = "stand", arch = "stand", cross = "stand" }
local both = false
for kind, wrong in pairs(WAYS) do for _, breaks in ipairs({ kind == "cross" and 1 or 0, 3 }) do
  local safe, caught, n = 0, 0, 0
  for x = 110, 1204, 72 do if kind == "leap" and x > 330 and x < 954 or (kind == "column" or kind == "cross") and math.abs(math.abs(x - 659) - 260) < 100 or kind ~= "leap" and kind ~= "column" and kind ~= "cross" then
    n = n + 1
    math.randomseed(x * 10 + breaks)
    local f = awake(x, breaks, kind)
    local k = f.boss
    while k.state ~= "open" do
      step(f, answers)
      assert(k.t < 9, kind .. " never ends")
      local _, _, hidden = k:ringAt(0)
      local _, _, tail = k:ringAt(k.n)
      both = both or not hidden and not tail and math.abs(k:ringAt(0) - k:ringAt(k.n)) > 350
    end
    if f.lost == 0 then safe = safe + 1 end
    for _ = 1, 20 do step(f) end
    assert(k.x >= ARENA.x0 - 1 and k.x + 60 <= ARENA.x1 + 1 and math.abs(k.y + 47 - 512) < 2 and not k.hidden and k:isHarmless(), ("%s from %d ends at %.0f, %.0f"):format(kind, x, k.x, k.y))
    f = awake(x, breaks, kind)
    local function last() local r = f.boss.passes[#f.boss.passes] return r and f.boss.left < 0 and f.boss.now > r.launch end
    while not last() and f.boss.state ~= "open" do step(f, function(_, h) h.jump = wrong == "jump" and f.t % 0.56 < 0.4 end) end
    if f.lost > 0 then caught = caught + 1 end
  end end
  if os.getenv("LATCH") then print(kind, "after " .. breaks, "of " .. n, "safe " .. safe, "caught " .. caught) end
  assert(safe >= n - 1 and caught >= n / 4, ("%s after %d breaks: of %d the answer saves %d, the wrong one costs %d"):format(kind, breaks, n, safe, caught))
end end
assert(both, "he can be in two places at once: his head out of one door while the end of him still goes in at another")

-- until the first break one door shines at a time, and only once all of him is past the frog; after it the next shines while he is on his way
for _, breaks in ipairs({ 0, 1 }) do
  local together = 0
  for seed = 1, 12 do
    math.randomseed(seed)
    local g = awake(400 + 40 * seed, breaks, nil)
    g.frog.invuln = 1e9
    local k, last = g.boss, nil
    k:start("weave")
    while k.state ~= "open" do
      step(g, answers)
      local n = #k.passes
      local r, q = k.passes[n], k.passes[n - 1]
      if r and r ~= last and q then
        local s = k.along(q, k.now - q.launch)
        local x = k.point(q, s)
        if s < q.len and (x - g.frog.x - 13) * q.side < k.n * 24 then together = together + 1 end
      end
      last = r
      assert(k.t < 20, "a weave never ends")
    end
  end
  assert((together > 0) == (breaks > 0), ("after %d breaks %d doors shone while he was still coming"):format(breaks, together))
end

-- the second break makes him faster
f = room()
f.boss.met = true
f.frog.attackKind, f.frog.hp = "poke", 2
f.boss.move = "snap"
for n = 1, 2 do
  assert(not f.boss:fast(), "not yet")
  for _ = 1, Latch.T.breakEvery do f.boss:go("open") f.boss:hit(f.frog) end
  assert(f.boss.breaks == n and f.boss.state == "flip", "so many pokes turn him over")
end
while f.boss.state == "flip" do step(f) end
assert(f.boss:fast() and f.boss:isHarmless(), "over, and harmless")

-- what is seen of him is what can be hit, all along him, and what hurts, but only while he attacks. He is drawn where he can be hit
f = room()
f.boss.met, f.frog.invuln = true, 99
while f.boss.state ~= "gap" do step(f, answers) end
f.boss:go("open")
local b = f.boss
for i = 0, b.n do
  local x, y, hidden = b:ringAt(i)
  assert(hidden or b:hitAt(x - 2, y - 2, 4, 4), "a piece of him can't be hit: " .. i)
  assert(hidden or b:hurts({ x = x - 2, y = y - 2, w = 4, h = 4 }), "a piece of him can't hurt: " .. i)
end
assert(b:isHarmless(), "not in an opening")
b:go("weave")
for i = 0, b.n do local x, y = b:ringAt(i) assert(not b:hurts({ x = x - 2, y = y - 2, w = 4, h = 4 }), "nor on his way to a door") end

-- a ring in the middle broken: two of him, with what health was left between them. Either can go first, and the other fights on
local function broken(ring)
  local g = room()
  g.boss.met, g.frog.invuln, g.frog.attackKind = true, 99, "poke"
  while g.boss.state ~= "gap" do step(g, answers) end
  g.boss:go("open")
  for _ = 1, 6 do g.boss.found = { of = g.boss, i = ring } g.boss:hit(g.frog) end
  return g, g.boss
end
local _, whole = broken(1)
assert(not whole.other and whole.hp == Latch.T.health - 6, "a ring behind the head only takes health")
for _, second in ipairs({ false, true }) do
  local g, k = broken(6)
  local o = k.other
  assert(o and k.n == 5 and o.n == 4 and k.life + o.life == k.hp and k.state == "flip", "two of him")
  while k.state ~= "gap" and k.state ~= "weave" do step(g) end
  local doomed = second and k or k.other
  while doomed.life > 0 do k.found = { of = doomed, i = 0 } if doomed ~= k and doomed ~= k.other then break end k:hit(g.frog) doomed = k.other and (second and k or k.other) or { life = 0 } end
  assert(not k.other and k.hp > 0 and k.life == k.hp and #k.husks == 1, "one goes, and the other is still there")
  for _ = 1, 600 do step(g) end
  assert(k.state ~= "dead" and k.state ~= "dying", "and fights on")
end

-- knocked down with his head behind a door already, he is thrown back out of it: whole, or as one of two
for _, ring in ipairs({ 9, 8 }) do
  local g = room()
  local k = g.boss
  k.met, g.frog.invuln, g.frog.attackKind = true, 99, "poke"
  while k.state ~= "gap" do step(g, answers) end
  k:start("weave")
  while not k.hidden do step(g) end
  k.toBreak = 6
  for _ = 1, 6 do k.found = { of = k, i = ring } k:hit(g.frog) end
  assert(k.state == "flip" and (k.other ~= nil) == (ring == 8), "down, and cut in two only by a ring in the middle")
  while k.state ~= "down" do step(g) end
  assert(not k.hidden and k:height() < ARENA.floor and k:hitAt(k:middle() - 2, k:height() - 2, 4, 4), "his head lies there to be hit")
end

-- whole fights
local show, wins, lost, time, seen = os.getenv("LATCH"), 0, 0, 0, {}
local pick, begin, longest = Latch.pick, Latch.begin, 0
Latch.pick = function(self, ...) local r = pick(self, ...) seen[r.kind] = (seen[r.kind] or 0) + 1 return r end
Latch.begin = function(self, m) begin(self, m) seen[m] = (seen[m] or 0) + 1 longest = math.max(longest, self.left or 0) end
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
if show then for m, n in pairs(seen) do print(m, n) end print("split", split, "wins", wins, "lights lost each", lost / N, "seconds each", time / N) end
assert(split > N / 3 and split < N, "sometimes there are two of him, and sometimes not: " .. split)
assert(wins >= N - 3 and lost <= N, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost)) -- the hardest of the Hollow: even the answers cost a light now and then
assert(time / N > 50 and time / N < 95, ("a clean fight should take about a minute and a half, not %.0f s"):format(time / N))
assert(longest == Latch.T.all, "he never goes through all his doors")
for _, m in ipairs({ "weave", "snap", "run", "vault", "leap", "plunge", "column", "cross", "arch", "drop", "skid" }) do assert(seen[m], "he never does: " .. m) end

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  ["keeping off what shines"] = function(g, h) answers(g, h) h.jump = false end, -- which used to be enough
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

-- his head swings from one direction to another in between, and is mirrored halfway
do
  local looks, clock, before, frames = {}, 1, 0, 0
  assert(Latch.swing(looks, 0, 1, clock) == 0, "it starts where he looks")
  repeat
    clock, frames = clock + 1 / 60, frames + 1
    local angle, flip = Latch.swing(looks, math.pi, -1, clock)
    assert(math.abs(angle - before) < 0.6, "no jumps")
    assert(flip == (math.abs(angle) < math.pi / 2 - 0.01 and 1 or -1), "mirrored halfway")
    before = angle
  until math.abs(math.cos(angle) + 1) < 1e-6 or frames > 20
  assert(frames < 8, "and is round in no time")
  assert(Latch.swing(looks, 1, 1, clock + 1) == 1, "out of another door it looks the right way at once")
end

Latch.pick, Latch.begin = pick, begin
F.done()

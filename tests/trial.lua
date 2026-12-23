-- A whole boss put to the test by the real frog (tests/fight.lua): each move ends inside the room and within reach, a break does what it
-- should, whoever gives the answers wins 40 fights in about a minute each, and no single habit wins any. b:
--   name, kind (the boss), arena, solids, home, door, frog { x, y }, abilities, moves, chains, answers(f, h), quiet (states with nothing to hit), build(f): changes the room, as f.movers, f.still, f.water
-- NAME=1 luajit tests/run.lua tests/name_test.lua prints how it went.
local F = require("tests.fight")
local step = F.step

return function(b)
  F.begin()
  local A, show = b.arena, os.getenv(b.name:upper())
  local function room()
    local f = { solids = { { x = -200, y = A.floor, w = 1400, h = 200 }, { x = A.x0 - 200, y = -400, w = 200, h = 1100 }, { x = A.x1, y = -400, w = 200, h = 1100 },
      { x = A.x0, y = -100, w = A.x1 - A.x0, h = A.top + 100 } }, t = 0, lost = 0, by = {} }
    for _, s in ipairs(b.solids or {}) do f.solids[#f.solids + 1] = s end
    f.boss = b.kind(b.home, nil, b.door, A)
    f.frog = F.frog(b.frog[1], b.frog[2], b.abilities)
    if b.build then b.build(f) end -- ground of its own
    return f
  end

  local f
  for _, m in ipairs(b.moves) do for x = A.x0 + 15, A.x1 - 40, 70 do for _, breaks in ipairs({ 0, 3 }) do
    f = room()
    f.boss.met, f.frog.invuln = true, 99
    local n = 0
    while f.boss.state ~= "gap" do step(f, b.enter) n = n + 1 assert(n < 900, b.name .. " never wakes") end
    f.boss.breaks, f.frog.x, f.frog.y = breaks, x, A.floor - 28
    f.boss:start(m) f.boss.after = nil
    n = 0
    while f.boss.state ~= "open" do step(f) f.frog.invuln = 99 n = n + 1 assert(n < 400, m .. " never ends") end
    for _ = 1, 40 do step(f) end
    local k = f.boss
    assert(k.x >= A.x0 - 1 and k.x + k.w <= A.x1 + 1 and math.abs(k.y + k.h - A.floor) < 2, ("%s from %d ends at %.0f, %.0f"):format(m, x, k.x, k.y))
  end end end

  f = room()
  f.boss.met, f.frog.attackKind, f.frog.hp, f.boss.move = true, "poke", 2, b.moves[1]
  f.boss.y = A.floor - f.boss.h
  f.boss:go("open")
  for _ = 1, f.boss.T.breakEvery do f.boss:hit(f.frog) end
  assert(f.boss.breaks == 1 and f.boss.state == "flip", "a break")
  while f.boss.state == "flip" do step(f) end
  for _ = 1, 60 do step(f) end
  assert(f.boss:isHarmless() and f.frog.hp == 2, "it lies there, and gives no health back")

  local wins, lost, time, seen, by, start, N = 0, 0, 0, {}, {}, b.kind.start, 40
  b.kind.start = function(self, m, chained) local k = m .. (chained and "+" or "") seen[k] = (seen[k] or 0) + 1 return start(self, m, chained) end
  for seed = 1, N do
    math.randomseed(seed)
    f = room()
    while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < 240 do step(f, b.answers) end
    if f.boss.state == "dead" then wins = wins + 1 end
    lost, time = lost + f.lost, time + f.t
    for _, w in ipairs(f.by) do local s = w:match("^%S+") by[s] = (by[s] or 0) + 1 end
    if show and f.lost > 0 then print(seed, f.boss.state, "health " .. f.boss.hp, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
  end
  if show then
    for m, n in pairs(seen) do io.write(m, " ", n, "  ") end print()
    for m, n in pairs(by) do io.write("hurt by ", m, " ", n, "  ") end print()
    print("wins", wins, "lights lost each", lost / N, "seconds each", time / N)
  end
  local wrong = {}
  local function check(ok, ...) if not ok then wrong[#wrong + 1] = string.format(...) end end
  check(wins == N and lost <= N / 2, "the answers should win: %d of %d, %d lights lost", wins, N, lost)
  check(time / N > 45 and time / N < 85, "a clean fight should take about a minute, not %.0f s", time / N)
  for _, m in ipairs(b.moves) do check(seen[m] or seen[m .. "+"], "never does: %s", m) end
  for _, m in ipairs(b.chains) do check(seen[m .. "+"], "never chains: %s", m) end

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
      while f.boss.state == "sleep" do step(f, b.enter) end
      while f.frog.hp > 0 and f.boss.state ~= "dead" and f.t < 180 do step(f, does) end
      if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
      if f.frog.hp > 0 then won = won + 1 end
    end
    check(won == 0, "%s should lose, but lasted %d of 10", habit, won)
  end
  b.kind.start = start
  F.done()
  assert(#wrong == 0, table.concat(wrong, "; "))
end

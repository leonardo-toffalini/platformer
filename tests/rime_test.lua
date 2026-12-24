-- Rime's fight (libs/rime.lua), played by the real frog with the double jump: whoever gives the answers of
-- concept/bosses/hollow.md wins, and whoever only stands, jumps, backs off or chases doesn't. RIME=1 luajit tests/run.lua prints how they went.
local Rime, F = require("libs.rime"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = -288, x1 = 832, floor = 512, top = 32 }

local function room()
  local f = { solids = { { x = -960, y = 512, w = 1920, h = 128 }, { x = -960, y = 0, w = 672, h = 512 }, { x = 832, y = 0, w = 128, h = 512 }, { x = -288, y = 0, w = 416, h = 32 }, { x = 352, y = 0, w = 480, h = 32 },
    { x = 352, y = 192, w = 64, h = 12, oneway = true }, { x = 192, y = 352, w = 64, h = 12, oneway = true }, { x = -192, y = 288, w = 64, h = 12, oneway = true } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 464, y = 512 }, door = { x = 128, y = 0, w = 224, h = 32 }, arena = ARENA, w = 84, h = 58 }, { __index = Rime })
  f.boss:reset()
  f.frog = F.frog(300, 230, { "doubleJump" })
  return f
end

-- the answers
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, a = p.x + 13, k.arena
  local pace, T = k:pace(), k.T
  local up = false
  if f.up then -- both jumps, one after the other
    f.up = f.up + F.DT
    if f.up > 0.62 or p.grounded and f.up > 0.1 then f.up = nil else h.jump = f.up < 0.3 or f.up > 0.32 and f.up < 0.6 end
  end
  local all = { k } -- she and her summers
  for _, w in ipairs(k.summers) do if not w.gone then all[#all + 1] = w end end
  local spots = {} -- where the frog can't stay: { x, how far from it }
  local pass -- she comes down at the frog's height soon: no jumping
  for _, o in ipairs(all) do
    local st, mid = o.state, o:middle()
    local tell = o.move and T[o.move].tell * pace
    local settled = tell and o.t > tell * 0.6
    if st == "swoopTell" and settled and p.grounded and not f.up then -- in time, which may be just before she lets go
      local far = math.abs(px - mid)
      if (far - 55) / ((far + T.swoopPast) / (T.swoopTime * pace)) + tell - o.t < 0.24 then f.up = 0 h.jump = true end
    end
    if (st == "swoop" or st == "glide") and o.goal then
      local v = math.abs(o.goal - o.fromX) / (T[st .. "Time"] * pace)
      local ahead = (px - mid) * o.dir
      local eta = (ahead - 55) / v
      if st == "swoop" and ahead > 0 and eta < 0.24 and p.grounded and not f.up then f.up = 0 h.jump = true end
      if st == "glide" and ahead > -60 then pass = true end
    elseif st == "dropTell" and settled or st == "drop" then spots[#spots + 1] = { o.over or mid, 82, o.over }
    elseif st == "wrapTell" and o.t > 0.2 or st == "wrap" then spots[#spots + 1] = { mid + o.dir * 40, 125, mid, only = o.dir } end
  end
  local calling = k.state == "hailTell" and k.t > T.hail.tell * pace * 0.4
  for _, c in ipairs(k.amber) do
    if c.up or c.stood and calling then spots[#spots + 1] = { c.x, 30 }
    elseif not c.stood and (c.wait and c.wait < 0.35 or k.state == "hailTell" and k.t > T.hail.tell * pace * 0.6 and not calling) then spots[#spots + 1] = { c.x, 30 } end
  end
  local function bad(x)
    local worst = 0
    if x < a.x0 + 14 or x > a.x1 - 14 then return 999 end
    for _, s in ipairs(spots) do
      local d = math.abs(x - s[1])
      if s.only and (x - s[3]) * s.only < 0 then d = math.abs(x - s[3]) + s[2] - 62 end -- behind her
      worst = math.max(worst, s[2] - d)
    end
    return worst
  end
  if bad(px) > 0 then -- the nearest place to be
    for far = 4, 320, 4 do
      local l, r = bad(px - far) <= 0, bad(px + far) <= 0
      if l or r then h.x = l and r and (f.way or px < (a.x0 + a.x1) / 2 and 1 or -1) or l and -1 or 1 f.way = h.x break end
    end
  else f.way = nil end
  for _, w in ipairs(k.waves) do
    local d = (px - w.x) * w.dir
    if d > -30 and d < 105 and not f.up then h.jump = p.grounded or p.vy < 0 end
  end
  if pass and p.grounded and not f.up then h.jump = false end
  if (k.state == "open" or k.state == "down") and k.y + 58 > 440 and not h.x then
    local mid = k:middle()
    local toward = px < mid and 1 or -1
    if math.abs(px - mid) - 55 < 45 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 elseif bad(px + toward * 20) <= 0 then h.x = toward end
  end
end

local function fight(does, limit)
  local f = room()
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < (limit or 240) do step(f, does) end
  return f
end

-- every move, from everywhere and on a shelf too: she ends on the floor and inside the room, where she can be hit
local f
for _, m in ipairs({ "swoop", "glide", "hail", "drop", "wrap" }) do
  for x = -260, 800, 80 do for _, bare in ipairs({ false, true }) do
    f = room()
    f.boss.met, f.frog.y, f.frog.invuln = true, 484, 99
    while f.boss.state ~= "gap" do step(f) end
    f.boss.coats, f.frog.x = bare and 0 or 3, x
    f.boss:start(m) f.boss.after = nil
    local n = 0
    while f.boss.state ~= "open" do step(f) n = n + 1 assert(n < 300, m .. " never ends") end
    for _ = 1, 45 do step(f) end
    local b = f.boss
    assert(b.x >= ARENA.x0 - 1 and b.x + 84 <= ARENA.x1 + 1 and math.abs(b.y + 58 - 512) < 1, ("%s from %d ends at %.0f, %.0f"):format(m, x, b.x, b.y))
  end end
end
f = room()
f.boss.met, f.frog.x, f.frog.y, f.frog.invuln = true, 210, 324, 99
f.boss:go("wake")
for _ = 1, 60 do step(f) end
f.boss:start("glide") f.boss.after = nil
while f.boss.state ~= "glide" do step(f) end
assert(f.boss.base == 352, "she comes to where the frog stands: " .. f.boss.base)

-- a break takes a coat and all her amber
f = room()
f.boss.met, f.frog.attackKind, f.frog.hp, f.boss.move = true, "poke", 2, "hail"
f.boss.amber, f.boss.waves = { { x = 1, y = 1, n = 0 } }, { { x = 1, dir = 1, t = 0 } }
f.boss:go("open")
for _ = 1, 8 do f.boss:hit(f.frog) end
assert(f.boss.coats == 2 and f.boss.state == "flip" and #f.boss.amber == 0 and #f.boss.waves == 0, "the eighth poke takes a coat, and her amber")
while f.boss.state == "flip" do step(f) end
assert(f.boss:isHarmless(), "she lies there")

-- a summer that was knocked off her: a poke is enough for it, she feels nothing, and it hurts only while it attacks
f = room()
f.boss.met, f.boss.coats, f.frog.attackKind = true, 2, "poke"
f.boss:go("gap")
local w = f.boss:summer(f.frog)
f.boss.summers[1], w.move = w, "swoop"
w:begin("swoop")
local function reaches() return f.boss:cageHits(w:middle() - 5, w.y + 20, 10, 10) end
assert(not reaches(), "it is harmless while it winds up")
w:go("swoop")
assert(reaches(), "and hurts as it comes")
local hp = f.boss.hp
assert(f.boss:hitAt(w:middle() - 5, w.y + 20, 10, 10) == w and f.boss:hit(f.frog) == "bounced", "the tongue finds it")
assert(f.boss.hp == hp and w.gone and not reaches(), "it is dust again, and she isn't hurt")
for _ = 1, 30 do step(f) end
for _, o in ipairs(f.boss.summers) do assert(o ~= w, "and then it is gone") end

-- from the first break on her amber stays in the floor, harmless, and at her next call goes up again before the new falls
f = room()
f.boss.met, f.boss.coats, f.frog.invuln = true, 2, 99
f.boss:start("hail")
while f.boss.state ~= "open" do step(f) end
for _ = 1, 20 do step(f) end
local stump = f.boss.amber[1]
assert(stump and stump.stood and not f.boss:cageHits(stump.x - 5, ARENA.floor - 20, 10, 10), "it stands there and hurts nobody")
f.boss:start("hail")
while f.boss.state ~= "hail" do step(f) end
for _ = 1, 6 do step(f) end
assert(stump.up and stump.vy < 0, "it goes up")
for _, c in ipairs(f.boss.amber) do assert(c.up or not c.vy, "and the new amber waits for that") end

-- walking on under her drop isn't enough, as she hangs over where the frog is going. Turning back when she has settled is
for _, coats in ipairs({ 3, 0 }) do
  for _, turns in ipairs({ false, true }) do
    f = room()
    f.boss.met, f.frog.y, f.frog.invuln = true, 484, 99
    while f.boss.state ~= "gap" do step(f) end
    f.boss.coats, f.frog.x, f.frog.vx, f.frog.invuln, f.frog.hp = coats, 200, 0, 0, 3
    f.boss:start("drop") f.boss.after = nil
    local way = 1
    while f.boss.state ~= "open" and f.frog.hp == 3 do
      if turns and f.boss.t > f.boss.T.drop.tell * f.boss:pace() * 0.6 then way = -1 end
      step(f, function(_, h) h.x = way end)
    end
    assert((f.frog.hp == 3) == turns, ("drop with %d coats, %s: %d lights left"):format(coats, turns and "turning" or "walking on", f.frog.hp))
  end
end

-- whole fights
local show, wins, lost, time, seen = os.getenv("RIME"), 0, 0, 0, {}
local pick, most, earlier = Rime.pick, 0, nil
Rime.pick = function(self, player, who)
  local m = pick(self, player, who)
  local n = m .. (who == self and "" or " by a summer")
  seen[n], most = (seen[n] or 0) + 1, math.max(most, #self.summers)
  assert(not (m == "swoop" and self.before == "swoop"), "nobody lands between two swoops")
  assert(who == self or self:worn() > 0, "no summer flies before she has lost one")
  if self.falling then seen.falling = true end
  return m
end
local N = 40
for seed = 1, N do
  math.randomseed(seed)
  f = fight(answers)
  if f.boss.state == "dead" then wins = wins + 1 end
  if show then print(seed, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
  lost, time = lost + f.lost, time + f.t
end
if show then for m, n in pairs(seen) do print(m, n) end print("summers at once", most) print("wins", wins, "lights lost each", lost / N, "seconds each", time / N) end
assert(wins == N and lost <= N, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 55 and time / N < 95, ("a clean fight should take a little over a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "swoop", "glide", "hail", "drop", "wrap", "swoop by a summer", "glide by a summer", "drop by a summer", "falling" }) do assert(seen[m], "she never does: " .. m) end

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
    while f.boss.state == "sleep" do step(f) end
    while f.frog.hp > 0 and f.boss.state ~= "dead" and f.t < 180 do step(f, does) end
    if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
    if f.frog.hp > 0 then won = won + 1 end
  end
  assert(won == 0, habit .. " should lose, but lasted " .. won .. " of 10")
end

Rime.pick = pick
F.done()

do -- the sheet's rows go from bare to all her summers: she starts with them and loses one with each break
  local Rime, shown = require("libs.rime"), nil
  local moth = { figure = { keys = { flap = 3, turn = 20, forth = 30, back = 40 } }, state = "stuck", t = 0, x = 0, y = 0, w = 40, h = 40, tilt = 0, turn = 1, dir = 1, coats = 3, middle = function() return 0 end, pose = function() return 1 end, put = function(_, ...) shown = select(9, ...) end }
  Rime.drawBody(moth) assert(shown == 3, "she starts with all her amber")
  moth.coats = 0 Rime.drawBody(moth) assert(shown == 0, "and ends without any")
  local key
  moth.pose, moth.put = function() return 5 end, function(_, k) key = k end
  Rime.drawBody(moth) assert(key == 5, "she flies level")
  moth.tilt = 0.2 Rime.drawBody(moth) assert(key == 32, "leans into her way with the same beat of her wings")
  moth.turn = -1 Rime.drawBody(moth) assert(key == 42, "and back when she faces the other way")
  moth.turn = 0 Rime.drawBody(moth) assert(key == 22, "and turns round in a picture of its own")
end

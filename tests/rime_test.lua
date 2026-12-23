-- Rime's fight (libs/rime.lua), played by the real frog with the double jump: whoever gives the answers of
-- concept/bosses/hollow.md wins, and whoever only stands, jumps, backs off or chases doesn't. RIME=1 luajit tests/run.lua prints how they went.
local Rime, F = require("libs.rime"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 128, x1 = 832, floor = 512, top = 64 }

local function room()
  local f = { solids = { { x = 0, y = 512, w = 960, h = 128 }, { x = 0, y = 0, w = 128, h = 512 }, { x = 832, y = 0, w = 128, h = 512 },
    { x = 352, y = 192, w = 64, h = 12, oneway = true }, { x = 192, y = 352, w = 64, h = 12, oneway = true } }, t = 0, lost = 0, by = {} }
  f.boss = setmetatable({ home = { x = 560, y = 512 }, door = { x = 128, y = 0, w = 224, h = 32 }, arena = ARENA, w = 84, h = 58 }, { __index = Rime })
  f.boss:reset()
  f.frog = F.frog(300, 230, { "doubleJump" })
  return f
end

-- the answers
local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st, a = p.x + 13, k:middle(), k.state, k.arena
  local gap, toward = math.abs(px - mid) - 55, px < mid and 1 or -1
  local function off(x, far)
    if math.abs(px - x) < far then
      if not f.way then f.way = px < x and -1 or 1 if x < a.x0 + 110 then f.way = 1 elseif x > a.x1 - 110 then f.way = -1 end end
      h.x = f.way
    else f.way = nil end
  end
  local settled = k.move and k.t > (k.T[k.move] or {}).tell * k:pace() * 0.6
  if st == "swoop" or f.up and f.up < 0.62 and st ~= "open" then -- both jumps, one after the other
    if p.grounded and not f.up and (px - mid) * k.dir > 0 and math.abs(px - mid) < 190 then f.up = 0 end
    if f.up then h.jump = f.up < 0.3 or f.up > 0.32 and f.up < 0.6 f.up = f.up + F.DT end
  elseif st == "dropTell" or st == "drop" then if st == "drop" or settled then off(k.over or mid, 85) end
  elseif (st == "hailTell" and settled) or st == "hail" then -- between two of them
    local near
    for _, c in ipairs(k.ice) do if not near or math.abs(c.x - px) < math.abs(near - px) then near = c.x end end
    if near then
      local to = near + (px < near and -56 or 56)
      if to < a.x0 + 14 or to > a.x1 - 14 then to = 2 * near - to end
      if math.abs(to - px) > 8 then h.x = px < to and 1 or -1 end
    end
  elseif st == "wrapTell" or st == "wrap" then if k.t > 0.25 and gap < 115 then h.x = -toward end
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif (st == "open" or st == "down") and k.y + 58 > 440 then
    if gap < 45 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end
  end
  if st ~= "swoop" and f.up and (p.grounded and f.up > 0.1 or f.up > 0.62) then f.up = nil end
  for _, w in ipairs(k.waves) do
    local d = (px - w.x) * w.dir
    if d > -30 and d < 70 then h.jump = p.grounded or p.vy < 0 if math.abs(w.x - mid) < 60 then h.x = nil end end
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
  for x = 140, 800, 60 do for _, bare in ipairs({ false, true }) do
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

-- a break takes a coat and all her ice, and a light comes loose when the frog is hurt
f = room()
f.boss.met, f.frog.attackKind, f.frog.hp, f.boss.move = true, "poke", 2, "hail"
f.boss.ice, f.boss.waves = { { x = 1, y = 1, n = 0 } }, { { x = 1, dir = 1, t = 0 } }
f.boss:go("open")
for _ = 1, 8 do f.boss:hit(f.frog) end
assert(f.boss.coats == 2 and f.boss.state == "flip" and #f.boss.ice == 0 and #f.boss.waves == 0, "the eighth poke takes a coat, and her ice")
while f.boss.state == "flip" do step(f) end
assert(f.boss.light and f.boss:isHarmless(), "she lies there, and a light is loose")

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
local start = Rime.start
Rime.start = function(self, m, chained) seen[m .. (chained and "+" or "")] = (seen[m .. (chained and "+" or "")] or 0) + 1 return start(self, m, chained) end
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
assert(time / N > 45 and time / N < 80, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "swoop", "glide", "hail", "drop", "wrap", "glide+", "drop+", "swoop+" }) do assert(seen[m], "she never does: " .. m) end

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

Rime.start = start
F.done()

do -- the sheet's rows go from bare to all her winters: she starts with them and loses one with each break
  local Rime, shown = require("libs.rime"), nil
  local bat = { figure = { keys = { flap = 3, turn = 20, forth = 30, back = 40 } }, state = "stuck", t = 0, x = 0, y = 0, w = 40, h = 40, tilt = 0, turn = 1, dir = 1, coats = 3, middle = function() return 0 end, pose = function() return 1 end, put = function(_, ...) shown = select(9, ...) end }
  Rime.drawBody(bat) assert(shown == 3, "she starts with all her frost")
  bat.coats = 0 Rime.drawBody(bat) assert(shown == 0, "and ends without any")
  local key
  bat.pose, bat.put = function() return 5 end, function(_, k) key = k end
  Rime.drawBody(bat) assert(key == 5, "she flies level")
  bat.tilt = 0.2 Rime.drawBody(bat) assert(key == 32, "leans into her way with the same beat of her wings")
  bat.turn = -1 Rime.drawBody(bat) assert(key == 42, "and back when she faces the other way")
  bat.turn = 0 Rime.drawBody(bat) assert(key == 22, "and turns round in a picture of its own")
end

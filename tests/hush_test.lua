-- Hush's fight (libs/hush.lua), played by the real frog with the double jump: whoever gives the answers of
-- concept/bosses/cradlewood.md wins, and whoever only stands, jumps, backs off or chases him doesn't.
-- HUSH=1 luajit tests/run.lua prints how the fights went.
local Hush, F = require("libs.hush"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 64, x1 = 896, floor = 480, wake = 174 }

local function room()
  local f = { solids = { { x = 0, y = 480, w = 960, h = 160 }, { x = 0, y = 0, w = 64, h = 320 }, { x = 896, y = 0, w = 64, h = 480 } }, t = 0, lost = 0, by = {} }
  f.boss = Hush({ x = 592, y = 480 }, nil, { x = 32, y = 320, w = 32, h = 160 }, ARENA)
  f.frog = F.frog(90, 452, { "doubleJump" })
  return f
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, px, mid, st = k.T, p.x + 13, k:middle(), k.state
  local gap, toward, pace = k:gapTo(p), px < mid and 1 or -1, k:pace()
  local function to(x) if math.abs(x - px) > 8 then h.x = x > px and 1 or -1 end end
  local function poke() if gap < 42 then if p.facing ~= toward and p.grounded then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end end
  local wave -- coming along the floor
  for _, v in ipairs(k.waves) do if (px - v.x) * v.dir > -20 and math.abs(px - v.x) < 75 then wave = true end end
  local light -- coming down on it
  for _, l in ipairs(k.lights) do if l.x and math.abs(l.x - px) < 48 and (not light or l.t > light.t) then light = l end end
  if not k.lights[1] then f.from = nil end
  if st == "sleep" then h.x = 1
  elseif light then -- out from under it, always toward the long side of the room. Through him is fine: he is spent
    f.from = f.from or (px < 480 and 1 or -1)
    h.x = f.from
  elseif st == "lashTell" then h.jump = k.t > (T.lash.tell - 0.06) * pace
  elseif st == "lash" then h.jump = true
  elseif st == "swipeTell" then if k.t > 0.3 and gap < 120 then h.x = -toward end
  elseif st == "leapTell" then if gap < 20 then h.x = -toward end
  elseif st == "leap" then -- under him, and on until he can't reach
    if k.t < 0.03 then f.way = k.from > px and 1 or -1 if (k.aim - px) * f.way > 60 then f.way = -f.way end end
    if math.abs(px - k.aim) < 175 then h.x = f.way end
    if k:fast() and k.t > (T.leapTime - 0.05) * pace then h.jump = true end
  elseif st == "swallowTell" or st == "swallow" then h.x = k.dir
  elseif st == "back" and k.light and k.t < 1.7 then to(k.light.x)
  elseif st == "open" or st == "back" then poke()
  elseif st == "gap" and gap < 20 then h.x = -toward end
  if wave or k.waves[1] and not p.grounded and p.vy < 0 then h.jump = true end
end

local function fight(does, draw)
  local f = room()
  while f.boss.hp > 0 and f.frog.hp > 0 and f.t < 240 do
    if draw then f.boss:draw() end
    step(f, does)
  end
  return f
end

local show = os.getenv("HUSH")
local N, wins, lost, time, seen, why = 40, 0, 0, 0, {}, {}
local start = Hush.start
function Hush:start(m, chained) local name = m .. (chained and "+" or "") seen[name] = (seen[name] or 0) + 1 start(self, m, chained) end
for seed = 1, N do
  math.randomseed(seed)
  local f = fight(answers, seed == 1)
  if f.boss.hp <= 0 then wins = wins + 1 end
  lost, time = lost + f.lost, time + f.t
  for _, w in ipairs(f.by) do local s = w:match("%S+") why[s] = (why[s] or 0) + 1 end
  if show and f.lost > 0 then print(seed, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
end
if show then
  for m, n in pairs(seen) do print(m, n) end
  for m, n in pairs(why) do print("hurt by " .. m, n) end
  print("wins", wins, "lights lost each", lost / N, "seconds each", time / N)
end
Hush.start = start
assert(wins == N and lost <= N / 4, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 42 and time / N < 75, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "lash", "swipe", "leap", "bellow", "swallow", "lash+", "swipe+", "leap+" }) do assert((seen[m] or 0) >= N / 4, "he hardly ever does: " .. m) end

for habit, does in pairs({
  standing = function(_, h) h.attack = true end,
  jumping = function(g, h) h.jump = g.t % 0.7 < 0.3 h.attack = g.t % 0.4 < 0.05 end,
  ["backing off"] = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and -1 or 1 end,
  chasing = function(g, h) h.x = g.frog.x + 13 < g.boss:middle() and 1 or -1 h.attack = g.t % 0.4 < 0.05 end,
}) do
  for seed = 1, 10 do
    math.randomseed(seed)
    local f = fight(function(g, h) if g.boss.state == "sleep" then h.x = 1 else does(g, h) end end)
    if show then print(habit, "lost " .. f.lost, "health " .. f.boss.hp, ("%.0f s"):format(f.t)) end
    assert(f.frog.hp == 0, habit .. " should lose")
  end
end

-- the throat counts twice while it is swollen, and only from in front
math.randomseed(1)
local f = room()
local k, p = f.boss, f.frog
p.invuln = 1e9
k:go("bellowTell")
k.t, k.dir, p.x = 0.5, -1, k.cx - 160
assert(k:hit(p) == true and k.hp == k.T.health - 2 and k.toBreak == 8, "the swollen throat counts twice")
p.x = k.cx + 160
k:hit(p)
assert(k.hp == k.T.health - 3, "his back doesn't")
k:go("open")
p.x = k.cx - 160
k:hit(p)
assert(k.hp == k.T.health - 4, "nor the throat when it is flat")

-- the breaks: every ten hits, and the second begins the second phase
k:reset()
k:go("gap")
for n = 1, 2 do
  for i = 1, 9 do assert(k:hit(p) == true, "nine pokes only wound him, at " .. i) end
  p.hp = 2
  assert(k:hit(p) == "heavy" and k:fast() == (n == 2) and k.state == "back", "the tenth throws him over")
  assert(k.light and k:isHarmless(), "a light comes loose")
  local hp = k.hp
  k:hit(p)
  assert(k.hp == hp - 1 and k.toBreak == 10, "a hit in a break hurts, and doesn't count toward the next")
  while k.state == "back" do step(f) end
end
p.x = k.cx - 300
while k.state == "gap" do step(f) end
assert(k.move == "swallow", "the second phase opens with the swallow")

-- broken in mid leap, he comes down; and nothing of his is left in the air
k:go("leap")
k.from, k.aim, k.by, k.lights = k.cx, k.cx, 300, { { t = 0 } }
k:turnOver(p)
assert(k.by == 480 and not k.lights[1], "a break brings him down")

-- the end: he opens his mouth, the lights go up, his own is left in reach
k:shutDoor(f.solids)
while not k:beaten() do k:hit(p) end
while not k.justDied do assert(k:isHarmless() and not k:isSolidToPlayer()) k:draw() step(f) end
local x, y = k:soulAt()
assert(#k.freed == 16 and x > ARENA.x0 and x < ARENA.x1 and 480 - y < 100 and k.wall, "his light is left, and the door is still shut")
k:release()
for _ = 1, 60 do k:draw() step(f) end
assert(k.state == "dead" and not k.wall, "the door opens")
k:reset()
assert(k.hp == 60 and not k:fast() and not k.freed[1], "a new try starts whole")
F.done()

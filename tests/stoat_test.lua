-- The stoat's fight (libs/stoat.lua), played by the real frog with the double jump: whoever gives the answers of
-- concept/bosses/later.md (as built) wins, and whoever only stands, jumps or backs off doesn't.
-- STOAT=1 luajit tests/run.lua prints how the fights went.
local Stoat, F = require("libs.stoat"), require("tests.fight")
F.begin()
local step = F.step
local ARENA = { x0 = 64, x1 = 896, floor = 480, wake = 174 }

local function room()
  local f = { solids = { { x = 0, y = 480, w = 960, h = 160 }, { x = 0, y = 0, w = 64, h = 320 }, { x = 896, y = 0, w = 64, h = 480 } }, t = 0, lost = 0, by = {} }
  f.boss = Stoat({ x = 592, y = 480 }, nil, { x = 32, y = 320, w = 32, h = 160 }, ARENA)
  f.frog = F.frog(90, 452, { "doubleJump" })
  return f
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, px, mid, st = k.T, p.x + 13, k:middle(), k.state
  local gap, toward, pace = k:gapTo(p), px < mid and 1 or -1, k:pace()
  local ahead = (px - mid) * k.dir > 0
  local function to(x) if math.abs(x - px) > 8 then h.x = x > px and 1 or -1 end end
  -- off the spot she aims at: toward her side of it, as she slides on past it
  local function aside(x)
    local d = mid < x and -1 or 1
    if x + d * 100 < 80 or x + d * 100 > 880 then d = -d end
    if math.abs(px - x) < 120 then h.x = d end
  end
  local function poke() if gap < 42 then if p.facing ~= toward and p.grounded then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end end
  -- how long until something that comes along the floor is here
  local name = st:gsub("Tell", "")
  local eta = (st == "dash" or st == "wheel") and gap / (T[st .. "Speed"] / pace) or (st == "dashTell" or st == "wheelTell") and T[name].tell * pace - k.t + gap / (T[name .. "Speed"] / pace) or 9
  if st == "sleep" then h.x = 1
  elseif name == "dash" or name == "wheel" then h.jump = p.grounded and ahead and eta < (name == "wheel" and 0.17 or 0.13) or p.vy < 0
    if name == "wheel" and (not p.grounded or st == "wheel" and (px < 330 or px > 630)) and (h.jump or not ahead or not p.grounded) then h.x = px < 480 and 1 or -1 end
  elseif st == "kick" or st == "kickTell" then -- under her: only not in the air
  elseif st == "diveTell" then if k.t > T.diveTell * pace * 0.6 then aside(k.aim) end
  elseif st == "dive" or st == "dart" then aside(k.aim)
  elseif st == "clawsTell" then if gap < 110 and k.t > 0.3 then h.x = -toward end
  elseif st == "claws" then
    local beat = (T.swipe + T.between) * pace
    if k.t > 2 * beat - 0.1 and ahead or not p.grounded then h.x = p.grounded and 0 or toward h.jump = p.grounded and k.t < 2 * beat or p.vy < 0 else h.x = ahead and k.dir or 0 end
  elseif st == "pounceTell" then if k.t > T.pounce.tell * pace * 0.62 then h.x = toward end
  elseif st == "pounce" then if math.abs(px - k.aim) < 110 or (px - k.aim) * k.dir > 0 then h.x = -k.dir end
  elseif st == "flurryTell" or st == "waitTell" then
    if k.t > (st == "waitTell" and T.waits[k.darts + 1] or T.flurry.tell) * pace * 0.61 then aside(k.aim) end
  elseif st == "back" and k.light and k.t < 1.7 then to(k.light.x)
  elseif st == "open" or st == "back" then poke()
  elseif st == "gap" and gap < 60 then h.x = -toward
  end
end

local function fight(does, draw)
  local f = room()
  while f.boss.hp > 0 and f.frog.hp > 0 and f.t < 240 do
    if draw then f.boss:draw() end
    step(f, does)
  end
  return f
end

local show = os.getenv("STOAT")
local N, wins, lost, time, seen, why = 40, 0, 0, 0, {}, {}
local start = Stoat.start
function Stoat:start(m, chained) local name = m .. (chained and "+" or "") seen[name] = (seen[name] or 0) + 1 start(self, m, chained) end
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
assert(wins == N and lost <= N / 4, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(time / N > 50 and time / N < 80, ("a clean fight should take about a minute, not %.0f s"):format(time / N))
for _, m in ipairs({ "dash", "walls", "claws", "pounce", "wheel", "flurry", "claws+", "pounce+", "dash+" }) do assert((seen[m] or 0) >= N / 4, "she hardly ever does: " .. m) end
Stoat.start = start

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

-- she hops back from a poke thrown at her while she is free, once in a while; never in an opening
math.randomseed(1)
local f = room()
local k, p = f.boss, f.frog
p.invuln = 1e9
local function meet(state) k:go(state) k:shape({ 126, 44 }) k.cx, k.by, p.x, p.facing = 500, 480, 500 + 63 + 20, -1 k:place() k.dodged = 9 end
local function poke(g, h) h.attack = g.t % 0.2 < 0.05 end
k.move = "dash"
meet("open")
for _ = 1, 20 do step(f, poke) assert(k.state == "open", "no dodge in an opening") end
assert(k.hp < k.T.health, "and it lands")
for _ = 1, 30 do step(f) end
meet("gap")
local hp = k.hp
for _ = 1, 12 do step(f, poke) end
assert(k.state == "dodge" and k.hp == hp and k:isHarmless(), "a poke at her while she is free misses")
while k.state == "dodge" do step(f) end
assert(k.state ~= "gap" and k.dodged < 1, "the answer comes at once")
for _ = 1, 40 do step(f) end
meet("gap")
k.dodged = 0
for i = 1, 12 do step(f, function(_, h) h.attack = i < 4 end) end
assert(k.hp < hp, "the next one lands")

-- the breaks: every ten hits, and the second begins the second phase
k:reset()
k:go("gap")
for n = 1, 2 do
  k.dodged = -1e9
  for i = 1, 9 do assert(k:hit(p) == true, "nine pokes only wound her, at " .. i) end
  p.hp = 2
  assert(k:hit(p) == "heavy" and k:fast() == (n == 2), "the tenth throws her over")
  while k.state ~= "back" do step(f) end
  assert(k.light, "a light comes loose")
  hp = k.hp
  k:hit(p)
  assert(k.hp == hp - 1 and k.toBreak == 10, "a hit in a break hurts, and doesn't count toward the next")
  while k.state == "back" do step(f) end
end
while k.state == "gap" do step(f) end
assert(k.move == "flurry", "the second phase opens with the flurry")

-- the end: she bows, leaves her light in reach, and goes up the left wall and out
k:shutDoor(f.solids)
while not k:beaten() do k:hit(p) end
while not k.justDied do step(f) end
local x, y = k:soulAt()
assert(x > ARENA.x0 and x < ARENA.x1 and 480 - y < 100 and k.wall, "her light is left, and the door is still shut")
k:release()
while k.state ~= "dead" do assert(k:isHarmless() and not k:isSolidToPlayer()) k:draw() step(f) end
assert(k.by < 0 and k.cx < ARENA.x0 + 60 and not k.wall, "up the left wall, and the door opens")
k:reset()
assert(k.hp == 56 and not k:fast() and not k.lit, "a new try starts whole")
F.done()

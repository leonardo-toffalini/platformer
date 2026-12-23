-- The spider pair's fight (libs/spiders.lua) in their own room, chairs and lamps and all, played by the real frog with the double jump
-- and the cling: whoever gives the answers of concept/bosses/tangle.md wins, whoever they have beaten first, and whoever only stands,
-- jumps, backs off or chases them doesn't.   PAIR=1 luajit tests/run.lua prints how the fights went.
local Obstacle, F = require("libs.obstacle"), require("tests.fight")
local Spiders = require("libs.spiders")
F.begin()
local step, CELL = F.step, 32
local ARENA = { x0 = 64, x1 = 896, floor = 512, wake = 826 }

local cells = {}
for _, p in ipairs(dofile("maps/tangle/layout.lua").panes) do
  if p.id == "B" then for r, row in ipairs(p.rows) do cells[r - 1] = {} for c = 0, 29 do cells[r - 1][c] = row:sub(c + 1, c + 1) end end end
end
local still = {}
for r = 0, 19 do for c = 0, 29 do
  local ch = cells[r][c]
  if (ch == "#" or ch == "|") and not (c > 0 and cells[r][c - 1] == ch) then
    local w = 1
    while cells[r][c + w] == ch do w = w + 1 end
    still[#still + 1] = { x = c * CELL, y = r * CELL, w = w * CELL, h = CELL }
  end
end end

-- first: whom to go for
local function room(first)
  local f = { solids = {}, still = still, movers = {}, t = 0, lost = 0, by = {}, first = first }
  for i, s in ipairs(still) do f.solids[i] = s end
  for _, o in ipairs(Obstacle.find(cells, {}, 552).moving) do
    local m = Obstacle.new(o)
    f.movers[#f.movers + 1], f.solids[#f.solids + 1] = m, m.solid
  end
  assert(#f.movers == 4, "two chairs and two lamps")
  f.boss = Spiders({ x = 480, y = 512 }, nil, { x = 896, y = 320, w = 32, h = 128 }, ARENA)
  f.boss.movers = f.movers
  f.frog = F.frog(120, 484, { "doubleJump", "wall" })
  return f
end

-- the way up, with nobody about: the net, a chair, the lamp over it. One sinks, its twin rises, and both go back
do
  local f = room()
  f.boss = { update = function() end, parts = {}, cageHits = function() end }
  f.frog.x = 260
  local chair, other, lamp
  for _, m in ipairs(f.movers) do
    if m.o.ch == "8" and m.o.x < 480 then chair = m elseif m.o.ch == "8" then other = m elseif m.o.x < 480 then lamp = m end
  end
  local function on(m) return f.frog.grounded and math.abs(f.frog.y + 28 - m.solid.y) < 2 and f.frog.x + 26 > m.solid.x and f.frog.x < m.solid.x + 64 end
  local function hop(m) -- a double jump onto it
    local from = f.t
    while not on(m) and f.t < from + 2 do
      step(f, function(_, h)
        local t, x = f.t - from, m.solid.x + 32 - f.frog.x - 13
        h.jump = t < 0.3 or t > 0.32 and t < 0.6
        if math.abs(x) > 8 and (t > 0.25) then h.x = x > 0 and 1 or -1 end
      end)
    end
    return on(m)
  end
  local rest, high = chair.solid.y, other.solid.y
  assert(hop(chair), "no way onto a chair")
  for _ = 1, 45 do step(f) end
  assert(on(chair) and chair.solid.y > rest + 25 and math.abs(other.solid.y - high + chair.solid.y - rest) <= 1, "a chair should sink under the frog and lift its twin as far")
  for _ = 1, 200 do step(f, function(_, h) if on(chair) then h.x = 1 end end) end
  assert(chair.solid.y == rest and other.solid.y == high, "the chairs should come back to rest")
  assert(hop(chair) and hop(lamp), "no way from a chair onto the lamp")
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, st, pace = k.T, k.state, k:pace()
  local px, ph = p.x + 13, 512 - p.y - 28
  local function to(x, near) if math.abs(x - px) > (near or 8) then h.x = x > px and 1 or -1 return false end return true end
  local function away(x, room) -- from x, to the side with more room
    if math.abs(px - x) > room then return end
    if not f.way then f.way = px >= x and 1 or -1 if x + f.way * room < 90 or x + f.way * room > 870 then f.way = -f.way end end
    h.x = f.way
  end
  local function poke(b) -- from under it, jumping if it hangs too high
    if not to(b.cx, b.w / 2 - 6) then return end
    if b.u > 20 then
      h.y = -1
      if b.u > ph + 70 then h.jump = p.grounded and not f.held or not p.grounded and (p.vy < -80 or p.vy > 20 and b.u > ph + 60 and not f.held) end
      h.attack = b.u < ph + 100 and f.t % 0.1 < 0.05
    else
      if p.facing ~= (b.cx > px and 1 or -1) and p.grounded and math.abs(b.cx - px) > 4 then h.x = b.cx > px and 1 or -1 end
      h.attack = f.t % 0.1 < 0.05
    end
  end
  if st ~= f.was then f.was, f.way = st, nil end
  local him, her, m = k.him, k.her, k.move
  if st == "sleep" then h.x = 1
  elseif st == "diveTell" or st == "dive" then if k.t > 0.42 * pace then away(k.aim, 95) end
  elseif st == "presentTell" or st == "present" then if k.t > 0.62 * pace then away(k.aim, 80) end
  elseif st == "needleTell" or st == "needle" then if k.t > 0.47 * pace then away(k.aim, 60) end
  elseif st == "throwTell" or st == "throw" then
    h.jump = st == "throw" and math.abs(him.cx - px) < 175 and (him.cx - px) * k.way < 40
  elseif st == "hem" then h.jump = math.abs(k.hemX - px) < 130 and (k.hemX - px) * k.way < 20
  elseif st == "embraceTell" or st == "embrace" then away(her.cx, 175)
  elseif st == "rope" or st == "ropeTell" then
    local now = st == "rope" and k.t / pace or k.t / pace - T.rope.tell
    h.jump = now > -0.22 and now < 1.75 and (now + 0.22) % T.ropeEvery < 0.25
  elseif st == "tearTell" then away(her.cx, 240)
  elseif st == "tear" then
    local far = (px - her.cx) * k.way
    if far > -90 and far < 215 then h.jump = p.grounded and not f.held or p.vy < -100 or p.vy > 0 and ph < 105 and far > -80 and not f.held if ph > 20 then h.x = -k.way end end
  elseif st == "bounceTell" or st == "bounce" then if st == "bounce" and k.t > 0.24 and (him.cx - px) * k.way < 40 then h.x = -(k.way or 1) end
  elseif k.light and k.t < 1.6 then to(k.light.x)
  elseif st == "open" and m == "needle" then poke(k.alone and her or k.thorn)
  elseif st == "open" and (m == "hem" or m == "embrace" or m == "tear") then poke(her)
  elseif st == "open" and m == "rope" then poke(f.first == "him" and not him.gone and him or her)
  elseif st == "open" then if f.first == "him" or k.alone then poke(him) end
  elseif st == "broken" then poke(k.down)
  elseif st == "let" then if k.t > 1.2 then poke(k.knot) end
  elseif st == "turn" and k.alone == her then if math.abs(px - her.cx) < 190 then away(her.cx, 200) end
  elseif st == "turn" then to(math.max(250, math.min(710, px)), 4) end
  f.held = h.jump
end

local function fight(does, first, draw)
  local f = room(first)
  while f.boss.state ~= "dead" and f.frog.hp > 0 and f.t < 300 do
    if draw then f.boss:draw() for _, part in ipairs(f.boss.parts) do part:draw() end for _, m in ipairs(f.movers) do m:draw() end end
    step(f, does)
  end
  return f
end

local show = os.getenv("PAIR")
local N, wins, lost, time, seen, why, left = 40, 0, 0, 0, {}, {}, { him = 0, her = 0 }
local start = Spiders.start
function Spiders:start(m, chained) local name = m .. (chained and "+" or "") seen[name] = (seen[name] or 0) + 1 start(self, m, chained) end
for seed = 1, N do
  math.randomseed(seed)
  local f = fight(answers, seed % 2 == 0 and "him" or "her", seed == 1)
  if f.boss.state == "dead" then wins = wins + 1 end
  if f.boss.alone then left[f.boss.alone == f.boss.him and "him" or "her"] = left[f.boss.alone == f.boss.him and "him" or "her"] + 1 end
  lost, time = lost + f.lost, time + f.t
  for _, w in ipairs(f.by) do local s = w:match("%S+") why[s] = (why[s] or 0) + 1 end
  if show and (f.lost > 0 or f.boss.state ~= "dead") then print(seed, f.boss.state, "health " .. f.boss.hp, "lost " .. f.lost, ("%.0f s"):format(f.t), table.concat(f.by, ", ")) end
end
Spiders.start = start
if show then
  for m, n in pairs(seen) do print(m, n) end
  for m, n in pairs(why) do print("hurt by " .. m, n) end
  print("wins", wins, "lights lost each", lost / N, "seconds each", time / N, "left alone: him " .. left.him .. ", her " .. left.her)
end
assert(wins == N and lost <= N / 4, ("the answers should win: %d of %d, %d lights lost"):format(wins, N, lost))
assert(left.him >= 3 and left.her >= 3, "both endings should come up")
for _, m in ipairs({ "dive", "present", "throw", "needle", "hem", "rope", "tear", "bounce" }) do assert((seen[m] or 0) >= N / 4, "they hardly ever do: " .. m) end

-- no habit gets through
for name, does in pairs({
  standing = function(f, h) h.y = -1 h.attack = f.t % 0.1 < 0.05 end,
  jumping = function(f, h) h.y = -1 h.jump = f.t % 0.7 < 0.3 h.attack = f.t % 0.1 < 0.05 end,
  ["backing off"] = function(f, h) h.x = f.frog.x + 13 > f.boss.x and 1 or -1 h.attack = f.t % 0.1 < 0.05 end,
  chasing = function(f, h) -- whoever is lower, mashing
    local k, px = f.boss, f.frog.x + 13
    local b = (k.him.gone or not k.her.gone and k.her.u < k.him.u) and k.her or k.him
    if math.abs(b.cx - px) > 10 then h.x = b.cx > px and 1 or -1 end
    h.y, h.jump, h.attack = -1, f.t % 0.5 < 0.25, f.t % 0.1 < 0.05
  end,
}) do
  local won = 0
  for seed = 1, 10 do
    math.randomseed(seed)
    local f = room()
    f.frog.x = 400
    while f.boss.state ~= "dead" and f.boss.state ~= "let" and f.frog.hp > 0 and f.t < 200 do step(f, does) end
    if f.boss.hp <= 0 then won = won + 1 end
  end
  if show then print(name, "wins " .. won .. " of 10") end
  assert(won <= 1, name .. " should not win: " .. won .. " of 10")
end
F.done()

-- Fleet's fight (libs/fleet.lua), played by the real frog with the answers of concept/bosses/later.md (tests/trial.lua). FLEET=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 128, x1 = 768, top = 96, floor = 448 }
local DOOR = { x = 96, y = 288, w = 32, h = 128 }
local Fleet = require("libs.fleet")

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, px, mid, st, t, pace = k.T, p.x + 13, k:middle(), k.state, k.t, k:pace()
  local gap, toward, ahead = k:gapTo(p), px < mid and 1 or -1, (px - mid) * k.dir > 0
  local middle = px < 448 and 1 or -1
  local function to(x) if math.abs(x - px) > 8 then h.x = x > px and 1 or -1 end end
  if f.up then h.jump = f.up < 0.3 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up = nil end end
  local function jump() if p.grounded and not f.up then f.up = 0 h.jump = true end end
  local function aside(x) -- off the spot, toward her side of it, as she slides on past it
    local d = mid < x and -1 or 1
    if x + d * 100 < A.x0 + 16 or x + d * 100 > A.x1 - 16 then d = -d end
    if math.abs(px - x) < 120 then h.x = d end
  end
  local function poke() if gap < 42 then if p.facing ~= toward and p.grounded then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end end
  if st == "sleep" then h.x = 1
  elseif st == "flingTell" or st == "fling" then
    local eta = gap / (T.dash / pace) + (st == "flingTell" and T.fling.tell * pace - t or 0)
    if ahead and eta < 0.13 then jump() end
    if not p.grounded then h.x = -k.dir end
  elseif st == "ringTell" or st == "ring" then
    local onFloor = st == "ringTell" or k:feet() > A.floor - 2
    local eta = gap / T.ringSpeed + (st == "ringTell" and T.ring.tell * pace - t or 0)
    if onFloor and ahead and eta < 0.14 then jump() end
    if not p.grounded and onFloor then h.x = -k.dir elseif p.grounded and (px < A.x0 + 200 or px > A.x1 - 200) and (eta > 0.3 or not ahead or not onFloor) then h.x = middle end
  elseif st == "diveTell" or st == "flurryTell" or st == "waitTell" then
    local time = st == "diveTell" and T.diveTell or st == "flurryTell" and T.flurry.tell or T.waits[k.darts + 1]
    if t > time * pace * 0.61 then aside(k.aim) end
  elseif st == "dive" or st == "dart" then aside(k.aim)
  elseif st == "clawsTell" then if gap < 110 and t > 0.3 then h.x = -toward end
  elseif st == "claws" then
    local beat = (T.swipe + T.between) * pace
    if t > 2 * beat - 0.1 and ahead or not p.grounded then if p.grounded and t < 2 * beat then jump() end if not p.grounded then h.x = toward end else h.x = ahead and k.dir or 0 end
  elseif st == "pounceTell" then if t > T.pounce.tell * pace * 0.62 then h.x = toward end
  elseif st == "pounce" then if math.abs(px - k.aim) < 110 or (px - k.aim) * k.dir > 0 then h.x = -k.dir end
  elseif st == "down" and k.light and t < 1.7 then to(k.light.x)
  elseif st == "open" or st == "down" then poke()
  elseif st == "gap" and gap < 60 then h.x = -toward end
end

-- the light poked out of the air trips her, and not again right after
F.begin()
local floor = { { x = 0, y = A.floor, w = 960, h = 200 }, { x = 0, y = 0, w = A.x0, h = 600 }, { x = A.x1, y = 0, w = 192, h = 600 } }
local function thrown(wary)
  local f = { frog = F.frog(300, A.floor - 28, { "doubleJump" }), boss = Fleet({ x = 600, y = A.floor }, nil, DOOR, A), solids = floor, t = 0, lost = 0, by = {} }
  f.boss.met = true
  while f.boss.state ~= "gap" do F.step(f) f.frog.invuln = 99 end
  f.boss:start("fling") f.boss.wary = wary
  local tripped
  while f.boss.state ~= "open" and f.t < 20 do
    f.frog.invuln = 99
    local x = f.boss:lampAt()
    F.step(f, function(_, h) h.x = f.t < 0.1 and 1 or nil h.attack = x and f.boss.state == "flingTell" and math.abs(x - 340) < 70 end)
    tripped = tripped or f.boss.state == "trip"
  end
  return tripped, f.boss:openFor()
end
local yes, long = thrown(0)
local no, short = thrown(9)
assert(yes and not no and long > 2 * short, "the light can be poked out of the air, once in a while")
F.done()

require("tests.trial")({ name = "fleet", kind = Fleet, arena = A, home = { x = 480, y = A.floor }, door = DOOR, frog = { 140, 420 }, abilities = { "doubleJump", "wall", "dash" },
  enter = function(_, h) h.x = 1 end, moves = { "fling", "walls", "claws", "pounce", "ring", "flurry" }, chains = { "claws", "pounce", "fling" }, answers = answers })

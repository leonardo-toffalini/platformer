-- Molt's fight (libs/molt.lua), played by the real frog with the answers of concept/bosses/cradlewood.md (tests/trial.lua). MOLT=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 224, x1 = 896, top = 192, floor = 480, door = { x = 160, y = 384, w = 64, h = 96 } }

local function poke(f, h, half)
  local p, k = f.frog, f.boss
  local d = k:middle() - p.x - 13
  local toward = d > 0 and 1 or -1
  if math.abs(d) - half < 48 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st = p.x + 13, k:middle(), k.state
  local d, toward = math.abs(px - mid), px < mid and 1 or -1
  if f.up then h.jump = f.up < 0.3 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up = nil end end
  local low, busy
  local function runner(x, dir, lead) -- jump over it as it gets here
    local ahead = (px - x) * dir
    if ahead > -20 and ahead < lead and p.grounded and not f.up then f.up = 0 end
  end
  if st == "sleep" then h.x = 1 return end
  if st == "rush" or st == "pincer" then runner(mid, k.dir, 135) busy = true end
  if st == "wings" or st == "wingsTell" then low, busy = true, true end
  if st == "leapTell" and k.t > k.T.leap.tell * k:pace() * 0.6 or st == "leap" then f.way = f.way or toward h.x = f.way busy = true
  elseif st ~= "leap" then f.way = nil end
  if st == "hookTell" or st == "hook" then if k.t > 0.25 and d < 145 then h.x = -toward end busy = true end
  for _, o in ipairs(k.husks) do -- what her skins are about to do
    local ox, soon = o.x + 39, o.t > -0.3
    if soon and o.move == "rush" then
      if o.t >= 0 then runner(ox, o.dir, 135) elseif math.abs(ox - px) < 95 then h.x = px < ox and -1 or 1 busy = true end
    elseif soon and o.move == "wings" then low = true if math.abs(ox - px) < 70 and o.t < 0 then busy = true end
    elseif o.move == "leap" and o.t > -0.1 then
      local gx = o.goalX + 39
      if math.abs(px - gx) < 90 then h.x = px < gx and (gx > A.x0 + 130 and -1 or 1) or (gx < A.x1 - 130 and 1 or -1) busy = true end
    elseif o.t > -0.6 and o.move == "hook" and (px - ox) * o.dir > -45 and (px - ox) * o.dir < 150 then
      h.x = o.dir busy = true
      if (o.dir > 0 and px > A.x1 - 30) or (o.dir < 0 and px < A.x0 + 30) then h.x = -o.dir end
    end
  end
  if busy or f.up and not low then return end
  if st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then poke(f, h, 39) end
end

require("tests.trial")({ name = "molt", kind = require("libs.molt"), arena = A, home = { x = 624, y = 480 }, door = A.door, frog = { 235, 452 }, abilities = { "doubleJump" },
  enter = function(_, h) h.x = 1 end, moves = { "rush", "leap", "wings", "pincer", "hook" }, chains = { "leap", "wings", "rush" }, answers = answers })

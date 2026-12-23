-- Vesper's fight (libs/vesper.lua), played by the real frog with the answers of concept/bosses/cradlewood.md (tests/trial.lua). VESPER=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 224, x1 = 896, top = 64, floor = 448, door = { x = 160, y = 64, w = 64, h = 288 } }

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
  local tell = k.move and k.T[k.move].tell * k:pace() or 1
  local settled = k.t > tell * 0.6
  if st == "sleep" then h.x = 1
  elseif st == "lowTell" then if k.t > tell - 0.13 and p.grounded and not f.up then f.up = 0 end
  elseif (st == "moonTell" and settled) or st == "moon" then
    if not f.way then f.way = k.aim < (A.x0 + A.x1) / 2 and 1 or -1 end
    if math.abs(px - k.aim) < 90 then h.x = f.way end
  elseif (st == "pounceTell" and settled) or st == "pounce" then f.way = f.way or toward h.x = f.way
  elseif st == "cuffTell" or st == "cuff" then if k.t > 0.25 and d < 145 then h.x = -toward end
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then poke(f, h, 33) end
  if not st:find("moon") and not st:find("pounce") then f.way = nil end
end

require("tests.trial")({ name = "vesper", kind = require("libs.vesper"), arena = A, home = { x = 592, y = 448 }, door = A.door, frog = { 235, 420 }, abilities = { "doubleJump" },
  enter = function(_, h) h.x = 1 end, moves = { "low", "high", "moon", "pounce", "cuff" }, chains = { "low", "high", "pounce" }, answers = answers })

-- Briar's fight (libs/briar.lua), played by the real frog with the answers of concept/bosses/cradlewood.md (tests/trial.lua). BRIAR=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 32, x1 = 896, top = 64, floor = 480, door = { x = 896, y = 352, w = 64, h = 128 }, other = { x = 32, y = 32, w = 96, h = 32 } }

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
  local function leap() if p.grounded and not f.up then f.up = 0 end end
  if f.up then h.jump = f.up < 0.3 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up = nil end end
  local settled = k.move and k.t > k.T[k.move].tell * k:pace() * 0.6
  if st == "sleep" then h.x = -1
  elseif (st == "stoopTell" and settled) or st == "stoop" then h.x = f.way or toward f.way = h.x -- under her
  elseif st == "skim" then if (px - mid) * k.dir > 0 and d < 160 then leap() end
  elseif st == "cast" and k.thorns then
    local c = k.thorns
    if c.mode == "back" and (c.x - px) * -c.dir < 0 and math.abs(c.x - px) < 120 then leap() end
  elseif st == "bloomTell" then if k.t > k.T.bloom.tell * k:pace() - 0.17 then leap() end
  elseif st == "bloom" then local at = k.T.bloomAgain * k:pace() if k.t > at - 0.17 and k.t < at then leap() end
  elseif st == "wingTell" or st == "wing" then if k.t > 0.25 and d < 140 then h.x = -toward end
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif (st == "open" or st == "down") and k.y > A.floor - 120 then poke(f, h, 30) end
  if st ~= "stoop" and st ~= "stoopTell" then f.way = nil end
end

require("tests.trial")({ name = "briar", kind = require("libs.briar"), arena = A, home = { x = 400, y = 480 }, door = A.door, frog = { 860, 452 }, abilities = { "doubleJump" },
  solids = { { x = 32, y = 96, w = 96, h = 12, oneway = true }, { x = 32, y = 224, w = 96, h = 12, oneway = true }, { x = 160, y = 352, w = 128, h = 12, oneway = true } },
  enter = function(_, h) h.x = -1 end, moves = { "stoop", "skim", "cast", "bloom", "wing" }, chains = { "skim", "cast", "stoop" }, answers = answers })

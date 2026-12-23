-- Stilt's fight (libs/stilt.lua), played by the real frog with the answers of concept/bosses/cradlewood.md (tests/trial.lua). STILT=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 160, x1 = 800, top = 96, floor = 512, door = { x = 448, y = 0, w = 192, h = 32 } }

local function poke(f, h, half)
  local p, k = f.frog, f.boss
  local d = k:middle() - p.x - 13
  local toward = d > 0 and 1 or -1
  if math.abs(d) - half < 48 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, st = p.x + 13, k.state
  local tell = k.move and k.T[k.move].tell * k:pace() or 1
  local settled = k.t > tell * 0.6
  if f.up then h.jump = f.up < 0.3 or f.twice and f.up > 0.32 and f.up < 0.62 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up, f.twice = nil, nil end end
  if st == "sleep" then h.x = -1 return end -- off the shelf
  if st == "cage" then
    if k.t > k.T.cageTime and math.abs(px - k.aim) < 45 then f.way = f.way or (k.aim < (A.x0 + A.x1) / 2 and 1 or -1) h.x = f.way end
  elseif st == "scythe" then
    for _, b in ipairs(k.blades) do local ahead = (px - b.x) * b.dir if b.t >= 0 and ahead > -20 and ahead < 125 and p.grounded and not f.up then f.up = 0 end end
  elseif st == "rakeTell" then if k.t > tell - 0.3 and p.grounded and not f.up then f.up, f.twice = 0, true end
  elseif st == "pinTell" or st == "pin" then if px < A.x0 + 80 then h.x = 1 elseif px > A.x1 - 80 then h.x = -1 end
  elseif (st == "dropTell" and settled) or st == "drop" then
    f.way = f.way or (k.aim < (A.x0 + A.x1) / 2 and 1 or -1)
    if math.abs(px - k.aim) < 85 then h.x = f.way end
  elseif st == "down" and k.light and k.t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif (st == "open" or st == "down") and k.y > A.floor - 150 then poke(f, h, 31) end
  if not st:find("cage") and not st:find("drop") then f.way = nil end
end

require("tests.trial")({ name = "stilt", kind = require("libs.stilt"), arena = A, home = { x = 336, y = 512 }, door = A.door, frog = { 540, 420 }, abilities = { "doubleJump", "wall" },
  solids = { { x = 512, y = 192, w = 128, h = 12, oneway = true } },
  moves = { "cage", "scythe", "rake", "drop", "pin" }, chains = { "drop", "cage", "pin", "scythe" }, answers = answers })

-- and there is a way out of his room again: up a wall, over to the shelf under the shaft, and up the shaft (without it nobody got out)
F.begin()
local solids = { { x = 0, y = 512, w = 1000, h = 100 }, { x = 0, y = -600, w = 160, h = 1200 }, { x = 800, y = -600, w = 160, h = 1200 },
  { x = 160, y = -600, w = 288, h = 696 }, { x = 640, y = -600, w = 160, h = 696 }, { x = 512, y = 192, w = 128, h = 12, oneway = true } }
local f = { frog = F.frog(774, 484, { "doubleJump", "wall" }), solids = solids, t = 0, lost = 0, by = {},
  boss = { update = function() end, isSolidToPlayer = function() return false end, isHarmless = function() return true end, cageHits = function() end } }
local phase, since = "wall", 0
while f.t < 20 and f.frog.y > -60 do
  F.step(f, function(_, h)
    local p = f.frog
    since = since + F.DT
    local function go(to) phase, since = to, 0 end
    if phase == "wall" then h.x = 1 h.jump = f.t % 0.4 < 0.25 if p.y < 180 then go("over") end
    elseif phase == "over" then h.x = since < 0.15 and 1 or -1 h.jump = since > 0.15 and since < 0.4 or since > 0.5 and since < 0.75
      if p.grounded and p.y < 170 then go("shelf") elseif p.grounded and since > 0.3 then go("wall") end
    elseif phase == "shelf" then h.jump = since > 0.1 and since < 0.4 or since > 0.42 and since < 0.72 h.x = since > 0.5 and 1 or 0 if since > 0.9 then go("shaft") end
    else h.x = 1 h.jump = f.t % 0.4 < 0.25 if p.grounded then go(p.y < 170 and "shelf" or "wall") end end
  end)
end
F.done()
assert(f.frog.y <= -60, ("out of his room again: stuck at %.0f, %.0f"):format(f.frog.x, f.frog.y))

-- Snarl's fight (libs/snarl.lua), played by the real frog with the answers of concept/bosses/tangle.md (tests/trial.lua). SNARL=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 96, x1 = 864, top = 96, floor = 480, door = { x = 320, y = 0, w = 128, h = 32 } }

local function poke(f, h, half)
  local p, k = f.frog, f.boss
  local d = k:middle() - p.x - 13
  local toward = d > 0 and 1 or -1
  if math.abs(d) - half < 48 then if p.grounded and p.facing ~= toward then h.x = toward end h.attack = f.t % 0.1 < 0.05 else h.x = toward end
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local px, mid, st, t = p.x + 13, k:middle(), k.state, k.t
  local d, toward = math.abs(px - mid), px < mid and 1 or -1
  local room = px < (A.x0 + A.x1) / 2 and 1 or -1 -- the side with more of it
  if f.up then h.jump = f.up < 0.3 or f.twice and f.up > 0.36 and f.up < 0.62 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up, f.twice = nil, nil end end
  local tell = k.move and k.T[k.move].tell * k:pace() or 1
  local settled = t > tell * 0.6
  local function jump(twice) if p.grounded and not f.up then f.up, f.twice = 0, twice end end
  local function off(x, far) if math.abs(px - x) < far then f.way = f.way or (math.abs(px - x) < 8 and room or px < x and -1 or 1) if px - A.x0 < 40 then f.way = 1 elseif A.x1 - px < 40 then f.way = -1 end h.x = f.way end end

  if st == "wheel" then if (mid - px) * k.dir < 0 and d < 39 + 13 + 105 then jump(true) end
  elseif (st == "flailTell" and settled) or st == "flail" then
    local m = k.mates[1]
    if st == "flail" and t > 0.5 * k:pace() + 0.1 then if (m.x - px) * (mid - px) < 0 and math.abs(m.x - px) < 150 and m.bites then jump() end else off(k.aim, 75) end
  elseif (st == "heapTell" and settled) or st == "heap" then
    if px - k.aim > 92 then h.x = -1 elseif px - k.aim < -92 then h.x = 1 else off(k.aim, 80) end
  elseif st == "tugTell" then if d < 110 then h.x = -toward end
  elseif st == "tug" then for _, m in ipairs(k.mates) do if d > 80 and (px - m.x) * m.dir > 0 and math.abs(px - m.x) < 130 then jump() end end
  elseif st == "biteTell" or st == "bite" then if t > 0.22 and d < 150 then h.x = -toward end
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then poke(f, h, 34) end
  if st == "gap" then f.way = nil end
end

require("tests.trial")({ name = "snarl", kind = require("libs.snarl"), arena = A, home = { x = 496, y = A.floor }, door = A.door, frog = { 380, 300 }, abilities = { "doubleJump", "wall" },
  enter = function() end, moves = { "wheel", "flail", "heap", "tug", "bite" }, chains = { "wheel", "flail", "heap", "tug" }, answers = answers })

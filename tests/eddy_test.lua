-- Eddy's fight (libs/eddy.lua), played by the real frog with the answers of concept/bosses/tangle.md (tests/trial.lua). EDDY=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 160, x1 = 896, top = 64, floor = 448, door = { x = 896, y = 352, w = 64, h = 96 }, other = { x = 768, y = 0, w = 128, h = 64 } }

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

  if st == "sleep" then h.x = -1
  elseif st == "slide" then if (mid - px) * k.dir < 0 and d < 40 + 13 + 85 then jump() end
  elseif st == "rain" then local to = k.patch + k.walks * 12 if math.abs(px - to) > 5 then h.x = px < to and 1 or -1 end
  elseif st == "rainTell" then if settled and math.abs(px - k.aim) > 8 then h.x = px < k.aim and 1 or -1 end
  elseif (st == "spoutTell" and settled) or st == "spout" then off(k.aim, 85)
  elseif st == "slapTell" or st == "slap" then if t > 0.22 and d < 155 then h.x = -toward end
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then poke(f, h, 40) end
  if st == "gap" then f.way = nil end
end

require("tests.trial")({ name = "eddy", kind = require("libs.eddy"), arena = A, home = { x = 560, y = A.floor }, door = A.door, frog = { 850, 420 }, abilities = { "doubleJump", "wall" },
  enter = function(_, h) h.x = -1 end, moves = { "slide", "twirl", "rain", "spout", "slap" }, chains = { "slide", "twirl", "spout" }, answers = answers })

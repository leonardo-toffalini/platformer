-- Cleave's fight (libs/cleave.lua), played by the real frog with the answers of concept/bosses/tangle.md (tests/trial.lua). CLEAVE=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 64, x1 = 896, top = 96, floor = 416, door = { x = 0, y = 256, w = 64, h = 160 } }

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

  local low, x
  for _, c in ipairs(k.cuts) do
    if c.t < c.wait + k.T.opens then
      if c[2] == c[4] and k.move == "draw" then low = c.wait - c.t elseif c[1] == c[3] and k.move == "weave" and (not x or math.abs(c[1] - px) < math.abs(x - px)) then x = c[1] end
    end
  end
  if st == "sleep" then h.x = 1
  elseif st == "draw" then if low and low < 0.16 and low > 0 then jump() end
  elseif st == "weaveTell" and settled then off(k.aim, 56)
  elseif st == "weave" and x then if math.abs(px - x) < 48 then off(x, 48) else f.way = nil end
  elseif st == "hemTell" or st == "hem" then if settled or st == "hem" then if math.abs(px - k.aim) > 10 then h.x = px < k.aim and 1 or -1 end end
  elseif (st == "crossTell" and settled) or st == "cross" then off(k.aim, 200)
  elseif st == "answer" then jump(true)
  elseif st == "reapTell" or st == "reap" then if t > 0.15 and d < 165 then h.x = -toward end
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then f.way = nil poke(f, h, 25) end
  if st == "gap" then f.way = nil end
end

require("tests.trial")({ name = "cleave", kind = require("libs.cleave"), arena = A, home = { x = 464, y = A.floor }, door = A.door, frog = { 70, 388 }, abilities = { "doubleJump", "wall", "dash" },
  enter = function(_, h) h.x = 1 end, moves = { "draw", "hem", "cross", "weave", "table", "reap" }, chains = { "draw", "hem", "cross" }, answers = answers })

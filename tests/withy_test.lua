-- Withy's fight (libs/withy.lua), played by the real frog with the answers of concept/bosses/tangle.md (tests/trial.lua). WITHY=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 64, x1 = 768, top = 96, floor = 480, door = { x = 768, y = 96, w = 64, h = 192 } }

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

  if st == "sleep" then h.x = toward
  elseif st == "arrow" then if (mid - px) * k.dir < 0 and d < 88 + 150 then jump() end
  elseif (st == "toppleTell" and settled) or st == "topple" then f.way = f.way or toward h.x = f.way
  elseif (st == "wheelTell" and settled) or st == "wheel" then
    local near for _, m in ipairs(k:marks()) do if not near or math.abs(m - px) < math.abs(near - px) then near = m end end
    if near then off(near, 100) end
  elseif (st == "dropTell" and settled) or st == "drop" then off(k.aim, 125)
  elseif st == "lashTell" or st == "lash" then if t > 0.22 and d < 150 then h.x = -toward end
  elseif k.grew and (st == "sprout" or st == "open" and k:openFor() - t < 0.45) then off(k.grew, 122)
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then f.way = nil poke(f, h, k.w / 2) end
  if st == "gap" then f.way = nil end
end

require("tests.trial")({ name = "withy", kind = require("libs.withy"), arena = A, home = { x = 416, y = A.floor }, door = A.door, frog = { 700, 452 }, abilities = { "doubleJump", "wall" },
  enter = function(_, h) h.x = -1 end, moves = { "arrow", "topple", "wheel", "drop", "lash" }, chains = { "topple", "drop", "arrow" }, answers = answers })

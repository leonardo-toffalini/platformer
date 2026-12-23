-- The heron's fight (libs/heron.lua), played by the real frog with the answers of concept/bosses/later.md (tests/trial.lua). HERON=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 64, x1 = 896, top = 0, floor = 456, door = { x = 32, y = -384, w = 32, h = 832 } }

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, px, mid, st, t = k.T, p.x + 13, k:middle(), k.state, k.t
  local toward, room = px < mid and 1 or -1, px < (A.x0 + A.x1) / 2 and 1 or -1 -- room: the side with more of it
  if f.up then h.jump = f.up < 0.3 or f.twice and f.up > 0.34 and f.up < 0.62 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up, f.twice = nil, nil end end
  local tell = k.move and T[k.move].tell * k:pace() or 1
  local settled = t > tell * 0.6
  local function jump(twice) if p.grounded and not f.up then f.up, f.twice = 0, twice end end
  local function off(x, far) if math.abs(px - x) < far then f.way = f.way or (math.abs(px - x) < 8 and room or px < x and -1 or 1) if px - A.x0 < 40 then f.way = 1 elseif A.x1 - px < 40 then f.way = -1 end h.x = f.way end end
  local function poke(x, half)
    local d = x - px
    local to = d > 0 and 1 or -1
    if math.abs(d) - half < 48 then if p.grounded and p.facing ~= to then h.x = to end h.attack = f.t % 0.1 < 0.05 else h.x = to end
  end

  if st == "sleep" then h.x = 1
  elseif st == "stabTell" and settled or st == "stab" then off(k.aim, 66)
  elseif st == "stompTell" then off(mid + k.dir * T.foot, 90)
  elseif st == "gate" then if math.abs(k:gateX() - px) < 125 and (k:gateX() - px) * k.dir > 0 then jump(true) end
  elseif st == "kickTell" or st == "kick" then off(mid, 165)
  elseif st == "other" then f.way = f.way or room if px < A.x0 + 30 then f.way = 1 elseif px > A.x1 - 30 then f.way = -1 end h.x = f.way
  elseif st == "fly" then if k.fin and math.abs(k.fin - px) < 105 and (k.fin - px) * k.way > 0 then jump() end
  elseif st == "dive" and t > T.hangs then off(k.aim, 90)
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then
    f.way = nil
    local x = k:browAt()
    if x then poke(x, 36) elseif k:standing() then poke(mid, 48) end
  end
  if st == "gap" then f.way = nil end
  for _, w in ipairs(k.waves) do if (px - w.x) * w.dir > 0 and math.abs(px - w.x) < 95 then jump() end end
  for _, o in ipairs(k.holes) do -- not into a hole
    local d = o.x - px
    if o.t < T.crackTime + T.holeTime and o.t > T.crackTime - 0.35 then
      if math.abs(d) < o.wide + 14 then if p.grounded then h.x = d > 0 and -1 or 1 if px - A.x0 < 30 or A.x1 - px < 30 then jump() end end
      elseif h.x and h.x * d > 0 and math.abs(d) < o.wide + 44 then jump(true) end
    end
  end
end

require("tests.trial")({ name = "heron", kind = require("libs.heron"), arena = A, home = { x = 560, y = A.floor }, door = A.door, frog = { 70, 428 }, abilities = { "doubleJump", "wall", "dash" },
  enter = function(_, h) h.x = 1 end, moves = { "stab", "stomp", "gate", "kick", "fly", "dive", "other" }, chains = { "stab", "gate" }, answers = answers })

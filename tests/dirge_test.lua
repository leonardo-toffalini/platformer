-- Dirge's fight (libs/dirge.lua), played by the real frog with the answers of concept/bosses/tangle.md (tests/trial.lua). DIRGE=1 prints how it went.
local F = require("tests.fight")
local A = { x0 = 96, x1 = 864, top = 96, floor = 480, door = { x = 704, y = 0, w = 96, h = 32 } }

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

  if st == "tuneTell" then if d < 330 then h.x = -toward end
  elseif st == "tune" then
    for _, n in ipairs(k.song) do if n.x and not n.high and (px - n.x) * k.dir > 0 and math.abs(px - n.x) < 100 then jump() if f.up and f.up > 0.12 then h.jump = false end end end
  elseif (st == "pipesTell" and settled) or st == "pipes" then
    local turn = st == "pipes" and t > k.T.pipeTime + 0.02 and 1 or 0
    if t > k.T.pipeThen * k:pace() + k.T.pipeTime then turn = nil end
    if turn then
      local best
      for _, x in ipairs(k:pipesAt(1 - turn)) do local c = x + 32 if not best or math.abs(c - px) < math.abs(best - px) then best = c end end
      if math.abs(best - px) > 6 then h.x = px < best and 1 or -1 end
    end
  elseif st == "breathTell" or st == "breath" then if d > 85 then h.x = toward end
  elseif (st == "tollTell" and settled) or st == "toll" then
    if k.rolls then for _, r in ipairs(k.rolls) do if (px - r.x) * r.dir > 0 and math.abs(px - r.x) < 85 then jump() end end else off(k.aim, 130) end
  elseif st == "swatTell" or st == "swat" then if t > 0.18 and d < 155 then h.x = -toward end
  elseif st == "down" and k.light and t < 1.7 then h.x = k.light.x > px and 1 or -1
  elseif st == "open" or st == "down" then poke(f, h, 41) end
  if st == "gap" then f.way = nil end
end

require("tests.trial")({ name = "dirge", kind = require("libs.dirge"), arena = A, home = { x = 464, y = A.floor }, door = A.door, frog = { 740, 300 }, abilities = { "doubleJump", "wall" },
  enter = function() end, moves = { "tune", "pipes", "breath", "toll", "swat" }, chains = { "tune", "toll", "pipes", "swat" }, answers = answers })

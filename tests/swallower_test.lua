-- The Swallower's fight (libs/swallower.lua) in her own room, on her own coils, played by the real frog with the answers of
-- concept/bosses/later.md (tests/trial.lua). SWALLOWER=1 prints how it went. And the spit she gives (libs/spit.lua).
local F = require("tests.fight")
local cells = {}
for _, p in ipairs(dofile("maps/meadow/layout.lua").panes) do if p.id == "B" then cells = p.rows end end
local A = { x0 = 64, x1 = 896, top = 64, floor = 416, door = { x = 0, y = 256, w = 64, h = 160 }, pool = { 256, 704 }, water = 552, coils = {} }
for c, run in cells[14]:gmatch("()(%++)") do A.coils[#A.coils + 1] = { x = (c - 1) * 32, y = 416, w = #run * 32 } end
assert(#A.coils == 3 and cells[14]:find("#", 9, true) == 23 and cells[14]:sub(8, 9) == "#.", "her room isn't what the test thinks")

local function build(f)
  local s = f.solids
  s[1] = { x = -200, y = A.floor, w = 456, h = 400 }
  s[#s + 1] = { x = 704, y = A.floor, w = 456, h = 400 }
  f.still, f.movers, f.water = {}, f.boss.coils, A.water
  for i, v in ipairs(s) do f.still[i] = v end
  for _, c in ipairs(f.boss.coils) do s[#s + 1] = c.solid end
end

local function answers(f, h)
  local p, k = f.frog, f.boss
  local T, st, t = k.T, k.state, k.t
  local px, mid = p.x + 13, k:middle()
  local bank, side = k:onBank(px), k:side(px)
  if f.up then h.jump = f.up < 0.3 or f.twice and f.up > 0.34 and f.up < 0.62 f.up = f.up + F.DT if f.up > 0.1 and p.grounded then f.up, f.twice = nil, nil end end
  local settled = k.move and t > T[k.move].tell * k:pace() * 0.6
  local function jump(twice) if p.grounded and not f.up then f.up, f.twice = 0, twice end end
  -- the ground there is: the banks, and whichever of her coils stays up
  local spots = { { 78, 240, 160 }, { 720, 882, 800 } }
  for _, c in ipairs(k.coils) do if not c.down and not c.soon and c.low < 0.3 then spots[#spots + 1] = { c:middle() - c.o.w / 2 + 4, c:middle() + c.o.w / 2 - 4, c:middle() } end end
  local function on() for _, s in ipairs(spots) do if px > s[1] - 8 and px < s[2] + 8 then return s end end end
  -- toward x, from one to the next
  local function go(x)
    local here, way = on(), x > px and 1 or -1
    if math.abs(x - px) < 6 then return true end
    if f.leap then h.x = math.abs(f.leap - px) > 5 and (f.leap > px and 1 or -1) or nil return end
    if not p.grounded then h.x = way return end
    if here and x >= here[1] - 4 and x <= here[2] + 4 then h.x = way return end
    local nearest
    for _, s in ipairs(spots) do if s ~= here and (s[3] - px) * way > 0 and (not nearest or math.abs(s[3] - px) < math.abs(nearest[3] - px)) then nearest = s end end
    if not nearest then return end
    local to = way > 0 and nearest[1] + 16 or nearest[2] - 16
    if here and math.abs((way > 0 and here[2] or here[1]) - px) > 14 then h.x = way return end
    f.leap = to jump(math.abs(to - px) > 120) h.x = way
  end
  local function flee() -- off a coil that is about to go
    local best
    for _, s in ipairs(spots) do if not best or math.abs(s[3] - px) < math.abs(best - px) then best = s[3] end end
    go(best)
  end
  local function poke(x, half, up)
    local d = x - px
    local to = d > 0 and 1 or -1
    if math.abs(d) - half < 46 then if p.grounded and p.facing ~= to then h.x = to end h.attack = f.t % 0.1 < 0.05 if up then h.y = -1 end else go(x - to * (half + 30)) end
  end

  if f.leap and p.grounded and not f.up then f.leap = nil end
  if f.leap and not p.grounded then go(f.leap) end
  if st == "sleep" or st == "wake" then return end
  if st == "ask" then poke(mid, 50, true) if t > 3 then h.jump = f.t % 0.8 < 0.3 end return end
  if st == "strikeTell" and bank and not f.up then go(px < 480 and 150 or 810)
  elseif st == "strike" then if (px - k.hx) * k.dir > 0 and (px - k.hx) * k.dir < 235 then jump() end return
  elseif st == "weightTell" and settled or st == "weight" then
    local low, high = k.aim - 88, k.aim + 88
    if px > low and px < high then
      local left = low > 78 and low or nil
      local right = high < 882 and high or nil
      go(left and (not right or px - left < right - px) and left or right)
    end
    return
  elseif (st == "gulpTell" or st == "gulp") and k.aim then if math.abs(px - k.aim) < 100 then f.leap = f.leap or nil go(px < 480 and 200 or 760) end return
  elseif st == "nooseTell" and t > T.noose.tell * k:pace() - 0.12 or st == "noose" and t < 0.1 then jump(true) return
  elseif st == "lump" or st == "lumpTell" and settled then if bank and st == "lumpTell" then go(side < 0 and 225 or 735) end
  elseif st == "down" and k.light and t < 1.7 then go(k.light.x)
  elseif st == "open" or st == "down" then
    local n = false
    for _, l in ipairs(k.lumps) do if (px - l.x) * l.way > 0 then n = true end end
    if not n then poke(mid, 52) end
  elseif (st == "gap" or st == "tailTell") and bank and math.abs(mid - px) < 190 and p.grounded then h.x = px < 130 and 1 or px > 830 and -1 or nil h.attack = f.t % 0.1 < 0.05 h.y = -1 end
  for _, l in ipairs(k.lumps) do if (px - l.x) * l.way > 0 and math.abs(px - l.x) < 88 then jump() end end
  if not bank and p.grounded and not on() then flee() end
end

require("tests.trial")({ name = "swallower", kind = require("libs.swallower"), arena = A, home = { x = 480, y = A.floor }, door = A.door, frog = { 120, 388 }, abilities = { "doubleJump", "wall", "dash" },
  build = build, enter = function() end, moves = { "strike", "weight", "gulp", "lump", "tail", "noose" }, chains = { "tail", "noose", "strike" }, answers = answers })

---------------------------------------------------------------- the spit
local Sound = require("libs.sound")
local play = Sound.play
Sound.play = function() end
local spit = require("libs.spit").new()
local frog = { x = 100, y = 372, w = 26, h = 28, facing = 1 }
local bud = { x = 300, y = 208, w = 64, h = 192, bud = true }
local pane = { collision = { { x = -100, y = 400, w = 1200, h = 100 }, bud } }
local near = { { pane = pane, ox = 0, oy = 0 } }
assert(spit:throw(frog) and not spit:throw(frog), "one light at a time")
local opened
for _ = 1, 120 do opened = opened or spit:update(F.DT, frog, near) end
assert(opened and bud.torn and #pane.collision == 1 and not spit.light, "a light opens the buds, and stays there")
spit:throw(frog)
local lay
for _ = 1, 600 do spit:update(F.DT, frog, near) lay = lay or spit.light and spit.light.state == "lie" end
assert(lay and not spit.light and spit:throw(frog), "it lies where it fell, and comes back")
Sound.play = play

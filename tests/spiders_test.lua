-- The spider pair's fight is up in the air (concept/bosses/tangle.md): the heights on that page against the real frog. What it can reach
-- from the net, the chairs and the lamps, and whether each opening is long enough to get up there and land its hits.
-- Here the footing stands still and the pair hang still; the fight itself is played in tests/pair_test.lua.
local F, Input = require("tests.fight"), require("libs.input")
F.begin()
local DT, GROUND, HALF = 1 / 60, 1000, 35 -- HALF: half as wide as he is, the narrower of the two
local held, before = {}, {}
Input.down = function(a) return held[a] or false end
Input.pressed = function(a) return held[a] and not before[a] or false end
Input.axisX, Input.axisY = function() return 0 end, function() return held.y or 0 end
local solids = { { x = -2000, y = GROUND, w = 4000, h = 100 } }
local function frog() held, before = {}, {} return F.frog(-13, GROUND - 28, { "doubleJump", "wall" }) end

-- the page
local what, opens, inside = {}, {}, false
for line in io.lines("concept/bosses/tangle.md") do
  if line:find("^## ") then inside = line == "## The Weaver and the Suitor" end
  if inside then
    local name, low, rest, high = line:match("^| The ([%a ]-) | (%d+) | (%d+) | (%d+) |")
    if name then what[name] = { low = tonumber(low), rest = tonumber(rest), high = tonumber(high) } end
    local move, open, hits, text = line:match("^| %*%*(.-)%*%*.-| [%d.]+ | [%d.]+ | ([%d.]+) | (%d) | (.*)")
    local at = text and text:match("hangs at (%d+)")
    if at then opens[#opens + 1] = { move = move, open = tonumber(open), hits = tonumber(hits), at = tonumber(at) } end
  end
end
local him, her, chairs, lamps = what.Suitor, what.Weaver, what.chairs, what.lamps
assert(him and her and chairs and lamps and #opens >= 6, "the heights are not on the page as this test reads them")

-- how high the top of the tongue gets, and the feet, from standing
local function rise(double)
  local tongue, feet = 0, 0
  for poke = 0.05, 0.8, 0.05 do for again = 0.3, 0.45, 0.03 do
    local p = frog()
    for i = 0, 90 do
      local t = i * DT
      before, held = held, { y = -1, jump = t < 0.3 or double and t >= again and t < again + 0.3, attack = t >= poke and t < poke + 0.05 }
      p:update(solids, DT)
      local x, y = p:getTongueHitbox()
      if x then tongue = math.max(tongue, GROUND - y) end
      feet = math.max(feet, GROUND - p.y - 28)
    end
  end end
  return tongue, feet
end
local one = rise(false)
local two, leap = rise(true)

assert(one < him.low and one < her.low, "one jump off the net should reach neither")
assert(two >= him.low + 8 and two >= her.low + 8, "a double jump off the net should reach whoever is low")
assert(two < him.rest and two < her.high, "and nobody higher")
assert(chairs.rest + one >= math.max(him.low, her.low) + 8, "one jump off a chair should reach whoever is low")
assert(chairs.rest + two >= her.high + 8 and chairs.rest + two < him.high, "a chair and the double jump should reach her anywhere, and him not at his highest")
assert(lamps.rest + one >= math.max(him.high, her.high) + 8, "one jump off a lamp should reach both anywhere")
-- one of a pair is always at its rest or lower
assert(leap >= chairs.rest + 20 and chairs.rest + leap >= lamps.rest + 20, "net, chair, lamp: each a double jump")
assert(chairs.low + chairs.high == 2 * chairs.rest and lamps.low + lamps.high == 2 * lamps.rest, "one sinks as far as its twin rises")

-- the most hits on something hanging at a height, starting on the net under it
local function hits(at, time)
  local best = 0
  for falling = -300, 200, 100 do for wait = 0.3, 0.5, 0.1 do
    local p, n, last, jumped = frog(), 0, nil, 0
    for i = 0, time / DT do
      local t = i * DT
      local feet = GROUND - p.y - 28
      before, held = held, { y = -1, attack = at - feet < 95 and i % 6 < 3 }
      if at > 60 then -- lower than that it is poked from the ground
        if p.grounded and (t == 0 or t - jumped > 0.05) or not p.grounded and p.vy > falling and t - jumped > wait then jumped = t end
        held.jump = t - jumped < 0.28
      end
      p:update(solids, DT)
      local x, y, w, h = p:getTongueHitbox()
      if x and last ~= p.swipeId and x < HALF and x + w > -HALF and GROUND - y > at and GROUND - y - h < at + 40 then
        last, n = p.swipeId, n + 1
        p:tongueHit(0, y, true)
      end
    end
    best = math.max(best, n)
  end end
  return best
end
for _, o in ipairs(opens) do
  local n = hits(o.at, o.open)
  if os.getenv("SPIDERS") then print(o.move, "at " .. o.at, "open " .. o.open, "wanted " .. o.hits, "got " .. n) end
  assert(n >= o.hits, ("%s: %d hits at %d in %.2f, the page promises %d"):format(o.move, n, o.at, o.open, o.hits))
end
if os.getenv("SPIDERS") then print("one jump", one, "two", two, "feet", leap, "hits in 2 s, low", hits(him.low, 2)) end
assert(hits(him.low, 2) >= 4, "hitting should keep the frog up there")
F.done()

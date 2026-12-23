-- A mayfly throws the frog up once, folds, and rises again with the rest of its swarm
local kit = require("tests.mobkit")
local Mayfly = require("libs.mayfly")

local a, b = Mayfly(400, 300), Mayfly(500, 250)
assert(kit.run(a, 2, nil, "hang") and math.abs(a.y - a.spawnY) < 4, "it should rise to its place")
local f, sprung = kit.frog(400, 296), nil
f.vy, f.spring = 200, function(_, v) sprung = v end
kit.run(a, 0.1, f)
assert(sprung and a.mode ~= "hang", "it should throw up a frog that lands on it, and fold")
sprung = nil
kit.run(a, 1, f)
assert(not sprung, "only once")
f.vy, a = -200, Mayfly(400, 300)
kit.run(a, 1.5, f)
assert(not sprung and not kit.hurts(a, f), "a frog on its way up should pass through, unhurt")

a = Mayfly(400, 300)
kit.run(a, 2) kit.run(b, 2)
assert(a:hit(f) == "bounced", "poking it down should bounce, not kill")
for _ = 1, 1200 do
  kit.run(a, 1 / 60) kit.run(b, 1 / 60)
  if a.mode == "rise" and a.since < 0.02 then assert(b.mode == "rise", "the swarm should rise together") a.met = true end
end
assert(a.met, "it should rise again")

-- landed on, it spends its day: everything but the frog is slow, longest at dawn
local function spends(x)
  Mayfly.slow = 0
  local m, t = Mayfly(x, 300), 0
  m:hit()
  while Mayfly.pace(1 / 60) < 1 / 60 do t = t + 1 / 60 end
  return m:age(), t
end
local left = {}
for x = 400, 464, 32 do local age, t = spends(x) left[age] = t end
assert(left.dawn > left.noon and left.noon > left.dusk and left.dusk > 0, "the younger, the longer")
Mayfly.slow = 0
assert(Mayfly.pace(0.01) == 0.01)

-- Asleep near the frog she dreams; the dream follows it, never hurts, and wakes her when it is touched
local kit = require("tests.mobkit")
local Bagling = require("libs.bagling")
local function bagling()
  local b = setmetatable({ w = 34, h = 56, cx = 400, homeY = 100, threadY = 0, time = 0 }, { __index = Bagling })
  b:respawn() b.appear = 0
  return b
end
local function run(b, others, seconds, f, stop)
  for _ = 1, math.floor(seconds * 60) do
    b:update({ kit.FLOOR }, 1 / 60, f, {}, others)
    for _, o in ipairs(others) do o:update({ kit.FLOOR }, 1 / 60, f) end
    if stop and stop() then return true end
  end
end
local b, others, f = bagling(), {}, kit.frog(560, 300)
run(b, others, 1, f)
assert(#others == 0, "she should fall asleep first")
assert(run(b, others, 3, f, function() return others[1] and others[1].state == "fly" end), "then dream")
local d = others[1]
local far = math.abs(d.x - f.x)
run(b, others, 1, f)
assert(math.abs(d.x - f.x) < far - 30 and not kit.hurts(d, f) and b.state == "hang", "the dream should come to the frog's light")
assert(d:hit(f) == "bounced" and b.state == "shiver" and not d:isSolidToPlayer(), "poked, it should wake her")
assert(run(b, others, 2, f, function() return b.state == "dazed" end), "and she drops")
b, others = bagling(), {}
assert(run(b, others, 9, f, function() return b.state == "shiver" end), "touching the frog wakes her too")
b, others = bagling(), {}
run(b, others, 5, kit.frog(900))
assert(#others == 0, "she doesn't dream of a frog far away")

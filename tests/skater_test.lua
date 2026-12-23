-- A reed skater lunges at a frog over its water, takes hits like the other mobs, sinks when killed and comes back
local Player = require("libs.player")
local Skater = require("libs.skater")

local function frog(x, feet, dir)
  return setmetatable({ x = x - 13, y = feet - 28, w = 26, h = 28, vy = 0, attackKind = "poke", attackDir = dir or "forward", damage = 1 },
    { __index = Player })
end
local function skater()
  local s = setmetatable({ w = 76, h = 26, homeX = 400, water = 552 }, { __index = Skater })
  s:respawn()
  s.appear = 0
  return s
end
local function run(s, seconds, f) for _ = 1, math.floor(seconds * 60) do s:update({}, 1 / 60, f) end end

-- notices, warns, lunges toward the frog, then rests
local s, f = skater(), frog(500, 480) -- standing on a log 72 px above the water, beside it
run(s, 0.1, f)
assert(s.state == "windup" and s.dir == 1, "should wind up facing the frog, got " .. s.state)
local before, hit = s.x, false
run(s, 0.4, f)
assert(s.state == "lunge", "should lunge after the windup, got " .. s.state)
assert(s.aim > 0.3, "it should aim up at a frog above its water")
for _ = 1, 60 do
  s:update({}, 1 / 60, f)
  if s.state == "lunge" and s:hurts(f) then hit = true end
end
assert(hit, "the thorn should reach a frog lingering on a log just above the water")

-- a frog further off: it dashes in until the frog is about standOff past its middle
s = skater()
before = s.x
run(s, 1.2, frog(585, 480))
assert(s.x - before > 60, ("should dash ~75 px at a frog further off, went %d"):format(s.x - before))

-- a frog high above, or far off, is left alone
s = skater()
run(s, 0.5, frog(460, 400))
assert(s.state == "glide", "a frog far above the water should not be lunged at")

-- two pokes kill it; it sinks, is gone, then comes back whole
s = skater()
s:hit(frog(300, 500, "down"))
assert(s.hp == 1 and s.dipT > 0, "a poke from above should wound it and push it under")
s.dipT = 0
s:hit(frog(300, 500))
assert(s.state == "sink" and not s:isSolidToPlayer(), "a second poke should kill it")
run(s, 3, nil)
assert(s.state == "gone", "it should have sunk")
run(s, 3.9, nil) -- 0.8 s sinking, then 6 s gone
assert(s.state == "glide" and s.hp == 2 and not s:isSolidToPlayer(), "it should come back, harmless while it fades in")
run(s, 0.6, nil)
assert(s:isSolidToPlayer(), "after fading in it is back")

-- every other time it rides a wave: warned of, high enough for a log, and let down by a poke at the stitches
local function riding()
  local s = skater()
  s.waves = true -- it has lunged
  run(s, 0.1, frog(520, 480))
  assert(s.state == "lift" and not s:hurts(frog(400, 540)), "it should gather the water first, got " .. s.state)
  run(s, 0.6, frog(520, 480))
  assert(s.state == "ride", "then ride it")
  return s
end
s = riding()
local x, struck = s.x, false
for _ = 1, 60 do s:update({}, 1 / 60, frog(520, 480)) struck = struck or s:hurts(frog(520, 480)) end
assert(s.x > x + 100 and struck, "it should reach a frog on a log")
s = riding()
assert(s:hit(frog(s.x - 20, 550)) == "bounced" and s.hp == 2 and s.state == "fall" and s.h == 26, "a poke at the stitches should let it down")
run(s, 0.5, nil)
assert(s.state == "rest", "and leave it resting")
s = riding()
local f, up = frog(s.x + 38 - 70, 490), nil
f.vy, f.spring = 200, function(_, v) up = v end
s:update({}, 1 / 60, f)
assert(up, "the back of the wave should throw the frog up")
s = skater() s.waves = true
s:update({ { x = 480, y = 480, w = 40, h = 200 } }, 1 / 60, frog(520, 480))
assert(s.state == "windup", "without open water it only lunges")

-- The boss that keeps a place for one not designed yet (libs/standin.lua), in the first level's gray boxes: its room is shut until it is beaten,
-- it leaves the double jump, and only the light opens the room again
love.math.noise = function() return 0.5 end
local F = require("tests.fight")
F.begin()
local StandIn = require("libs.standin")
local room = require("libs.room").new("maps/first-level/layout.lua")
local p = room:findPane("4,1")
assert(p.guardian == "standin" and p.boss, "there is no boss in the room of the first level's boss")
for _, q in pairs(room.panes) do assert(q == p or not q.boss or q.guardian ~= "standin") end
local boss = StandIn(p.boss, {}, p.arena.door, p.arena)
local solids = {}
for _, s in ipairs(p.solids) do solids[#solids + 1] = s end
local a = p.arena
local f = { frog = F.frog(a.x1 - 34, a.floor - 28, {}), boss = boss, solids = solids, t = 0, lost = 0, by = {} }
assert(boss.state == "sleep" and not boss.wall)
for _ = 1, 30 do F.step(f) end
assert(boss.state == "sleep" and not boss.wall, "it wakes before the frog is in the room")
for _ = 1, 90 do F.step(f, function(_, h) h.x = f.frog.x > a.x1 - 120 and -1 or 0 end) end
assert(boss.state == "crawl" and boss.wall and boss.wall2, "the room isn't shut")
f.frog.unhurt = true
local swings = 0
while not boss:isDead() and f.t < 60 do
  F.step(f, function(_, h)
    local gap = boss:middle() - f.frog.x - 13
    h.x = gap > 0 and 1 or -1
    h.attack = math.abs(gap) < 110 and math.floor(f.t * 60) % 20 < 3
  end)
  assert(boss.x >= a.x0 and boss.x + boss.w <= a.x1, "it left its room")
  swings = swings + 1
end
assert(boss:isDead() and boss.justDied and boss.gives == "doubleJump", "it can't be beaten")
local x, y = boss:soulAt()
assert(x > a.x0 and x < a.x1 and y < a.floor and y > a.floor - 100, "its light can't be reached")
assert(boss.wall, "the room opened before its light was taken")
boss:release()
for _ = 1, 120 do F.step(f) end
assert(not boss.wall and not boss.wall2, "the room stays shut")
F.done()

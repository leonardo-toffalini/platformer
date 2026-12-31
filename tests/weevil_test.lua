-- The acorn weevil walks on the ceiling, warns, and drops from where it hangs: whoever runs on or stops short is safe, whoever dawdles is hit.
-- Stuck is when to hit it; missed, it walks on the ground for good
local kit = require("tests.mobkit")
local Weevil = require("libs.weevil")
local ROOM = { kit.FLOOR, { x = 0, y = 176, w = 960, h = 32 } } -- 6 squares high, from 208 to 400

local function weevil(x) return Weevil(x or 480, 220, 208) end
local function touches(w, f) return w:isSolidToPlayer() and not w:isHarmless() and w.x < f.x + f.w and w.x + w.w > f.x and w.y < f.y + f.h and w.y + w.h > f.y end

-- along the ceiling, not too far, and never off its end
local w, lo, hi = weevil(), 1e9, -1e9
for _ = 1, 60 * 20 do kit.run(w, 1 / 60, kit.frog(100), nil, ROOM) lo, hi = math.min(lo, w.x), math.max(hi, w.x) assert(w.mode == "walk" and w.y == 208) end
assert(hi - lo > 150 and hi - lo <= 192.01, "it should pace about its spot: " .. hi - lo)
w = weevil()
for _ = 1, 60 * 20 do kit.run(w, 1 / 60, kit.frog(100), nil, { kit.FLOOR, { x = 440, y = 176, w = 90, h = 32 } }) assert(w.x >= 439 and w.x + w.w <= 531, "off the end of its ceiling") end

-- not through wood, not for a frog over it, and not where there is no ground
w = weevil() assert(not kit.run(w, 1, kit.frog(400), "warn", { kit.FLOOR, ROOM[2], { x = 430, y = 300, w = 20, h = 100 } }), "it felt the frog through a wall")
w = weevil() assert(not kit.run(w, 1, kit.frog(480, 150), "warn", ROOM), "or over it")
w = weevil() assert(not kit.run(w, 1, kit.frog(480), "warn", { ROOM[2] }), "it let go over nothing")

-- a frog that runs past, one that stops short, and one that stays under it
local function meet(move)
  local m, f, hurt = weevil(), kit.frog(340), false
  m.dir = 1
  for i = 1, 90 do move(f, i) kit.run(m, 1 / 60, f, nil, ROOM) hurt = hurt or touches(m, f) end
  return hurt, m, f
end
assert(not meet(function(f) f.x = f.x + 260 / 60 end), "running on should get past")
assert(not meet(function(f) f.x = math.min(f.x + 260 / 60, 400) end), "stopping short should be safe")
local hurt, m = meet(function(f) f.x = math.min(f.x + 260 / 60, 470) end)
assert(hurt, "dawdling under it should not")
assert(m.mode == "stuck" and m.y + m.h == 400, "it should be stuck in the ground")

-- the times: a warning of 0.4 s, it hangs still in it, and falls straight
w = weevil() local f = kit.frog(480)
assert(kit.run(w, 0.1, f, "warn", ROOM)) local x = w.x
assert(not kit.run(w, 0.35, f, "drop", ROOM) and kit.run(w, 0.1, f, "drop", ROOM) and kit.run(w, 0.6, f, "stuck", ROOM) and w.x == x)
-- stuck: two pokes. It doesn't get away in between
assert(w:hit(f) == true and w.mode == "stuck" and w.hp == 1 and w:hit(f) == true and w.state == "tumble", "two pokes")
assert(not kit.run(w, 20, f, "walk", ROOM) and w.state == "tumble", "it should stay beaten")
-- missed: down for good, and it walks
w = weevil() assert(kit.run(w, 2, f, "stuck", ROOM) and not kit.run(w, 1.1, f, "free", ROOM) and kit.run(w, 0.2, f, "free", ROOM) and kit.run(w, 0.5, f, "trudge", ROOM))
x = w.x
for _ = 1, 600 do kit.run(w, 1 / 60, f, nil, ROOM) assert(w.mode == "trudge" and w.y + w.h == 400) end
assert(w.x ~= x)

-- poked off the ceiling: on its back, harmless, with one health left, then up again
w = weevil() assert(w:hit(kit.frog(480, 260, "up")) == true and w.mode == "knocked" and w.hp == 1 and w:isHarmless())
assert(kit.run(w, 1, f, "daze", ROOM) and w:isHarmless() and kit.run(w, 2, f, "trudge", ROOM) and not w:isHarmless())
w = weevil() w:hit(f) kit.run(w, 1, f, "daze", ROOM) assert(w:hit(f) == true and w.state == "tumble")

-- every picture it asks for is there, its box fits how it stands, and it takes a step for every bit of its way
local tags = require("sprites.platelet-cells").weevil.tags
local seen = {}
local function watch(m, seconds, frog)
  for _ = 1, seconds * 60 do
    local tag, i, up = m:pose()
    assert(tags[tag] and i == math.floor(i) and up >= 0 and up <= 1, "no such picture: " .. tostring(tag))
    seen[tag] = true
    kit.run(m, 1 / 60, frog, nil, ROOM)
  end
end
w = weevil() watch(w, 1, kit.frog(100)) watch(w, 1.4, f) assert(w.mode == "stuck" and w.h == 54 and w.y + w.h == 400)
watch(w, 3, f) assert(w.mode == "trudge" and w.h == 24 and w.y + w.h == 400) w:hit(f) watch(w, 1, f) w:hit(f) watch(w, 1, f)
w = weevil() w:hit(f) watch(w, 4, f) assert(w.mode == "trudge" and w.h == 24)
for tag in pairs(tags) do assert(seen[tag], tag .. " is never shown") end

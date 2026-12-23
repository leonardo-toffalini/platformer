-- libs/toy.lua: every toy answers the frog, none of them for ever, and the Hollow's stand where they can
local Toy = require("libs.toy")
local DT = 1 / 60
local function frog(x, feet, vx, vy)
  return { x = x - 13, y = feet - 28, w = 26, h = 28, vx = vx or 0, vy = vy or 0, facing = 1, swipeId = 0, getTongueHitbox = function(s) if s.box then return unpack(s.box) end end }
end
local function poke(p, x, y, w, h) p.swipeId, p.box = p.swipeId + 1, { x, y, w, h } end
local function one(kind) return Toy.new({ { kind = kind, x = 300, y = 320, top = 100 } }, 0) end
local function run(t, s, p) for _ = 1, s * 60 do t:update(DT, p) end end

-- reeds are cut where the tongue is, once for each attack, never to nothing, and what falls lies there and then goes
local t, p = one("reeds"), frog(100, 320)
run(t, 0.1, p)
assert(#t.bits == 0)
poke(p, 260, 280, 80, 10)
run(t, 0.1, p)
local reeds = 0
for _, s in ipairs(t.list[1].stalks) do assert(math.abs(s.h - 35) <= 4, "cut somewhere else: " .. s.h) end
for _, b in ipairs(t.bits) do if b.kind == "reed" then reeds = reeds + 1 end end
assert(reeds == 6, "a piece for each stalk")
poke(p, 260, 310, 80, 10) run(t, 0.1, p)
poke(p, 260, 310, 80, 10) run(t, 0.1, p)
for _, s in ipairs(t.list[1].stalks) do assert(s.h >= 9 and s.h < 20) end
run(t, 2)
for _, b in ipairs(t.bits) do if b.kind == "reed" then assert(b.down and b.y == 317 and math.abs(math.abs(b.a) - math.pi / 2) < 0.1, "it lies flat on the ground") end end
run(t, 14)
assert(#t.bits == 0, "it is still there")

-- running through bends them, but cuts nothing
t, p = one("reeds"), frog(250, 320, 260)
local most = 0
for _ = 1, 40 do p.x = p.x + 260 * DT t:update(DT, p) for _, s in ipairs(t.list[1].stalks) do most = math.max(most, s.push) assert(s.h >= 56) end end
assert(most > 0.15)
run(t, 3, frog(900, 320))
for _, s in ipairs(t.list[1].stalks) do assert(math.abs(s.push) < 0.02, "it stands up again") end

-- walking past slowly leaves the clock whole, running into it doesn't; a puffball fills again; leaves go in two kicks
t = one("clock") run(t, 0.5, frog(300, 320, 60)) assert(#t.bits == 0)
run(t, 0.1, frog(900, 320)) run(t, 0.1, frog(300, 320, 260)) assert(#t.bits == 18 and t.list[1].stage == 1)
t, p = one("puff"), frog(300, 280, 0, 300)
run(t, 0.1, p) p.y = 320 - 28 p.vy = 0 run(t, 0.1, p)
assert(#t.bits == 26, "landing on it") run(t, 5, p) assert(t.list[1].t > 4.6 and #t.bits == 0)
t = one("heap") run(t, 0.1, frog(300, 320, 0)) assert(t.list[1].stage == 0) run(t, 1, frog(300, 320, 260)) assert(t.list[1].stage == 2 and #t.bits == 26)
-- the fern hides and comes back
t = one("fern") run(t, 0.5, frog(300, 320)) assert(t.list[1].shut == 1) run(t, 4, frog(900, 320)) assert(t.list[1].shut == 0)
-- a bell wakes the next, later the further it is, and they don't keep each other awake
t = Toy.new({ { kind = "bells", x = 100, y = 320 }, { kind = "bells", x = 430, y = 320 }, { kind = "bells", x = 760, y = 320 } }, 0)
p = frog(20, 320) poke(p, 90, 290, 20, 10)
local rang = { 0, 0, 0 }
for _ = 1, 60 * 20 do t:update(DT, p) for i, o in ipairs(t.list) do if o.t == 0 then rang[i] = rang[i] + 1 end end end
assert(table.concat(rang, " ") == "1 1 1", table.concat(rang, " "))
-- a chime swings, knocks, and comes to rest
t, p = one("chime"), frog(200, 380) poke(p, 270, 285, 30, 20)
most = 0
for _ = 1, 60 do t:update(DT, p) for _, h in ipairs(t.list[1].husks) do most = math.max(most, math.abs(h.a)) end end
assert(most > 0.4 and most <= 1.3) run(t, 15) for _, h in ipairs(t.list[1].husks) do assert(math.abs(h.a) < 0.15, "it never stops: " .. h.a) end

-- in the levels: on ground, with room for what is wide, and what hangs in reach of a jump
local n, kinds = 0, {}
for _, def in ipairs(dofile("maps/hollow/layout.lua").panes) do
  local function at(c, r) local row = def.rows[r + 1] return row and c >= 0 and c < 30 and row:sub(c + 1, c + 1) or "#" end
  for r = 0, 19 do for c = 0, 29 do
    local ch = at(c, r)
    if ch:find("[01234;!]") then
      local where = ("%s: %s at %d, %d "):format(def.id, ch, c, r)
      n, kinds[ch] = n + 1, true
      if ch == "!" then assert(at(c, r + 3) == "#" or at(c, r + 2) == "#", where .. "is out of reach")
      else for k = (ch == "0" or ch == "3") and -1 or 0, (ch == "0" or ch == "3") and 1 or 0 do assert(at(c + k, r + 1) == "#", where .. "stands on nothing") end end
    end
  end end
end
for _, ch in ipairs({ "0", "1", "2", "3", "4", ";", "!" }) do assert(kinds[ch], "no " .. ch) end
assert(n > 100)

-- and a toy is only a toy: its letter brings no creature
love.filesystem.load = loadfile
love.math.noise = function() return 0.5 end
for _, p in pairs(require("libs.room").new("maps/hollow/layout.lua").panes) do
  for _, toy in ipairs(p.toySpots) do for _, s in ipairs(p.spawns) do assert(s.x ~= toy.x or math.abs(s.y - toy.y) > 32, p.id .. ": a " .. s.type .. " in a toy's cell") end end
end

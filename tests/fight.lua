-- For tests of a boss's fight: the real frog (libs/player.lua) against the real boss, stepped as main.lua does it.
--   F = require("tests.fight")   stubs what needs LÖVE, until F.done()
--   F.frog(x, y, abilities)      a frog at rest
--   F.step(f, does)              f: { frog, boss, solids, t, lost, by, pane }; does(f, held) says what is held down
local Player, Input, Sound = require("libs.player"), require("libs.input"), require("libs.sound")
local F = { DT = 1 / 60 }
local graphics, play, random, real, held, before = nil, nil, nil, {}, {}, {}
local thing = setmetatable({}, { __index = function() return function() return 4000, 4000 end end })

function F.begin()
  graphics, play, random = love.graphics, Sound.play, love.math.random
  love.math.random = math.random -- another test may have left its own
  love.graphics = setmetatable({}, { __index = function() return function() return thing end end })
  love.filesystem.load = loadfile
  Sound.play = function() end
  for _, f in ipairs({ "down", "pressed", "axisX", "axisY" }) do real[f] = Input[f] end
  Input.down = function(a) return held[a] or false end
  Input.pressed = function(a) return held[a] and not before[a] or false end
  Input.axisX = function() return held.x or 0 end
  Input.axisY = function() return held.y or 0 end
end

function F.done()
  love.graphics, love.filesystem.load, Sound.play, love.math.random = graphics, nil, play, random
  for name, was in pairs(real) do Input[name] = was end
end

function F.frog(x, y, abilities)
  local p = Player(x, y)
  p:setAbilities(abilities)
  held, before = {}, {}
  return p
end

function F.touching(p, x, y, w, h) return p.x < x + w and p.x + p.w > x and p.y < y + h and p.y + p.h > y end

function F.step(f, does)
  before, held = held, {}
  if does then does(f, held) end
  local p, k = f.frog, f.boss
  p:update(f.solids, F.DT)
  k:update(f.solids, F.DT, p)
  f.t = f.t + F.DT
  local x, y, w, h = p:getTongueHitbox()
  local function lose(why) p:loseHealth() f.lost = f.lost + 1 f.by[#f.by + 1] = why .. (k.chained and "+" or "") .. (" %.2f"):format(k.t) k:stung() end
  local function hurt(from) if p:hurt(from) then lose(from == k:middle() and k.state or "cage") end end
  if x and k:isSolidToPlayer() and k.lastSwipe ~= p.swipeId and F.touching({ x = x, y = y, w = w, h = h }, k.x, k.y, k.w, k.h) then
    k.lastSwipe = p.swipeId
    if k:hit(p) then p:tongueHit(k:middle(), k.y, true) end
  elseif k:isSolidToPlayer() and not k:isHarmless() and k:hurts(p) then hurt(k:middle()) end
  for _, c in ipairs(k.cradles or {}) do
    c:update(nil, F.DT, p)
    if x and not c.open and c.lastSwipe ~= p.swipeId and F.touching({ x = x, y = y, w = w, h = h }, c.x, c.y, c.w, c.h) then c.lastSwipe = p.swipeId c:hit(p) end
  end
  local cage = k:cageHits(p.x, p.y, p.w, p.h)
  if cage then hurt(cage.x) end
  if k:holeUnder(p) then
    if not k:beaten() then lose("hole") end
    p:placeAt(k:safeX(f.safe or p.x + p.w / 2), k.arena.floor)
    p.invuln = 0.8
  end
end

return F

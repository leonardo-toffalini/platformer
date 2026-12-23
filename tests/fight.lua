-- For tests of a boss's fight: the real frog (libs/player.lua) against the real boss, stepped as main.lua does it.
--   F = require("tests.fight")   stubs what needs LÖVE, until F.done()
--   F.frog(x, y, abilities)      a frog at rest
--   F.step(f, does)              f: { frog, boss, solids, t, lost, by }, and movers and still if footing moves, water if there is any; does(f, held) says what is held down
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
  for _, m in ipairs(f.movers or {}) do m:update(F.DT, p, f.still, 0, 0) end
  p:update(f.solids, F.DT)
  k:update(f.solids, F.DT, p)
  f.t = f.t + F.DT
  local x, y, w, h = p:getTongueHitbox()
  local function lose(why) p:loseHealth() f.lost = f.lost + 1 f.by[#f.by + 1] = why .. (k.chained and "+" or "") .. (" %.2f"):format(k.t) k:stung() end
  local function hurt(from, what) if p:hurt(from) then lose(what or (from == k:middle() or k.parts) and k.state or "cage") end end
  for _, e in ipairs({ k, unpack(k.parts or {}) }) do -- a pair has no body of its own
    local at = x and e.isSolidToPlayer and e:isSolidToPlayer() and e.lastSwipe ~= p.swipeId
    if at then if e.hitAt then at = e:hitAt(x, y, w, h) else at = F.touching({ x = x, y = y, w = w, h = h }, e.x, e.y, e.w, e.h) and e end end
    if at then
      e.lastSwipe = p.swipeId
      local what = e:hit(p)
      if what == "blocked" then p:pushBack() elseif what then p:tongueHit(at.x + at.w / 2, at.y, true) end
    elseif e.isSolidToPlayer and e:isSolidToPlayer() and not e:isHarmless() and (e.hurts and e:hurts(p) or not e.hurts and F.touching(p, e.x, e.y, e.w, e.h)) then
      hurt(e == k and k:middle() or e.x + e.w / 2)
      if e.stung and e ~= k and k.mercy then e:stung(p) end
    end
  end
  local cage = k:cageHits(p.x, p.y, p.w, p.h)
  if cage then hurt(cage.x, cage.what) end
  if f.water and p.y + p.h > f.water then -- back on the last safe ground
    if p.invuln < 90 then p:loseHealth() f.lost = f.lost + 1 f.by[#f.by + 1] = "water in " .. k.state .. (" %.2f"):format(k.t) end
    p:placeAt(p.x < 480 and 120 or 840, k.arena.floor)
    if p.invuln < 90 then p.invuln = 0.8 end
  end
end

return F

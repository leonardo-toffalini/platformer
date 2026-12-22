local Object = require("libs.classic")
local Platform = require("libs.platform")
local Sound = require("libs.sound")

-- What all bosses share (concept/bosses/README.md): hidden health, the break, the loose light, mercy, choosing moves,
-- chains, openings. A boss (libs/tock.lua, libs/hush.lua) extends this and has:
--   T        its numbers: health, breakEvery, faster, and for each move { tell, open, from, to }: how long its tell and its
--            opening are, and the distances between the two bodies it starts from
--   SOFT, ATTACK, UNHURT, DOWN   sets of its states: harmless; its attacks; not to be hit; a break
--   x, y, w, h, dir, arena, state, and turnOver(player), which begins a break
--   gives, learn   the move its light gives, and the words that say how it is used
local Boss = Object:extend()
Boss.elite = true -- the blow that finishes it gets the big effect (libs/impact.lua)

local R = {
  aimed = 0.6,                      -- where an attack goes is settled after this much of its tell
  chained = 0.3,                    -- the opening after a chain is this much longer
  gap = 0.35,                       -- between moves
  mercy = 0.6,                      -- after hurting the frog it waits this much longer
  broken = 2.2,
  lightAway = 150, lightBack = 0.3, -- the loose light: how far from the boss, and how long it takes to go back in
}
Boss.R = R

function Boss:resetRules()
  self.hp, self.toBreak = self.T.health, self.T.breakEvery
  self.last, self.unseen = {}, {}
  self.after, self.chained, self.mercy, self.light, self.quake = nil, false, false, nil, nil
end

function Boss:go(state) self.state, self.t = state, 0 end
function Boss:fast() return false end -- in its second phase
function Boss:pace() return self:fast() and self.T.faster or 1 end
function Boss:beaten() return self.hp <= 0 end
function Boss:isDead() return self.state == "dead" end
function Boss:middle() return self.x + self.w / 2 end
function Boss:face(player) self.dir = player.x + player.w / 2 >= self:middle() and 1 or -1 end
-- between the two bodies
function Boss:gapTo(player) return math.abs(player.x + player.w / 2 - self:middle()) - self.w / 2 - player.w / 2 end

function Boss.touching(p, x, y, w, h) return p.x < x + w and p.x + p.w > x and p.y < y + h and p.y + p.h > y end
local touching = Boss.touching

-- an opening doesn't end on top of the frog: the boss stays harmless until it is clear of it or attacks
function Boss:isHarmless() return self.SOFT[self.state] or (self.close and not self.ATTACK[self.state]) end
function Boss:hurts(p) return touching(p, self.x, self.y, self.w, self.h) end
function Boss:cageHits() end                  -- something else of its that hurts the frog: { x } if it does
function Boss:holeUnder() end                 -- has the frog fallen through its floor
function Boss:safeX(x) return x end           -- the nearest place to it with floor under it

-- it hurt the frog: it ends what it is doing, and then lets it get up
function Boss:stung() self.mercy, self.after = true, nil end

-- "heavy" for the blow that breaks it. The last one is seen by its health (main.lua)
function Boss:hit(player)
  if self.UNHURT[self.state] or self:beaten() then return false end
  local damage = player:attackDamage()
  self.hp = math.max(0, self.hp - damage)
  if not self.DOWN[self.state] then self.toBreak = self.toBreak - damage end -- a break doesn't lead to the next
  if self.toBreak > 0 and self.hp > 0 then return true end
  self.toBreak = self.T.breakEvery
  self.after, self.light = nil, nil
  self:turnOver(player)
  return "heavy"
end

-- which way a break throws it: away from the frog, but not into a wall
function Boss:thrown(player)
  if self:middle() < self.arena.x0 + 110 then return 1 elseif self:middle() > self.arena.x1 - 110 then return -1 end
  return self:middle() >= player.x + player.w / 2 and 1 or -1
end

-- broken: a light comes out of it if the frog is hurt, on its far side unless the wall is there
function Boss:loosenLight(player)
  if player.hp >= player.maxHp then return end
  local a, side = self.arena, self:middle() >= player.x + player.w / 2 and 1 or -1
  local x = self:middle() + side * R.lightAway
  if x < a.x0 + 20 or x > a.x1 - 20 then x = self:middle() - side * R.lightAway end
  x = self:safeX(x)
  self.light = { x = x, y = a.floor - 34, homeX = x, t = 0 }
end

function Boss:updateLight(dt, player)
  local l = self.light
  if not l then return end
  l.t = l.t + dt
  local back = (l.t - R.broken + R.lightBack) / R.lightBack
  if back >= 1 or not self.DOWN[self.state] then self.light = nil return end
  l.x = l.homeX + (self:middle() - l.homeX) * math.max(0, back)
  local x, y, w, h = player:getTongueHitbox()
  if touching(player, l.x - 15, l.y - 15, 30, 30) or x and touching({ x = x, y = y, w = w, h = h }, l.x - 15, l.y - 15, 30, 30) then
    self.light = nil
    player.hp = math.min(player.maxHp, player.hp + 1)
    player:gulp()
    Sound.play("snuff", 1.3)
  end
end

function Boss:drawLight(lighting, ox, oy)
  local l = self.light
  if not l then return end
  lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 26, 0.75, 1, 0.4, 0.8)
  lighting:glowAt(l.x + ox, l.y + math.sin(l.t * 5) * 4 + oy, 9, 1, 1, 0.8, 1)
end

-- the way in, shut while the fight lasts (door, shut: how far, 0..1) and opened again once self.opening is set
function Boss:shutDoor(solids)
  self.wall = Platform(self.door.x, self.door.y, self.door.w, self.door.h, { 255, 0, 0 })
  table.insert(solids, self.wall)
end

function Boss:updateDoor(solids, dt)
  self.shut = math.max(0, math.min(1, self.shut + ((self.wall and not self.opening) and 2.5 or -1) * dt))
  if self.opening and self.wall and self.shut == 0 then
    for i, s in ipairs(solids) do if s == self.wall then table.remove(solids, i) break end end
    self.wall = nil
  end
end

---------------------------------------------------------------- choosing what to do

-- can this move start from here? chained: as part of a chain
function Boss:fits(move, player)
  local gap = self:gapTo(player)
  return gap >= self.T[move].from and gap <= self.T[move].to
end

-- at random among the moves that fit: never the same three times running, and one unseen for five turns goes first
function Boss:choose(player, moves)
  local fit, best = {}, nil
  for _, m in ipairs(moves) do self.unseen[m] = self.unseen[m] or 0 end
  for _, m in ipairs(moves) do
    if self:fits(m, player) and not (self.last[1] == m and self.last[2] == m) then
      fit[#fit + 1] = m
      if self.unseen[m] >= 5 and (not best or self.unseen[m] > self.unseen[best]) then best = m end
    end
  end
  return best or fit[1] and fit[love.math.random(#fit)] or moves[#moves]
end

-- chain: what follows what in the second phase
function Boss:start(move, chained)
  for m, n in pairs(self.unseen) do self.unseen[m] = m == move and 0 or n + 1 end
  self.last = { move, self.last[1] }
  self.move, self.chained = move, chained
  self.after = self:fast() and not chained and self.CHAIN[move] or nil
  self.aim = nil
  self:begin(move)
end

-- an attack is over: the next one of a chain, or the opening
function Boss:finish(player, open)
  local nextMove = self.after
  self.after = nil
  if nextMove and self:fits(nextMove, player, true) then self:start(nextMove, true) return end
  self:go(open or "open")
end

function Boss:openFor() return self.T[self.move].open + (self.chained and R.chained or 0) end

-- winding up: it turns with the frog until the spot is settled. True when it is time
function Boss:tell(player, time)
  time = time * self:pace()
  if self.t < time * R.aimed or not self.aim then self:face(player) self.aim = player.x + player.w / 2 end
  return self.t >= time
end

return Boss

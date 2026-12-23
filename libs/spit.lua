local Sound = require("libs.sound")

-- The spit, the move the Swallower gives: the frog lets one swallowed light go. It flies in an arc, lights the dark where it comes down, and what
-- only light opens, opens: the buds (| in a level whose layout says buds). Then it comes back, unless a flower has kept it. One at a time.
-- It hurts nobody. Its place is in the coordinates of the frog's pane, like the frog's.
local Spit = {}
Spit.__index = Spit
local T = { vx = 440, vy = -270, upX = 230, upY = -600, fall = 1050, size = 9, stays = 4, home = 900, wait = 0.25 }

function Spit.new() return setmetatable({ wait = 0 }, Spit) end
function Spit:clear() self.light = nil end
function Spit:shift(dx, dy) local l = self.light if l then l.x, l.y = l.x + dx, l.y + dy end end

function Spit:throw(player, up)
  if self.light or self.wait > 0 then return false end
  self.light = { x = player.x + player.w / 2 + player.facing * 14, y = player.y + 8, vx = player.facing * (up and T.upX or T.vx), vy = up and T.upY or T.vy, t = 0, state = "fly" }
  Sound.play("gulp", 1.5)
  return true
end

-- near: the live panes { pane, ox, oy }. waterY: where the water stands in the frog's pane, if there is any. Returns where buds have opened
function Spit:update(dt, player, near, waterY)
  self.wait = math.max(0, self.wait - dt)
  local l = self.light
  if not l then return end
  l.t = l.t + dt
  if l.state == "home" then
    local dx, dy = player.x + player.w / 2 - l.x, player.y + player.h / 2 - l.y
    local d = math.sqrt(dx * dx + dy * dy)
    if d < 16 then self.light, self.wait = nil, T.wait Sound.play("gulp", 1.8) return end
    local step = math.min(d, T.home * math.min(1, l.t * 2) * dt)
    l.x, l.y = l.x + dx / d * step, l.y + dy / d * step
    return
  end
  if l.state == "lie" then if l.t > T.stays then l.state, l.t = "home", 0 end return end
  l.vy = l.vy + T.fall * dt
  local x, y, r = l.x + l.vx * dt, l.y + l.vy * dt, T.size
  for _, n in ipairs(near) do
    for i = #n.pane.collision, 1, -1 do
      local s = n.pane.collision[i]
      local sx, sy = s.x + n.ox, s.y + n.oy
      if x + r > sx and x - r < sx + s.w and y + r > sy and y - r < sy + s.h then
        if s.bud then
          s.torn = true
          table.remove(n.pane.collision, i)
          self.light = nil
          return { x = sx, y = sy, w = s.w, h = s.h }
        elseif not s.oneway or l.vy > 0 and l.y + r <= sy + 1 then
          if l.y + r <= sy + 1 then l.y, l.state, l.t = sy - r, "lie", 0 Sound.play("nutLand", 1.4) return end
          if l.y - r >= sy + s.h - 1 then l.vy = math.abs(l.vy) * 0.3 y = l.y else l.vx = -l.vx * 0.3 x = l.x end
        end
      end
    end
  end
  l.x, l.y = x, y
  if waterY and l.y > waterY or l.t > 3 then l.state, l.t = "home", 0 end
end

function Spit:source()
  local l = self.light
  return l and { x = l.x, y = l.y, radius = l.state == "lie" and 260 or 190, color = { 1.1, 0.85, 0.45 } }
end
function Spit:glow(lighting, ox, oy)
  local l = self.light
  if not l then return end
  local beat = 1 + 0.12 * math.sin(l.t * 9)
  lighting:glowAt(l.x + ox, l.y + oy, 34 * beat, 1, 0.7, 0.3, 0.6)
  lighting:glowAt(l.x + ox, l.y + oy, 11, 1, 0.95, 0.75, 1)
  if l.state ~= "lie" and l.vx then for i = 1, 4 do lighting:glowAt(l.x - l.vx * 0.014 * i + ox, l.y - l.vy * 0.014 * i + oy, 11 - 2 * i, 1, 0.75, 0.35, 0.5 - 0.1 * i) end end
end

return Spit

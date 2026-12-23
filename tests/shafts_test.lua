-- The two optional bosses of the Tangle at the bottom of a shaft (L and G13): once beaten, the real frog has to get out again, up the wall,
-- over to the shelf, and into the shaft. The walls are the layout's own.
local F = require("tests.fight")
local S = 32
local layout = dofile("maps/tangle/layout.lua")
F.begin()
for id, side in pairs({ L = -1, G13 = 1 }) do -- side: the wall it climbs
  local rows for _, p in ipairs(layout.panes) do if p.id == id then rows = p.rows end end
  local solids, x0, x1, shaft0, shaft1, shelf0, shelf1 = {}, nil, nil, nil, nil, nil, nil
  for r, row in ipairs(rows) do
    for from, to in row:gmatch("()#+()") do solids[#solids + 1] = { x = (from - 1) * S, y = (r - 1) * S, w = (to - from) * S, h = S } end
    local a, b = row:find("=+")
    if a then shelf0, shelf1 = (a - 1) * S, b * S solids[#solids + 1] = { x = shelf0, y = (r - 1) * S, w = shelf1 - shelf0, h = 10, oneway = true } end
  end
  for _, wall in ipairs({ { 0, 3 }, { 27, 30 } }) do solids[#solids + 1] = { x = wall[1] * S, y = 96, w = (wall[2] - wall[1]) * S, h = 400 } end
  local a, b = rows[1]:find("%.+") shaft0, shaft1 = (a - 1) * S, b * S
  for _, s in ipairs({ { shaft0 - 64, shaft0 }, { shaft1, shaft1 + 64 } }) do solids[#solids + 1] = { x = s[1], y = -600, w = 64, h = 696 } end -- the pane above goes on
  local out = 0
  for tries = 1, 12 do -- when it lets go, and when it jumps again
    local high, again = 150 + tries % 4 * 12, 0.3 + math.floor((tries - 1) / 4) * 0.1
    local f = { frog = F.frog(480, 452, { "doubleJump", "wall" }), solids = solids, t = 0, lost = 0, by = {}, boss = { update = function() end, isSolidToPlayer = function() return false end, cageHits = function() end } }
    local at, since = "wall", 0
    while f.t < 14 and f.frog.y > -60 do
      F.step(f, function(_, h)
        local p, mid = f.frog, f.frog.x + 13
        since = since + F.DT
        if at == "wall" then
          h.x = side
          h.jump = f.t % 0.34 < 0.2
          if p.y < high and math.abs(mid - (side < 0 and 96 or 864)) < 60 then at, since = "over", 0 end
        elseif at == "over" then
          h.x = -side
          h.jump = since > 0.03 and since < 0.25 or since > again and since < again + 0.25
          if p.grounded and p.y < 190 then at, since = "shelf", 0 elseif p.grounded then at = "wall" end
        else -- under the shaft, up, and on up its nearer wall
          local x = math.max(shaft0, shelf0) + 24
          if p.grounded and p.y > 190 then at = "wall" end
          if p.grounded and math.abs(mid - x) > 8 then h.x = mid < x and 1 or -1 since = 0
          else h.x = p.y < 90 and -1 or 0 h.jump = since < 0.28 or since > 0.34 and since < 0.6 or since > 0.6 and since % 0.34 < 0.2 end
        end
      end)
    end
    if f.frog.y <= -60 then out = out + 1 end
    if os.getenv("SHAFTS") then print(id, tries, f.frog.y <= -60, at, ("%.1f s at %.0f,%.0f"):format(f.t, f.frog.x, f.frog.y)) end
  end
  assert(out >= 6, ("out of %s: %d of 12"):format(id, out))
end
F.done()

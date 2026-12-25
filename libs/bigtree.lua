-- The one great tree a level's open crown hangs in (tree in the layout): its trunk and boughs are given there, and from the nearest
-- of them a branch grows to every leafy shelf in reach. Only to look at, behind the shelves: nothing of it is solid.
-- Painted by libs/terrain.lua. Pure Lua, so that tests can use it.
local Nudge = require("libs.nudge")

local BigTree = {}

local REACH = 17 -- cells: a shelf further than this from any bough belongs to something else

-- a limb is { x0, y0, bend x, bend y, x1, y1, r0, r1 }: where it starts, what it bends toward, where it ends, how thick there
function BigTree.at(b, t)
  local u = 1 - t
  return u * u * b[1] + 2 * u * t * b[3] + t * t * b[5], u * u * b[2] + 2 * u * t * b[4] + t * t * b[6], b[7] + (b[8] - b[7]) * t
end

-- every limb, thickest first, in cells of the world; and the shelves nothing reaches, as { pane id, column, row }
function BigTree.grow(layout)
  local tree, limbs, bare = layout.tree, {}, {}
  if not tree then return nil end
  for i, b in ipairs(tree.boughs) do limbs[i] = b end
  local function branch(x, y, half)
    local best, bx, by, br
    local trunk = tree.boughs[1][1]
    local out = math.max(-4, math.min(4, (x - trunk) * 0.3)) -- and away from the trunk
    for _, b in ipairs(tree.boughs) do
      for i = 0, 60 do
        local px, py, r = BigTree.at(b, i / 60)
        local lean = py > y and out * math.min(1, (py - y) / 4) or 0
        local d = math.sqrt((px + lean - x) ^ 2 + (py - y) ^ 2) - r + math.max(0, y - py) * 0.6 -- branches would rather grow up than down
        if not best or d < best then best, bx, by, br = d, px, py, r end
      end
    end
    if best > REACH then return false end
    local thick = math.min(0.5, br * 0.7)
    limbs[#limbs + 1] = { bx, by, bx + (x - bx) * 0.7, by + (y - by) * 0.35 + 0.3, x, y + 0.5, thick, 0.16 }
    limbs[#limbs + 1] = { x - half, y + 0.3, x, y + 0.7, x + half, y + 0.3, 0.16, 0.16 } -- along under the leaves
    return true
  end
  for _, p in ipairs(layout.panes) do
    local nudged = Nudge.read(p.nudges)
    if p.place == "canopy" and p.gx * 30 >= tree.from and p.gx * 30 < tree.to then
      for r, row in ipairs(p.rows) do
        for _, kind in ipairs({ "=+", "e+" }) do
          local c, last = row:find(kind)
          while c do
            local off
            if nudged then -- another ledge can start right beside this one
              for k = c, last - 1 do if kind == "=+" and nudged[(r - 1) * 30 + k] then last = k break end end
              off = nudged[(r - 1) * 30 + c - 1]
            end
            local half = (last - c + 1) / 2
            local x, y = p.gx * 30 + c - 1 + half + (off and off[1] / 32 or 0), p.gy * 20 + r - 1 + (off and off[2] / 32 or 0)
            if not branch(x, y, half - 0.4) then bare[#bare + 1] = { p.id, c - 1, r - 1 } end
            c, last = row:find(kind, last + 1)
          end
        end
      end
    end
  end
  return limbs, bare
end

return BigTree

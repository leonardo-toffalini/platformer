-- Walks a level's layout cell by cell, for the level tests: where the frog can get to, and what it has to go through.
-- shortcut: jumps are counted in cells and never touch thorns; nothing moves and nothing fights. How hard a way feels needs playing.
local Thorns = require("libs.thorns")
local COLS, ROWS = 30, 20
local W, OX, OY = 2000, 600, 100 -- a cell's number is (y + OY) * W + x + OX, so that levels can reach left of and above 0
local WOOD = { ["#"] = true, l = true, t = true }                                  -- what is solid
local SHELF = { ["="] = true, y = true, a = true, e = true, u = true, b = true, p = true, n = true, N = true, M = true, d = true,
  W = true, ["*"] = true, ["@"] = true, ["8"] = true, ["9"] = true, ["+"] = true }                                                       -- a skater throws the frog up higher than a jump, a mayfly or a ring of whirligigs nearly as high
local HELD = { ["|"] = true, ["5"] = true }                                        -- shut, unless the walk says otherwise

-- opts.up, opts.across: how far a jump goes; opts.air: how much of it is left once the frog is falling (the double jump). opts.cling: any wall will do to hold on to.
-- opts.bounce: off a steady fly (steady in its pane) the frog can go on: this many cells up again, and all the way across
return function(path, opts)
  local layout = dofile(path)
  local grid, start, SKY = {}, nil, 5
  for _, p in ipairs(layout.panes) do
    assert(not grid[p.gx .. "," .. p.gy], p.id .. ": two panes in one place")
    grid[p.gx .. "," .. p.gy], grid[p.id] = p, p
    assert(#p.rows == ROWS, p.id .. ": rows")
    for r, row in ipairs(p.rows) do
      assert(#row == COLS, ("%s: row %d is %d wide"):format(p.id, r - 1, #row))
      if row:find("P") then start = (p.gy * ROWS + r - 1 + OY) * W + p.gx * COLS + row:find("P") - 1 + OX end
    end
  end
  local L = { layout = layout, start = start, grid = grid }
  local function at(x, y)
    local p = grid[math.floor(x / COLS) .. "," .. math.floor(y / ROWS)]
    if p then return p.rows[y % ROWS + 1]:sub(x % COLS + 1, x % COLS + 1), p end
    local below = grid[math.floor(x / COLS) .. "," .. math.floor(y / ROWS) + 1] -- jumping off the top of the screen
    if below and below.openTop and y % ROWS >= ROWS - SKY and below.rows[1]:sub(x % COLS + 1, x % COLS + 1) ~= "#" then return "sky", below end
  end
  L.at = at

  local cells, owner, cradles, flies = {}, {}, {}, {} -- nil where the frog can't be: thorns, water, past the edge
  for _, p in ipairs(layout.panes) do
    local X, Y = p.gx * COLS, p.gy * ROWS
    local wet = layout.water and not p.dry and not grid[p.gx .. "," .. p.gy + 1]
    assert(not (p.openTop and grid[p.gx .. "," .. p.gy - 1]), p.id .. ": an open top under another pane")
    for r = p.openTop and -SKY or 0, ROWS - 1 do for c = 0, COLS - 1 do
      local ch, k = at(X + c, Y + r), (Y + r + OY) * W + X + c + OX
      if Thorns.is(ch) then -- every thorn grows from something
        local d, n = Thorns.DIR[ch], 1
        while at(X + c + d[1] * n, Y + r + d[2] * n) == ch do n = n + 1 end
        assert(at(X + c + d[1] * n, Y + r + d[2] * n) == "#", ("%s: thorn in the air at %d,%d"):format(p.id, c, r))
      elseif WOOD[ch] or not (wet and r >= layout.water + (p.glass and 1 or 0)) then
        if p.glass and r == layout.water then ch = "#" end -- water that holds
        cells[k], owner[k] = WOOD[ch] and "#" or SHELF[ch] and "=" or (HELD[ch] or ch == "sky" or ch == "6") and ch or ".", p.id
        if p.steady and ch == "F" then for dx = -1, 1 do flies[k + dx], flies[k - W + dx] = true, true end end -- a dive also takes it from beside it
        if ch == "y" then cradles[#cradles + 1] = k end
        if ch == "O" then for dx = -3, 3 do cells[k + dx] = "=" end end -- the wheel's logs come by
      end
    end end
  end

  for _, k in ipairs(cradles) do -- two cells wide, about the middle of its own
    for d = -1, 1, 2 do if cells[k + d] == "." then cells[k + d] = "=" end end
  end

  -- everywhere the frog can stand (or cling) from a cell. can: the held things that are open to it. o.only: the panes it may go
  -- through; o.up, o.across: other jumps than the level's; o.step: one jump or fall only. found(k): stop there. Returns the spots and a set of them, or true if found
  function L.walk(from, can, o, found)
    o = o or {}
    local UP, ACROSS, AIR, cling = o.up or opts.up, o.across or opts.across, o.air or opts.air or 0, opts.cling or o.cling
    local best, spots, stood, queue, head = {}, {}, {}, {}, 1
    local function hold(k) local ch = cells[k] return ch == "#" or (HELD[ch] and not can[ch]) end
    local function go(k, up, across)
      local ch = cells[k]
      if up > UP or across > ACROSS or not ch or hold(k) or (o.only and not o.only[owner[k]]) then return end
      if ch ~= "sky" and (hold(k + W) or cells[k + W] == "=" or cling and (hold(k - 1) or hold(k + 1))) then
        up, across = 0, 0
        if not stood[k] then
          stood[k] = true
          spots[#spots + 1] = k
          if found and found(k) then return true end
        end
        if o.step and k ~= from then return end
      end
      if flies[k] and opts.bounce then up, across = math.min(up, UP - opts.bounce), 0 end
      for u = 0, up do local a = best[k * 100 + u] if a and a <= across then return end end -- been here with more to spare
      best[k * 100 + up] = across
      queue[#queue + 1] = { k, up, across }
    end
    if go(from, 0, 0) then return true end
    while queue[head] do
      local k, up, across = unpack(queue[head])
      head = head + 1
      if go(k - W, up + 1, across) or go(k - 1, up, across + 1) or go(k + 1, up, across + 1) or go(k + W, math.max(up, UP - AIR), across) then return true end
    end
    return not found and spots, stood
  end

  function L.panesOf(spots)
    local ids = {}
    for _, k in ipairs(spots) do ids[owner[k]] = true end
    return ids
  end

  -- the knots within the tongue's reach of these spots: for each, a spot beside it
  function L.knots(stood)
    local list = {}
    for k, ch in pairs(cells) do if ch == "6" then
      local spot
      for dy = 0, 2 do for dx = -1, 1 do local q = k + dy * W + dx if stood[q] then spot = q end end end
      list[#list + 1] = spot
    end end
    return list
  end

  -- a way works on its own, in no other pane than those it names
  function L.way(name, ids, can, o)
    local only, last, first = {}, nil, nil
    for id in ids:gmatch("%S+") do assert(grid[id], id) only[id], last, first = true, id, first or id end
    local from = start
    if owner[start] ~= first then for k, id in pairs(owner) do -- anywhere to stand in its first pane
      if id == first and cells[k] == "." and (cells[k + W] == "#" or cells[k + W] == "=") and (from == start or k < from) then from = k end
    end end
    assert(L.panesOf(L.walk(from, can or {}, { only = only, up = o and o.up, across = o and o.across }))[last], "the way called " .. name .. " doesn't get to " .. last)
  end

  -- from every one of these spots the frog can still get to each of these cells
  function L.neverStuck(spots, goals, can, o)
    local into, step = {}, setmetatable({ step = true }, { __index = o or {} })
    for _, k in ipairs(spots) do -- where a single jump or fall leads, turned round
      for _, to in ipairs((L.walk(k, can, step))) do into[to] = into[to] or {} table.insert(into[to], k) end
    end
    for _, goal in ipairs(goals) do
      local good, list = { [goal] = true }, { goal }
      for _, k in ipairs(list) do for _, from in ipairs(into[k] or {}) do
        if not good[from] then good[from] = true list[#list + 1] = from end
      end end
      for _, k in ipairs(spots) do
        if not good[k] then
          error(("stuck in %s at column %d, row %d: no way to %s"):format(owner[k], (k % W - OX) % COLS, (math.floor(k / W) - OY) % ROWS, owner[goal]))
        end
      end
    end
  end
  function L.owner(k) return owner[k] end
  return L
end

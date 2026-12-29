-- Writes screens that were edited in the game (libs/editor.lua) back into the text of maps/<level>/layout.lua: only the letters of
-- their rows and their `nudges` line, so that the notes and everything else in the file stay as they are. Screens can also be added and taken
-- out, in a sketch (libs/sketch.lua). Pure Lua.
local LayoutFile = {}

-- the line for a list of nudges (libs/nudge.lua)
local function nudgeLine(list)
  local out = {}
  for i, n in ipairs(list) do out[i] = ("{ %d, %d, %d, %d }"):format(n[1], n[2], n[3], n[4]) end
  return "      nudges = { " .. table.concat(out, ", ") .. " }, -- column, row, right, down: see libs/nudge.lua"
end

local function sameNudges(a, b)
  a, b = a or {}, b or {}
  if #a ~= #b then return false end
  for i, n in ipairs(a) do for k = 1, 4 do if n[k] ~= b[i][k] then return false end end end
  return true
end
-- whether two screens have the same letters and nudges
function LayoutFile.same(a, b)
  for i, row in ipairs(a.rows) do if row ~= b.rows[i] then return false end end
  return sameNudges(a.nudges, b.nudges)
end

-- the level a text describes, its screens by their id
function LayoutFile.read(text)
  local layout = assert(loadstring(text, "=layout"))()
  local byId = {}
  for _, def in ipairs(layout.panes) do byId[def.id] = def end
  return layout, byId
end

-- a new screen as it stands in a file, line by line
local function screen(def)
  local out = {
    "    {",
    ('      id = "%s", gx = %d, gy = %d, title = "", place = "%s", dry = true,'):format(def.id, def.gx, def.gy, def.place),
    "      rows = {",
  }
  for r, row in ipairs(def.rows) do out[#out + 1] = ('        "%s", -- %d'):format(row, r - 1) end
  out[#out + 1] = "      },"
  out[#out + 1] = "    },"
  if def.nudges and def.nudges[1] then table.insert(out, 3, nudgeLine(def.nudges)) end
  return out
end
LayoutFile.screen = screen

-- the text without the screens that changes has as false, and with those that are new after the last one
local function others(text, changes)
  local out, block = {}, nil
  for line in (text:sub(-1) == "\n" and text or text .. "\n"):gmatch("([^\n]*)\n") do
    if line == "    {" then block = {} end
    if block then
      block[#block + 1] = line
      block.id = block.id or line:match('^%s*id = "([^"]+)"')
      if line == "    }," then
        if changes[block.id] ~= false then for _, l in ipairs(block) do out[#out + 1] = l end end
        out.last, block = #out, nil
      end
    else out[#out + 1] = line end
  end
  assert(out.last and not block, "the screens can't be told apart in the file")
  local new = {}
  for _, s in pairs(changes) do if s and s.new then new[#new + 1] = s.new end end
  table.sort(new, function(a, b) return #a.id ~= #b.id and #a.id < #b.id or #a.id == #b.id and a.id < b.id end)
  local at = out.last
  for _, def in ipairs(new) do for _, line in ipairs(screen(def)) do at = at + 1 table.insert(out, at, line) end end
  return table.concat(out, "\n") .. (text:sub(-1) == "\n" and "\n" or "")
end

-- text: the whole file. changes: { [id of a screen] = { rows = 20 strings, nudges = list or nil, new = the screen if it isn't in there yet }, or false to
-- take it out }. Returns the new text; an error if anything is not as expected, and then nothing should be written
function LayoutFile.rewrite(text, changes)
  local whole, all = false, changes
  for _, s in pairs(all) do whole = whole or not s or s.new end
  if whole then
    local _, was = LayoutFile.read(text)
    for id, s in pairs(all) do assert((was[id] == nil) == (s and s.new ~= nil), "screen " .. id .. " is not as it was in the file") end
    text, changes = others(text, all), {}
    for id, s in pairs(all) do if s then changes[id] = s end end
    local layout, now = LayoutFile.read(text)
    local at = {}
    for _, def in ipairs(layout.panes) do
      assert(not at[def.gx .. "," .. def.gy], "two screens in one place")
      at[def.gx .. "," .. def.gy] = true
    end
    for id in pairs(was) do assert((now[id] ~= nil) == (all[id] ~= false), "screen " .. id .. " would be lost") end
  end
  local _, before = LayoutFile.read(text)
  local out, id, row, done = {}, nil, nil, {}
  for line in (text:sub(-1) == "\n" and text or text .. "\n"):gmatch("([^\n]*)\n") do
    local named = line:match('^%s*id = "([^"]+)"') or line:match('^%s*{%s*id = "([^"]+)"')
    if named then id = named end
    local change = id and changes[id]
    if change and not done[id] and row == nil and line:match("^%s*nudges = ") then line = nil -- comes again with the rows
    elseif change and not done[id] and line:match("^%s*rows = {%s*$") then
      if change.nudges and change.nudges[1] then out[#out + 1] = nudgeLine(change.nudges) end
      row = 0
    elseif row then
      local a, b = line:match('^(%s*")[^"]*(".*)$')
      if a then
        row = row + 1
        line = a .. change.rows[row] .. b
        if row == 20 then row, done[id] = nil, true end
      end
    end
    if line then out[#out + 1] = line end
  end
  local new = table.concat(out, "\n") .. (text:sub(-1) == "\n" and "\n" or "")
  local _, after = LayoutFile.read(new)
  for name, change in pairs(changes) do
    assert(done[name] and LayoutFile.same(after[name], change), "screen " .. name .. " could not be written into the file")
  end
  for name, def in pairs(before) do
    assert(after[name] and (changes[name] or LayoutFile.same(after[name], def)), "screen " .. name .. " would have been changed too")
  end
  return new
end

return LayoutFile

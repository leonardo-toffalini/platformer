-- Writes screens that were edited in the game (libs/editor.lua) back into the text of maps/<level>/layout.lua: only the letters of
-- their rows and their `nudges` line, so that the notes and everything else in the file stay as they are. Pure Lua.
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

-- text: the whole file. changes: { [id of a screen] = { rows = 20 strings, nudges = list or nil } }. Returns the new text; an error if anything is not as
-- expected, and then nothing should be written
function LayoutFile.rewrite(text, changes)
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

-- The game as it was left, kept in FILE in LÖVE's save folder: one line for each thing, its name and then its values. What is in it is
-- up to main.lua (remember and recall). A list is always there when it is read, even if empty.
local Save = {}

local FILE = "progress.txt"

function Save.write(t)
  local lines = {}
  for name, v in pairs(t) do lines[#lines + 1] = name .. " " .. (type(v) == "table" and table.concat(v, " ") or tostring(v)) end
  table.sort(lines)
  love.filesystem.write(FILE, table.concat(lines, "\n") .. "\nend")
end

-- nil if there is none, or if it was cut off half written
function Save.read()
  local text = love.filesystem.read(FILE)
  if not text or text:sub(-4) ~= "\nend" then return nil end
  local t = setmetatable({}, { __index = function(s, name) s[name] = {} return s[name] end })
  for line in text:gmatch("[^\n]+") do
    local name, rest = line:match("^(%a+) ?(.*)$")
    if name then
      local list = {}
      for word in rest:gmatch("%S+") do list[#list + 1] = word end
      t[name] = list
    end
  end
  return t
end

function Save.erase() love.filesystem.remove(FILE) end

return Save

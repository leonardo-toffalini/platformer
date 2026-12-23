-- Runs every tests/*_test.lua with plain LuaJIT, from the repo root:   just test
-- or only those named:   luajit tests/run.lua tests/fly_test.lua
-- A test file is a script of asserts. Game code that needs LÖVE gets a bare stub; a test adds what it uses. Each runs in a
-- LuaJIT of its own, so what one puts in the place of LÖVE never reaches another; a few at a time.
package.path = "./?.lua;" .. package.path
local AT_ONCE = 6

if arg[1] == "--in" then
  love = { graphics = {}, filesystem = {}, math = { random = math.random } }
  local ok, err = pcall(dofile, arg[2])
  print(ok and "ok    " .. arg[2] or "FAIL  " .. arg[2] .. "\n      " .. tostring(err))
  os.exit(0)
end

local files = { unpack(arg) }
if not files[1] then for file in io.popen("ls tests/*_test.lua"):lines() do files[#files + 1] = file end end
local running, passed = {}, 0
for i = 1, #files + AT_ONCE do
  if files[i] then running[i] = io.popen(('"%s" tests/run.lua --in "%s" 2>&1'):format(arg[-1], files[i])) end
  local p = running[i - AT_ONCE]
  if p then
    local file, out = files[i - AT_ONCE], p:read("*a")
    p:close()
    if ("\n" .. out):find("\nok    " .. file .. "\n", 1, true) then passed = passed + 1
    elseif not out:find("FAIL  " .. file, 1, true) then out = "FAIL  " .. file .. " (it stopped halfway)\n" .. out end
    io.write(out)
  end
end
print(("%d of %d passed"):format(passed, #files))
os.exit(passed == #files and 0 or 1)

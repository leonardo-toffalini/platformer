-- Runs every tests/*_test.lua with plain LuaJIT, from the repo root:   just test
-- A test file is a script of asserts. Game code that needs LÖVE gets a bare stub; a test adds what it uses.
package.path = "./?.lua;" .. package.path
love = { graphics = {}, filesystem = {}, math = { random = math.random } }

local failed, total = 0, 0
for file in io.popen("ls tests/*_test.lua"):lines() do
  total = total + 1
  local ok, err = pcall(dofile, file)
  if ok then print("ok    " .. file) else failed = failed + 1 print("FAIL  " .. file .. "\n      " .. tostring(err)) end
end
print(("%d of %d passed"):format(total - failed, total))
os.exit(failed == 0 and 0 or 1)

-- Thorns.find groups thorn cells into brambles: by the ground they grow from, and as tall as they are stacked
local Thorns = require("libs.thorns")

local rows = {
  "#....#",
  "#>vv<#",
  "#>..<#",
  "#.^..#",
  "#.^^^#",
  "######",
}
local function at(c, r) local row = rows[r + 1] return row and row:sub(c + 1, c + 1) or nil end
local found = {}
for _, b in ipairs(Thorns.find(at, 0, 5, 0, 5)) do found[#found + 1] = ("%s %d,%d len %d n %d"):format(b.ch, b.c, b.r, b.len, b.n) end
local want = {
  "> 1,1 len 2 n 1", -- along the left wall, two cells down
  "< 4,1 len 2 n 1",
  "v 2,1 len 2 n 1",
  "^ 2,4 len 1 n 2", -- stacked two high: one tall bramble
  "^ 3,4 len 2 n 1", -- the rest of that floor run, one cell tall
}
table.sort(found) table.sort(want)
assert(table.concat(found, " | ") == table.concat(want, " | "), "found: " .. table.concat(found, " | "))

-- hit areas reach out from the ground: 9 art px for one cell, a cell more for each cell stacked
local x, y, w, h = Thorns.box({ ch = "^", c = 2, r = 4, len = 1, n = 2 })
assert(x == 32 and y == 80 - 25 and w == 16 and h == 25, ("tall floor box %d %d %d %d"):format(x, y, w, h))
x, y, w, h = Thorns.box({ ch = "<", c = 4, r = 1, len = 2, n = 1 })
assert(x == 80 - 9 and y == 16 and w == 9 and h == 32, ("right wall box %d %d %d %d"):format(x, y, w, h))

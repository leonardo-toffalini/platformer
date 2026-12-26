-- Walks the Hollow (maps/hollow/layout.lua): both lights that hold Tock's door can be reached, from anywhere and in any order, the door
-- and what is behind it stay shut until then, and what is kept for the double jump stays out of reach.
local L = require("tests.walk")("maps/hollow/layout.lua", { up = 3, across = 6, bounce = 2 }) -- a gap of five
local AFTER = { N = true, O = true, P = true, Q = true, Y1 = true, Y2 = true, Y3 = true, Y4 = true,
  Z1 = true, Z2 = true, Z3 = true, Z4 = true, Z5 = true, Z6 = true, Z7 = true } -- Tock's room, the way back from it, and what the double jump is for

local spots, stood = L.walk(L.start, {})
local before = L.panesOf(spots)
for _, p in ipairs(L.layout.panes) do
  if AFTER[p.id] then assert(not before[p.id], p.id .. " is open too early") else assert(before[p.id], p.id .. " can't be reached") end
end
-- a long fall drifts further than a jump, and a hit gives a little height
local wide = L.panesOf((L.walk(L.start, {}, { up = 4, across = 16 })))
for id in pairs(AFTER) do assert(not wide[id] or id:match("^Z"), id .. " can be fallen into") end -- the ledge over the way into Z keeps a fall out: tests/warm_test.lua

local knots = L.knots(stood)
assert(#knots == L.layout.knots, "the frog gets to " .. #knots .. " knots")
L.neverStuck(spots, knots, {})
assert(L.panesOf((L.walk(L.start, { ["5"] = true }))).N, "Tock can't be reached with both lights free")
local after = L.panesOf((L.walk(L.start, { ["5"] = true }, { up = 5, across = 8, air = 2 })))
for id in pairs(AFTER) do assert(after[id], id .. " can't be reached with the double jump") end

L.way("open crown", "A B C D V1 V2 V3 V8")
L.way("thin leaves", "A B C D V1 V6 V7 V8")
L.way("loop", "A B C D E F G H I J R S T U K L M")
L.way("next tree", "V8 V3 V10 V11 S T")
L.way("back up", "S V11 V10 V9 D")
L.way("to the snail and back", "T SN T")
L.way("ledges", "T W6 W5 W4 W3 L M")
L.way("ground", "T W6 W12 W11 W10 W9 W8 W7")
L.way("from the low light", "W7 W8 W9 W3 L M")
L.way("other doorkeeper", "W12 W13 W17 W18")
L.way("over the rollers", "W6 W14 W13")
L.way("out from the other door", "W17 W13 W12")
L.way("under his doorstep", "M W2 W1 W7") -- and straight back up to the door
L.way("the weights and the clock", "W7 W1 W2 M")
L.way("ledges to the low light", "T W6 W5 W4 W3 W2 W1 W7")
L.way("under the thorns", "W11 W16 W15 W10")
L.way("and back", "W10 W15 W16 W11")
L.way("back down with the double jump", "N M W2 W1 W7", { ["5"] = true }, { up = 5, across = 8 })
L.way("the warm rooms", "W7 Z1 Z2 Z3 Z4 Z5 Z6 Z7 Y2 Y3 Y4", {}, { up = 5, across = 14 }) -- off the flies: tests/warm_test.lua
L.way("four summers up", "Y3 Y2 Y1 P", {}, { up = 5, across = 8 })
L.way("up the trunk", "O P A Q", {}, { up = 5, across = 8 })

-- what is hidden stays hidden: with the false walls (7) solid nobody gets there
local path = os.tmpname()
local out = assert(io.open(path, "w"))
for line in io.lines("maps/hollow/layout.lua") do out:write((line:gsub('^%s+"[^"]+", %-%-', function(row) return (row:gsub("7", "#")) end)), "\n") end
out:close()
local W = require("tests.walk")(path, { up = 3, across = 6, bounce = 2 })
os.remove(path)
-- the climb asks for the bounce off a fly: without it neither way gets to the lamp
local plain = W.panesOf((W.walk(W.start, {})))
for _, id in ipairs({ "W13", "W14", "W17", "W18" }) do assert(not plain[id], id .. " is not hidden") end

-- the open crown is one tree: every shelf over the level hangs on it
local _, bare = require("libs.bigtree").grow(L.layout)
for _, b in ipairs(bare) do assert(not b[1]:match("^V"), ("the shelf in %s at %d, %d hangs on nothing"):format(b[1], b[2], b[3])) end

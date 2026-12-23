-- Walks the sparse reeds (maps/sparse/layout.lua): over the water that holds, past the guardian, to the far bank and back.
local L = require("tests.walk")("maps/sparse/layout.lua", { up = 5, across = 7, cling = true })
local spots = L.walk(L.start, {})
local got = L.panesOf(spots)
for _, p in ipairs(L.layout.panes) do assert(got[p.id], p.id .. " can't be reached") end
L.neverStuck(spots, { L.start }, {})

-- the notes of the score: each piece is as long as it says, and every note can be played
package.path = "./?.lua;" .. package.path
local Score = require("libs.score")
assert(math.abs(Score.pitch("A4") - 440) < 1e-9 and math.abs(Score.pitch("Bb3") - 233.08) < 0.01)
for name, piece in pairs(Score) do
  if type(piece) == "table" then
    local bars, meter = 0, piece.meter or 4
    for _, c in ipairs(piece.chords) do bars = bars + c[1] for note in c[2]:gmatch("%S+") do Score.pitch(note) end end
    assert(bars == piece.bars, name .. ": the chords take " .. bars .. " bars")
    local function voice(v, bars)
      local _, beats = Score.line(v[4])
      assert(beats % meter < 1e-6 or meter - beats % meter < 1e-6, name .. ": the voice at bar " .. v[1] .. " ends in the middle of one")
      assert(v[1] - 1 + beats / meter <= bars + 1e-6, name .. ": the voice at bar " .. v[1] .. " runs past the end")
    end
    for _, v in ipairs(piece.voices) do voice(v, piece.bars) end
    for _, v in ipairs(piece.intro.voices) do voice(v, piece.intro.bars) end
  end
end
print("score ok")

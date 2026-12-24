-- The score: the music of each level, written out as notes and played by a few instruments made in code, but for the violins, who are real.
-- All of it comes from the tune Hush hums (TUNE in libs/sound.lua): G Bb D C Bb, A Bb G, D F G Bb A F G.
local ffi = require("ffi")
local Score = {}

local RATE = 44100
local TAU, sin, exp, floor, min, max = math.pi * 2, math.sin, math.exp, math.floor, math.min, math.max
Score.RATE = RATE

---------------------------------------------------------------- the notes
-- chords: { bars, notes, how loud }. A voice: { first bar, instrument, how loud, "note/beats note/beats ..." }, - is a rest.
-- meter: beats in a bar, if not 4. late: how unevenly it is played, in seconds. rise, fall: how fast the chords come and go. wet: how big the room is. loud: all of it.
-- intro: what is heard once before it, and never again as it goes round

-- Waiting. The tune sets out again and again and stops on A, one step short of home. Bars 25 to 32 are the hope in it: the same
-- notes in B flat major. Then an empty room (41), the tune at half its pace (53), string and reed answering each other (65), the
-- hope once more, further up (77), and the long way down (89). The last A is taken up by the first chord, so it goes round
-- without ever having ended.
Score.hollow = {
  bpm = 56, bars = 100,
  intro = { bars = 4, voices = { -- the first chord, coming out of the silence a note at a time
    { 1, "swell", 0.55, "G2/16" }, { 1, "swell", 0.55, "-/3 D3/13" }, { 1, "swell", 0.6, "-/7 A3/9" }, { 1, "swell", 0.6, "-/10 Bb3/6" },
  } },
  chords = {
    { 2, "G2 D3 A3 Bb3", 0.6 }, { 2, "Eb2 Bb2 G3 D4", 0.7 }, { 2, "G2 D3 A3 Bb3", 0.75 }, { 1, "Eb2 Bb2 G3 D4", 0.85 }, { 1, "Eb2 Bb2 G3 D4", 0.95 },
    { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "D2 Bb2 F3 D4", 0.8 }, { 1, "C2 G2 Eb3 Bb3", 0.8 }, { 1, "F2 C3 G3 A3", 0.7 },
    { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "D2 Bb2 F3 D4", 0.8 }, { 1, "C2 G2 Eb3 Bb3", 0.8 }, { 1, "F2 C3 F3 A3", 0.7 },
    { 1, "G2 D3 F3 Bb3", 0.8 }, { 1, "Eb2 Bb2 G3 D4", 0.9 }, { 1, "Bb1 F2 D3 Bb3", 0.9 }, { 1, "A2 F3 C4", 0.8 },
    { 1, "C2 G2 Eb3 Bb3", 0.9 }, { 1, "Bb1 G2 D3 G3", 0.9 }, { 1, "Eb2 Bb2 G3 D4", 0.9 }, { 1, "F2 C3 F3 A3", 1 },
    { 1, "Bb1 F2 D3 F3 Bb3", 1.1 }, { 1, "A1 F2 C3 F3 A3", 1.1 }, { 1, "Eb2 Bb2 G3 D4", 1.2 }, { 1, "D2 Bb2 F3 D4", 1.1 },
    { 1, "Eb2 Bb2 G3 D4", 1.1 }, { 1, "F2 C3 F3 A3", 1 }, { 2, "Bb1 F2 D3 F3 C4", 1 },
    { 1, "C2 G2 Eb3 Bb3", 0.8 }, { 1, "Bb1 G2 D3 G3", 0.8 }, { 2, "Eb2 Bb2 G3 D4", 0.8 }, { 2, "G2 D3 A3 Bb3", 0.7 }, { 2, "F2 C3 G3 C4", 0.6 },
    { 2, "C2 G2 Eb3 D4", 0.6 }, { 2, "Ab2 Eb3 G3 C4", 0.7 }, { 2, "Eb2 Bb2 G3 D4", 0.7 }, { 2, "Bb1 F2 D3 A3", 0.7 },
    { 2, "C2 G2 Eb3 D4", 0.7 }, { 1, "Ab2 Eb3 G3 C4", 0.8 }, { 1, "F2 C3 G3 A3", 0.7 },
    { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "Ab2 Eb3 G3 C4", 0.9 }, { 1, "C2 G2 Eb3 Bb3", 0.8 }, { 1, "Bb1 F2 D3 Bb3", 0.8 },
    { 1, "D2 Bb2 F3 A3", 0.8 }, { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "G2 D3 F3 Bb3", 0.8 }, { 1, "C2 G2 Eb3 Bb3", 0.9 },
    { 1, "F2 C3 F3 A3", 0.8 }, { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "Ab2 Eb3 G3 C4", 0.8 }, { 1, "F2 C3 G3 A3", 0.7 },
    { 1, "G2 D3 A3 Bb3", 0.7 }, { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "Bb1 F2 D3 A3", 0.8 }, { 1, "F2 C3 F3 A3", 0.8 },
    { 1, "C2 G2 Eb3 D4", 0.8 }, { 1, "Bb1 G2 D3 G3", 0.8 }, { 1, "Ab2 Eb3 G3 C4", 0.9 }, { 1, "F2 C3 G3 C4", 0.8 },
    { 1, "Eb2 Bb2 G3 D4", 0.8 }, { 1, "D2 A2 F3 C4", 0.8 }, { 1, "Eb2 Bb2 G3 D4", 0.9 }, { 1, "F2 C3 F3 A3", 1 },
    { 1, "Bb1 F2 D3 F3 C4", 1 }, { 1, "G2 D3 F3 Bb3", 1 }, { 1, "Eb2 Bb2 G3 D4", 1.1 }, { 1, "F2 C3 F3 A3", 1.1 },
    { 1, "D2 A2 F3 C4", 1.1 }, { 1, "G2 D3 F3 Bb3", 1.1 }, { 1, "C2 G2 Eb3 D4", 1.1 }, { 1, "F2 C3 G3 A3", 1 },
    { 1, "Eb2 Bb2 G3 D4", 1.1 }, { 1, "D2 Bb2 F3 D4", 1 }, { 2, "Bb1 F2 D3 F3 C4", 0.9 },
    { 2, "C2 G2 Eb3 D4", 0.8 }, { 2, "Ab2 Eb3 G3 C4", 0.8 }, { 2, "Eb2 Bb2 G3 D4", 0.7 }, { 2, "G2 D3 F3 A3", 0.7 },
    { 2, "Eb2 Bb2 G3 D4", 0.7 }, { 2, "F2 C3 G3 C4", 0.6 },
  },
  voices = {
    { 3, "pluck", 0.5, "-/2 D5/2 -/4 -/4 -/2 A4/2" },
    { 7, "pluck", 0.6, "-/2 Bb4/2 -/2 D4/1 F4/1" }, -- leads up to the G of the tune
    { 9, "pluck", 0.8, "G4/1 Bb4/1 D5/2 C5/1 Bb4/3 -/1 A4/1 Bb4/1 G4/1 -/4" },
    { 13, "pluck", 0.8, "G4/1 Bb4/1 D5/2 C5/1 Bb4/3 -/2 A4/1 Bb4/1 A4/4" },
    { 17, "reed", 0.8, "D4/1 F4/1 G4/2 Bb4/2 A4/2 F4/3 -/1 -/4" },
    { 20, "pluck", 0.6, "-/1 C5/1 A4/2" },
    { 21, "reed", 0.8, "G4/1 Bb4/1 D5/2 C5/1 Bb4/3 G4/1 A4/1 Bb4/2 C5/3.5 -/0.5" },
    { 25, "reed", 0.9, "D5/2 F5/2 C5/3 A4/1 Bb4/1 D5/1 G5/2 F5/2 D5/2 G4/1 Bb4/1 D5/2 C5/2 A4/2 Bb4/5 -/3" },
    { 25, "pluck", 0.5, "-/2 D4/1 F4/1 -/2 C4/1 F4/1 -/3 Bb4/1 -/2 F4/1 Bb4/1 -/3 G4/1 -/2 C4/1 F4/1 -/2 D4/1 F4/1 C5/4" },
    { 33, "pluck", 0.7, "-/2 G4/1 Bb4/1 D5/3 -/1 C5/1 Bb4/3 -/4 -/2 A4/1 Bb4/1 -/4 A4/4 -/4" },
    -- the lowest string, only where the tune is
    { 5, "low", 0.25, "G2/8" }, { 7, "low", 0.4, "Eb2/8" },
    { 9, "low", 0.6, "Eb2/4 D2/4 C2/4 F2/4 Eb2/4 D2/4 C2/4 F2/4 G2/4 Eb2/4 Bb1/4 A1/4 C2/4 Bb1/4 Eb2/4 F2/4 Bb1/4 A1/4 Eb2/4 D2/4 Eb2/4 F2/4 Bb1/8" },
    { 33, "low", 0.45, "C2/4 Bb1/4 Eb2/8" },
    -- somebody counting, and not quite evenly. Low and soft: nothing like the click that warns of Tock
    { 1, "wood", 0.5, "D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4" },
    { 35, "wood", 0.5, "D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4" },
    -- an empty room
    { 41, "pluck", 0.55, "-/2 G5/2 -/1 D5/3 -/4 -/2 C5/1 Bb4/1 G4/4 -/4 -/2 A4/2 F4/1 D4/3 -/4 -/1 Eb4/1 G4/1 Bb4/1 C5/4 -/4" },
    { 41, "low", 0.35, "C2/8 Ab1/8 Eb2/8 Bb1/8 C2/8 Ab1/4 F2/4" },
    { 45, "wood", 0.4, "D3/1.6 A2/14.4 D3/1.6 A2/6.4" },
    -- the tune at half its pace
    { 53, "reed", 0.75, "G4/2 Bb4/2 D5/4 C5/2 Bb4/5 -/1 A4/2 Bb4/2 G4/3.5 -/0.5 D4/2 F4/2 G4/2 Bb4/2 A4/3 F4/1 G4/4 -/4 -/4" },
    { 53, "pluck", 0.45, "-/2 Bb3/1 D4/1 -/2 Eb4/1 G4/1 -/2 Eb4/1 G4/1 -/1 F4/1 D4/2 -/2 F4/1 D4/1 -/1 Bb3/1 D4/2 -/4 -/2 Eb4/1 D4/1 -/2 C4/2 -/1 Bb3/1 D4/1 G4/1 C5/1 G4/3 -/2 C4/1 F4/1" },
    { 53, "low", 0.5, "Eb2/4 Ab1/4 C2/4 Bb1/4 D2/4 Eb2/4 G2/4 C2/4 F2/4 Eb2/4 Ab1/4 F2/4" },
    -- one asks, the other answers
    { 65, "pluck", 0.75, "G4/1 Bb4/1 D5/2 -/4 D5/1 C5/1 A4/2 -/4 -/1 Eb5/1 D5/2 -/4 C5/1 Eb5/1 G5/2 -/4 -/2 D5/1 Bb4/1 -/4 -/2 G4/1 Bb4/1 C5/4" },
    { 66, "reed", 0.7, "-/1 Bb4/1 A4/1 G4/1 -/4 -/1 A4/1 G4/1 F4/1 -/4 D4/1 F4/1 G4/2 -/4 -/1 C5/3 Bb4/3 -/1 A4/2 F4/2 G4/3.5 -/0.5 -/4" },
    { 65, "low", 0.5, "G2/4 Eb2/4 Bb1/4 F2/4 C2/4 Bb1/4 Ab1/4 F2/4 Eb2/4 D2/4 Eb2/4 F2/4" },
    -- the hope once more
    { 77, "reed", 0.85, "F4/1 Bb4/1 D5/2 -/1 F5/1 D5/2 G5/3 F5/1 C5/3.5 -/0.5 A4/1 C5/1 F5/2 D5/2 Bb4/2 G4/1 Bb4/1 Eb5/1 D5/1 C5/3 A4/1 Bb4/2 D5/2 F5/3 D5/1 C5/1 Bb4/4 -/3" },
    { 77, "pluck", 0.5, "-/3 F4/1 D4/4 -/2 Bb4/1 D5/1 -/2 F4/1 A4/1 -/3 C5/1 -/2 F4/1 A4/1 -/4 -/2 F4/1 C5/1 -/2 G4/1 Bb4/1 -/2 F4/1 Bb4/1 -/2 D4/1 F4/1 C5/4" },
    { 77, "low", 0.6, "Bb1/4 G2/4 Eb2/4 F2/4 D2/4 G2/4 C2/4 F2/4 Eb2/4 D2/4 Bb1/8" },
    -- the long way down
    { 89, "pluck", 0.65, "-/2 G4/1 Bb4/1 D5/4 -/1 C5/1 Bb4/2 -/4 -/2 A4/1 Bb4/1 G4/4 -/4 -/1 D4/1 F4/1 G4/1 Bb4/4 -/4 A4/4 -/4" },
    { 89, "low", 0.4, "C2/8 Ab1/8 Eb2/8 G2/8" },
    { 91, "wood", 0.5, "D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4 D3/1.6 A2/6.4" },
  },
}

-- Holding. In three, like a cradle rocking, over water. The reeds (17, 65, 101) hold every note on into the next chord, where it
-- hurts, and only then let it go a step down. The string has no more than the beginning of the tune: the whole of it is Hush's,
-- and the nearer he is heard the more all this makes room for him (libs/sound.lua).
Score.cradlewood = {
  bpm = 52, meter = 3, bars = 124,
  intro = { bars = 4, voices = {
    { 1, "swell", 0.6, "Eb2/12" }, { 1, "swell", 0.6, "-/3 Bb2/9" }, { 1, "swell", 0.65, "-/5 F3/7" }, { 1, "swell", 0.65, "-/8 G3/4" },
  } },
  chords = {
    { 2, "Eb2 Bb2 F3 G3", 0.7 }, { 2, "D2 Bb2 F3 G3", 0.7 }, { 2, "C2 G2 Eb3 D4", 0.7 }, { 2, "G2 D3 F3 A3", 0.7 },
    { 2, "Eb2 Bb2 G3 D4", 0.8 }, { 2, "F2 C3 G3 A3", 0.8 }, { 1, "G2 D3 G3 C4", 0.8 }, { 1, "G2 D3 G3 Bb3", 0.8 }, { 2, "G2 D3 F3 Bb3", 0.7 },
    { 2, "C2 G2 Eb3 D4", 0.8 }, { 2, "Bb1 G2 D3 G3", 0.8 }, { 2, "Ab2 Eb3 G3 C4", 0.9 }, { 2, "G2 Eb3 Bb3 D4", 0.8 },
    { 2, "C2 G2 Eb3 D4", 0.8 }, { 2, "D2 A2 F3 C4", 0.8 }, { 2, "Eb2 Bb2 G3 D4", 0.9 }, { 2, "F2 C3 G3 A3", 0.8 },
    { 2, "Eb2 Bb2 G3 D4", 0.8 }, { 2, "D2 Bb2 F3 D4", 0.8 }, { 2, "C2 G2 Eb3 D4", 0.8 }, { 2, "G2 D3 F3 A3", 0.8 },
    { 2, "Eb2 Bb2 G3 D4", 0.9 }, { 2, "D2 Bb2 F3 D4", 0.9 }, { 2, "C2 G2 Eb3 Bb3", 0.8 }, { 2, "F2 C3 F3 A3", 0.8 },
    { 4, "Ab2 Eb3 G3 C4", 0.7 }, { 4, "Bb1 F2 D3 A3", 0.7 }, { 4, "C2 G2 Eb3 D4", 0.7 }, { 2, "Eb2 Bb2 G3 D4", 0.7 }, { 2, "F2 C3 G3 A3", 0.8 },
    { 2, "Bb1 F2 D3 A3", 0.9 }, { 2, "G2 D3 F3 Bb3", 1 }, { 2, "Eb2 Bb2 G3 D4", 1.1 }, { 2, "F2 C3 F3 A3", 1.1 },
    { 2, "D2 A2 F3 C4", 1.1 }, { 2, "Eb2 Bb2 G3 D4", 1.1 }, { 2, "C2 G2 Eb3 D4", 1 }, { 2, "F2 C3 F3 A3", 1 }, { 4, "Bb1 F2 D3 F3 C4", 0.9 },
    { 2, "G2 D3 F3 Bb3", 0.7 }, { 2, "Eb2 Bb2 G3 D4", 0.8 }, { 2, "C2 G2 Eb3 D4", 0.8 }, { 2, "D2 A2 F3 C4", 0.8 },
    { 2, "G2 D3 F3 Bb3", 0.8 }, { 2, "Eb2 Bb2 G3 D4", 0.8 }, { 2, "Ab2 Eb3 G3 C4", 0.9 }, { 2, "F2 C3 G3 A3", 0.8 },
    { 2, "C2 G2 Eb3 D4", 0.9 }, { 2, "Bb1 G2 D3 G3", 0.8 }, { 2, "Ab2 Eb3 G3 C4", 0.9 }, { 2, "G2 Eb3 Bb3 D4", 0.8 },
    { 2, "F2 C3 F3 A3", 0.8 }, { 2, "G2 D3 F3 A3", 0.7 }, { 4, "Eb2 Bb2 G3 D4", 0.7 }, { 4, "C2 G2 Eb3 D4", 0.7 },
    { 2, "F2 C3 G3 Bb3", 0.7 }, { 2, "F2 C3 G3 A3", 0.6 },
  },
  voices = {
    -- rocking
    { 3, "pluck", 0.5, "-/1 F4/2 -/3 -/1 G3/1 D4/1 Eb4/2 -/1 -/1 D4/1 F4/1 A4/2 -/1 -/1 Bb3/1 D4/1 G4/2 -/1 -/1 C4/1 G4/1 A4/2 -/1 C5/3 Bb4/3" },
    { 5, "low", 0.35, "C2/6 G2/6 Eb2/6 F2/6 G2/12" },
    -- two that won't let go
    { 17, "reed", 0.7, "Eb5/7 D5/6 C5/6 Bb4/5 -/3 G4/4 F4/5 Bb4/7 A4/5" },
    { 18, "reed", 0.55, "G4/9 -/3 Eb4/3 F4/3 G4/3" },
    { 17, "pluck", 0.5, "-/4 G3/1 Eb4/1 -/4 G3/1 D4/1 -/4 G3/1 C4/1 -/4 Bb3/1 D4/1 -/4 G3/1 Eb4/1 -/4 A3/1 C4/1 -/4 G3/1 D4/1 -/4 C4/1 G4/1" },
    { 17, "low", 0.5, "C2/6 Bb1/6 Ab1/6 G2/6 C2/6 D2/6 Eb2/6 F2/6 Eb2/6 D2/6 C2/6 G2/6 Eb2/6 D2/6 C2/6 F2/6" },
    -- as much of the tune as is anyone else's
    { 33, "pluck", 0.75, "G4/1 Bb4/1 D5/1 -/3 C5/1 Bb4/2 -/3 -/1 A4/1 Bb4/1 G4/3 -/6 G4/1 Bb4/1 D5/1 -/1 F5/2 D5/2 C5/1 Bb4/3 -/1 Bb4/1 A4/1 G4/3 -/1 G4/1 A4/1 C5/3" },
    { 39, "reed", 0.6, "-/1 D4/1 F4/1 A4/3" },
    -- still water
    { 49, "pluck", 0.55, "-/3 G5/3 -/1 Eb5/2 -/3 -/3 -/2 F5/1 D5/3 -/3 -/3 -/1 G4/1 D5/1 Eb5/3 -/3 D5/3 Bb4/3 -/1 C5/1 A4/1 G4/3" },
    { 49, "low", 0.35, "Ab1/12 Bb1/12 C2/12 Eb2/6 F2/6" },
    -- the hope: B flat, and it rocks again
    { 65, "reed", 0.8, "D5/3 C5/1 D5/1 F5/5 D5/2 G5/5 F5/1 C5/4 A4/2 A4/1 C5/1 F5/4 D5/4 Bb4/2 G4/1 Bb4/1 D5/1 Eb5/4 D5/1 C5/4 C5/3 Bb4/8 -/1" },
    { 65, "pluck", 0.5, "-/1 D4/1 F4/1 A4/2 -/1 -/1 D4/1 F4/1 Bb4/2 -/1 -/1 D4/1 G4/1 Bb4/2 -/1 -/1 C4/1 F4/1 A4/2 -/1 -/1 C4/1 F4/1 A4/2 -/1 -/1 D4/1 G4/1 Bb4/2 -/1 -/1 D4/1 G4/1 Eb4/2 -/1 -/1 C4/1 F4/1 A4/2 -/1 -/1 D4/1 F4/1 C5/2 -/1 -/6" },
    { 65, "low", 0.6, "Bb1/6 G2/6 Eb2/6 F2/6 D2/6 Eb2/6 C2/6 F2/6 Bb1/12" },
    -- one moves, the other stays where it is
    { 85, "pluck", 0.7, "D4/1 F4/1 G4/1 Bb4/3 A4/1 G4/2 -/3 -/1 D5/1 Eb5/1 D5/3 C5/1 A4/2 -/3 D4/1 F4/1 G4/1 Bb4/1 D5/2 -/1 Bb4/1 G4/1 F4/3 -/1 Eb4/1 G4/1 C5/3 Bb4/1 A4/2 -/3" },
    { 88, "reed", 0.55, "G4/7 F4/5" }, { 96, "reed", 0.55, "G4/9 A4/3" },
    { 85, "low", 0.45, "G2/6 Eb2/6 C2/6 D2/6 G2/6 Eb2/6 Ab1/6 F2/6" },
    -- the first of them again, and the last note is held until there is nothing under it
    { 101, "reed", 0.65, "Eb5/7 D5/6 C5/6 Bb4/5 A4/9 -/3" },
    { 101, "pluck", 0.5, "-/1 G4/1 D4/1 -/3 -/1 D4/1 G4/1 -/3 -/1 C4/1 G4/1 -/3 -/1 Bb3/1 F4/1 -/3 -/1 C4/1 A4/1 -/3 -/6 G4/1 Bb4/1 D5/1 -/9 -/3 D5/1 C5/1 Bb4/1 G4/3 -/3 -/3 Bb4/3 A4/3 -/3" },
    { 101, "low", 0.45, "C2/6 Bb1/6 Ab1/6 G2/6 F2/6 G2/6 Eb2/12 C2/12" },
  },
}

---------------------------------------------------------------- the guardians

-- Fights go over a few chords again and again: each by its root, one bar long
local CHORD = { G = "G2 D3 A3 Bb3", Eb = "Eb2 Bb2 G3 D4", C = "C2 G2 Eb3 D4", F = "F2 C3 G3 A3", D = "D2 A2 F3 C4", Bb = "Bb1 F2 D3 A3", Ab = "Ab2 Eb3 G3 C4",
  A = "A2 Eb3 G3 C4", V = "D2 A2 C3 Gb3" } -- V: D with its Gb, that leads to G
local RUN = { -- eighths, up and down again
  G = "G2 D3 G3 A3 Bb3 A3 G3 D3", Eb = "Eb2 Bb2 Eb3 F3 G3 F3 Eb3 Bb2", C = "C2 G2 C3 D3 Eb3 D3 C3 G2", F = "F2 C3 F3 G3 A3 G3 F3 C3",
  D = "D2 A2 D3 F3 A3 F3 D3 A2", Bb = "Bb1 F2 Bb2 C3 D3 C3 Bb2 F2", Ab = "Ab1 Eb2 Ab2 Bb2 C3 Bb2 Ab2 Eb2",
  A = "A2 Eb3 G3 A3 C4 A3 G3 Eb3", V = "D2 A2 D3 Gb3 A3 Gb3 D3 A2" }
local STAB = { G = "G3", Eb = "Eb3", C = "C3", F = "F3", D = "D3", Bb = "Bb2", Ab = "Ab2", A = "A2", V = "D3" }
local function each(roots, f) local list = {} for root in roots:gmatch("%S+") do list[#list + 1] = f(root) end return list end
local function chords(loud, roots, into) for _, c in ipairs(each(roots, function(r) return { 1, CHORD[r], loud } end)) do into[#into + 1] = c end return into end
local function run(roots, how) return table.concat(each(roots, function(r) return ((how or RUN)[r]:gsub("%S+", "%0/0.5")) end), " ") end
local function stab(roots) return table.concat(each(roots, function(r) return ("%s/1.5 %s/1.5 %s/1"):format(STAB[r], STAB[r], STAB[r]) end), " ") end
local function times(n, text) return (text .. " "):rep(n) end

-- the same notes, so many half tones further up
local NAMES, STEP = { "C", "Db", "D", "Eb", "E", "F", "Gb", "G", "Ab", "A", "Bb", "B" }, {}
for i, name in ipairs(NAMES) do STEP[name] = i - 1 end
local function shift(text, by)
  return (text:gsub("(%ub?)(%d)", function(name, octave)
    local n = STEP[name] + 12 * octave + by
    return NAMES[n % 12 + 1] .. math.floor(n / 12)
  end))
end

-- Tock. He counted the days: the tick of the Hollow, uneven as it was (3 and 3 and 2), is now what drives it. The reed is he and the
-- string is you, and both have the same tune, he first and you a bar behind him (17), so that neither hears it. It is at home in G
-- minor, asks (ASKS) and comes to rest (RESTS). At 33 the strings drive it away, through C minor and F minor. At 49 the counting
-- stops, and what they come upon is home after all, but as it was before the waiting: G major, the same tune at half its pace, and
-- for once together. The third falls back (65), and the drum comes between them. From 73 on they fight, and play it as one.
do
  local ONE, TWO = "G Eb Bb F C G C V", "G Eb Bb F C Eb V G"
  local ASKS = "G4/1 Bb4/1 D5/2 D5/1 Eb5/1 D5/1 Bb4/1 D5/1 F5/1 A5/2 G5/1 F5/1 C5/2 G5/2 D5/2 D5/1 C5/1 Bb4/2 D5/1 Eb5/1 C5/2 D5/1 C5/1 A4/2 "
  local HEAD = "G4/1 Bb4/1 D5/2 D5/1 Eb5/1 D5/1 Bb4/1 D5/1 F5/1 A5/2 G5/1 A5/1 G5/2 G5/2 Eb5/2 "
  local RESTS = HEAD .. "F5/1 Eb5/1 D5/2 D5/1 C5/1 A4/1 Gb4/1 G4/4"
  local AWAY, OUT = "Bb Eb V G", "Ab Ab C Eb A A V V" -- the keys: 5 and 2 below; and what leads back
  local OLD, DOUBT, LAST = "Bb Bb G G Eb Eb F F Bb Bb G G Eb F Bb Bb", "Eb Eb C C A A V V", "G G Eb Eb V V G G" -- OLD: as if in Bb, 3 below
  local CLIMB = "Bb4/1.5 D5/1.5 F5/1 Eb5/1.5 G5/1.5 Bb5/1 A5/1.5 Gb5/1.5 D5/1 G5/2 D5/2"
  local BEAT, OFF = "G2/1.5 G2/1.5 D3/1", "-/0.5 A2/0.5 A2/0.5 -/0.5 A2/0.5 A2/0.5 -/0.5 D3/0.5"
  local ROOT = { Ab = 1, C = 5, Eb = -4, A = 2, V = -5 } -- the drums are tuned, and go along
  local function along(roots, text) return table.concat(each(roots, function(root) return shift(text, ROOT[root]) end), " ") end
  local list = {}
  local function harmony(loud, roots, by) for root in roots:gmatch("%S+") do list[#list + 1] = { 1, shift(CHORD[root], by or 0), loud } end end
  harmony(0.7, "G G Eb Eb C C V V") harmony(0.75, ONE) harmony(0.8, ONE .. " " .. TWO)
  harmony(0.9, AWAY, 5) harmony(0.9, AWAY, -2) harmony(0.95, OUT)
  harmony(1.05, OLD, -3) harmony(0.95, DOUBT) harmony(1.1, ONE .. " " .. TWO) harmony(0.6, LAST)
  Score.tock = {
    bpm = 132, bars = 96, late = 0.007, rise = 0.12, fall = 0.7, wet = 0.13, loud = 0.7,
    intro = { bars = 2, voices = {
      { 1, "wood", 0.9, "D3/1.6 A2/2.4 D3/1.6 A2/2.4" }, { 1, "swell", 0.9, "G2/8" }, { 1, "swell", 0.8, "-/2 D3/6" }, { 1, "swell", 0.8, "-/4 A3/4" }, { 2, "drum", 0.6, "-/3 G2/0.5 G2/0.5" },
    } },
    chords = list,
    voices = {
      { 1, "pick", 0.27, run("G G Eb Eb C C V V " .. ONE .. " " .. ONE .. " " .. TWO) }, { 33, "pick", 0.3, shift(run(AWAY), 5) .. " " .. shift(run(AWAY), -2) .. " " .. run(OUT) },
      { 49, "pick", 0.17, shift(run(OLD), -3) }, { 65, "pick", 0.22, run(DOUBT) }, { 73, "pick", 0.3, run(ONE .. " " .. TWO) }, { 89, "pick", 0.22, run(LAST) },
      { 1, "drum", 0.8, times(32, BEAT) }, { 33, "drum", 1, shift(times(4, BEAT), 5) .. shift(times(4, BEAT), -2) .. along("Ab Ab C Eb A A V", BEAT) .. " D2/0.5 D2/0.5 D2/0.5 D2/0.5 -/2" },
      { 1, "wood", 0.5, times(32, OFF) }, { 33, "wood", 0.7, shift(times(4, OFF), 5) .. shift(times(4, OFF), -2) .. along("Ab Ab C Eb A A V", OFF) .. " -/4" },
      { 5, "bow", 0.5, stab("C C V V " .. ONE) }, { 17, "bow", 0.45, stab(ONE .. " " .. TWO) }, { 33, "bow", 0.55, shift(stab(AWAY), 5) .. " " .. shift(stab(AWAY), -2) .. " " .. stab(OUT) }, { 73, "bow", 0.6, stab(ONE .. " " .. TWO) },
      -- he calls
      { 9, "reed", 1.3, ASKS },
      { 17, "reed", 1.2, ASKS .. RESTS },
      { 18, "pick", 0.52, ASKS .. HEAD .. "D5/2 A4/2 Bb4/4" }, -- you, behind him, and home in the same bar
      -- away
      { 33, "bow", 1.2, shift(CLIMB, -7) .. " " .. shift(CLIMB, -2) .. " Eb5/1.5 C5/1.5 G5/1 G5/3 Eb5/1 C5/1.5 Eb5/1.5 G5/1 Bb5/3 G5/1 A5/1.5 G5/1.5 Eb5/1 C5/2 Eb5/2 D5/1.5 Gb5/1.5 A5/1 A5/2 -/2" },
      -- as it was
      { 49, "reed", 1.05, shift("Bb4/2 D5/2 F5/4 G5/2 F5/2 D5/4 Eb5/2 G5/2 Bb5/4 A5/2 G5/2 F5/2 C5/2 Bb4/2 D5/2 F5/4 G5/2 Bb5/2 D6/4 Bb5/2 G5/2 G5/2 A5/2 Bb5/6 -/2", -3) },
      { 49, "pluck", 0.62, shift("Bb4/2 D5/2 F5/4 G5/2 F5/2 D5/4 Eb5/2 G5/2 Bb5/4 A5/2 G5/2 F5/2 C5/2 D4/2 F4/2 Bb4/4 Bb4/2 D5/2 Bb5/4 G5/2 D5/2 C5/4 D5/6 -/2", -3) },
      { 49, "drum", 0.35, times(8, "G2/0.5 G2/7.5") },
      -- the third falls, and one of them lets go
      { 65, "reed", 1.1, "Bb4/2 D5/2 G5/4 Eb5/2 D5/2 C5/4 C5/2 Eb5/2 A4/4 D5/2 C5/2 A4/2 Gb4/2" },
      { 65, "pluck", 0.5, "-/2 G4/2 -/2 Bb4/2 -/2 G4/2 -/2 Eb4/2 -/2 G4/2 -/2 Eb4/2 -/8" },
      { 65, "drum", 0.55, along("Eb Eb C C", "G2/1.5 G2/2.5") }, { 69, "drum", 0.75, along("A A V", BEAT) .. " D2/0.5 D2/0.5 D2/0.5 D2/0.5 D2/0.5 D2/0.5 A2/0.5 A2/0.5" },
      { 67, "wood", 0.4, along("C C A A V V", OFF) }, { 69, "bow", 0.5, stab("A A V V") },
      -- as one, and fighting
      { 73, "drum", 1, times(16, BEAT) }, { 73, "wood", 0.7, times(16, OFF) },
      { 73, "reed", 1.45, ASKS .. RESTS }, { 73, "pick", 0.55, ASKS .. RESTS },
      { 73, "bow", 0.75, "Bb4/4 G4/4 F4/4 A4/4 G4/4 Bb4/4 Eb5/4 Gb4/4 D5/4 Bb4/4 D5/4 C5/4 Eb5/4 Bb4/4 A4/4 Bb4/4" },
      { 89, "drum", 0.6, times(4, "G2/1.5 G2/6.5") }, { 89, "wood", 0.6, times(4, "D3/1.6 A2/6.4") },
      { 89, "pluck", 0.6, "G4/1 Bb4/1 D5/2 D5/1 C5/1 Bb4/2 G4/4 -/4 A4/2 Gb4/2 -/4 G4/4 -/4" },
    },
  }
end

-- Latch. A door that leads nowhere, and all the others tried since: seven to the bar, so that no two steps of it are alike, and
-- every eight bars a door opens into the next room on the circle of fifths, one flat further, or one back: Gm Cm Fm Cm Gm. Four
-- chords lead through it, each a fifth under the last (Bb Eb A D, in the key they lead to), and the first is at home on both sides.
-- So he goes a long way and is where he was. At 49 he stands before his own, which stays tied: the tune goes up to it and stops
-- on A. Then through all of them again, in two places at once.
do
  local LEGS = { G = "G2 D3 G3 Bb3 A3 G3 D3", Eb = "Eb2 Bb2 Eb3 G3 F3 Eb3 Bb2", C = "C2 G2 C3 Eb3 D3 C3 G2", F = "F2 C3 F3 A3 G3 F3 C3",
    Bb = "Bb2 F3 Bb3 D4 C4 Bb3 F3", A = "A2 Eb3 G3 C4 G3 Eb3 C3", V = "D2 A2 D3 Gb3 C4 A3 Gb3" }
  local STAY = "G G Eb Eb C C Eb F"
  local HERE = "G4/1 Bb4/1 D5/1.5 C5/1 Bb4/2.5 -/1 A4/1 Bb4/1.5 G4/3.5 "
  local TUNE = HERE .. "C5/1 Eb5/1 G5/1.5 F5/1 Eb5/1 D5/1.5 D5/1 C5/1 Bb4/1.5 A4/3.5"
  local BOTH = "G4/1 Bb4/1 D5/1.5 F5/1 D5/1 Bb4/1.5 D5/1 C5/1 G4/1.5 G4/1 Bb4/1 D5/1.5 "
  local FALL = " D5/1 Bb4/1 G4/1.5 C5/1 Eb5/1 C5/1.5 A4/2 Gb4/1.5" -- down through the door, to a half step under the next key
  local OVER, UNDER = "D5/1 F5/1 D5/1.5" .. FALL, "D4/1 F4/1 D5/1.5" .. FALL
  local BEAT, OFF = "G2/1 G2/1 D3/1.5", "-/0.5 A2/0.5 -/0.5 A2/0.5 -/0.5 A2/0.5 A2/0.5"
  local list, voices = {}, {}
  local function add(...) voices[#voices + 1] = { ... } end
  local function room(bar, roots, by, loud) -- one key: its chords, and what runs under them
    for root in roots:gmatch("%S+") do list[#list + 1] = { 1, shift(CHORD[root], by), loud } end
    add(bar, "pick", 0.25 * loud, shift(run(roots, LEGS), by))
  end
  local function through(bar, by, to, loud) room(bar, "G G Eb C", by, loud) room(bar + 4, "Bb Eb A V", to, loud) end
  room(1, STAY, 0, 0.8)
  through(9, 0, 5, 0.9) add(9, "bow", 1.25, HERE .. shift(UNDER, 5))
  through(17, 5, -2, 1) add(17, "reed", 1.4, shift(HERE, 5) .. shift(OVER, -2))
  through(25, -2, 5, 1) add(25, "bow", 1.4, shift(HERE, -2) .. shift(UNDER, 5))
  through(33, 5, 0, 1) add(33, "reed", 1.4, shift(HERE, 5) .. OVER)
  room(41, STAY, 0, 1) add(41, "bow", 1.4, TUNE)
  for _, c in ipairs({ "G2 D3 F3 Bb3", "Eb2 Bb2 G3 D4", "C2 G2 Eb3 Bb3", "D2 A2 G3 C4", "Bb1 F2 D3 A3", "F2 C3 F3 A3", "Eb2 Bb2 G3 D4", "D2 Bb2 F3 D4", "Eb2 Bb2 G3 D4", "C2 G2 Eb3 D4", "F2 C3 G3 C4", "D2 A2 G3 C4" }) do list[#list + 1] = { 2, c, 1 } end
  add(49, "reed", 0.95, "-/2 G4/1.5 Bb4/3.5 D5/5.5 C5/1.5 Bb4/5 G4/2 A4/7 D5/3.5 F5/3.5 C5/5 A4/2 Bb4/2 D5/1.5 G5/3.5 F5/3.5 D5/3.5 G4/1.5 Bb4/2 D5/3.5 Eb5/3.5 D5/3.5 C5/7 A4/5.5 -/1.5")
  add(49, "pluck", 0.4, times(2, "-/3.5 D4/1 G4/2.5 -/3.5 G4/1 Bb4/2.5 -/3.5 Eb4/1 G4/2.5 -/3.5 C4/1 G4/2.5 -/3.5 D4/1 F4/2.5 -/3.5 C4/1 F4/2.5"))
  add(49, "wood", 0.6, times(12, "D3/1.5 A2/5.5"))
  add(65, "drum", 0.4, times(4, "G2/1 G2/6")) add(69, "drum", 0.6, times(4, "G2/1 G2/2.5"))
  for i, k in ipairs({ { 0, 5 }, { 5, -2 }, { -2, 5 }, { 5, 0 } }) do
    local bar, by, to = 65 + 8 * i, k[1], k[2]
    through(bar, by, to, 1.1)
    add(bar, "bow", 1.2, shift(BOTH, by) .. shift(OVER, to))
    add(bar + 1, "pick", 0.42, shift("G4/1 Bb4/1 D5/1.5 F5/1 D5/1 Bb4/1.5 G4/1 Bb4/1 D5/1.5", by)) -- where he was a moment ago
    if i > 2 then add(bar, "reed", 1.1, shift("D5/7 D5/3.5 Eb5/3.5 ", by) .. shift("D5/7 C5/7", to)) end
  end
  room(105, "G G Eb Eb C C F F", 0, 0.7)
  add(105, "pluck", 0.65, "G4/1 Bb4/1 D5/1.5 C5/1 Bb4/2.5 -/1 A4/1 Bb4/1.5 G4/3.5 -/7 A4/7")
  add(1, "drum", 0.75, times(48, BEAT)) add(73, "drum", 0.95, times(32, BEAT)) add(105, "drum", 0.55, times(4, "G2/1 G2/6"))
  add(5, "wood", 0.5, times(44, OFF)) add(73, "wood", 0.65, times(32, OFF)) add(105, "wood", 0.55, times(4, "D3/1.5 A2/5.5"))
  Score.latch = {
    bpm = 138, meter = 3.5, bars = 112, late = 0.006, rise = 0.12, fall = 0.6, wet = 0.13, loud = 0.72,
    intro = { bars = 2, voices = { { 1, "wood", 0.7, "A2/0.5 A2/0.5 -/2.5 A2/0.5 A2/0.5 A2/0.5 A2/0.5 D3/1.5" }, { 1, "swell", 0.9, "G2/7" }, { 1, "swell", 0.8, "-/3 D3/4" } } },
    chords = list, voices = voices,
  }
end

-- Rime. She hangs upside down, and so does the tune: G Bb D C Bb, that went up, comes down (THEME: D Bb G, A Bb). It turns like
-- something in the snow, up and down again in every bar. It is a way out and back. At 9 the tune is at home, and comes to rest on G.
-- At 25 it leaves: its head climbs through C minor and F minor, a fifth further each time. At 37 it should be B flat minor, and D
-- flat major opens instead, as far from home as there is: the wings are still, and the tune is heard the right way up, slowly, as if
-- somebody had come to wake her. Ab belongs there and leads back to G as well (53). Nobody has come, but from 57 on the tune is at
-- home again and not alone. One violin has it, high over strings that only tremble (SNOW).
do
  local WINGS = { G = "G2 D3 G3 A3 Bb3 D4 Bb3 A3 G3 D3 Bb2 D3", Eb = "Eb2 Bb2 Eb3 F3 G3 Bb3 G3 F3 Eb3 Bb2 G2 Bb2", C = "C2 G2 C3 D3 Eb3 G3 Eb3 D3 C3 G2 Eb2 G2",
    Ab = "Ab1 Eb2 Ab2 Bb2 C3 Eb3 C3 Bb2 Ab2 Eb2 C2 Eb2", D = "D2 A2 D3 F3 A3 C4 A3 F3 D3 A2 F2 A2", F = "F2 C3 F3 G3 A3 C4 A3 G3 F3 C3 A2 C3", Bb = "Bb1 F2 Bb2 C3 D3 F3 D3 C3 Bb2 F2 D2 F2",
    A = "A2 Eb3 G3 A3 C4 Eb4 C4 A3 G3 Eb3 C3 Eb3", V = "D2 A2 D3 Gb3 A3 C4 A3 Gb3 D3 A2 Gb2 A2" }
  local SNOW = { G = "D4", Eb = "D4", C = "Eb4", Ab = "Eb4", D = "C4", F = "C4", Bb = "D4", A = "Eb4", V = "D4" }
  local SNOW2 = { G = "Bb3", Eb = "G3", C = "G3", Ab = "C4", D = "A3", F = "A3", Bb = "F3", A = "C4", V = "A3" }
  local HIGH = { G = "Bb4", Eb = "Bb4", C = "D5", Ab = "C5", D = "F4", F = "G4", Bb = "F4", A = "C5", V = "Gb4" }
  local HIGH2 = { G = "G4", Eb = "G4", C = "G4", Ab = "G4", D = "A4", F = "A4", Bb = "Bb4", A = "G4", V = "A4" }
  local function tremble(roots, how) return table.concat(each(roots, function(r) return how[r] .. "/6" end), " ") end
  local HOME = "G Eb C F Bb Eb A V G Eb C F Bb C V G"
  local THEME = "D6/3 Bb5/1 G5/1 A5/1 Bb5/6 Eb6/3 C6/1 G5/1 Bb5/1 C6/6 D6/3 F6/2 D6/1 G6/3 F6/1 D6/2 C6/3 Bb5/1 A5/2 D6/2 C6/1 A5/3 " -- it asks
  local REST = "Eb6/3 F6/1 G6/2 A6/3 G6/1 F6/2 D6/4 C6/1 Bb5/1 Eb6/3 D6/1 C6/2 D6/1 C6/1 A5/2 Gb5/2 G5/6"                              -- and is home
  local START, AWAY = "G G Eb Eb C C V V", { { 25, 5, "Bb Eb V G" }, { 29, -2, "Bb Eb V G" }, { 33, 3, "Bb Eb V V" } }
  local THAW, FAR, BACK, LAST = "Bb Bb Eb Eb Bb Bb F F Eb F G G C F Bb Bb", 3, "Ab Ab A V", "G Eb V G" -- the thaw as if in Bb, so far up
  local STEP = "D5/1.5 Bb4/1.5 F5/3 G5/1.5 F5/1.5 D5/3 C5/1.5 D5/1.5 Gb5/3 "
  local list = {}
  local function harmony(loud, roots, by) for root in roots:gmatch("%S+") do list[#list + 1] = { 1, shift(CHORD[root], by or 0), loud } end end
  local BEAT, OFF = "G2/2 G2/1 D3/2 G2/1", "-/1 A2/1 A2/1 -/1 A2/1 D3/1"
  harmony(0.8, START) harmony(0.9, HOME)
  for _, a in ipairs(AWAY) do harmony(0.95, a[3], a[2]) end
  harmony(1.1, THAW, FAR) harmony(1, BACK) harmony(1.1, HOME) harmony(0.6, LAST)
  Score.rime = {
    bpm = 162, meter = 6, bars = 76, late = 0.007, rise = 0.2, fall = 0.9, wet = 0.24, loud = 0.58,
    intro = { bars = 2, voices = { { 1, "swell", 0.7, "G2/12" }, { 1, "swell", 0.6, "-/2 D4/10" }, { 1, "swell", 0.5, "-/5 A4/7" }, { 1, "tremolo", 0.35, tremble("G G", SNOW) }, { 1, "tremolo", 0.35, tremble("G G", SNOW2) }, { 2, "tremolo", 0.26, tremble("G", HIGH) }, { 2, "tremolo", 0.26, tremble("G", HIGH2) } } },
    chords = list,
    voices = {
      { 1, "tremolo", 0.44, tremble(START, SNOW) }, { 1, "tremolo", 0.44, tremble(START, SNOW2) },
      { 1, "tremolo", 0.31, tremble(START, HIGH) }, { 1, "tremolo", 0.31, tremble(START, HIGH2) },
      { 9, "tremolo", 0.40, tremble(HOME, SNOW) }, { 9, "tremolo", 0.40, tremble(HOME, SNOW2) },
      { 37, "tremolo", 0.44, shift(tremble(THAW, SNOW), FAR) }, { 37, "tremolo", 0.44, shift(tremble(THAW, SNOW2), FAR) },
      { 37, "tremolo", 0.24, shift(tremble(THAW, HIGH), FAR) }, { 37, "tremolo", 0.24, shift(tremble(THAW, HIGH2), FAR) },
      { 53, "tremolo", 0.50, tremble(BACK, SNOW) }, { 53, "tremolo", 0.50, tremble(BACK, SNOW2) },
      { 73, "tremolo", 0.40, tremble(LAST, SNOW) }, { 73, "tremolo", 0.40, tremble(LAST, SNOW2) },
      { 9, "pick", 0.23, run(HOME, WINGS) }, { 57, "pick", 0.27, run(HOME, WINGS) }, { 73, "pick", 0.13, run(LAST, WINGS) },
      { 3, "drum", 0.45, times(6, BEAT) }, { 9, "drum", 0.7, times(16, BEAT) }, { 53, "drum", 0.5, times(4, "G2/2 G2/4") }, { 57, "drum", 0.95, times(16, BEAT) }, { 73, "drum", 0.5, "G2/2 G2/10" },
      { 9, "wood", 0.4, times(16, OFF) }, { 57, "wood", 0.55, times(16, OFF) },
      -- alone, over the snow
      { 1, "violin", 0.72, "D6/8 Bb5/1 G5/2 A5/1 Bb5/9 G5/3 C6/3 D6/3 Eb6/4 D6/1 C6/1 A5/6 Gb5/3 A5/3" },
      -- home
      { 9, "violin", 0.92, THEME .. "D6/3 Bb5/1 G5/1 A5/1 Bb5/6 " .. REST },
      { 17, "second", 0.6, "Bb4/6 G4/6 G4/6 A4/6 F4/6 G4/6 Gb4/6 G4/6" },
      -- far from home, and the right way up
      { 37, "violin", 0.95, shift("Bb4/3 D5/3 F5/6 Eb5/3 D5/3 Bb4/6 D5/3 F5/3 Bb5/6 A5/5 G5/1 F5/6 G5/3 Bb5/3 C6/3 A5/3 D6/6 Bb5/6 Eb6/3 D6/1 C6/2 C6/3 A5/3 Bb5/9 -/3", FAR) },
      { 37, "pluck", 0.45, shift("-/9 D4/1 F4/2 -/9 G4/1 Bb4/2 -/9 F4/1 Bb4/2 -/9 F4/1 C5/2 -/9 F4/1 A4/2 -/9 D4/1 G4/2 -/9 A4/1 C5/2 -/9 F4/1 D4/2", FAR) },
      -- the way back
      { 53, "violin", 0.9, "C6/3 Eb6/3 C6/3 G5/3 A5/3 C6/3 Gb5/3 A5/3" },
      -- home again, and the other way up with it
      { 57, "violin", 1.05, THEME .. "G6/3 D6/1 Bb5/1 A5/1 Bb5/3 G6/3 " .. REST },
      { 57, "second", 0.8, "G4/3 Bb4/3 D5/3 C5/1 Bb4/2 G4/3 C5/3 C5/3 A4/3 F4/3 Bb4/3 Bb4/3 G4/3 Eb4/3 G4/3 Gb4/3 A4/3 G4/3 Bb4/3 D5/3 Bb4/3 C5/3 Eb5/3 C5/3 F5/3 F5/3 D5/3 C5/3 Eb5/3 D5/3 C5/3 Bb4/6" },
      -- and alone again
      { 73, "violin", 0.75, "D6/3 Bb5/1 G5/1 A5/1 Bb5/6 A5/3 Gb5/3 G5/6" },
    },
  }
  for _, a in ipairs(AWAY) do
    local v, last = Score.rime.voices, a[1] == 33 and "D5/3 C5/3" or "G5/6"
    v[#v + 1] = { a[1], "pick", 0.24, shift(run(a[3], WINGS), a[2]) }
    v[#v + 1] = { a[1], "drum", 0.95, shift(times(4, "G2/1.5 G2/1.5 D3/2 D3/1"), a[2]) } -- they are tuned, and go along
    v[#v + 1] = { a[1], "wood", 0.4, shift(times(4, OFF), a[2]) }
    v[#v + 1] = { a[1], "violin", 0.9, shift(STEP .. last, a[1] == 25 and a[2] or a[2] + 12) }
    v[#v + 1] = { a[1], "second", 1.1, shift(STEP .. last, a[1] == 25 and a[2] - 12 or a[2]) }
  end
end

local STEPS = { C = 0, D = 2, E = 4, F = 5, G = 7, A = 9, B = 11 }
function Score.pitch(note) -- in Hz: "Bb3"
  local letter, flat, octave = note:match("^([A-G])(b?)(%d)$")
  assert(letter, "no such note: " .. note)
  return 440 * 2 ^ ((STEPS[letter] - (flat == "b" and 1 or 0) + 12 * (octave + 1) - 69) / 12)
end
-- a line of a voice as { { beat from its start, beats, pitch } }, and how many beats it takes
function Score.line(text)
  local list, at = {}, 0
  for word in text:gmatch("%S+") do
    local note, beats = word:match("^(.-)/([%d.]+)$")
    assert(note, "not a note: " .. word)
    beats = tonumber(beats)
    if note ~= "-" then list[#list + 1] = { at, beats, Score.pitch(note) } end
    at = at + beats
  end
  return list, at
end

---------------------------------------------------------------- the instruments
local function buffer(n) return ffi.new("double[?]", n) end
local seed = 1
local function random() seed = (seed * 16807) % 2147483647 return seed / 2147483647 end -- its own, so that a piece always comes out the same

-- one wave of the pad, its overtones falling off softly
local WAVE = 2048
local wave = buffer(WAVE + 1)
for i = 0, WAVE do for k, a in ipairs({ 1, 0.42, 0.2, 0.1, 0.05, 0.025 }) do wave[i] = wave[i] + a * sin(TAU * k * i / WAVE) end end

-- Each writes a note into out (its left and right, n long, going round at the end): from sample at, for some seconds
local function put(out, i, v, side)
  if out.once and i >= out.n then return end
  i = i % out.n
  out.l[i] = out.l[i] + v * (1 - side) out.r[i] = out.r[i] + v * (1 + side) end

local play = {}
-- the lowest string, soft and round, under the chords
function play.low(out, at, _, f, loud)
  for k = 1, 9 do
    local fk = f * k * (1 + 0.00012 * k * k)
    local a, life = loud * 0.42 * sin(math.pi * k * 0.23) / k * 0.55 ^ (k - 1), 2.2 / (1 + 0.55 * (k - 1))
    local w, fall = 2 * math.cos(TAU * fk / RATE), exp(-1 / (life * RATE))
    local y1, y2 = -sin(TAU * fk / RATE), -sin(2 * TAU * fk / RATE)
    for i = 0, floor(min(life * 6, 9) * RATE) do
      local y = w * y1 - y2
      y2, y1 = y1, y
      a = a * fall
      put(out, at + i, y * a * min(1, i / 180), 0)
    end
  end
end
-- a string of gut, plucked with a fingertip: the pluck runs up and down it and loses its highs at every turn. It swings two ways
-- at once, not quite in tune with each other, and shakes the wooden body it is strung on
local BODY = { { 118, 0.05, 0.5 }, { 217, 0.045, 0.8 }, { 405, 0.03, 0.7 }, { 730, 0.018, 0.5 }, { 1180, 0.011, 0.45 }, { 2350, 0.006, 0.35 } } -- Hz, how long it rings, how much
function play.pluck(out, at, _, f, loud, ring)
  local n, side, swell = floor((ring or 8) * RATE), (random() - 0.5) * 0.5, ring and 400 or 1100
  local y = buffer(n)
  for way = 1, 2 do
    local pitch = f * 2 ^ ((way == 1 and -1.1 or 1.1) / 1200)
    local dull = 0.2 -- how much of its highs each turn takes
    local turn, w = RATE / pitch, TAU * pitch / RATE
    local rest = turn - math.atan2(dull * sin(w), 1 - dull + dull * math.cos(w)) / w
    local len = floor(rest - 0.3)
    local part = rest - len -- what is left of a sample: an all-pass, so that it is in tune
    local c = (1 - part) / (1 + part)
    local keep = 10 ^ (-3 / (pitch * (way == 1 and 10 or 6) * (330 / f) ^ 0.5))
    local line, comb = buffer(len), floor(len * 0.27) -- comb: where along it the finger is
    local soft, a, b = 1 - exp(-TAU * (450 + 700 * loud) / RATE), 0, 0
    for i = 0, len - 1 do
      a = a + ((i < 14 and 1 or 0) + 0.03 * (random() * 2 - 1) - a) * soft
      b = b + (a - b) * soft
      line[i] = line[i] + b
      if i + comb < len then line[i + comb] = line[i + comb] - b end
    end
    local mean = 0
    for i = 0, len - 1 do mean = mean + line[i] / len end
    for i = 0, len - 1 do line[i] = line[i] - mean end
    local p, last, x1, y1 = 0, 0, 0, 0
    for i = 0, n - 1 do
      local v = line[p]
      y[i] = y[i] + v * (way == 1 and 0.55 or 0.45)
      local x = ((1 - dull) * v + dull * last) * keep
      last = v
      y1 = c * (x - y1) + x1
      x1 = x
      line[p] = y1
      p = p + 1
      if p == len then p = 0 end
    end
  end
  local r = {}
  for k, m in ipairs(BODY) do local q = exp(-1 / (m[2] * RATE)) r[k] = { 2 * q * math.cos(TAU * m[1] / RATE), -q * q, m[3] * (1 - q) * 2 * sin(TAU * m[1] / RATE), 0, 0 } end
  for i = 0, n - 1 do
    local v = y[i] * 0.45
    for k = 1, 6 do
      local m = r[k]
      local z = m[1] * m[4] + m[2] * m[5] + y[i] * m[3]
      m[5], m[4] = m[4], z
      v = v + z
    end
    put(out, at + i, v * loud * 2.1 * (i < swell and 0.5 - 0.5 * math.cos(math.pi * i / swell) or min(1, (n - i) / 8000)), side)
  end
end
-- the same with a hand on it, for what is quick
function play.pick(out, at, length, f, loud) play.pluck(out, at, length, f, loud, length + 0.45) end
-- a skin over a hollow log
function play.drum(out, at, _, f, loud)
  local phase = 0
  for i = 0, floor(0.7 * RATE) do
    local t = i / RATE
    phase = phase + f * (0.8 + 0.9 * exp(-t * 38)) / RATE
    put(out, at + i, loud * 0.36 * min(1, i / 90) * (sin(TAU * phase) * exp(-t * 9) + 0.4 * sin(TAU * 2.3 * phase) * exp(-t * 24)), 0)
  end
end
function play.wood(out, at, _, f, loud)
  local side = f > 130 and -0.35 or 0.35
  for i = 0, floor(0.4 * RATE) do
    local t = i / RATE
    put(out, at + i, loud * 0.26 * min(1, i / 60) * (sin(TAU * f * 2 * t) * exp(-t * 26) + 0.35 * sin(TAU * f * 5.4 * t) * exp(-t * 60)), side)
  end
end
-- a wide old reed, blown softly: dark when it begins, opening as the breath grows. No noise in it: that is heard as static
local REED = { 1, 0.55, 0.62, 0.34, 0.3, 0.17, 0.13, 0.08, 0.05, 0.03 }
function play.reed(out, at, length, f, loud)
  local phase, drift = random(), random() * TAU
  local n = floor((length + 0.35) * RATE)
  for i = 0, n do
    local t = i / RATE
    local a = min(1, t / 0.2) * min(1, (n - i) / (0.45 * RATE))
    a = a * a * (3 - 2 * a) * (0.75 + 0.25 * sin(math.pi * min(1, t / length)))
    local shake = min(1, max(0, t - 0.35) / 1.1) * sin(TAU * 4.7 * t + 0.6 * sin(t * 1.3 + drift))
    phase = phase + f * 2 ^ ((-35 * exp(-t * 14) + 9 * shake + 3 * sin(t * 0.9 + drift)) / 1200) / RATE -- it slides up into the note
    local open, y, m = a * (0.82 + 0.1 * shake), 0, 1
    for k = 1, 10 do y = y + REED[k] * m * sin(TAU * k * phase) m = m * open end
    put(out, at + i, loud * 0.12 * a * y, 0.12)
  end
end
-- many bowed strings far off, two of them on each side
local function pad(out, at, length, f, loud, rise, fall)
  fall = fall or 2.6
  rise = rise or 1.7
  local n = floor((length + fall) * RATE)
  loud = loud * 0.017 * min(1.2, (f / 220) ^ 0.3)
  for v = 1, 4 do
    local side = ({ -0.8, 0.8, -0.35, 0.35 })[v]
    local step = f * 2 ^ (({ -4, 4, 1.5, -1.5 })[v] / 1200) / RATE * WAVE
    local x, drift = random() * WAVE, random() * TAU
    for i = 0, n do
      local a = min(1, i / (rise * RATE), (n - i) / (fall * RATE))
      local j = floor(x)
      put(out, at + i, loud * sin(a * math.pi / 2) * (0.85 + 0.15 * sin(i / RATE * 0.9 + drift)) * (wave[j] + (wave[j + 1] - wave[j]) * (x - j)), side)
      x = x + step
      if x >= WAVE then x = x - WAVE end
    end
  end
end

function play.swell(out, at, length, f, loud) pad(out, at, length, f, loud, length * 0.8) end

-- the same strings, close by and with short bows
function play.bow(out, at, length, f, loud)
  local n = floor((min(length, 5) + 0.12) * RATE)
  for v = 1, 3 do
    local x, step = random() * WAVE, f * 2 ^ ((v - 2) * 5 / 1200) / RATE * WAVE
    for i = 0, n do
      local t, j = i / RATE, floor(x)
      put(out, at + i, loud * 0.085 * min(1, i / 1300, (n - i) / 5000) * (0.45 + 0.55 * exp(-t * 3)) * (wave[j] + (wave[j + 1] - wave[j]) * (x - j)), (v - 2) * 0.5)
      x = x + step
      if x >= WAVE then x = x - WAVE end
    end
  end
end

-- real violins, in a big hall: recordings of single notes (tools/soundGen/violin), the nearest one bent to the note that is wanted.
-- They are heard as much by what comes back from the walls as by themselves. from: the note before, if this one is slurred to it
local WALLS = { { 0.019, 0.30, -0.7 }, { 0.027, 0.26, 0.8 }, { 0.038, 0.22, 0.5 }, { 0.053, 0.18, -0.6 }, { 0.071, 0.14, 0.7 }, { 0.089, 0.11, -0.8 } }
local LATER = floor(0.045 * RATE) -- before the hall itself answers
local taken = {}
local function recordings(kind, notes)
  if taken[kind] then return taken[kind] end
  taken[kind] = {}
  for note in notes:gmatch("%S+") do
    local file = assert(io.open(("tools/soundGen/violin/%s_%s.wav"):format(kind, note), "rb"))
    local data = file:read("*a"):sub(45) -- after the header
    file:close()
    taken[kind][#taken[kind] + 1] = { pitch = Score.pitch(note), n = floor(#data / 2), data = data, pcm = ffi.cast("const int16_t*", data) }
  end
  return taken[kind]
end
-- how: kind and notes of the recordings, loud, side, rise (of a new bow), soft (0 to 1: how much of the brightness the mute takes), far
local function violin(how)
  return function(out, at, length, f, loud, _, from)
    local best
    for _, s in ipairs(recordings(how.kind, how.notes)) do if not best or math.abs(math.log(s.pitch / f)) < math.abs(math.log(best.pitch / f)) then best = s end end
    if not out.sendL then out.sendL, out.sendR = buffer(out.n), buffer(out.n) end
    local fall = length > 1 and 0.28 or 0.14
    local n, step = floor((length + fall * 0.6) * RATE), f / best.pitch
    local rise = from and 0.07 or min(how.rise, length * 0.5)
    local pos = 1 + random() * max(0, best.n - 4 - n * step) -- never the same stretch of the bow twice
    local pcm, low, last = best.pcm, 0, best.n - 3
    local function hear(i, v, side)
      if out.once and i >= out.n then return end
      i = i % out.n
      out.sendL[i], out.sendR[i] = out.sendL[i] + v * (1 - side), out.sendR[i] + v * (1 + side)
    end
    for i = 0, n do
      local t = i / RATE
      if pos >= last then break end
      local k = floor(pos)
      local u, a, b, c, d = pos - k, pcm[k - 1], pcm[k], pcm[k + 1], pcm[k + 2]
      local y = b + 0.5 * u * (c - a + u * (2 * a - 5 * b + 4 * c - d + u * (3 * (b - c) + d - a)))
      pos = pos + step
      low = low + (y - low) * 0.32
      y = (y + (low - y) * how.soft) / 32768
      local e = min(1, t / rise) * min(1, (n - i) / (fall * RATE))
      e = e * e * (3 - 2 * e) * (0.72 + 0.28 * sin(math.pi * min(1, t / length)) ^ 0.7)
      local v = loud * how.loud * e * y
      put(out, at + i, v * (1 - how.far), how.side)
      for w = 1, 6 do put(out, at + i + floor(WALLS[w][1] * RATE), v * WALLS[w][2], WALLS[w][3]) end
      hear(at + i + LATER, v * how.far, how.side)
    end
  end
end
local SOLO = "A3 C4 E4 G4 A4 C5 E5 G5 A5 C6 E6 G6 A6"
play.violin = violin({ kind = "solo", notes = SOLO, loud = 1.65, side = -0.1, rise = 0.3, soft = 0.45, far = 0.4 })
play.second = violin({ kind = "solo", notes = SOLO, loud = 1.1, side = 0.3, rise = 0.25, soft = 0.7, far = 0.5 })
play.tremolo = violin({ kind = "trem", notes = "A3 B3 D4 Gb4 A4 C5 E5", loud = 0.62, side = 0.05, rise = 0.5, soft = 0.8, far = 0.6 })

-- the inside of a hollow tree: eight echoes that feed each other. The end runs on under the start, as it is gone through twice
local ECHO = { 1931, 2213, 2521, 2843, 3187, 3571, 3989, 4409 }
local function hollow(dry, wet)
  local lines, damp, pos, keep = {}, buffer(8), ffi.new("int[8]"), buffer(8)
  for k, d in ipairs(ECHO) do lines[k - 1] = buffer(d) keep[k - 1] = 10 ^ (-3 * d / RATE / 4.2) end
  local l, r, tap = buffer(dry.n), buffer(dry.n), buffer(8)
  local send = dry.sendL ~= nil -- what only the room hears
  for i = dry.once and 0 or -10 * RATE, dry.n - 1 do
    local j, sum = i % dry.n, 0
    for k = 0, 7 do
      damp[k] = damp[k] + (lines[k][pos[k]] - damp[k]) * 0.34
      tap[k] = damp[k] * keep[k]
      sum = sum + tap[k]
    end
    for k = 0, 7 do
      lines[k][pos[k]] = tap[k] - sum / 4 + (k % 2 == 0 and dry.l[j] or dry.r[j]) + (send and (k % 2 == 0 and dry.sendL[j] or dry.sendR[j]) or 0)
      pos[k] = (pos[k] + 1) % ECHO[k + 1]
    end
    if i >= 0 then
      l[i] = dry.l[i] + wet * (tap[0] + tap[2] - tap[4] + tap[6])
      r[i] = dry.r[i] + wet * (tap[1] + tap[3] - tap[5] + tap[7])
    end
  end
  return l, r
end

-- A piece, as its left and right side, and how many samples long. Its end leads into its start. opening: the first time through,
-- out of the silence and with its intro; its end leads into the start of the other
function Score.render(name, opening)
  local piece = Score[name]
  local beat, meter = 60 / piece.bpm, piece.meter or 4
  local before = opening and floor(piece.intro.bars * meter * beat * RATE) or 0 -- in samples, so that both times are the same to the sample
  seed = 7
  local n = before + floor(piece.bars * meter * beat * RATE)
  local out = { l = buffer(n), r = buffer(n), n = n, once = opening }
  local bar = 0
  for _, c in ipairs(piece.chords) do
    for note in c[2]:gmatch("%S+") do pad(out, before + floor(bar * meter * beat * RATE), c[1] * meter * beat, Score.pitch(note), c[3], piece.rise, piece.fall) end
    bar = bar + c[1]
  end
  local function voices(list, from)
    for _, v in ipairs(list) do
      local last
      for _, note in ipairs((Score.line(v[4]))) do
        local before = last and math.abs(last[1] + last[2] - note[1]) < 1e-6 and last[3] or nil
        last = note
        local late = random() * (piece.late or 0.03) -- nobody plays like a clock
        play[v[2]](out, from + floor((((v[1] - 1) * meter + note[1]) * beat + late) * RATE), note[2] * beat, note[3], v[3] * (0.85 + 0.15 * random()), nil, before)
      end
    end
  end
  voices(piece.voices, before)
  if opening then voices(piece.intro.voices, 0) end -- last, so that chance does the same to the rest both times
  local l, r = hollow(out, piece.wet or 0.2)
  if piece.loud then for i = 0, n - 1 do l[i], r[i] = l[i] * piece.loud, r[i] * piece.loud end end
  return l, r, n
end

return Score

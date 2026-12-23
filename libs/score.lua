-- The score: the music of each level, written out as notes and played by a few instruments made in code. Nothing is loaded from disk.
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
local CHORD = { G = "G2 D3 A3 Bb3", Eb = "Eb2 Bb2 G3 D4", C = "C2 G2 Eb3 D4", F = "F2 C3 G3 A3", D = "D2 A2 F3 C4", Bb = "Bb1 F2 D3 A3", Ab = "Ab2 Eb3 G3 C4" }
local RUN = { -- eighths, up and down again
  G = "G2 D3 G3 A3 Bb3 A3 G3 D3", Eb = "Eb2 Bb2 Eb3 F3 G3 F3 Eb3 Bb2", C = "C2 G2 C3 D3 Eb3 D3 C3 G2", F = "F2 C3 F3 G3 A3 G3 F3 C3",
  D = "D2 A2 D3 F3 A3 F3 D3 A2", Bb = "Bb1 F2 Bb2 C3 D3 C3 Bb2 F2", Ab = "Ab1 Eb2 Ab2 Bb2 C3 Bb2 Ab2 Eb2" }
local STAB = { G = "G3", Eb = "Eb3", C = "C3", F = "F3", D = "D3", Bb = "Bb2", Ab = "Ab2" }
local function each(roots, f) local list = {} for root in roots:gmatch("%S+") do list[#list + 1] = f(root) end return list end
local function chords(loud, roots, into) for _, c in ipairs(each(roots, function(r) return { 1, CHORD[r], loud } end)) do into[#into + 1] = c end return into end
local function run(roots) return table.concat(each(roots, function(r) return (RUN[r]:gsub("%S+", "%0/0.5")) end), " ") end
local function stab(roots) return table.concat(each(roots, function(r) return ("%s/1.5 %s/1.5 %s/1"):format(STAB[r], STAB[r], STAB[r]) end), " ") end
local function times(n, text) return (text .. " "):rep(n) end

-- Tock. He counted the days: the tick of the Hollow, uneven as it was (3 and 3 and 2), is now what drives it. The reed is he and the
-- string is you, and both have the same tune, he first and you a bar behind him (17), so that neither hears it. At 49 the
-- counting stops, and for a while they play it together: it is the hope of the Hollow. Then the drum comes back between them.
do
  local A, B = "G G Eb Eb C C F D", "G Eb C F G Eb C D G Eb Bb F C Eb F D"
  local C, D = "Ab Ab G G Ab Ab C D Ab Ab G G Eb F D D", "Bb Bb F F Eb Eb Bb Bb Eb Eb F F Bb Bb G G Eb Eb C C F F D D"
  local E, F = "G G Eb Eb Bb Bb F D C C Eb Eb F F D D", "Eb Eb C C F F D D"
  local BEAT, OFF = "G2/1.5 G2/1.5 D3/1", "-/0.5 A2/0.5 A2/0.5 -/0.5 A2/0.5 A2/0.5 -/0.5 D3/0.5"
  Score.tock = {
    bpm = 132, bars = 96, late = 0.007, rise = 0.12, fall = 0.7, wet = 0.13, loud = 0.82,
    intro = { bars = 2, voices = {
      { 1, "wood", 0.9, "D3/1.6 A2/2.4 D3/1.6 A2/2.4" }, { 1, "swell", 0.9, "G2/8" }, { 1, "swell", 0.8, "-/2 D3/6" }, { 1, "swell", 0.8, "-/4 A3/4" }, { 2, "drum", 0.6, "-/3 G2/0.5 G2/0.5" },
    } },
    chords = chords(0.6, F, chords(1.1, E, chords(1, D, chords(0.9, C, chords(0.8, B, chords(0.7, A .. " " .. A, {})))))),
    voices = {
      { 1, "pick", 0.27, run(A .. " " .. A .. " " .. B .. " " .. C) }, { 49, "pick", 0.2, run(D) }, { 73, "pick", 0.32, run(E) }, { 89, "pick", 0.24, run(F) },
      { 1, "drum", 0.8, times(32, BEAT) }, { 33, "drum", 1, times(15, BEAT) .. "G2/0.5 G2/0.5 G2/0.5 G2/0.5 -/2" },
      { 1, "wood", 0.5, times(32, OFF) }, { 33, "wood", 0.7, times(15, OFF) .. "-/4" },
      { 5, "bow", 0.5, stab("C C F D G G Eb Eb C C F D") }, { 17, "bow", 0.45, stab(B) }, { 33, "bow", 0.6, stab(C) }, { 73, "bow", 0.65, stab(E) },
      -- he calls
      { 9, "reed", 1.3, "G4/1 Bb4/1 D5/2 C5/1 Bb4/3 -/1 A4/1 Bb4/1 G4/1 -/4 G4/1 Bb4/1 D5/1 Eb5/1 D5/2 C5/2 C5/1 A4/3 -/4" },
      { 17, "reed", 1.15, "G4/1 Bb4/1 D5/2 D5/1 Bb4/1 G4/2 Eb5/2 D5/2 C5/1 A4/3 D5/1 F5/1 D5/2 G5/3 F5/1 Eb5/1 D5/1 C5/2 A4/4 G4/1 Bb4/1 D5/2 F5/1 D5/1 Bb4/2 D5/1 C5/1 A4/2 C5/1 A4/1 F4/2 G4/1 Bb4/1 Eb5/2 D5/1 Bb4/1 G4/2 A4/1 C5/1 F5/2 D5/2 C5/1 A4/1" },
      { 18, "pick", 0.52, "G4/1 Bb4/1 D5/2 D5/1 Bb4/1 G4/2 Eb5/2 D5/2 C5/1 A4/3 D5/1 F5/1 D5/2 G5/3 F5/1 Eb5/1 D5/1 C5/2 A4/4 G4/1 Bb4/1 D5/2 F5/1 D5/1 Bb4/2 D5/1 C5/1 A4/2 C5/1 A4/1 F4/2 G4/1 Bb4/1 Eb5/2 D5/1 Bb4/1 G4/2 A4/1 C5/1 F5/2" },
      -- the two of them, against each other
      { 33, "bow", 1.2, "C5/1.5 Eb5/1.5 G5/1 G5/1.5 Eb5/1.5 C5/1 D5/1.5 Bb4/1.5 A4/1 G4/4 C5/1.5 Eb5/1.5 G5/1 Eb5/1.5 F5/1.5 G5/1 Eb5/1.5 D5/1.5 C5/1 A4/4 C5/1.5 Eb5/1.5 G5/1 G5/1.5 Eb5/1.5 C5/1 D5/1.5 F5/1.5 D5/1 Bb4/4 G4/1.5 Bb4/1.5 D5/1 C5/1.5 A4/1.5 C5/1 D5/4 -/4" },
      -- and together
      { 49, "reed", 1, "D5/4 F5/4 C5/6 A4/2 Bb4/2 D5/2 G5/4 F5/4 D5/4 G4/2 Bb4/2 D5/4 C5/4 A4/4 Bb4/8 A4/2 Bb4/2 G4/4 G4/2 Bb4/2 D5/4 Eb5/4 D5/4 C5/4 A4/4 A4/8" },
      { 49, "pluck", 0.6, "D5/4 F5/4 C5/6 A4/2 Bb4/2 D5/2 G5/4 F5/4 D5/4 G4/2 Bb4/2 D5/4 C5/4 A4/4 Bb4/8 A4/2 Bb4/2 G4/4 G4/2 Bb4/2 D5/4 Eb5/4 D5/4 C5/4 A4/4 A4/8" },
      { 49, "drum", 0.35, times(8, "G2/0.5 G2/7.5") }, { 65, "drum", 0.55, times(4, "G2/1.5 G2/2.5") }, { 69, "drum", 0.75, times(3, BEAT) .. "G2/0.5 G2/0.5 G2/0.5 G2/0.5 G2/0.5 G2/0.5 D3/0.5 D3/0.5" },
      { 67, "wood", 0.4, times(6, OFF) }, { 69, "bow", 0.5, stab("F F D D") },
      -- too late
      { 73, "drum", 1, times(16, BEAT) }, { 73, "wood", 0.7, times(16, OFF) },
      { 73, "reed", 1.4, "G4/1 Bb4/1 D5/2 C5/1 Bb4/1 D5/2 G5/3 F5/1 D5/4 D5/1 F5/1 Bb5/2 A5/1 F5/1 D5/2 C5/2 F5/2 A4/4 G4/1 Bb4/1 Eb5/2 D5/1 C5/1 G4/2 Bb4/1 D5/1 G5/2 F5/1 D5/1 Bb4/2 A4/1 C5/1 F5/2 G5/1 F5/1 C5/2 D5/4 A4/4" },
      { 73, "bow", 0.55, "D4/4 F4/4 G4/4 Bb4/4 F4/4 A4/4 A4/4 F4/4 Eb4/4 G4/4 G4/4 Bb4/4 C5/4 A4/4 F4/4 F4/4" },
      { 89, "drum", 0.6, times(4, "G2/1.5 G2/6.5") }, { 89, "wood", 0.6, times(4, "D3/1.6 A2/6.4") },
      { 89, "pluck", 0.6, "G4/1 Bb4/1 D5/2 C5/1 Bb4/3 -/1 A4/1 Bb4/1 G4/1 -/4 -/8 A4/8" },
    },
  }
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

-- the inside of a hollow tree: eight echoes that feed each other. The end runs on under the start, as it is gone through twice
local ECHO = { 1931, 2213, 2521, 2843, 3187, 3571, 3989, 4409 }
local function hollow(dry, wet)
  local lines, damp, pos, keep = {}, buffer(8), ffi.new("int[8]"), buffer(8)
  for k, d in ipairs(ECHO) do lines[k - 1] = buffer(d) keep[k - 1] = 10 ^ (-3 * d / RATE / 4.2) end
  local l, r, tap = buffer(dry.n), buffer(dry.n), buffer(8)
  for i = dry.once and 0 or -10 * RATE, dry.n - 1 do
    local j, sum = i % dry.n, 0
    for k = 0, 7 do
      damp[k] = damp[k] + (lines[k][pos[k]] - damp[k]) * 0.34
      tap[k] = damp[k] * keep[k]
      sum = sum + tap[k]
    end
    for k = 0, 7 do
      lines[k][pos[k]] = tap[k] - sum / 4 + (k % 2 == 0 and dry.l[j] or dry.r[j])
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
      for _, note in ipairs((Score.line(v[4]))) do
        local late = random() * (piece.late or 0.03) -- nobody plays like a clock
        play[v[2]](out, from + floor((((v[1] - 1) * meter + note[1]) * beat + late) * RATE), note[2] * beat, note[3], v[3] * (0.85 + 0.15 * random()))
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

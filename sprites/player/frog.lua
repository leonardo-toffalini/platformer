-- What the game needs to use frog.png, which tools/spriteGen/frog.js draws. The tongue's boxes and mouths are how the
-- attacks play: the art follows them, not the other way round
return {
  cellW = 176, cellH = 168, originX = 80, originY = 105,
  puff = 9, -- the same frame with a swollen throat (swipe ready) is this many rows further down
  -- frames are numbered left to right, then row by row. Per animation: its first one and how many it has
  anims = {
    idle = { first = 1, frames = 11 },
    run = { first = 12, frames = 16 },
    rise = { first = 28, frames = 5 },
    apex = { first = 33, frames = 3 },
    fall = { first = 36, frames = 8 },
    land = { first = 44, frames = 5 },
    wall = { first = 49, frames = 4 },
    dash = { first = 53, frames = 4 },
    dashUpForward = { first = 57, frames = 4 },
    dashUp = { first = 61, frames = 4 },
    dashDownForward = { first = 65, frames = 4 },
    dashDown = { first = 69, frames = 4 },
    dead = { first = 73, frames = 1 },
    flip = { first = 129, frames = 8 }, -- once round, forwards, off what a diagonal poke hit
  },
  -- turned about this height, the dead frog lies on its back on the feet line
  deadPivot = -11.5,
  -- tongue attacks: the first frame, the mouth, and the tongue's box per frame ({ x, y, w, h }, false = none),
  -- in pixels from the feet origin, facing right
  swipe = {
    forward = { first = 74, mouth = { 18, -13 }, boxes = { false, { 6, -58, 13, 35 }, { 8, -71, 41, 54 }, { 17, -62, 60, 55 }, { 16, -21, 54, 24 }, { 16, -14, 31, 11 }, false } },
    upForward = { first = 81, mouth = { 17, -19 }, boxes = { false, { -6, -55, 24, 31 }, { -14, -74, 44, 53 }, { 16, -79, 44, 62 }, { 17, -54, 49, 40 }, { 17, -32, 28, 18 }, false } },
    up = { first = 88, mouth = { 12, -30 }, boxes = { false, { -22, -47, 34, 16 }, { -38, -75, 55, 45 }, { -22, -90, 46, 62 }, { 13, -80, 28, 54 }, { 13, -55, 15, 29 }, false } },
    downForward = { first = 95, mouth = { 10, -13 }, boxes = { false, { 11, -27, 37, 14 }, { 10, -28, 56, 38 }, { 9, -14, 59, 52 }, { 8, -14, 35, 54 }, { 8, -14, 15, 30 }, false } },
    down = { first = 102, mouth = { -1, -8 }, boxes = { false, { 1, -10, 38, 20 }, { -1, -10, 54, 53 }, { -12, -9, 43, 67 }, { -33, -9, 33, 59 }, { -17, -9, 21, 28 }, false } },
  },
  poke = {
    forward = { first = 109, mouth = { 17, -17 }, boxes = { { 16, -19, 37, 10 }, { 16, -19, 48, 11 }, { 16, -18, 31, 8 }, false } },
    upForward = { first = 113, mouth = { 15, -25 }, boxes = { { 14, -51, 26, 28 }, { 14, -59, 33, 36 }, { 14, -47, 22, 24 }, false } },
    up = { first = 117, mouth = { 11, -32 }, boxes = { { 10, -63, 14, 33 }, { 10, -73, 17, 43 }, { 10, -58, 12, 28 }, false } },
    downForward = { first = 121, mouth = { 11, -12 }, boxes = { { 10, -13, 29, 34 }, { 10, -13, 37, 45 }, { 10, -13, 24, 28 }, false } },
    down = { first = 125, mouth = { 1, -8 }, boxes = { { -3, -10, 9, 46 }, { -3, -10, 9, 60 }, { -2, -10, 7, 38 }, false } },
  },
}

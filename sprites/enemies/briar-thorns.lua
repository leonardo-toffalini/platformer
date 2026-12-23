-- written by tools/spriteGen/build.py, read by libs/figure.lua
return {
  count = 17, ox = 28, oy = 44,
  tags = { -- name, first key, keys, first picture, pictures, once
    { "thorn", 1, 1, 1, 1, false },
    { "shoot", 2, 4, 2, 13, true },
    { "hung", 6, 3, 15, 3, false },
  },
  joins = {}, joined = 3,
  at = { -- each picture's place in the sheet, and its corner in its cell
    0,0,46,18,5,35,
    47,0,36,12,11,40,
    84,0,36,12,11,40,
    121,0,36,13,11,39,
    158,0,36,14,11,38,
    195,0,36,16,11,36,
    232,0,36,19,11,33,
    269,0,39,23,11,29,
    309,0,39,27,11,25,
    349,0,39,32,11,20,
    389,0,39,37,11,15,
    429,0,39,41,11,11,
    469,0,39,44,11,8,
    509,0,38,47,11,5,
    548,0,22,40,22,21,
    571,0,18,38,23,21,
    590,0,21,32,23,21,
  },
}

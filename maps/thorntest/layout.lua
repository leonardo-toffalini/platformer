-- A test room for every kind of emberthorn (just thorntest). Not part of the game: nothing leads here.
-- The legend is the Hollow's (maps/hollow/layout.lua). Left: a shaft with thorns on both walls, to kick off them
-- with a poke aimed down and toward them. Middle: floor thorns 1, 2, 3 and 1 cells tall. Right: a low way under
-- ceiling thorns, 1 then 2 cells deep, and a shrine. The frog has every move.
return {
  painted = true,
  abilities = { "doubleJump", "wall", "dash", "swipe" },
  panes = {
    {
      id = "A", gx = 0, gy = 0, title = "Thorn Garden", place = "boughs",
      signs = {
        "Poke down and toward thorns on a wall\nto kick off them.",
        "Thorns hang here too.\nThey can't be bounced off.",
      },
      rows = {
        "##############################", -- 0
        "##..................##########", -- 1
        "##..................##########", -- 2
        "##.....P............##########", -- 3
        "##....##............##########", -- 4
        "##....##............##########", -- 5
        "##....##............##########", -- 6
        "##>...##............##########", -- 7
        "##>...##............##########", -- 8
        "##....##............##########", -- 9
        "##...<##............##########", -- 10
        "##...<##............##########", -- 11
        "##....##............##########", -- 12
        "##>...##.............vvv.vvv..", -- 13
        "##>...##.................vvv..", -- 14
        "##....##......................", -- 15
        "##...<##......^^..............", -- 16
        "##......s...^^^^..T.s.......S.", -- 17
        "##......##^^^^^^^^############", -- 18
        "##############################", -- 19
      },
    },
  },
}

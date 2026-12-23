-- When the frog's sounds play (libs/player.lua)
local F, Sound = require("tests.fight"), require("libs.sound")
local Input = require("libs.input")
F.begin()
local held, was, heard = {}, {}, {}
Input.down = function(a) return held[a] or false end
Input.pressed = function(a) return held[a] and not was[a] or false end
Input.axisX = function() return held.x or 0 end
Input.axisY = function() return held.y or 0 end
Sound.play = function(name) heard[#heard + 1] = name end

local floor = { x = -5000, y = 1000, w = 10000, h = 50 }
local solids = { floor }
local p
local function stand(height) p = F.frog(0, floor.y - 28 - (height or 0), { "doubleJump", "wall", "dash", "swipe" }) heard, was = {}, {} end
local function run(seconds, keys)
  held = keys or {}
  for _ = 1, seconds * 60 + 0.5 do p:update(solids, F.DT) was = held end
end
local function expect(what, why) local got = table.concat(heard, " ") assert(got == what, why .. ": " .. got) heard = {} end

stand() run(1) expect("", "standing still is silent")
run(2.1, { x = 1 }) expect("step step step step", "one step a bound")
run(0.5) heard = {}
run(0.5, { jump = true }) run(0.5) expect("jump land", "a full jump")
run(0.02, { jump = true }) run(0.7) expect("jump landSoft", "a short hop")
stand(500) run(2) expect("landHard", "a long fall")
for h = 300, 312, 0.25 do stand(h) run(1) expect("landHard", "from any height, " .. h) end
stand(100) p:shift(0, -640) floor.y = floor.y - 640 run(1) expect("land", "falling into the next pane doesn't make the fall longer") floor.y = 1000
stand() run(0.05, { dash = true }) run(0.5) expect("dash", "a dash")
run(0.02, { attack = true }) run(0.05) expect("poke", "the tongue goes out")
run(0.1) expect("pokeHome", "and is heard coming home")
run(0.5) run(0.3, { attack = true }) heard = {} run(0.25) expect("swipe", "a swipe goes out") run(0.1) expect("swipeHome", "and comes home")

solids = { floor, { x = 26, y = 0, w = 50, h = 2000 } }
stand(100) run(2, { x = 1 }) expect("landSoft", "down a wall and onto the ground")
stand(300) run(0.3, { x = 1 }) run(0.02, { x = 1, jump = true }) expect("jump", "off a wall")

F.done()

-- the sounds themselves: none so loud that it clips, and each has takes to choose from
local Frog = require("libs.frogsound")
for _, name in ipairs({ "step", "jump", "land", "dash", "poke", "swipe" }) do
  for _ = 1, 5 do
    local peak = 0
    for _, v in ipairs(Frog.take(name)) do assert(v == v) peak = math.max(peak, math.abs(v)) end
    assert(peak > 0.05 and peak < 1, name .. " peaks at " .. peak)
  end
end
local names, made = {}, 0
love.sound = { newSoundData = function() return { setSample = function() end } end }
love.audio = { newSource = function()
  made = made + 1
  local id = made
  return { isPlaying = function() return false end, setVolume = function() end, setPitch = function() end, setPosition = function() end, play = function() names[#names + 1] = id end }
end }
Sound.prepareFrog()
local ready = made
for _ = 1, 50 do Sound.play("step") end
love.sound, love.audio = nil, nil
assert(made == ready, "nothing is made while playing")
for i = 2, #names do assert(names[i] ~= names[i - 1], "the same take twice running") end

-- Every sound that is asked for exists, is clean, and comes when something starts to do what it is for (libs/voices.lua)
local Forest, Frog, Sound, Voices = require("libs.forestsound"), require("libs.frogsound"), require("libs.sound"), require("libs.voices")
local played, held, play, hold = {}, {}, Sound.play, Sound.hold

local known = { click = true, pearl = true, poke = true, swipe = true, pokeHome = true, swipeHome = true, landSoft = true, land = true, landHard = true, step = true, jump = true, dash = true }
for name in pairs(Forest) do known[name] = true end
for kind, all in pairs(Voices.SAY) do for does, s in pairs(all) do
  s = type(s) == "table" and s[1] or s
  assert(known[s], kind .. " " .. does .. ": no sound " .. s)
end end
-- the names of what a mob does are still those in its file
for kind, all in pairs(Voices.SAY) do
  local f = io.open("libs/" .. (kind == "dream" and "bagling" or kind == "cradle" and "voices" or kind) .. ".lua")
  if f then
    local text = f:read("*a") f:close()
    for does in pairs(all) do
      assert(does == "tumble" or text:find('"' .. does .. '"', 1, true) or text:find('move .. "Tell"', 1, true) and does:find("Tell$"), kind .. " never does " .. does)
    end
  end
end
for file in io.popen("ls libs/*.lua main.lua"):lines() do
  local f = io.open(file) local text = f:read("*a") f:close()
  for call, name in text:gmatch('Sound%.(%a+)%("(%a+)"') do
    assert(call == "setLevel" or known[name], file .. ": no sound " .. name)
    assert(call ~= "hold" or Forest[name].loop, file .. ": " .. name .. " doesn't last")
    assert(call ~= "play" or not (Forest[name] and Forest[name].loop), file .. ": " .. name .. " would never end")
  end
end

for name, s in pairs(Forest) do
  local b, peak = Frog.render(s), 0
  for i = 1, #b do assert(b[i] == b[i], name) peak = math.max(peak, math.abs(b[i])) end
  assert(peak > 0.01 and peak < 1, name .. " peaks at " .. peak)
  assert(s.loop or math.abs(b[#b]) < 0.02, name .. " is cut off")
end

Sound.play = function(name) played[#played + 1] = name end
Sound.hold = function(name) held[name] = true end
local frog = { x = 0, y = 0, w = 26, h = 28 }
local function pane(enemies, blades, movers) return { enemies = enemies or {}, blades = blades or {}, movers = movers or {} } end
local function expect(p, what, why) played, held = {}, {} Voices.pane(p, frog) local got = table.concat(played, " ") assert(got == what, why .. ": " .. got) end

local beetle = { kind = "beetle", state = "crawl", mode = "crawl", x = 100, y = 0, w = 40, h = 20, lit = 0 }
local p = pane({ beetle })
beetle.mode = "charge" expect(p, "", "what it does already when it is first seen is not news") assert(held.charge)
beetle.mode = "scrape" expect(p, "scrape", "the warning")
expect(p, "", "once")
beetle.lit = 1 expect(p, "keep", "a blow kept")
beetle.lit = 0 expect(p, "", "and given back")
beetle.state = "tumble" expect(p, "flung", "knocked off its feet")
local mayfly = { kind = "mayfly", state = "crawl", mode = "hang", x = 0, y = 0, w = 9, h = 9 }
p = pane({ mayfly }) expect(p, "", "it hangs")
mayfly.mode = "bounced" expect(p, "mayBounce daySpent", "landed on")
local fly = { kind = "horsefly", state = "crawl", mode = "circle", x = 0, y = 0, w = 9, h = 9 }
p = pane({ fly }) expect(p, "", "circling") assert(held.hum)
fly.took = {} expect(p, "sip", "it took something")
fly.took = nil expect(p, "goesOn", "which goes on")

-- the real hazards and obstacles say what they do: once round each of them
love.graphics.newQuad = love.graphics.newQuad or function() end
local Obstacle = require("libs.obstacle")
for ch, want in pairs({ u = "shiver bole creak", n = "shiver petalsShut petalsOpen" }) do
  local o = Obstacle.new({ ch = ch, x = 0, y = 0, w = 64, h = 32, drop = 100, top = 0, time = 4, swing = 50 })
  p = pane(nil, nil, { o })
  local all = {}
  for _ = 1, 60 * 12 do o:update(1 / 60, { x = 900, y = 900, w = 26, h = 28, vy = 0, dropTimer = 0 }, {}, 0, 0) played = {} Voices.pane(p, frog) for _, n in ipairs(played) do all[#all + 1] = n end end
  assert(table.concat(all, " "):find(want, 1, true), ch .. ": " .. table.concat(all, " "))
end
Sound.play, Sound.hold = play, hold

-- far is quieter, to the side is to the side, a swarm is heard as one, and what lasts ends when nothing holds it
local last, count = nil, 0
love.sound = { newSoundData = function() return { setSample = function() end } end }
love.audio = { newSource = function()
  local s = {}
  function s:isPlaying() return s.on end
  function s:setVolume(v) s.volume = v end
  function s:setPitch() end
  function s:setLooping() end
  function s:setPosition(x) s.side = x end
  function s:pause() s.on = false end
  function s:play() s.on, last, count = true, s, count + 1 end
  function s:clone() return s end
  return s
end }
local function sounds(...) Sound.from(...) Sound.play("tap") Sound.from() Sound.update(1 / 60) return last.volume, last.side end
local near, far = sounds(50, 0), sounds(500, 0)
assert(near == 1 and far < 0.6 and far > 0 and last.side > 0.5, "further off")
count = 0 sounds(2000, 0) assert(count == 0, "out of hearing")
for i = 1, 5 do Sound.from(i * 100, 0) Sound.play("tap") end Sound.from() Sound.update(1 / 60)
assert(count == 1 and last.volume == 1, "five at once are one, the nearest")
Sound.make("hum") -- (it can be made without playing it)
Sound.play("hum") local hum = last hum.on = false
for _ = 1, 60 do Sound.hold("hum", 1) Sound.update(1 / 60) end assert(hum.on and hum.volume > 0.9, "it lasts")
for _ = 1, 60 do Sound.update(1 / 60) end assert(not hum.on, "and ends")
love.sound, love.audio = nil, nil

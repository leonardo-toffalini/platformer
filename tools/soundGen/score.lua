-- Writes the score (libs/score.lua) to concept/music/*.wav, to listen to it outside the game, and says how loud each 4 bars are.
-- Plain LuaJIT, from the repo root:   luajit tools/soundGen/score.lua hollow
-- With "game" after it, also what the game plays: music/*.flac
package.path = "./?.lua;" .. package.path
local Score, Wav = require("libs.score"), require("tools.soundGen.wav")
local name = assert(arg[1], "which level?")
local l, r, n = Score.render(name, true)
local left, right = {}, {}
for i = 1, n do left[i], right[i] = l[i - 1], r[i - 1] end
os.execute("mkdir -p concept/music")
Wav.write("concept/music/" .. name, left, right)

-- and as it is in the game, with the air of the place under it (libs/ambience.lua): of its commonest look
local LOOK = ({ hollow = "boughs", cradlewood = "willows" })[name] -- a fight has none
if LOOK then
local Frog, Forest, AIR = require("libs.frogsound"), require("libs.forestsound"), require("libs.ambience").AIR[LOOK]
local LOUD = 0.4 -- how loud the music is against the game's sounds, whose steps are 0.11
math.randomseed(7)
local al, ar = Wav.new(n / Score.RATE), Wav.new(n / Score.RATE)
local function heard(b, at, side, loud, over)
  for i = 1, #b do
    local j = math.floor(at * Score.RATE) + i
    if not al[j] then break end
    local v = b[i] * loud * (over and math.sin(math.min(1, i / over, (#b - i) / over) * math.pi / 2) or 1)
    al[j], ar[j] = al[j] + v * (1 - side), ar[j] + v * (1 + side)
  end
end
for loop, loud in pairs({ [AIR[1]] = AIR[2], [AIR[4]] = 0.65 }) do
  local s = Forest[loop]
  local b = Frog.render(s)
  for t = 0, n / Score.RATE, s.length - s.loop do heard(b, t, 0, loud, s.loop * Score.RATE) end
end
local t, order = 5, {}
while t < n / Score.RATE do
  local dx, far = (math.random() - 0.5) * 900, AIR[3][math.random(#AIR[3])] -- as Sound.from has it
  if far then
    heard(Frog.render(Forest[far]), t, dx / 600, math.max(0, 1 - (math.sqrt(dx * dx + AIR[5] ^ 2) - 180) / 620) ^ 1.5)
    order[#order + 1] = ("%s %d:%02d"):format(far, t / 60, t % 60)
  end
  t = t + 7 + 11 * math.random()
end
print(table.concat(order, ", "))
local loudest, air, music = 0, 0, 0
for i = 1, n do
  if i == math.floor(17 * Score.RATE) then print(("under the intro the air is %.1f dB below the music"):format(10 * math.log10(music / air))) end
  air, music = air + al[i] ^ 2, music + (left[i] * LOUD) ^ 2
  al[i], ar[i] = left[i] * LOUD + al[i], right[i] * LOUD + ar[i]
  loudest = math.max(loudest, math.abs(al[i]), math.abs(ar[i]))
end
for i = 1, n do al[i], ar[i] = al[i] * 0.9 / loudest, ar[i] * 0.9 / loudest end
Wav.write("concept/music/" .. name .. "-with-air", al, ar)
print(("and %.1f dB in all"):format(10 * math.log10(music / air)))
end

local before = Score[name].intro.bars
local parts = (before + Score[name].bars) / 4
for p = 0, parts - 1 do
  local sum, peak, from, to = 0, 0, math.floor(n * p / parts), math.floor(n * (p + 1) / parts) - 1
  for i = from, to do sum = sum + l[i] ^ 2 + r[i] ^ 2 peak = math.max(peak, math.abs(l[i]), math.abs(r[i])) end
  print(("%3d s  bars %2d-%2d  %6.1f dB, peak %.2f"):format(from / Score.RATE, p * 4 + 1 - before, p * 4 + 4 - before, 10 * math.log10(sum / (to - from + 1) / 2), peak))
end
-- as it goes round: the end of the first time has to be the end of every time, and lead into the start
local l2, r2, n2 = Score.render(name)
local apart, usual = 0, 0
for i = 1, Score.RATE do apart = math.max(apart, math.abs(l[n - i] - l2[n2 - i])) usual = math.max(usual, math.abs(l2[i] - l2[i - 1])) end
print(("going round: a step of %.5f, against %.5f at most just after it; the two ends are %.5f apart"):format(math.abs(l2[0] - l[n - 1]), usual, apart))

-- for the game: the first time through up to where the tune begins, and from there round to the same place again
if arg[2] == "game" then -- shortcut: afconvert is only on macOS, use flac or ffmpeg elsewhere
  local at = math.floor(8 * (Score[name].meter or 4) * 60 / Score[name].bpm * Score.RATE)
  local first, off = { {}, {} }, n - n2
  for i = 1, off + at do first[1][i], first[2][i] = l[i - 1], r[i - 1] end
  local round = { {}, {} }
  for i = 1, n2 do local j = (at + i - 1) % n2 round[1][i], round[2][i] = l2[j], r2[j] end
  os.execute("mkdir -p music")
  for file, b in pairs({ [name .. "-intro"] = first, [name] = round }) do
    local wav = "concept/music/" .. file .. "-part"
    Wav.write(wav, b[1], b[2])
    assert(os.execute(("afconvert -f flac -d flac %s.wav music/%s.flac"):format(wav, file)) == 0)
    os.remove(wav .. ".wav")
  end
  local d = 0
  for i = 0, 44100 do d = math.max(d, math.abs(l[off + at + i] - l2[at + i])) end
  print(("where the one goes on as the other they are %.6f apart"):format(d))
end

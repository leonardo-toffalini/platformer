-- What everything that lives, swings or grows sounds like: a sound for each thing it starts to do, and one that lasts for as
-- long as it does it. The mobs say what they are doing (state and mode), hazards and obstacles have phase() for it. So a new
-- mode needs only a line here, with a name from libs/forestsound.lua.
local Sound = require("libs.sound")

local Voices = {}

-- by kind (a mob's file; a hazard's or obstacle's letter in the layout): what it starts to do = the sound, or { sound, pitch }
local SAY = {
  beetle = { raise = "caseOpen", scrape = "scrape", skid = "skid", full = "shieldFull", ["give back"] = "giveBack", tumble = "flung" },
  caterpillar = { flat = "bagLand" },
  fly = { aim = { "whine", 1.7 }, dart = { "dive", 1.6 }, dodge = { "whip", 1.8 }, caught = { "silkRun", 1.4 } },
  horsefly = { whine = "whine", dive = "dive", stuck = "stick", tumble = "flung" },
  leech = { feel = "leechFeel", reach = "leechReach", drink = "drink", full = "leechRoll", ["take shape"] = "shape", hop = { "jump", 0.75 }, sit = { "landSoft", 0.75 },
    ["give back"] = "lightBack", tumble = "leechRoll" },
  mayfly = { rise = "mayRise", bounced = "mayBounce" },
  newt = { rear = "newtRear", sway = "poison", call = "poison", ["she rises"] = "partner", dance = "dance", join = "arch", alone = "partnerGone", tumble = "flung" },
  shrew = { sniff = "sniff", bite = "bite", eat = "crunch", tuck = "shellIn", dizzy = "shellOut", tumble = "flung" },
  skater = { windup = "thornDraw", lunge = "lunge", sink = "sink", lift = "waveLift", fall = "waveFall" },
  snake = { sway = "snakeRise", ["draw back"] = "snakeDraw", strike = "snakeStrike", ["play dead"] = "snakeFlop", ["slip out"] = "skinSlip", ["get up"] = "huskRise",
    crumple = "huskFall", tumble = "snakeLeave" },
  whirligig = { under = "under", tumble = "flung" },
  bombardier = { turn = "turnTail", aim = "boil", fire = "jet", spent = "steam", tumble = "flung" },
  cricket = { lamp = "lampUp", leap = "earthOut", ridge = "earthIn", tumble = "flung" },
  bagling = { shiver = "silk", drop = "silkRun", dazed = "bagLand", climb = { "silk", 0.8 }, gone = "flung" },
  weevil = { warn = { "shiver", 1.3 }, drop = { "whip", 0.8 }, stuck = "nutLand", free = { "creak", 1.6 }, knocked = { "silkRun", 1.2 }, daze = "bagLand", tumble = "flung" },
  nuthatch = { lunge = "dive", stuck = "stick", fly = "leafFold", hop = { "leafFold", 1.4 }, tumble = "flung" },
  dream = { gather = "dreamGather", fade = "dreamFade" },
  cradle = { sinks = "creak" },
  hush = { wake = "hushWake", lashTell = "hushTell", swipeTell = "hushTell", leapTell = { "hushTell", 0.85 }, bellowTell = "swell", swallow = "inhale", let = "letGo" },
  latch = { wake = { "shellTick", 0.7 }, snapTell = { "snakeDraw", 0.8 }, snap = "bite", open = { "snakeFlop", 0.9 }, dying = { "creak", 0.6 } },
  rime = { wake = "shiver", swoopTell = { "snakeDraw", 1.2 }, glideTell = { "snakeDraw", 1.4 }, hailTell = "inhale", dropTell = { "shiver", 0.8 }, wrapTell = "leafFold", dying = { "letGo", 1.3 } },
  briar = { stoopTell = { "snakeDraw", 1.3 }, skimTell = { "leafFold", 1.2 }, castTell = "thornDraw", bloomTell = { "creak", 1.2 }, wingTell = "leafFold", dying = { "letGo", 1.2 } },
  vesper = { wake = "lampUp", lowTell = { "inhale", 0.9 }, highTell = { "inhale", 1.2 }, moonTell = { "dreamGather", 0.9 }, pounceTell = "snakeDraw", cuffTell = "leafFold", dying = { "letGo", 0.9 } },
  molt = { wake = { "shellTick", 1.2 }, rushTell = { "scrape", 1.1 }, leapTell = { "snakeDraw", 1.1 }, hookTell = { "newtRear", 0.9 }, wingsTell = { "whine", 0.8 }, pincerTell = "skinSlip", flip = "skinSlip", dying = { "letGo", 1.1 } },
  stilt = { wake = { "creak", 0.8 }, cageTell = { "creak", 1.3 }, scytheTell = { "scrape", 0.8 }, rakeTell = { "creak", 0.7 }, pinTell = { "creak", 1.6 }, dropTell = "swell", dying = { "letGo", 0.7 } },
  withy = { wake = { "creak", 0.7 }, arrowTell = { "creak", 1.5 }, toppleTell = { "creak", 0.9 }, wheelTell = "leafFold", dropTell = "rustle", lashTell = "lashDraw", lash = "lash", dying = { "letGo", 1.1 } },
  snarl = { wake = "sniff", wheelTell = { "scrape", 1.3 }, flailTell = "swing", heapTell = { "sniff", 0.8 }, tugTell = { "creak", 1.4 }, biteTell = { "snakeDraw", 1.3 }, dying = { "letGo", 1.2 } },
  eddy = { wake = "waveLift", slideTell = "waveFall", twirlTell = { "waveLift", 1.2 }, rainTell = "inhale", rain = "steam", spoutTell = "under", slapTell = { "snakeDraw", 0.8 }, dying = { "letGo", 0.9 } },
  dirge = { wake = "hushTell", tuneTell = { "hushTell", 1.2 }, pipesTell = "swell", breathTell = "inhale", breath = "hushWake", tollTell = "earthOut", swatTell = "scrape", dying = { "letGo", 0.8 } },
  cleave = { wake = { "thornDraw", 0.8 }, drawTell = "thornDraw", hemTell = { "thornDraw", 1.2 }, crossTell = { "snakeDraw", 1.2 }, weaveTell = { "thornDraw", 1.4 }, table = "leafFold", reapTell = { "snakeDraw", 1.4 }, dying = { "letGo", 1.3 } },
  swallower = { wake = "waveLift", ask = "inhale", strikeTell = "snakeDraw", weightTell = { "snakeRise", 0.7 }, gulpTell = "under", lumpTell = { "snakeRise", 0.6 }, tailTell = "waveLift", nooseTell = { "creak", 0.8 }, dying = { "letGo", 0.7 } },
  fleet = { wake = "sniff", flingTell = { "snakeDraw", 1.3 }, way = "patter", kickTell = { "scrape", 1.4 }, diveTell = { "snakeDraw", 1.5 }, clawsTell = { "newtRear", 1.2 }, pounceTell = { "snakeDraw", 1.2 }, ringTell = { "inhale", 1.3 }, hop = { "jump", 0.9 }, trip = "flung", winter = "shiver", dying = { "letGo", 1.2 } },

  H = { draw = "lashDraw", whip = "lash" }, j = { there = "swing", back = { "swing", 0.92 } },
  V = { tremble = "shiver", rise = "stakes", sink = { "creak", 1.5 } }, I = { shiver = "shiver", stick = "nutLand", crumble = "rustle" },
  a = { there = "creak", back = { "creak", 0.9 } }, p = { there = { "swing", 0.6 }, back = { "swing", 0.55 } }, O = { there = { "creak", 0.7 }, back = { "creak", 0.65 } },
  u = { tremble = { "shiver", 0.7 }, down = "bole", rise = { "creak", 0.6 } }, e = { bend = { "creak", 1.6 }, fold = "leafFold", flat = { "leafFold", 1.4 } },
  n = { open = "petalsOpen", tremble = { "shiver", 1.4 }, shut = "petalsShut" }, M = { throw = "cap" },
}
SAY.N = SAY.n
Voices.SAY = SAY -- for the tests

-- what lasts. does: what it is doing; moved: is it going anywhere?
local HOLD = {
  beetle = function(_, does, moved) if does == "charge" then Sound.hold("charge", 1) elseif moved and does == "crawl" then Sound.hold("legs", 1) end end,
  bombardier = function(_, _, moved) if moved then Sound.hold("legs", 1, 0.7) end end,
  fly = function(e, does)
    if does ~= "landed" and does ~= "gone" and does ~= "caught" then Sound.hold("buzz", 1, does == "aim" and 1.5 or does == "dart" and 1.9 or does == "tired" and 0.8 or (e.many or 0) > 0 and 1.2 or 1) end
  end,
  horsefly = function(e, does) if does == "circle" or does == "look" then Sound.hold("hum", 1, e.took and 1.3 or 1) end end,
  mayfly = function(e, does) if does == "bounced" and e.does ~= does then Sound.play("daySpent") end end, -- on top of the bounce
  newt = function(e) if e.patch then Sound.hold("fizz", 1) end end,
  shrew = function(_, does, moved) if does == "whirl" then Sound.hold("whirl", 1) elseif moved then Sound.hold("patter", 1, does == "bite" and 1.5 or 1) end end,
  skater = function(_, does) if does == "glide" then Sound.hold("ripple", 1) elseif does == "ride" then Sound.hold("waveRide", 1) end end,
  snake = function(e, does) if does == "sway" then Sound.hold("hiss", 1, e.husk and 1.3 or 1) end end,
  whirligig = function(e, does)
    if does == "circle" then Sound.hold("skim", 0.4 + 0.6 * e.hurry, 1 + 0.35 * e.hurry) end
    if e.well then Sound.hold("well", 1) end
  end,
  cricket = function(_, does, moved) if does == "ridge" and moved then Sound.hold("burrow", 1) end end,
  dream = function(_, does) if does == "fly" then Sound.hold("dreamWings", 1) end end,
  cradle = function(e) if not e.open then Sound.hold("glow", 1) end end,
  knot = function(e) if not e.open then Sound.hold("glow", 1, 0.8) end end,
  b = function(e) if not e.stopped then Sound.hold("roll", math.abs(e:drag()), 0.8 + 0.2 * math.abs(e:drag())) end end,
}

-- things it does along with the rest: a number of it that goes up, or down to nothing
local ALSO = {
  beetle = { "lit", "keep" }, fly = { "many", "many" }, horsefly = { "took", "sip", "goesOn" }, whirligig = { "well", "wellOpen" }, skater = { "dipT", "under" },
}

local function what(e)
  if e.phase then return e:phase() end
  if e.state == "tumble" then return "tumble" end
  if e.kind == "cradle" then return e.open and (e.rim > e.restY + 1 and "sinks" or "hangs") or "tied" end
  return e.mode or e.state
end

-- what sounds next is where e is. The frog is in the coordinates of its pane
function Voices.from(e, player)
  local o = e.o or e -- hazards and obstacles have their place in o, and those that move, in solid
  local at = e.solid and e.o and e.solid.y < 1e5 and e.solid or o
  if not at.x then Sound.from() return end
  Sound.from(at.x + (at.w or 0) / 2 - player.x - player.w / 2, (e.o and at.y or at.y + at.h / 2) - player.y - player.h / 2, e.arena and 1e5) -- a guardian fills its room
end

local function follow(e, kind, player)
  Voices.from(e, player)
  local does, also = what(e), ALSO[kind]
  if (e.does or kind == "dream") and e.does ~= does then -- a dream isn't there until it gathers
    local s = SAY[kind] and SAY[kind][does]
    if type(s) == "table" then Sound.play(s[1], s[2]) elseif s then Sound.play(s) end
  end
  if also then
    local n = e[also[1]]
    n = type(n) == "number" and n or n and 1 or 0
    if e.does and n > 0 and (e.had == 0 or kind == "beetle" and n > e.had) then Sound.play(also[2], kind == "beetle" and 1 + 0.12 * (n - 1) or 1)
    elseif also[3] and n == 0 and (e.had or 0) > 0 then Sound.play(also[3]) end
    e.had = n
  end
  if HOLD[kind] then HOLD[kind](e, does, e.wasX and math.abs(e.x - e.wasX) > 0.2) end
  e.does, e.wasX = does, e.x
end

-- everything in a pane, once it has moved
function Voices.pane(p, player)
  for _, e in ipairs(p.enemies) do follow(e, e.kind or e.sheet == "moth-dream" and "dream", player) end
  for _, b in ipairs(p.blades) do follow(b, b.o.ch, player) end
  for _, o in ipairs(p.movers) do follow(o, o.o.ch, player) end
  for _, s in ipairs(p.shrines or {}) do
    Sound.from(s.x - player.x, s.y - 60 - player.y, 260)
    Sound.hold("glow", s.glow)
  end
  Sound.from()
end

return Voices

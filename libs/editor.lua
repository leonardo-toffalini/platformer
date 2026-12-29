-- The level editor: F5 opens it on the screen the frog is in, and F5 again lets the frog go on in the level as it is now. The game stands still
-- meanwhile and shows itself without its darkness, mist and front plants. Used with the mouse; the list of things is beside the picture.
-- Wood and thorns go on squares; platforms and most other things go anywhere (libs/nudge.lua). What is done to the layout is in libs/leveledit.lua.
-- What was changed is played from memory; saving writes it into maps/<level>/layout.lua (libs/layoutfile.lua).
-- To add a thing to the list: a line in GROUPS.
-- In a sketch (libs/sketch.lua) the list is short, wood is drawn as boxes, and screens can be added and taken away.
local Edit = require("libs.leveledit")
local LayoutFile = require("libs.layoutfile")
local Decor = require("libs.decor")
local Player = require("libs.player")
local Sketch = require("libs.sketch")

local Editor = {}
Editor.__index = Editor

local CELL, COLS, ROWS, PW, PH = 32, 30, 20, 960, 640
local WIDE, TILE, ACROSS, HEAD, FOOT = 272, 62, 4, 62, 232 -- the list: how wide, its tiles, how many in a row, and what is over and under them
local GOLD, PALE, DIM = { 1, 0.78, 0.3 }, { 0.9, 0.9, 0.84 }, { 0.58, 0.62, 0.62 }
local floor, max, min, abs = math.floor, math.max, math.min, math.abs
local SNAPS = { { 8, "quarter squares" }, { 16, "half squares" }, { 32, "whole squares" }, { 2, "anywhere" } }
local PAN = 700      -- pixels a second, with the keys
local CLOSE = 9      -- how near the mouse has to be to the edge of a piece of wood to take hold of it
local WAIT = 0.5     -- seconds after a change until the scenery is painted again

-- { letter, name, what it is, w, h }. on: where it stands in its picture, "ceiling" if it hangs. needs: "water"
local GROUPS = {
  { "Wood and thorns", {
    { "#", "wood", "Solid. Drag to paint; the right button takes it away." },
    { "7", "false wall", "Looks like wood, but the frog walks through. What only it leads to is hidden." },
    { "^", "thorns, up", "On the ground. Cells on top of each other grow longer spikes." },
    { "v", "thorns, down", "Under a ceiling.", on = "ceiling" },
    { ">", "thorns, right", "On a wall to their left.", on = "left" },
    { "<", "thorns, left", "On a wall to their right.", on = "right" },
  } },
  { "Platforms", {
    { "=", "leafy ledge", "Can be jumped through from below. Drag to draw one as long as you like; drag its ends to change it later.", 3 },
    { "a", "swinging log", "Swings on two vines.", 3, on = "ceiling" },
    { "e", "folding leaf", "Folds under the frog after a moment, and comes back.", 2 },
    { "n", "night flower", "There only while it is open.", 2 },
    { "N", "night flower, other beat", "Open while the other kind is shut.", 2 },
    { "u", "heavy bole", "Sinks to the ground and is pulled up again. Put it where it hangs highest.", 2, 2, on = "ceiling" },
    { "b", "rollers", "Drag the frog one way, then the other.", 4, on = "ceiling" },
    { "p", "ram", "Swings and shoves the frog along.", 3, on = "ceiling" },
    { "M", "spring cap", "Throws the frog up.", 2 },
    { "O", "wheel of logs", "Three logs that go round. Needs 4 squares free to the sides and above, 3 below.", on = "ceiling" },
    { "l", "felled log", "Solid.", 3 }, { "l", "big trunk", "Solid.", 4, 2 },
    { "t", "stump", "Solid.", 1, 1 }, { "t", "tall stump", "Solid.", 1, 2 }, { "t", "taller stump", "Solid.", 1, 3 },
    { "$", "fallen trunk", "Shuts the way until it is hit three times. For an opening three squares high.", 2, 3 },
    { "d", "drifting log", "Floats on the water, in the column it is put in.", 3, needs = "water" },
  } },
  { "Dangers", {
    { "E", "teasel", "Hurts, and can be bounced on with a poke from above." },
    { "I", "falling chestnut", "Drops when something passes below.", on = "ceiling" },
    { "j", "swinging bough", "Hooked. Needs four squares to hang.", on = "ceiling" },
    { "H", "whipping cane", "On a floor or under a ceiling." },
    { "V", "stakes", "Come up when stepped on. Paint them on the ground." },
  } },
  { "Enemies", {
    { "z", "caterpillar", "Inches back and forth here. Only hurts to touch." }, { "B", "beetle", "Stands on the ground or a ledge." }, { "F", "fly", "Hovers here.", on = "ceiling" },
    { ":", "acorn weevil", "Walks on the ceiling over it and drops when the frog comes near. No art yet.", on = "ceiling" }, { "/", "nuthatch", "Rare and tough. Hangs on the nearest wall and lunges across the room. No art yet.", on = "left" },
    { "Q", "bombardier", "From a later level." }, { "G", "cricket", "From a later level." }, { "R", "shrew", "From a later level." },
    { "U", "horsefly", "From a later level.", on = "ceiling" }, { "*", "mayfly", "From a later level.", on = "ceiling" }, { "A", "bagling", "From a later level.", on = "ceiling" },
  } },
  { "Lights and plants", {
    { "S", "lantern", "A checkpoint: refills health." }, { "T", "lampwort", "A warm light." }, { "L", "hanging light", "A seed pod on a vine.", on = "ceiling" },
    { "m", "glowing mushrooms", "A faint light." }, { "o", "orange mushrooms", "Only to look at." }, { "r", "air plant", "Only to look at." },
    { "f", "fern", "Only to look at." }, { "w", "flowers", "Only to look at." }, { "g", "leafy twigs", "Only to look at." },
    { "k", "broken branches", "Only to look at." }, { "h", "wicker fence", "Only to look at. Somebody mended it." },
    { "i", "dead bough", "A fly near it sits there now and then. Needs ground or a wall within 3 squares." },
  } },
  { "To play with", {
    { "0", "reeds", "The tongue cuts them." }, { "1", "seed clock", "Blows away." }, { "2", "puffball", "Puffs." }, { "3", "swept leaves", "Scatter." },
    { "4", "shy fern", "Rolls up." }, { ";", "bells of light", "Answer each other." }, { "!", "chime", "Hangs from the ceiling or a ledge above it.", on = "ceiling" },
  } },
}

-- the list for a sketch: only what a level is played on
local SKETCH = {
  { "Walls and platforms", {
    { "#", "wall", "Solid. Drag a box of it; the right button drags a box of nothing." },
    { "=", "platform", "Can be jumped through from below. Drag to draw one as long as you like; drag its ends to change it later.", 3 },
  } },
  { "Hazards", {
    { "^", "spikes, up", "On the ground. Cells on top of each other grow longer spikes." }, { "v", "spikes, down", "Under a ceiling.", on = "ceiling" },
    { ">", "spikes, right", "On a wall to their left.", on = "left" }, { "<", "spikes, left", "On a wall to their right.", on = "right" },
    { "E", "wall spikes", "Out of the wall behind. They hurt, and can be bounced on with a poke from above, as often as you like." },
  } },
  GROUPS[4],
  { "To find", { { "?", "cup of dew pearls", "Money, a reward for looking around. The tongue spills it. Some side by side make one large cup." }, { "7", "false wall", "Looks like wall, but the frog walks through. What only it leads to is hidden." } } },
  { "Checkpoint", { { "S", "lantern", "Refills health, and the frog comes back to it when it dies." } } },
}
assert(GROUPS[4][1] == "Enemies")

function Editor.new()
  return setmetatable({ open = false, levels = {}, tool = nil, snap = 1, grid = true, scroll = 0, sincePaint = 0, note = nil, mouse = nil, z = 1, k = 1, portraits = {} }, Editor)
end
function Editor:connect(game) self.game = game end
function Editor:width() return self.open and WIDE or 0 end

-- the layout of a level as it was changed, or nil: then it is read from the file
function Editor:layoutOf(level) local e = self.levels[level] return e and e.layout end
-- text: what a sketch without a file of its own begins as
function Editor:opened(level, layout, text)
  if not self.levels[level] then
    self.levels[level] = Edit.new(level, layout)
    self.levels[level].text = text
    local goals = love.filesystem.load("maps/" .. level .. "/goals.lua") -- what each screen is for, if the level says
    self.levels[level].goals = goals and goals() or {}
  end
  self.edit = self.levels[level]
end

function Editor:say(text, good) self.note = { text = text, t = good and 3 or 5, good = good } end

---------------------------------------------------------------- opening and closing

local HIDDEN = { "front", "leaves", "shapes", "mist", "hud", "dark", "behind", "air" }
function Editor:toggle()
  local g = self.game
  if self.open then return self:play() end
  if g.panel.open then g.panel:toggle() end
  self.open, self.drag, self.picked, self.area, self.changed, self.z = true, nil, nil, nil, false, 1
  self.shown = {}
  for _, k in ipairs(HIDDEN) do self.shown[k] = g.panel.show[k] g.panel.show[k] = false end
  self:shows()
  self.areas = {}
  for _, a in ipairs(g.room().areas) do self.areas[a] = { a.found, a.k } a.found, a.k = true, 1 end -- hidden places can be seen
  g.look(g.pane())
end

-- the frog goes on, with its feet at x, y of a pane, or where it stands
function Editor:play(def, x, y)
  local g, p = self.game, self.game.player
  self:stop()
  if not def then
    local pane = g.pane()
    local cx, feet = p.x + p.w / 2, p.y + p.h
    local dx, dy = floor(cx / PW), floor((feet - 1) / PH)
    def = self.edit:paneAt(pane.gx + dx, pane.gy + dy)
    if def then x, y = cx - dx * PW, feet - dy * PH else def, x, y = self.edit.byId[pane.id], PW / 2, PH / 2 end
  end
  for k, v in pairs(self.shown) do g.panel.show[k] = v end
  for a, was in pairs(self.areas) do a.found, a.k = was[1], was[2] end
  for _, q in pairs(g.room().panes) do q.openingsTo = nil end
  self.open, self.z, self.portraits = false, 1, {}
  g.resume(def.id, x, y, self.changed)
end

-- asked when the game is closed: whether it stays open, once, as something isn't saved
function Editor:keepsOpen()
  local n = 0
  for _, e in pairs(self.levels) do n = n + select(2, e:changes()) end
  if n == 0 or self.warned then return false end
  self.warned = true
  if not self.open and self.game then self.game.panel.game.edit() end
  self:say(("%d changed screen%s not saved. Press Save, or close the game again to lose the changes."):format(n, n == 1 and " is" or "s are"))
  return self.open
end

---------------------------------------------------------------- keeping the picture as the layout is

-- everything is shown as it is in the layout now
function Editor:shows()
  for _, p in pairs(self.game.room().panes) do p.madeOf, p.madeWith = p.def.rows, p.def.nudges end
  self.screens = self.edit.layout.panes
end

-- rebuilds the panes whose layout is another now. Returns nil and why if one can't be
function Editor:sync()
  local g = self.game
  if self.screens ~= self.edit.layout.panes then -- there are other screens
    g.remake()
    self:shows()
    self:pan(0, 0)
    self.changed = true
    return true
  end
  for _, p in pairs(g.room().panes) do
    if p.madeOf ~= p.def.rows or p.madeWith ~= p.def.nudges then
      local ok, why = g.rework(p)
      if not ok then return nil, why end
      p.madeOf, p.madeWith = p.def.rows, p.def.nudges
      self.changed, self.sincePaint, self.stale = true, 0, self.stale or {}
      self.stale[p] = true
    end
  end
  return true
end

-- the wood, as it was painted wherever it still is as it was then, and blocks where it is new
local quad
function Editor:drawFront(p)
  local lg = love.graphics
  if not p.painted or p.painted == p.def.rows or not p.frontImg then self.game.room():drawFront(p) return end
  quad = quad or lg.newQuad(0, 0, 16, 16, 480, 320)
  for r = 0, ROWS - 1 do
    local was, now = p.painted[r + 1], p.def.rows[r + 1]
    for c = 0, COLS - 1 do
      local a, b = was:sub(c + 1, c + 1), now:sub(c + 1, c + 1)
      a, b = a == "#" or a == "7", b == "#" or b == "7"
      if a == b then
        lg.setColor(1, 1, 1)
        quad:setViewport(c * 16, r * 16, 16, 16)
        lg.draw(p.frontImg, quad, c * CELL, r * CELL, 0, 2)
      elseif b then
        lg.setColor(0.36, 0.25, 0.22) lg.rectangle("fill", c * CELL, r * CELL, CELL, CELL)
        lg.setColor(0.5, 0.36, 0.3) lg.rectangle("fill", c * CELL, r * CELL, CELL, 4)
      end
    end
  end
  lg.setColor(1, 1, 1)
end

-- paints the scenery again where it changed, and around that, as the bark goes on from pane to pane
function Editor:repaint()
  local room, list, seen = self.game.room(), {}, {}
  for p in pairs(self.stale) do
    for dy = -1, 1 do for dx = -1, 1 do
      local q = room:neighbour(p, dx, dy)
      if q and not seen[q] then seen[q] = true list[#list + 1] = q end
    end end
  end
  self.stale = nil
  room:paint(list, true)
end

---------------------------------------------------------------- the view and time

-- z: how large the picture is, 1 as it is played. x, y: the point of the picture that stays where it is
function Editor:zoomTo(z, x, y)
  local cam = self.game.cam
  local x0, y0, x1, y1 = self:bounds()
  z = max(min(0.9 * PW / (x1 - x0), 0.9 * PH / (y1 - y0), 1), min(1, z))
  x, y = x or PW / 2, y or PH / 2
  cam.x, cam.y = cam.x + x / self.z - x / z, cam.y + y / self.z - y / z
  self.z = z
  self:pan(0, 0)
end
-- all of the level, and from there back to where the mouse is
function Editor:whole()
  if self:far() then
    local m = self.mouse
    local over = m and m.wx < love.graphics.getWidth() - WIDE
    return self:zoomTo(1, over and m.x, over and m.y)
  end
  local cam, p = self.game.cam, self.game.pane()
  local x0, y0, x1, y1 = self:bounds()
  self:zoomTo(0)
  cam.x, cam.y = (x0 + x1) / 2 - PW / 2 / self.z - p.gx * PW, (y0 + y1) / 2 - PH / 2 / self.z - p.gy * PH
  self:pan(0, 0)
end
function Editor:far() return self.open and self.z < 1 end

-- where the level lies in the world
function Editor:bounds()
  local x0, y0, x1, y1 = math.huge, math.huge, -math.huge, -math.huge
  for _, q in pairs(self.game.room().panes) do x0, y0, x1, y1 = min(x0, q.gx), min(y0, q.gy), max(x1, q.gx + 1), max(y1, q.gy + 1) end
  if self:sketching() then x0, y0, x1, y1 = x0 - 0.4, y0 - 0.4, x1 + 0.4, y1 + 0.4 end -- and where screens can be added
  return x0 * PW, y0 * PH, x1 * PW, y1 * PH
end

-- the middle of the view stays in the level; the pane nearest to it is the one all is counted from
function Editor:pan(dx, dy)
  local g = self.game
  local cam, p = g.cam, g.pane()
  local halfW, halfH = PW / 2 / self.z, PH / 2 / self.z
  local x, y = cam.x + dx + halfW + p.gx * PW, cam.y + dy + halfH + p.gy * PH
  local best, least = p, nil
  local function off(q) return max(q.gx * PW - x, x - (q.gx + 1) * PW, 0) + max(q.gy * PH - y, y - (q.gy + 1) * PH, 0) end
  least = off(p)
  for _, q in pairs(g.room().panes) do local d = off(q) if d < least then best, least = q, d end end
  local x0, y0, x1, y1 = self:bounds()
  if self.z == 1 then x0, y0, x1, y1 = best.gx * PW, best.gy * PH, (best.gx + 1) * PW, (best.gy + 1) * PH end
  x, y = max(x0, min(x1, x)), max(y0, min(y1, y))
  cam.x, cam.y = x - halfW - p.gx * PW, y - halfH - p.gy * PH
  if best ~= p then g.look(best) end
end

function Editor:update(dt)
  if self.note then self.note.t = self.note.t - dt if self.note.t <= 0 then self.note = nil end end
  local function down(...) return love.keyboard.isDown(...) end
  if not down("lgui", "rgui", "lctrl", "rctrl") then
    local x, y = (down("d") and 1 or 0) - (down("a") and 1 or 0), (down("s") and 1 or 0) - (down("w") and 1 or 0)
    if x ~= 0 or y ~= 0 then self:pan(x * PAN * dt / self.z, y * PAN * dt / self.z) end
  end
  self.sincePaint = self.sincePaint + dt
  if self.stale and not self.drag and self.sincePaint > WAIT then self:repaint() end
end

---------------------------------------------------------------- the screens of a sketch

function Editor:sketching() return self.game.room().sketch end

-- where a screen can be added, at a point of the picture: its place, or nil
function Editor:spotAt(x, y)
  if not self:sketching() then return nil end
  local wx, wy = self:world(x, y)
  local gx, gy = floor(wx / PW), floor(wy / PH)
  if self.edit:canAdd(gx, gy) then return gx, gy end
end

-- the box in a screen's corner that takes it away: only seen from further off, where it covers nothing. x, y: in the pane
local CROSS = 22
function Editor:onCross(x, y) return self:sketching() and self:far() and x > PW - CROSS / self.z and y < CROSS / self.z end

function Editor:addScreen(gx, gy)
  if not self:change(function() return self.edit:addPane(gx, gy) end) then return end
  self.picked = nil
  local cam, p = self.game.cam, self.game.pane() -- the view goes to it
  self:pan((gx - p.gx + 0.5) * PW - PW / 2 / self.z - cam.x, (gy - p.gy + 0.5) * PH - PH / 2 / self.z - cam.y)
end
function Editor:removeScreen(def)
  if self:change(function()
    local ok, why = self.edit:removePane(def)
    return ok and def, why
  end) then
    self.picked, self.reach = nil, nil
    self:say("The screen is gone. Undo brings it back.", true)
  end
end

---------------------------------------------------------------- the mouse in the picture

-- the pane under a point of the picture, and the point in its pixels
function Editor:point(x, y)
  local g = self.game
  x, y = x / self.z + floor(g.cam.x), y / self.z + floor(g.cam.y)
  local dx, dy = floor(x / PW), floor(y / PH)
  return self.edit:paneAt(g.pane().gx + dx, g.pane().gy + dy), x - dx * PW, y - dy * PH
end

-- the same point in the world
function Editor:world(x, y)
  local g = self.game
  return x / self.z + floor(g.cam.x) + g.pane().gx * PW, y / self.z + floor(g.cam.y) + g.pane().gy * PH
end

-- the side of the picked piece of wood that is at a point of the world, as dx, dy, or nil
function Editor:edgeAt(x, y)
  local a = self.area
  if not a or not a.ch then return nil end
  local x0, y0, x1, y1 = a.X * CELL, a.Y * CELL, (a.X + a.W) * CELL, (a.Y + a.H) * CELL
  local out = CLOSE / self.z
  if x < x0 - out or x > x1 + out or y < y0 - out or y > y1 + out then return nil end
  local inX, inY = min(out, (x1 - x0) / 4), min(out, (y1 - y0) / 4)
  if x < x0 + inX then return -1, 0 elseif x > x1 - inX then return 1, 0 end
  if y < y0 + inY then return 0, -1 elseif y > y1 - inY then return 0, 1 end
end
local function inside(a, x, y) return a and x >= a.X * CELL and x < (a.X + a.W) * CELL and y >= a.Y * CELL and y < (a.Y + a.H) * CELL end

function Editor:snapped(v)
  local s = love.keyboard.isDown("lalt", "ralt") and 2 or SNAPS[self.snap][1]
  return floor(v / s + 0.5) * s
end

-- one try of what is being dragged: from how it was when the button went down. If it can't be, the last that could stays
local function attempt(self, fn)
  local e, d = self.edit, self.drag
  e:rollback()
  local new, why = fn()
  if new then
    local ok
    ok, why = self:sync()
    if ok then
      d.last, d.why = fn, nil
      if new.X then self.area = new else self.picked = new end
      return
    end
    e:rollback()
  end
  d.why = why
  if d.last then d.last() end
  self:sync()
end

-- the ground or platform under a point, as { x0, x1, y } in the pane's pixels
local function surface(self, def, x, y)
  local t = self.edit:hit(def, x, y)
  if t and (t.ch == "=" or ("laetbpnNud"):find(t.ch, 1, true)) then return { def = def, x0 = t.x, x1 = t.x + t.w * CELL, y = t.y } end
  local c, r = floor(x / CELL), floor(y / CELL)
  local function top(q, k) return Edit.letter(def, q, k) == "#" and Edit.letter(def, q, k - 1) ~= "#" and k > 0 end
  if not top(c, r) then r = r + 1 end
  if not top(c, r) then return end
  local c0, c1 = c, c
  while top(c0 - 1, r) do c0 = c0 - 1 end
  while top(c1 + 1, r) do c1 = c1 + 1 end
  return { def = def, x0 = c0 * CELL, x1 = (c1 + 1) * CELL, y = r * CELL }
end

local function cellLine(c0, r0, c1, r1, fn)
  local n = max(abs(c1 - c0), abs(r1 - r0), 1)
  for i = 0, n do fn(floor(c0 + (c1 - c0) * i / n + 0.5), floor(r0 + (r1 - r0) * i / n + 0.5)) end
end

-- paints or erases from the last cell of the drag to this one
local function stroke(self, def, x, y)
  local d = self.drag
  if not def then d.c = nil return end
  local c, r = floor(x / CELL), floor(y / CELL)
  if d.def ~= def or not d.c then d.def, d.c, d.r = def, c, r end
  cellLine(d.c, d.r, c, r, function(cc, rr)
    if d.ch == "." and Edit.letter(def, cc, rr) == "." then return end
    local rows, nudges = def.rows, def.nudges
    local ok, why = self.edit:paint(def, cc, rr, d.ch)
    if ok then
      ok, why = self:sync()
      if not ok then def.rows, def.nudges = rows, nudges self:sync() end
    end
    if why then self:say(why) end
  end)
  d.c, d.r = c, r
end

function Editor:pressed(x, y, button, wx, wy)
  local w = love.graphics.getWidth()
  if wx >= w - WIDE then if button == 1 then self:pressedList(wx - (w - WIDE), wy) end return end
  if self.drag then return end
  local def, px, py = self:point(x, y)
  if button == 3 then self.drag = { kind = "pan" } return end
  if not def then
    if button == 1 then self.drag = { kind = "pan", gone = 0, spot = { self:spotAt(x, y) } } end
    return
  end
  if button == 1 and self:onCross(px, py) then return self:removeScreen(def) end
  local e, g = self.edit, self.game
  local function fill(ch) -- a box of walls, or of nothing
    local X, Y = self:world(x, y)
    e:begin()
    self.picked, self.area, self.drag = nil, nil, { kind = "fill", ch = ch, X = floor(X / CELL), Y = floor(Y / CELL) }
    self:dragTo(x, y)
  end
  if button == 2 then
    if self:sketching() and not e:hit(def, px, py) then return fill(".") end
    e:begin()
    self.picked, self.area, self.drag = nil, nil, { kind = "paint", ch = "." }
    local t = e:hit(def, px, py) -- what is off its squares is taken where it is seen
    if t then
      local ok, why = e:remove(t)
      if ok then ok, why = self:sync() if not ok then e:rollback() self:sync() end end
      if why then self:say(why) end
      self.drag.ch = "none" -- one thing for one click
    else stroke(self, def, px, py) end
    return
  end
  if button ~= 1 then return end
  local ox, oy = self:world(x, y)
  if love.keyboard.isDown("lshift", "rshift") then -- a box around whatever is wanted
    self.picked, self.area, self.drag = nil, nil, { kind = "box", X = floor(ox / CELL), Y = floor(oy / CELL), sx = x, sy = y }
    return
  end
  local ch = self.tool and self.tool[1]
  if ch == "#" and self:sketching() then return fill("#") end
  if ch and Edit.PAINT[ch] then
    e:begin()
    self.picked, self.area, self.drag = nil, nil, { kind = "paint", ch = ch }
    stroke(self, def, px, py)
    return
  end
  -- the frog is taken along to try another place
  local wantX, wantY = px + (def.gx - g.pane().gx) * PW, py + (def.gy - g.pane().gy) * PH
  local p = g.player
  if not self.tool and wantX > p.x - 8 and wantX < p.x + p.w + 8 and wantY > p.y - 8 and wantY < p.y + p.h + 4 then self.drag = { kind = "frog" } return end
  local t = e:hit(def, px, py)
  local own = self.picked
  if own and own.ch == "=" and own.def == def and abs(py - own.y - 8) < 18 then -- the ends of the ledge that is picked
    local side = abs(px - own.x) < 10 and -1 or abs(px - own.x - own.w * CELL) < 10 and 1
    if side then e:begin() self.drag = { kind = "size", side = side, thing = own } return end
  end
  local function hold(a, kind, dx, dy)
    e:begin()
    self.picked, self.area = nil, a
    self.drag = { kind = kind, area = a, side = { dx, dy }, wx = ox, wy = oy, sx = x, sy = y }
  end
  if not self.tool then
    local dx, dy = self:edgeAt(ox, oy)
    if dx and not (t and dy == -1 and oy < self.area.Y * CELL) then return hold(self.area, "edge", dx, dy) end
    if self.area and not self.area.ch and inside(self.area, ox, oy) then return hold(self.area, "area") end
  end
  self.area = nil
  if t then
    self.picked = t
    e:begin()
    self.drag = { kind = "move", thing = t, dx = px - t.x, dy = py - t.y, sx = x, sy = y }
  elseif self.tool then
    local tw, th = self.tool[4] or 1, self.tool[5] or 1
    e:begin()
    self.drag = { kind = "put", ch = ch, w = tw, h = th, def = def, from = px }
    self:dragTo(x, y)
  else
    local piece = e:piece(def, floor(px / CELL), floor(py / CELL))
    if piece then return hold(piece, "area") end
    self.picked, self.drag = nil, { kind = "pan" }
  end
end

function Editor:dragTo(x, y)
  local d, e = self.drag, self.edit
  local def, px, py = self:point(x, y)
  if d.kind == "paint" then if d.ch ~= "none" then stroke(self, def, px, py) end return end
  if d.kind == "fill" then
    local wx, wy = self:world(x, y)
    local X, Y = floor(wx / CELL), floor(wy / CELL)
    if X == d.atX and Y == d.atY then return end
    d.atX, d.atY = X, Y
    d.box = { X = min(X, d.X), Y = min(Y, d.Y), W = abs(X - d.X) + 1, H = abs(Y - d.Y) + 1 }
    e:rollback()
    e:fill(d.box.X, d.box.Y, d.box.W, d.box.H, d.ch)
    self:sync()
    return
  end
  if d.kind == "box" then
    if not self.area and abs(x - d.sx) + abs(y - d.sy) < 4 then return end
    local wx, wy = self:world(x, y)
    local X, Y = floor(wx / CELL), floor(wy / CELL)
    self.area = { X = min(X, d.X), Y = min(Y, d.Y), W = abs(X - d.X) + 1, H = abs(Y - d.Y) + 1 }
    return
  end
  if d.kind == "area" or d.kind == "edge" then
    if not d.going and abs(x - d.sx) + abs(y - d.sy) < 4 then return end
    d.going = true
    local wx, wy = self:world(x, y)
    local dx, dy = floor((wx - d.wx) / CELL + 0.5), floor((wy - d.wy) / CELL + 0.5)
    if dx == (d.atX or 0) and dy == (d.atY or 0) then return end -- wood goes by whole squares: nothing new yet
    d.atX, d.atY = dx, dy
    local a = d.area
    local X, Y, W, H = a.X + dx, a.Y + dy, a.W, a.H
    if d.kind == "edge" then
      local sx, sy = d.side[1], d.side[2]
      W, H = max(1, a.W + sx * dx), max(1, a.H + sy * dy)
      X, Y = sx < 0 and a.X + a.W - W or a.X, sy < 0 and a.Y + a.H - H or a.Y
    end
    attempt(self, function() return e:reshape(a, X, Y, W, H) end)
    return
  end
  if not def then return end
  if d.kind == "put" then
    if d.ch == "=" and def == d.def and (d.sized or abs(px - d.from) > 20) then -- drawn as long as it is dragged
      d.sized = true
      local x0 = self:snapped(min(d.from, px))
      local w = max(1, floor(abs(px - d.from) / CELL + 0.5))
      if px < d.from then x0 = self:snapped(d.from) - w * CELL end
      attempt(self, function() return e:place(def, "=", w, 1, x0, d.y) end)
    elseif not d.sized then
      local x0, y0 = self:snapped(px - d.w * CELL / 2), self:snapped(py - (d.ch == "=" and 6 or d.h * CELL / 2))
      d.y = y0
      attempt(self, function() return e:place(def, d.ch, d.w, d.h, x0, y0) end)
    end
  elseif d.kind == "move" then
    if not d.going and abs(x - d.sx) + abs(y - d.sy) < 4 then return end -- a click only picks it
    d.going = true
    local x0, y0 = self:snapped(px - d.dx), self:snapped(py - d.dy)
    attempt(self, function() return e:move(d.thing, def, x0, y0) end)
  elseif d.kind == "size" then
    local t = d.thing
    if def ~= t.def then return end
    local right = t.x + t.w * CELL
    local w = max(1, floor((d.side > 0 and px - t.x or right - px) / CELL + 0.5))
    attempt(self, function() return e:move(t, def, d.side > 0 and t.x or right - w * CELL, t.y, w) end)
  end
end

function Editor:moved(x, y, dx, dy, wx, wy)
  self.mouse = { x = x, y = y, wx = wx, wy = wy }
  local d = self.drag
  if not d then return end
  if d.kind == "pan" then
    if d.gone then d.gone = d.gone + abs(dx) + abs(dy) end
    self:pan(-dx / self.z, -dy / self.z)
  elseif d.kind == "frog" then local p = self.game.player p:shift(dx / self.z, dy / self.z)
  else self:dragTo(x, y) end
end

-- ends what is being dragged
function Editor:stop()
  local d = self.drag
  self.drag = nil
  if d and d.spot and d.spot[1] and d.gone < 4 then self:addScreen(d.spot[1], d.spot[2]) end -- a click, not a pull
  if not d or d.kind == "pan" or d.kind == "frog" or d.kind == "box" then return end
  if d.why then self:say(d.why) end
  if self.edit:commit() then self.warned = nil end
end
function Editor:released() self:stop() end

function Editor:wheel(x, y)
  if self.mouse and self.mouse.wx >= love.graphics.getWidth() - WIDE then self.scroll = self.scroll - y * 30
  elseif self.mouse then self:zoomTo(self.z * 1.12 ^ y, self.mouse.x, self.mouse.y) end
end

---------------------------------------------------------------- keys and buttons

function Editor:back(redo)
  self:stop()
  local ok, def = self.edit[redo and "redo" or "undo"](self.edit)
  self.picked, self.area = nil, nil
  if not ok then self:say(redo and "Nothing to do again." or "Nothing to undo.") return end
  self:sync()
  local where = def and " in " .. (def.title ~= "" and def.title or def.id) or ""
  self:say((redo and "Done again" or "Undone") .. where .. ".", true)
end

-- a step of one art pixel, or of a whole square where it can't stand between them
function Editor:push(dx, dy)
  local t, e, a = self.picked, self.edit, self.area
  if a and not self.drag then return self:change(function() return e:reshape(a, a.X + dx, a.Y + dy) end) end
  if not t or self.drag then return end
  local x, y = dx * 2, dy * 2
  local how = require("libs.nudge").HOW[t.ch]
  if how ~= "any" then y = dy * CELL if not how then x = dx * CELL end end
  self:change(function() return e:move(t, t.def, t.x + x, t.y + y) end)
end

-- one step done at once. fn returns what is picked after it, or nil and why it can't be
function Editor:change(fn)
  local e = self.edit
  e:begin()
  local new, why = fn()
  if new then
    local ok
    ok, why = self:sync()
    if ok then self.picked, self.area = not new.X and new or nil, new.X and new or nil else e:rollback() self:sync() new = nil end
  end
  if not new and why then self:say(why) end
  if e:commit() then self.warned = nil end
  return new
end

function Editor:erase()
  local t, e, a = self.picked, self.edit, self.area
  if self.drag or not t and not a then return end
  local gone = self:change(function()
    if a then return e:reshape(a, a.X, a.Y, 0, 0) end
    local ok, why = e:remove(t)
    return ok and t, why
  end)
  if gone then self.picked, self.area = nil, nil end
end

local ARROWS = { left = { -1, 0 }, right = { 1, 0 }, up = { 0, -1 }, down = { 0, 1 } }
-- whether the key was the editor's: all are, but for those of the debug tools
function Editor:pressedKey(key)
  local cmd = love.keyboard.isDown("lgui", "rgui", "lctrl", "rctrl")
  if key == "-" or key == "kp-" then self:zoomTo(self.z / 1.3)
  elseif key == "=" or key == "+" or key == "kp+" then self:zoomTo(self.z * 1.3)
  elseif key == "0" or key == "kp0" then self:whole()
  elseif cmd and key == "z" then self:back(love.keyboard.isDown("lshift", "rshift"))
  elseif cmd and key == "y" then self:back(true)
  elseif cmd and key == "s" then self:save()
  elseif cmd then return true
  elseif ARROWS[key] then self:push(unpack(ARROWS[key]))
  elseif key == "backspace" or key == "delete" then self:erase()
  elseif key == "escape" then
    if self.tool or self.picked or self.area then self.tool, self.picked, self.area = nil, nil, nil else self:play() end
  elseif key == "space" then
    local m = self.mouse
    local def, x, y
    if m and m.wx < love.graphics.getWidth() - WIDE then def, x, y = self:point(m.x, m.y) end
    if def then self:play(def, x, y) else self:say("Point at where the frog should start.") end
  elseif key == "g" then self.grid = not self.grid
  elseif key == "q" then self.snap = self.snap % #SNAPS + 1
  elseif key == "e" then self.tool = nil
  elseif key == "j" then
    local m = self.mouse
    local def, x, y
    if m then def, x, y = self:point(m.x, m.y) end
    self.reach = def and surface(self, def, x, y)
    if not self.reach then self:say("Point at ground or a platform and press J to see how far a jump from there goes.") end
  end
  return key ~= "f1"
end

-- into the files, those of every level that was changed. Where the file has other letters in a screen than when it was read, somebody else has worked on
-- it: that is only written over when asked twice
function Editor:save()
  self:stop()
  local wrote, asked = 0, self.sure
  self.sure = nil
  for name, e in pairs(self.levels) do
    local changes, n = e:changes()
    if n > 0 then
      local path = love.filesystem.getSource() .. "/maps/" .. name .. "/layout.lua"
      local file, text = io.open(path, "rb"), e.text
      if file then text = file:read("*a") file:close()
      elseif not text then self:say("Can't save: this copy of the game has no level files beside it.") return end
      local ok, now, byId = pcall(LayoutFile.read, text)
      if not ok then self:say("Can't save: the level file has a mistake in it. " .. tostring(now)) return end
      for id in pairs(changes) do
        local new = changes[id] and changes[id].new
        if new and byId[id] or not new and not byId[id] or not new and not asked and not LayoutFile.same(byId[id], e.saved[id]) then
          self.sure = not new and byId[id] ~= nil
          self:say(("The file of %s was changed outside the game since it was opened, in screen %s too. Press Save again to put your version there."):format(name, id))
          return
        end
      end
      local new
      ok, new = pcall(LayoutFile.rewrite, text, changes)
      if not ok then self:say("Not saved: " .. tostring(new)) return end
      love.filesystem.createDirectory("level-backups")
      if file then love.filesystem.write(("level-backups/%s-%s.lua"):format(name, os.date("%Y-%m-%d-%H%M%S")), text) -- as it was
      else Sketch.folder(path:match("^(.*)/")) end
      local out, why = io.open(path, "wb")
      if not out then self:say("Can't write the level file: " .. tostring(why)) return end
      local written = out:write(new)
      if not (out:close() and written) then self:say("The level file could not be written completely. As it was, it is in level-backups in the game's save folder.") return end
      e:markSaved(changes)
      e.text = nil
      wrote = wrote + n
    end
  end
  self:say(wrote == 0 and "Nothing has changed since it was last saved." or ("Saved %d screen%s."):format(wrote, wrote == 1 and "" or "s"), true)
end

---------------------------------------------------------------- drawing over the picture

-- how far the frog's front foot gets in a full running jump, from the ends of a surface: whatever its top is under the line can be landed on
function Editor.arc(steps)
  local T, dt = Player.T, 1 / 60
  local x, y, vy, points = 25, 0, -T.jumpVel, { 25, 0 }
  for _ = 1, steps or 60 do
    local g = vy > 0 and T.fallGravity or T.gravity * (abs(vy) < T.apexThreshold and T.apexMult or 1)
    vy = min(vy + g * dt, T.maxFall)
    x, y = x + T.runSpeed * dt, y + vy * dt
    points[#points + 1], points[#points + 2] = x, y
  end
  return points
end

-- From far away every pane is a picture that was made of it once, and again when something in or beside it has changed; a few at a time
local BUDGET = 0.008 -- seconds of a frame for that

function Editor:inView()
  local g, z = self.game, self.z
  local p, list = g.pane(), {}
  local x0, y0 = floor(g.cam.x), floor(g.cam.y)
  for _, q in pairs(g.room().panes) do
    local ox, oy = (q.gx - p.gx) * PW, (q.gy - p.gy) * PH
    if ox < x0 + PW / z and ox + PW > x0 and oy < y0 + PH / z and oy + PH > y0 then list[#list + 1] = { pane = q, ox = ox, oy = oy } end
  end
  return list
end

-- whether a pane's picture is still what it was made of; else what it would be made of now
local function madeOf(room, p, sharp, was)
  local now, same, n = { p.frontImg, p.painted or false, sharp }, was ~= nil, 3
  for dy = -1, 1 do for dx = -1, 1 do
    local q = room:neighbour(p, dx, dy)
    now[n + 1], now[n + 2] = q and q.def.rows or false, q and q.def.nudges or false
    n = n + 2
  end end
  for i = 1, n do same = same and was[i] == now[i] end
  return same, now
end

function Editor:drawFar()
  local lg, g = love.graphics, self.game
  if self:sketching() then -- shapes are quick to draw at any size
    local list = self:inView()
    lg.push()
    lg.scale(self.z)
    lg.translate(-floor(g.cam.x), -floor(g.cam.y))
    g.boxes(list)
    g.player:draw()
    lg.pop()
    return self:draw(list)
  end
  local room, list, sharp, seen = g.room(), self:inView(), self.z * self.k > 0.5, {}
  local from, made, late = love.timer.getTime(), 0, {}
  local function make(n, now)
    local p = n.pane
    local size, old = sharp and 1 or 0.5, self.portraits[p]
    if old and old.size ~= size then old.img:release() old = nil end
    if not old then
      old = { img = lg.newCanvas(PW * size, PH * size, { mipmaps = "auto" }), size = size }
      old.img:setMipmapFilter("linear")
      self.portraits[p] = old
    end
    lg.push("all")
    lg.reset()
    lg.setCanvas(old.img)
    lg.clear(0, 0, 0, 1)
    lg.scale(size)
    g.portrait(p)
    lg.pop()
    old.of, made = now, made + 1
  end
  local function time() return made == 0 or love.timer.getTime() - from < BUDGET end
  for _, n in ipairs(list) do -- first those that were changed themselves
    local p, was = n.pane, self.portraits[n.pane]
    seen[p] = true
    if p.frontImg then
      local same, now = madeOf(room, p, sharp, was and was.of)
      if not same then
        if (not was or was.of[12] ~= p.def.rows or was.of[13] ~= p.def.nudges) and time() then make(n, now) else late[#late + 1] = { n, now } end
      end
    end
  end
  for _, l in ipairs(late) do if time() then make(l[1], l[2]) end end
  if sharp then for p, o in pairs(self.portraits) do if not seen[p] then o.img:release() self.portraits[p] = nil end end end -- large ones only of what is seen
  lg.push()
  lg.scale(self.z)
  lg.translate(-floor(g.cam.x), -floor(g.cam.y))
  for _, n in ipairs(list) do
    local o = self.portraits[n.pane]
    lg.setColor(1, 1, 1)
    if o then lg.draw(o.img, n.ox, n.oy, 0, 1 / o.size)
    else -- not there yet: its wood
      lg.setColor(0.1, 0.16, 0.17) lg.rectangle("fill", n.ox, n.oy, PW, PH)
      lg.setColor(0.36, 0.25, 0.22)
      for r, row in ipairs(n.pane.def.rows) do for a, b in row:gmatch("()#+()") do lg.rectangle("fill", n.ox + (a - 1) * CELL, n.oy + (r - 1) * CELL, (b - a) * CELL, CELL) end end
    end
  end
  lg.setColor(1, 1, 1)
  g.player:draw()
  lg.pop()
  self:draw(list)
end

local LABEL = { P = "start", K = "boss", X = "way down", Z = "way down", ["5"] = "door", ["6"] = "caged light", C = "his cage", J = "tied door", D = "dead lantern", ["*"] = "mayfly" }

-- What a screen is for, on it, under its name: goals.lua beside the layout. Seen from so far away that it would cover the screen, it is shown
-- by itself for the one under the mouse
local LINE, MOST = 15, 0.42 -- so much of a screen at most
function Editor:drawGoal(n, text)
  local goal, z, lg = self.edit.goals[n.pane.def.id], self.z, love.graphics
  if not goal then return end
  local wide = math.min(420, PW * z - 16)
  local _, lines = self.small:getWrap(goal, math.max(40, wide))
  if #lines * LINE + 22 > PH * z * MOST then self.farGoals = true return end
  local w = 0
  for _, l in ipairs(lines) do w = math.max(w, self.small:getWidth(l)) end
  lg.setColor(0, 0, 0, 0.72) lg.rectangle("fill", 5 / z, 22 / z, (w + 8) / z, (#lines * LINE + 4) / z, 3 / z, 3 / z)
  lg.setColor(PALE)
  for i, l in ipairs(lines) do text(l, 9 / z, (24 + (i - 1) * LINE) / z) end
end
function Editor:drawGoalAtMouse(near)
  local m, z, lg = self.mouse, self.z, love.graphics
  if not self.farGoals or not m or self.drag or m.wx and m.wx >= lg.getWidth() - WIDE then return end
  local x, y = m.x / z + self.game.cam.x, m.y / z + self.game.cam.y
  for _, n in ipairs(near) do
    local goal = x >= n.ox and x < n.ox + PW and y >= n.oy and y < n.oy + PH and self.edit.goals[n.pane.def.id]
    if goal then
      local head = n.pane.def.id .. "  " .. n.pane.title
      local _, lines = self.small:getWrap(goal, 300)
      table.insert(lines, 1, head)
      local w = 0
      for _, l in ipairs(lines) do w = math.max(w, self.small:getWidth(l)) end
      local bx, by, h = math.max(4, math.min(m.x + 16, PW - w - 20)), m.y + 18, #lines * LINE + 10
      if by + h > PH then by = m.y - h - 8 end
      lg.setColor(0, 0, 0, 0.9) lg.rectangle("fill", bx, by, w + 16, h, 4, 4)
      for i, l in ipairs(lines) do lg.setColor(i == 1 and GOLD or PALE) lg.print(l, bx + 8, by + 5 + (i - 1) * LINE) end
    end
  end
end

-- where screens can be added, beside those of list, and the corners that take one away
function Editor:drawSpots(list, text)
  local lg, z, m = love.graphics, self.z, self.mouse
  local over = m and m.wx < lg.getWidth() - WIDE and not self.drag
  local hx, hy
  if over then hx, hy = self:spotAt(m.x, m.y) end
  local seen, label = {}, "+  add a screen"
  for _, n in ipairs(list) do
    for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
      local gx, gy = n.pane.gx + d[1], n.pane.gy + d[2]
      if not seen[gx .. "," .. gy] and self.edit:canAdd(gx, gy) then
        seen[gx .. "," .. gy] = true
        local x, y, on = n.ox + d[1] * PW, n.oy + d[2] * PH, gx == hx and gy == hy
        if on then lg.setColor(1, 1, 1, 0.07) lg.rectangle("fill", x, y, PW, PH) end
        lg.setColor(1, 1, 1, on and 0.8 or 0.4)
        lg.rectangle("line", x + 6 / z, y + 6 / z, PW - 12 / z, PH - 12 / z)
        -- beside the screen it belongs to, so that it is seen although most of the place isn't
        local w, h = self.small:getWidth(label) / z, self.small:getHeight() / z
        text(label, d[1] > 0 and x + 16 / z or d[1] < 0 and x + PW - w - 16 / z or x + (PW - w) / 2, d[2] > 0 and y + 14 / z or d[2] < 0 and y + PH - h - 14 / z or y + (PH - h) / 2)
      end
    end
  end
end

function Editor:draw(near)
  if not self.open then return end
  local lg, g = love.graphics, self.game
  self.small = self.small or lg.newFont(12)
  lg.setFont(self.small)
  lg.push("all")
  local z = self.z
  lg.scale(z)
  lg.translate(-floor(g.cam.x), -floor(g.cam.y))
  local function text(s, x, y) lg.print(s, x, y, 0, 1 / z) end -- as large as ever
  local function at(def) return (def.gx - g.pane().gx) * PW, (def.gy - g.pane().gy) * PH end
  lg.setLineWidth(1 / z)
  self.farGoals = false
  if self:sketching() then self:drawSpots(near, text) end
  for _, n in ipairs(near) do
    lg.push()
    lg.translate(n.ox, n.oy)
    if self.grid then
      local step = z > 0.45 and 1 or 5
      if z > 0.15 then for i = step, COLS - 1, step do lg.setColor(1, 1, 1, i % 5 == 0 and 0.14 or 0.06) lg.line(i * CELL + 0.5, 0, i * CELL + 0.5, PH) end
      for i = step, ROWS - 1, step do lg.setColor(1, 1, 1, i % 5 == 0 and 0.14 or 0.06) lg.line(0, i * CELL + 0.5, PW, i * CELL + 0.5) end end
    end
    lg.setColor(GOLD[1], GOLD[2], GOLD[3], 0.5) lg.rectangle("line", 0.5, 0.5, PW - 1, PH - 1)
    text(z > 0.25 and n.pane.def.id .. "  " .. n.pane.title or n.pane.def.id, 8 / z, 6 / z)
    self:drawGoal(n, text)
    if self:sketching() and self:far() then
      local s, x = CROSS / z, PW - CROSS / z
      lg.setColor(0, 0, 0, 0.5) lg.rectangle("fill", x, 0, s, s)
      lg.setColor(PALE)
      lg.line(x + s * 0.3, s * 0.3, x + s * 0.7, s * 0.7) lg.line(x + s * 0.7, s * 0.3, x + s * 0.3, s * 0.7)
    end
    for r, row in ipairs(n.pane.def.rows) do for c in row:gmatch("()7") do
      lg.setColor(0.7, 0.45, 1, 0.35) lg.rectangle("fill", (c - 1) * CELL, (r - 1) * CELL, CELL, CELL)
    end end
    for _, t in ipairs(self.edit:things(n.pane.def)) do if LABEL[t.ch] and (z > 0.6 or t.ch == "P") then
      lg.setColor(0, 0, 0, 0.6) lg.rectangle("fill", t.x - 8, t.y - 2, (self.small:getWidth(LABEL[t.ch]) + 8) / z, 16 / z, 3 / z, 3 / z)
      lg.setColor(PALE) text(LABEL[t.ch], t.x - 8 + 4 / z, t.y - 2)
    end end
    lg.pop()
  end
  -- how far a jump goes: from what was asked with J, and from the platform that is picked
  local from = { self.reach }
  local t = self.picked
  if t and ("=laetbpnNud"):find(t.ch, 1, true) then from[#from + 1] = { def = t.def, x0 = t.x, x1 = t.x + t.w * CELL, y = t.y } end
  self.arcPoints = Editor.arc()
  for i, s in ipairs(from) do
    lg.push()
    lg.translate(at(s.def))
    lg.setColor(i == 1 and self.reach and { 0.5, 0.95, 1, 0.9 } or { 0.5, 0.95, 1, 0.45 })
    for d = -1, 1, 2 do
      for k = 1, #self.arcPoints - 3, 4 do
        local a, x = self.arcPoints, d > 0 and s.x1 or s.x0
        lg.line(x + d * a[k], s.y + a[k + 1], x + d * a[k + 2], s.y + a[k + 3])
      end
    end
    lg.pop()
  end
  -- what the mouse is over, and what is picked
  local m = self.mouse
  local over = m and m.wx and m.wx < lg.getWidth() - WIDE
  local def, x, y
  if over then def, x, y = self:point(m.x, m.y) end
  local function outline(o, color, a)
    lg.push()
    lg.translate(at(o.def))
    lg.setColor(color[1], color[2], color[3], a)
    lg.rectangle("line", o.x - 1.5, o.y - 1.5, o.w * CELL + 3, (o.ch == "=" and 20 or o.h * CELL) + 3, 3, 3)
    lg.pop()
  end
  local function frame(a, color, alpha, fill)
    lg.push()
    lg.translate(-g.pane().gx * PW, -g.pane().gy * PH)
    lg.setColor(color[1], color[2], color[3], fill) lg.rectangle("fill", a.X * CELL, a.Y * CELL, a.W * CELL, a.H * CELL)
    lg.setColor(color[1], color[2], color[3], alpha) lg.rectangle("line", a.X * CELL, a.Y * CELL, a.W * CELL, a.H * CELL)
    lg.pop()
  end
  local side -- of the picked wood, which the mouse has or would take hold of
  if self.drag then side = self.drag.kind == "edge" and self.drag.side
  elseif def and not self.tool then
    local dx, dy = self:edgeAt(self:world(m.x, m.y))
    side = dx and { dx, dy }
  end
  if self.area then
    local a = self.area
    lg.setLineWidth(2 / z)
    frame(a, GOLD, 1, a.ch and 0.1 or 0.14)
    if side then
      lg.setLineWidth(6 / z)
      local ax, ay = (a.X - g.pane().gx * COLS) * CELL, (a.Y - g.pane().gy * ROWS) * CELL
      local x0, y0 = ax + (side[1] > 0 and a.W * CELL or 0), ay + (side[2] > 0 and a.H * CELL or 0)
      lg.setColor(GOLD) lg.line(x0, y0, x0 + (side[1] == 0 and a.W * CELL or 0), y0 + (side[2] == 0 and a.H * CELL or 0))
    end
    lg.setLineWidth(1 / z)
  end
  if def and not self.drag and not side then
    local h = self.edit:hit(def, x, y)
    local piece = not h and not self.tool and self.edit:piece(def, floor(x / CELL), floor(y / CELL))
    if h then outline(h, PALE, 0.8)
    elseif piece then frame(piece, PALE, 0.6, 0.06)
    elseif self.tool then
      local w, high = self.tool[4] or 1, self.tool[5] or 1
      lg.push()
      lg.translate(at(def))
      lg.setColor(GOLD[1], GOLD[2], GOLD[3], 0.8)
      if Edit.PAINT[self.tool[1]] then lg.rectangle("line", floor(x / CELL) * CELL + 0.5, floor(y / CELL) * CELL + 0.5, CELL, CELL)
      else lg.rectangle("line", self:snapped(x - w * CELL / 2) + 0.5, self:snapped(y - (self.tool[1] == "=" and 6 or high * CELL / 2)) + 0.5, w * CELL, self.tool[1] == "=" and 12 or high * CELL) end
      lg.pop()
    end
  end
  if t then
    outline(t, GOLD, 1)
    if t.ch == "=" then
      lg.push()
      lg.translate(at(t.def))
      lg.setColor(GOLD)
      for _, ex in ipairs({ t.x, t.x + t.w * CELL }) do lg.rectangle("fill", ex - 4, t.y + 2, 8, 14, 2, 2) end
      lg.pop()
    end
  end
  lg.pop()
  self:drawGoalAtMouse(near)
  local note = self.drag and self.drag.why and { text = self.drag.why, t = 1 } or self.note
  if note then
    local wide, lines = self.small:getWrap(note.text, 640)
    local high = #lines * self.small:getHeight() + 14
    lg.setColor(0.05, 0.07, 0.08, 0.9 * min(1, note.t * 2)) lg.rectangle("fill", (PW - wide) / 2 - 14, 34, wide + 28, high, 5, 5)
    local c = note.good and PALE or GOLD
    lg.setColor(c[1], c[2], c[3], min(1, note.t * 2)) lg.printf(note.text, (PW - wide) / 2, 41, wide + 1, "center")
  end
  lg.setColor(1, 1, 1)
end

---------------------------------------------------------------- the list beside the picture

-- a picture of a thing: a pane with nothing but it, drawn small
local function picture(self, it)
  local g, lg = self.game, love.graphics
  local ch, w, h = it[1], it[4] or 1, it[5] or 1
  local hangs, rows = it.on == "ceiling", {}
  local c0, r0 = 13, ch == ":" and 5 or hangs and 9 or 14 - h
  for r = 0, ROWS - 1 do
    local row = {}
    for c = 0, COLS - 1 do
      local here = c >= c0 and c < c0 + w and r >= r0 and r < r0 + h
      row[c + 1] = here and ch or (r == 14 and not hangs or r <= 4 or it.on == "left" and c == c0 - 1 and r > 4 or it.on == "right" and c == c0 + w and r > 4) and "#" or "."
    end
    rows[r + 1] = table.concat(row)
  end
  if ch == "v" then rows[9] = ("#"):rep(COLS) end
  local size = TILE - 8
  local canvas = lg.newCanvas(size * 2, size * 2)
  lg.push("all")
  lg.reset()
  lg.setCanvas(canvas)
  local cx, cy = (c0 + w / 2) * CELL, (r0 + h / 2) * CELL - (hangs and 0 or 8)
  if ch == "S" then cy = cy - 40 end
  local k = size * 2 / (ch == "S" and 150 or max(76, w * CELL + 24, h * CELL + 40))
  lg.translate(size, size) lg.scale(k) lg.translate(-cx, -cy)
  if self:sketching() then
    local p = g.sample(rows)
    Sketch.draw(p)
    for _, e in ipairs(p.enemies) do e.appear = 0 if ch == "*" then e.mode, e.since = "hang", 1 elseif ch == "/" then e.mode = "climb" end lg.setColor(1, 1, 1) e:draw() end
  elseif ch == "#" or ch == "7" then
    lg.setColor(0.36, 0.25, 0.22) lg.rectangle("fill", cx - 24, cy - 24, 48, 48)
    lg.setColor(0.5, 0.36, 0.3) lg.rectangle("fill", cx - 24, cy - 24, 48, 6)
    if ch == "7" then lg.setColor(0.7, 0.45, 1, 0.45) lg.rectangle("fill", cx - 24, cy - 24, 48, 48) end
  else
    local ok, why = pcall(function()
      local p = g.sample(rows)
      Decor.draw(p.decor, "under", p.solids)
      p.toys:draw()
      for _, o in ipairs(p.movers) do o:draw() end
      for _, b in ipairs(p.blades) do if ch == "j" then b.t = 0 end b:draw() end
      for _, l in ipairs(p.lanterns) do l:draw() end
      for _, s in ipairs(p.shrines) do s:draw() end
      for _, e in ipairs(p.enemies) do e.appear = 0 if ch == "*" then e.mode, e.since = "hang", 1 elseif ch == "/" then e.mode = "climb" end lg.setColor(1, 1, 1) e:draw() end
      p.toys:draw(true)
    end)
    if not ok then it.failed = why end
  end
  lg.pop()
  return canvas
end

-- the tiles and titles: { it or title, x, y }, and how high all of it is
function Editor:list()
  local water = self.game.room().waterY
  if self.items and self.water == water then return self.items, self.high end
  local out, y = {}, 0
  for _, group in ipairs(self:sketching() and SKETCH or GROUPS) do
    out[#out + 1] = { title = group[1], x = 8, y = y }
    y = y + 22
    local i = 0
    for _, it in ipairs(group[2]) do if it.needs ~= "water" or water then
      out[#out + 1] = { it = it, x = 8 + i % ACROSS * TILE, y = y + floor(i / ACROSS) * TILE }
      i = i + 1
    end end
    y = y + math.ceil(i / ACROSS) * TILE + 6
  end
  self.items, self.high, self.water = out, y, water
  return out, y
end

local function buttons(self, h)
  return {
    { "Pick and move (E)", 8, 30, WIDE - 16, function() self.tool = nil end, not self.tool },
    { "-", 8, h - 162, 36, function() self:zoomTo(self.z / 1.3) end }, { ("%d%%"):format(floor(self.z * 100 + 0.5)), 50, h - 162, 58, function() self:zoomTo(1) end },
    { "+", 114, h - 162, 36, function() self:zoomTo(self.z * 1.3) end, self.z < 1 },
    { self:far() and "Close up (0)" or "Whole level (0)", 156, h - 162, 108, function() self:whole() end },
    { "Placing: " .. SNAPS[self.snap][2] .. " (Q)", 8, h - 134, WIDE - 16, function() self.snap = self.snap % #SNAPS + 1 end },
    { "Undo", 8, h - 106, 80, function() self:back() end, #self.edit.past > 0 }, { "Redo", 96, h - 106, 80, function() self:back(true) end, #self.edit.future > 0 },
    { "Grid (G)", 184, h - 106, 80, function() self.grid = not self.grid end, self.grid },
    { "Save", 8, h - 78, 124, function() self:save() end, select(2, self.edit:changes()) > 0 }, { "Play (F5)", 140, h - 78, 124, function() self:play() end, true },
  }
end

function Editor:tileAt(x, y)
  local h = love.graphics.getHeight()
  if y < HEAD or y >= h - FOOT then return end
  y = y - HEAD + self.scroll
  for _, o in ipairs(self:list()) do if o.it and x >= o.x and x < o.x + TILE and y >= o.y and y < o.y + TILE then return o.it end end
end

function Editor:pressedList(x, y)
  for _, b in ipairs(buttons(self, love.graphics.getHeight())) do
    if x >= b[2] and x < b[2] + b[4] and y >= b[3] and y < b[3] + 24 then b[5]() return end
  end
  local it = self:tileAt(x, y)
  if it then self.tool, self.picked, self.area = self.tool ~= it and it or nil, nil, nil end
end

function Editor:drawList()
  if not self.open then return end
  local lg = love.graphics
  local w, h = lg.getDimensions()
  self.small = self.small or lg.newFont(12)
  lg.push("all")
  lg.setFont(self.small)
  lg.translate(w - WIDE, 0)
  lg.setColor(0.07, 0.09, 0.1) lg.rectangle("fill", 0, 0, WIDE, h)
  lg.setColor(GOLD) lg.print("Level editor", 12, 9)
  lg.setColor(DIM) lg.printf(self.edit.name, 0, 9, WIDE - 12, "right")
  local mx, my = self.mouse and self.mouse.wx and self.mouse.wx - (w - WIDE) or -1, self.mouse and self.mouse.wy or -1
  local room = h - HEAD - FOOT
  local items, high = self:list()
  self.scroll = max(0, min(self.scroll, high - room))
  local over = mx >= 0 and self:tileAt(mx, my)
  self.pictures = self.pictures or {}
  local look = self.game.pane().look -- things look different from place to place
  if self.pictureLook ~= look then self.pictures, self.pictureLook = {}, look end
  local made = 0
  lg.setScissor(w - WIDE, HEAD, WIDE, max(0, room))
  for _, o in ipairs(items) do
    local y = HEAD + o.y - self.scroll
    if y > HEAD - TILE and y < h - FOOT then
      if o.title then lg.setColor(DIM) lg.print(o.title, o.x + 2, y + 5)
      else
        local on = self.tool == o.it
        if not self.pictures[o.it] and made < 2 then self.pictures[o.it], made = picture(self, o.it), made + 1 end -- a few in a frame, so that it opens at once
        lg.setColor(on and { 0.3, 0.25, 0.12 } or over == o.it and { 0.17, 0.22, 0.23 } or { 0.12, 0.155, 0.165 }) lg.rectangle("fill", o.x + 2, y + 2, TILE - 4, TILE - 4, 4, 4)
        lg.setColor(1, 1, 1)
        if self.pictures[o.it] then lg.draw(self.pictures[o.it], o.x + 4, y + 4, 0, 0.5) end
        if on then lg.setColor(GOLD) lg.rectangle("line", o.x + 2.5, y + 2.5, TILE - 5, TILE - 5, 4, 4) end
      end
    end
  end
  lg.setScissor()
  if high > room then lg.setColor(DIM) lg.rectangle("fill", WIDE - 5, HEAD + room * self.scroll / high, 3, room * room / high) end
  lg.setColor(0.1, 0.13, 0.14) lg.rectangle("fill", 0, h - FOOT, WIDE, FOOT)
  local it = over or self.tool
  lg.setColor(it and PALE or DIM)
  lg.printf(it and it[2] or "Drag things and walls to move them.", 12, h - FOOT + 6, WIDE - 24)
  lg.setColor(DIM)
  lg.printf(it and it[3] or "Drag a picked wall's edge to make it longer or thicker. Shift and drag: a box around more.", 12, h - FOOT + 22, WIDE - 24)
  for _, b in ipairs(buttons(self, h)) do
    local inside = mx >= b[2] and mx < b[2] + b[4] and my >= b[3] and my < b[3] + 24
    lg.setColor(inside and { 0.22, 0.28, 0.29 } or { 0.17, 0.22, 0.23 }) lg.rectangle("fill", b[2], b[3], b[4], 24, 3, 3)
    lg.setColor(b[6] == false and DIM or inside and GOLD or PALE) lg.printf(b[1], b[2], b[3] + 5, b[4], "center")
  end
  lg.setColor(DIM) lg.printf("W A S D: look around, wheel: zoom\nSpace: play from the mouse\nJ: how far a jump goes from there", 12, h - 49, WIDE - 16)
  lg.pop()
  lg.setColor(1, 1, 1)
end

return Editor

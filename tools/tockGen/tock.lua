-- Tock, the Doorkeeper: an old click beetle in bark plates, facing right with his feet on y = 0. o: rot (pi = on his
-- back, with legsUp), cy (how high the body rides), plates (0-3), claw (0..1, a front leg raised), arch (-1..1, the
-- click beetle's snap), bow and droop (head and feelers sinking), step (0..1, where in a running stride he is),
-- kick (-1..1, legs flailing while on his back), tuck (legs folded in the air), dead
local Kit = require("bugKit")
local OUT = "#0b0906"
local SHELL = { "#1c120c", "#2b1b11", "#402818", "#5d3a21", "#80522e", "#b07a45" }
local PRO = { "#1a100b", "#2f1d12", "#4a2d1a", "#6d4526", "#996637", "#c8935a" }
local BARK = { "#2a241c", "#40382b", "#5b503d", "#7a6c52", "#9b8c6c", "#b9ab88" }
local MOSS = { "#2a4f42", "#3b6a55", "#58906f", "#7cb48c" }
local LEG = { "#1d130d", "#332116", "#503421", "#744d30" }
local FAR = { "#130d09", "#1d130d", "#281a11", "#332116" }
local BELLY = { "#3a2619", "#54382a", "#75533a", "#96704e" }
local ROPE, POD = "#b7a273", { "#5a3414", "#8f5520", "#c8812f", "#efb45a" }
return function(o)
  local b = Kit.cell(240, 132, 114, 112)
  local R, cy0 = o.rot or 0, o.cy or -34
  local c, s = math.cos(R), math.sin(R)
  local function T(x, y) return { x * c - y * s, cy0 + x * s + y * c } end
  local function ell(x, y, rx, ry, ramp, e) e = e or {} e.rot = (e.rot or 0) + R local p = T(x, y) b:ellipse(p[1], p[2], rx, ry, ramp, e) end
  local arch = o.arch or 0
  local n = 0
  local function leg(hx, kx, ky, fx, fy, far, w)
    w = w or 1
    n = n + 1
    if o.step then -- a stride: three legs swing while the other three stand
      local a = (o.step + (n % 2) * 0.5) * math.pi * 2
      local lift = math.max(0, math.sin(a)) * 9
      fx, fy, kx = fx + math.cos(a) * 13, -lift, kx + math.cos(a) * 6
      local h, k = T(hx, 8), T(kx, ky)
      b:stroke({ h, k }, { 4.2 * w, 3 * w }, far and FAR or LEG)
      b:stroke({ k, { fx, fy } }, { 2.6 * w, 1.6 * w }, far and FAR or LEG)
      b:stroke({ { fx, fy }, { fx + 5, fy } }, { 1.6, 0.9 }, far and FAR or LEG)
      return
    end
    if o.tuck then fx, fy, kx, ky = hx - 4, 17, hx + (hx > 0 and 9 or -9), 20 end
    if o.kick then local d = (n % 2 == 0 and 1 or -1) * o.kick kx, fx, fy = kx + d * 4, fx + d * 10, fy + d * 3 end
    local h, k, f = T(hx, 8), T(kx, ky), T(fx, fy)
    if not o.legsUp and not o.tuck then f = { fx, 0 } end
    b:stroke({ h, k }, { 4.2 * w, 3 * w }, far and FAR or LEG)
    b:stroke({ k, f }, { 2.6 * w, 1.6 * w }, far and FAR or LEG)
    if not o.legsUp and not o.tuck then b:stroke({ f, { f[1] + 5, f[2] } }, { 1.6, 0.9 }, far and FAR or LEG)
      for i = 1, 3 do local t = i / 4 b:set(k[1] + (f[1] - k[1]) * t - 3, k[2] + (f[2] - k[2]) * t, (far and FAR or LEG)[3]) end end
  end
  local up = o.legsUp
  if up then
    leg(-38, -46, 24, -32, 36, true) leg(-12, -16, 26, -2, 38, true) leg(30, 34, 25, 24, 37, true)
  else leg(-34, -42, 0, -50, 0, true) leg(-4, -2, -2, 4, 0, true) leg(38, 50, 2, 56, 0, true) end
  -- abdomen and wing cases: long, tapering to the tail
  ell(-22, 6, 44, 13, BELLY, { color = function(lx) if (lx + 100) % 9 < 1.4 then return BELLY[1] end end })
  ell(-24, -2 + arch * 2, 50, 21, SHELL, { seam = OUT, rot = arch * 0.12, color = function(lx, ly, nx, ny)
    if ly > 9 then return false end
    if ly > 7 then return SHELL[5] end
    local u = ly / math.sqrt(math.max(0.03, 1 - (lx / 50) ^ 2))
    for _, g in ipairs({ -3, -8.5, -13.5, -17.5 }) do if math.abs(u - g) < 0.8 then return Kit.tone(SHELL, nx, ny, -0.7) end end
  end })
  -- neck shield with the backward spine click beetles snap with
  local function pro()
    ell(38, 0 - arch * 8, 23, 20, PRO, { seam = OUT, rot = arch * 0.35, color = function(lx, ly, nx, ny)
      if ly > 13 then return false end
      if (lx * 7 + ly * 13) % 11 < 1 then return Kit.tone(PRO, nx, ny, -0.45) end
    end })
    local p, q = T(20, 9 - arch * 4), T(6, 13)
    b:stroke({ p, q }, { 4, 1 }, PRO)
  end
  pro()
  -- head: worn, a milky eye, comb feelers drooping
  local hx, hy = 61, 4 - arch * 16 + (o.bow or 0)
  local hp = T(hx, hy)
  local dir = up and -1 or 1
  for i, a in ipairs({ { 12, -20, 30, -20 }, { 16, -14, 36, -8 } }) do
    local p1, p2, p3 = T(hx + 4, hy - 8), T(hx + a[1], hy + a[2]), T(hx + a[3], hy + a[4] + (o.droop or 0))
    b:stroke({ p1, p2, p3 }, { 1.6, 1.3, 0.9 }, LEG, 0.2)
    for k = 1, 6 do local t = k / 7 local x, y = p2[1] + (p3[1] - p2[1]) * t, p2[2] + (p3[2] - p2[2]) * t
      b:line(x, y, x - 1, y + 4 * dir, LEG[4]) end
  end
  ell(hx, hy, 12, 11, PRO, { seam = OUT, bias = -0.15 })
  b:stroke({ T(hx + 8, hy + 5), T(hx + 16, hy + 7), T(hx + 17, hy + 12) }, { 3, 2, 1 }, LEG, 0.3)
  if o.dead then local e = T(hx + 3, hy - 1) b:line(e[1] - 3, e[2], e[1] + 3, e[2] + 1, "#0b0906")
  else ell(hx + 3, hy - 2, 4.3, 4.3, { "#6f7d7c", "#a5b5b2", "#d6e2dc", "#f4faf4" }) local e = T(hx + 4, hy - 2) b:set(e[1], e[2], "#8fa09d") b:set(e[1] + 1, e[2], "#8fa09d") end
  local br = T(hx - 2, hy - 8) -- a mossy brow
  for i = 0, 8 do b:set(br[1] + i, br[2] + math.floor(i * i / 24), MOSS[3]) b:set(br[1] + i, br[2] - 1 + math.floor(i * i / 24), MOSS[2]) end
  -- bark plates tied over the shell
  local plates = { { -50, -10, 22, 13, -0.34 }, { -20, -18, 23, 12, -0.05 }, { 12, -15, 20, 13, 0.22 } }
  for i = 1, o.plates or 0 do
    local p = plates[i]
    ell(p[1], p[2], p[3], p[4], BARK, { seam = OUT, rot = p[5], color = function(lx, ly, nx, ny)
      if ly > 6 + math.sin(lx * 1.3) * 1.5 then return false end
      local crack = (ly * 1.0 + math.sin(lx * 0.35 + i) * 2.2 + 40) % 5
      if crack < 1.1 then return Kit.tone(BARK, nx, ny, -0.8) end
      if ny < -0.6 and (lx * 5 + ly * 3) % 7 < 4 then return MOSS[2 + math.floor((lx + 50) % 3)] end
    end })
    for _, k in ipairs({ -0.55, 0.55 }) do
      local t1, t2 = T(p[1] + p[3] * k, p[2] - p[4] * 0.6), T(p[1] + p[3] * k - 1, p[2] + 14)
      b:stroke({ t1, t2 }, { 1.2, 1.2 }, { "#6b5d40", "#9c8a62", "#c7b483" })
    end
  end
  if up then
    leg(-30, -42, 26, -24, 40, false) leg(-4, -10, 28, 8, 42, false) leg(40, 46, 27, 34, 40, false)
  else
    leg(-28, -36, 0, -42, 0, false) leg(4, 8, 0, 14, 0, false)
    local k = o.claw or 0
    if k > 0 then -- the front leg raised, palm out
      local h, kn, f = T(42, 8), T(76, 12 - 16 * k), T(88, 2 - 48 * k)
      b:stroke({ h, kn }, { 4.4, 3 }, LEG, 0.2) b:stroke({ kn, f }, { 3, 2 }, LEG, 0.3)
      for _, a in ipairs({ -2.2, -1.57, -0.95 }) do b:stroke({ f, { f[1] + math.cos(a) * 10, f[2] + math.sin(a) * 10 } }, { 1.8, 0.8 }, LEG, 0.4) end
    else leg(44, 56, 0, 62, 0, false) end
  end
  -- the ring of seed-pod keys
  if o.keys ~= false then
    local k = T(22, 16)
    if up then k = { k[1] + 22, -4 } end
    for i = 0, 20 do local a = i / 20 * math.pi * 2 b:set(k[1] + math.cos(a) * 5, k[2] + math.sin(a) * 5, ROPE) end
    for i, d in ipairs({ -7, 0, 7 }) do b:line(k[1] + d * 0.5, k[2] + 5, k[1] + d, k[2] + 10, ROPE) b:ellipse(k[1] + d, k[2] + 14 + (i % 2) * 2, 2.6, 4.6, POD, { seam = OUT }) end
  end
  b:outline(OUT, 2)
  return b
end

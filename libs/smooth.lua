-- Finished pixel art that is drawn squashed or stretched. Taken as it is, whole rows of it would drop out or double, and come and go as
-- it gives. Here every pixel on the screen is mixed from the ones it covers, so that it changes evenly and keeps its edges.
-- Only for what gives for a moment: what moves is drawn anew in every pose (tools/spriteGen).
local Smooth = {}

local EFFECT = [[
  uniform vec2 size, scale; // of the picture, and how large it is drawn
  vec4 at4(Image t, vec2 p) { vec4 c = Texel(t, p / size); return vec4(c.rgb * c.a, c.a); }
  vec4 effect(vec4 color, Image t, vec2 at, vec2 screen) {
    vec2 p = at * size - 0.5, i = floor(p), f = clamp((p - i - 0.5) * scale + 0.5, 0.0, 1.0);
    i += 0.5;
    vec4 c = mix(mix(at4(t, i), at4(t, i + vec2(1.0, 0.0)), f.x), mix(at4(t, i + vec2(0.0, 1.0)), at4(t, i + vec2(1.0, 1.0)), f.x), f.y);
    return vec4(c.rgb / max(c.a, 0.001), c.a) * color;
  }]]
local shader

-- draw(...) with image drawn that much wider and taller. Whoever already draws with a shader of its own keeps it
function Smooth.draw(image, sx, sy, draw, ...)
  local lg = love.graphics
  sx, sy = math.abs(sx), math.abs(sy)
  if sx == 1 and sy == 1 or lg.getShader() then return draw(...) end
  shader = shader or lg.newShader(EFFECT)
  shader:send("size", { image:getDimensions() })
  shader:send("scale", { sx, sy })
  lg.setShader(shader)
  draw(...)
  lg.setShader()
end

return Smooth

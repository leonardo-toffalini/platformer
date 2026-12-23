-- Drags a picture out behind itself, in rough strokes as a brush would, for whoever is too fast to see.
local SIZE = 440 -- of the canvas: what is smeared fits in it turned any way
local shader, canvas -- made when first needed

-- draw() draws it around x, y; dx, dy: how far it is ahead of the end of the smear; seed: changes the strokes; light: what color it is drawn out into
return function(x, y, dx, dy, seed, draw, light)
  local lg = love.graphics
  shader = shader or lg.newShader([[
    extern vec2 go; // in pixels of the canvas
    extern number size, seed;
    extern vec3 light;
    vec4 effect(vec4 color, Image tex, vec2 uv, vec2 screen) {
      vec4 own = Texel(tex, uv);
      vec2 d = normalize(go);
      number stroke = floor(dot(uv * size, vec2(-d.y, d.x)) / 3.0);
      number reach = 0.3 + 0.7 * fract(sin(stroke * 12.9898 + seed) * 43758.5453);
      vec4 behind = vec4(0.0);
      for (int i = 1; i <= 16; i++) {
        number f = float(i) / 16.0;
        vec4 c = Texel(tex, uv + go / size * f * reach);
        if (c.a > 0.6) {
          behind = vec4(mix(c.rgb, light, 0.15 + 0.35 * f), 1.0) * (1.0 - 0.75 * f);
          break;
        }
      }
      return (own + behind * (1.0 - own.a)) * color;
    }
  ]])
  canvas = canvas or lg.newCanvas(SIZE, SIZE)
  lg.push("all")
  lg.setCanvas(canvas)
  lg.clear(0, 0, 0, 0)
  lg.origin()
  lg.translate(SIZE / 2 - x, SIZE / 2 - y)
  draw()
  lg.pop()
  lg.push("all")
  lg.setBlendMode("alpha", "premultiplied")
  shader:send("go", { dx, dy })
  shader:send("size", SIZE)
  shader:send("light", light or { 0.95, 0.72, 0.38 })
  shader:send("seed", seed % 7)
  lg.setShader(shader)
  lg.draw(canvas, x - SIZE / 2, y - SIZE / 2)
  lg.pop()
end

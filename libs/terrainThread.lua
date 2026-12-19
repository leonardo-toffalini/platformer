-- paints the panes queued in its job channel, one after another (see libs/room.lua)
local jobs, done = ...
require("love.math")
require("love.image")
local Terrain = require("libs.terrain")
while true do
  local job = jobs:pop()
  if not job then break end
  local back, front = Terrain.paint(job)
  done:push({ id = job.id, back = back, front = front })
end

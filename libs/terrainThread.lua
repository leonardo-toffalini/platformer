-- paints the panes queued in its job channel, one after another (see libs/room.lua)
local jobs, done = ...
require("love.math")
require("love.image")
local Terrain = require("libs.terrain")
while true do
  local job = jobs:pop()
  if not job then break end
  local front, depths = Terrain.paint(job)
  local covers = {}
  if job.covered then
    job.rows = job.covered
    covers = Terrain.covers(job, front, (Terrain.paint(job, true)))
  end
  done:push({ id = job.id, depths = depths, front = front, covers = covers })
end

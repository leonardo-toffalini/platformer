-- paints the panes queued in its job channel, one after another (see libs/room.lua), or takes them as they were painted before
local jobs, done = ...
require("love.math")
require("love.image")
require("love.data")
require("love.filesystem")
local Terrain = require("libs.terrain")
local Scenery = require("libs.scenery")

local function paint(job)
  local front, depths = Terrain.paint(job)
  local covers = {}
  if job.covered then
    job.rows = job.covered
    covers = Terrain.covers(job, front, (Terrain.paint(job, true)))
  end
  return { depths = depths, front = front, covers = covers }
end

while true do
  local job = jobs:pop()
  if not job then break end
  local key = Scenery.key(job)
  local got = Scenery.load(job.file, key)
  local painted = not got
  got = got or paint(job)
  got.id = job.id
  done:push(got)
  if painted then Scenery.save(job.file, key, got) end -- after the push, as the game may be waiting for it
end

local Lobby = require(script.Parent.Lobby)
local PlayerService = require(script.Parent.PlayerService)
local RoundService = require(script.Parent.RoundService)

local world = Instance.new("Folder")
world.Name = "InfiniteRising"
world.Parent = workspace

local spawnPad = Lobby.build(world)
PlayerService.start(spawnPad)
RoundService.run(world)

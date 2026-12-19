local Lobby = require(script.Parent.Lobby)
local DataService = require(script.Parent.DataService)
local Commerce = require(script.Parent.Commerce)
local PlayerService = require(script.Parent.PlayerService)
local RoundService = require(script.Parent.RoundService)

local world = Instance.new("Folder")
world.Name = "InfiniteRising"
world.Parent = workspace

local spawnPad = Lobby.build(world)
DataService.start()
Commerce.start()
PlayerService.start(spawnPad)

local actions = Instance.new("RemoteEvent")
actions.Name = "LobbyAction"
local lastAction = {}
game.Players.PlayerRemoving:Connect(function(player)
	lastAction[player] = nil
end)
actions.OnServerEvent:Connect(function(player, action, id)
	local now = os.clock()
	if lastAction[player] and now < lastAction[player] then
		return
	end
	lastAction[player] = now + 0.3
	if type(action) ~= "string" or type(id) ~= "string" or #id > 32 or #action > 10
		or player:GetAttribute("Status") == "Active" then
		return
	end
	if action == "Mode" then
		if id == "Daily" or id == "Classic" then
			player:SetAttribute("Preference", id)
		end
	elseif action == "Style" then
		lastAction[player] = now + 1
		Commerce.selectStyle(player, id)
	else
		lastAction[player] = now + 1
		DataService.shop(player, action, id)
	end
end)
actions.Parent = game.ReplicatedStorage.InfiniteRising

RoundService.run(world)

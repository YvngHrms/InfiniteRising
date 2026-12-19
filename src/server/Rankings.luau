local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local UserService = game:GetService("UserService")
local shared = game.ReplicatedStorage.InfiniteRising
local Lobby = require(script.Parent.Lobby)

local Rankings = {}
local refreshPending = false
local cachedNames = { World = {}, Daily = {} }

-- Publish once even if all participants finish in the same server tick.
function Rankings.updateServer()
	if refreshPending then
		return
	end
	refreshPending = true
	task.defer(function()
		refreshPending = false
		local rows = {}
		for _, player in Players:GetPlayers() do
			local status = player:GetAttribute("DataStatus")
			if status and status ~= "Loading" and status ~= "Leaving" then
				table.insert(rows, {
					name = player.Name,
					height = player:GetAttribute("Best"),
					daily = player:GetAttribute("DailyBest"),
					played = player:GetAttribute("Played"),
					wins = player:GetAttribute("Wins"),
				})
			end
		end
		table.sort(rows, function(a, b)
			if a.height == b.height then
				return a.name < b.name
			end
			return a.height > b.height
		end)
		Lobby.updateRecords(rows)
		shared:SetAttribute("ServerScores", HttpService:JSONEncode(rows))
	end)
end

function Rankings.updateWorld(page, category)
	local day = shared:GetAttribute("Day")
	local names = cachedNames[category]
	local missing = {}
	local current = {}
	for _, item in page do
		local id = tonumber(item.key)
		if id and id > 0 then
			local player = Players:GetPlayerByUserId(id)
			current[id] = if player then player.Name else names[id]
			if not current[id] then
				table.insert(missing, id)
			end
		end
	end
	if #missing > 0 then
		local ok, users = pcall(function()
			return UserService:GetUserInfosByUserIdsAsync(missing)
		end)
		if ok then
			for _, user in users do
				current[user.Id] = user.Username
			end
		end
	end
	if category == "Daily" and day ~= shared:GetAttribute("Day") then
		return
	end
	cachedNames[category] = current
	local rows = {}
	for _, item in page do
		local id = tonumber(item.key)
		if id and id > 0 and item.value > 0 then
			table.insert(rows, { name = current[id] or "User " .. item.key, height = item.value / 10 })
		end
	end
	shared:SetAttribute(category .. "Scores", HttpService:JSONEncode(rows))
	shared:SetAttribute(category .. "Status", "Ready")
end

return Rankings

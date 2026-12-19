local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local PlayerService = require(script.Parent.PlayerService)
local Tower = require(script.Parent.TowerService)
local Lava = require(script.Parent.LavaService)
local Lobby = require(script.Parent.Lobby)

local RoundService = {}
local settings = Config.Round
local seeds = Random.new()
local state = Instance.new("Folder")
state.Name = "Round"
state.Parent = shared

local function phase(name, duration)
	local now = workspace:GetServerTimeNow()
	state:SetAttribute("EndsAt", now + duration)
	state:SetAttribute("Phase", name)
	return now
end

local function waitForPhase()
	while workspace:GetServerTimeNow() < state:GetAttribute("EndsAt") do
		PlayerService.checkLobby()
		task.wait(settings.Tick)
	end
end

local function hasPlayer()
	for _, player in Players:GetPlayers() do
		if PlayerService.ready(player) then
			return true
		end
	end
	return false
end

local function enterRound(startPoint)
	local ready = {}
	for _, player in Players:GetPlayers() do
		if PlayerService.ready(player) then
			table.insert(ready, player)
		end
	end
	local entries = {}
	for index, player in ready do
		entries[index] = PlayerService.enter(player, startPoint, index, #ready)
	end
	return entries
end

local function sample(entry, elapsed, towerTop, lavaY)
	if not PlayerService.present(entry) then
		PlayerService.eliminate(entry, false)
		return
	end

	local position = entry.root.Position
	local feet = position.Y - entry.hip
	local height = feet - Config.Tower.BaseY
	local limits = Config.Validation
	local delta = position - entry.lastPosition
	local dt = elapsed - entry.lastTime
	local travelLimit = Config.WalkSpeed * 1.5 * dt + limits.PositionSlack
	local valid = position.Magnitude < math.huge
		and feet <= towerTop + limits.JumpAllowance
		and height <= elapsed * limits.MaxClimbRate + limits.JumpAllowance
		and Vector3.new(delta.X, 0, delta.Z).Magnitude <= travelLimit
		and delta.Y <= Config.JumpPower * dt + limits.PositionSlack
	if not valid then
		-- Allow a brief replication correction without awarding the questionable height.
		entry.suspectSince = entry.suspectSince or elapsed
		if elapsed - entry.suspectSince > 0.6 then
			PlayerService.eliminate(entry, true)
		end
		return
	end
	entry.suspectSince = nil
	entry.lastPosition = position
	entry.lastTime = elapsed
	if feet <= lavaY or Vector3.new(position.X, 0, position.Z).Magnitude > limits.MaxRadius then
		PlayerService.eliminate(entry, false)
		return
	end

	local meters = math.round(height * 10 / Config.StudsPerMeter) / 10
	entry.player:SetAttribute("Height", meters)
	if meters > entry.peak then
		entry.peak = meters
		entry.reachedAt = elapsed
		entry.player:SetAttribute("Peak", meters)
		entry.player:SetAttribute("Record", meters > entry.previousBest)
	end
end

local function climb(entries, tower, lava)
	local start = phase("Climb", settings.Duration)
	for _, entry in entries do
		if PlayerService.present(entry) then
			entry.root.Anchored = false
			local player = entry.player
			player:SetAttribute("Played", player:GetAttribute("Played") + 1)
		else
			PlayerService.eliminate(entry, false)
		end
	end

	local elapsed = 0
	local leaderY = Config.Tower.BaseY
	while elapsed < settings.Duration do
		local previous = elapsed
		elapsed = math.min(settings.Duration, workspace:GetServerTimeNow() - start)
		local surface = Lava.update(lava, elapsed, previous, leaderY)
		state:SetAttribute("LavaY", surface)
		local count = 0
		leaderY = Config.Tower.BaseY
		for _, entry in entries do
			if entry.active then
				sample(entry, elapsed, tower.top.Y, surface)
				if entry.active then
					leaderY = math.max(leaderY, entry.lastPosition.Y - entry.hip)
					count += 1
				end
			end
		end
		state:SetAttribute("Alive", count)
		if count == 0 or not Tower.update(tower, leaderY, surface, elapsed) then
			break
		end
		PlayerService.checkLobby()
		task.wait(settings.Tick)
	end
end

local function finish(entries)
	local ranked = {}
	for _, entry in entries do
		local player = entry.player
		if entry.active then
			PlayerService.toLobby(player)
			player:SetAttribute("Status", "Lobby")
		end
		if not entry.invalid and player.Parent == Players then
			player:SetAttribute("Best", math.max(entry.previousBest, entry.peak))
			table.insert(ranked, entry)
		end
	end
	table.sort(ranked, function(a, b)
		if a.peak ~= b.peak then
			return a.peak > b.peak
		end
		if a.reachedAt ~= b.reachedAt then
			return a.reachedAt < b.reachedAt
		end
		return a.player.UserId < b.player.UserId
	end)
	local results = {}
	for rank, entry in ranked do
		local player = entry.player
		if rank == 1 and entry.peak > 0 then
			player:SetAttribute("Wins", player:GetAttribute("Wins") + 1)
		end
		table.insert(results, {
			name = player.Name, height = entry.peak, record = entry.peak > entry.previousBest,
		})
	end
	state:SetAttribute("Results", HttpService:JSONEncode(results))
	state:SetAttribute("Alive", 0)
	phase("Results", settings.Results)
end

local function playRound(world)
	local seed = settings.FixedSeed or seeds:NextInteger(1, 2147483646)
	local stage = Instance.new("Folder")
	stage.Name = "Course"
	stage.Parent = world
	local tower = Tower.create(stage, seed)
	local lava = Lava.create(stage)
	state:SetAttribute("Seed", seed)
	state:SetAttribute("LavaY", lava.y)
	local entries = enterRound(tower.start)
	if #entries > 0 then
		state:SetAttribute("Alive", #entries)
		phase("Countdown", settings.Countdown)
		waitForPhase()
		climb(entries, tower, lava)
		finish(entries)
	end
	stage:Destroy()
	Lobby.updateRecords()
	if #entries > 0 then
		waitForPhase()
	end
end

function RoundService.run(world)
	while true do
		for _, player in Players:GetPlayers() do
			player:SetAttribute("Status", "Lobby")
		end
		phase("Waiting", 0)
		repeat
			task.wait(settings.Tick)
		until hasPlayer()
		phase("Lobby", settings.Intermission)
		Lobby.updateRecords()
		waitForPhase()
		if hasPlayer() then
			playRound(world)
		end
	end
end

return RoundService

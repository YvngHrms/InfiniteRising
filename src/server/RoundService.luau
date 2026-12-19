local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local PlayerService = require(script.Parent.PlayerService)
local Tower = require(script.Parent.TowerService)
local Lava = require(script.Parent.LavaService)
local Lobby = require(script.Parent.Lobby)
local DataService = require(script.Parent.DataService)

local RoundService = {}
local settings = Config.Round
local seeds = Random.new()
local state = Instance.new("Folder")
state.Name = "Round"
state.Parent = shared
local lastMode = "Classic"

local function nextMode()
	local daily, classic = false, false
	for _, player in Players:GetPlayers() do
		if PlayerService.ready(player) then
			if player:GetAttribute("Preference") == "Daily" then
				daily = true
			else
				classic = true
			end
		end
	end
	if daily and (not classic or lastMode == "Classic") then
		return "Daily"
	end
	return "Classic"
end

local function phase(name, duration)
	local now = workspace:GetServerTimeNow()
	state:SetAttribute("EndsAt", now + duration)
	state:SetAttribute("Phase", name)
	Lobby.updateStatus(name, duration, state:GetAttribute("Alive") or 0)
	return now
end

local function waitForPhase()
	local endsAt = state:GetAttribute("EndsAt")
	local name = state:GetAttribute("Phase")
	while workspace:GetServerTimeNow() < endsAt do
		if name == "Lobby" then
			state:SetAttribute("NextMode", nextMode())
		end
		Lobby.updateStatus(name, math.max(0, math.ceil(endsAt - workspace:GetServerTimeNow())), state:GetAttribute("Alive"))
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

local function enterRound(startPoint, day)
	local ready = {}
	for _, player in Players:GetPlayers() do
		if PlayerService.ready(player) then
			table.insert(ready, player)
		end
	end
	local entries = {}
	for index, player in ready do
		entries[index] = PlayerService.enter(player, startPoint, index, #ready, day)
	end
	return entries
end

local function sample(entry, elapsed, towerTop, lavaY, groundFilter)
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
	local ceiling = entry.ceiling + dt * limits.MaxClimbRate
	local valid = position.Magnitude < math.huge
		and feet <= towerTop + limits.JumpAllowance
		and height <= ceiling
		and height <= entry.support + limits.UnsupportedRise
		and Vector3.new(delta.X, 0, delta.Z).Magnitude <= travelLimit
		and delta.Y <= Config.JumpPower * dt + limits.PositionSlack
	if not valid then
		-- Allow a brief replication correction without awarding the questionable height.
		entry.suspectSince = entry.suspectSince or elapsed
		if elapsed - entry.suspectSince > limits.CorrectionWindow then
			PlayerService.eliminate(entry, true)
		end
		return
	end
	entry.suspectSince = nil
	entry.lastPosition = position
	entry.lastTime = elapsed
	-- Waiting on one step cannot stockpile an allowance for a later teleport.
	entry.ceiling = math.min(ceiling, height + limits.JumpAllowance)
	if feet <= lavaY or Vector3.new(position.X, 0, position.Z).Magnitude > limits.MaxRadius then
		PlayerService.eliminate(entry, false)
		return
	end

	-- Confirm progress against solid course geometry, with room for missed
	-- samples at a landing edge. Decorative parts and inactive tiles are ignored.
	if height > entry.support then
		local hit = workspace:Raycast(position, -Vector3.yAxis * (entry.hip + limits.GroundTolerance), groundFilter)
		if hit then
			entry.support = math.max(entry.support, hit.Position.Y - Config.Tower.BaseY)
		end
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
	local groundFilter = RaycastParams.new()
	groundFilter.FilterType = Enum.RaycastFilterType.Include
	groundFilter.FilterDescendantsInstances = { tower.folder }
	groundFilter.RespectCanCollide = true
	local start = phase("Climb", settings.Duration)
	for _, entry in entries do
		if PlayerService.present(entry) then
			entry.root.Anchored = false
			DataService.beginRun(entry)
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
				sample(entry, elapsed, tower.top.Y, surface, groundFilter)
				if entry.active then
					leaderY = math.max(leaderY, entry.lastPosition.Y - entry.hip)
					count += 1
				end
			end
		end
		state:SetAttribute("Alive", count)
		Lobby.updateStatus("Climb", math.ceil(settings.Duration - elapsed), count)
		if count == 0 or not Tower.update(tower, leaderY, surface, elapsed) then
			break
		end
		PlayerService.checkLobby()
		task.wait(settings.Tick)
	end
end

local function finish(entries)
	local ranked = {}
	local impactEnd = 0
	for _, entry in entries do
		local player = entry.player
		impactEnd = math.max(impactEnd, player:GetAttribute("EliminationEndsAt") or 0)
		if entry.active then
			PlayerService.toLobby(player)
			player:SetAttribute("Status", "Lobby")
		end
		if entry.suspectSince then
			entry.invalid = true
			player:SetAttribute("Status", "Invalid")
		end
		if entry.started and not entry.invalid and player.Parent == Players then
			table.insert(ranked, entry)
		else
			DataService.finishRun(entry, false)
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
		DataService.finishRun(entry, rank == 1)
		table.insert(results, {
			name = player.Name, height = entry.peak, record = entry.peak > entry.previousBest, coins = entry.coins,
		})
	end
	state:SetAttribute("Results", HttpService:JSONEncode(results))
	state:SetAttribute("Alive", 0)
	local remaining = impactEnd - workspace:GetServerTimeNow()
	if remaining > 0 then
		phase("Elimination", remaining)
		waitForPhase()
	end
	phase("Results", settings.Results)
end

local function playRound(world)
	local today = DataService.rotateDay()
	local mode = nextMode()
	local day = if mode == "Daily" then today else nil
	local seed = day or settings.FixedSeed or seeds:NextInteger(1, 2147483646)
	state:SetAttribute("Mode", mode)
	local stage = Instance.new("Folder")
	stage.Name = "Course"
	stage.Parent = world
	local tower = Tower.create(stage, seed)
	local lava = Lava.create(stage, day ~= nil)
	state:SetAttribute("Seed", seed)
	state:SetAttribute("LavaY", lava.y)
	local entries = enterRound(tower.start, day)
	if #entries > 0 then
		lastMode = mode
		state:SetAttribute("Alive", #entries)
		phase("Countdown", settings.Countdown)
		waitForPhase()
		climb(entries, tower, lava)
		finish(entries)
	end
	stage:Destroy()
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
		DataService.rotateDay()
		state:SetAttribute("NextMode", nextMode())
		phase("Lobby", settings.Intermission)
		waitForPhase()
		if hasPlayer() then
			playRound(world)
		end
	end
end

return RoundService

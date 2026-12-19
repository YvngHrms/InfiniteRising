local Players = game:GetService("Players")
local PhysicsService = game:GetService("PhysicsService")
local Config = require(game.ReplicatedStorage.InfiniteRising.Config)

local PlayerService = {}
local group = "Climbers"
local lobbySpawn

local function setCollisionGroup(part)
	if part:IsA("BasePart") then
		part.CollisionGroup = group
	end
end

local function configureCharacter(player, character)
	character.DescendantAdded:Connect(setCollisionGroup)
	for _, part in character:GetDescendants() do
		setCollisionGroup(part)
	end
	local humanoid = character:WaitForChild("Humanoid", 10)
	local root = character:WaitForChild("HumanoidRootPart", 10)
	if not humanoid or not root or player.Character ~= character then
		return
	end
	humanoid.WalkSpeed = Config.WalkSpeed
	humanoid.UseJumpPower = true
	humanoid.JumpPower = Config.JumpPower
	character:SetAttribute("Ready", true)
end

local function setupPlayer(player)
	player.RespawnLocation = lobbySpawn
	player:SetAttribute("Status", "Lobby")
	player:SetAttribute("Best", 0)
	player:SetAttribute("Played", 0)
	player:SetAttribute("Wins", 0)
	player.CharacterAdded:Connect(function(character)
		configureCharacter(player, character)
	end)
	if player.Character then
		task.spawn(configureCharacter, player, player.Character)
	end
end

function PlayerService.start(spawnPad)
	lobbySpawn = spawnPad
	if not PhysicsService:IsCollisionGroupRegistered(group) then
		PhysicsService:RegisterCollisionGroup(group)
	end
	PhysicsService:CollisionGroupSetCollidable(group, group, false)
	Players.RespawnTime = 2
	Players.PlayerAdded:Connect(setupPlayer)
	for _, player in Players:GetPlayers() do
		setupPlayer(player)
	end
end

function PlayerService.ready(player)
	local character = player.Character
	if not character or not character:GetAttribute("Ready") then
		return false
	end
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	return humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") ~= nil
end

local function place(root, position)
	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
	root.CFrame = CFrame.new(position)
end

function PlayerService.toLobby(player)
	if PlayerService.ready(player) then
		local root = player.Character.HumanoidRootPart
		root.Anchored = false
		place(root, lobbySpawn.Position + Vector3.new(0, 4, 0))
	end
end

function PlayerService.checkLobby()
	for _, player in Players:GetPlayers() do
		if player:GetAttribute("Status") ~= "Active" and PlayerService.ready(player) then
			if player.Character.HumanoidRootPart.Position.Y < Config.Lobby.Center.Y - Config.Lobby.ReturnDrop then
				PlayerService.toLobby(player)
			end
		end
	end
end

function PlayerService.enter(player, startPoint, index, count)
	local character = player.Character
	local root = character.HumanoidRootPart
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	local hip = humanoid.HipHeight + root.Size.Y / 2
	if humanoid.RigType == Enum.HumanoidRigType.R6 then
		hip += character["Left Leg"].Size.Y
	end

	local columns = math.min(count, 4)
	local rows = math.min(math.ceil(count / columns), 3)
	local slot = (index - 1) % (columns * rows)
	local grid = Vector3.new(
		slot % columns - (columns - 1) / 2,
		0,
		math.floor(slot / columns) - (rows - 1) / 2
	)
	local position = startPoint + Vector3.yAxis * hip + grid * Config.Tower.SpawnSpacing
	place(root, position)
	root.Anchored = true
	player:SetAttribute("Height", 0)
	player:SetAttribute("Peak", 0)
	player:SetAttribute("Record", false)
	player:SetAttribute("Status", "Active")
	return {
		player = player, character = character, humanoid = humanoid, root = root,
		hip = hip, active = true, peak = 0, previousBest = player:GetAttribute("Best"),
		lastPosition = position, lastTime = 0, reachedAt = 0,
	}
end

function PlayerService.present(entry)
	return entry.player.Parent == Players and entry.player.Character == entry.character
		and entry.root.Parent == entry.character and entry.humanoid.Parent == entry.character
		and entry.humanoid.Health > 0
end

function PlayerService.eliminate(entry, invalid)
	entry.active = false
	entry.invalid = invalid
	if entry.root.Parent then
		entry.root.Anchored = false
	end
	if entry.player.Parent == Players then
		entry.player:SetAttribute("Status", invalid and "Invalid" or "Out")
		if PlayerService.present(entry) then
			entry.humanoid.Health = 0
		end
	end
end

return PlayerService

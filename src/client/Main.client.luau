local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local state = shared:WaitForChild("Round")
local HUD = require(script.Parent:WaitForChild("HUD"))

Lighting.ClockTime = 0
Lighting.Brightness = 2
Lighting.FogStart = 65
Lighting.FogEnd = 260
local currentBiome
local target
local wasActive = false

local function environment(subject)
	local height = if subject then subject:GetAttribute("Height") or 0 else 0
	local biome = Config.Biomes[1]
	for _, nextBiome in Config.Biomes do
		if height >= nextBiome.Meters then
			biome = nextBiome
		end
	end
	if biome ~= currentBiome then
		currentBiome = biome
		Lighting.FogColor = biome.Fog
		Lighting.Ambient = biome.Ambient
		Lighting.OutdoorAmbient = biome.Ambient
	end
	return biome
end

local function active(candidate)
	return candidate.Parent == Players and candidate:GetAttribute("Status") == "Active"
end

local function humanoid(candidate)
	local character = candidate.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end

local function stopWatching()
	target = nil
	local own = humanoid(player)
	if own and workspace.CurrentCamera then
		workspace.CurrentCamera.CameraSubject = own
	end
end

local function nextClimber()
	local phase = state:GetAttribute("Phase")
	if active(player) or (phase ~= "Climb" and phase ~= "Countdown") then
		return
	end
	local options = {}
	for _, candidate in Players:GetPlayers() do
		if active(candidate) and humanoid(candidate) then
			table.insert(options, candidate)
		end
	end
	if #options == 0 then
		stopWatching()
		return
	end
	local index = table.find(options, target) or 0
	target = options[index % #options + 1]
end

HUD.watch.Activated:Connect(nextClimber)
HUD.next.Activated:Connect(nextClimber)
HUD.exit.Activated:Connect(stopWatching)

local function controlHints()
	local gamepad = UserInputService.GamepadEnabled
	HUD.watch.Text = if gamepad then "X   Spectate" else "Spectate"
	HUD.next.Text = if gamepad then "X   Next" else "Next"
	HUD.exit.Text = if gamepad then "B   Lobby" else "Lobby"
end
UserInputService:GetPropertyChangedSignal("GamepadEnabled"):Connect(controlHints)
controlHints()

local function gamepad(_, input, key)
	if input == Enum.UserInputState.Begin then
		if key.KeyCode == Enum.KeyCode.ButtonX and (HUD.watch.Parent.Visible or target) then
			nextClimber()
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonB and target then
			stopWatching()
			return Enum.ContextActionResult.Sink
		end
	end
	return Enum.ContextActionResult.Pass
end
ContextActionService:BindAction("ClimbSpectator", gamepad, false, Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonB)

local function refresh()
	local phase = state:GetAttribute("Phase") or "Waiting"
	local seconds = math.max(0, math.ceil((state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow()))
	local climbing = active(player) and (phase == "Climb" or phase == "Countdown")
	if target then
		if climbing or (phase ~= "Climb" and phase ~= "Countdown") then
			stopWatching()
		elseif not active(target) or not humanoid(target) then
			nextClimber()
		end
	end
	local camera = workspace.CurrentCamera
	if camera and target then
		camera.CameraSubject = humanoid(target)
	elseif camera and climbing and not wasActive then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			camera.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 6, 12), root.Position)
		end
	end
	wasActive = climbing
	local subject = if climbing then player else target
	HUD.render(phase, subject, environment(subject), seconds)
end

while script.Parent do
	refresh()
	task.wait(Config.Round.Tick)
end

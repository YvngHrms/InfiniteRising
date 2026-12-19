local Players = game:GetService("Players")
local ContextActionService = game:GetService("ContextActionService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local state = shared:WaitForChild("Round")
local HUD = require(script.Parent:WaitForChild("HUD"))
local Music = require(script.Parent:WaitForChild("Music"))
local Elimination = require(script.Parent:WaitForChild("Elimination"))
shared:WaitForChild("LobbyAction").OnClientEvent:Connect(function(event, victim, position, style)
	if event == "Burst" then
		Elimination.play(victim, position, style)
	end
end)
task.spawn(Music.start, HUD.music)

local target
local wasActive = false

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

local function watchable(candidate)
	local body = humanoid(candidate)
	return active(candidate) and body and body.Health > 0
end

local function switchClimber(direction)
	local phase = state:GetAttribute("Phase")
	if active(player) or (phase ~= "Climb" and phase ~= "Countdown") then
		return
	end
	local options = {}
	for _, candidate in Players:GetPlayers() do
		if watchable(candidate) then
			table.insert(options, candidate)
		end
	end
	if #options == 0 then
		stopWatching()
		return
	end
	-- Keep the cycle stable as climbers overtake one another.
	table.sort(options, function(a, b)
		return a.UserId < b.UserId
	end)
	local index = target and table.find(options, target)
	if index then
		target = options[(index - 1 + direction) % #options + 1]
	else
		target = options[1]
		for _, candidate in options do
			if (candidate:GetAttribute("Height") or 0) > (target:GetAttribute("Height") or 0) then
				target = candidate
			end
		end
	end
end

HUD.watch.Activated:Connect(function() switchClimber(1) end)
HUD.previous.Activated:Connect(function() switchClimber(-1) end)
HUD.next.Activated:Connect(function() switchClimber(1) end)
HUD.exit.Activated:Connect(stopWatching)

local function controlHints()
	local gamepad = UserInputService.PreferredInput == Enum.PreferredInput.Gamepad
	HUD.watch.Text = if gamepad then "X   Spectate" else "Spectate"
	HUD.previous.Text = if gamepad then "Y   Prev" else "Previous"
	HUD.next.Text = if gamepad then "X   Next" else "Next"
	HUD.exit.Text = if gamepad then "B   Lobby" else "Lobby"
	HUD.rankings.Text = if gamepad then "Y   Rankings" else "Rankings"
	HUD.outRankings.Text = HUD.rankings.Text
	HUD.closeBoard.Text = if gamepad then "B   Close" else "Close"
	HUD.closeShop.Text = HUD.closeBoard.Text
	HUD.shop.Text = if gamepad then "R1   Shop" else "Shop"
	HUD.outShop.Text = HUD.shop.Text
end
UserInputService:GetPropertyChangedSignal("PreferredInput"):Connect(controlHints)
controlHints()

local function gamepad(_, input, key)
	if input == Enum.UserInputState.Begin then
		if key.KeyCode == Enum.KeyCode.ButtonX and (HUD.watch.Parent.Visible or target) then
			switchClimber(1)
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonY and target then
			switchClimber(-1)
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonB and target then
			stopWatching()
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonY and HUD.openBoard() then
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonB and HUD.dismissBoard() then
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonL1 and HUD.changeMode() then
			return Enum.ContextActionResult.Sink
		elseif key.KeyCode == Enum.KeyCode.ButtonR1 and HUD.toggleShop() then
			return Enum.ContextActionResult.Sink
		end
	end
	return Enum.ContextActionResult.Pass
end
ContextActionService:BindAction("ClimbSpectator", gamepad, false,
	Enum.KeyCode.ButtonX, Enum.KeyCode.ButtonY, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1)

local function refresh()
	local phase = state:GetAttribute("Phase") or "Waiting"
	local seconds = math.max(0, math.ceil((state:GetAttribute("EndsAt") or 0) - workspace:GetServerTimeNow()))
	local climbing = active(player) and (phase == "Climb" or phase == "Countdown")
	if target then
		local impact = (target:GetAttribute("EliminationEndsAt") or 0) > workspace:GetServerTimeNow()
		if impact and phase ~= "Results" and not climbing then
			HUD.render("Elimination", nil, 0)
			return
		elseif climbing or (phase ~= "Climb" and phase ~= "Countdown") then
			stopWatching()
		elseif not watchable(target) then
			switchClimber(1)
		end
	end
	local camera = workspace.CurrentCamera
	if camera and target then
		local body = humanoid(target)
		if camera.CameraSubject ~= body then
			camera.CameraSubject = body
		end
	elseif camera and climbing and not wasActive then
		local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
		if root then
			camera.CFrame = CFrame.lookAt(root.Position + Vector3.new(0, 6, 12), root.Position)
		end
	end
	wasActive = climbing
	local subject = if climbing then player else target
	HUD.render(phase, subject, seconds)
end

while script.Parent do
	refresh()
	task.wait(Config.Round.Tick)
end

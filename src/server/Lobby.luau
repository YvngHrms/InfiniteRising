local Config = require(game.ReplicatedStorage.InfiniteRising.Config)
local Geometry = require(script.Parent.Geometry)

local Lobby = {}
local slate = Color3.fromRGB(28, 40, 67)
local panel = Color3.fromRGB(13, 23, 45)
local cyan = Config.Biomes[1].Accent
local white = Color3.fromRGB(234, 245, 255)
local scoreRows = {}
local readout
local runway = {}
local lastPhase, lastSecond, lastAlive

local function board(parent, frame, width, height)
	local part = Geometry.block(parent, "Display", Vector3.new(width, height, 0.4),
		frame, panel, Enum.Material.SmoothPlastic, true)
	Geometry.light(parent, Vector3.new(width, 0.12, 0.45), frame * CFrame.new(0, height / 2, 0), cyan)
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Back
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 36
	face.LightInfluence = 0
	face.Parent = part
	return face
end

local function line(face, text, y, height, color)
	local label = Instance.new("TextLabel")
	label.BackgroundTransparency = 1
	label.Position = UDim2.fromScale(0.05, y)
	label.Size = UDim2.fromScale(0.9, height)
	label.TextColor3 = color
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = text
	label.Parent = face
	return label
end

function Lobby.updateRecords(standings)
	for index, row in scoreRows do
		local result = standings[index]
		if result and result.height > 0 then
			row.Text = string.format("%d   %s    %.1f m", index, result.name, result.height)
		else
			row.Text = if index == 1 then "Set the first record" else ""
		end
	end
end

function Lobby.updateStatus(phase, seconds, alive)
	if phase == lastPhase and seconds == lastSecond and alive == lastAlive then
		return
	end
	local updateLights = phase ~= lastPhase or phase == "Lobby"
	lastPhase, lastSecond, lastAlive = phase, seconds, alive
	local lit = 0
	if phase == "Lobby" then
		readout.Text = string.format("NEXT CLIMB    %02d", seconds)
		local interval = math.max(1, Config.Round.Intermission)
		lit = math.ceil((interval - seconds + 1) / interval * #runway)
	elseif phase == "Countdown" then
		readout.Text = "READY    " .. seconds
		lit = #runway
	elseif phase == "Climb" then
		readout.Text = string.format("LIVE     %d ALIVE     %d:%02d", alive, math.floor(seconds / 60), seconds % 60)
	else
		readout.Text = "The floor never stops rising."
	end
	if not updateLights then
		return
	end
	for index, pair in runway do
		for _, strip in pair do
			strip.Transparency = if index <= lit then 0 else 0.72
		end
	end
end

function Lobby.build(world)
	local model = Instance.new("Model")
	model.Name = "Lobby"
	model.Parent = world
	local size = Config.Lobby.Size
	local origin = CFrame.new(Config.Lobby.Center)
	local front = -size.Z / 2
	Geometry.block(model, "Deck", size, origin * CFrame.new(0, -size.Y / 2, 0),
		slate, Enum.Material.DiamondPlate, true)
	Geometry.block(model, "Runway", Vector3.new(12, 0.1, size.Z - 2),
		origin * CFrame.new(0, -0.035, 0), panel, Enum.Material.SmoothPlastic)
	for index = 1, 6 do
		local z = 3.5 - (index - 1) * 3.4
		runway[index] = {}
		for _, sign in { -1, 1 } do
			local strip = Geometry.light(model, Vector3.new(0.35, 0.06, 2.6),
				origin * CFrame.new(sign * 5.3, 0.02, z), cyan)
			table.insert(runway[index], strip)
		end
	end
	for _, sign in { -1, 1 } do
		local x = (size.X / 2 - 0.2) * sign
		local z = (size.Z / 2 - 0.2) * sign
		for _, edge in {
			{ frame = origin * CFrame.new(x, 0, 0) * CFrame.Angles(0, math.pi / 2, 0), width = size.Z },
			{ frame = origin * CFrame.new(0, 0, z), width = size.X },
		} do
			local glass = Geometry.block(model, "Rail", Vector3.new(edge.width, 3, 0.3),
				edge.frame * CFrame.new(0, 1.5, 0), cyan, Enum.Material.Glass, true)
			glass.Transparency = 0.78
			Geometry.light(model, Vector3.new(edge.width, 0.1, 0.35), edge.frame * CFrame.new(0, 3, 0), cyan)
		end
		Geometry.light(model, Vector3.new(0.15, 0.05, size.Z - 2),
			origin * CFrame.new(sign * 6, 0, 0), Config.Biomes[1].Trim)
		local column = origin * CFrame.new(sign * 19, 6, front + 1)
		Geometry.block(model, "Pylon", Vector3.new(1, 14, 1), column, panel, Enum.Material.Metal, true)
		Geometry.light(model, Vector3.new(0.24, 11, 0.2), column * CFrame.new(0, 0, 0.5), cyan)
	end
	local sign = board(model, origin * CFrame.new(0, 10.5, front + 1), 37, 5)
	line(sign, "INFINITE  RISING", 0.09, 0.54, white)
	readout = line(sign, "The floor never stops rising.", 0.68, 0.23, cyan)
	local light = Instance.new("SurfaceLight")
	light.Face = Enum.NormalId.Bottom
	light.Color = cyan
	light.Brightness = 1.4
	light.Range = 16
	light.Angle = 110
	light.Parent = sign.Parent

	local records = board(model, origin * CFrame.new(-16, 5, -8) * CFrame.Angles(0, 0.52, 0), 16, 8)
	line(records, "SERVER BESTS", 0.08, 0.18, cyan)
	for i = 1, 3 do
		scoreRows[i] = line(records, "", 0.1 + i * 0.21, 0.14, white)
	end
	Lobby.updateRecords({})
	local info = board(model, origin * CFrame.new(16, 5, -8) * CFrame.Angles(0, -0.52, 0), 16, 8)
	line(info, "HOW TO PLAY", 0.08, 0.18, cyan)
	line(info, "Jump up the tower.", 0.32, 0.14, white)
	line(info, "Stay above the lava.", 0.53, 0.14, Color3.fromRGB(255, 156, 95))
	line(info, "Highest climb wins.", 0.74, 0.14, white)
	for i = 0, 2 do
		Geometry.arrow(model, origin * CFrame.new(0, 0, -i * 4), cyan)
	end

	local spawnPad = Instance.new("SpawnLocation")
	spawnPad.Name = "Arrival"
	spawnPad.Anchored = true
	spawnPad.Neutral = true
	spawnPad.Duration = 0
	spawnPad.Size = Vector3.new(10, 0.4, 8)
	spawnPad.CFrame = origin * CFrame.new(0, 0.2, 8)
	spawnPad.Color = Config.Biomes[1].Surface
	spawnPad.Material = Enum.Material.Metal
	spawnPad.Parent = model
	for _, signX in { -1, 1 } do
		for _, signZ in { -1, 1 } do
			local corner = spawnPad.CFrame * CFrame.new(signX * 4.7, 0.21, signZ * 3.7)
			Geometry.light(model, Vector3.new(1.7, 0.05, 0.22), corner * CFrame.new(-signX * 0.75, 0, 0), cyan)
			Geometry.light(model, Vector3.new(0.22, 0.05, 1.7), corner * CFrame.new(0, 0, -signZ * 0.75), cyan)
		end
	end
	return spawnPad
end

return Lobby

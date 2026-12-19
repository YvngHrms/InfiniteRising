local Debris = game:GetService("Debris")
local GuiService = game:GetService("GuiService")
local TweenService = game:GetService("TweenService")
local player = game:GetService("Players").LocalPlayer
local Config = require(game.ReplicatedStorage:WaitForChild("InfiniteRising"):WaitForChild("Config"))
local duration = Config.Round.EliminationTime
local center = Vector2.new(0.5, 0.5)
local Elimination = {}
local nearbyEffects = 0

local function animate(object, seconds, properties, delay)
	local info = TweenInfo.new(seconds, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0, false, delay or 0)
	TweenService:Create(object, info, properties):Play()
end

local function fragments(position, color, style, own)
	if not own then
		if nearbyEffects >= 3 then
			return
		end
		nearbyEffects += 1
		task.delay(duration, function()
			nearbyEffects -= 1
		end)
	end
	local group = Instance.new("Folder")
	group.Name = "Impact"
	local total = if own then 16 else 7
	for i = 1, total do
		local angle = 2 * math.pi * i / total
		local radius = if style == "Shatter" and i % 2 == 0 then 8 else 5
		local direction = Vector3.new(math.cos(angle) * radius, 1 + i % 5, math.sin(angle) * radius)
		local part = Instance.new("Part")
		part.Anchored = true
		part.CanCollide = false
		part.CanQuery = false
		part.CanTouch = false
		part.CastShadow = false
		part.Material = Enum.Material.Neon
		part.Color = if i % 3 == 0 then Color3.fromRGB(255, 246, 221) else color
		part.Size = Vector3.new(0.38, 0.38, if style == "Shatter" then 2.8 else 1.5)
		part.CFrame = CFrame.lookAt(position, position + direction)
		part.Parent = group
		animate(part, duration * 0.78, {
			Position = position + direction, Size = Vector3.one * 0.09, Transparency = 1,
		})
	end
	group.Parent = workspace
	Debris:AddItem(group, duration)
end

local function ring(gui, color, diameter, delay)
	local pulse = Instance.new("Frame")
	pulse.AnchorPoint = center
	pulse.Position = UDim2.fromScale(0.5, 0.5)
	pulse.Size = UDim2.fromOffset(24, 24)
	pulse.BackgroundTransparency = 1
	pulse.Parent = gui
	local corner = Instance.new("UICorner", pulse)
	corner.CornerRadius = UDim.new(1, 0)
	local outline = Instance.new("UIStroke", pulse)
	outline.Color = color
	outline.Thickness = 7
	animate(pulse, duration * 0.67, { Size = UDim2.fromOffset(diameter, diameter) }, delay)
	animate(outline, duration * 0.67, { Thickness = 1, Transparency = 1 }, delay)
end

-- Keep the personal impact legible even when the camera drops beneath the lava.
local function overlay(color, style, reduced)
	local gui = Instance.new("ScreenGui")
	gui.Name = "Knockout"
	gui.DisplayOrder = 8
	gui.ResetOnSpawn = false
	gui.ScreenInsets = Enum.ScreenInsets.None
	gui.Parent = player:WaitForChild("PlayerGui")
	Debris:AddItem(gui, duration)
	if not reduced then
		local size = workspace.CurrentCamera.ViewportSize
		local diameter = math.min(size.X, size.Y) * 0.64
		ring(gui, color, diameter, 0)
		if style == "Eclipse" then
			ring(gui, Color3.fromRGB(255, 117, 55), diameter * 0.73, 0.16)
			ring(gui, color, diameter * 1.24, 0.25)
		elseif style == "Shatter" then
			for i = 1, 10 do
				local angle = i * math.pi / 5
				local ray = Instance.new("Frame")
				ray.AnchorPoint = center
				ray.Position = UDim2.fromScale(0.5, 0.5)
				ray.BorderSizePixel = 0
				ray.Size = UDim2.fromOffset(diameter * 0.18, 5)
				ray.Rotation = math.deg(angle)
				ray.BackgroundColor3 = color
				ray.Parent = gui
				local radius = diameter * (if i % 2 == 0 then 0.72 else 0.45)
				animate(ray, duration * 0.75, {
					Position = UDim2.new(0.5, radius * math.cos(angle), 0.5, radius * math.sin(angle)),
					BackgroundTransparency = 1,
				})
			end
		end
	end

	local text = Instance.new("TextLabel")
	text.AnchorPoint = center
	text.Position = UDim2.fromScale(0.5, 0.34)
	text.Size = UDim2.fromScale(0.86, 0.09)
	text.Text = "ELIMINATED"
	text.Font = Enum.Font.GothamBlack
	text.TextScaled = true
	text.TextColor3 = color
	text.TextStrokeColor3 = Color3.fromRGB(15, 17, 36)
	text.TextStrokeTransparency = 0.12
	text.BackgroundTransparency = 1
	local limit = Instance.new("UITextSizeConstraint", text)
	limit.MaxTextSize = 46
	text.Parent = gui
	if not reduced then
		animate(text, 0.32, { Position = UDim2.fromScale(0.5, 0.27) })
		animate(text, 0.3, { TextTransparency = 1, TextStrokeTransparency = 1 }, duration - 0.35)
	end
end

function Elimination.play(victim, position, style)
	local own = victim == player
	local item = Config.Monetization.Passes[style]
	local color = if item then item.Color else Color3.fromRGB(255, 159, 78)
	local camera = workspace.CurrentCamera
	local reduced = GuiService.ReducedMotionEnabled or not camera
	if own then
		overlay(color, style, reduced)
	end
	if reduced or (camera.CFrame.Position - position).Magnitude > 75 then
		return
	end
	fragments(position, color, style, own)
	local character = victim and victim.Character
	if character and character:FindFirstChild("HumanoidRootPart")
		and (character.HumanoidRootPart.Position - position).Magnitude < 8 then
		for _, part in character:GetDescendants() do
			if part:IsA("BasePart") or part:IsA("Decal") then
				animate(part, 0.43, { Transparency = 1 })
			end
		end
	end
end

return Elimination

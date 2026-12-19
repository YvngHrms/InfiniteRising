local GuiService = game:GetService("GuiService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")
local shared = game.ReplicatedStorage:WaitForChild("InfiniteRising")
local Config = require(shared:WaitForChild("Config"))
local world = workspace:WaitForChild("InfiniteRising")

local Effects = {}
local currentBiome
local nearLava = false
local flowTween

Lighting.ClockTime = 0
Lighting.Brightness = 2
Lighting.FogStart = 65
Lighting.FogEnd = 260

local bloom = Instance.new("BloomEffect")
bloom.Name = "EdgeGlow"
bloom.Intensity = 0.18
bloom.Size = 16
bloom.Threshold = 1.15
bloom.Parent = Lighting

local grade = Instance.new("ColorCorrectionEffect")
grade.Name = "ClimbTint"
grade.Contrast = 0.055
grade.Saturation = 0.08
grade.Parent = Lighting

function Effects.transition(object, duration, properties)
	if GuiService.ReducedMotionEnabled then
		for property, value in properties do
			object[property] = value
		end
	else
		TweenService:Create(object, TweenInfo.new(duration, Enum.EasingStyle.Quad), properties):Play()
	end
end

local function animateLava(playing)
	if not playing or GuiService.ReducedMotionEnabled then
		if flowTween then
			flowTween:Cancel()
			flowTween = nil
		end
	elseif not flowTween then
		local course = world:FindFirstChild("Course")
		local lava = course and course:FindFirstChild("Lava")
		local gradient = lava and lava:FindFirstChildWhichIsA("UIGradient", true)
		if gradient then
			local cycle = TweenInfo.new(4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true)
			gradient.Offset = Vector2.new(-0.15, 0)
			flowTween = TweenService:Create(gradient, cycle, { Offset = Vector2.new(0.15, 0) })
			flowTween:Play()
		end
	end
end

function Effects.update(playing, subject, distance)
	animateLava(playing)
	local height = if subject then subject:GetAttribute("Height") or 0 else 0
	local biome = Config.Biomes[1]
	for _, band in Config.Biomes do
		-- Small hysteresis keeps a jump at a boundary from flickering.
		local buffer = if band == currentBiome then 2 else 0
		if height >= band.Meters - buffer then
			biome = band
		end
	end
	local warning = Config.Lava.WarningDistance + (if nearLava then 2 else 0)
	local danger = subject ~= nil and distance * Config.StudsPerMeter < warning
	if biome ~= currentBiome then
		Effects.transition(Lighting, 0.9, {
			FogColor = biome.Fog, Ambient = biome.Ambient, OutdoorAmbient = biome.Ambient,
		})
	end
	if biome ~= currentBiome or danger ~= nearLava then
		local tint = if danger then Color3.fromRGB(255, 215, 187) else biome.Tint
		Effects.transition(grade, 0.45, { TintColor = tint })
		currentBiome = biome
		nearLava = danger
	end
	return biome, danger
end

return Effects

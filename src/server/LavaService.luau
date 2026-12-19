local Config = require(game.ReplicatedStorage.InfiniteRising.Config)
local Geometry = require(script.Parent.Geometry)
local settings = Config.Lava
local Lava = {}

local function surfaceFrame(y)
	return CFrame.new(0, y - settings.Depth / 2, 0)
end

function Lava.create(parent)
	local y = Config.Tower.BaseY - settings.Depth
	local size = Vector3.new(settings.Width, settings.Depth, settings.Width)
	local surface = Geometry.light(parent, size, surfaceFrame(y), Color3.fromRGB(255, 62, 16))
	surface.Name = "Lava"

	local heat = Instance.new("SurfaceGui")
	heat.Face = Enum.NormalId.Top
	heat.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	heat.CanvasSize = Vector2.new(768, 768)
	heat.LightInfluence = 0
	heat.Parent = surface
	-- Nested heat bands keep the surface readable from above without textures.
	for index = 1, 6 do
		local band = Instance.new("Frame")
		band.BackgroundTransparency = 1
		band.AnchorPoint = Vector2.new(0.5, 0.5)
		band.Position = UDim2.fromScale(0.5, 0.5)
		band.Size = UDim2.fromScale(index * 0.145, index * 0.145)
		band.Rotation = index * 4
		local stroke = Instance.new("UIStroke")
		stroke.Color = Color3.fromRGB(255, 183, 41)
		stroke.Thickness = if index % 2 == 0 then 6 else 2
		stroke.Transparency = 0.3
		stroke.Parent = band
		band.Parent = heat
	end
	if settings.SoundId then
		local sound = Instance.new("Sound")
		sound.SoundId = settings.SoundId
		sound.Looped = true
		sound.Volume = 0.25
		sound.RollOffMaxDistance = settings.Width
		sound.Parent = surface
		sound:Play()
	end
	return { surface = surface, y = y }
end

function Lava.update(lava, elapsed, previous, leaderY)
	local running = elapsed - settings.Grace
	if running > 0 then
		local dt = elapsed - math.max(previous, settings.Grace)
		local speed = settings.InitialSpeed + running * settings.Acceleration
		local gap = leaderY - lava.y
		local pressure = math.max(0, gap - settings.CatchUpDistance) / settings.CatchUpDistance
		speed = math.min(settings.MaxSpeed, speed + pressure * settings.MaxSpeed)
		lava.y += speed * dt
		lava.surface.CFrame = surfaceFrame(lava.y)
	end
	return lava.y
end

return Lava

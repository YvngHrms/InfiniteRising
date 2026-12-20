local Config = require(game.ReplicatedStorage.InfiniteRising.Config)
local Geometry = require(script.Parent.Geometry)
local settings = Config.Lava
local Lava = {}

local function surfaceFrame(y)
	return CFrame.new(0, y - settings.Depth / 2, 0)
end

function Lava.create(parent, daily)
	local y = Config.Tower.BaseY - settings.Depth
	local size = Vector3.new(settings.Width, settings.Depth, settings.Width)
	local surface = Geometry.light(parent, size, surfaceFrame(y), Color3.fromRGB(255, 62, 16))
	surface.Name = "Lava"

	local heat = Instance.new("SurfaceGui")
	heat.Name = "Heat"
	heat.Face = Enum.NormalId.Top
	heat.SizingMode = Enum.SurfaceGuiSizingMode.FixedSize
	heat.CanvasSize = Vector2.new(768, 768)
	heat.LightInfluence = 0
	heat.Parent = surface
	local flow = Instance.new("Frame")
	flow.Name = "Flow"
	flow.Size = UDim2.fromScale(1, 1)
	flow.BorderSizePixel = 0
	flow.BackgroundColor3 = Color3.new(1, 1, 1)
	flow.BackgroundTransparency = 0.16
	flow.Parent = heat
	local gradient = Instance.new("UIGradient")
	local ember = Color3.fromRGB(205, 38, 17)
	local flame = Color3.fromRGB(255, 117, 18)
	gradient.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, ember),
		ColorSequenceKeypoint.new(0.28, flame),
		ColorSequenceKeypoint.new(0.5, ember),
		ColorSequenceKeypoint.new(0.72, flame),
		ColorSequenceKeypoint.new(1, ember),
	})
	gradient.Rotation = 30
	gradient.Parent = flow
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
	return { surface = surface, y = y, daily = daily }
end

-- Integrate both ramps from round time so Daily is independent of the
-- fastest player, server frame rate and when a new segment gets generated.
local function dailyRise(t)
	local start = math.min(t, settings.DailyRampTime)
	local acceleration = (settings.DailyCruise - settings.InitialSpeed) / settings.DailyRampTime
	local rise = settings.InitialSpeed * start + 0.5 * acceleration * start ^ 2
	local remaining = t - start
	local ramp = math.min(remaining, (settings.DailyMaxSpeed - settings.DailyCruise) / settings.DailyAcceleration)
	return rise + settings.DailyCruise * ramp + 0.5 * settings.DailyAcceleration * ramp ^ 2
		+ settings.DailyMaxSpeed * (remaining - ramp)
end

function Lava.update(lava, elapsed, previous, leaderY)
	local running = elapsed - settings.Grace
	if running > 0 then
		local dt = elapsed - math.max(previous, settings.Grace)
		if lava.daily then
			lava.y = Config.Tower.BaseY - settings.Depth + dailyRise(running)
		else
			local climbed = math.max(0, leaderY - Config.Tower.BaseY) / Config.StudsPerMeter
			local p = Config.pressure(climbed / Config.BiomeMeters)
			local speed = settings.InitialSpeed + (settings.ClassicSpeed - settings.InitialSpeed) * p
			local buffer = settings.CatchUpDistance - (settings.CatchUpDistance - settings.MinimumDistance) * p
			local excess = math.max(0, leaderY - lava.y - buffer)
			-- Only the excess lead triggers the extra speed. Never spend the
			-- whole buffer catching up after a long server frame.
			local boost = math.min(excess / settings.CatchUpTime, settings.MaxSpeed - speed)
			lava.y += speed * dt + math.min(excess, boost * dt)
		end
		lava.surface.CFrame = surfaceFrame(lava.y)
	end
	return lava.y
end

return Lava

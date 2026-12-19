local Config = require(game.ReplicatedStorage.InfiniteRising.Config)
local settings = Config.Tower

-- Local X points out from the shaft, -Z follows the route. Each pattern
-- describes the three interior landings. Corners are shared by all patterns.
local function basic(_, level)
	return { width = level.Pad, length = level.Pad }
end

local function zigzag(index, level, direction)
	local sign = if index % 2 == 0 then -direction else direction
	return { offset = sign * level.Shift, width = level.Pad, length = level.Pad }
end

local function beam(_, level)
	return { width = level.Beam, length = settings.BeamLength }
end

local function spiral(index, level)
	local radius = settings.Side / math.sqrt(2)
	local angle = math.pi / 4 - math.pi / 2 * index / settings.Steps
	return {
		offset = radius * math.cos(angle) - settings.Side / 2,
		distance = settings.Side / 2 - radius * math.sin(angle),
		width = level.Pad, length = level.Pad,
	}
end

local function stones(index, level, direction)
	local size = level.Pad - settings.StoneInset
	return { offset = direction * (index - 2) * level.Shift, width = size, length = size }
end

local function moving(index, level, direction)
	local pad = basic(index, level)
	if index ~= 2 and settings.MovingEnabled then
		pad.motion = if index == 1 then direction else -direction
	end
	return pad
end

local catalog = {
	{ id = "BasicPlatforms", minLevel = 1, generate = basic },
	{ id = "ZigzagPlatforms", minLevel = 1, generate = zigzag },
	{ id = "SpiralStairs", minLevel = 1, generate = spiral },
	{ id = "SteppingStones", minLevel = 1, generate = stones },
	{ id = "MovingPlatforms", minLevel = 2, generate = moving },
	{ id = "NarrowBeams", minLevel = 3, generate = beam },
}

local Obstacles = {}

function Obstacles.choose(random, level, previous)
	if not previous then
		return catalog[1]
	end
	local options = {}
	for _, pattern in catalog do
		if pattern.minLevel <= level and pattern ~= previous then
			table.insert(options, pattern)
		end
	end
	return options[random:NextInteger(1, #options)]
end

-- A physical carriage carries standing avatars through friction. Only its
-- target changes during play. The rail bounds all possible landing positions.
function Obstacles.mount(platform, stripe, direction)
	local rail = platform:Clone()
	rail.Name = "Guide"
	rail.Size = Vector3.one
	rail.Transparency = 1
	rail.CanCollide = false
	rail.CanQuery = false
	rail.CastShadow = false
	rail.Parent = platform.Parent

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = platform
	weld.Part1 = stripe
	weld.Parent = platform
	stripe.Massless = true
	stripe.Anchored = false

	local slide = Instance.new("PrismaticConstraint")
	slide.Attachment0 = Instance.new("Attachment", rail)
	slide.Attachment1 = Instance.new("Attachment", platform)
	slide.LimitsEnabled = true
	slide.LowerLimit = -settings.Travel
	slide.UpperLimit = settings.Travel
	slide.ActuatorType = Enum.ActuatorType.Servo
	slide.ServoMaxForce = 100000
	slide.Speed = settings.SlideSpeed
	slide.Parent = rail
	platform.Anchored = false
	if not platform:CanSetNetworkOwnership() then
		platform.Anchored = true
		rail:Destroy()
		return nil
	end
	platform:SetNetworkOwner(nil)
	return { slide = slide, direction = direction }
end

return Obstacles

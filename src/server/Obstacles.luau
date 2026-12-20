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

local function mixed(index, level, direction)
	if index == 2 then
		return beam(index, level)
	end
	return stones(index, level, direction)
end

local function rotating(index, level, direction)
	if index ~= 2 or not settings.MovingEnabled then
		return basic(index, level)
	end
	local size = settings.RotatingSize
	return { width = size.X, length = size.Y, spin = direction }
end

local function alternating(index, level, direction)
	if index == 2 and settings.MovingEnabled then
		return { twins = direction, width = settings.TwinWidth, length = level.Pad }
	end
	return basic(index, level)
end

local function shuttle(index, level, direction)
	if index ~= 2 then
		return beam(index, level)
	end
	local pad = basic(index, level)
	if settings.MovingEnabled then
		pad.motion = direction
	end
	return pad
end

local function switchingBeams(index, level, direction)
	if index == 2 then
		return alternating(index, level, direction)
	end
	return beam(index, level)
end

local function crosswind(index, level, direction)
	if index == 2 then
		return rotating(index, level, direction)
	end
	return moving(index, level, direction)
end

local catalog = {
	{ id = "BasicPlatforms", minLevel = 1, generate = basic },
	{ id = "ZigzagPlatforms", minLevel = 1, generate = zigzag },
	{ id = "SpiralStairs", minLevel = 1, generate = spiral },
	{ id = "SteppingStones", minLevel = 1, generate = stones },
	{ id = "MovingPlatforms", minLevel = 2, generate = moving },
	{ id = "RotatingBeams", minLevel = 2, generate = rotating },
	{ id = "MixedParkour", minLevel = 2, generate = mixed },
	{ id = "NarrowBeams", minLevel = 3, generate = beam },
	{ id = "AlternatingPlatforms", minLevel = 3, generate = alternating },
	{ id = "Shuttle", minLevel = 4, generate = shuttle },
	{ id = "SwitchingBeams", minLevel = 5, generate = switchingBeams },
	{ id = "Crosswind", minLevel = 6, generate = crosswind },
}

local Obstacles = {}

function Obstacles.choose(random, level, previous, used, entering)
	if not previous then
		used[catalog[1]] = true
		return catalog[1]
	end
	local options = {}
	for _, pattern in catalog do
		if pattern.minLevel <= level and not used[pattern] then
			if entering and pattern.minLevel == level then
				used[pattern] = true
				return pattern
			end
			table.insert(options, pattern)
		end
	end
	if #options == 0 then
		table.clear(used)
		for _, pattern in catalog do
			if pattern.minLevel <= level and pattern ~= previous then
				table.insert(options, pattern)
			end
		end
	end
	local chosen = options[random:NextInteger(1, #options)]
	used[chosen] = true
	return chosen
end

-- Bend the route between fixed corners. The middle pad takes the full bend.
-- Leave headroom around turns and reserve clearance for the entire rail.
function Obstacles.layout(pattern, level, random, launch, guardTurn)
	local direction = random:NextInteger(0, 1) * 2 - 1
	local bend = random:NextNumber(0.55, 1) * level.Bend * (random:NextInteger(0, 1) * 2 - 1)
	local stagger = random:NextNumber(0.5, 1) * level.Stagger * (random:NextInteger(0, 1) * 2 - 1)
	local spacing = random:NextNumber(-level.Spacing, level.Spacing)
	if launch then
		bend, stagger, spacing = 0, 0, 0
	elseif pattern.generate == rotating or pattern.generate == crosswind then
		spacing = -math.abs(spacing)
	end
	if pattern.generate == moving or pattern.generate == crosswind then
		-- The outside end of either rail must still reach the middle pad,
		-- even when the previous turn forces the first rail outwards.
		bend = if guardTurn then math.abs(bend) else math.max(-3, bend)
	end
	local steps = {}
	for index = 1, settings.Steps - 1 do
		local spec = pattern.generate(index, level, direction)
		local middle = index == 2
		local shift = if middle then bend else bend * 0.5
		if pattern.generate == zigzag then
			shift = bend * 0.25
		end
		local travel = if spec.motion then level.Travel else 0
		local inward = if middle then -7 else -3.4
		if index == 1 and guardTurn then
			inward = 0
		end
		spec.offset = math.max(inward + travel, (spec.offset or 0) + shift)
		local delta = if middle then 0 elseif index == 1 then spacing else -spacing
		spec.distance = spec.distance or settings.Side * index / settings.Steps + delta
		spec.stagger = if middle then 0 else stagger
		steps[index] = spec
	end
	local last = steps[#steps]
	return steps, last.offset < (if last.motion then level.Travel else 0)
end

-- A physical carriage carries standing avatars through friction. Only its
-- target changes during play. The rail bounds all possible landing positions.
function Obstacles.mount(platform, stripe, spec, level)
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

	local pivot = Instance.new("Attachment", rail)
	local carriage = Instance.new("Attachment", platform)
	local joint
	if spec.spin then
		pivot.CFrame = CFrame.Angles(0, 0, math.pi / 2)
		carriage.CFrame = pivot.CFrame
		joint = Instance.new("HingeConstraint")
		joint.ActuatorType = Enum.ActuatorType.Motor
		joint.MotorMaxTorque = 100000
		joint.AngularVelocity = 2 * math.pi * spec.spin / level.RotationPeriod
	else
		joint = Instance.new("PrismaticConstraint")
		joint.LimitsEnabled = true
		joint.LowerLimit = -level.Travel
		joint.UpperLimit = level.Travel
		joint.ActuatorType = Enum.ActuatorType.Servo
		joint.ServoMaxForce = 100000
		joint.Speed = 2 * math.pi * level.Travel / level.Period
	end
	joint.Attachment0 = pivot
	joint.Attachment1 = carriage
	joint.Parent = rail
	platform.Anchored = false
	if not platform:CanSetNetworkOwnership() then
		platform.Anchored = true
		rail:Destroy()
		return nil
	end
	platform:SetNetworkOwner(nil)
	return joint
end

-- A safe neighbour appears before the old tile turns off. The warning
-- interval is longer than a full jump, even when two players arrive together.
function Obstacles.updateTwins(pair, elapsed)
	local period = pair.period
	local step = math.floor(elapsed / period)
	local warning = elapsed % period >= period - settings.SwitchWarning
	local first = if step % 2 == 0 then 1 else 2
	if pair.first == first and pair.warning == warning then
		return
	end
	pair.first = first
	pair.warning = warning
	for index, tile in pair.tiles do
		local fading = index == first and warning
		local solid = index == first or warning
		tile.slab.CanCollide = solid
		tile.slab.CanQuery = solid
		tile.slab.Transparency = if solid then 0 else 0.85
		tile.slab.Color = if fading then Color3.fromRGB(205, 109, 46) else pair.color
		tile.stripe.Color = if fading then Color3.fromRGB(255, 188, 68) else Color3.fromRGB(59, 255, 212)
		tile.stripe.Transparency = if solid then 0 else 0.8
		for _, bar in tile.arrow do
			bar.Transparency = if fading then 0 else 1
		end
	end
end

return Obstacles

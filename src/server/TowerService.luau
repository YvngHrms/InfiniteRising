local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local Geometry = require(script.Parent.Geometry)
local Obstacles = require(script.Parent.Obstacles)

local Tower = {}
local settings = Config.Tower
local turn = CFrame.Angles(0, math.pi / 2, 0)
local metal = Color3.fromRGB(28, 39, 64)
local cyan = Color3.fromRGB(59, 255, 212)

local function bandAt(bands, height)
	local meters = (height - settings.BaseY) / Config.StudsPerMeter
	for index = #bands, 1, -1 do
		if meters >= bands[index].Meters then
			return index
		end
	end
	return 1
end

local function platform(segment, frame, spec, biome)
	local size = Vector3.new(spec.width, settings.Thickness, spec.length)
	local center = frame * CFrame.new(0, -size.Y / 2, 0)
	local slab = Geometry.block(segment.model, "Step", size, center, biome.Surface, biome.Material, true)
	local edge = frame * CFrame.new(0, -size.Y * 0.33, size.Z / 2)
	local stripe = Geometry.light(segment.model, Vector3.new(size.X * 0.82, 0.18, 0.08),
		edge, spec.motion and cyan or biome.Accent)
	if spec.motion then
		local motion = Obstacles.mount(slab, stripe, spec.motion)
		if motion then
			slab.Color = biome.Surface:Lerp(cyan, 0.35)
			table.insert(segment.motions, motion)
		else
			stripe.Color = biome.Accent
		end
	end
end

local function decorate(segment, biome, side)
	local center = CFrame.new(0, segment.entry.Y + segment.height / 2, 0)
	local shaft = center * CFrame.Angles(0, side * math.pi / 2, 0)
	Geometry.block(segment.model, "Spine", Vector3.new(11, segment.height, 11),
		shaft, metal, Enum.Material.Metal)
	Geometry.block(segment.model, "Collar", Vector3.new(12, 0.65, 12),
		shaft * CFrame.new(0, -segment.height / 2, 0), biome.Trim, Enum.Material.Metal)
	for _, sign in { -1, 1 } do
		Geometry.light(segment.model, Vector3.new(0.16, segment.height * 0.72, 0.4),
			shaft * CFrame.new(sign * 5.5, 0, sign * 4.5), biome.Trim)
	end
	local marker = shaft * CFrame.new(38, 0, -14)
	Geometry.block(segment.model, "Beacon", Vector3.new(2, segment.height * 1.65, 2),
		marker, metal, Enum.Material.Metal)
	Geometry.light(segment.model, Vector3.new(2.1, 0.7, 2.1), marker, biome.Accent)
end

local function generate(tower)
	local entry = tower.top
	local levelIndex = bandAt(Config.Difficulty, entry.Y)
	local level = Config.Difficulty[levelIndex]
	local biome = Config.Biomes[bandAt(Config.Biomes, entry.Y)]
	local pattern = Obstacles.choose(tower.random, levelIndex, tower.previous)
	local direction = tower.random:NextInteger(0, 1) * 2 - 1
	local height = settings.Steps * level.Rise
	local exit = entry * CFrame.new(0, height, -settings.Side)
	local segment = {
		model = Instance.new("Model"), motions = {}, entry = entry, exit = exit * turn,
		height = height, difficulty = level.Name, id = pattern.id,
	}
	segment.model.Name = string.format("%03d_%s", tower.index + 1, segment.id)
	segment.model:SetAttribute("Difficulty", segment.difficulty)
	segment.model:SetAttribute("Biome", biome.Name)
	segment.model.Parent = tower.folder
	for index = 1, settings.Steps - 1 do
		local spec = pattern.generate(index, level, direction)
		local distance = spec.distance or settings.Side * index / settings.Steps
		local frame = entry * CFrame.new(spec.offset or 0, level.Rise * index, -distance)
		platform(segment, frame, spec, biome)
	end
	platform(segment, exit, { width = settings.Landing, length = settings.Landing }, biome)
	Geometry.arrow(segment.model, segment.exit, biome.Accent)
	decorate(segment, biome, tower.index % 4)

	tower.index += 1
	tower.top = segment.exit
	tower.previous = pattern
	table.insert(tower.segments, segment)
end

function Tower.update(tower, leaderY, lavaY, elapsed)
	while tower.segments[1] and tower.segments[1].exit.Y + settings.Thickness < lavaY do
		local old = table.remove(tower.segments, 1)
		old.model:Destroy()
	end
	local maxRise = Config.Difficulty[#Config.Difficulty].Rise * settings.Steps
	while tower.top.Y - leaderY < settings.LookAhead * maxRise do
		if #tower.segments >= settings.MaxSegments or tower.top.Y + maxRise > settings.BaseY + settings.MaxHeight then
			warn("Course safety limit reached. Ending the round.")
			return false
		end
		generate(tower)
	end
	local offset = settings.Travel * math.sin(2 * math.pi * elapsed / settings.Period)
	for _, segment in tower.segments do
		for _, motion in segment.motions do
			motion.slide.TargetPosition = offset * motion.direction
		end
	end
	return true
end

function Tower.create(folder, seed)
	local half = settings.Side / 2
	local start = Vector3.new(half, settings.BaseY, half)
	local tower = {
		folder = folder, start = start, top = CFrame.new(start),
		random = Random.new(seed), segments = {}, index = 0,
	}
	local size = settings.BaseSize
	Geometry.block(folder, "Launch", size, CFrame.new(start - Vector3.yAxis * size.Y / 2),
		Config.Biomes[1].Surface, Enum.Material.Metal, true)
	Geometry.arrow(folder, CFrame.new(start) * CFrame.new(0, 0, -3.4), Config.Biomes[1].Accent)
	Tower.update(tower, start.Y, -math.huge, 0)
	return tower
end

return Tower

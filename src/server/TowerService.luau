local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local Geometry = require(script.Parent.Geometry)
local Obstacles = require(script.Parent.Obstacles)

local Tower = {}
local settings = Config.Tower
local turn = CFrame.Angles(0, math.pi / 2, 0)
local metal = Color3.fromRGB(28, 39, 64)
local cyan = Color3.fromRGB(59, 255, 212)

local segmentHeight = Config.BiomeMeters * Config.StudsPerMeter / settings.SegmentsPerBiome

local function platform(segment, frame, spec, biome)
	local size = Vector3.new(spec.width, settings.Thickness, spec.length)
	local center = frame * CFrame.new(0, -size.Y / 2, 0)
	local slab = Geometry.block(segment.model, "Step", size, center, biome.Surface, biome.Material, true)
	local edge = frame * CFrame.new(0, -size.Y * 0.33, size.Z / 2)
	local stripe = Geometry.light(segment.model, Vector3.new(size.X * 0.82, 0.18, 0.08),
		edge, biome.Accent)
	if spec.motion or spec.spin then
		local motion = Obstacles.mount(slab, stripe, spec, segment.level)
		if motion then
			slab.Color = biome.Surface:Lerp(cyan, 0.35)
			stripe.Color = cyan
			if spec.motion then
				table.insert(segment.motions, { slide = motion, direction = spec.motion })
			end
		end
	end
	return slab, stripe
end

local function twins(segment, frame, spec, biome)
	local pair = { tiles = {}, color = biome.Surface, period = segment.level.SwitchPeriod }
	local spacing = spec.twins * (spec.width + settings.TwinGap) / 2
	for _, x in { spacing, -spacing } do
		local tile = frame * CFrame.new(x, 0, 0)
		local slab, stripe = platform(segment, tile, spec, biome)
		local towardsOther = tile * CFrame.Angles(0, math.sign(x) * math.pi / 2, 0)
		local arrow = Geometry.arrow(segment.model, towardsOther, Color3.fromRGB(255, 242, 192))
		table.insert(pair.tiles, { slab = slab, stripe = stripe, arrow = arrow })
	end
	segment.twins = pair
end

local function decorate(segment, biome, side)
	local center = CFrame.new(0, segment.entry.Y + segment.height / 2, 0)
	local shaft = center * CFrame.Angles(0, side * math.pi / 2, 0)
	Geometry.block(segment.model, "Spine", Vector3.new(11, segment.height, 11),
		shaft, biome.Core, biome.Material)
	Geometry.block(segment.model, "Collar", Vector3.new(12, 0.65, 12),
		shaft * CFrame.new(0, -segment.height / 2, 0), biome.Trim, Enum.Material.Metal)
	local band = shaft * CFrame.new(0, -segment.height / 2 + 0.45, 0)
	Geometry.light(segment.model, Vector3.new(11.25, 0.13, 11.25), band, biome.Accent)
	for _, sign in { -1, 1 } do
		Geometry.light(segment.model, Vector3.new(0.16, segment.height * 0.72, 0.4),
			shaft * CFrame.new(sign * 5.5, 0, sign * 4.5), biome.Trim)
	end
	local marker = shaft * CFrame.new(38, 0, -14)
	if biome.Landmark == "Shard" then
		local angle = math.rad(45)
		local diamond = marker * CFrame.Angles(angle, 0, 0)
		Geometry.block(segment.model, "Shard", Vector3.new(2, 7, 7), diamond, biome.Core, biome.Material)
		Geometry.light(segment.model, Vector3.new(1.5, 7.3, 7.3), diamond, biome.Trim)
	elseif biome.Landmark == "Arch" then
		for _, sign in { -1, 1 } do
			Geometry.block(segment.model, "Pillar", Vector3.new(2, 10, 2),
				marker * CFrame.new(0, -1, sign * 4), biome.Surface, biome.Material)
		end
		Geometry.block(segment.model, "Lintel", Vector3.new(3, 1.8, 12),
			marker * CFrame.new(0, 4, 0), biome.Core, biome.Material)
		Geometry.light(segment.model, Vector3.new(3.1, 0.3, 12), marker * CFrame.new(0, 4, 0), biome.Accent)
	elseif biome.Landmark == "Crystal" then
		for i = -1, 1 do
			local crystal = marker * CFrame.new(0, 0, i * 3) * CFrame.Angles(-i * 0.45, 0.6, 0)
			Geometry.light(segment.model, Vector3.new(1.5, 12 - math.abs(i) * 5, 1.5),
				crystal, if i == 0 then biome.Accent else biome.Trim)
		end
	elseif biome.Landmark == "Rift" then
		local rift = marker * CFrame.Angles(0.35, 0, 0)
		for i = 0, 3 do
			local edge = rift * CFrame.Angles(i * math.pi / 2, 0, 0) * CFrame.new(0, 0, 5)
			Geometry.light(segment.model, Vector3.new(0.45, 10.45, 0.45), edge, biome.Trim)
		end
		Geometry.light(segment.model, Vector3.new(1, 6, 1), rift, biome.Accent)
	elseif biome.Landmark == "Vent" then
		Geometry.block(segment.model, "Vent", Vector3.new(4, 14, 8), marker, biome.Core, biome.Material)
		for i = -1, 1 do
			Geometry.light(segment.model, Vector3.new(4.3, 0.65, 8.3), marker * CFrame.new(0, i * 3, 0), biome.Trim)
		end
	else
		Geometry.block(segment.model, "Beacon", Vector3.new(2, segment.height * 1.65, 2),
			marker, metal, Enum.Material.Metal)
		Geometry.light(segment.model, Vector3.new(2.1, 0.7, 2.1), marker, biome.Accent)
	end
end

local function generate(tower, elapsed)
	local entry = tower.top
	local stage = 1 + math.floor(tower.index / settings.SegmentsPerBiome)
	local entering = tower.index % settings.SegmentsPerBiome == 0
	local level = Config.difficultyFor(stage)
	local biome = Config.biomeFor(stage)
	local pattern = Obstacles.choose(tower.random, stage, tower.previous, tower.used, entering)
	local steps, guardTurn = Obstacles.layout(pattern, level, tower.random, tower.index == 0, tower.guardTurn)
	tower.guardTurn = guardTurn
	local exit = entry * CFrame.new(0, segmentHeight, -settings.Side)
	local segment = {
		model = Instance.new("Model"), motions = {}, entry = entry, exit = exit * turn,
		height = segmentHeight, level = level, id = pattern.id,
	}
	segment.model.Name = string.format("%03d_%s", tower.index + 1, segment.id)
	segment.model:SetAttribute("Difficulty", stage)
	segment.model:SetAttribute("Biome", biome.Name)
	segment.model.Parent = tower.folder
	for index, spec in steps do
		local rise = segmentHeight * index / settings.Steps + spec.stagger
		local frame = entry * CFrame.new(spec.offset, rise, -spec.distance)
		if spec.spin then
			frame *= CFrame.Angles(0, spec.spin * 2 * math.pi * elapsed / level.RotationPeriod, 0)
		end
		if spec.twins then
			twins(segment, frame, spec, biome)
		else
			platform(segment, frame, spec, biome)
		end
	end
	-- The shared corner at exactly 100 m belongs to the new biome.
	local boundary = (tower.index + 1) % settings.SegmentsPerBiome == 0
	local nextBiome = if boundary then Config.biomeFor(stage + 1) else biome
	platform(segment, exit, { width = settings.Landing, length = settings.Landing }, nextBiome)
	local landing = segment.exit * CFrame.new(0, -settings.Thickness, 0)
	local rim = settings.Landing + 0.18
	Geometry.block(segment.model, "Landing trim", Vector3.new(rim, 0.32, rim), landing, nextBiome.Trim,
		if boundary then Enum.Material.Neon else Enum.Material.Metal)
	Geometry.arrow(segment.model, segment.exit, nextBiome.Accent)
	decorate(segment, biome, tower.index % 4)

	tower.index += 1
	tower.top = segment.exit
	tower.previous = pattern
	table.insert(tower.segments, segment)
	if segment.twins or #segment.motions > 0 then
		tower.animated[segment] = true
	end
end

function Tower.update(tower, leaderY, lavaY, elapsed)
	while tower.segments[1] and tower.segments[1].exit.Y + settings.Thickness < lavaY do
		local old = table.remove(tower.segments, 1)
		tower.animated[old] = nil
		old.model:Destroy()
	end
	while tower.top.Y - leaderY < settings.LookAhead * segmentHeight do
		if #tower.segments >= settings.MaxSegments or tower.top.Y + segmentHeight > settings.BaseY + settings.MaxHeight then
			warn("Course safety limit reached. Ending the round.")
			return false
		end
		generate(tower, elapsed)
	end
	for segment in tower.animated do
		if segment.twins then
			Obstacles.updateTwins(segment.twins, elapsed)
		end
		for _, motion in segment.motions do
			local level = segment.level
			local offset = level.Travel * math.sin(2 * math.pi * elapsed / level.Period)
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
		random = Random.new(seed), segments = {}, animated = {}, used = {}, index = 0,
	}
	local size = settings.BaseSize
	Geometry.block(folder, "Launch", size, CFrame.new(start - Vector3.yAxis * size.Y / 2),
		Config.Biomes[1].Surface, Enum.Material.Metal, true)
	Geometry.arrow(folder, CFrame.new(start) * CFrame.new(0, 0, -3.4), Config.Biomes[1].Accent)
	Tower.update(tower, start.Y, -math.huge, 0)
	return tower
end

return Tower

-- World distances and speeds use studs. Only scores and biome thresholds use game meters.
local Config = {
	StudsPerMeter = 2,
	BiomeMeters = 100,
	WalkSpeed = 16,
	JumpPower = 50,
	Data = {
		Profiles = "InfiniteRising_Profiles",
		WorldBest = "InfiniteRising_Heights_v1",
		DailyBest = "InfiniteRising_Daily_v1",
		Autosave = 90,
		WorldRefresh = 90,
		WorldSize = 10,
		Attempts = 3,
	},
	Rewards = {
		MinimumMeters = 5,
		Participation = 2,
		MetersPerCoin = 5,
		PersonalBest = 4,
		Win = 5,
		DailyMeters = 25,
		DailyBonus = 25,
	},
	-- Leave IDs unset until the matching offers belong to this experience.
	-- Enabled controls new sales. Keep existing IDs for owners and pending receipts.
	Monetization = {
		Enabled = false,
		UniverseId = nil,
		CoinPack = { Id = nil, Amount = 100 },
		Passes = {
			Comet = { Id = nil, Name = "Comet", Kind = "Trail", Sparkles = true,
				Color = Color3.fromRGB(102, 222, 255), EndColor = Color3.fromRGB(253, 248, 218) },
			Shatter = { Id = nil, Name = "Star Shatter", Kind = "Burst", Burst = true,
				Color = Color3.fromRGB(255, 142, 194) },
			Prism = { Id = nil, Name = "Prism", Kind = "Set",
				Color = Color3.fromRGB(135, 255, 223), EndColor = Color3.fromRGB(176, 128, 255) },
			Eclipse = { Id = nil, Name = "VIP Eclipse", Kind = "Set", Burst = true,
				Color = Color3.fromRGB(255, 205, 86), EndColor = Color3.fromRGB(255, 117, 97) },
		},
	},
	Cosmetics = {
		Tide = { Name = "Tidal Wake", Kind = "Trail", Price = 12, Color = Color3.fromRGB(57, 245, 220) },
		Nova = { Name = "Supernova", Kind = "Trail", Price = 35, Color = Color3.fromRGB(255, 151, 59) },
		Iris = { Name = "Iris", Kind = "Aura", Price = 60, Color = Color3.fromRGB(188, 128, 255) },
		Aurora = { Name = "Aurora", Kind = "Trail", Price = 95, Color = Color3.fromRGB(116, 255, 147),
			EndColor = Color3.fromRGB(121, 93, 255) },
		Solar = { Name = "Solar Halo", Kind = "Aura", Price = 150, Color = Color3.fromRGB(255, 220, 96) },
	},
	Music = {
		Asset = "rbxassetid://1842960025", -- Infinite Void, APM Official / Roblox Creator Store
		LobbyVolume = 0.13,
		ClimbVolume = 0.22,
	},
	Round = {
		EliminationTime = 1.45,
		Intermission = 6,
		Countdown = 3,
		Duration = 480,
		Results = 5,
		Tick = 0.1,
		FixedSeed = nil, -- Set an integer to replay a route.
	},
	Lobby = {
		Center = Vector3.new(20, 42, 116),
		Size = Vector3.new(52, 2, 36),
		ReturnDrop = 12,
	},
	Tower = {
		BaseY = 40,
		BaseSize = Vector3.new(15, 1, 10),
		SpawnSpacing = 3,
		Side = 40,
		Steps = 4,
		SegmentsPerBiome = 16,
		Thickness = 1,
		Landing = 9.2,
		BeamLength = 9,
		StoneInset = 0.9,
		LookAhead = 5,
		MaxSegments = 128,
		MaxHeight = 4096,
		MovingEnabled = true,
		RotatingSize = Vector2.new(5.8, 10),
		TwinWidth = 5.2,
		TwinGap = 0.7,
		SwitchWarning = 1.4,
	},
	Biomes = {
		{
			Name = "The Facility", Landmark = "Beacon",
			Surface = Color3.fromRGB(82, 115, 150), Material = Enum.Material.Metal,
			Accent = Color3.fromRGB(71, 227, 255), Trim = Color3.fromRGB(42, 115, 255),
			Fog = Color3.fromRGB(21, 33, 65), Ambient = Color3.fromRGB(112, 132, 170),
			Core = Color3.fromRGB(29, 45, 70), Tint = Color3.fromRGB(232, 247, 255),
		},
		{
			Name = "Neon Abyss", Landmark = "Shard",
			Surface = Color3.fromRGB(119, 90, 171), Material = Enum.Material.SmoothPlastic,
			Accent = Color3.fromRGB(206, 147, 255), Trim = Color3.fromRGB(119, 68, 242),
			Fog = Color3.fromRGB(35, 18, 68), Ambient = Color3.fromRGB(151, 110, 192),
			Core = Color3.fromRGB(47, 29, 74), Tint = Color3.fromRGB(250, 230, 255),
		},
		{
			Name = "Sky Ruins", Landmark = "Arch",
			Surface = Color3.fromRGB(186, 152, 100), Material = Enum.Material.Sandstone,
			Accent = Color3.fromRGB(255, 230, 129), Trim = Color3.fromRGB(70, 193, 172),
			Fog = Color3.fromRGB(68, 117, 140), Ambient = Color3.fromRGB(182, 170, 142),
			Core = Color3.fromRGB(86, 75, 64), Tint = Color3.fromRGB(255, 248, 227),
		},
		{
			Name = "Frozen Heights", Landmark = "Crystal",
			Surface = Color3.fromRGB(133, 188, 208), Material = Enum.Material.SmoothPlastic,
			Accent = Color3.fromRGB(223, 255, 253), Trim = Color3.fromRGB(65, 205, 252),
			Fog = Color3.fromRGB(79, 125, 175), Ambient = Color3.fromRGB(152, 191, 224),
			Core = Color3.fromRGB(40, 85, 140), Tint = Color3.fromRGB(211, 240, 255),
		},
		{
			Name = "The Void", Landmark = "Rift",
			Surface = Color3.fromRGB(88, 65, 118), Material = Enum.Material.Slate,
			Accent = Color3.fromRGB(255, 114, 198), Trim = Color3.fromRGB(169, 59, 228),
			Fog = Color3.fromRGB(15, 8, 35), Ambient = Color3.fromRGB(135, 105, 163),
			Core = Color3.fromRGB(29, 17, 47), Tint = Color3.fromRGB(255, 220, 247),
		},
		{
			Name = "Magma Core", Landmark = "Vent",
			Surface = Color3.fromRGB(132, 84, 70), Material = Enum.Material.Basalt,
			Accent = Color3.fromRGB(255, 214, 109), Trim = Color3.fromRGB(255, 106, 50),
			Fog = Color3.fromRGB(75, 25, 30), Ambient = Color3.fromRGB(183, 118, 100),
			Core = Color3.fromRGB(58, 34, 37), Tint = Color3.fromRGB(255, 229, 212),
		},
	},
	Lava = {
		Depth = 14,
		Width = 100,
		Grace = 5,
		InitialSpeed = 1.1,
		ClassicSpeed = 3.9,
		CatchUpDistance = 40,
		MinimumDistance = 17,
		CatchUpTime = 3,
		MaxSpeed = 8.5,
		DailyRampTime = 35,
		DailyCruise = 4.1,
		DailyAcceleration = 0.011,
		DailyMaxSpeed = 5.85,
		WarningDistance = 12,
		SoundId = nil, -- Optional licensed loop.
	},
	Validation = {
		MaxRadius = 46,
		MaxClimbRate = 7.5,
		JumpAllowance = 10,
		UnsupportedRise = 16,
		GroundTolerance = 2,
		CorrectionWindow = 0.6,
		PositionSlack = 12,
	},
}

function Config.stageAt(meters)
	return 1 + math.floor(math.max(0, meters) / Config.BiomeMeters)
end

function Config.biomeFor(stage)
	return Config.Biomes[1 + (stage - 1) % #Config.Biomes]
end

-- Only the scenery cycles. Each stage closes 20% of the remaining distance
-- to the tuning limits, so jumps stay reachable even after several laps.
function Config.pressure(stagesClimbed)
	return 1 - 0.8 ^ stagesClimbed
end

function Config.difficultyFor(stage)
	local p = Config.pressure(stage - 1)
	return {
		Pad = 8.8 - 2 * p,
		Beam = 5.5 - 1.8 * p,
		Shift = 2.5 + 2 * p,
		Bend = 3 + 2.5 * p,
		Stagger = 0.22 + 0.6 * p,
		Spacing = 0.35 + 0.5 * p,
		Travel = 1.6 + 1.4 * p,
		Period = 5.4 - 2 * p,
		RotationPeriod = 15 - 7 * p,
		SwitchPeriod = 4.6 - 2 * p,
	}
end

return Config

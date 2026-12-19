-- World distances and speeds use studs. Only scores and biome thresholds use game meters.
return {
	StudsPerMeter = 2,
	WalkSpeed = 16,
	JumpPower = 50,
	Round = {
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
		Thickness = 1,
		Landing = 9,
		BeamLength = 9,
		StoneInset = 1.1,
		LookAhead = 5,
		MaxSegments = 128,
		MaxHeight = 4096,
		MovingEnabled = true,
		Travel = 1.8,
		Period = 5,
		SlideSpeed = 3,
	},
	-- A segment spans one side of the central shaft.
	Difficulty = {
		{ Name = "Easy",    Meters = 0,   Rise = 3.0, Pad = 8.6, Shift = 2.0, Beam = 5.6 },
		{ Name = "Normal",  Meters = 100, Rise = 3.2, Pad = 8.0, Shift = 2.3, Beam = 5.0 },
		{ Name = "Hard",    Meters = 200, Rise = 3.4, Pad = 7.5, Shift = 2.6, Beam = 4.5 },
		{ Name = "Extreme", Meters = 350, Rise = 3.5, Pad = 7.0, Shift = 2.9, Beam = 4.0 },
		{ Name = "Insane",  Meters = 500, Rise = 3.6, Pad = 6.6, Shift = 3.1, Beam = 3.6 },
	},
	Biomes = {
		{
			Name = "The Facility", Meters = 0,
			Surface = Color3.fromRGB(71, 100, 137), Material = Enum.Material.Metal,
			Accent = Color3.fromRGB(71, 227, 255), Trim = Color3.fromRGB(42, 115, 255),
			Fog = Color3.fromRGB(21, 33, 65), Ambient = Color3.fromRGB(112, 132, 170),
		},
		{
			Name = "Neon Abyss", Meters = 100,
			Surface = Color3.fromRGB(110, 82, 157), Material = Enum.Material.SmoothPlastic,
			Accent = Color3.fromRGB(206, 147, 255), Trim = Color3.fromRGB(119, 68, 242),
			Fog = Color3.fromRGB(35, 18, 68), Ambient = Color3.fromRGB(151, 110, 192),
		},
	},
	Lava = {
		Depth = 14,
		Width = 100,
		Grace = 4,
		InitialSpeed = 1.1,
		Acceleration = 0.013,
		MaxSpeed = 5.2,
		CatchUpDistance = 400,
		WarningDistance = 10,
		SoundId = nil, -- Optional licensed loop.
	},
	Validation = {
		MaxRadius = 46,
		MaxClimbRate = 7.5,
		JumpAllowance = 10,
		PositionSlack = 12,
	},
}

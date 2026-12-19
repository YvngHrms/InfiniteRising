local shared = game.ReplicatedStorage.InfiniteRising
local Config = require(shared.Config)
local passes = Config.Monetization.Passes

local Cosmetics = {}

function Cosmetics.burst(player, position)
	local key = player:GetAttribute("PassStyle")
	local style = passes[key]
	shared.LobbyAction:FireAllClients("Burst", player, position, if style and style.Burst then key else "Default")
end

function Cosmetics.apply(character, id)
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then
		return
	end
	for _, name in { "RiseStyle", "RiseOutline", "RiseStars", "RiseTop", "RiseBottom" } do
		local previous = root:FindFirstChild(name)
		if previous then
			previous:Destroy()
		end
	end

	local item = Config.Cosmetics[id] or passes[id]
	if not item or item.Kind == "Burst" then
		return
	end
	if item.Kind == "Aura" or item.Kind == "Set" then
		local outline = Instance.new("Highlight")
		outline.Name = "RiseOutline"
		outline.Adornee = character
		outline.DepthMode = Enum.HighlightDepthMode.Occluded
		outline.FillColor = item.Color
		outline.FillTransparency = 0.88
		outline.OutlineColor = item.Color
		outline.OutlineTransparency = 0.18
		outline.Parent = root
	end
	if item.Kind == "Aura" then
		return
	end
	if item.Sparkles then
		local stars = Instance.new("Sparkles")
		stars.Name = "RiseStars"
		stars.SparkleColor = item.Color
		stars.Parent = root
	end

	local top = Instance.new("Attachment")
	top.Name = "RiseTop"
	top.Position = Vector3.new(0, 0.25, 0.55)
	top.Parent = root
	local bottom = Instance.new("Attachment")
	bottom.Name = "RiseBottom"
	bottom.Position = Vector3.new(0, -0.5, 0.55)
	bottom.Parent = root

	local trail = Instance.new("Trail")
	trail.Name = "RiseStyle"
	trail.Attachment0 = top
	trail.Attachment1 = bottom
	trail.Color = ColorSequence.new(item.Color, item.EndColor or item.Color)
	trail.Transparency = NumberSequence.new(0.25, 1)
	trail.WidthScale = NumberSequence.new(1, 0)
	trail.LightEmission = 0.65
	trail.Lifetime = 0.38
	trail.MaxLength = 8
	trail.FaceCamera = true
	trail.Parent = root
end

return Cosmetics

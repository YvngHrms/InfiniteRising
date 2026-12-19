local Geometry = {}

function Geometry.block(parent, name, size, frame, color, material, solid)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = solid == true
	part.CanQuery = part.CanCollide
	part.CanTouch = false
	part.CastShadow = part.CanCollide
	part.Size = size
	part.CFrame = frame
	part.Color = color
	part.Material = material
	part.TopSurface = Enum.SurfaceType.Smooth
	part.BottomSurface = Enum.SurfaceType.Smooth
	part.Parent = parent
	return part
end

function Geometry.light(parent, size, frame, color)
	return Geometry.block(parent, "Light", size, frame, color, Enum.Material.Neon)
end

function Geometry.arrow(parent, frame, color)
	local bars = {}
	for _, sign in { -1, 1 } do
		local bar = frame * CFrame.new(sign * 0.63, 0.025, 0) * CFrame.Angles(0, -sign * math.pi / 4, 0)
		table.insert(bars, Geometry.light(parent, Vector3.new(2, 0.05, 0.35), bar, color))
	end
	return bars
end

return Geometry

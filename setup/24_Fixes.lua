local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')

local ground = WKS.Map.Scenery.Ground
local split = 0

for _, part in ground:GetChildren() do
	if part:IsA('BasePart') and part.Name == 'StreetGround' and part.Size.Z > part.Size.X * 2 then
		local other = nil

		for _, cross in ground:GetChildren() do
			if cross ~= part and cross:IsA('BasePart') and cross.Name == 'StreetGround' and cross.Size.X > cross.Size.Z * 2 then
				other = cross
			end
		end

		if other then
			local low = part.Position.Z - part.Size.Z / 2
			local high = part.Position.Z + part.Size.Z / 2
			local cutLow = other.Position.Z - other.Size.Z / 2
			local cutHigh = other.Position.Z + other.Size.Z / 2

			for _, span in {{low, cutLow}, {cutHigh, high}} do
				local length = span[2] - span[1]

				if length > 0.5 then
					local piece = part:Clone()
					piece.Size = Vector3.new(part.Size.X, part.Size.Y, length)
					piece.CFrame = CFrame.new(part.Position.X, part.Position.Y, (span[1] + span[2]) / 2)
					piece.Parent = ground
				end
			end

			part:Destroy()
			split += 1
		end
	end
end

local nudged = 0

for _, tree in WKS.Map.Scenery.Trees:GetChildren() do
	local tops = {}

	for _, part in tree:GetDescendants() do
		if part:IsA('BasePart') then
			local key = string.format('%.2f', part.Position.Y + part.Size.Y / 2)

			if tops[key] then
				part.CFrame += Vector3.new(0, 0.04 * tops[key], 0)
				tops[key] += 1
				nudged += 1
			else
				tops[key] = 1
			end
		end
	end
end

local glass = 0

for _, root in {RPS.Assets, WKS.Map} do
	for _, part in root:GetDescendants() do
		if part:IsA('BasePart') and part.Material == Enum.Material.Glass then
			part.Material = Enum.Material.SmoothPlastic
			part.Reflectance = math.max(part.Reflectance, 0.12)
			glass += 1
		end
	end
end

print('FIXES split', split, 'nudged', nudged, 'glass', glass)

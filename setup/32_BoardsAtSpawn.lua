local WKS = game:GetService('Workspace')
local SSG = game:GetService('ServerStorage')

local archive = SSG:FindFirstChild('Archive') or Instance.new('Folder')
archive.Name = 'Archive'
archive.Parent = SSG

local boards = WKS.Map.Leaderboards
local center = WKS.Map.Spawn:GetPivot().Position
local DISTANCE = 40

local spots = {
	Houses = Vector3.new(1, 0, 1),
	Earned = Vector3.new(-1, 0, 1),
	Likes = Vector3.new(1, 0, -1)
}

local function groundAt(Position: Vector3, Ignore: {Instance}): number
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = Ignore

	local hit = WKS:Raycast(Position + Vector3.new(0, 120, 0), Vector3.new(0, -300, 0), params)

	return if hit then hit.Position.Y else center.Y
end

for name, direction in spots do
	local model = boards:FindFirstChild(name)
	local base = model and model:FindFirstChild('Base')

	if not model or not base then
		continue
	end

	local flat = Vector3.new(center.X, 0, center.Z) + direction.Unit * DISTANCE
	local y = groundAt(flat, {model})
	local oldFace = base.CFrame * CFrame.new(0, -0.5, 0)
	local offset = oldFace:ToObjectSpace(model:GetPivot())
	local newFace = CFrame.lookAt(Vector3.new(flat.X, y, flat.Z), Vector3.new(center.X, y, center.Z))

	model:PivotTo(newFace * offset)

	for _, item in WKS.Map:GetDescendants() do
		if item:IsA('BasePart') and item.Parent and item.Parent.Name == 'Trees' and (Vector3.new(item.Position.X, 0, item.Position.Z) - flat).Magnitude < 13 then
			item.Parent = archive
		end
	end
end

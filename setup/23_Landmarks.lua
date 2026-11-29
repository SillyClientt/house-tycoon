local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')

local M = Enum.Material
local map = WKS.Map
local scenery = map.Scenery
local terrain = WKS.Terrain
local rng = Random.new(77)

local WOOD = Color3.fromRGB(150, 104, 68)
local DARK = Color3.fromRGB(110, 76, 50)
local WHITE = Color3.fromRGB(250, 248, 240)
local RED = Color3.fromRGB(196, 62, 58)
local INK = Color3.fromRGB(42, 30, 63)

local params = RaycastParams.new()
params.FilterType = Enum.RaycastFilterType.Include
params.FilterDescendantsInstances = {terrain, scenery:FindFirstChild('Ground') :: Instance}

local function ground(X: number, Z: number): number
	local hit = WKS:Raycast(Vector3.new(X, 400, Z), Vector3.new(0, -500, 0), params)

	return if hit then hit.Position.Y else 0
end

local function part(Parent: Instance, Props: {[string]: any}): Part
	local new = Instance.new('Part')
	new.Anchored = true
	new.CanTouch = false
	new.TopSurface = Enum.SurfaceType.Smooth
	new.BottomSurface = Enum.SurfaceType.Smooth
	new.Material = M.SmoothPlastic

	for key, value in Props do
		(new :: any)[key] = value
	end

	new.Parent = Parent

	return new
end

local function wedge(Parent: Instance, Props: {[string]: any}): WedgePart
	local new = Instance.new('WedgePart')
	new.Anchored = true
	new.CanTouch = false
	new.Material = M.SmoothPlastic

	for key, value in Props do
		(new :: any)[key] = value
	end

	new.Parent = Parent

	return new
end

local function clearAround(Center: Vector3, Radius: number)
	for _, folderName in {'Trees', 'Bushes', 'Flowers', 'Rocks'} do
		local folder = scenery:FindFirstChild(folderName)

		for _, item in if folder then folder:GetChildren() else {} do
			local at = if item:IsA('Model') then item:GetPivot().Position elseif item:IsA('BasePart') then item.Position else nil

			if at and (Vector3.new(at.X, 0, at.Z) - Vector3.new(Center.X, 0, Center.Z)).Magnitude < Radius then
				item:Destroy()
			end
		end
	end
end

local old = map:FindFirstChild('Leaderboards')

if old then
	old:Destroy()
end

local oldMarks = scenery:FindFirstChild('Places')

if oldMarks then
	oldMarks:Destroy()
end

local boards = Instance.new('Folder')
boards.Name = 'Leaderboards'
boards.Parent = map

local places = Instance.new('Folder')
places.Name = 'Places'
places.Parent = scenery

local removedTrees = 0

for index, info in {{'Houses', Vector3.new(80, 0, 80)}, {'Earned', Vector3.new(-80, 0, 80)}, {'Likes', Vector3.new(80, 0, -80)}} do
	local at = info[2]

	for _, item in map.Trees:GetChildren() do
		if item:IsA('BasePart') and (Vector3.new(item.Position.X, 0, item.Position.Z) - at).Magnitude < 13 then
			item:Destroy()
			removedTrees += 1
		end
	end

	local face = CFrame.lookAt(at, Vector3.new(0, 0, 0))
	local model = Instance.new('Model')
	model.Name = info[1]

	part(model, {Name = 'Base', Size = Vector3.new(20, 1, 6), CFrame = face * CFrame.new(0, 0.5, 0), Color = Color3.fromRGB(150, 140, 150), Material = M.Cobblestone})

	for _, side in {-9, 9} do
		part(model, {Name = 'Post', Size = Vector3.new(1.6, 22, 1.6), CFrame = face * CFrame.new(side, 11, 0), Color = WOOD, Material = M.Wood})
		part(model, {Name = 'Cap', Shape = Enum.PartType.Ball, Size = Vector3.one * 2.4, CFrame = face * CFrame.new(side, 22.4, 0), Color = Color3.fromRGB(247, 183, 49)})
	end

	part(model, {Name = 'Frame', Size = Vector3.new(17.6, 18.6, 0.8), CFrame = face * CFrame.new(0, 12, 0.3), Color = INK})
	part(model, {Name = 'Screen', Size = Vector3.new(16, 17, 0.4), CFrame = face * CFrame.new(0, 12, -0.3), Color = Color3.fromRGB(45, 36, 88)})
	model.Parent = boards
end

local function playground(At: Vector3)
	clearAround(At, 45)

	local model = Instance.new('Model')
	model.Name = 'Playground'
	local y = ground(At.X, At.Z)
	local base = CFrame.new(At.X, y, At.Z) * CFrame.Angles(0, math.rad(20), 0)

	part(model, {Name = 'Sand', Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.6, 64, 64), CFrame = base * CFrame.new(0, 0.1, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(236, 212, 156), Material = M.Sand})

	local tower = base * CFrame.new(-12, 0, 0)

	for _, x in {-4, 4} do
		for _, z in {-4, 4} do
			part(model, {Name = 'Leg', Size = Vector3.new(1, 12, 1), CFrame = tower * CFrame.new(x, 6, z), Color = Color3.fromRGB(62, 142, 222)})
		end
	end

	part(model, {Name = 'Deck', Size = Vector3.new(10, 1, 10), CFrame = tower * CFrame.new(0, 7, 0), Color = Color3.fromRGB(247, 183, 49)})
	wedge(model, {Name = 'Roof', Size = Vector3.new(11, 4, 6), CFrame = tower * CFrame.new(0, 14, -2.5), Color = RED})
	wedge(model, {Name = 'Roof', Size = Vector3.new(11, 4, 6), CFrame = tower * CFrame.new(0, 14, 2.5) * CFrame.Angles(0, math.pi, 0), Color = RED})
	wedge(model, {Name = 'Slide', Size = Vector3.new(4, 7, 14), CFrame = tower * CFrame.new(0, 3.5, 12) * CFrame.Angles(0, math.pi, 0), Color = Color3.fromRGB(242, 115, 75)})

	for step = 0, 6 do
		part(model, {Name = 'Step', Size = Vector3.new(4, 0.5, 1.4), CFrame = tower * CFrame.new(0, step, -5.7 - (6 - step) * 0.6), Color = Color3.fromRGB(46, 158, 99)})
	end

	local swing = base * CFrame.new(14, 0, -4)

	for _, x in {-8, 8} do
		part(model, {Name = 'Frame', Size = Vector3.new(1, 11, 1), CFrame = swing * CFrame.new(x, 5.5, -3) * CFrame.Angles(0.3, 0, 0), Color = Color3.fromRGB(217, 76, 122)})
		part(model, {Name = 'Frame', Size = Vector3.new(1, 11, 1), CFrame = swing * CFrame.new(x, 5.5, 3) * CFrame.Angles(-0.3, 0, 0), Color = Color3.fromRGB(217, 76, 122)})
	end

	part(model, {Name = 'Bar', Shape = Enum.PartType.Cylinder, Size = Vector3.new(17, 0.8, 0.8), CFrame = swing * CFrame.new(0, 10.6, 0), Color = Color3.fromRGB(217, 76, 122)})

	for _, x in {-3.5, 3.5} do
		for _, side in {-0.9, 0.9} do
			part(model, {Name = 'Chain', Size = Vector3.new(0.15, 7.5, 0.15), CFrame = swing * CFrame.new(x + side, 6.8, 0), Color = Color3.fromRGB(150, 150, 160), Material = M.Metal})
		end

		part(model, {Name = 'Seat', Size = Vector3.new(2.6, 0.4, 1.4), CFrame = swing * CFrame.new(x, 3, 0), Color = Color3.fromRGB(62, 142, 222)})
	end

	local seesaw = base * CFrame.new(10, 0, 16)
	part(model, {Name = 'Pivot', Size = Vector3.new(1.4, 2, 1.4), CFrame = seesaw * CFrame.new(0, 1, 0), Color = INK})
	part(model, {Name = 'Board', Size = Vector3.new(14, 0.5, 1.6), CFrame = seesaw * CFrame.new(0, 2.2, 0) * CFrame.Angles(0, 0, 0.18), Color = Color3.fromRGB(247, 183, 49)})

	model.Parent = places
end

local function barn(At: Vector3)
	clearAround(At, 70)

	local model = Instance.new('Model')
	model.Name = 'Farm'
	local y = ground(At.X, At.Z)
	local base = CFrame.lookAt(Vector3.new(At.X, y, At.Z), Vector3.new(0, y, 0))

	part(model, {Name = 'Walls', Size = Vector3.new(26, 16, 34), CFrame = base * CFrame.new(0, 8, 0), Color = RED, Material = M.WoodPlanks})
	wedge(model, {Name = 'Roof', Size = Vector3.new(34.4, 9, 14), CFrame = base * CFrame.new(-6.6, 20.5, 0) * CFrame.Angles(0, math.pi / 2, 0), Color = Color3.fromRGB(90, 80, 90)})
	wedge(model, {Name = 'Roof', Size = Vector3.new(34.4, 9, 14), CFrame = base * CFrame.new(6.6, 20.5, 0) * CFrame.Angles(0, -math.pi / 2, 0), Color = Color3.fromRGB(90, 80, 90)})
	part(model, {Name = 'Door', Size = Vector3.new(12, 11, 0.6), CFrame = base * CFrame.new(0, 5.5, -17.2), Color = WHITE, Material = M.WoodPlanks})
	part(model, {Name = 'Cross', Size = Vector3.new(0.8, 15, 0.4), CFrame = base * CFrame.new(0, 5.5, -17.6) * CFrame.Angles(0, 0, 0.75), Color = RED})
	part(model, {Name = 'Cross', Size = Vector3.new(0.8, 15, 0.4), CFrame = base * CFrame.new(0, 5.5, -17.6) * CFrame.Angles(0, 0, -0.75), Color = RED})
	part(model, {Name = 'Loft', Size = Vector3.new(6, 5, 0.6), CFrame = base * CFrame.new(0, 13.5, -17.2), Color = WHITE, Material = M.WoodPlanks})

	local field = base * CFrame.new(36, 0, -4)

	for row = -4, 4 do
		part(model, {Name = 'Row', Size = Vector3.new(2.6, 1, 34), CFrame = field * CFrame.new(row * 4, 0.3, 0), Color = Color3.fromRGB(120, 84, 54), Material = M.Ground})

		for plant = -3, 3 do
			part(model, {Name = 'Crop', Shape = Enum.PartType.Ball, Size = Vector3.one * rng:NextNumber(1.6, 2.4), CFrame = field * CFrame.new(row * 4, 1.4, plant * 4.6), Color = if row % 3 == 0 then Color3.fromRGB(242, 120, 50) else Color3.fromRGB(80, 168, 70), CanCollide = false})
		end
	end

	for i = 0, 3 do
		part(model, {Name = 'Hay', Shape = Enum.PartType.Cylinder, Size = Vector3.new(4, 4, 4), CFrame = base * CFrame.new(-18 + (i % 2) * 4.4, 2 + math.floor(i / 2) * 3.8, -12 + (i % 2) * 2) * CFrame.Angles(0, math.pi / 2, 0), Color = Color3.fromRGB(230, 196, 100), Material = M.Fabric})
	end

	model.Parent = places
end

local function gazebo(At: Vector3, Facing: Vector3)
	clearAround(At, 18)

	local model = Instance.new('Model')
	model.Name = 'Gazebo'
	local y = ground(At.X, At.Z)
	local base = CFrame.lookAt(Vector3.new(At.X, y, At.Z), Vector3.new(Facing.X, y, Facing.Z))

	part(model, {Name = 'Floor', Shape = Enum.PartType.Cylinder, Size = Vector3.new(1, 20, 20), CFrame = base * CFrame.new(0, 0.5, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = WHITE, Material = M.WoodPlanks})

	for i = 0, 5 do
		local angle = i / 6 * math.pi * 2
		part(model, {Name = 'Pillar', Size = Vector3.new(0.9, 10, 0.9), CFrame = base * CFrame.new(math.cos(angle) * 8.6, 5.5, math.sin(angle) * 8.6), Color = WHITE})
	end

	part(model, {Name = 'Roof', Shape = Enum.PartType.Cylinder, Size = Vector3.new(1.2, 23, 23), CFrame = base * CFrame.new(0, 10.8, 0) * CFrame.Angles(0, 0, math.pi / 2), Color = Color3.fromRGB(46, 158, 99)})
	part(model, {Name = 'Dome', Shape = Enum.PartType.Ball, Size = Vector3.new(16, 16, 16), CFrame = base * CFrame.new(0, 11, 0), Color = Color3.fromRGB(46, 158, 99)})
	part(model, {Name = 'Tip', Shape = Enum.PartType.Ball, Size = Vector3.one * 1.6, CFrame = base * CFrame.new(0, 19.4, 0), Color = Color3.fromRGB(247, 183, 49)})
	model.Parent = places
end

local function bench(At: CFrame)
	local model = Instance.new('Model')
	model.Name = 'Bench'

	part(model, {Name = 'Seat', Size = Vector3.new(6, 0.5, 2), CFrame = At * CFrame.new(0, 1.8, 0), Color = WOOD, Material = M.WoodPlanks})
	part(model, {Name = 'Back', Size = Vector3.new(6, 1.6, 0.4), CFrame = At * CFrame.new(0, 3, 0.9) * CFrame.Angles(-0.2, 0, 0), Color = WOOD, Material = M.WoodPlanks})

	for _, x in {-2.6, 2.6} do
		part(model, {Name = 'Leg', Size = Vector3.new(0.4, 1.8, 1.8), CFrame = At * CFrame.new(x, 0.9, 0), Color = INK, Material = M.Metal})
	end

	model.Parent = places
end

local function lamp(At: Vector3)
	local model = Instance.new('Model')
	model.Name = 'Lamp'
	local y = ground(At.X, At.Z)

	part(model, {Name = 'Pole', Shape = Enum.PartType.Cylinder, Size = Vector3.new(10, 0.6, 0.6), CFrame = CFrame.new(At.X, y + 5, At.Z) * CFrame.Angles(0, 0, math.pi / 2), Color = INK, Material = M.Metal})
	local bulb = part(model, {Name = 'Bulb', Shape = Enum.PartType.Ball, Size = Vector3.one * 1.6, CFrame = CFrame.new(At.X, y + 10.4, At.Z), Color = Color3.fromRGB(255, 236, 170), Material = M.Neon, CanCollide = false})

	local light = Instance.new('PointLight')
	light.Range = 18
	light.Brightness = 1.2
	light.Color = Color3.fromRGB(255, 220, 160)
	light.Parent = bulb

	model.Parent = places
end

playground(Vector3.new(300, 0, 250))
barn(Vector3.new(330, 0, -330))

local lakes = scenery:FindFirstChild('Lakes')

for index, lake in if lakes then lakes:GetChildren() else {} do
	local cf, size = lake:GetBoundingBox()
	local center = Vector3.new(cf.Position.X, 0, cf.Position.Z)
	local radius = math.max(size.X, size.Z) / 2
	local toward = (Vector3.zero - center).Unit
	local side = Vector3.new(-toward.Z, 0, toward.X)

	for _, offset in {-14, 14} do
		local spot = center + toward * (radius + 8) + side * offset
		local y = ground(spot.X, spot.Z)

		clearAround(spot, 5)
		bench(CFrame.lookAt(Vector3.new(spot.X, y, spot.Z), Vector3.new(center.X, y, center.Z)) * CFrame.Angles(0, math.pi, 0))
	end

	if index % 2 == 0 then
		local spot = center + side * (radius + 22)
		gazebo(spot, center)
	end

	local start = Vector3.new(math.sign(center.X) * 170, 0, center.Z)
	local finish = center - Vector3.new(math.sign(center.X) * (radius + 6), 0, 0)
	local length = (finish - start).Magnitude

	for d = 20, length - 10, 40 do
		local at = start:Lerp(finish, d / length) + Vector3.new(0, 0, 26)
		clearAround(at, 3)
		lamp(at)
	end
end

print('LANDMARKS', #boards:GetChildren(), #places:GetChildren(), removedTrees)

local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')
local LGT = game:GetService('Lighting')

local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)

local layout = PLT_CONFIGS.Layout
local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
local GROUND = 0
local TOP = GROUND + 1

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	if object:IsA('BasePart') then
		object.Anchored = true
		object.TopSurface = Enum.SurfaceType.Smooth
		object.BottomSurface = Enum.SurfaceType.Smooth
	end

	object.Parent = Parent

	return object
end

local function billboard(Parent: Instance, Text: string, Height: number, Width: number)
	local gui = make('BillboardGui', {Size = UDim2.new(Width, 0, 3, 0), StudsOffset = Vector3.new(0, Height, 0), MaxDistance = 250, LightInfluence = 0}, Parent)
	local label = make('TextLabel', {Name = 'Label', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color3.new(1, 1, 1), Text = Text}, gui)

	make('UIStroke', {Thickness = 3, Color = Color3.fromRGB(40, 30, 60)}, label)
end

local function prompt(Parent: Instance, Action: string, Object: string)
	make('ProximityPrompt', {ActionText = Action, ObjectText = Object, HoldDuration = 0.25, MaxActivationDistance = 14, RequiresLineOfSight = false}, Parent)
end

local old = SSG:FindFirstChild('OldMap') or make('Folder', {Name = 'OldMap'}, SSG)

for _, name in {'Plot', 'Assets', 'SpawnLocation'} do
	local object = WKS:FindFirstChild(name)

	if object then
		object.Parent = old
	end
end

for _, name in {'Map', 'Plots'} do
	local object = WKS:FindFirstChild(name)

	if object then
		object:Destroy()
	end
end

local baseplate = WKS:FindFirstChild('Baseplate') :: BasePart

baseplate.Color = Color3.fromRGB(120, 200, 95)
baseplate.Material = Enum.Material.Grass

for _, child in baseplate:GetChildren() do
	if child:IsA('Texture') or child:IsA('Decal') then
		child:Destroy()
	end
end

LGT.ClockTime = 14
LGT.Brightness = 2.5
LGT.OutdoorAmbient = Color3.fromRGB(160, 160, 170)

local map = make('Folder', {Name = 'Map'}, WKS)
local plots = make('Model', {Name = 'Plots'}, WKS)

local spawnSize = layout.SpawnSize
local spawnArea = make('Model', {Name = 'Spawn'}, map)

make('Part', {Name = 'Floor', Size = Vector3.new(spawnSize, 1, spawnSize), CFrame = CFrame.new(0, TOP - 0.5, 0), Material = Enum.Material.Brick, Color = Color3.fromRGB(150, 148, 155)}, spawnArea)

for _, side in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
	local horizontal = side[1] == 0
	local size = horizontal and Vector3.new(spawnSize + 4, 1.4, 2) or Vector3.new(2, 1.4, spawnSize + 4)
	local pos = Vector3.new(side[1] * (spawnSize / 2 + 1), TOP - 0.3, side[2] * (spawnSize / 2 + 1))

	for _, slot in {-1, 1} do
		local offset = horizontal and Vector3.new(slot * (spawnSize / 4 + layout.ConveyorWidth / 4 + 1), 0, 0) or Vector3.new(0, 0, slot * (spawnSize / 4 + layout.ConveyorWidth / 4 + 1))
		local trimSize = horizontal and Vector3.new(spawnSize / 2 - layout.ConveyorWidth / 2 + 1, 1.4, 2) or Vector3.new(2, 1.4, spawnSize / 2 - layout.ConveyorWidth / 2 + 1)

		make('Part', {Name = 'Trim', Size = trimSize, CFrame = CFrame.new(pos + offset), Material = Enum.Material.Brick, Color = Color3.fromRGB(110, 108, 118)}, spawnArea)
	end
end

local ballColors = {Color3.fromRGB(255, 90, 120), Color3.fromRGB(90, 190, 255), Color3.fromRGB(255, 214, 64), Color3.fromRGB(130, 230, 90)}

for index, corner in {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}} do
	local pos = Vector3.new(corner[1] * (spawnSize / 2 - 4), TOP, corner[2] * (spawnSize / 2 - 4))

	make('Part', {Name = 'Pillar', Size = Vector3.new(4, 10, 4), CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)), Material = Enum.Material.Brick, Color = Color3.fromRGB(130, 128, 138)}, spawnArea)
	make('Part', {Name = 'Ball', Shape = Enum.PartType.Ball, Size = Vector3.new(6, 6, 6), CFrame = CFrame.new(pos + Vector3.new(0, 13, 0)), Material = Enum.Material.SmoothPlastic, Color = ballColors[index]}, spawnArea)
end

local spawnPad = make('SpawnLocation', {Name = 'SpawnLocation', Size = Vector3.new(12, 1, 12), CFrame = CFrame.new(0, TOP + 0.1, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 214, 64), Neutral = true, Duration = 0}, spawnArea)
local welcome = make('Part', {Name = 'Welcome', Size = Vector3.new(1, 1, 1), Transparency = 1, CanCollide = false, CanQuery = false, CFrame = CFrame.new(0, TOP + 12, 0)}, spawnArea)

billboard(welcome, 'PICK A CONVEYOR!', 0, 30)

for _, child in spawnPad:GetChildren() do
	if child:IsA('Decal') then
		child:Destroy()
	end
end

local conveyorColors = {Color3.fromRGB(255, 90, 120), Color3.fromRGB(90, 190, 255), Color3.fromRGB(130, 230, 90), Color3.fromRGB(255, 170, 60)}

for index = 1, 4 do
	local turn = CFrame.Angles(0, math.rad((index - 1) * 90), 0)
	local color = conveyorColors[index]
	local start = spawnSize / 2
	local length = layout.ConveyorLength
	local belt = turn * CFrame.new(0, TOP - 0.45, -(start + length / 2))

	local conveyor = make('Model', {Name = 'Conveyor'..index}, map)
	local beltPart = make('Part', {Name = 'Belt', Size = Vector3.new(layout.ConveyorWidth, 1, length), CFrame = belt, Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(60, 60, 70)}, conveyor)

	beltPart.AssemblyLinearVelocity = belt.LookVector * layout.ConveyorSpeed

	for _, side in {-1, 1} do
		make('Part', {Name = 'Rail', Size = Vector3.new(1.2, 2.2, length), CFrame = belt * CFrame.new(side * (layout.ConveyorWidth / 2 + 0.6), 0.6, 0), Material = Enum.Material.SmoothPlastic, Color = color}, conveyor)
	end

	for step = 0, math.floor(length / 8) - 1 do
		local arrow = belt * CFrame.new(0, 0.52, length / 2 - 4 - step * 8)

		for _, side in {-1, 1} do
			make('Part', {Name = 'Arrow', Size = Vector3.new(4, 0.1, 1), CFrame = arrow * CFrame.new(side * 1.4, 0, 0) * CFrame.Angles(0, math.rad(side * 35), 0), Material = Enum.Material.Neon, Color = color, CanCollide = false, CanQuery = false}, conveyor)
		end
	end
end

local lampColor = Color3.fromRGB(255, 240, 180)

local function lamp(Parent: Instance, At: CFrame)
	make('Part', {Name = 'Pole', Size = Vector3.new(0.6, 10, 0.6), CFrame = At * CFrame.new(0, 5, 0), Material = Enum.Material.Metal, Color = Color3.fromRGB(60, 60, 70)}, Parent)

	local bulb = make('Part', {Name = 'Bulb', Shape = Enum.PartType.Ball, Size = Vector3.new(2, 2, 2), CFrame = At * CFrame.new(0, 10.6, 0), Material = Enum.Material.Neon, Color = lampColor, CanCollide = false}, Parent)

	make('PointLight', {Range = 18, Brightness = 1.2, Color = lampColor}, bulb)
end

for index = 1, 4 do
	local turn = CFrame.Angles(0, math.rad((index - 1) * 90), 0)
	local origin = turn * CFrame.new(0, TOP, -(spawnSize / 2 + layout.ConveyorLength))
	local color = conveyorColors[index]

	local plot = make('Model', {Name = 'Plot'..index}, plots)
	plot:SetAttribute('RoadLevel', 1)

	make('Part', {Name = 'Origin', Size = Vector3.one, CFrame = origin, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false}, plot)
	make('Part', {Name = 'Plaza', Size = Vector3.new(44, 1, layout.PlazaDepth), CFrame = origin * CFrame.new(0, -0.5, -layout.PlazaDepth / 2), Material = Enum.Material.Concrete, Color = Color3.fromRGB(225, 220, 210)}, plot)

	local claimPad = make('Part', {Name = 'ClaimPad', Size = Vector3.new(14, 0.6, 8), CFrame = origin * CFrame.new(0, 0.3, -layout.PlazaDepth / 2), Material = Enum.Material.Neon, Color = color}, plot)

	prompt(claimPad, 'CLAIM STREET', 'Free Street!')
	billboard(claimPad, 'CLAIM ME!', 8, 16)

	for _, side in {-1, 1} do
		make('Part', {Name = 'Arch', Size = Vector3.new(2, 14, 2), CFrame = origin * CFrame.new(side * 12, 7, -layout.PlazaDepth + 2), Material = Enum.Material.SmoothPlastic, Color = color}, plot)
	end

	make('Part', {Name = 'Arch', Size = Vector3.new(26, 2, 2), CFrame = origin * CFrame.new(0, 14, -layout.PlazaDepth + 2), Material = Enum.Material.SmoothPlastic, Color = color}, plot)

	local road = make('Folder', {Name = 'Road'}, plot)
	local lots = make('Folder', {Name = 'Lots'}, plot)

	for segmentIndex = 1, #PLT_CONFIGS.Roads do
		local distance = layout.PlazaDepth + (segmentIndex - 0.5) * layout.SegmentLength
		local center = origin * CFrame.new(0, 0, -distance)
		local segment = make('Model', {Name = 'Segment'..segmentIndex}, road)

		segment:SetAttribute('Segment', segmentIndex)

		make('Part', {Name = 'Asphalt', Size = Vector3.new(layout.RoadWidth, 1, layout.SegmentLength), CFrame = center * CFrame.new(0, -0.5, 0), Material = Enum.Material.Asphalt, Color = Color3.fromRGB(70, 70, 80)}, segment)

		for dash = 0, math.floor(layout.SegmentLength / 12) - 1 do
			make('Part', {Name = 'Line', Size = Vector3.new(0.6, 0.1, 6), CFrame = center * CFrame.new(0, 0.05, layout.SegmentLength / 2 - 6 - dash * 12), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 214, 64), CanCollide = false, CanQuery = false}, segment)
		end

		for _, side in {-1, 1} do
			make('Part', {Name = 'Sidewalk', Size = Vector3.new(layout.SidewalkWidth, 1.3, layout.SegmentLength), CFrame = center * CFrame.new(side * (layout.RoadWidth / 2 + layout.SidewalkWidth / 2), -0.35, 0), Material = Enum.Material.Concrete, Color = Color3.fromRGB(205, 205, 210)}, segment)
			lamp(segment, center * CFrame.new(side * (layout.RoadWidth / 2 + layout.SidewalkWidth - 1), 0.3, 0))
		end

		local barrier = make('Model', {Name = 'Barrier'}, segment)
		local gate = center * CFrame.new(0, 0, layout.SegmentLength / 2 - 1)

		for _, side in {-1, 1} do
			make('Part', {Name = 'Post', Size = Vector3.new(1, 4, 1), CFrame = gate * CFrame.new(side * (layout.RoadWidth / 2 - 1), 2, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 255, 255)}, barrier)
		end

		for stripe = 0, 7 do
			local stripeColor = stripe % 2 == 0 and Color3.fromRGB(255, 140, 40) or Color3.fromRGB(255, 255, 255)

			make('Part', {Name = 'Stripe', Size = Vector3.new((layout.RoadWidth - 2) / 8, 1, 0.6), CFrame = gate * CFrame.new(-(layout.RoadWidth - 2) / 2 + (stripe + 0.5) * (layout.RoadWidth - 2) / 8, 3.2, 0), Material = Enum.Material.SmoothPlastic, Color = stripeColor}, barrier)
		end

		for lotSide, sideName in {[-1] = 'L', [1] = 'R'} do
			local lotCenter = center * CFrame.new(lotSide * (layout.RoadWidth / 2 + layout.SidewalkWidth + layout.FrontYard + HALF), 0, 0)
			local towardRoad = (center.Position - lotCenter.Position).Unit
			local area = CFrame.lookAt(lotCenter.Position + Vector3.new(0, 0.2, 0), lotCenter.Position + Vector3.new(0, 0.2, 0) + towardRoad)
			local lot = make('Model', {Name = 'Lot'..segmentIndex..sideName}, lots)

			lot:SetAttribute('Segment', segmentIndex)
			lot:SetAttribute('Level', 1)
			lot:SetAttribute('Unlocked', false)

			make('Part', {Name = 'Area', Size = Vector3.new(HALF * 2, 0.1, HALF * 2), CFrame = area, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false}, lot)

			local cells = PLT_CONFIGS.Lots[1].Cells

			make('Part', {Name = 'Ground', Size = Vector3.new(cells * CELL, 1, cells * CELL), CFrame = area * CFrame.new(0, -0.5, -HALF + cells * CELL / 2), Material = Enum.Material.Grass, Color = Color3.fromRGB(150, 225, 110)}, lot)

			local sign = make('Part', {Name = 'Sign', Size = Vector3.new(5, 3, 0.4), CFrame = area * CFrame.new(-HALF + 3, 3, -HALF - 2), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 214, 64)}, lot)

			make('Part', {Name = 'Post', Size = Vector3.new(0.4, 2, 0.4), CFrame = sign.CFrame * CFrame.new(0, -2.3, 0), Material = Enum.Material.Wood, Color = Color3.fromRGB(140, 95, 60)}, sign)
			prompt(sign, 'UPGRADE YARD', 'Bigger Yard')
			billboard(sign, 'BIGGER YARD!', 4, 10)

			local builds = make('Folder', {Name = 'Builds'}, lot)

			for _, folderName in {'Walls', 'Floors', 'Furniture'} do
				make('Folder', {Name = folderName}, builds)
			end
		end
	end

	local roadSign = make('Part', {Name = 'RoadSign', Size = Vector3.new(7, 4, 0.5), CFrame = origin, Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 140, 40)}, plot)

	prompt(roadSign, 'BUILD ROAD', 'More Road')
	billboard(roadSign, 'MORE ROAD!', 4, 12)
end

local treeColors = {Color3.fromRGB(90, 190, 80), Color3.fromRGB(120, 210, 90), Color3.fromRGB(255, 150, 190), Color3.fromRGB(255, 200, 80)}
local random = Random.new(7)
local trees = make('Folder', {Name = 'Trees'}, map)

for _ = 1, 90 do
	local angle = math.rad(45 + 90 * random:NextInteger(0, 3) + random:NextNumber(-15, 15))
	local distance = random:NextNumber(70, 330)
	local pos = Vector3.new(math.sin(angle) * distance, GROUND, math.cos(angle) * distance)
	local size = random:NextNumber(0.8, 1.5)

	make('Part', {Name = 'Trunk', Size = Vector3.new(1.5, 6, 1.5) * size, CFrame = CFrame.new(pos + Vector3.new(0, 3 * size, 0)), Material = Enum.Material.Wood, Color = Color3.fromRGB(140, 95, 60)}, trees)
	make('Part', {Name = 'Leaves', Shape = Enum.PartType.Ball, Size = Vector3.one * 8 * size, CFrame = CFrame.new(pos + Vector3.new(0, 8 * size, 0)), Material = Enum.Material.SmoothPlastic, Color = treeColors[random:NextInteger(1, #treeColors)]}, trees)
end

local remotes = RPS:FindFirstChild('Remotes') or make('Folder', {Name = 'Remotes'}, RPS)

local function setRemotes(FolderName: string, Names: {string})
	local folder = remotes:FindFirstChild(FolderName)

	if folder then
		folder:Destroy()
	end

	folder = make('Folder', {Name = FolderName}, remotes)

	for _, name in Names do
		make('RemoteEvent', {Name = name}, folder)
	end
end

setRemotes('BuildService', {'PlaceWalls', 'PlaceFloors', 'FillRoom', 'AddOpening', 'Paint', 'Bulldoze'})
setRemotes('FurnitureService', {'Place'})

print('World built!')

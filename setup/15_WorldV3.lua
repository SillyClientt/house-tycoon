local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local SGI = game:GetService('StarterGui')

local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)

local layout = PLT_CONFIGS.Layout
local CELL = PLT_CONFIGS.CellSize
local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
local TOP = 1

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 246, 225)
local GOLD = Color3.fromRGB(255, 200, 40)
local BIG = Enum.Font.LuckiestGuy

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

local function label(Parent: Instance, Text: string, Size: UDim2, Position: UDim2, Color: Color3, Stroke: number): TextLabel
	local new = make('TextLabel', {Name = 'Label', Text = Text, Size = Size, Position = Position, BackgroundTransparency = 1, Font = BIG, TextScaled = true, TextColor3 = Color}, Parent)

	if Stroke > 0 then
		make('UIStroke', {Thickness = Stroke, Color = INK, LineJoinMode = Enum.LineJoinMode.Round}, new)
	end

	return new
end

local function signFaces(Part: BasePart, Text: string, Color: Color3)
	for _, face in {Enum.NormalId.Front, Enum.NormalId.Back} do
		local gui = make('SurfaceGui', {Name = 'Sign'..face.Name, Face = face, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0.3, MaxDistance = 120}, Part)
		local plate = make('Frame', {Name = 'Plate', Size = UDim2.new(1, -24, 1, -24), Position = UDim2.fromOffset(12, 12), BackgroundColor3 = Color}, gui)

		make('UICorner', {CornerRadius = UDim.new(0, 26)}, plate)
		make('UIStroke', {Thickness = 8, Color = INK}, plate)
		label(gui, Text, UDim2.new(1, -60, 1, -50), UDim2.fromOffset(30, 25), WHITE, 6)
	end
end

local function signPost(Parent: Instance, Name: string, Width: number, Height: number, Text: string, Color: Color3, At: CFrame): Model
	local sign = make('Model', {Name = Name}, Parent)
	local board = make('Part', {Name = 'Board', Size = Vector3.new(Width, Height, 0.6), CFrame = At * CFrame.new(0, 3 + Height / 2, 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(150, 100, 60)}, sign)

	for _, side in {-1, 1} do
		make('Part', {Name = 'Post', Size = Vector3.new(0.7, 3 + Height + 0.5, 0.7), CFrame = At * CFrame.new(side * (Width / 2 - 0.8), (3 + Height + 0.5) / 2, 0.5), Material = Enum.Material.Wood, Color = Color3.fromRGB(110, 70, 40)}, sign)
	end

	make('Part', {Name = 'Cap', Size = Vector3.new(Width + 0.6, 0.5, 1), CFrame = At * CFrame.new(0, 3 + Height + 0.25, 0), Material = Enum.Material.SmoothPlastic, Color = Color}, sign)

	signFaces(board, Text, Color)
	sign.PrimaryPart = board

	return sign
end

local function flowers(Parent: Instance, At: CFrame, Width: number, Depth: number, Seed: number)
	local random = Random.new(Seed)
	local colors = {Color3.fromRGB(255, 90, 140), Color3.fromRGB(255, 214, 64), Color3.fromRGB(170, 110, 255), Color3.fromRGB(255, 150, 60), Color3.fromRGB(255, 255, 255)}

	make('Part', {Name = 'Planter', Size = Vector3.new(Width, 1.2, Depth), CFrame = At * CFrame.new(0, 0.6, 0), Material = Enum.Material.Brick, Color = Color3.fromRGB(190, 110, 80)}, Parent)
	make('Part', {Name = 'Soil', Size = Vector3.new(Width - 0.6, 0.2, Depth - 0.6), CFrame = At * CFrame.new(0, 1.25, 0), Material = Enum.Material.Grass, Color = Color3.fromRGB(110, 190, 80)}, Parent)

	for _ = 1, math.floor(Width * Depth / 2) do
		local spot = At * CFrame.new(random:NextNumber(-Width / 2 + 0.6, Width / 2 - 0.6), 1.7, random:NextNumber(-Depth / 2 + 0.6, Depth / 2 - 0.6))

		make('Part', {Name = 'Stem', Size = Vector3.new(0.15, 0.6, 0.15), CFrame = spot, Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(70, 160, 60), CanCollide = false}, Parent)
		make('Part', {Name = 'Bloom', Shape = Enum.PartType.Ball, Size = Vector3.one * random:NextNumber(0.6, 0.9), CFrame = spot * CFrame.new(0, 0.4, 0), Material = Enum.Material.SmoothPlastic, Color = colors[random:NextInteger(1, #colors)], CanCollide = false}, Parent)
	end
end

local function bush(Parent: Instance, At: CFrame, Size: number)
	make('Part', {Name = 'Bush', Shape = Enum.PartType.Ball, Size = Vector3.one * Size, CFrame = At * CFrame.new(0, Size * 0.35, 0), Material = Enum.Material.Grass, Color = Color3.fromRGB(80, 170, 70)}, Parent)
end

local function prompt(Parent: Instance, Name: string, Action: string, Object: string, Distance: number, Enabled: boolean): ProximityPrompt
	return make('ProximityPrompt', {Name = Name, ActionText = Action, ObjectText = Object, HoldDuration = 0.3, MaxActivationDistance = Distance, RequiresLineOfSight = false, Style = Enum.ProximityPromptStyle.Custom, Enabled = Enabled}, Parent)
end

local function trim(Board: BasePart, Name: string, Size: Vector3, Offset: CFrame, Material: Enum.Material?, Shape: Enum.PartType?, Color: Color3?): Part
	return make('Part', {Name = Name, Size = Size, CFrame = Board.CFrame * Offset, Material = Material or Enum.Material.SmoothPlastic, Shape = Shape or Enum.PartType.Block, Color = Color or WHITE, CanCollide = false}, Board)
end

local function buildBoard(Lot: Model, Area: CFrame)
	local board = make('Part', {Name = 'Board', Size = Vector3.new(14, 10, 0.6), CFrame = Area * CFrame.new(0, 8.2, -HALF - layout.FrontYard / 2), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(120, 80, 50)}, Lot)

	for _, x in {-1, 1} do
		trim(board, 'Post', Vector3.new(1.1, 9, 1.1), CFrame.new(x * 6, -3.7, 0.6), Enum.Material.WoodPlanks, nil, Color3.fromRGB(150, 100, 60))
		trim(board, 'Side', Vector3.new(0.8, 11, 1), CFrame.new(x * 7.4, 0.1, 0))
		trim(board, 'Roof', Vector3.new(8.6, 0.7, 2.4), CFrame.new(x * 3.9, 7.3, 0.1) * CFrame.Angles(0, 0, -x * math.rad(22)))
	end

	trim(board, 'Top', Vector3.new(15.6, 0.8, 1), CFrame.new(0, 5.4, 0))
	trim(board, 'Bottom', Vector3.new(15.6, 0.8, 1), CFrame.new(0, -5.4, 0))
	trim(board, 'Gable', Vector3.new(0.4, 1.7, 5.6), CFrame.new(0, 6.6, 0.4) * CFrame.Angles(0, math.rad(90), 0), Enum.Material.WoodPlanks, nil, Color3.fromRGB(120, 80, 50))
	trim(board, 'Ridge', Vector3.new(1.4, 1.4, 1.4), CFrame.new(0, 9, 0.1), nil, Enum.PartType.Ball, GOLD)
	trim(board, 'Pole', Vector3.new(5.4, 0.3, 0.3), CFrame.new(7.4, 8.4, 0) * CFrame.Angles(0, 0, math.rad(90)), Enum.Material.Metal, Enum.PartType.Cylinder, Color3.fromRGB(200, 200, 210))
	trim(board, 'FlagA', Vector3.new(2.6, 0.8, 0.1), CFrame.new(8.7, 10.6, 0))
	trim(board, 'FlagB', Vector3.new(2.6, 0.8, 0.1), CFrame.new(8.7, 9.8, 0))

	local back = make('SurfaceGui', {Name = 'Back', Face = Enum.NormalId.Back, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 40, LightInfluence = 0, MaxDistance = 130}, board)
	local paper = make('Frame', {Name = 'Paper', Size = UDim2.fromScale(1, 1), BackgroundColor3 = CREAM, BorderSizePixel = 0}, back)

	label(paper, '\u{1F3E0}', UDim2.fromScale(0.4, 0.45), UDim2.fromScale(0.3, 0.06), WHITE, 0)
	label(paper, 'JOB BOARD', UDim2.fromScale(0.86, 0.22), UDim2.fromScale(0.07, 0.52), Color3.fromRGB(255, 150, 60), 5)
	label(paper, 'WALK AROUND TO READ ME!', UDim2.fromScale(0.8, 0.12), UDim2.fromScale(0.1, 0.78), Color3.fromRGB(120, 90, 220), 0)

	local alert = make('BillboardGui', {Name = 'Alert', Size = UDim2.fromScale(6, 3.6), StudsOffset = Vector3.new(0, 12.5, 0), MaxDistance = 70, LightInfluence = 0, Enabled = false}, board)
	local bubble = make('Frame', {Name = 'Bubble', Size = UDim2.fromScale(1, 1), BackgroundColor3 = GOLD, Rotation = -6}, alert)

	make('UICorner', {CornerRadius = UDim.new(0.35, 0)}, bubble)
	make('UIStroke', {Thickness = 4, Color = INK}, bubble)
	label(bubble, 'DONE!', UDim2.fromScale(0.84, 0.5), UDim2.fromScale(0.08, 0.1), WHITE, 4)
	label(bubble, 'SELL OR RENT!', UDim2.fromScale(0.8, 0.3), UDim2.fromScale(0.1, 0.6), INK, 0)

	local lookPoint = make('Attachment', {Name = 'LookPoint', Position = Vector3.new(0, -6.2, -2)}, board)

	prompt(lookPoint, 'Look', 'READ', '', 16, false)
end

for _, name in {'Map', 'Plots'} do
	local object = WKS:FindFirstChild(name)

	if object then
		object:Destroy()
	end
end

local map = make('Folder', {Name = 'Map'}, WKS)
local plots = make('Model', {Name = 'Plots', ModelStreamingMode = Enum.ModelStreamingMode.Persistent}, WKS)

local spawnSize = layout.SpawnSize
local spawnArea = make('Model', {Name = 'Spawn'}, map)

make('Part', {Name = 'Floor', Size = Vector3.new(spawnSize, 1, spawnSize), CFrame = CFrame.new(0, TOP - 0.5, 0), Material = Enum.Material.Brick, Color = Color3.fromRGB(150, 148, 155)}, spawnArea)

for _, side in {{1, 0}, {-1, 0}, {0, 1}, {0, -1}} do
	local horizontal = side[1] == 0
	local pos = Vector3.new(side[1] * (spawnSize / 2 + 1), TOP - 0.3, side[2] * (spawnSize / 2 + 1))
	local length = spawnSize / 2 - layout.ConveyorWidth / 2 + 1

	for _, slot in {-1, 1} do
		local shift = slot * (spawnSize / 4 + layout.ConveyorWidth / 4 + 1)
		local offset = horizontal and Vector3.new(shift, 0, 0) or Vector3.new(0, 0, shift)
		local size = horizontal and Vector3.new(length, 1.4, 2) or Vector3.new(2, 1.4, length)

		make('Part', {Name = 'Trim', Size = size, CFrame = CFrame.new(pos + offset), Material = Enum.Material.Brick, Color = Color3.fromRGB(110, 108, 118)}, spawnArea)
	end
end

local ballColors = {Color3.fromRGB(255, 90, 120), Color3.fromRGB(90, 190, 255), Color3.fromRGB(255, 214, 64), Color3.fromRGB(130, 230, 90)}

for index, corner in {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}} do
	local pos = Vector3.new(corner[1] * (spawnSize / 2 - 4), TOP, corner[2] * (spawnSize / 2 - 4))

	make('Part', {Name = 'Pillar', Size = Vector3.new(4, 10, 4), CFrame = CFrame.new(pos + Vector3.new(0, 5, 0)), Material = Enum.Material.Brick, Color = Color3.fromRGB(130, 128, 138)}, spawnArea)
	make('Part', {Name = 'Ball', Shape = Enum.PartType.Ball, Size = Vector3.new(6, 6, 6), CFrame = CFrame.new(pos + Vector3.new(0, 13, 0)), Material = Enum.Material.SmoothPlastic, Color = ballColors[index]}, spawnArea)
end

local spawnPad = make('SpawnLocation', {Name = 'SpawnLocation', Size = Vector3.new(12, 1, 12), CFrame = CFrame.new(0, TOP + 0.1, 0), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(255, 214, 64), Neutral = true, Duration = 0}, spawnArea)
for index = 1, 4 do
	local turn = CFrame.Angles(0, math.rad((index - 1) * 90), 0)
	local edge = turn * CFrame.new(0, TOP, -(spawnSize / 2 - 9))

	signPost(spawnArea, 'ConveyorSign', 12, 4, 'STREET '..index..' THIS WAY!', Color3.fromRGB(255, 140, 40), edge * CFrame.Angles(0, math.pi, 0) * CFrame.new(-11, 0, 0))
	flowers(spawnArea, edge * CFrame.new(11, 0, 0), 6, 3, index)
end

for _, corner in {{1, 1}, {-1, 1}, {1, -1}, {-1, -1}} do
	local spot = CFrame.new(corner[1] * 14, TOP, corner[2] * 14)

	make('Part', {Name = 'Seat', Size = Vector3.new(6, 0.6, 2), CFrame = spot * CFrame.Angles(0, math.rad(45 * corner[1] * corner[2]), 0) * CFrame.new(0, 1.6, 0), Material = Enum.Material.WoodPlanks, Color = Color3.fromRGB(170, 110, 65)}, spawnArea)

	for _, leg in {-2.4, 2.4} do
		make('Part', {Name = 'Leg', Size = Vector3.new(0.4, 1.4, 1.6), CFrame = spot * CFrame.Angles(0, math.rad(45 * corner[1] * corner[2]), 0) * CFrame.new(leg, 0.7, 0), Material = Enum.Material.Metal, Color = Color3.fromRGB(60, 60, 70)}, spawnArea)
	end
end

for _, child in spawnPad:GetChildren() do
	if child:IsA('Decal') then
		child:Destroy()
	end
end

local conveyorColors = {Color3.fromRGB(255, 90, 120), Color3.fromRGB(90, 190, 255), Color3.fromRGB(130, 230, 90), Color3.fromRGB(255, 170, 60)}

local function arrows(Parent: Instance, Belt: CFrame, Length: number, Color: Color3, Forward: boolean)
	for step = 0, math.floor(Length / 8) - 1 do
		local arrow = Belt * CFrame.new(0, 0.52, Length / 2 - 4 - step * 8) * (if Forward then CFrame.Angles(0, math.pi, 0) else CFrame.new())

		for _, side in {-1, 1} do
			make('Part', {Name = 'Arrow', Size = Vector3.new(3.4, 0.1, 0.9), CFrame = arrow * CFrame.new(side * 1.2, 0, 0) * CFrame.Angles(0, math.rad(side * 35), 0), Material = Enum.Material.Neon, Color = Color, CanCollide = false, CanQuery = false}, Parent)
		end
	end
end

for index = 1, 4 do
	local turn = CFrame.Angles(0, math.rad((index - 1) * 90), 0)
	local color = conveyorColors[index]
	local length = layout.ConveyorLength
	local center = turn * CFrame.new(0, TOP - 0.45, -(spawnSize / 2 + length / 2))
	local lane = layout.BeltWidth / 2 + 0.6
	local conveyor = make('Model', {Name = 'Conveyor'..index}, map)

	for side, info in {[1] = {'BeltOut', true}, [-1] = {'BeltBack', false}} do
		local belt = center * CFrame.new(side * lane, 0, 0)
		local part = make('Part', {Name = info[1], Size = Vector3.new(layout.BeltWidth, 1, length), CFrame = belt, Material = Enum.Material.DiamondPlate, Color = Color3.fromRGB(60, 60, 70)}, conveyor)

		part.AssemblyLinearVelocity = belt.LookVector * layout.ConveyorSpeed * (if info[2] then 1 else -1)
		arrows(conveyor, belt, length, if info[2] then color else WHITE, info[2])
	end

	make('Part', {Name = 'Divider', Size = Vector3.new(1.2, 1.6, length), CFrame = center * CFrame.new(0, 0.3, 0), Material = Enum.Material.SmoothPlastic, Color = WHITE}, conveyor)

	for _, side in {-1, 1} do
		make('Part', {Name = 'Rail', Size = Vector3.new(1.2, 2.2, length), CFrame = center * CFrame.new(side * (layout.ConveyorWidth / 2 - 0.6), 0.6, 0), Material = Enum.Material.SmoothPlastic, Color = color}, conveyor)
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
	make('Part', {Name = 'Plaza', Size = Vector3.new(48, 1, layout.PlazaDepth), CFrame = origin * CFrame.new(0, -0.5, -layout.PlazaDepth / 2), Material = Enum.Material.Concrete, Color = Color3.fromRGB(225, 220, 210)}, plot)

	local claimPad = make('Part', {Name = 'ClaimPad', Size = Vector3.new(14, 0.6, 8), CFrame = origin * CFrame.new(0, 0.3, -layout.PlazaDepth / 2), Material = Enum.Material.Neon, Color = color}, plot)

	prompt(claimPad, 'Claim', 'CLAIM', '', 14, true)

	for _, side in {-1, 1} do
		flowers(plot, origin * CFrame.new(side * 19, 0, -layout.PlazaDepth / 2), 6, 10, index * 10 + side)
	end

	for _, side in {-1, 1} do
		make('Part', {Name = 'Arch', Size = Vector3.new(2, 14, 2), CFrame = origin * CFrame.new(side * 13, 7, -layout.PlazaDepth + 2), Material = Enum.Material.SmoothPlastic, Color = color}, plot)
	end

	make('Part', {Name = 'Arch', Size = Vector3.new(28, 2, 2), CFrame = origin * CFrame.new(0, 14, -layout.PlazaDepth + 2), Material = Enum.Material.SmoothPlastic, Color = color}, plot)

	local streetSign = make('Part', {Name = 'StreetSign', Size = Vector3.new(22, 4, 0.6), CFrame = origin * CFrame.new(0, 11, -layout.PlazaDepth + 2), Material = Enum.Material.SmoothPlastic, Color = WHITE}, plot)

	signFaces(streetSign, 'CLAIM ME!', color)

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

			for _, along in {-1, 1} do
				lamp(segment, center * CFrame.new(side * (layout.RoadWidth / 2 + layout.SidewalkWidth - 1), 0.3, along * layout.SegmentLength / 4))
			end
		end

		local barrier = make('Model', {Name = 'Barrier'}, segment)
		local gate = center * CFrame.new(0, 0, layout.SegmentLength / 2 - 1)

		for _, side in {-1, 1} do
			make('Part', {Name = 'Post', Size = Vector3.new(1, 4, 1), CFrame = gate * CFrame.new(side * (layout.RoadWidth / 2 - 1), 2, 0), Material = Enum.Material.SmoothPlastic, Color = WHITE}, barrier)
		end

		for stripe = 0, 7 do
			local stripeColor = stripe % 2 == 0 and Color3.fromRGB(255, 140, 40) or WHITE

			make('Part', {Name = 'Stripe', Size = Vector3.new((layout.RoadWidth - 2) / 8, 1, 0.6), CFrame = gate * CFrame.new(-(layout.RoadWidth - 2) / 2 + (stripe + 0.5) * (layout.RoadWidth - 2) / 8, 3.2, 0), Material = Enum.Material.SmoothPlastic, Color = stripeColor}, barrier)
		end

		for lotSide, sideName in {[-1] = 'L', [1] = 'R'} do
			local lotCenter = center * CFrame.new(lotSide * (layout.RoadWidth / 2 + layout.SidewalkWidth + layout.FrontYard + HALF), 0, 0)
			local towardRoad = (center.Position - lotCenter.Position).Unit
			local area = CFrame.lookAt(lotCenter.Position + Vector3.new(0, 0.2, 0), lotCenter.Position + Vector3.new(0, 0.2, 0) + towardRoad)
			local lot = make('Model', {Name = 'Lot'..segmentIndex..sideName}, lots)
			local cells = PLT_CONFIGS.Lots[1].Cells

			lot:SetAttribute('Segment', segmentIndex)
			lot:SetAttribute('Level', 1)
			lot:SetAttribute('Unlocked', false)

			make('Part', {Name = 'Area', Size = Vector3.new(HALF * 2, 0.1, HALF * 2), CFrame = area, Transparency = 1, CanCollide = false, CanQuery = false, CanTouch = false}, lot)
			make('Part', {Name = 'Ground', Size = Vector3.new(cells * CELL, 1, cells * CELL), CFrame = area * CFrame.new(0, -0.5, -HALF + cells * CELL / 2), Material = Enum.Material.Grass, Color = Color3.fromRGB(150, 225, 110)}, lot)
			make('Part', {Name = 'Lawn', Size = Vector3.new(HALF * 2, 1, layout.FrontYard), CFrame = area * CFrame.new(0, -0.55, -HALF - layout.FrontYard / 2), Material = Enum.Material.Grass, Color = Color3.fromRGB(120, 205, 95)}, lot)

			buildBoard(lot, area)

			for _, side in {-1, 1} do
				bush(lot, area * CFrame.new(side * (HALF - 2), 0, -HALF - layout.FrontYard + 2), 3)
				bush(lot, area * CFrame.new(side * (HALF - 5), 0, -HALF - layout.FrontYard + 1.5), 2.2)
			end

			local builds = make('Folder', {Name = 'Builds'}, lot)

			for _, folderName in {'Walls', 'Floors', 'Furniture', 'Roofs', 'Trims'} do
				make('Folder', {Name = folderName}, builds)
			end

			make('Folder', {Name = 'Residents'}, lot)
		end
	end

	local roadSign = signPost(plot, 'RoadSign', 10, 5, 'MORE ROAD!', Color3.fromRGB(255, 140, 40), origin)

	prompt(roadSign.PrimaryPart, 'Road', 'BUY', '', 14, false)
end

local treeColors = {Color3.fromRGB(90, 190, 80), Color3.fromRGB(120, 210, 90), Color3.fromRGB(255, 150, 190), Color3.fromRGB(255, 200, 80)}
local random = Random.new(7)
local trees = make('Folder', {Name = 'Trees'}, map)

for _ = 1, 60 do
	local angle = math.rad(45 + 90 * random:NextInteger(0, 3) + random:NextNumber(-8, 8))
	local distance = random:NextNumber(60, 150)
	local pos = Vector3.new(math.sin(angle) * distance, 0, math.cos(angle) * distance)
	local size = random:NextNumber(0.8, 1.5)

	make('Part', {Name = 'Trunk', Size = Vector3.new(1.5, 6, 1.5) * size, CFrame = CFrame.new(pos + Vector3.new(0, 3 * size, 0)), Material = Enum.Material.Wood, Color = Color3.fromRGB(140, 95, 60)}, trees)
	make('Part', {Name = 'Leaves', Shape = Enum.PartType.Ball, Size = Vector3.one * 8 * size, CFrame = CFrame.new(pos + Vector3.new(0, 8 * size, 0)), Material = Enum.Material.SmoothPlastic, Color = treeColors[random:NextInteger(1, #treeColors)]}, trees)
end

local remotes = RPS:FindFirstChild('Remotes') or make('Folder', {Name = 'Remotes'}, RPS)

for folderName, names in {HouseService = {'Accept', 'Reject', 'Cancel', 'Sell', 'Rent'}, PlotService = {'UpgradeLot'}} do
	local folder = remotes:FindFirstChild(folderName) or make('Folder', {Name = folderName}, remotes)

	for _, name in names do
		if not folder:FindFirstChild(name) then
			make('RemoteEvent', {Name = name}, folder)
		end
	end
end

local hud = SGI:FindFirstChild('HUD')
local oldExit = hud and hud:FindFirstChild('BoardExit')

if oldExit then
	oldExit:Destroy()
end

if hud then
	local exit = make('TextButton', {Name = 'BoardExit', Text = '', AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.5, 0), Size = UDim2.fromOffset(240, 72), BackgroundColor3 = Color3.fromRGB(255, 70, 90), AutoButtonColor = false, Visible = false}, hud)

	make('UICorner', {CornerRadius = UDim.new(0, 24)}, exit)
	make('UIStroke', {Thickness = 4, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, exit)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(215, 215, 215))}, exit)
	label(exit, 'BACK  [Q]', UDim2.new(1, -24, 1, -22), UDim2.fromOffset(12, 12), WHITE, 3)
end

print('World v3 built!')

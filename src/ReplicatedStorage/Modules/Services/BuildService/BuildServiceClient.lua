--!strict
local BuildServiceClient = {}

local PLS = game:GetService('Players')
local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local CAS = game:GetService('ContextActionService')
local RNS = game:GetService('RunService')
local SDS = game:GetService('SoundService')
local UIS = game:GetService('UserInputService')

local DAT_Client = require(RPS.Modules.Packages.DataService).client
local BLD_CSignals = require(script.Parent.BuildClientSignals)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local PLT_CSignals = require(RPS.Modules.Services.PlotService.PlotClientSignals)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local EFX_UTILS = require(RPS.Modules.Utils.EffectsUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local CELL = PLT_CONFIGS.CellSize
local WALL_REACH = 1

local plr = PLS.LocalPlayer
local remotes = RPS.Remotes.BuildService

BuildServiceClient.Selected = {
	Walls = 'Brick',
	Floors = 'Wood',
	Roofs = 'RedTiles',
	Doors = 'Door',
	Windows = 'Window',
	Shape = 'Gable'
}

BuildServiceClient.Mirror = false
BuildServiceClient.Rise = 1
BuildServiceClient.ColourMode = 'Whole'
BuildServiceClient.ColourRoofs = false

local OPENING_TOOLS = {
	Door = 'Doors',
	Window = 'Windows'
}

local CELL_TOOLS = {
	Floor = 'Floors',
	Roof = 'Roofs'
}

local SEE_THROUGH = {
	Wall = true,
	Floor = true,
	Door = true,
	Window = true
}

local mode = 'None'
local paintCategory = 'Walls'
local furnishing = false
local roofsHidden = false
local holding = false
local dragged = false
local dragLot: Model? = nil
local startX, startZ = 0, 0
local endX, endZ = 0, 0
local pendingKeys: {string} = {}
local pendingRoom: {string}? = nil
local hoverLot: Model? = nil

local hovered: Instance? = nil
local hoveredPart: BasePart? = nil
local hoveredFolder: string? = nil
local highlight: Highlight? = nil
local chosen: Instance? = nil
local chosenBox: Highlight? = nil
local lastAction = 0

local ghosts: {Part} = {}
local anchor: Part
local priceTag: BillboardGui
local priceLabel: TextLabel

local function makeAnchor()
	anchor = Instance.new('Part')
	anchor.Name = 'BuildAnchor'
	anchor.Anchored = true
	anchor.CanCollide = false
	anchor.CanQuery = false
	anchor.CanTouch = false
	anchor.Transparency = 1
	anchor.Size = Vector3.one
	anchor.Parent = WKS.Temp

	priceTag = Instance.new('BillboardGui')
	priceTag.Name = 'PriceTag'
	priceTag.Size = UDim2.fromOffset(260, 60)
	priceTag.StudsOffset = Vector3.new(0, 4, 0)
	priceTag.AlwaysOnTop = true
	priceTag.ResetOnSpawn = false
	priceTag.Adornee = anchor
	priceTag.Enabled = false
	priceTag.Parent = plr:WaitForChild('PlayerGui')

	priceLabel = Instance.new('TextLabel')
	priceLabel.Size = UDim2.fromScale(1, 1)
	priceLabel.BackgroundTransparency = 1
	priceLabel.Text = ''
	priceLabel.Font = Enum.Font.FredokaOne
	priceLabel.TextScaled = true
	priceLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
	priceLabel.Parent = priceTag

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 3
	stroke.Color = Color3.fromRGB(40, 30, 60)
	stroke.Parent = priceLabel
end

local function showPrice(Position: Vector3?, Text: string, Good: boolean)
	if not anchor or not anchor.Parent or not priceTag.Parent then
		makeAnchor()
	end

	if not Position then
		priceTag.Enabled = false
		return
	end

	anchor.Position = Position
	priceTag.Enabled = true
	priceLabel.Text = Text
	priceLabel.TextColor3 = Good and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(255, 90, 90)
end

local function getGhost(Index: number): Part
	local ghost = ghosts[Index]

	if not ghost or not ghost.Parent then
		ghost = Instance.new('Part')
		ghost.Name = 'Ghost'
		ghost.Anchored = true
		ghost.CanCollide = false
		ghost.CanQuery = false
		ghost.CanTouch = false
		ghost.Material = Enum.Material.SmoothPlastic
		ghost.Parent = WKS.Temp
		ghosts[Index] = ghost
	end

	return ghost
end

local function showGhosts(Pieces: {{CFrame: CFrame, Size: Vector3}}, Color: Color3)
	local lot = dragLot or hoverLot

	if BuildServiceClient.Mirror and lot and #Pieces > 0 then
		local area = GRD_UTILS.GetArea(lot).CFrame
		local mirrored = table.clone(Pieces)

		for _, piece in Pieces do
			local relative = area:ToObjectSpace(piece.CFrame)
			local flipped = CFrame.new(-relative.X, relative.Y, relative.Z) * relative.Rotation

			table.insert(mirrored, {CFrame = area * flipped, Size = piece.Size})
		end

		Pieces = mirrored
	end

	for index, piece in Pieces do
		local ghost = getGhost(index)
		ghost.CFrame = piece.CFrame
		ghost.Size = piece.Size
		ghost.Color = Color
		ghost.Transparency = 0.35
	end

	for index = #Pieces + 1, #ghosts do
		ghosts[index].Transparency = 1
	end
end

local function clearHighlight()
	hovered = nil
	hoveredPart = nil
	hoveredFolder = nil

	if highlight then
		highlight:Destroy()
		highlight = nil
	end
end

local function setChosen(Item: Instance?)
	if chosenBox then
		chosenBox:Destroy()
		chosenBox = nil
	end

	if Item then
		chosenBox = Instance.new('Highlight')
		chosenBox.FillTransparency = 1
		chosenBox.OutlineColor = Color3.fromRGB(255, 215, 0)
		chosenBox.Adornee = Item
		chosenBox.Parent = WKS.Temp
	end
end

local function clearPreview()
	chosen = nil
	setChosen(nil)
	showGhosts({}, Color3.new())
	showPrice(nil, '', true)
	clearHighlight()

	holding = false
	dragged = false
	dragLot = nil
	pendingKeys = {}
	pendingRoom = nil
end

-- touch building waits a moment before it starts, so a pinch or a second finger never builds
local TOUCH_WAIT = 0.12

local touchHooks: {RBXScriptConnection} = {}
local buildTouch: InputObject? = nil
local waitingTouch: InputObject? = nil
local waitingStart: Vector3? = nil
local fingers: {[InputObject]: boolean} = {}
local touchBlocked = false

local function dropTouches()
	for _, hook in touchHooks do
		hook:Disconnect()
	end

	table.clear(touchHooks)
	table.clear(fingers)
	buildTouch = nil
	waitingTouch = nil
	waitingStart = nil
	touchBlocked = false
end

-- stop the current touch build and ignore new ones until every finger is lifted
local function blockTouches()
	touchBlocked = true
	waitingTouch = nil
	waitingStart = nil

	if buildTouch then
		buildTouch = nil
		clearPreview()
	end
end

-- on touch there is no hover: hints only show while a finger is down, not stuck where the last tap was
local function touchIdle(): boolean
	return INP_UTILS.IsTouch() and buildTouch == nil
end

local function getDirhams(): number
	return DAT_Client:get('Dirhams') or 0
end

local function raycast(Filter: {Instance}): RaycastResult?
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Include
	params.FilterDescendantsInstances = Filter

	local ray = INP_UTILS.GetRay()

	return WKS:Raycast(ray.Origin, ray.Direction * 1000, params)
end

local function sightRaycast(): RaycastResult?
	local ray = INP_UTILS.GetRay()
	local params = RaycastParams.new()
	local skip: {Instance} = {}

	params.FilterType = Enum.RaycastFilterType.Exclude

	if plr.Character then
		table.insert(skip, plr.Character)
	end

	local temp = WKS:FindFirstChild('Temp')

	if temp then
		table.insert(skip, temp)
	end

	for _ = 1, 12 do
		params.FilterDescendantsInstances = skip

		local result = WKS:Raycast(ray.Origin, ray.Direction * 1000, params)

		if not result then
			return nil
		end

		local part = result.Instance

		if part.Transparency < 0.95 and part.LocalTransparencyModifier < 0.9 then
			return result
		end

		table.insert(skip, part)
	end

	return nil
end

local function getBuildsFilter(): {Instance}
	local filter = {}

	for _, lot in PLT_Client:GetStoryLots() do
		for _, folder in (lot:FindFirstChild('Builds') :: Instance):GetChildren() do
			if not roofsHidden or folder.Name ~= 'Roofs' then
				table.insert(filter, folder)
			end
		end
	end

	return filter
end

local function refreshRoofs()
	local hidden = furnishing or SEE_THROUGH[mode] == true or (mode == 'Paint' and paintCategory ~= 'Roofs') or (mode == 'Colour' and not BuildServiceClient.ColourRoofs)

	if hidden == roofsHidden then
		return
	end

	roofsHidden = hidden
	BLD_CSignals.RoofsHiddenChanged:Fire(roofsHidden)
end

local function planePoint(Lot: Model, Offset: number?): Vector3?
	local ray = INP_UTILS.GetRay()
	local height = GRD_UTILS.GetArea(Lot).Position.Y + (Offset or 0)

	if ray.Direction.Y >= -0.01 then
		return nil
	end

	return ray.Origin + ray.Direction * ((height - ray.Origin.Y) / ray.Direction.Y)
end

local function getTrimRoof(Lot: Model, Trim: Instance, Position: Vector3): Instance?
	if string.sub(Trim.Name, 1, 1) == 'P' then
		return nil
	end

	local roofs = BLD_UTILS.GetFolder(Lot, 'Roofs')
	local x, z = GRD_UTILS.ToCell(Lot, Position)
	local roof = roofs:FindFirstChild(GRD_UTILS.CellKey(x, z))
	local cell = Trim:GetAttribute('Cell')

	if not roof and typeof(cell) == 'string' then
		roof = roofs:FindFirstChild(cell)
	end

	if not roof then
		local best = math.huge

		for _, child in roofs:GetChildren() do
			if child:IsA('BasePart') then
				local offset = child.Position - Position
				local distance = Vector2.new(offset.X, offset.Z).Magnitude

				if distance < best and distance < PLT_CONFIGS.CellSize * 1.5 then
					roof, best = child, distance
				end
			end
		end
	end

	return roof
end

local function getHoveredItem(): (Instance?, string?, Model?, BasePart?)
	local sight = mode == 'Bulldoze'
	local result = if sight then sightRaycast() else raycast(getBuildsFilter())
	local current: Instance? = result and result.Instance

	while current and current.Parent do
		local folder = current.Parent

		if folder.Parent and folder.Parent.Name == 'Builds' then
			local lot = PLT_Client:GetLotOf(folder)

			if sight and not lot then
				return nil, nil, nil, nil
			end

			if folder.Name == 'Trims' and lot and result then
				local roof = getTrimRoof(lot, current, result.Position)

				if roof then
					return roof, 'Roofs', lot, roof :: BasePart
				end
			end

			return current, folder.Name, lot, result and result.Instance :: BasePart
		end

		current = folder
	end

	return nil, nil, nil, nil
end

local function nearestWall(): (Instance?, Model?)
	local lot, point = PLT_Client:PickLot()
	local builds = lot and lot:FindFirstChild('Builds')
	local walls = builds and builds:FindFirstChild('Walls')

	if not lot or not point or not walls then
		return nil, nil
	end

	local gx, gz = GRD_UTILS.ToGrid(lot, point)
	local best: Instance? = nil
	local bestDistance = WALL_REACH

	for _, wall in walls:GetChildren() do
		local dir, x, z = GRD_UTILS.ParseEdgeKey(wall.Name)

		if dir then
			local along = if dir == 'H' then gx - (x + 0.5) else gz - (z + 0.5)
			local across = if dir == 'H' then gz - z else gx - x
			local distance = math.max(math.abs(along) - 0.5, 0) + math.abs(across)

			if distance < bestDistance then
				best, bestDistance = wall, distance
			end
		end
	end

	return best, if best then lot else nil
end

local function setHighlight(Item: Instance, Color: Color3)
	if hovered == Item then
		return
	end

	clearHighlight()

	hovered = Item

	highlight = Instance.new('Highlight')
	highlight.FillColor = Color
	highlight.FillTransparency = 0.45
	highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
	highlight.Adornee = Item
	highlight.Parent = WKS.Temp
end

local function getItemPosition(Item: Instance): Vector3
	if Item:IsA('Model') then
		return Item:GetPivot().Position
	end

	return (Item :: BasePart).Position
end

local function wallPiece(Lot: Instance, Key: string, Rise: number?): {CFrame: CFrame, Size: Vector3}
	local dir, x, z = GRD_UTILS.ParseEdgeKey(Key)
	local height = BLD_UTILS.GetCeiling(Lot) * (Rise or 1)

	return {
		CFrame = GRD_UTILS.GetEdgeCFrame(Lot, dir :: string, x, z, height),
		Size = Vector3.new(CELL, height, BLD_CONFIGS.WallThickness)
	}
end

local function roofHeight(Lot: Model): number
	return BLD_UTILS.GetCeiling(Lot)
end

local function cellPiece(Lot: Instance, Category: string, Key: string): {CFrame: CFrame, Size: Vector3}
	local x, z = GRD_UTILS.ParseCellKey(Key)

	if Category == 'Roofs' then
		return {
			CFrame = BLD_UTILS.GetRoofCFrame(Lot, x :: number, z),
			Size = Vector3.new(CELL - 0.2, BLD_CONFIGS.RoofThickness + 0.1, CELL - 0.2)
		}
	end

	return {
		CFrame = GRD_UTILS.GetCellCFrame(Lot, x :: number, z, BLD_CONFIGS.FloorThickness + 0.1),
		Size = Vector3.new(CELL - 0.2, BLD_CONFIGS.FloorThickness + 0.1, CELL - 0.2)
	}
end

local function configColor(Config: {[string]: any}): Color3
	if Config.Color then
		return Config.Color
	end

	return (Config.Placeholder :: BasePart).Color
end

function BuildServiceClient:Init()
	makeAnchor()

	PLT_CSignals.StoryChanged:Connect(function()
		clearPreview()
	end)

	BLD_CSignals.PaintTabChanged:Connect(function(Category)
		paintCategory = Category
		refreshRoofs()
		clearHighlight()
	end)

	BLD_CSignals.BuildToggled:Connect(function()
		if mode == 'None' then
			PLT_Client:BringHome()
			BuildServiceClient:SetMode('Wall')
		else
			BuildServiceClient:SetMode('None')
		end
	end)

	BLD_CSignals.ToolSelected:Connect(function(Tool)
		BuildServiceClient:SetMode(Tool)
	end)

	BLD_CSignals.MaterialSelected:Connect(function(Category, Id)
		BuildServiceClient.Selected[Category] = Id
		BuildServiceClient:SetMode(mode)
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		if Id and mode ~= 'None' then
			BuildServiceClient:SetMode('None')
		end

		furnishing = Id ~= nil
		refreshRoofs()
	end)

	plr.CharacterRemoving:Connect(function()
		BuildServiceClient:SetMode('None')
	end)
end

function BuildServiceClient:SetMirror(Enabled: boolean)
	BuildServiceClient.Mirror = Enabled
	BLD_CSignals.MirrorChanged:Fire(Enabled)
	BuildServiceClient:Update()
end

function BuildServiceClient:SetRise(Rise: number)
	BuildServiceClient.Rise = Rise
	BLD_CSignals.RiseChanged:Fire(Rise)
	BuildServiceClient:Update()
end

function BuildServiceClient:GetMode(): string
	return mode
end

function BuildServiceClient:SetMode(NewMode: string)
	clearPreview()
	dropTouches()

	CAS:UnbindAction('Build Input')
	RNS:UnbindFromRenderStep('Build Update')

	if NewMode ~= 'None' and not PLT_Client:GetPlot() then
		INT_CSignals.Notify:Fire('CLAIM A STREET FIRST! RIDE A CONVEYOR!', Color3.fromRGB(255, 90, 90), 'Error')
		NewMode = 'None'
	end

	mode = NewMode
	refreshRoofs()
	BLD_CSignals.ModeChanged:Fire(mode)

	if mode == 'None' then
		return
	end

	CAS:BindAction('Build Input', function(Action: string, State: Enum.UserInputState, Input: InputObject)
		if Input.KeyCode == Enum.KeyCode.Q or Input.KeyCode == Enum.KeyCode.ButtonB then
			if State == Enum.UserInputState.Begin then
				BuildServiceClient:SetMode('None')
			end

			return Enum.ContextActionResult.Sink
		end

		if Input.UserInputType == Enum.UserInputType.MouseButton2 or Input.KeyCode == Enum.KeyCode.ButtonL2 then
			if State == Enum.UserInputState.Begin and holding then
				clearPreview()
			end

			return Enum.ContextActionResult.Pass
		end

		if State == Enum.UserInputState.Begin then
			BuildServiceClient:Press()
		elseif State == Enum.UserInputState.End then
			BuildServiceClient:Release()
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.UserInputType.MouseButton1, Enum.UserInputType.MouseButton2, Enum.KeyCode.Q, Enum.KeyCode.ButtonA, Enum.KeyCode.ButtonR2, Enum.KeyCode.ButtonB, Enum.KeyCode.ButtonL2)

	local function startTouch(Input: InputObject, Start: Vector3)
		waitingTouch = nil
		waitingStart = nil
		buildTouch = Input

		-- press where the finger first landed, then follow the finger
		INP_UTILS.SetTouchAt(Start)
		BuildServiceClient:Press()
		INP_UTILS.SetTouch(Input)
	end

	table.insert(touchHooks, UIS.TouchStarted:Connect(function(Input: InputObject, Processed: boolean)
		if Processed or INP_UTILS.IsControlTouch(Input) then
			return
		end

		fingers[Input] = true

		local count = 0

		for _ in fingers do
			count += 1
		end

		if count > 1 then
			blockTouches()
			return
		end

		if touchBlocked then
			return
		end

		local start = Input.Position

		waitingTouch = Input
		waitingStart = start

		task.delay(TOUCH_WAIT, function()
			if waitingTouch == Input and fingers[Input] and not touchBlocked then
				startTouch(Input, start)
			end
		end)
	end))

	table.insert(touchHooks, UIS.TouchEnded:Connect(function(Input: InputObject)
		if not fingers[Input] then
			return
		end

		fingers[Input] = nil

		-- a quick tap lifts before the wait is over: press and let go at once
		-- (a fast swipe also lands here, so read where the finger ended before letting go)
		if waitingTouch == Input and waitingStart and not touchBlocked then
			startTouch(Input, waitingStart)
			BuildServiceClient:Update()
		end

		if Input == buildTouch then
			buildTouch = nil
			BuildServiceClient:Release()
		end

		if next(fingers) == nil then
			touchBlocked = false
		end
	end))

	-- the screen changing size (rotating, split view) moves everything under the finger
	table.insert(touchHooks, WKS.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(function()
		if next(fingers) ~= nil then
			blockTouches()
		end
	end))

	RNS:BindToRenderStep('Build Update', Enum.RenderPriority.Input.Value + 1, function()
		BuildServiceClient:Update()
	end)
end

function BuildServiceClient:Update()
	if mode == 'Wall' then
		BuildServiceClient:UpdateWall()
	elseif CELL_TOOLS[mode] then
		BuildServiceClient:UpdateCells(CELL_TOOLS[mode])
	elseif OPENING_TOOLS[mode] then
		BuildServiceClient:UpdateOpening()
	elseif mode == 'Paint' or mode == 'Bulldoze' or mode == 'Colour' then
		BuildServiceClient:UpdateItem()
	end
end

function BuildServiceClient:SetColourMode(Mode: string)
	BuildServiceClient.ColourMode = Mode
	BLD_CSignals.ColourModeChanged:Fire(Mode)
	clearHighlight()
end

function BuildServiceClient:SetColourRoofs(Enabled: boolean)
	BuildServiceClient.ColourRoofs = Enabled
	clearHighlight()
	refreshRoofs()
end

function BuildServiceClient:GetChosen(): Instance?
	return if chosen and chosen.Parent then chosen else nil
end

function BuildServiceClient:Press()
	BuildServiceClient:Update()

	if mode == 'Wall' or CELL_TOOLS[mode] then
		if not hoverLot then
			return
		end

		holding = true
		dragged = false
		dragLot = hoverLot
		endX, endZ = startX, startZ
	elseif OPENING_TOOLS[mode] then
		local wall = hovered
		local id = BuildServiceClient.Selected[OPENING_TOOLS[mode]]

		if wall and wall:GetAttribute('Id') ~= id then
			EFX_UTILS.PlaySound(SDS.Construction.Pop, getItemPosition(wall))
			remotes.AddOpening:FireServer(wall, id, BuildServiceClient.Mirror)
			clearHighlight()
		end
	elseif mode == 'Paint' or mode == 'Bulldoze' then
		holding = true
		lastAction = 0
		BuildServiceClient:UseItem()
	elseif mode == 'Colour' and hovered then
		local index = if hoveredPart then table.find(BLD_UTILS.GetPaintParts(hovered), hoveredPart) else nil

		chosen = hovered
		setChosen(if index then hoveredPart else hovered)
		BLD_CSignals.ColourPicked:Fire(hovered, index)
	end
end

function BuildServiceClient:Release()
	local lot = dragLot

	if mode == 'Wall' and holding and lot and #pendingKeys > 0 then
		EFX_UTILS.PlaySound(SDS.Construction.Pop, anchor.Position)
		remotes.PlaceWalls:FireServer(GRD_UTILS.GetLotKey(lot), BuildServiceClient.Selected.Walls, startX, startZ, endX, endZ, BuildServiceClient.Mirror, BuildServiceClient.Rise)
	elseif CELL_TOOLS[mode] and holding and lot then
		local category = CELL_TOOLS[mode]
		local id = BuildServiceClient.Selected[category]
		local fill = remotes:FindFirstChild(if category == 'Roofs' then 'FillRoof' else 'FillRoom') :: RemoteEvent
		local place = remotes:FindFirstChild(if category == 'Roofs' then 'PlaceRoofs' else 'PlaceFloors') :: RemoteEvent

		if not dragged and pendingRoom then
			EFX_UTILS.PlaySound(SDS.Construction.Pop, anchor.Position)
			fill:FireServer(GRD_UTILS.GetLotKey(lot), id, startX, startZ, BuildServiceClient.Mirror, BuildServiceClient.Selected.Shape)
		elseif #pendingKeys > 0 then
			EFX_UTILS.PlaySound(SDS.Construction.Pop, anchor.Position)
			place:FireServer(GRD_UTILS.GetLotKey(lot), id, startX, startZ, endX, endZ, BuildServiceClient.Mirror, BuildServiceClient.Selected.Shape)
		end
	end

	holding = false
	dragged = false
	dragLot = nil
end

function BuildServiceClient:UpdateWall()
	local config = BLD_CONFIGS.Walls[BuildServiceClient.Selected.Walls]
	local lot = dragLot

	if holding and lot then
		local point = planePoint(lot)

		if not point then
			return
		end

		endX, endZ = GRD_UTILS.ToPoint(lot, point)
		pendingKeys = {}

		local pieces = {}

		local edges, isRoom = GRD_UTILS.GetWallEdges(startX, startZ, endX, endZ, GRD_UTILS.GetBounds(lot))

		for _, key in edges do
			if BLD_UTILS.CanPlaceWall(lot, key) then
				table.insert(pendingKeys, key)
				table.insert(pieces, wallPiece(lot, key, BuildServiceClient.Rise))
			end
		end

		local cost = #pendingKeys * config.Cost
		local good = getDirhams() >= cost

		showGhosts(pieces, good and configColor(config) or Color3.fromRGB(255, 80, 80))

		if #pieces > 0 then
			showPrice(pieces[#pieces].CFrame.Position + Vector3.new(0, pieces[#pieces].Size.Y / 2, 0), (if isRoom then 'ROOM! ' else '')..INT_UTILS.FormatNumber(cost)..' DIRHAMS', good)
		else
			showPrice(nil, '', true)
		end

		return
	end

	local point: Vector3?
	hoverLot, point = PLT_Client:PickLot()

	if not point or not hoverLot then
		showGhosts({}, Color3.new())
		showPrice(nil, '', true)
		return
	end

	local x, z = GRD_UTILS.ToPoint(hoverLot, point)
	local bounds = GRD_UTILS.GetBounds(hoverLot)

	startX = math.clamp(x, bounds.X0, bounds.X1)
	startZ = math.clamp(z, bounds.Z0, bounds.Z1)

	local postHeight = BLD_UTILS.GetCeiling(hoverLot) * BuildServiceClient.Rise
	local post = GRD_UTILS.ToWorld(hoverLot, Vector3.new(startX * CELL - CELL * PLT_CONFIGS.MaxCells / 2, postHeight / 2, startZ * CELL - CELL * PLT_CONFIGS.MaxCells / 2))

	if touchIdle() then
		showGhosts({}, Color3.new())
		showPrice(nil, '', true)
		return
	end

	showGhosts({{CFrame = post, Size = Vector3.new(1, postHeight, 1)}}, configColor(config))
	showPrice(post.Position + Vector3.new(0, postHeight / 2, 0), 'DRAG TO BUILD!', true)
end

function BuildServiceClient:UpdateCells(Category: string)
	local config = BLD_CONFIGS[Category][BuildServiceClient.Selected[Category]]
	local lot = dragLot

	if holding and lot then
		local point = planePoint(lot, if Category == 'Roofs' then BLD_UTILS.GetCeiling(lot) else 0)

		if not point then
			return
		end

		local bounds = GRD_UTILS.GetBounds(lot)
		local x, z = GRD_UTILS.ToCell(lot, point)

		endX = math.clamp(x, bounds.X0, bounds.X1 - 1)
		endZ = math.clamp(z, bounds.Z0, bounds.Z1 - 1)

		if endX ~= startX or endZ ~= startZ then
			dragged = true
		end

		if not dragged then
			return
		end

		pendingKeys = {}

		local pieces = {}

		for _, key in GRD_UTILS.GetRectCells(startX, startZ, endX, endZ, bounds) do
			if BLD_UTILS.CanPlaceCell(lot, Category, key) then
				table.insert(pendingKeys, key)
				table.insert(pieces, cellPiece(lot, Category, key))
			end
		end

		local cost = #pendingKeys * config.Cost
		local good = getDirhams() >= cost

		showGhosts(pieces, good and config.Color or Color3.fromRGB(255, 80, 80))

		if #pieces > 0 then
			showPrice(pieces[#pieces].CFrame.Position, INT_UTILS.FormatNumber(cost)..' DIRHAMS', good)
		else
			showPrice(nil, '', true)
		end

		return
	end

	local point: Vector3?
	hoverLot, point = PLT_Client:PickLot(if Category == 'Roofs' then roofHeight else nil)

	if not point or not hoverLot then
		showGhosts({}, Color3.new())
		showPrice(nil, '', true)
		return
	end

	local bounds = GRD_UTILS.GetBounds(hoverLot)
	local x, z = GRD_UTILS.ToCell(hoverLot, point)

	startX = math.clamp(x, bounds.X0, bounds.X1 - 1)
	startZ = math.clamp(z, bounds.Z0, bounds.Z1 - 1)
	endX, endZ = startX, startZ

	pendingRoom = BLD_UTILS.FindRoom(hoverLot, startX, startZ)
	pendingKeys = {}

	local pieces = {}
	local cells = pendingRoom or {GRD_UTILS.CellKey(startX, startZ)}

	for _, key in cells do
		if BLD_UTILS.CanPlaceCell(hoverLot, Category, key) then
			table.insert(pendingKeys, key)
			table.insert(pieces, cellPiece(hoverLot, Category, key))
		end
	end

	if touchIdle() then
		showGhosts({}, Color3.new())
		showPrice(nil, '', true)
		return
	end

	local cost = #pendingKeys * config.Cost
	local good = getDirhams() >= cost
	local center = GRD_UTILS.GetCellCFrame(hoverLot, startX, startZ, 0).Position

	if Category == 'Roofs' then
		center += Vector3.new(0, BLD_UTILS.GetCeiling(hoverLot), 0)
	end

	showGhosts(pieces, good and config.Color or Color3.fromRGB(255, 80, 80))

	if #pieces == 0 then
		showPrice(center, if Category == 'Roofs' then 'ALREADY ROOFED!' else 'ALREADY FLOORED!', true)
	elseif pendingRoom then
		showPrice(center, 'FILL ROOM! '..INT_UTILS.FormatNumber(cost), good)
	else
		showPrice(center, INT_UTILS.FormatNumber(cost)..' DIRHAMS', good)
	end
end

function BuildServiceClient:UpdateOpening()
	local id = BuildServiceClient.Selected[OPENING_TOOLS[mode]]
	local config = BLD_CONFIGS.Openings[id]
	local item, folder, lot = getHoveredItem()

	if not item or not lot or folder ~= 'Walls' then
		item, lot = nearestWall()
		folder = if item then 'Walls' else nil
	end

	if not item or not lot or folder ~= 'Walls' then
		clearHighlight()
		showGhosts({}, Color3.new())
		showPrice(nil, '', true)
		return
	end

	hovered = item

	local height = config.Top - config.Bottom
	local cost = config.Cost - BLD_UTILS.GetOpeningCost(item)
	local good = getDirhams() >= cost
	local cf = wallPiece(lot, item.Name).CFrame * CFrame.new(0, -BLD_UTILS.GetCeiling(lot) / 2 + config.Bottom + height / 2, 0)

	showGhosts({{CFrame = cf, Size = Vector3.new(CELL - 0.2, height, BLD_CONFIGS.WallThickness + 0.3)}}, good and Color3.fromRGB(120, 255, 140) or Color3.fromRGB(255, 80, 80))

	if item:GetAttribute('Id') == id then
		showPrice(cf.Position + Vector3.new(0, height, 0), 'ALREADY A '..string.upper(config.Name)..'!', true)
	elseif cost >= 0 then
		showPrice(cf.Position + Vector3.new(0, height, 0), INT_UTILS.FormatNumber(cost)..' DIRHAMS', good)
	else
		showPrice(cf.Position + Vector3.new(0, height, 0), '+'..INT_UTILS.FormatNumber(-cost)..' BACK', true)
	end
end

function BuildServiceClient:UpdateItem()
	local item, folder, _, part = getHoveredItem()

	if not item or not folder or folder == 'Trims' then
		clearHighlight()
		showPrice(nil, '', true)
		return
	end

	if mode == 'Colour' then
		local partMode = BuildServiceClient.ColourMode == 'Part' and part ~= nil and table.find(BLD_UTILS.GetPaintParts(item), part) ~= nil
		local target = if partMode then part :: Instance else item

		if not highlight or highlight.Adornee ~= target then
			setHighlight(target, Color3.fromRGB(255, 215, 90))
		end

		hovered = item
		hoveredPart = if partMode then part else nil
		hoveredFolder = folder
		showPrice(getItemPosition(item) + Vector3.new(0, 3, 0), if partMode then 'CLICK TO PICK THIS PART' else 'CLICK TO COLOUR', true)
		return
	end

	hoveredFolder = folder

	if mode == 'Bulldoze' then
		setHighlight(item, Color3.fromRGB(255, 60, 60))
		showPrice(getItemPosition(item) + Vector3.new(0, 3, 0), '+'..INT_UTILS.FormatNumber(item:GetAttribute('Cost') or 0)..' BACK', true)
	elseif folder == 'Walls' or folder == 'Floors' or folder == 'Roofs' then
		local config = BLD_CONFIGS[folder][BuildServiceClient.Selected[folder]]
		local difference = config.Cost - BLD_UTILS.GetMaterialCost(item)
		local position = getItemPosition(item) + Vector3.new(0, 3, 0)

		setHighlight(item, configColor(config))

		if folder == 'Roofs' and BLD_UTILS.GetMaterialId(item) == BuildServiceClient.Selected.Roofs and BLD_UTILS.GetRoofShape(item) ~= BuildServiceClient.Selected.Shape then
			showPrice(position, 'CHANGE SHAPE: FREE', true)
		elseif BLD_UTILS.GetMaterialId(item) == BuildServiceClient.Selected[folder] then
			showPrice(position, 'ALREADY '..string.upper(config.Name)..'!', true)
		elseif difference >= 0 then
			showPrice(position, INT_UTILS.FormatNumber(difference)..' DIRHAMS', getDirhams() >= difference)
		else
			showPrice(position, '+'..INT_UTILS.FormatNumber(-difference)..' BACK', true)
		end
	else
		clearHighlight()
		showPrice(nil, '', true)
	end

	if holding then
		BuildServiceClient:UseItem()
	end
end

function BuildServiceClient:UseItem()
	local item = hovered
	local folder = hoveredFolder

	if not item or not folder or os.clock() - lastAction < 0.12 then
		return
	end

	if mode == 'Bulldoze' then
		lastAction = os.clock()
		EFX_UTILS.PlaySound(SDS.Construction.Pop, getItemPosition(item))
		remotes.Bulldoze:FireServer(item)
		clearHighlight()
	elseif mode == 'Paint' and (folder == 'Walls' or folder == 'Floors' or folder == 'Roofs') then
		local id = BuildServiceClient.Selected[folder]

		if BLD_UTILS.GetMaterialId(item) == id then
			if folder == 'Roofs' and BLD_UTILS.GetRoofShape(item) ~= BuildServiceClient.Selected.Shape then
				lastAction = os.clock()
				EFX_UTILS.PlaySound(SDS.Construction.Pop, getItemPosition(item))
				remotes.RoofShape:FireServer(item, BuildServiceClient.Selected.Shape)
				clearHighlight()
			end

			return
		end

		lastAction = os.clock()
		EFX_UTILS.PlaySound(SDS.Construction.Pop, getItemPosition(item))
		remotes.Paint:FireServer(item, id)
		clearHighlight()
	end
end

return BuildServiceClient

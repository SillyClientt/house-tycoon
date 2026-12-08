--!strict
local ViewServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local UIS = game:GetService('UserInputService')

--// Modules
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local SET_Client = require(RPS.Modules.Services.SettingsService.SettingsServiceClient)
local PLT_CSignals = require(RPS.Modules.Services.PlotService.PlotClientSignals)
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local RMS_CONFIGS = require(RPS.Modules.Configs.RoomConfigs)
local GRD_UTILS = require(RPS.Modules.Utils.GridUtils)
local BLD_UTILS = require(RPS.Modules.Utils.BuildUtils)
local RMS_UTILS = require(RPS.Modules.Utils.RoomUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local CELL = PLT_CONFIGS.CellSize

local WHITE = Color3.fromRGB(255, 255, 255)

local BRIGHT = Color3.fromRGB(110, 235, 110)
local DIM = Color3.fromRGB(255, 210, 60)
local DARK = Color3.fromRGB(255, 80, 80)

local plr = PLS.LocalPlayer

local inside = false
local lightMap = false
local building = false
local smashing = false
local placing = false
local roofsHidden = false
local queued = false
local tiles: {Part} = {}
local lines: {Part} = {}
local watched: {[Instance]: boolean} = {}

local panel: Frame
local panelScale: UIScale
local panelSpot: UDim2
local buildBar: Frame
local storyLabel: TextLabel
local viewLabel: TextLabel
local lightLabel: TextLabel
local ceilingLabel: TextLabel
local legend: Frame

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	object.Parent = Parent

	return object
end

local function getStoryOf(Object: Instance): (number, Instance?)
	local current: Instance? = Object

	while current do
		local story = current:GetAttribute('Story')

		if story then
			return story :: number, current
		end

		if current.Parent and current.Parent.Name == 'Lots' then
			return 1, current
		end

		current = current.Parent
	end

	return 1, nil
end

local function getFade(Part: BasePart): number
	local story = getStoryOf(Part)
	local current = PLT_Client:GetStory()
	local folder = Part.Parent and Part.Parent.Name

	if story > current and (building or placing or inside) and not (smashing and not inside) then
		return 1
	end

	if folder == 'Roofs' or (folder == 'Trims' and string.sub(Part.Name, 1, 1) ~= 'P') then
		if roofsHidden then
			return 0.85
		elseif inside and story <= current then
			return 0.92
		end
	end

	return 0
end

local function apply(Part: Instance)
	if Part:IsA('BasePart') then
		Part.LocalTransparencyModifier = getFade(Part)
	end
end

local function refresh()
	local plot = PLT_Client:GetPlot()

	if not plot then
		return
	end

	for _, lot in (plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		for _, story in BLD_UTILS.GetStories(lot) do
			for _, part in (story:FindFirstChild('Builds') :: Folder):GetDescendants() do
				apply(part)
			end
		end
	end
end

local function clearTiles()
	for _, tile in tiles do
		tile:Destroy()
	end

	tiles = {}
end

local function drawLightMap()
	clearTiles()

	if not lightMap then
		return
	end

	for _, lot in PLT_Client:GetStoryLots() do
		local rooms = RMS_UTILS.GetRooms(lot)
		local light = RMS_UTILS.GetLighting(lot, rooms)

		for key, value in light do
			local x, z = GRD_UTILS.ParseCellKey(key)
			local tile = make('Part', {
				Name = 'LightTile',
				Anchored = true,
				CanCollide = false,
				CanQuery = false,
				CanTouch = false,
				CastShadow = false,
				Material = Enum.Material.Neon,
				Transparency = 0.55,
				Size = Vector3.new(CELL - 0.3, 0.1, CELL - 0.3),
				CFrame = GRD_UTILS.GetCellCFrame(lot, x :: number, z, 0) * CFrame.new(0, BLD_CONFIGS.FloorThickness + 0.08, 0),
				Color = if value >= RMS_CONFIGS.Bright then BRIGHT elseif value >= RMS_CONFIGS.Dim then DIM else DARK
			}, WKS.Temp)

			table.insert(tiles, tile)
		end
	end
end

local function drawGrid()
	for _, line in lines do
		line:Destroy()
	end

	lines = {}

	if not (building or placing) or SET_Client:Get('Grid') == false then
		return
	end

	local half = CELL * PLT_CONFIGS.MaxCells / 2
	local height = BLD_CONFIGS.FloorThickness + 0.06

	for _, lot in PLT_Client:GetStoryLots() do
		local bounds = GRD_UTILS.GetBounds(lot)
		local area = GRD_UTILS.GetArea(lot).CFrame
		local width = (bounds.X1 - bounds.X0) * CELL
		local depth = (bounds.Z1 - bounds.Z0) * CELL
		local midX = (bounds.X0 + bounds.X1) / 2 * CELL - half
		local midZ = (bounds.Z0 + bounds.Z1) / 2 * CELL - half

		for x = bounds.X0, bounds.X1 do
			table.insert(lines, make('Part', {Name = 'GridLine', Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = WHITE, Transparency = 0.55, Size = Vector3.new(0.1, 0.04, depth), CFrame = area * CFrame.new(x * CELL - half, height, midZ)}, WKS.Temp))
		end

		for z = bounds.Z0, bounds.Z1 do
			table.insert(lines, make('Part', {Name = 'GridLine', Anchored = true, CanCollide = false, CanQuery = false, CanTouch = false, CastShadow = false, Material = Enum.Material.Neon, Color = WHITE, Transparency = 0.55, Size = Vector3.new(width, 0.04, 0.1), CFrame = area * CFrame.new(midX, height, z * CELL - half)}, WKS.Temp))
		end
	end
end

local function queueLightMap()
	if queued or not lightMap then
		return
	end

	queued = true

	task.delay(0.3, function()
		queued = false
		drawLightMap()
	end)
end

local function watchPlot(Plot: Model?)
	if not Plot then
		return
	end

	for _, lot in (Plot:FindFirstChild('Lots') :: Folder):GetChildren() do
		if watched[lot] then
			continue
		end

		watched[lot] = true

		lot.DescendantAdded:Connect(function(Child)
			apply(Child)
			queueLightMap()
		end)

		lot.DescendantRemoving:Connect(queueLightMap)
	end
end

local function getFocusLot(): Model?
	local camera = WKS.CurrentCamera
	local best: Model?, bestDistance = nil, math.huge

	for _, lot in PLT_Client:GetStoryLots() do
		local distance = (GRD_UTILS.GetArea(lot).Position - camera.Focus.Position).Magnitude

		if distance < bestDistance then
			best, bestDistance = lot, distance
		end
	end

	return best
end

local function showCeiling()
	local lot = getFocusLot()

	ceilingLabel.Text = if lot then 'CEILING: '..BLD_UTILS.GetCeiling(lot) else 'CEILING: -'
end

local function nextCeiling()
	local lot = getFocusLot()

	if not lot then
		return
	end

	local options = BLD_CONFIGS.Ceilings
	local index = table.find(options, BLD_UTILS.GetCeiling(lot)) or 1

	RPS.Remotes.BuildService.Ceiling:FireServer(GRD_UTILS.GetLotKey(lot), options[index % #options + 1])
	INT_UTILS.Sound('Click')
end

local function updatePanel()
	local story = PLT_Client:GetStory()

	storyLabel.Text = 'FLOOR '..story
	viewLabel.Text = if inside then 'VIEW: INSIDE' else 'VIEW: OUTSIDE'
	lightLabel.Text = if lightMap then 'LIGHT MAP: ON' else 'LIGHT MAP: OFF'
	legend.Visible = lightMap
	showCeiling()
	panel.Visible = PLT_Client:GetPlot() ~= nil and (building or placing)
end

local function placePanel()
	local gui = panel.Parent :: ScreenGui

	if not panel.Visible then
		return
	end

	if building and buildBar.Visible then
		local barScale = buildBar:FindFirstChildOfClass('UIScale')
		local middle = buildBar.AbsolutePosition.X + buildBar.AbsoluteSize.X / 2 - gui.AbsolutePosition.X
		local top = buildBar.AbsolutePosition.Y

		for _, child in buildBar:GetChildren() do
			if child:IsA('GuiObject') and child.Visible and child.AbsolutePosition.Y < top then
				top = child.AbsolutePosition.Y
			end
		end

		top -= buildBar.AbsoluteSize.Y * 0.03 + gui.AbsolutePosition.Y

		panelScale.Scale = if barScale then barScale.Scale else 1
		panel.Position = UDim2.fromScale(middle / gui.AbsoluteSize.X, top / gui.AbsoluteSize.Y)
	else
		panelScale.Scale = 1
		panel.Position = panelSpot
	end
end

local function hookPanel()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('HouseTools')

	panel = gui:WaitForChild('Panel') :: Frame
	panelScale = panel:FindFirstChildOfClass('UIScale') or Instance.new('UIScale')
	panelScale.Parent = panel
	panelSpot = panel.Position
	legend = panel:WaitForChild('Legend') :: Frame
	buildBar = plr:WaitForChild('PlayerGui'):WaitForChild('HUD'):WaitForChild('BuildBar') :: Frame

	for _, name in {'AbsolutePosition', 'AbsoluteSize', 'Visible'} do
		buildBar:GetPropertyChangedSignal(name):Connect(placePanel)
	end

	panel:GetPropertyChangedSignal('Visible'):Connect(placePanel)

	for _, child in buildBar:GetChildren() do
		if child:IsA('GuiObject') then
			child:GetPropertyChangedSignal('Visible'):Connect(function()
				task.defer(placePanel)
			end)
		end
	end

	local floors = panel:WaitForChild('Floors') :: Frame
	local view = panel:WaitForChild('View') :: TextButton
	local light = panel:WaitForChild('Light') :: TextButton
	local ceiling = panel:WaitForChild('Ceiling') :: TextButton

	storyLabel = floors:WaitForChild('Label') :: TextLabel
	viewLabel = view:WaitForChild('Label') :: TextLabel
	lightLabel = light:WaitForChild('Label') :: TextLabel
	ceilingLabel = ceiling:WaitForChild('Label') :: TextLabel

	for name, offset in {Down = -1, Up = 1} do
		local arrow = floors:WaitForChild(name) :: TextButton

		INT_UTILS.Bounce(arrow)

		arrow.Activated:Connect(function()
			PLT_Client:SetStory(PLT_Client:GetStory() + offset)
		end)
	end

	INT_UTILS.Bounce(view)
	INT_UTILS.Bounce(light)

	view.Activated:Connect(function()
		ViewServiceClient:SetInside(not inside)
	end)

	light.Activated:Connect(function()
		ViewServiceClient:SetLightMap(not lightMap)
	end)

	INT_UTILS.Bounce(ceiling)
	ceiling.Activated:Connect(nextCeiling)

	task.spawn(function()
		while true do
			task.wait(0.4)

			if panel.Visible then
				showCeiling()
			end
		end
	end)
end

function ViewServiceClient:Init()
	hookPanel()

	PLT_CSignals.PlotChanged:Connect(function(Plot)
		PLT_Client:SetStory(1)
		watchPlot(Plot)
		refresh()
		drawLightMap()
		drawGrid()
		updatePanel()
	end)

	PLT_CSignals.StoryChanged:Connect(function()
		refresh()
		drawLightMap()
		drawGrid()
		updatePanel()
	end)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		local was = building

		building = Mode ~= 'None'
		smashing = Mode == 'Bulldoze'
		refresh()
		updatePanel()
		task.defer(placePanel)

		if was ~= building then
			drawGrid()
		end
	end)

	SET_Client.Changed:Connect(function(Key)
		if Key == 'Grid' then
			drawGrid()
		end
	end)

	BLD_CSignals.RoofsHiddenChanged:Connect(function(Hidden)
		roofsHidden = Hidden
		refresh()
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		local was = placing

		placing = Id ~= nil
		refresh()
		updatePanel()

		if was ~= placing then
			drawGrid()
		end
	end)

	UIS.InputBegan:Connect(function(Input, Processed)
		if Processed then
			return
		end

		if Input.KeyCode == Enum.KeyCode.PageUp or Input.KeyCode == Enum.KeyCode.X or Input.KeyCode == Enum.KeyCode.DPadUp then
			PLT_Client:SetStory(PLT_Client:GetStory() + 1)
		elseif Input.KeyCode == Enum.KeyCode.PageDown or Input.KeyCode == Enum.KeyCode.Z or Input.KeyCode == Enum.KeyCode.DPadDown then
			PLT_Client:SetStory(PLT_Client:GetStory() - 1)
		elseif Input.KeyCode == Enum.KeyCode.V or Input.KeyCode == Enum.KeyCode.DPadRight then
			ViewServiceClient:SetInside(not inside)
		elseif Input.KeyCode == Enum.KeyCode.L then
			ViewServiceClient:SetLightMap(not lightMap)
		elseif (Input.KeyCode == Enum.KeyCode.C or Input.KeyCode == Enum.KeyCode.DPadLeft) and building then
			nextCeiling()
		end
	end)

	watchPlot(PLT_Client:GetPlot())
	updatePanel()
end

function ViewServiceClient:SetInside(Enabled: boolean)
	inside = Enabled
	refresh()
	updatePanel()
end

function ViewServiceClient:SetLightMap(Enabled: boolean)
	lightMap = Enabled
	drawLightMap()
	updatePanel()
end

return ViewServiceClient

--!strict
local BuildBar = {}

--// Services
local GUS = game:GetService('GuiService')
local PLS = game:GetService('Players')
local RNS = game:GetService('RunService')
local RPS = game:GetService('ReplicatedStorage')
local UIS = game:GetService('UserInputService')

--// Modules
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local INT_CSignals = require(RPS.Modules.Services.InterfaceService.InterfaceClientSignals)
local BLD_Client = require(RPS.Modules.Services.BuildService.BuildServiceClient)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local INT_CONFIGS = require(RPS.Modules.Configs.InterfaceConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local bar = hud:WaitForChild('BuildBar') :: Frame
local tools = bar:WaitForChild('Tools') :: Frame
local materials = bar:WaitForChild('Materials') :: ScrollingFrame
local template = materials:WaitForChild('Template') :: TextButton
local hint = bar:WaitForChild('Hint') :: TextLabel
local paintTabs = bar:WaitForChild('PaintTabs') :: Frame
local wallsTab = paintTabs:WaitForChild('Walls') :: TextButton
local floorsTab = paintTabs:WaitForChild('Floors') :: TextButton
local roofsTab = paintTabs:WaitForChild('Roofs') :: TextButton
local mirrorBtn = bar:WaitForChild('Mirror') :: TextButton
local mirrorLabel = mirrorBtn:WaitForChild('Label') :: TextLabel
local heightBtn = bar:WaitForChild('Height') :: TextButton
local heightLabel = heightBtn:WaitForChild('Label') :: TextLabel
local shelf = bar:WaitForChild('Shelf') :: GuiObject
local barSize = INT_UTILS.GetRefSize(bar)

local TOOLS = {'Wall', 'Floor', 'Door', 'Window', 'Roof', 'Paint', 'Colour', 'Bulldoze'}

local HINTS = {
	Wall = 'DRAG A LINE FOR A WALL, OR CORNER TO CORNER FOR A ROOM!',
	Floor = 'CLICK INSIDE A ROOM TO FILL IT, OR DRAG!',
	Door = 'CLICK A WALL TO ADD A DOOR!',
	Window = 'CLICK A WALL TO ADD A WINDOW!',
	Roof = 'CLICK INSIDE A ROOM TO ROOF IT, OR DRAG!',
	Paint = 'CLICK OR DRAG OVER WALLS, FLOORS AND ROOFS!',
	Colour = 'CLICK A WALL, FLOOR, ROOF OR FURNITURE, THEN PICK A COLOUR!',
	Bulldoze = 'SMASH STUFF! YOU GET ALL YOUR DIRHAMS BACK!'
}

local currentMode = 'None'
local paintCategory = 'Walls'
local remotes = RPS.Remotes.BuildService

local shapes: ScrollingFrame
local colourPanel: Frame
local colourTitle: TextLabel
local modeButtons: {[string]: TextButton} = {}
local roofsButton: TextButton
local picker: Frame
local chosenItem: Instance? = nil
local chosenIndex: number? = nil
local hue, saturation, value = 0, 1, 1

local function sortedIds(Configs: {[string]: {[string]: any}}): {string}
	local ids = {}

	for id, config in Configs do
		if not config.Hidden then
			table.insert(ids, id)
		end
	end

	table.sort(ids, function(A, B)
		return Configs[A].Order < Configs[B].Order
	end)

	return ids
end

local function getColor(Config: {[string]: any}): Color3
	if Config.Color then
		return Config.Color
	end

	return (Config.Placeholder :: BasePart).Color
end

local function getWanted(Category: string): {[string]: boolean}
	local wanted = {}

	for _, lot in PLT_Client:GetLots() do
		local style = JOB_UTILS.GetStyle(lot)

		if style then
			for _, id in style[Category] or {} do
				wanted[id] = true
			end
		end
	end

	return wanted
end

local function addMaterials(Category: string)
	local configs = BLD_CONFIGS[Category]
	local wanted = getWanted(Category)

	for index, id in sortedIds(configs) do
		local config = configs[id]
		local button = template:Clone()
		local swatch = button:WaitForChild('Swatch') :: Frame
		local label = button:WaitForChild('Label') :: TextLabel
		local price = button:WaitForChild('Price') :: TextLabel
		local star = button:WaitForChild('Star') :: TextLabel

		button.Name = id
		button.LayoutOrder = if wanted[id] then index else index + 100
		button.Visible = true
		swatch.BackgroundColor3 = getColor(config)
		label.Text = string.upper(config.Name)
		price.Text = config.Cost..' DH'
		star.Visible = wanted[id] == true
		button.Parent = materials

		INT_UTILS.Bounce(button)
		INT_UTILS.SetPicked(button, BLD_Client.Selected[Category] == id)

		button.Activated:Connect(function()
			BLD_CSignals.MaterialSelected:Fire(Category, id)
		end)
	end
end

local function alert(Text: string)
	INT_CSignals.Notify:Fire(Text, Color3.fromRGB(255, 90, 90), 'Error')
end

local function describe(Item: Instance): string
	local id = Item:GetAttribute('Id')
	local category = Item:GetAttribute('Category')

	if category == 'Furniture' and FRN_CONFIGS.Items[id] then
		return string.upper(FRN_CONFIGS.Items[id].Name)
	end

	for _, configs in {BLD_CONFIGS.Walls, BLD_CONFIGS.Floors, BLD_CONFIGS.Roofs, BLD_CONFIGS.Openings} do
		if configs[id] then
			return string.upper(configs[id].Name)
		end
	end

	return 'THIS'
end

local function showChosen()
	local item = chosenItem

	if not item or not item.Parent then
		colourTitle.Text = 'CLICK SOMETHING TO COLOUR IT'
	elseif BLD_Client.ColourMode == 'Part' then
		colourTitle.Text = if chosenIndex then describe(item)..' - PART '..chosenIndex else describe(item)..' - CLICK A PART'
	else
		colourTitle.Text = describe(item)
	end

	for mode, button in modeButtons do
		INT_UTILS.SetPicked(button, BLD_Client.ColourMode == mode)
	end

	INT_UTILS.SetPicked(roofsButton, BLD_Client.ColourRoofs)
end

local function applyColour(Color: Color3?)
	local item = chosenItem

	if not item or not item.Parent then
		alert('CLICK SOMETHING TO COLOUR FIRST!')
		return
	end

	if not Color then
		remotes.Tint:FireServer(item, 'Reset')
	elseif BLD_Client.ColourMode == 'Part' then
		if not chosenIndex then
			alert('CLICK THE PART YOU WANT TO COLOUR!')
			return
		end

		remotes.Tint:FireServer(item, 'Part', chosenIndex, Color)
	else
		remotes.Tint:FireServer(item, 'Whole', nil, Color)
	end

	INT_UTILS.Sound('Click')
end

local function drag(Area: GuiButton, Callback: (number, number) -> ())
	local held = false

	local function use(Position: Vector3)
		local x = math.clamp((Position.X - Area.AbsolutePosition.X) / math.max(Area.AbsoluteSize.X, 1), 0, 1)
		local y = math.clamp((Position.Y - Area.AbsolutePosition.Y) / math.max(Area.AbsoluteSize.Y, 1), 0, 1)

		Callback(x, y)
	end

	Area.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			held = true
			use(Input.Position)
		end
	end)

	UIS.InputChanged:Connect(function(Input)
		if held and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			use(Input.Position)
		end
	end)

	UIS.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			held = false
		end
	end)
end

local function hookPicker(Inner: Frame)
	picker = Inner:WaitForChild('Picker') :: Frame

	local main = Inner:WaitForChild('Main') :: Frame
	local square = picker:WaitForChild('Square') :: TextButton
	local dot = square:WaitForChild('Dot') :: Frame
	local strip = picker:WaitForChild('Hue') :: TextButton
	local marker = strip:WaitForChild('Marker') :: Frame
	local preview = picker:WaitForChild('Preview') :: Frame
	local apply = picker:WaitForChild('Apply') :: TextButton
	local back = picker:WaitForChild('Back') :: TextButton

	local function show()
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		dot.Position = UDim2.fromScale(saturation, 1 - value)
		marker.Position = UDim2.fromScale(0.5, hue)
		preview.BackgroundColor3 = Color3.fromHSV(hue, saturation, value)
	end

	drag(square, function(X, Y)
		saturation, value = X, 1 - Y
		show()
	end)

	drag(strip, function(_, Y)
		hue = math.min(Y, 0.999)
		show()
	end)

	INT_UTILS.Bounce(apply)
	INT_UTILS.Bounce(back)

	apply.Activated:Connect(function()
		applyColour(Color3.fromHSV(hue, saturation, value))
	end)

	back.Activated:Connect(function()
		picker.Visible = false
		main.Visible = true
	end)

	local stick = Vector2.zero

	UIS.InputChanged:Connect(function(Input: InputObject)
		if Input.KeyCode == Enum.KeyCode.Thumbstick2 then
			stick = Vector2.new(Input.Position.X, Input.Position.Y)
		end
	end)

	RNS.RenderStepped:Connect(function(Delta: number)
		if not picker.Visible or stick.Magnitude < 0.2 then
			return
		end

		if GUS.SelectedObject == square then
			saturation = math.clamp(saturation + stick.X * Delta, 0, 1)
			value = math.clamp(value + stick.Y * Delta, 0, 1)
			show()
		elseif GUS.SelectedObject == strip then
			hue = math.clamp(hue - stick.Y * Delta * 0.5, 0, 0.999)
			show()
		end
	end)

	show()
end

local function hookColourPanel()
	colourPanel = bar:WaitForChild('ColourPanel') :: Frame

	local inner = colourPanel:WaitForChild('Inner') :: Frame
	local main = inner:WaitForChild('Main') :: Frame
	local modes = main:WaitForChild('Modes') :: Frame
	local palette = main:WaitForChild('Palette') :: Frame
	local actions = main:WaitForChild('Actions') :: Frame
	local swatch = palette:WaitForChild('Swatch') :: TextButton
	local custom = actions:WaitForChild('Custom') :: TextButton
	local reset = actions:WaitForChild('Reset') :: TextButton

	colourTitle = inner:WaitForChild('Title') :: TextLabel
	modeButtons.Whole = modes:WaitForChild('Whole') :: TextButton
	modeButtons.Part = modes:WaitForChild('Part') :: TextButton
	roofsButton = modes:WaitForChild('Roofs') :: TextButton

	for mode, button in modeButtons do
		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			BLD_Client:SetColourMode(mode)
			chosenIndex = nil
			showChosen()
		end)
	end

	INT_UTILS.Bounce(roofsButton)

	roofsButton.Activated:Connect(function()
		BLD_Client:SetColourRoofs(not BLD_Client.ColourRoofs)
		showChosen()
	end)

	for index, color in BLD_CONFIGS.Palette do
		local new = swatch:Clone()

		new.Name = 'Swatch'..index
		new.BackgroundColor3 = color
		new.LayoutOrder = index
		new.Visible = true
		new.Parent = palette

		INT_UTILS.Bounce(new)

		new.Activated:Connect(function()
			applyColour(color)
		end)
	end

	INT_UTILS.Bounce(custom)
	INT_UTILS.Bounce(reset)

	custom.Activated:Connect(function()
		main.Visible = false
		picker.Visible = true
	end)

	reset.Activated:Connect(function()
		applyColour(nil)
	end)

	hookPicker(inner)
	showChosen()
end

local function hookShapes()
	shapes = bar:WaitForChild('Shapes') :: ScrollingFrame

	for _, config in BLD_CONFIGS.RoofShapes do
		local button = shapes:WaitForChild(config.Id) :: TextButton

		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			BLD_CSignals.MaterialSelected:Fire('Shape', config.Id)
		end)
	end
end

local function nextRise()
	local options = BLD_CONFIGS.WallRises
	local index = 1

	for position, option in options do
		if option.Rise == BLD_Client.Rise then
			index = position
		end
	end

	BLD_Client:SetRise(options[index % #options + 1].Rise)
end

local function showRise(Rise: number)
	for _, option in BLD_CONFIGS.WallRises do
		if option.Rise == Rise then
			heightLabel.Text = 'HEIGHT: '..option.Name
		end
	end

	INT_UTILS.SetPicked(heightBtn, Rise < 1)
end

local function refresh(Mode: string)
	local changed = Mode ~= currentMode

	currentMode = Mode
	bar.Visible = Mode ~= 'None'

	if Mode == 'None' then
		return
	end

	if changed then
		INT_UTILS.Pop(bar)

		for _, gui in plrGui:GetChildren() do
			local window = gui:FindFirstChild('Window')

			if window and window:IsA('GuiObject') then
				window.Visible = false
			end
		end
	end

	for _, name in TOOLS do
		INT_UTILS.SetPicked(tools:WaitForChild(name) :: GuiObject, name == Mode)
	end

	for _, button in shapes:GetChildren() do
		if button:IsA('TextButton') then
			INT_UTILS.SetPicked(button, button.Name == BLD_Client.Selected.Shape)
		end
	end

	if Mode ~= 'Colour' then
		chosenItem, chosenIndex = nil, nil
	end

	for _, child in materials:GetChildren() do
		if child:IsA('GuiObject') and child ~= template then
			child:Destroy()
		end
	end

	if Mode == 'Wall' then
		addMaterials('Walls')
	elseif Mode == 'Floor' then
		addMaterials('Floors')
	elseif Mode == 'Roof' then
		addMaterials('Roofs')
	elseif Mode == 'Door' then
		addMaterials('Doors')
	elseif Mode == 'Window' then
		addMaterials('Windows')
	elseif Mode == 'Paint' then
		addMaterials(paintCategory)
	end

	INT_UTILS.SetPicked(wallsTab, paintCategory == 'Walls')
	INT_UTILS.SetPicked(floorsTab, paintCategory == 'Floors')
	INT_UTILS.SetPicked(roofsTab, paintCategory == 'Roofs')

	if changed then
		materials.CanvasPosition = Vector2.zero
	end

	paintTabs.Visible = Mode == 'Paint'
	shapes.Visible = Mode == 'Roof' or (Mode == 'Paint' and paintCategory == 'Roofs')
	shapes.Position = UDim2.fromScale(20 / barSize.X, (if Mode == 'Paint' then -54 else -6) / barSize.Y)
	colourPanel.Visible = Mode == 'Colour'
	materials.Visible = Mode ~= 'Bulldoze' and Mode ~= 'Colour'
	shelf.Visible = materials.Visible
	mirrorBtn.Visible = Mode ~= 'Colour'
	heightBtn.Visible = Mode == 'Wall'
	hint.Text = HINTS[Mode]

	if Mode == 'Colour' then
		showChosen()
	end
end

function BuildBar:Init()
	template.Visible = false
	bar.Visible = false
	paintTabs.Visible = false

	hookShapes()
	hookColourPanel()

	BLD_CSignals.ColourPicked:Connect(function(Item, Index)
		chosenItem = Item
		chosenIndex = Index
		showChosen()
	end)

	for _, name in TOOLS do
		local button = tools:WaitForChild(name) :: TextButton

		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			BLD_CSignals.ToolSelected:Fire(name)
		end)
	end

	for category, button in {Walls = wallsTab, Floors = floorsTab, Roofs = roofsTab} do
		INT_UTILS.Bounce(button)

		button.Activated:Connect(function()
			paintCategory = category
			BLD_CSignals.PaintTabChanged:Fire(category)
			refresh(currentMode)
		end)
	end

	UIS.InputBegan:Connect(function(Input, Processed)
		local tool = INT_CONFIGS.ToolKeys[Input.KeyCode]

		if Processed or not bar.Visible then
			return
		end

		if tool then
			BLD_CSignals.ToolSelected:Fire(tool)
		elseif Input.KeyCode == Enum.KeyCode.M or Input.KeyCode == Enum.KeyCode.ButtonY then
			BLD_Client:SetMirror(not BLD_Client.Mirror)
		elseif Input.KeyCode == Enum.KeyCode.H and currentMode == 'Wall' then
			nextRise()
		elseif Input.KeyCode == Enum.KeyCode.ButtonL1 or Input.KeyCode == Enum.KeyCode.ButtonR1 then
			local index = table.find(TOOLS, currentMode) or 1
			local step = if Input.KeyCode == Enum.KeyCode.ButtonL1 then -1 else 1

			BLD_CSignals.ToolSelected:Fire(TOOLS[(index - 1 + step) % #TOOLS + 1])
		end
	end)

	INT_UTILS.Bounce(mirrorBtn)

	mirrorBtn.Activated:Connect(function()
		BLD_Client:SetMirror(not BLD_Client.Mirror)
	end)

	INT_UTILS.Bounce(heightBtn)

	heightBtn.Activated:Connect(nextRise)

	BLD_CSignals.RiseChanged:Connect(function(Rise)
		showRise(Rise)
		INT_UTILS.Pop(heightBtn)
	end)

	showRise(BLD_Client.Rise)
	heightBtn.Visible = false

	BLD_CSignals.MirrorChanged:Connect(function(Enabled)
		mirrorLabel.Text = if Enabled then 'MIRROR: ON' else 'MIRROR: OFF'
		INT_UTILS.SetPicked(mirrorBtn, Enabled)
		INT_UTILS.Pop(mirrorBtn)
	end)

	BLD_CSignals.ModeChanged:Connect(refresh)
end

return BuildBar

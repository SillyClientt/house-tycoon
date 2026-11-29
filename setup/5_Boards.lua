local WKS = game:GetService('Workspace')
local RPS = game:GetService('ReplicatedStorage')
local SSG = game:GetService('ServerStorage')

local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)

local HALF = PLT_CONFIGS.CellSize * PLT_CONFIGS.MaxCells / 2
local INK = Color3.fromRGB(40, 30, 60)
local CHECKER = 'rbxassetid://73588548499979'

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

local function text(Parent: Instance, Name: string, Text: string, Position: UDim2, Size: UDim2, Color: Color3?): TextLabel
	local label = make('TextLabel', {Name = Name, Text = Text, Position = Position, Size = Size, BackgroundTransparency = 1, Font = Enum.Font.FredokaOne, TextScaled = true, TextColor3 = Color or Color3.new(1, 1, 1)}, Parent)

	make('UIStroke', {Thickness = 3, Color = INK}, label)

	return label
end

local function prompt(Board: BasePart, Point: string, Name: string, X: number, Action: string, Key: Enum.KeyCode)
	local attachment = make('Attachment', {Name = Point, Position = Vector3.new(X, -5.4, -0.8)}, Board)

	make('ProximityPrompt', {Name = Name, ActionText = Action, ObjectText = 'Job Board', KeyboardKeyCode = Key, HoldDuration = 0.3, MaxActivationDistance = 14, RequiresLineOfSight = false, Enabled = false}, attachment)
end

for _, plot in WKS.Plots:GetChildren() do
	for _, lot in plot.Lots:GetChildren() do
		for _, name in {'Sign', 'Board'} do
			local old = lot:FindFirstChild(name)

			if old then
				old:Destroy()
			end
		end

		local area = lot:FindFirstChild('Area') :: BasePart
		local board = make('Part', {Name = 'Board', Size = Vector3.new(10, 8, 0.4), CFrame = area.CFrame * CFrame.new(-HALF + 6, 6, -HALF - 2.2), Material = Enum.Material.SmoothPlastic, Color = Color3.fromRGB(70, 60, 90)}, lot)

		for _, x in {-1, 1} do
			make('Part', {Name = 'Post', Size = Vector3.new(0.6, 6.2, 0.6), CFrame = board.CFrame * CFrame.new(x * 4.2, -4.9, 0.4), Material = Enum.Material.Wood, Color = Color3.fromRGB(140, 95, 60)}, board)
		end

		local screen = make('SurfaceGui', {Name = 'Screen', Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0, MaxDistance = 140}, board)

		make('ImageLabel', {Name = 'Checker', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CHECKER, ImageColor3 = Color3.fromRGB(255, 255, 255), ImageTransparency = 0.9, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(60, 60)}, screen)

		local header = make('Frame', {Name = 'Header', Size = UDim2.new(1, 0, 0, 92), BackgroundColor3 = Color3.fromRGB(255, 150, 60), BorderSizePixel = 0}, screen)

		make('Frame', {Name = 'Stripe', Position = UDim2.new(0, 0, 1, -12), Size = UDim2.new(1, 0, 0, 12), BackgroundColor3 = Color3.fromRGB(255, 255, 255), BorderSizePixel = 0}, header)
		text(header, 'Title', 'JOB BOARD', UDim2.fromOffset(14, 4), UDim2.new(1, -28, 0, 50))
		text(header, 'Client', 'JOB FOR YOU!', UDim2.fromOffset(14, 52), UDim2.new(1, -28, 0, 26), Color3.fromRGB(255, 240, 160))

		local list = make('Frame', {Name = 'List', Position = UDim2.fromOffset(18, 100), Size = UDim2.new(1, -36, 0, 228), BackgroundTransparency = 1}, screen)

		make('UIListLayout', {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, list)

		for index = 1, 10 do
			local line = text(list, 'Line'..index, '', UDim2.new(), UDim2.new(1, 0, 0, 21))
			line.LayoutOrder = index
			line.TextXAlignment = Enum.TextXAlignment.Left
			line.Visible = false
		end

		text(screen, 'Money', '', UDim2.fromOffset(14, 332), UDim2.new(1, -28, 0, 34), Color3.fromRGB(255, 214, 64))
		text(screen, 'Yard', '', UDim2.fromOffset(14, 368), UDim2.new(1, -28, 0, 26), Color3.fromRGB(200, 230, 255))

		prompt(board, 'YardPoint', 'Yard', -3.6, 'BIGGER YARD', Enum.KeyCode.F)
		prompt(board, 'JobPoint', 'Job', -1.2, 'NEW JOB', Enum.KeyCode.T)
		prompt(board, 'SellPoint', 'Sell', 1.2, 'SELL HOUSE', Enum.KeyCode.E)
		prompt(board, 'RentPoint', 'Rent', 3.6, 'RENT OUT', Enum.KeyCode.R)

		make('Folder', {Name = 'Residents'}, lot)
	end
end

local old = SSG:FindFirstChild('OldMap') or make('Folder', {Name = 'OldMap'}, SSG)
local clientele = SSG.Modules.Services:FindFirstChild('ClienteleService')

if clientele then
	clientele.Parent = old
end

print('Boards built!')

local WKS = game:GetService('Workspace')

local CHECKER = 'rbxassetid://73588548499979'
local FONT = Enum.Font.FredokaOne
local BIG = Enum.Font.LuckiestGuy

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 246, 225)
local GOLD = Color3.fromRGB(255, 200, 40)

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	if object:IsA('BasePart') then
		object.Anchored = true
		object.CanCollide = false
		object.TopSurface = Enum.SurfaceType.Smooth
		object.BottomSurface = Enum.SurfaceType.Smooth
	end

	object.Parent = Parent

	return object
end

local function corner(Object: GuiObject, Radius: number)
	make('UICorner', {CornerRadius = UDim.new(0, Radius)}, Object)
end

local function outline(Object: GuiObject, Thickness: number)
	make('UIStroke', {Thickness = Thickness, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round}, Object)
end

local function text(Parent: Instance, Name: string, Text: string, Position: UDim2, Size: UDim2, Color: Color3?, Font: Enum.Font?, Stroke: number?): TextLabel
	local label = make('TextLabel', {Name = Name, Text = Text, Position = Position, Size = Size, BackgroundTransparency = 1, Font = Font or FONT, TextScaled = true, TextColor3 = Color or WHITE, ZIndex = 3}, Parent)

	if Stroke ~= 0 then
		make('UIStroke', {Thickness = Stroke or 3, Color = INK, LineJoinMode = Enum.LineJoinMode.Round}, label)
	end

	return label
end

local function trim(Board: BasePart, Name: string, Size: Vector3, Offset: CFrame, Material: Enum.Material?, Shape: Enum.PartType?): Part
	return make('Part', {Name = Name, Size = Size, CFrame = Board.CFrame * Offset, Material = Material or Enum.Material.SmoothPlastic, Shape = Shape or Enum.PartType.Block, Color = WHITE}, Board)
end

local function buildDecor(Board: BasePart)
	for _, child in Board:GetChildren() do
		if child:IsA('BasePart') or child:IsA('SurfaceGui') or child:IsA('BillboardGui') then
			child:Destroy()
		end
	end

	Board.Material = Enum.Material.WoodPlanks
	Board.Color = Color3.fromRGB(120, 80, 50)

	for _, x in {-1, 1} do
		trim(Board, 'Post', Vector3.new(0.9, 6.4, 0.9), CFrame.new(x * 4.4, -5, 0.3), Enum.Material.WoodPlanks).Color = Color3.fromRGB(150, 100, 60)
		trim(Board, 'Side', Vector3.new(0.6, 9, 0.8), CFrame.new(x * 5.2, 0.1, 0))
	end

	trim(Board, 'Top', Vector3.new(11, 0.6, 0.8), CFrame.new(0, 4.3, 0))
	trim(Board, 'Bottom', Vector3.new(11, 0.6, 0.8), CFrame.new(0, -4.3, 0))

	for _, x in {-1, 1} do
		trim(Board, 'Roof', Vector3.new(6.6, 0.55, 1.8), CFrame.new(x * 2.9, 5.65, 0.1) * CFrame.Angles(0, 0, -x * math.rad(22)))
	end

	trim(Board, 'Ridge', Vector3.new(1.1, 1.1, 1.1), CFrame.new(0, 6.95, 0.1), Enum.Material.SmoothPlastic, Enum.PartType.Ball).Color = GOLD
	trim(Board, 'Gable', Vector3.new(0.4, 1.3, 4.2), CFrame.new(0, 5.15, 0.35) * CFrame.Angles(0, math.rad(90), 0), Enum.Material.WoodPlanks, Enum.PartType.Block).Color = Color3.fromRGB(120, 80, 50)
	trim(Board, 'Pole', Vector3.new(4.4, 0.25, 0.25), CFrame.new(5.2, 6.7, 0) * CFrame.Angles(0, 0, math.rad(90)), Enum.Material.Metal, Enum.PartType.Cylinder).Color = Color3.fromRGB(200, 200, 210)
	trim(Board, 'FlagA', Vector3.new(2, 0.6, 0.1), CFrame.new(6.25, 8.3, 0))
	trim(Board, 'FlagB', Vector3.new(2, 0.6, 0.1), CFrame.new(6.25, 7.7, 0))

	local screen = make('SurfaceGui', {Name = 'Screen', Face = Enum.NormalId.Front, SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud, PixelsPerStud = 50, LightInfluence = 0, MaxDistance = 140, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, Board)

	local paper = make('Frame', {Name = 'Paper', Size = UDim2.fromScale(1, 1), BackgroundColor3 = CREAM, BorderSizePixel = 0, ZIndex = 1}, screen)

	make('ImageLabel', {Name = 'Checker', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CHECKER, ImageColor3 = Color3.fromRGB(255, 180, 80), ImageTransparency = 0.88, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(50, 50), ZIndex = 1}, paper)

	local header = make('Frame', {Name = 'Header', Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(476, 98), BackgroundColor3 = Color3.fromRGB(255, 150, 60), ZIndex = 2}, screen)

	corner(header, 22)
	outline(header, 5)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(215, 215, 215))}, header)

	local stripe = make('Frame', {Name = 'Stripe', AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = WHITE, ZIndex = 2}, header)

	corner(stripe, 22)

	local gloss = make('Frame', {Name = 'Gloss', Position = UDim2.fromOffset(8, 5), Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = WHITE, BackgroundTransparency = 0.65, ZIndex = 2}, header)

	corner(gloss, 16)
	text(header, 'Title', 'JOB BOARD', UDim2.fromOffset(16, 8), UDim2.new(1, -110, 0, 52), WHITE, BIG, 4)
	text(header, 'Client', 'JOB FOR YOU!', UDim2.fromOffset(16, 64), UDim2.new(1, -110, 0, 26), Color3.fromRGB(255, 245, 170), BIG, 3)

	local flag = make('Frame', {Name = 'Flag', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -46, 0.5, 0), Size = UDim2.fromOffset(74, 74), Rotation = 8, BackgroundColor3 = WHITE, ZIndex = 3}, header)

	corner(flag, 18)
	outline(flag, 4)

	local half = make('Frame', {Name = 'Half', Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = Color3.fromRGB(220, 40, 60), ZIndex = 3}, flag)

	corner(half, 16)
	text(flag, 'Icon', '\u{1F3E0}', UDim2.fromScale(0.15, 0.12), UDim2.fromScale(0.7, 0.7), WHITE, FONT, 0).ZIndex = 4

	local progress = make('Frame', {Name = 'Progress', Position = UDim2.fromOffset(16, 118), Size = UDim2.fromOffset(468, 30), BackgroundColor3 = Color3.fromRGB(70, 55, 130), ZIndex = 2}, screen)

	corner(progress, 15)
	outline(progress, 4)

	local fill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = Color3.fromRGB(90, 215, 80), ZIndex = 3}, progress)

	corner(fill, 15)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(190, 190, 190))}, fill)
	text(progress, 'Count', '0 / 7 DONE', UDim2.fromOffset(10, 3), UDim2.new(1, -20, 1, -6), WHITE, BIG, 3).ZIndex = 4

	local list = make('Frame', {Name = 'List', Position = UDim2.fromOffset(16, 158), Size = UDim2.fromOffset(468, 172), BackgroundTransparency = 1, ZIndex = 2}, screen)

	make('UIGridLayout', {CellSize = UDim2.fromOffset(230, 30), CellPadding = UDim2.fromOffset(8, 4), FillDirection = Enum.FillDirection.Horizontal, SortOrder = Enum.SortOrder.LayoutOrder}, list)

	for index = 1, 10 do
		local row = make('Frame', {Name = 'Line'..index, LayoutOrder = index, BackgroundColor3 = WHITE, Visible = false, ZIndex = 2}, list)

		corner(row, 15)
		make('UIStroke', {Thickness = 2.5, Color = Color3.fromRGB(220, 200, 170), ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, row)

		local mark = make('Frame', {Name = 'Mark', AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = WHITE, ZIndex = 3}, row)

		make('UICorner', {CornerRadius = UDim.new(1, 0)}, mark)
		outline(mark, 3)
		text(mark, 'Check', '', UDim2.fromOffset(3, 3), UDim2.new(1, -6, 1, -6), WHITE, FONT, 0).ZIndex = 4

		local label = text(row, 'Text', '', UDim2.fromOffset(32, 4), UDim2.new(1, -40, 1, -8), INK, FONT, 0)
		label.TextXAlignment = Enum.TextXAlignment.Left
		label.RichText = true
		make('UITextSizeConstraint', {MaxTextSize = 15}, label)
	end

	local money = text(screen, 'Money', '', UDim2.fromOffset(16, 336), UDim2.fromOffset(468, 34), WHITE, BIG, 3)
	money.BackgroundTransparency = 0
	money.BackgroundColor3 = GOLD
	money.ZIndex = 2
	make('UICorner', {CornerRadius = UDim.new(1, 0)}, money)
	outline(money, 4)
	make('UIPadding', {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 3), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, money)
	make('UIStroke', {Thickness = 2.5, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, money)

	local yard = text(screen, 'Yard', '', UDim2.fromOffset(16, 374), UDim2.fromOffset(468, 22), Color3.fromRGB(120, 90, 200), FONT, 0)
	yard.ZIndex = 2

	local alert = make('BillboardGui', {Name = 'Alert', Size = UDim2.fromScale(5, 3.2), StudsOffset = Vector3.new(0, 9.6, 0), MaxDistance = 150, LightInfluence = 0, Enabled = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, Board)

	local bubble = make('Frame', {Name = 'Bubble', Size = UDim2.fromScale(1, 1), BackgroundColor3 = GOLD, Rotation = -6}, alert)

	make('UICorner', {CornerRadius = UDim.new(0.35, 0)}, bubble)
	make('UIStroke', {Thickness = 4, Color = INK}, bubble)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 250, 200), Color3.fromRGB(255, 170, 30))}, bubble)
	text(bubble, 'Label', 'DONE!', UDim2.fromScale(0.08, 0.12), UDim2.fromScale(0.84, 0.5), WHITE, BIG, 4)
	text(bubble, 'Sub', 'SELL OR RENT!', UDim2.fromScale(0.1, 0.6), UDim2.fromScale(0.8, 0.3), INK, BIG, 0)
end

for _, plot in WKS.Plots:GetChildren() do
	for _, lot in plot.Lots:GetChildren() do
		local board = lot:FindFirstChild('Board')

		if board then
			buildDecor(board)
		end
	end
end

print('Boards v2 built!')

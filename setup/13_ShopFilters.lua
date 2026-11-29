local RPS = game:GetService('ReplicatedStorage')
local SGI = game:GetService('StarterGui')

local CHECKER = 'rbxassetid://73588548499979'
local FONT = Enum.Font.FredokaOne
local BIG = Enum.Font.LuckiestGuy

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 246, 225)
local NAVY = Color3.fromRGB(95, 75, 215)
local GREEN = Color3.fromRGB(80, 210, 80)
local YELLOW = Color3.fromRGB(255, 205, 40)
local ORANGE = Color3.fromRGB(255, 140, 40)
local PINK = Color3.fromRGB(255, 95, 180)
local SKY = Color3.fromRGB(60, 170, 255)
local PURPLE = Color3.fromRGB(150, 90, 255)
local RED = Color3.fromRGB(255, 70, 90)
local LAVENDER = Color3.fromRGB(215, 205, 255)

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	object.Parent = Parent

	return object
end

local function corner(Object: GuiObject, Radius: number)
	make('UICorner', {CornerRadius = UDim.new(0, Radius)}, Object)
end

local function round(Object: GuiObject)
	make('UICorner', {CornerRadius = UDim.new(1, 0)}, Object)
end

local function outline(Object: GuiObject, Thickness: number)
	make('UIStroke', {Thickness = Thickness, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round}, Object)
end

local function darker(Color: Color3, Amount: number): Color3
	local h, s, v = Color:ToHSV()

	return Color3.fromHSV(h, math.min(s * 1.1, 1), v * Amount)
end

local function glossy(Object: GuiObject, Color: Color3, Radius: number, Thickness: number, Checker: boolean?)
	Object.BackgroundColor3 = Color
	Object.BorderSizePixel = 0
	corner(Object, Radius)
	outline(Object, Thickness)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(215, 215, 215))}, Object)

	local lip = make('Frame', {Name = 'Lip', AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, math.max(Radius, 8)), BackgroundColor3 = darker(Color, 0.72), BorderSizePixel = 0, ZIndex = 1}, Object)

	corner(lip, Radius)

	if Checker then
		local image = make('ImageLabel', {Name = 'Checker', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CHECKER, ImageColor3 = WHITE, ImageTransparency = 0.82, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(36, 36), ZIndex = 1}, Object)

		corner(image, Radius)
	end

	local gloss = make('Frame', {Name = 'Gloss', Position = UDim2.fromOffset(5, 4), Size = UDim2.new(1, -10, 0.4, 0), BackgroundColor3 = WHITE, BackgroundTransparency = 0.7, BorderSizePixel = 0, ZIndex = 2}, Object)

	corner(gloss, math.max(Radius - 4, 4))
	make('UIGradient', {Rotation = 90, Transparency = NumberSequence.new(0.1, 0.85)}, gloss)
end

local function text(Parent: Instance, Name: string, Text: string, Size: UDim2, Position: UDim2, Color: Color3?, Font: Enum.Font?, Stroke: number?): TextLabel
	local label = make('TextLabel', {
		Name = Name,
		Text = Text,
		Size = Size,
		Position = Position,
		BackgroundTransparency = 1,
		Font = Font or FONT,
		TextScaled = true,
		TextColor3 = Color or WHITE,
		ZIndex = 3
	}, Parent)

	make('UIStroke', {Thickness = Stroke or 2.5, Color = INK, LineJoinMode = Enum.LineJoinMode.Round}, label)

	return label
end

local hud = SGI.HUD
local catalogue = hud.Catalogue
local old = catalogue:FindFirstChild('Filters')

if old then
	old:Destroy()
end

catalogue.Size = UDim2.fromOffset(700, 530)

local filters = make('Frame', {Name = 'Filters', Position = UDim2.fromOffset(16, 110), Size = UDim2.new(1, -32, 0, 46), BackgroundTransparency = 1, ZIndex = 3}, catalogue)

local search = make('Frame', {Name = 'Search', Size = UDim2.fromOffset(210, 44), BackgroundColor3 = WHITE, ZIndex = 3}, filters)

corner(search, 14)
outline(search, 3)
text(search, 'Icon', '\u{1F50D}', UDim2.fromOffset(28, 28), UDim2.fromOffset(8, 8), WHITE, FONT, 0).ZIndex = 4

make('TextBox', {
	Name = 'Box',
	Text = '',
	PlaceholderText = 'SEARCH...',
	PlaceholderColor3 = Color3.fromRGB(150, 140, 170),
	Font = BIG,
	TextScaled = true,
	TextColor3 = INK,
	TextXAlignment = Enum.TextXAlignment.Left,
	BackgroundTransparency = 1,
	ClearTextOnFocus = false,
	Position = UDim2.fromOffset(40, 10),
	Size = UDim2.new(1, -50, 1, -18),
	ZIndex = 4
}, search)

local prices = make('Frame', {Name = 'Prices', Position = UDim2.fromOffset(220, 0), Size = UDim2.fromOffset(330, 44), BackgroundTransparency = 1, ZIndex = 3}, filters)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, prices)

local chip = make('TextButton', {Name = 'Template', Text = '', Size = UDim2.fromOffset(78, 40), AutoButtonColor = false, Visible = false}, prices)

glossy(chip, YELLOW, 14, 3)

local chipLabel = text(chip, 'Label', 'ALL', UDim2.new(1, -10, 1, -16), UDim2.fromOffset(5, 8), WHITE, BIG, 2)
chipLabel.ZIndex = 4

local sort = make('TextButton', {Name = 'Sort', Text = '', AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(112, 40), AutoButtonColor = false}, filters)

glossy(sort, PURPLE, 14, 3)

local sortLabel = text(sort, 'Label', 'SORT: NORMAL', UDim2.new(1, -12, 1, -16), UDim2.fromOffset(6, 8), WHITE, BIG, 2)
sortLabel.ZIndex = 4

catalogue.Items.Position = UDim2.fromOffset(16, 162)
catalogue.Items.Size = UDim2.new(1, -32, 1, -176)
catalogue.Empty.Position = UDim2.fromOffset(50, 260)

print('Shop filters done!')

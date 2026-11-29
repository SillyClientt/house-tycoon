local SGI = game:GetService('StarterGui')

local FONT = Enum.Font.FredokaOne
local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 248, 230)
local ORANGE = Color3.fromRGB(255, 150, 60)
local SKY = Color3.fromRGB(90, 190, 255)
local PURPLE = Color3.fromRGB(160, 110, 255)
local RED = Color3.fromRGB(255, 90, 90)
local YELLOW = Color3.fromRGB(255, 214, 64)

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	object.Parent = Parent

	return object
end

local function style(Object: GuiObject, Radius: number, Thickness: number)
	make('UICorner', {CornerRadius = UDim.new(0, Radius)}, Object)
	make('UIStroke', {Thickness = Thickness, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, Object)
end

local function text(Parent: Instance, Name: string, Text: string, Size: UDim2, Position: UDim2, Color: Color3?): TextLabel
	local label = make('TextLabel', {Name = Name, Text = Text, Size = Size, Position = Position, BackgroundTransparency = 1, Font = FONT, TextScaled = true, TextColor3 = Color or WHITE}, Parent)

	make('UIStroke', {Thickness = 2.5, Color = INK}, label)

	return label
end

local function iconButton(Parent: Instance, Name: string, Icon: string, Label: string, Color: Color3, Order: number)
	local button = make('TextButton', {Name = Name, Text = '', Size = UDim2.fromOffset(96, 96), BackgroundColor3 = Color, AutoButtonColor = false, LayoutOrder = Order}, Parent)

	style(button, 18, 3)
	text(button, 'Icon', Icon, UDim2.fromScale(1, 0.58), UDim2.fromScale(0, 0.04))
	text(button, 'Label', Label, UDim2.fromScale(0.9, 0.3), UDim2.fromScale(0.05, 0.64))
end

local hud = SGI:WaitForChild('HUD')
local bar = hud.BuildBar
local oldMaterials = bar.Materials
local template = oldMaterials.Template

local materials = make('ScrollingFrame', {
	Name = 'Materials',
	Position = oldMaterials.Position,
	Size = UDim2.new(1, -20, 0, 70),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = INK,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	VerticalScrollBarInset = Enum.ScrollBarInset.None
}, bar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Top, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, materials)
make('UIPadding', {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 3)}, materials)

template.Parent = materials
oldMaterials:Destroy()

local oldStar = template:FindFirstChild('Star')

if oldStar then
	oldStar:Destroy()
end

local star = text(template, 'Star', '\u{2B50}', UDim2.fromOffset(24, 24), UDim2.new(1, -20, 0, -8), YELLOW)
star.Visible = false

local oldTabs = bar:FindFirstChild('PaintTabs')

if oldTabs then
	oldTabs:Destroy()
end

local paintTabs = make('Frame', {Name = 'PaintTabs', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 0, -8), Size = UDim2.fromOffset(260, 42), BackgroundTransparency = 1, Visible = false}, bar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, paintTabs)

for index, info in {{'Walls', 'PAINT WALLS', ORANGE}, {'Floors', 'PAINT FLOORS', YELLOW}} do
	local button = make('TextButton', {Name = info[1], Text = info[2], Font = FONT, TextScaled = true, TextColor3 = WHITE, Size = UDim2.fromOffset(124, 40), BackgroundColor3 = info[3], AutoButtonColor = false, LayoutOrder = index}, paintTabs)

	style(button, 12, 3)
	make('UIPadding', {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, button)
	make('UIStroke', {Thickness = 2, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, button)
end

local catalogue = hud.Catalogue

catalogue.Tabs.Template.Size = UDim2.fromOffset(94, 38)

local oldEmpty = catalogue:FindFirstChild('Empty')

if oldEmpty then
	oldEmpty:Destroy()
end

local empty = text(catalogue, 'Empty', 'NO JOBS YET! CLAIM A STREET AND READ THE JOB BOARDS!', UDim2.new(1, -80, 0, 70), UDim2.fromOffset(40, 220), INK)
empty.Visible = false
empty.TextColor3 = Color3.fromRGB(255, 150, 60)

local card = catalogue.Items.Template
local oldTag = card:FindFirstChild('Tag')

if oldTag then
	oldTag:Destroy()
end

local tag = make('TextLabel', {Name = 'Tag', Text = 'JAPANESE', Font = FONT, TextScaled = true, TextColor3 = WHITE, Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(78, 18), BackgroundColor3 = RED, Visible = false, ZIndex = 3}, card)

make('UICorner', {CornerRadius = UDim.new(1, 0)}, tag)
make('UIStroke', {Thickness = 1.5, Color = INK}, tag)
make('UIPadding', {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4)}, tag)

local oldControls = hud:FindFirstChild('Controls')

if oldControls then
	oldControls:Destroy()
end

local controls = make('Frame', {Name = 'Controls', AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -18, 0.45, 0), Size = UDim2.fromOffset(96, 430), BackgroundTransparency = 1, Visible = false}, hud)

make('UIListLayout', {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}, controls)

iconButton(controls, 'View', '\u{1F3A5}', 'TOP VIEW', SKY, 1)
iconButton(controls, 'Turn', '\u{1F504}', 'TURN', PURPLE, 2)
iconButton(controls, 'Spin', '\u{21AA}\u{FE0F}', 'SPIN [R]', ORANGE, 3)
iconButton(controls, 'Stop', '\u{270B}', 'STOP [Q]', RED, 4)

print('HUD updated!')

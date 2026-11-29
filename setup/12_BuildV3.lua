local RPS = game:GetService('ReplicatedStorage')
local SGI = game:GetService('StarterGui')
local WKS = game:GetService('Workspace')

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

for _, plot in WKS.Plots:GetChildren() do
	for _, lot in plot.Lots:GetChildren() do
		local builds = lot:FindFirstChild('Builds')

		for _, name in {'Roofs', 'Trims'} do
			if builds and not builds:FindFirstChild(name) then
				make('Folder', {Name = name}, builds)
			end
		end
	end
end

local remotes = RPS.Remotes

for _, name in {'PlaceRoofs', 'FillRoof'} do
	if not remotes.BuildService:FindFirstChild(name) then
		make('RemoteEvent', {Name = name}, remotes.BuildService)
	end
end

local staffRemotes = remotes:FindFirstChild('StaffService') or make('Folder', {Name = 'StaffService'}, remotes)

if not staffRemotes:FindFirstChild('GiveMoney') then
	make('RemoteEvent', {Name = 'GiveMoney'}, staffRemotes)
end

local hud = SGI.HUD

for _, object in hud:GetDescendants() do
	if (object:IsA('TextButton') or object:IsA('TextLabel')) and object.Text ~= '' and object:FindFirstChild('Gloss') then
		local label = make('TextLabel', {
			Name = 'Label',
			Text = object.Text,
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
			Font = object.Font,
			TextScaled = true,
			TextColor3 = object.TextColor3,
			ZIndex = 4
		}, object)

		for _, child in object:GetChildren() do
			if child:IsA('UIPadding') or (child:IsA('UIStroke') and child.ApplyStrokeMode == Enum.ApplyStrokeMode.Contextual) then
				child.Parent = label
			end
		end

		object.Text = ''
	end
end

local bar = hud.BuildBar
local tools = bar.Tools
local roof = tools:FindFirstChild('Roof') or tools.Window:Clone()

roof.Name = 'Roof'
roof.Parent = tools
roof.BackgroundColor3 = Color3.fromRGB(200, 90, 60)
roof.Lip.BackgroundColor3 = darker(Color3.fromRGB(200, 90, 60), 0.72)
roof.Icon.Text = '\u{1F3E0}'
roof.Label.Text = 'ROOF'

local order = {'Wall', 'Floor', 'Door', 'Window', 'Roof', 'Paint', 'Bulldoze'}

for index, name in order do
	local button = tools[name]

	button.LayoutOrder = index
	button.Size = UDim2.fromOffset(74, 82)
	button.Key.Number.Text = tostring(index)
	button.Label.Size = UDim2.new(1, -4, 0.3, 0)
	button.Label.Position = UDim2.new(0, 2, 0.68, -1)
end

tools.UIListLayout.Padding = UDim.new(0, 6)

local tabs = bar.PaintTabs
local roofsTab = tabs:FindFirstChild('Roofs') or tabs.Floors:Clone()

roofsTab.Name = 'Roofs'
roofsTab.LayoutOrder = 3
roofsTab.BackgroundColor3 = Color3.fromRGB(200, 90, 60)
roofsTab.Lip.BackgroundColor3 = darker(Color3.fromRGB(200, 90, 60), 0.72)
roofsTab.Label.Text = 'PAINT ROOFS'
roofsTab.Parent = tabs
tabs.Size = UDim2.fromOffset(430, 42)

local old = hud:FindFirstChild('StaffMoney')

if old then
	old:Destroy()
end

local staff = make('TextButton', {Name = 'StaffMoney', Text = '', AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -16, 0, 64), Size = UDim2.fromOffset(170, 64), AutoButtonColor = false, Rotation = -3, Visible = false}, hud)

glossy(staff, Color3.fromRGB(80, 210, 80), 18, 4, true)
text(staff, 'Tag', 'STAFF ONLY', UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 6), YELLOW, BIG, 2).ZIndex = 4
text(staff, 'Label', '+10,000 DH', UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 26), WHITE, BIG, 3).ZIndex = 4

print('Build v3 done!')

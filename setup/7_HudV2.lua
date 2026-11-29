local SGI = game:GetService('StarterGui')
local SSG = game:GetService('ServerStorage')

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

local function bigButton(Parent: Instance, Name: string, Icon: string, Label: string, Color: Color3, Size: UDim2, Order: number): TextButton
	local button = make('TextButton', {Name = Name, Text = '', Size = Size, AutoButtonColor = false, LayoutOrder = Order}, Parent)

	glossy(button, Color, 18, 4, true)
	text(button, 'Icon', Icon, UDim2.fromScale(0.8, 0.6), UDim2.fromScale(0.1, 0.04), WHITE, FONT, 0)

	local label = text(button, 'Label', Label, UDim2.new(1, 8, 0.32, 0), UDim2.new(0, -4, 0.68, -2), WHITE, BIG, 3)
	label.ZIndex = 4

	return button
end

local function closeButton(Parent: Instance)
	local close = make('TextButton', {Name = 'Close', Text = 'X', Font = BIG, TextScaled = true, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.fromOffset(54, 54), AutoButtonColor = false, Rotation = 8, ZIndex = 5}, Parent)

	glossy(close, RED, 27, 4)
	round(close)
	make('UIPadding', {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, close)
	make('UIStroke', {Thickness = 3, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, close)
end

local function window(Name: string, Title: string, Icon: string, Color: Color3, Size: UDim2): Frame
	local frame = make('Frame', {Name = Name, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.53), Size = Size, Visible = false}, nil)

	frame.BackgroundColor3 = CREAM
	corner(frame, 28)
	outline(frame, 5)

	local inner = make('ImageLabel', {Name = 'Checker', Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = CHECKER, ImageColor3 = Color, ImageTransparency = 0.9, ScaleType = Enum.ScaleType.Tile, TileSize = UDim2.fromOffset(40, 40), ZIndex = 1}, frame)

	corner(inner, 28)

	local header = make('Frame', {Name = 'Header', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(1, -60, 0, 72), Rotation = -1.5, ZIndex = 4}, frame)

	glossy(header, Color, 22, 5, true)
	text(header, 'Icon', Icon, UDim2.fromOffset(70, 70), UDim2.fromOffset(-24, -14), WHITE, FONT, 0).Rotation = -14
	text(header, 'Title', Title, UDim2.new(1, -110, 0, 50), UDim2.fromOffset(55, 8), WHITE, BIG, 4)
	closeButton(frame)

	return frame
end

local old = SSG:FindFirstChild('OldMap') or make('Folder', {Name = 'OldMap'}, SSG)
local existing = SGI:FindFirstChild('HUD')

if existing then
	existing.Name = 'OldHUD'
	existing.Parent = old
end

local hud = make('ScreenGui', {Name = 'HUD', ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = false}, SGI)

local profile = make('Frame', {Name = 'Profile', Position = UDim2.fromOffset(14, 12), Size = UDim2.fromOffset(340, 104)}, hud)

glossy(profile, NAVY, 22, 4, true)

local avatar = make('ImageLabel', {Name = 'Avatar', Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(80, 80), BackgroundColor3 = LAVENDER, ScaleType = Enum.ScaleType.Crop, ZIndex = 3}, profile)

corner(avatar, 18)
outline(avatar, 4)

local badge = make('Frame', {Name = 'Badge', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(84, 82), Size = UDim2.fromOffset(38, 38), ZIndex = 5}, profile)

glossy(badge, SKY, 19, 3)
round(badge)
text(badge, 'Count', '1', UDim2.new(1, -8, 1, -10), UDim2.fromOffset(4, 6), WHITE, BIG, 2.5).ZIndex = 6

local playerName = text(profile, 'PlayerName', 'PlayerName', UDim2.fromOffset(150, 30), UDim2.fromOffset(104, 8), WHITE, BIG, 3)
playerName.TextXAlignment = Enum.TextXAlignment.Left

local user = text(profile, 'User', '@username', UDim2.fromOffset(78, 16), UDim2.fromOffset(254, 16), LAVENDER, FONT, 1.5)
user.TextXAlignment = Enum.TextXAlignment.Right

local title = make('Frame', {Name = 'Title', Position = UDim2.fromOffset(104, 40), Size = UDim2.fromOffset(170, 24), BackgroundColor3 = GREEN, ZIndex = 3}, profile)

round(title)
outline(title, 3)
text(title, 'Label', 'ROOKIE BUILDER', UDim2.new(1, -14, 1, -6), UDim2.fromOffset(7, 3), WHITE, BIG, 2).ZIndex = 4

local bar = make('Frame', {Name = 'Bar', Position = UDim2.fromOffset(104, 70), Size = UDim2.fromOffset(224, 24), BackgroundColor3 = Color3.fromRGB(45, 35, 100), ZIndex = 3}, profile)

round(bar)
outline(bar, 3)

local fill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(0.3, 1), BackgroundColor3 = GREEN, ZIndex = 4}, bar)

round(fill)
make('UIGradient', {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(190, 255, 150), Color3.fromRGB(60, 190, 60))}, fill)
text(bar, 'Count', '0 / 2 HOUSES', UDim2.new(1, -16, 1, -6), UDim2.fromOffset(8, 3), WHITE, FONT, 2).ZIndex = 5

local menu = make('Frame', {Name = 'Menu', Position = UDim2.fromOffset(14, 134), Size = UDim2.fromOffset(208, 208), BackgroundTransparency = 1}, hud)

make('UIGridLayout', {CellSize = UDim2.fromOffset(96, 96), CellPadding = UDim2.fromOffset(14, 14), SortOrder = Enum.SortOrder.LayoutOrder}, menu)
bigButton(menu, 'Build', '\u{1F528}', 'BUILD', ORANGE, UDim2.new(), 1)
bigButton(menu, 'Furnish', '\u{1F6CB}\u{FE0F}', 'SHOP', PINK, UDim2.new(), 2)

local jobsBtn = bigButton(menu, 'Jobs', '\u{1F4CB}', 'JOBS', PURPLE, UDim2.new(), 3)

bigButton(menu, 'Home', '\u{1F3E0}', 'HOME', SKY, UDim2.new(), 4)

local jobsBadge = make('Frame', {Name = 'Badge', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -6, 0, 6), Size = UDim2.fromOffset(34, 34), Visible = false, ZIndex = 6}, jobsBtn)

glossy(jobsBadge, RED, 17, 3)
round(jobsBadge)
text(jobsBadge, 'Count', '1', UDim2.new(1, -10, 1, -10), UDim2.fromOffset(5, 6), WHITE, BIG, 2).ZIndex = 7

local chips = make('Frame', {Name = 'Chips', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -12), Size = UDim2.fromOffset(340, 42), BackgroundTransparency = 1}, hud)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder}, chips)

for index, info in {{'Sold', '\u{1F3E0}', '0 BUILT', ORANGE}, {'Rented', '\u{1F511}', '0 RENTED', SKY}} do
	local chip = make('Frame', {Name = info[1], Size = UDim2.fromOffset(164, 40), LayoutOrder = index}, chips)

	glossy(chip, NAVY, 20, 3, true)
	text(chip, 'Icon', info[2], UDim2.fromOffset(44, 44), UDim2.fromOffset(-8, -6), WHITE, FONT, 0).Rotation = -12
	text(chip, 'Value', info[3], UDim2.new(1, -50, 1, -12), UDim2.fromOffset(40, 7), WHITE, BIG, 2.5).TextXAlignment = Enum.TextXAlignment.Left

	local strip = make('Frame', {Name = 'Strip', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 36, 1, -3), Size = UDim2.new(1, -50, 0, 4), BackgroundColor3 = info[4], ZIndex = 3}, chip)

	round(strip)
end

local money = make('Frame', {Name = 'Money', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -66), Size = UDim2.fromOffset(340, 88)}, hud)

glossy(money, GREEN, 22, 4, true)
text(money, 'Icon', '\u{1F4B5}', UDim2.fromOffset(92, 92), UDim2.fromOffset(-18, -8), WHITE, FONT, 0).Rotation = -14

local amount = text(money, 'Amount', '0', UDim2.new(1, -110, 0, 50), UDim2.fromOffset(92, 6), WHITE, BIG, 4)
amount.TextXAlignment = Enum.TextXAlignment.Left
make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(255, 240, 150))}, amount)

local rate = text(money, 'Rate', '+0 RENT / 30s', UDim2.new(1, -110, 0, 22), UDim2.fromOffset(94, 56), Color3.fromRGB(255, 250, 200), FONT, 2)
rate.TextXAlignment = Enum.TextXAlignment.Left

local dh = make('Frame', {Name = 'Tag', AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(46, 46), ZIndex = 3, Rotation = 10}, money)

glossy(dh, YELLOW, 23, 3)
round(dh)
text(dh, 'Label', 'DH', UDim2.new(1, -12, 1, -16), UDim2.fromOffset(6, 9), WHITE, BIG, 2.5).ZIndex = 4

local banner = make('Frame', {Name = 'Banner', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 40, 0, 12), Size = UDim2.fromOffset(520, 58), Visible = false}, hud)

glossy(banner, YELLOW, 29, 4, true)
text(banner, 'Icon', '\u{1F4A1}', UDim2.fromOffset(62, 62), UDim2.fromOffset(-16, -6), WHITE, FONT, 0).Rotation = -12
text(banner, 'Label', 'HOP ON A CONVEYOR AND CLAIM A STREET!', UDim2.new(1, -70, 1, -18), UDim2.fromOffset(48, 9), WHITE, BIG, 3)

local notifications = make('Frame', {Name = 'Notifications', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 40, 0, 88), Size = UDim2.fromOffset(620, 200), BackgroundTransparency = 1}, hud)

make('UIListLayout', {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, notifications)

local notif = text(notifications, 'Notif', 'WOOHOO!', UDim2.new(1, 0, 0, 42), UDim2.new(), WHITE, BIG, 4)
notif.Visible = false

local controls = make('Frame', {Name = 'Controls', AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -16, 0.45, 0), Size = UDim2.fromOffset(92, 430), BackgroundTransparency = 1, Visible = false}, hud)

make('UIListLayout', {Padding = UDim.new(0, 12), SortOrder = Enum.SortOrder.LayoutOrder, VerticalAlignment = Enum.VerticalAlignment.Center}, controls)
bigButton(controls, 'View', '\u{1F3A5}', 'TOP VIEW', SKY, UDim2.fromOffset(92, 92), 1)
bigButton(controls, 'Turn', '\u{1F504}', 'TURN', PURPLE, UDim2.fromOffset(92, 92), 2)
bigButton(controls, 'Spin', '\u{21AA}\u{FE0F}', 'SPIN [R]', ORANGE, UDim2.fromOffset(92, 92), 3)
bigButton(controls, 'Stop', '\u{270B}', 'STOP [Q]', RED, UDim2.fromOffset(92, 92), 4)

local buildBar = make('Frame', {Name = 'BuildBar', AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 90, 1, -10), Size = UDim2.fromOffset(580, 222), BackgroundTransparency = 1, Visible = false}, hud)

local hint = text(buildBar, 'Hint', 'HOLD AND DRAG TO BUILD WALLS!', UDim2.new(1, -80, 0, 26), UDim2.fromOffset(40, 0), WHITE, BIG, 3)
hint.ZIndex = 3

local shelf = make('Frame', {Name = 'Shelf', Position = UDim2.fromOffset(20, 30), Size = UDim2.new(1, -40, 0, 84), ZIndex = 1}, buildBar)

glossy(shelf, Color3.fromRGB(70, 150, 255), 20, 4, true)

local materials = make('ScrollingFrame', {
	Name = 'Materials',
	Position = UDim2.fromOffset(28, 34),
	Size = UDim2.new(1, -56, 0, 78),
	BackgroundTransparency = 1,
	BorderSizePixel = 0,
	ScrollingDirection = Enum.ScrollingDirection.X,
	ScrollBarThickness = 6,
	ScrollBarImageColor3 = INK,
	CanvasSize = UDim2.new(),
	AutomaticCanvasSize = Enum.AutomaticSize.X,
	ZIndex = 3
}, buildBar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Top, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, materials)
make('UIPadding', {PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingTop = UDim.new(0, 6)}, materials)

local template = make('TextButton', {Name = 'Template', Text = '', Size = UDim2.fromOffset(80, 62), AutoButtonColor = false, Visible = false}, materials)

glossy(template, CREAM, 14, 3)

local swatch = make('Frame', {Name = 'Swatch', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 4), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = WHITE, ZIndex = 3}, template)

round(swatch)
outline(swatch, 2.5)
text(template, 'Label', 'BRICK', UDim2.new(1, -8, 0, 15), UDim2.fromOffset(4, 31), WHITE, BIG, 2)
text(template, 'Price', '12 DH', UDim2.new(1, -16, 0, 12), UDim2.fromOffset(8, 46), YELLOW, FONT, 1.5)

local star = text(template, 'Star', '\u{2B50}', UDim2.fromOffset(26, 26), UDim2.new(1, -20, 0, -10), YELLOW, FONT, 0)
star.Visible = false
star.ZIndex = 5

local tray = make('Frame', {Name = 'Tray', AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, 104), ZIndex = 1}, buildBar)

glossy(tray, NAVY, 24, 4, true)

local tools = make('Frame', {Name = 'Tools', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 10, 1, -10), Size = UDim2.new(1, -20, 0, 86), BackgroundTransparency = 1, ZIndex = 3}, buildBar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, tools)

local toolList = {
	{'Wall', '\u{1F9F1}', 'WALLS', ORANGE},
	{'Floor', '\u{1F7EB}', 'FLOORS', YELLOW},
	{'Door', '\u{1F6AA}', 'DOOR', PURPLE},
	{'Window', '\u{1F5BC}\u{FE0F}', 'WINDOW', SKY},
	{'Paint', '\u{1F3A8}', 'PAINT', PINK},
	{'Bulldoze', '\u{1F4A5}', 'SMASH', RED}
}

for index, info in toolList do
	local button = bigButton(tools, info[1], info[2], info[3], info[4], UDim2.fromOffset(82, 82), index)
	local key = make('Frame', {Name = 'Key', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(6, 6), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = WHITE, ZIndex = 6}, button)

	round(key)
	outline(key, 3)
	text(key, 'Number', tostring(index), UDim2.new(1, -8, 1, -8), UDim2.fromOffset(4, 5), INK, BIG, 0).ZIndex = 7
end

local paintTabs = make('Frame', {Name = 'PaintTabs', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 20, 0, -6), Size = UDim2.fromOffset(280, 42), BackgroundTransparency = 1, Visible = false}, buildBar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, paintTabs)

for index, info in {{'Walls', 'PAINT WALLS', ORANGE}, {'Floors', 'PAINT FLOORS', YELLOW}} do
	local button = make('TextButton', {Name = info[1], Text = '', Size = UDim2.fromOffset(134, 40), AutoButtonColor = false, LayoutOrder = index}, paintTabs)

	glossy(button, info[3], 14, 4)
	text(button, 'Label', info[2], UDim2.new(1, -12, 1, -14), UDim2.fromOffset(6, 7), WHITE, BIG, 2.5)
end

local catalogue = window('Catalogue', 'FURNITURE SHOP!', '\u{1F6CB}\u{FE0F}', PINK, UDim2.fromOffset(700, 470))
catalogue.Parent = hud

local tabs = make('ScrollingFrame', {Name = 'Tabs', Position = UDim2.fromOffset(16, 52), Size = UDim2.new(1, -32, 0, 54), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollingDirection = Enum.ScrollingDirection.X, ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.X, ZIndex = 3}, catalogue)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, tabs)

local tab = make('TextButton', {Name = 'Template', Text = 'LIVING', Font = BIG, TextScaled = true, TextColor3 = WHITE, Size = UDim2.fromOffset(86, 40), AutoButtonColor = false, Visible = false}, tabs)

glossy(tab, SKY, 14, 3)
make('UIPadding', {PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 7), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, tab)
make('UIStroke', {Thickness = 2, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, tab)

local items = make('ScrollingFrame', {Name = 'Items', Position = UDim2.fromOffset(16, 112), Size = UDim2.new(1, -32, 1, -126), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = INK, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 3}, catalogue)

make('UIGridLayout', {CellSize = UDim2.fromOffset(150, 158), CellPadding = UDim2.fromOffset(12, 14), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, items)
make('UIPadding', {PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, items)

local card = make('TextButton', {Name = 'Template', Text = '', AutoButtonColor = false, Visible = false}, items)

glossy(card, WHITE, 18, 4)

local viewport = make('ViewportFrame', {Name = 'Viewport', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 7), Size = UDim2.new(1, -14, 0, 96), BackgroundColor3 = Color3.fromRGB(200, 232, 255), Ambient = Color3.fromRGB(210, 210, 210), LightColor = WHITE, ZIndex = 3}, card)

corner(viewport, 14)
make('UIGradient', {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(235, 248, 255), Color3.fromRGB(170, 215, 255))}, viewport)
text(card, 'ItemName', 'COMFY SOFA', UDim2.new(1, -12, 0, 20), UDim2.fromOffset(6, 106), WHITE, BIG, 2.5)

local priceTag = text(card, 'Price', '120 DH', UDim2.new(1, -40, 0, 22), UDim2.fromOffset(20, 128), WHITE, BIG, 2)
priceTag.BackgroundTransparency = 0
priceTag.BackgroundColor3 = GREEN
round(priceTag)
outline(priceTag, 2.5)
make('UIPadding', {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 2)}, priceTag)

local tag = make('TextLabel', {Name = 'Tag', Text = 'JAPANESE', Font = BIG, TextScaled = true, TextColor3 = WHITE, Position = UDim2.fromOffset(-6, -8), Size = UDim2.fromOffset(84, 22), Rotation = -8, BackgroundColor3 = RED, Visible = false, ZIndex = 6}, card)

round(tag)
outline(tag, 2.5)
make('UIPadding', {PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 2)}, tag)
make('UIStroke', {Thickness = 1.5, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, tag)

local empty = text(catalogue, 'Empty', 'NO JOBS YET! CLAIM A STREET AND READ THE JOB BOARDS!', UDim2.new(1, -100, 0, 70), UDim2.fromOffset(50, 220), ORANGE, BIG, 3)
empty.Visible = false

local jobs = window('Jobs', 'MY JOBS!', '\u{1F4CB}', PURPLE, UDim2.fromOffset(600, 450))
jobs.Parent = hud

local list = make('ScrollingFrame', {Name = 'List', Position = UDim2.fromOffset(18, 56), Size = UDim2.new(1, -36, 1, -70), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = INK, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 3}, jobs)

make('UIListLayout', {Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, list)
make('UIPadding', {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 10)}, list)

local job = make('Frame', {Name = 'Template', Size = UDim2.new(1, -24, 0, 96), Visible = false}, list)

glossy(job, NAVY, 20, 4, true)

local flag = make('Frame', {Name = 'Flag', Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(72, 72), BackgroundColor3 = WHITE, ZIndex = 3, Rotation = -6, ClipsDescendants = true}, job)

corner(flag, 16)
outline(flag, 4)

local half = make('Frame', {Name = 'Half', Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromScale(1, 0.5), BackgroundColor3 = RED, BorderSizePixel = 0, ZIndex = 3}, flag)

corner(half, 14)
text(flag, 'Icon', '\u{1F3E0}', UDim2.fromScale(0.7, 0.7), UDim2.fromScale(0.15, 0.12), WHITE, FONT, 0).ZIndex = 4

local jobTitle = text(job, 'JobTitle', 'JAPANESE TINY HOUSE', UDim2.new(1, -220, 0, 30), UDim2.fromOffset(96, 10), WHITE, BIG, 3)
jobTitle.TextXAlignment = Enum.TextXAlignment.Left

local status = text(job, 'Status', '2 / 7 THINGS DONE', UDim2.new(1, -220, 0, 20), UDim2.fromOffset(96, 42), WHITE, FONT, 2)
status.TextXAlignment = Enum.TextXAlignment.Left

local jobBar = make('Frame', {Name = 'Bar', Position = UDim2.fromOffset(96, 66), Size = UDim2.new(1, -220, 0, 16), BackgroundColor3 = Color3.fromRGB(45, 35, 100), ZIndex = 3}, job)

round(jobBar)
outline(jobBar, 3)

local jobFill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(0.4, 1), BackgroundColor3 = GREEN, ZIndex = 4}, jobBar)

round(jobFill)
make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(190, 190, 190))}, jobFill)

local go = make('TextButton', {Name = 'Go', Text = '', AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -14, 0.5, 0), Size = UDim2.fromOffset(100, 64), AutoButtonColor = false, Rotation = 3, ZIndex = 4}, job)

glossy(go, GREEN, 18, 4)
text(go, 'Label', 'GO!', UDim2.new(1, -16, 1, -20), UDim2.fromOffset(8, 10), WHITE, BIG, 3).ZIndex = 5

local jobsEmpty = text(jobs, 'Empty', 'NO JOBS YET! RIDE A CONVEYOR AND CLAIM A STREET!', UDim2.new(1, -100, 0, 70), UDim2.fromOffset(50, 200), PURPLE, BIG, 3)
jobsEmpty.Visible = false

print('HUD v2 built!')

local SGI = game:GetService('StarterGui')
local SSG = game:GetService('ServerStorage')

local CHECKER = 'rbxassetid://73588548499979'
local FONT = Enum.Font.FredokaOne

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = Color3.fromRGB(255, 248, 230)
local YELLOW = Color3.fromRGB(255, 214, 64)
local ORANGE = Color3.fromRGB(255, 150, 60)
local PINK = Color3.fromRGB(255, 120, 190)
local SKY = Color3.fromRGB(90, 190, 255)
local LIME = Color3.fromRGB(130, 220, 90)
local PURPLE = Color3.fromRGB(160, 110, 255)
local RED = Color3.fromRGB(255, 90, 90)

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

local function checker(Parent: GuiObject, Color: Color3, Radius: number)
	local image = make('ImageLabel', {
		Name = 'Checker',
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = CHECKER,
		ImageColor3 = Color,
		ImageTransparency = 0.55,
		ScaleType = Enum.ScaleType.Tile,
		TileSize = UDim2.fromOffset(48, 48),
		ZIndex = 0
	}, Parent)

	make('UICorner', {CornerRadius = UDim.new(0, Radius)}, image)
end

local function text(Parent: Instance, Name: string, Text: string, Size: UDim2, Position: UDim2, Color: Color3?): TextLabel
	local label = make('TextLabel', {
		Name = Name,
		Text = Text,
		Size = Size,
		Position = Position,
		BackgroundTransparency = 1,
		Font = FONT,
		TextScaled = true,
		TextColor3 = Color or WHITE
	}, Parent)

	make('UIStroke', {Thickness = 2.5, Color = INK}, label)

	return label
end

local function iconButton(Parent: Instance, Name: string, Icon: string, Label: string, Color: Color3, Size: UDim2, Order: number): TextButton
	local button = make('TextButton', {Name = Name, Text = '', Size = Size, BackgroundColor3 = Color, AutoButtonColor = false, LayoutOrder = Order}, Parent)

	style(button, 18, 3)
	text(button, 'Icon', Icon, UDim2.fromScale(1, 0.58), UDim2.fromScale(0, 0.04))
	text(button, 'Label', Label, UDim2.fromScale(0.9, 0.3), UDim2.fromScale(0.05, 0.64))

	return button
end

local old = SSG:FindFirstChild('OldMap') or make('Folder', {Name = 'OldMap'}, SSG)
local existing = SGI:FindFirstChild('HUD')

if existing then
	existing.Name = 'OldHUD'
	existing.Parent = old
end

local hud = make('ScreenGui', {Name = 'HUD', ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling}, SGI)

local top = make('Frame', {Name = 'Top', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 10), Size = UDim2.fromOffset(300, 66), BackgroundTransparency = 1}, hud)
local money = make('Frame', {Name = 'Money', Size = UDim2.fromScale(1, 1), BackgroundColor3 = YELLOW}, top)

style(money, 20, 4)
checker(money, ORANGE, 20)
local coin = make('Frame', {Name = 'Coin', Size = UDim2.fromOffset(46, 46), Position = UDim2.fromOffset(12, 10), BackgroundColor3 = Color3.fromRGB(255, 190, 40)}, money)

make('UICorner', {CornerRadius = UDim.new(1, 0)}, coin)
make('UIStroke', {Thickness = 3, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, coin)
text(coin, 'Symbol', 'D', UDim2.fromScale(0.7, 0.7), UDim2.fromScale(0.15, 0.15), YELLOW)
text(money, 'Amount', '0', UDim2.new(1, -86, 0, 44), UDim2.fromOffset(70, 11))

local menu = make('Frame', {Name = 'Menu', AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 18, 0.5, 0), Size = UDim2.fromOffset(112, 250), BackgroundTransparency = 1}, hud)

make('UIListLayout', {Padding = UDim.new(0, 16), SortOrder = Enum.SortOrder.LayoutOrder}, menu)
iconButton(menu, 'Build', '🔨', 'BUILD', ORANGE, UDim2.fromOffset(112, 112), 1)
iconButton(menu, 'Furnish', '🛋️', 'FURNISH', PINK, UDim2.fromOffset(112, 112), 2)

local bar = make('Frame', {Name = 'BuildBar', AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -14), Size = UDim2.fromOffset(780, 196), BackgroundColor3 = SKY, Visible = false}, hud)

style(bar, 24, 4)
checker(bar, WHITE, 24)
text(bar, 'Hint', 'HOLD AND DRAG TO BUILD WALLS!', UDim2.new(1, -30, 0, 26), UDim2.fromOffset(15, 8))

local materials = make('Frame', {Name = 'Materials', Position = UDim2.fromOffset(10, 40), Size = UDim2.new(1, -20, 0, 64), BackgroundTransparency = 1}, bar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, materials)

local template = make('TextButton', {Name = 'Template', Text = '', Size = UDim2.fromOffset(86, 62), BackgroundColor3 = CREAM, AutoButtonColor = false, Visible = false}, materials)

style(template, 14, 3)

local swatch = make('Frame', {Name = 'Swatch', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 5), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = WHITE}, template)

make('UICorner', {CornerRadius = UDim.new(1, 0)}, swatch)
make('UIStroke', {Thickness = 2, Color = INK}, swatch)
text(template, 'Label', 'BRICK', UDim2.new(1, -8, 0, 15), UDim2.fromOffset(4, 31))
text(template, 'Price', '12 EACH', UDim2.new(1, -16, 0, 12), UDim2.fromOffset(8, 47), YELLOW)

local tools = make('Frame', {Name = 'Tools', Position = UDim2.fromOffset(10, 112), Size = UDim2.new(1, -20, 0, 76), BackgroundTransparency = 1}, bar)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder}, tools)

local toolList = {
	{'Wall', '🧱', 'WALLS', ORANGE},
	{'Floor', '🟫', 'FLOORS', YELLOW},
	{'Door', '🚪', 'DOOR', PURPLE},
	{'Window', '🪟', 'WINDOW', SKY},
	{'Paint', '🎨', 'PAINT', PINK},
	{'Bulldoze', '💥', 'SMASH', RED}
}

for index, tool in toolList do
	iconButton(tools, tool[1], tool[2], tool[3], tool[4], UDim2.fromOffset(104, 74), index)
end

local catalogue = make('Frame', {Name = 'Catalogue', AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.52), Size = UDim2.fromOffset(640, 450), BackgroundColor3 = CREAM, Visible = false}, hud)

style(catalogue, 26, 5)

local header = make('Frame', {Name = 'Header', Size = UDim2.new(1, 0, 0, 70), BackgroundColor3 = PINK}, catalogue)

make('UICorner', {CornerRadius = UDim.new(0, 26)}, header)
checker(header, WHITE, 26)
text(header, 'Title', 'FURNITURE SHOP!', UDim2.new(1, -120, 0, 46), UDim2.fromOffset(20, 12))

local close = make('TextButton', {Name = 'Close', Text = 'X', Font = FONT, TextScaled = true, TextColor3 = WHITE, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -14, 0, 14), Size = UDim2.fromOffset(52, 52), BackgroundColor3 = RED, AutoButtonColor = false}, catalogue)

make('UICorner', {CornerRadius = UDim.new(1, 0)}, close)
make('UIStroke', {Thickness = 4, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, close)

local tabs = make('Frame', {Name = 'Tabs', Position = UDim2.fromOffset(14, 80), Size = UDim2.new(1, -28, 0, 40), BackgroundTransparency = 1}, catalogue)

make('UIListLayout', {FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, tabs)

local tab = make('TextButton', {Name = 'Template', Text = 'LIVING', Font = FONT, TextScaled = true, TextColor3 = WHITE, Size = UDim2.fromOffset(112, 38), BackgroundColor3 = SKY, AutoButtonColor = false, Visible = false}, tabs)

style(tab, 12, 3)
make('UIPadding', {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, tab)
make('UIStroke', {Thickness = 2, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual}, tab)

local items = make('ScrollingFrame', {Name = 'Items', Position = UDim2.fromOffset(14, 130), Size = UDim2.new(1, -28, 1, -144), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 8, ScrollBarImageColor3 = INK, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, catalogue)

make('UIGridLayout', {CellSize = UDim2.fromOffset(140, 150), CellPadding = UDim2.fromOffset(12, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, items)
make('UIPadding', {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6)}, items)

local card = make('TextButton', {Name = 'Template', Text = '', BackgroundColor3 = WHITE, AutoButtonColor = false, Visible = false}, items)

style(card, 16, 3)

local viewport = make('ViewportFrame', {Name = 'Viewport', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 6), Size = UDim2.new(1, -12, 0, 92), BackgroundColor3 = Color3.fromRGB(205, 235, 255), Ambient = Color3.fromRGB(200, 200, 200), LightColor = WHITE}, card)

make('UICorner', {CornerRadius = UDim.new(0, 12)}, viewport)
text(card, 'ItemName', 'COMFY SOFA', UDim2.new(1, -12, 0, 22), UDim2.fromOffset(6, 100))
text(card, 'Price', '120 DIRHAMS', UDim2.new(1, -20, 0, 18), UDim2.fromOffset(10, 124), LIME)

local notifications = make('Frame', {Name = 'Notifications', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 150), Size = UDim2.fromOffset(640, 200), BackgroundTransparency = 1}, hud)

make('UIListLayout', {Padding = UDim.new(0, 4), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, notifications)

local notif = text(notifications, 'Notif', 'WOOHOO!', UDim2.new(1, 0, 0, 40), UDim2.new(), WHITE)
notif.Visible = false

local banner = make('Frame', {Name = 'Banner', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 88), Size = UDim2.fromOffset(600, 54), BackgroundColor3 = LIME, Visible = false}, hud)

style(banner, 18, 4)
checker(banner, WHITE, 18)
text(banner, 'Label', 'HOP ON A CONVEYOR AND CLAIM A STREET!', UDim2.new(1, -24, 1, -14), UDim2.fromOffset(12, 7))

print('HUD built!')

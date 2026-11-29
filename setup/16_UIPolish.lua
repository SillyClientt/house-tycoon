local RPS = game:GetService('ReplicatedStorage')
local SGI = game:GetService('StarterGui')

local CHECKER = 'rbxassetid://73588548499979'
local FONT = Enum.Font.FredokaOne
local BIG = Enum.Font.LuckiestGuy

local INK = Color3.fromRGB(40, 30, 60)
local WHITE = Color3.fromRGB(255, 255, 255)
local SKY = Color3.fromRGB(60, 170, 255)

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

local function outline(Object: GuiObject, Thickness: number)
	make('UIStroke', {Thickness = Thickness, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round}, Object)
end

local function darker(Color: Color3, Amount: number): Color3
	local h, s, v = Color:ToHSV()

	return Color3.fromHSV(h, math.min(s * 1.1, 1), v * Amount)
end

local function glossy(Object: GuiObject, Color: Color3, Radius: number, Thickness: number)
	Object.BackgroundColor3 = Color
	Object.BorderSizePixel = 0
	corner(Object, Radius)
	outline(Object, Thickness)
	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(WHITE, Color3.fromRGB(215, 215, 215))}, Object)

	local lip = make('Frame', {Name = 'Lip', AnchorPoint = Vector2.new(0, 1), Position = UDim2.fromScale(0, 1), Size = UDim2.new(1, 0, 0, math.max(Radius, 8)), BackgroundColor3 = darker(Color, 0.72), BorderSizePixel = 0, ZIndex = 1}, Object)

	corner(lip, Radius)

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
local removed = 0

for _, object in SGI:GetDescendants() do
	if object:IsA('ImageLabel') and (object.Name == 'Checker' or object.Image == CHECKER) then
		object:Destroy()
		removed += 1
	end
end

local bar = hud.BuildBar
local old = bar:FindFirstChild('Mirror')

if old then
	old:Destroy()
end

local mirror = make('TextButton', {Name = 'Mirror', Text = '', AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 0, -8), Size = UDim2.fromOffset(150, 42), AutoButtonColor = false}, bar)

glossy(mirror, SKY, 14, 3)
text(mirror, 'Label', 'MIRROR: OFF', UDim2.new(1, -16, 1, -14), UDim2.fromOffset(8, 7), WHITE, BIG, 2.5).ZIndex = 4

print('UI polish done! checkers removed:', removed)

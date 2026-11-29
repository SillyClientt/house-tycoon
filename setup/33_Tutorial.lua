local SG = game:GetService('StarterGui')
local RPS = game:GetService('ReplicatedStorage')

local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local ICONS = require(RPS.Modules.Configs.IconConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local SCREEN = Vector2.new(1100, 662)
local FONT = Enum.Font.LuckiestGuy

local old = SG:FindFirstChild('Tutorial')

if old then
	old.Parent = game:GetService('ServerStorage')
	old.Name = 'TutorialOld'
end

local gui = Instance.new('ScreenGui')
gui.Name = 'Tutorial'
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ScreenInsets = Enum.ScreenInsets.None
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.DisplayOrder = 50
gui.Parent = SG

local function box(Parent: Instance, Name: string, Ref: Vector2, ParentRef: Vector2, Position: Vector2, Class: string?): GuiObject
	local object = Instance.new(Class or 'Frame') :: GuiObject
	object.Name = Name
	object.BackgroundTransparency = 1
	object.Size = UDim2.fromScale(Ref.X / ParentRef.X, Ref.Y / ParentRef.Y)
	object.Position = UDim2.fromScale(Position.X / ParentRef.X, Position.Y / ParentRef.Y)
	object:SetAttribute('RefSize', Ref)
	object.Parent = Parent

	return object
end

local function text(Parent: Instance, Name: string, Ref: Vector2, ParentRef: Vector2, Position: Vector2, Value: string, Max: number, Align: Enum.TextXAlignment?, Color: Color3?): TextLabel
	local label = box(Parent, Name, Ref, ParentRef, Position, 'TextLabel') :: TextLabel
	label.Font = FONT
	label.Text = Value
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = Color or Color3.new(1, 1, 1)
	label.TextXAlignment = Align or Enum.TextXAlignment.Left
	label.ZIndex = 5

	local limit = Instance.new('UITextSizeConstraint')
	limit.MaxTextSize = Max
	limit.Parent = label

	local stroke = Instance.new('UIStroke')
	stroke.Thickness = 2
	stroke.Color = THEME.Ink
	stroke.Parent = label

	return label
end

local function ratio(Object: GuiObject, Ref: Vector2)
	local shape = Instance.new('UIAspectRatioConstraint')
	shape.AspectRatio = Ref.X / Ref.Y
	shape.Parent = Object
end

local function button(Parent: Instance, Name: string, Ref: Vector2, ParentRef: Vector2, Position: Vector2, Value: string, Color: Color3): TextButton
	local new = box(Parent, Name, Ref, ParentRef, Position, 'TextButton') :: TextButton
	new.Text = ''
	new.AutoButtonColor = false
	new.ZIndex = 6
	INT_UTILS.Skin(new, Color, 16, 8)
	text(new, 'Label', Ref - Vector2.new(16, 14), Ref, Vector2.new(8, 4), Value, 22, Enum.TextXAlignment.Center).ZIndex = 8

	return new
end

local CARD = Vector2.new(560, 122)
local card = box(gui, 'Card', CARD, SCREEN, Vector2.zero)
card.AnchorPoint = Vector2.new(0.5, 0)
card.Position = UDim2.fromScale(0.5, 0.1)
card.ZIndex = 3
card.Visible = false
ratio(card, CARD)
INT_UTILS.Skin(card, THEME.Colors.Violet, 22, 12)

local icon = box(card, 'Icon', Vector2.new(96, 96), CARD, Vector2.new(12, 10), 'ImageLabel') :: ImageLabel
icon.Image = ICONS.House
icon.ScaleType = Enum.ScaleType.Fit
icon.ZIndex = 6

text(card, 'Step', Vector2.new(300, 22), CARD, Vector2.new(120, 8), 'STEP 1 OF 9', 18, nil, THEME.Colors.Sun)
text(card, 'Title', Vector2.new(424, 34), CARD, Vector2.new(120, 30), 'GET YOUR OWN STREET!', 32)
text(card, 'Body', Vector2.new(424, 50), CARD, Vector2.new(120, 64), 'FOLLOW THE ARROW AND STAND ON THE GLOWING PAD.', 20)

local skip = button(card, 'Skip', Vector2.new(92, 36), CARD, Vector2.new(CARD.X - 82, -22), 'SKIP', THEME.Colors.Cherry)
skip.Visible = false

local focus = box(gui, 'Focus', Vector2.new(100, 100), SCREEN, Vector2.zero)
focus.ZIndex = 20
focus.Visible = false

local corner = Instance.new('UICorner')
corner.CornerRadius = UDim.new(0, 18)
corner.Parent = focus

local glow = Instance.new('UIStroke')
glow.Thickness = 6
glow.Color = THEME.Colors.Sun
glow.Parent = focus

local finger = box(gui, 'Finger', Vector2.new(56, 56), SCREEN, Vector2.zero, 'ImageLabel') :: ImageLabel
finger.AnchorPoint = Vector2.new(0.5, 1)
finger.Image = ICONS.Hand
finger.Rotation = 180
finger.ScaleType = Enum.ScaleType.Fit
finger.ZIndex = 21
finger.Visible = false
ratio(finger, Vector2.new(56, 56))

local TOUR = Vector2.new(440, 230)
local tour = box(gui, 'Tour', TOUR, SCREEN, Vector2.zero)
tour.AnchorPoint = Vector2.new(0.5, 0.5)
tour.Position = UDim2.fromScale(0.5, 0.5)
tour.ZIndex = 10
tour.Visible = false
ratio(tour, TOUR)
INT_UTILS.Skin(tour, THEME.Colors.Sky, 26, 14)

local tourIcon = box(tour, 'Icon', Vector2.new(90, 90), TOUR, Vector2.new(20, 22), 'ImageLabel') :: ImageLabel
tourIcon.ScaleType = Enum.ScaleType.Fit
tourIcon.ZIndex = 12

text(tour, 'Title', Vector2.new(300, 44), TOUR, Vector2.new(124, 26), 'NEW BUTTON!', 36).ZIndex = 12
text(tour, 'Body', Vector2.new(300, 70), TOUR, Vector2.new(124, 74), '', 22).ZIndex = 12
button(tour, 'Next', Vector2.new(160, 52), TOUR, Vector2.new(TOUR.X / 2 - 80, 160), 'NEXT', THEME.Colors.Leaf).ZIndex = 12

local SG = game:GetService('StarterGui')

local SCREEN = Vector2.new(1100, 662)
local INK = Color3.fromRGB(42, 30, 63)
local hud = SG.HUD

local EVENT = Vector2.new(221, 65)
local GIFT = Vector2.new(122, 52)
local GAP = 10
local BAR = Vector2.new(EVENT.X + GIFT.X + GAP + 4, EVENT.Y)

local bar = hud:FindFirstChild('TopBar') or Instance.new('Frame')
bar.Name = 'TopBar'
bar.BackgroundTransparency = 1
bar.AnchorPoint = Vector2.new(0.5, 0)
bar.Position = UDim2.fromScale(0.5, -52 / SCREEN.Y)
bar.Size = UDim2.fromScale(BAR.X / SCREEN.X, BAR.Y / SCREEN.Y)
bar:SetAttribute('RefSize', BAR)
bar.Parent = hud

local shape = bar:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
shape.AspectRatio = BAR.X / BAR.Y
shape.Parent = bar

local layout = bar:FindFirstChildOfClass('UIListLayout') or Instance.new('UIListLayout')
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Padding = UDim.new(GAP / BAR.X, 0)
layout.Parent = bar

local function fit(Object, Size, Order)
	Object.Parent = bar
	Object.AnchorPoint = Vector2.zero
	Object.Position = UDim2.new()
	Object.LayoutOrder = Order
	Object.Size = UDim2.fromScale(Size.X / BAR.X, Size.Y / BAR.Y)
	Object:SetAttribute('RefSize', Size)
end

local pill = hud:FindFirstChild('EventPill') or bar.EventPill
local gift = hud:FindFirstChild('Gift') or bar.Gift

fit(pill, EVENT, 1)
fit(gift, GIFT, 2)
pill.Visible = false

local INFO = Vector2.new(300, 124)
local info = pill.Info
info.AnchorPoint = Vector2.new(0.5, 0)
info.Position = UDim2.fromScale(0.5, 1.12)
info.Size = UDim2.fromScale(INFO.X / EVENT.X, INFO.Y / EVENT.Y)
info.Active = true
info:SetAttribute('RefSize', INFO)
info:FindFirstChild('Text'):FindFirstChildOfClass('UITextSizeConstraint').MaxTextSize = 18

local close = info:FindFirstChild('Close') or Instance.new('TextButton')
close.Name = 'Close'
close.AnchorPoint = Vector2.new(0.5, 0.5)
close.Position = UDim2.fromScale(1, 0)
close.Size = UDim2.fromScale(30 / INFO.X, 30 / INFO.Y)
close.BackgroundColor3 = Color3.fromRGB(226, 72, 82)
close.Font = Enum.Font.LuckiestGuy
close.Text = 'X'
close.TextColor3 = Color3.new(1, 1, 1)
close.TextScaled = true
close.AutoButtonColor = true
close.ZIndex = info.ZIndex + 5
close:SetAttribute('RefSize', Vector2.new(30, 30))
close.Parent = info

local round = close:FindFirstChildOfClass('UICorner') or Instance.new('UICorner')
round.CornerRadius = UDim.new(0.5, 0)
round.Parent = close

local square = close:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
square.AspectRatio = 1
square.Parent = close

local edge = close:FindFirstChildOfClass('UIStroke') or Instance.new('UIStroke')
edge.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
edge.Color = INK
edge.Thickness = 2.5
edge.Parent = close

local inner = close:FindFirstChildOfClass('UIPadding') or Instance.new('UIPadding')
inner.PaddingTop = UDim.new(0.2, 0)
inner.PaddingBottom = UDim.new(0.2, 0)
inner.Parent = close

hud.Banner.Position = UDim2.fromScale(hud.Banner.Position.X.Scale, 10 / SCREEN.Y)

print('TOPPILLS', pill.Parent.Name, gift.Parent.Name)

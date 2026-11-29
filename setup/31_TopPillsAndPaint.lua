local SG = game:GetService('StarterGui')

local hud = SG.HUD

local pills = SG:FindFirstChild('TopPills') or Instance.new('ScreenGui')
pills.Name = 'TopPills'
pills.ResetOnSpawn = false
pills.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
pills.ScreenInsets = Enum.ScreenInsets.TopbarSafeInsets
pills.DisplayOrder = hud.DisplayOrder
pills.Parent = SG

local bar = hud:FindFirstChild('TopBar') or pills:FindFirstChild('TopBar')
bar.AnchorPoint = Vector2.new(0.5, 0.5)
bar.Position = UDim2.fromScale(0.5, 0.5)
bar.Size = UDim2.fromScale(1, 0.86)
bar.Parent = pills

local shape = bar:FindFirstChildOfClass('UIAspectRatioConstraint')
shape.DominantAxis = Enum.DominantAxis.Height

local filters = hud.Catalogue.Filters
local sort = filters.Sort

if not filters:FindFirstChild('Paint') then
	local paint = sort:Clone()
	paint.Name = 'Paint'
	paint.AnchorPoint = sort.AnchorPoint
	paint.Position = UDim2.new(sort.Position.X.Scale - sort.Size.X.Scale - 0.012, 0, sort.Position.Y.Scale, 0)
	paint.LayoutOrder = sort.LayoutOrder - 1;
	(paint:FindFirstChild('Label') :: TextLabel).Text = 'COLOUR IT!'
	paint.Parent = filters
end

local ICONS = require(game:GetService('ReplicatedStorage').Modules.Configs.IconConfigs)
local gift = bar.Gift
local pill = bar.EventPill
local GAP = 10

if not bar:FindFirstChild('Group') then
	local group = gift:Clone()
	group.Name = 'Group'
	group.LayoutOrder = 3;
	(group:FindFirstChild('Timer') :: TextLabel).Text = '+10% CASH'

	for _, label in group:GetDescendants() do
		if label:IsA('TextLabel') and label.Name ~= 'Timer' then
			label.Text = 'JOIN GROUP'
		end
	end

	local icon = group:FindFirstChild('Icon')

	if icon and icon:IsA('ImageLabel') then
		icon.Image = ICONS.Star
	end

	for _, art in (icon or group):GetDescendants() do
		if art:IsA('ImageLabel') then
			art.Image = ICONS.Star
		end
	end

	group.Parent = bar
end

local giftSize = gift:GetAttribute('RefSize') :: Vector2
local pillSize = pill:GetAttribute('RefSize') :: Vector2
local width = pillSize.X + giftSize.X * 2 + GAP * 3
local height = pillSize.Y

bar:SetAttribute('RefSize', Vector2.new(width, height))
shape.AspectRatio = width / height
bar:FindFirstChildOfClass('UIListLayout').Padding = UDim.new(GAP / width, 0)

for _, child in {pill, gift, bar.Group} do
	local size = child:GetAttribute('RefSize') or giftSize
	child.Size = UDim2.fromScale(size.X / width, size.Y / height)
	child:SetAttribute('RefSize', size)
end

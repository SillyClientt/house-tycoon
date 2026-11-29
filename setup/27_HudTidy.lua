local SG = game:GetService('StarterGui')
local RPS = game:GetService('ReplicatedStorage')

local ICONS = require(RPS.Modules.Configs.IconConfigs)

local SCREEN = Vector2.new(1100, 662)
local hud = SG.HUD

local function place(Object, Anchor, X, Y)
	Object.AnchorPoint = Anchor
	Object.Position = UDim2.fromScale(X / SCREEN.X, Y / SCREEN.Y)
end

local function resize(Object, Width, Height)
	Object.Size = UDim2.fromScale(Width / SCREEN.X, Height / SCREEN.Y)
	Object:SetAttribute('RefSize', Vector2.new(Width, Height))

	local shape = Object:FindFirstChildOfClass('UIAspectRatioConstraint') or Instance.new('UIAspectRatioConstraint')
	shape.AspectRatio = Width / Height
	shape.Parent = Object
end

local function restack(Holder, Width, Height, Gap, Horizontal)
	local layout = Holder:FindFirstChildOfClass('UIListLayout')
	local along = if Horizontal then Width else Height

	layout.FillDirection = if Horizontal then Enum.FillDirection.Horizontal else Enum.FillDirection.Vertical
	layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
	layout.VerticalAlignment = Enum.VerticalAlignment.Center
	layout.Padding = UDim.new(Gap / along, 0)

	for _, child in Holder:GetChildren() do
		local size = child:IsA('GuiObject') and child:GetAttribute('RefSize')

		if size then
			child.Size = UDim2.fromScale(size.X / Width, size.Y / Height)
		end
	end
end

place(hud.EventPill, Vector2.new(1, 0), 610, 23)
place(hud.Gift, Vector2.new(0, 0), 618, 12)
place(hud.Banner, Vector2.new(0.5, 0), 614, 92)
place(hud.StaffMoney, Vector2.new(1, 0), 1084, 12)

local side = hud.SideBar
local sideHeight = 330
local buttons, used = 0, 0

for _, child in side:GetChildren() do
	if child:IsA('GuiObject') and child.Visible then
		buttons += 1
		used += child:GetAttribute('RefSize').Y
	end
end

resize(side, 170, sideHeight)
place(side, Vector2.new(1, 0), 1084, (SCREEN.Y - sideHeight) / 2)
restack(side, 170, sideHeight, (sideHeight - used) / math.max(buttons - 1, 1), false)

local panel = SG.HouseTools.Panel
local panelWidth = 704

resize(panel, panelWidth, 52)
place(panel, Vector2.new(0.5, 1), 640, 652)
restack(panel, panelWidth, 52, 8, true)

local old = SG:FindFirstChild('Gifts')

if old then
	old.Parent = game.ServerStorage.Broken
end

local gifts = SG.Daily:Clone()
gifts.Name = 'Gifts'

local window = gifts.Window
local body = window.Body

window.Header.Title.Text = 'FREE GIFTS'

for _, child in window.Header:GetChildren() do
	if child:IsA('ImageLabel') then
		child.Image = ICONS.Gift
	end
end

body.Days.Name = 'Tiles'
body.Tiles.Day.Name = 'Tile'
body.Tiles:FindFirstChildOfClass('UIListLayout').HorizontalAlignment = Enum.HorizontalAlignment.Center
body.QuestsTitle.Name = 'NextTitle'
body.NextTitle.Text = 'NEXT GIFT'
body.Quests.Name = 'Next'
body.Next.Quest.Name = 'Row'
body.Next.Row.Visible = true
body.Next.Row.Art.Image = ICONS.Gift
gifts.Parent = SG

local windowHeight = 398
local bodyHeight = 298
local nextBox = body.Next

local function fitY(Object, Y, Height, Holder)
	Object.Position = UDim2.new(Object.Position.X.Scale, 0, Y / Holder, 0)
	Object.Size = UDim2.new(Object.Size.X.Scale, 0, Height / Holder, 0)
end

window.Size = UDim2.new(window.Size.X.Scale, 0, windowHeight / SCREEN.Y, 0)
window:SetAttribute('RefSize', Vector2.new(780, windowHeight))
window:FindFirstChildOfClass('UIAspectRatioConstraint').AspectRatio = 780 / windowHeight
window.Pattern.Size = UDim2.new(window.Pattern.Size.X.Scale, 0, 358 / windowHeight, 0)
window.Pattern:SetAttribute('RefSize', Vector2.new(740, 358))
fitY(window.Header, 6, 72, windowHeight)
fitY(window.Close, 10, 54, windowHeight)
fitY(body, 88, bodyHeight, windowHeight)
body:SetAttribute('RefSize', Vector2.new(748, bodyHeight))
fitY(body.Intro, 0, 26, bodyHeight)
fitY(body.Tiles, 32, 124, bodyHeight)
fitY(body.NextTitle, 168, 30, bodyHeight)
fitY(nextBox, 204, 92, bodyHeight)
nextBox:SetAttribute('RefSize', Vector2.new(748, 92))
nextBox.Row.Size = UDim2.new(nextBox.Row.Size.X.Scale, 0, 86 / 92, 0)
nextBox:FindFirstChildOfClass('UIListLayout').Padding = UDim.new(6 / 92, 0)
body.Intro.Text = 'STAY AND PLAY TO OPEN GIFTS! NEW GIFTS EVERY DAY'
nextBox.Row.Title.Text = 'PLAYED TODAY: 0 MIN'

hud.EventPill.Info.AnchorPoint = Vector2.new(0.5, 0)
hud.EventPill.Info.Position = UDim2.fromScale(0.5, 1.15)

print('HUDTIDY', buttons, used, #body.Tiles:GetChildren())

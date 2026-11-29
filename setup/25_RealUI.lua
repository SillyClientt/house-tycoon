local RPS = game:GetService('ReplicatedStorage')
local SG = game:GetService('StarterGui')
local bake = game.ServerStorage.UIBake

local INT = require(RPS.Modules.Utils.InterfaceUtils)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local SET = require(RPS.Modules.Configs.SettingsConfigs)

local function nth(Parent, ClassName, Index)
	local count = 0

	for _, child in Parent:GetChildren() do
		if child.ClassName == ClassName and child.Name == ClassName then
			count += 1

			if count == Index then
				return child
			end
		end
	end

	return nil
end

local function rename(Parent, ClassName, Index, Name)
	local found = nth(Parent, ClassName, Index)

	if found then
		found.Name = Name
	end

	return found
end

local function make(ClassName, Props, Parent)
	local object = Instance.new(ClassName)

	for key, value in Props do
		object[key] = value
	end

	object.Parent = Parent

	return object
end

local function labelChildren(Root)
	for _, object in Root:GetDescendants() do
		if object:IsA('GuiButton') then
			local label = nth(object, 'TextLabel', 1)

			if label and not nth(object, 'TextLabel', 2) then
				label.Name = 'Label'
			end
		end
	end
end

local function tidy(Root)
	for _, object in Root:GetDescendants() do
		if object:IsA('UIScale') and object.Name == 'UIScale' then
			object.Scale = 1
		end

		object:SetAttribute('Fit', nil)
	end
end

local function bar(Parent, Size, Position, Color)
	local back = make('Frame', {Name = 'Bar', Size = Size, Position = Position, BackgroundColor3 = Color3.fromRGB(220, 214, 235), ZIndex = 4}, Parent)
	make('UICorner', {CornerRadius = UDim.new(1, 0)}, back)
	make('UIStroke', {Thickness = 2, Color = THEME.Ink}, back)

	local fill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(0.5, 1), BackgroundColor3 = Color, ZIndex = 5}, back)
	make('UICorner', {CornerRadius = UDim.new(1, 0)}, fill)

	return back
end

local function badge(Parent, Color, Size, Position)
	local frame = make('Frame', {Name = 'Badge', Size = UDim2.fromOffset(Size, Size), Position = Position, Rotation = -6, ZIndex = 4}, Parent)
	INT.Skin(frame, Color, Size // 3, 10)

	local text = INT.Label(frame, '1', UDim2.new(1, -10, 1, -16), UDim2.fromOffset(5, 5), Size // 2, nil, true)
	text.Name = 'Number'
	text.ZIndex = 7

	return frame
end

local function window(Gui)
	local frame = Gui.Window
	frame.Visible = false
	frame.Position = UDim2.fromScale(0.5, 0.52)
	rename(frame.Header, 'TextLabel', 1, 'Title')
	Gui.ResetOnSpawn = false
	Gui.ScreenScale.Scale = 1
	tidy(Gui)

	return frame, frame.Body
end

for _, name in {'Settings', 'Career', 'Store', 'Daily', 'Streets', 'HouseTools', 'Pointer'} do
	local old = SG:FindFirstChild(name)

	if old then
		old:Destroy()
	end
end

do
	local gui = bake.Settings
	local _, body = window(gui)
	local list = rename(body, 'ScrollingFrame', 1, 'List')

	rename(list, 'TextLabel', 1, 'SoundTitle')
	rename(list, 'TextLabel', 1, 'WorldTitle')

	local ids = {['MASTER VOLUME'] = 'Master'}

	for _, config in SET.Groups do
		ids[config.Name] = config.Id
	end

	for _, config in SET.Toggles do
		ids[config.Name] = config.Id
	end

	for _, row in list:GetChildren() do
		if ids[row.Name] then
			row.Name = ids[row.Name]
			rename(row, 'TextLabel', 1, 'Title')
			rename(row, 'TextLabel', 1, 'Amount')
		end
	end

	labelChildren(gui)
	gui.Parent = SG
end

do
	local gui = bake.Career
	local _, body = window(gui)
	local list = body.List
	local detail = body.Detail

	rename(body, 'TextLabel', 1, 'Intro')

	for _, row in list:GetChildren() do
		if row:IsA('TextButton') and row.Name ~= 'Hut' then
			row:Destroy()
		end
	end

	local track = list.Hut
	track.Name = 'Track'
	track.Visible = false

	local trackBadge = rename(track, 'Frame', 1, 'Badge')
	rename(trackBadge, 'TextLabel', 1, 'Number')
	rename(track, 'TextLabel', 1, 'Title')
	rename(track, 'TextLabel', 1, 'Stats')

	local trackBar = rename(track, 'Frame', 1, 'Bar')
	rename(trackBar, 'Frame', 1, 'Fill')

	local view = rename(track, 'Frame', 1, 'View')
	rename(view, 'TextLabel', 1, 'Label')

	detail.Visible = false

	local header = detail.Header
	INT.Skin(header, THEME.Colors.Violet, 18, 10)
	badge(header, THEME.Colors.Night, 64, UDim2.fromOffset(10, 6))

	local title = INT.Label(header, 'HUT MAKER', UDim2.new(1, -96, 0, 30), UDim2.fromOffset(86, 6), 28, nil, true)
	title.Name = 'Title'
	title.TextXAlignment = Enum.TextXAlignment.Left

	local sub = INT.Label(header, 'LEVEL UP BY FINISHING: HUT HOUSES', UDim2.new(1, -96, 0, 18), UDim2.fromOffset(86, 36), 16, nil)
	sub.Name = 'Sub'
	sub.TextXAlignment = Enum.TextXAlignment.Left

	bar(header, UDim2.new(1, -230, 0, 14), UDim2.fromOffset(86, 60), THEME.Colors.Sun)

	local xp = INT.Label(header, '0 / 2 XP', UDim2.fromOffset(120, 18), UDim2.new(1, -134, 0, 56), 16, nil, true)
	xp.Name = 'XP'

	local max = INT.Label(header, 'MAX LEVEL! YOU ARE A LEGEND!', UDim2.new(1, -96, 0, 18), UDim2.fromOffset(86, 56), 16, nil, true)
	max.Name = 'Max'
	max.TextXAlignment = Enum.TextXAlignment.Left
	max.Visible = false

	local road = detail.Road
	local level = make('Frame', {Name = 'Level', Size = UDim2.new(1, -14, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Visible = false}, road)
	INT.Skin(level, THEME.Cream, 16, 6)

	local content = make('Frame', {Name = 'Content', Size = UDim2.fromScale(1, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = level.ZIndex + 1}, level)
	make('UIPadding', {PaddingTop = UDim.new(0, 10), PaddingBottom = UDim.new(0, 16), PaddingLeft = UDim.new(0, 96), PaddingRight = UDim.new(0, 12)}, content)
	make('UIListLayout', {Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder}, content)
	make('UISizeConstraint', {MinSize = Vector2.new(0, 84)}, content)

	badge(level, THEME.Colors.Leaf, 58, UDim2.fromOffset(16, 12))

	local levelTitle = INT.Label(content, 'LEVEL 1', UDim2.new(1, 0, 0, 24), UDim2.new(), 22, THEME.Ink, true)
	levelTitle.Name = 'Title'
	levelTitle.LayoutOrder = 1
	levelTitle.TextXAlignment = Enum.TextXAlignment.Left

	local line = INT.Label(content, 'REWARD', UDim2.new(1, 0, 0, 20), UDim2.new(), 17, THEME.Ink)
	line.Name = 'Line'
	line.LayoutOrder = 2
	line.TextXAlignment = Enum.TextXAlignment.Left
	line.Visible = false

	local star = INT.Icon(level, 'Star', UDim2.fromOffset(34, 34), UDim2.fromOffset(52, 46), 14)
	star.Name = 'Star'
	star.ZIndex = 9
	star.Visible = false

	labelChildren(gui)
	gui.Parent = SG
end

do
	local gui = bake.Store
	local _, body = window(gui)
	local tabs = rename(body, 'Frame', 1, 'Tabs')
	local grid = rename(body, 'ScrollingFrame', 1, 'Grid')

	for _, child in grid:GetChildren() do
		if child:IsA('GuiObject') then
			child:Destroy()
		end
	end

	local card = make('Frame', {Name = 'Card', Visible = false}, grid)
	INT.Skin(card, THEME.Cream, 20, 10)

	local banner = make('Frame', {Name = 'Banner', Size = UDim2.new(1, -16, 0, 96), Position = UDim2.fromOffset(8, 8), ZIndex = 3}, card)
	INT.Skin(banner, THEME.Colors.Violet, 16, 12)

	local icon = INT.Icon(banner, 'Coin', UDim2.fromOffset(88, 88), UDim2.new(0.5, -44, 0, 2), 0)
	icon.ZIndex = 7

	INT.Label(card, 'NAME', UDim2.new(1, -16, 0, 28), UDim2.fromOffset(8, 110), 24, THEME.Ink, true).Name = 'Title'
	INT.Label(card, 'TEXT', UDim2.new(1, -20, 0, 40), UDim2.fromOffset(10, 138), 15, THEME.Colors.Plum).Name = 'Text'

	local buy = make('TextButton', {Name = 'Buy', Text = '', AutoButtonColor = false, AnchorPoint = Vector2.new(0.5, 1), Size = UDim2.new(1, -30, 0, 44), Position = UDim2.new(0.5, 0, 1, -12), ZIndex = 4}, card)
	INT.Skin(buy, THEME.Colors.Leaf, 14, 9)
	INT.Label(buy, 'BUY', UDim2.new(1, -12, 1, -14), UDim2.fromOffset(6, 5), 24, nil, true).Name = 'Label'

	labelChildren(gui)
	gui.Parent = SG
end

do
	local gui = bake.Daily
	local _, body = window(gui)

	rename(body, 'TextLabel', 1, 'Intro')
	rename(body, 'TextLabel', 1, 'QuestsTitle')

	local days = rename(body, 'Frame', 1, 'Days')
	local quests = rename(body, 'Frame', 1, 'Quests')

	for _, child in days:GetChildren() do
		if child:IsA('GuiObject') and child.Name ~= 'Day1' then
			child:Destroy()
		end
	end

	local day = days.Day1
	day.Name = 'Day'
	day.Visible = false
	rename(day, 'TextLabel', 1, 'Title')
	rename(day, 'TextLabel', 1, 'Amount')

	for _, child in quests:GetChildren() do
		if child:IsA('GuiObject') and child.Name ~= 'Quest1' then
			child:Destroy()
		end
	end

	local quest = quests:FindFirstChild('Quest1')

	if quest then
		rename(quest, 'TextLabel', 1, 'Title')

		local questBar = rename(quest, 'Frame', 1, 'Bar')
		rename(questBar, 'Frame', 1, 'Fill')
		rename(questBar, 'TextLabel', 1, 'Amount')

		local claim = rename(quest, 'TextButton', 1, 'Claim')
		rename(claim, 'TextLabel', 1, 'Label')
	else
		quest = make('Frame', {Size = UDim2.new(1, -12, 0, 86)}, quests)
		INT.Skin(quest, THEME.Cream, 18, 8)
		INT.Icon(quest, 'Clipboard', UDim2.fromOffset(62, 62), UDim2.fromOffset(10, 10), -6)

		local title = INT.Label(quest, 'QUEST', UDim2.new(1, -260, 0, 30), UDim2.fromOffset(84, 10), 24, THEME.Ink, true)
		title.Name = 'Title'
		title.TextXAlignment = Enum.TextXAlignment.Left

		local questBar = bar(quest, UDim2.new(1, -260, 0, 18), UDim2.fromOffset(84, 50), THEME.Colors.Sky)
		local amount = INT.Label(questBar, '0 / 1', UDim2.fromScale(1, 1.2), UDim2.fromScale(0, -0.1), 14, nil, true)
		amount.Name = 'Amount'
		amount.ZIndex = 6

		local claim = make('TextButton', {Name = 'Claim', Text = '', AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(150, 52), Position = UDim2.new(1, -14, 0.5, -3), ZIndex = 4}, quest)
		INT.Skin(claim, THEME.Colors.Sky, 16, 10)
		INT.Label(claim, 'CLAIM', UDim2.new(1, -12, 1, -16), UDim2.fromOffset(6, 5), 24, nil, true).Name = 'Label'
	end

	quest.Name = 'Quest'
	quest.Visible = false

	labelChildren(gui)
	gui.Parent = SG
end

do
	local gui = bake.Streets
	local _, body = window(gui)
	local list = rename(body, 'ScrollingFrame', 1, 'List')

	rename(body, 'TextLabel', 1, 'Intro')

	for _, child in list:GetChildren() do
		if child:IsA('GuiObject') then
			child:Destroy()
		end
	end

	local row = make('Frame', {Name = 'Row', Size = UDim2.new(1, -12, 0, 78), Visible = false}, list)
	INT.Skin(row, THEME.Cream, 18, 8)

	local avatar = make('ImageLabel', {Name = 'Avatar', Size = UDim2.fromOffset(58, 58), Position = UDim2.fromOffset(10, 8), BackgroundColor3 = THEME.Colors.Sky, ZIndex = 4}, row)
	make('UICorner', {CornerRadius = UDim.new(0, 14)}, avatar)
	make('UIStroke', {Thickness = 3, Color = THEME.Ink}, avatar)

	local owner = INT.Label(row, 'PLAYER', UDim2.new(1, -260, 0, 30), UDim2.fromOffset(80, 8), 26, THEME.Ink, true)
	owner.Name = 'Owner'
	owner.TextXAlignment = Enum.TextXAlignment.Left

	local info = INT.Label(row, '0 HOUSES BUILT', UDim2.new(1, -260, 0, 24), UDim2.fromOffset(80, 42), 18, THEME.Colors.Plum)
	info.Name = 'Info'
	info.TextXAlignment = Enum.TextXAlignment.Left

	local go = make('TextButton', {Name = 'Go', Text = '', AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Size = UDim2.fromOffset(150, 52), Position = UDim2.new(1, -14, 0.5, -3), ZIndex = 4}, row)
	INT.Skin(go, THEME.Colors.Berry, 16, 10)
	INT.Label(go, 'VISIT', UDim2.new(1, -12, 1, -16), UDim2.fromOffset(6, 5), 24, nil, true).Name = 'Label'

	local empty = INT.Label(list, 'NOBODY HAS A STREET YET!', UDim2.new(1, -12, 0, 80), UDim2.new(), 30, THEME.Colors.Plum, true)
	empty.Name = 'Empty'
	empty.Visible = false

	labelChildren(gui)
	gui.Parent = SG
end

do
	local gui = bake.HouseTools
	gui.ResetOnSpawn = false
	gui.ScreenScale.Scale = 1
	gui.Panel.Visible = false
	gui.Panel.Position = UDim2.new(1, -14, 1, -14)
	gui.Panel.Legend.Visible = false
	tidy(gui)
	gui.Parent = SG
end

do
	local gui = bake.Pointer
	local reticle = gui.Reticle
	reticle.Visible = false
	rename(reticle, 'Frame', 1, 'Dot')
	rename(reticle, 'Frame', 1, 'Ring')
	make('UIScale', {Name = 'ScreenScale'}, gui)
	gui.ResetOnSpawn = false
	gui.Parent = SG
end

do
	local hud = SG.HUD
	local baked = bake.HUD

	for _, name in {'SideBar', 'EventPill', 'PadHint', 'BuildBar', 'Catalogue', 'Controls'} do
		local old = hud:FindFirstChild(name)

		if old then
			old:Destroy()
		end

		baked[name].Parent = hud
	end

	local side = hud.SideBar
	side.Position = UDim2.new(1, -16, 0, 148)
	side.Visible = true

	for _, button in side:GetChildren() do
		if button:IsA('TextButton') then
			rename(button, 'TextLabel', 1, 'Label')
			rename(button.Badge, 'TextLabel', 1, 'Mark')
			button.Badge.Visible = false
		end
	end

	local pill = hud.EventPill
	rename(pill, 'TextLabel', 1, 'Title')
	rename(pill, 'TextLabel', 1, 'Timer')
	rename(pill.Info, 'TextLabel', 1, 'Text')
	pill.Info.Visible = false
	pill.Title.Text = 'NEXT EVENT'
	pill.Timer.Text = 'IN 5:00'

	hud.PadHint.Visible = false
	hud.PadHint.Text = ''

	local build = hud.BuildBar
	build.Visible = false
	build.Tools.Colour.Key.Number.Text = '7'
	build.Tools.Bulldoze.Key.Number.Text = '8'

	for _, child in build.Materials:GetChildren() do
		if child:IsA('GuiObject') and child.Name ~= 'Template' then
			child:Destroy()
		end
	end

	build.Shapes.Visible = false

	local panel = build.ColourPanel
	local inner = panel.Inner
	local main = inner.Main
	panel.Visible = false
	rename(inner, 'TextLabel', 1, 'Title')
	rename(main, 'Frame', 1, 'Modes')

	local palette = rename(main, 'Frame', 1, 'Palette')
	rename(main, 'Frame', 1, 'Actions')

	for _, child in palette:GetChildren() do
		if child:IsA('GuiObject') and child.Name ~= 'Swatch1' then
			child:Destroy()
		end
	end

	palette.Swatch1.Name = 'Swatch'
	palette.Swatch.Visible = false
	main.Visible = true

	local picker = inner.Picker
	picker.Visible = false
	rename(picker.Square, 'Frame', 1, 'White')
	rename(picker.Square, 'Frame', 1, 'Black')
	rename(picker.Square, 'Frame', 1, 'Dot')
	rename(picker.Hue, 'Frame', 1, 'Marker')
	rename(picker, 'Frame', 1, 'Preview')

	local catalogue = hud.Catalogue
	catalogue.Visible = false

	for _, holder in {catalogue.Tabs, catalogue.Items, catalogue.Filters.Prices} do
		for _, child in holder:GetChildren() do
			if child:IsA('GuiObject') and child.Name ~= 'Template' then
				child:Destroy()
			end
		end
	end

	local controls = hud.Controls
	controls.Visible = false
	controls.Spin.Label.Text = 'SPIN [R]'
	controls.Stop.Label.Text = 'STOP [Q]'
	controls.View.Label.Text = 'TOP VIEW'

	if not hud:FindFirstChild('ScreenScale') then
		make('UIScale', {Name = 'ScreenScale'}, hud)
	end

	labelChildren(side)
	labelChildren(build.Shapes)
	labelChildren(panel)
	tidy(hud)
end

print('REALUI', #SG:GetChildren())
for _, gui in SG:GetChildren() do
	print('REALUI', gui.Name, #gui:GetDescendants())
end

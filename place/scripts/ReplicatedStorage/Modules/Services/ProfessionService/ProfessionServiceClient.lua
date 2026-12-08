--!strict
local ProfessionServiceClient = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')

--// Modules
local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local FRN_CONFIGS = require(RPS.Modules.Configs.FurnitureConfigs)
local PRO_UTILS = require(RPS.Modules.Utils.ProfessionUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)

local plr = PLS.LocalPlayer :: Player

local INK = THEME.Ink
local CREAM = THEME.Cream
local HERE = Color3.fromRGB(255, 244, 200)
local MUTED = Color3.fromRGB(110, 90, 150)
local LOCKED = Color3.fromRGB(196, 190, 210)
local DONE = Color3.fromRGB(40, 140, 70)
local DOT = utf8.char(8226)

local TITLE_HEIGHT = 24
local LINE_HEIGHT = 20
local LINE_GAP = 2
local PAD_TOP = 10
local PAD_BOTTOM = 16
local MIN_HEIGHT = 84

local window: Frame
local list: ScrollingFrame
local detail: Frame
local header: Frame
local road: ScrollingFrame
local trackTemplate: TextButton
local levelTemplate: Frame
local current: string? = nil

local function clear(Parent: Instance, Keep: Instance)
	for _, child in Parent:GetChildren() do
		if child:IsA('GuiObject') and child ~= Keep then
			child:Destroy()
		end
	end
end

local function setBadge(Badge: Frame, Text: string, Color: Color3)
	INT_UTILS.Skin(Badge, Color, INT_UTILS.GetRefSize(Badge).X // 3, 10);
	(Badge:WaitForChild('Number') :: TextLabel).Text = Text
end

local function setBar(Bar: Frame, Fraction: number, Color: Color3?)
	local fill = Bar:WaitForChild('Fill') :: Frame

	fill.Size = UDim2.fromScale(math.clamp(Fraction, 0.04, 1), 1)

	if Color then
		fill.BackgroundColor3 = Color
	end
end

local function getUnlocks(TrackId: string, Level: number): {string}
	local names = {}

	for _, item in FRN_CONFIGS.Items do
		if item.Pro == TrackId and item.ProLevel == Level then
			table.insert(names, string.upper(item.Name))
		end
	end

	table.sort(names)

	return names
end

local function getRewards(TrackId: string, Level: number): {string}
	local rewards = {}

	if Level > 1 then
		table.insert(rewards, '+'..math.floor((Level - 1) * PRO_CONFIGS.SellBonus * 100)..'% CASH ON SALES')
	end

	for _, tier in PRO_CONFIGS.Tiers do
		if tier.Level == Level and Level > 1 then
			table.insert(rewards, tier.Name..'S (x'..tier.Bonus..' PAY)')
		end
	end

	for _, perk in PRO_CONFIGS.Perks do
		if perk.Level == Level then
			table.insert(rewards, perk.Text)
		end
	end

	for _, name in getUnlocks(TrackId, Level) do
		table.insert(rewards, 'NEW: '..name)
	end

	return rewards
end

local function renderHeader(Track: {[string]: any})
	local level, have, need = PRO_UTILS.GetProgress(plr, Track.Id)
	local maxed = level >= #PRO_CONFIGS.Levels
	local types = {}

	for _, typeId in Track.Types do
		table.insert(types, string.upper(typeId))
	end

	INT_UTILS.Skin(header, Track.Color, 18, 10)
	setBadge(header:WaitForChild('Badge') :: Frame, tostring(level), THEME.Colors.Night);
	(header:WaitForChild('Title') :: TextLabel).Text = string.upper(Track.Name);
	(header:WaitForChild('Sub') :: TextLabel).Text = 'LEVEL UP BY FINISHING: '..table.concat(types, ' / ')..' HOUSES'

	local bar = header:WaitForChild('Bar') :: Frame
	local xp = header:WaitForChild('XP') :: TextLabel

	bar.Visible = not maxed
	xp.Visible = not maxed;
	(header:WaitForChild('Max') :: TextLabel).Visible = maxed

	setBar(bar, have / need)
	xp.Text = have..' / '..need..' XP'
end

local function fitRow(Row: Frame, Lines: number)
	local width = INT_UTILS.GetRefSize(levelTemplate).X
	local height = math.max(PAD_TOP + TITLE_HEIGHT + Lines * (LINE_GAP + LINE_HEIGHT) + PAD_BOTTOM, MIN_HEIGHT)
	local inner = height - PAD_TOP - PAD_BOTTOM
	local content = Row:WaitForChild('Content') :: Frame
	local padding = content:FindFirstChildOfClass('UIPadding') :: UIPadding
	local layout = content:FindFirstChildOfClass('UIListLayout') :: UIListLayout
	local badge = Row:WaitForChild('Badge') :: Frame
	local star = Row:WaitForChild('Star') :: ImageLabel

	Row:SetAttribute('RefSize', Vector2.new(width, height));
	(Row:FindFirstChildOfClass('UIAspectRatioConstraint') :: UIAspectRatioConstraint).AspectRatio = width / height

	content.Position = UDim2.new()
	content.Size = UDim2.fromScale(1, 1)
	padding.PaddingTop = UDim.new(PAD_TOP / height, 0)
	padding.PaddingBottom = UDim.new(PAD_BOTTOM / height, 0)
	layout.Padding = UDim.new(LINE_GAP / inner, 0)

	for _, child in content:GetChildren() do
		if child:IsA('TextLabel') then
			child.Size = UDim2.fromScale(1, (if child.Name == 'Title' then TITLE_HEIGHT else LINE_HEIGHT) / inner)
		end
	end

	badge.Position = UDim2.fromScale(16 / width, 12 / height)
	badge.Size = UDim2.fromScale(58 / width, 58 / height)
	star.Position = UDim2.fromScale(52 / width, 46 / height)
	star.Size = UDim2.fromScale(34 / width, 34 / height)
end

local function renderDetail(TrackId: string)
	local track = PRO_UTILS.GetTrackById(TrackId)

	if not track then
		return
	end

	clear(road, levelTemplate)
	renderHeader(track)

	local level = PRO_UTILS.GetProgress(plr, track.Id)

	for index = 1, #PRO_CONFIGS.Levels do
		local done = index < level
		local here = index == level
		local rewards = getRewards(track.Id, index)
		local row = levelTemplate:Clone()
		local content = row:WaitForChild('Content') :: Frame
		local title = content:WaitForChild('Title') :: TextLabel
		local line = content:WaitForChild('Line') :: TextLabel
		local state = if here then 'YOU ARE HERE' elseif done then 'UNLOCKED' else PRO_CONFIGS.Levels[index]..' XP NEEDED'

		row.Name = 'Level'..index
		row.LayoutOrder = index
		row.Visible = true
		setBadge(row:WaitForChild('Badge') :: Frame, tostring(index), if here then THEME.Colors.Sun elseif done then THEME.Colors.Leaf else LOCKED);
		(row:WaitForChild('Star') :: ImageLabel).Visible = here

		title.Text = 'LEVEL '..index..'  '..DOT..'  '..state
		title.TextColor3 = if here then THEME.Colors.Coral elseif done then DONE else MUTED

		if #rewards == 0 then
			table.insert(rewards, 'YOUR FIRST STEP AS A '..string.upper(track.Name)..'!')
		end

		for order, text in rewards do
			local entry = line:Clone()

			entry.Name = 'Reward'..order
			entry.Text = DOT..' '..text
			entry.TextColor3 = if done or here then INK else MUTED
			entry.LayoutOrder = order + 1
			entry.Visible = true
			entry.Parent = content
		end

		fitRow(row, #rewards)
		INT_UTILS.Skin(row, if here then HERE else CREAM, 16, 6)
		row.Parent = road
	end

	task.defer(function()
		local target = road:FindFirstChild('Level'..level) :: GuiObject?

		if target then
			road.CanvasPosition = Vector2.new(0, math.max(target.AbsolutePosition.Y - road.AbsolutePosition.Y + road.CanvasPosition.Y - 20, 0))
		end
	end)
end

local function renderList()
	clear(list, trackTemplate)

	for index, track in PRO_CONFIGS.Tracks do
		local level, have, need = PRO_UTILS.GetProgress(plr, track.Id)
		local row = trackTemplate:Clone()

		row.Name = track.Id
		row.LayoutOrder = index
		row.Visible = true
		setBadge(row:WaitForChild('Badge') :: Frame, tostring(level), track.Color);
		(row:WaitForChild('Title') :: TextLabel).Text = string.upper(track.Name);
		(row:WaitForChild('Stats') :: TextLabel).Text = '+'..math.floor((level - 1) * PRO_CONFIGS.SellBonus * 100)..'% CASH  '..DOT..'  '..(if level >= #PRO_CONFIGS.Levels then 'MAX LEVEL' else have..' / '..need..' XP')
		setBar(row:WaitForChild('Bar') :: Frame, have / need, track.Color)
		row.Parent = list

		INT_UTILS.Bounce(row)

		row.Activated:Connect(function()
			current = track.Id
			list.Visible = false
			detail.Visible = true
			renderDetail(track.Id)
		end)
	end
end

local function showList()
	current = nil
	detail.Visible = false
	list.Visible = true
	renderList()
end

function ProfessionServiceClient:Init()
	local gui = plr:WaitForChild('PlayerGui'):WaitForChild('Career')
	local button = INT_UTILS.GetSideButton('Career')

	window = gui:WaitForChild('Window') :: Frame

	local body = INT_UTILS.HookWindow(window)

	list = body:WaitForChild('List') :: ScrollingFrame
	detail = body:WaitForChild('Detail') :: Frame
	header = detail:WaitForChild('Header') :: Frame
	road = detail:WaitForChild('Road') :: ScrollingFrame
	trackTemplate = list:WaitForChild('Track') :: TextButton
	levelTemplate = road:WaitForChild('Level') :: Frame

	local back = detail:WaitForChild('Back') :: TextButton

	INT_UTILS.Bounce(back)
	back.Activated:Connect(showList)

	button.Activated:Connect(function()
		if window.Visible then
			window.Visible = false
		else
			INT_UTILS.Open(window)
			showList()
		end
	end)

	showList()

	plr.AttributeChanged:Connect(function(Name)
		if not window.Visible or string.sub(Name, 1, 3) ~= 'Pro' then
			return
		end

		if current then
			renderDetail(current)
		else
			renderList()
		end
	end)
end

return ProfessionServiceClient

--!strict
local BoardServiceClient = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local WKS = game:GetService('Workspace')
local TWS = game:GetService('TweenService')
local RNS = game:GetService('RunService')
local CAS = game:GetService('ContextActionService')
local SDS = game:GetService('SoundService')
local GUI = game:GetService('GuiService')

local BRD_CSignals = require(script.Parent.BoardClientSignals)
local PLT_Client = require(RPS.Modules.Services.PlotService.PlotServiceClient)
local JOB_CONFIGS = require(RPS.Modules.Configs.JobConfigs)
local PRO_CONFIGS = require(RPS.Modules.Configs.ProfessionConfigs)
local PLT_CONFIGS = require(RPS.Modules.Configs.PlotConfigs)
local STL_CONFIGS = require(RPS.Modules.Configs.StyleConfigs)
local RMS_CONFIGS = require(RPS.Modules.Configs.RoomConfigs)
local JOB_UTILS = require(RPS.Modules.Utils.JobUtils)
local POR_UTILS = require(RPS.Modules.Utils.PortraitUtils)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)

local BIG = Enum.Font.LuckiestGuy
local FONT = Enum.Font.FredokaOne

local INK = THEME.Ink
local WHITE = Color3.fromRGB(255, 255, 255)
local CREAM = THEME.Cream
local GREEN = THEME.Colors.Leaf
local RED = THEME.Colors.Cherry
local SKY = THEME.Colors.Sky
local GOLD = THEME.Colors.Sun
local ORANGE = THEME.Colors.Coral
local PURPLE = THEME.Colors.Violet

local SLOT_TAGS = {
	{Text = 'EASY!', Color = Color3.fromRGB(90, 200, 90)},
	{Text = 'JUST RIGHT', Color = Color3.fromRGB(80, 160, 255)},
	{Text = 'BIG JOB!', Color = Color3.fromRGB(255, 120, 60)}
}

local PIXELS = 50
local VIEW_DISTANCE = 13
local LEAVE_DISTANCE = 22
local VIEW = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr:WaitForChild('PlayerGui')

local remotes = RPS.Remotes.HouseService
local plotRemotes = RPS.Remotes.PlotService

local boards: {[Instance]: SurfaceGui} = {}
local pending: {[Instance]: boolean} = {}
local focused: Instance? = nil
local tabs: {[Instance]: string} = {}
local rerender: (Lot: Instance) -> ()
local lastPress = 0

local function make(ClassName: string, Props: {[string]: any}, Parent: Instance?): any
	local object = Instance.new(ClassName)

	for key, value in Props do
		(object :: any)[key] = value
	end

	object.Parent = Parent

	return object
end

local function style(Object: GuiObject, Color: Color3, Radius: number, Thickness: number)
	Object.BackgroundColor3 = Color
	Object.BorderSizePixel = 0
	make('UICorner', {CornerRadius = UDim.new(0, Radius)}, Object)
	make('UIStroke', {Thickness = Thickness, Color = INK, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, LineJoinMode = Enum.LineJoinMode.Round}, Object)
	make('UIGradient', {Rotation = 90, Color = THEME.Shade}, Object)
end

local function text(Parent: Instance, Text: string, Size: UDim2, Position: UDim2, Color: Color3?, Font: Enum.Font?, Max: number?, Stroke: number?): TextLabel
	local label = make('TextLabel', {
		Name = 'Text',
		Text = Text,
		Size = Size,
		Position = Position,
		BackgroundTransparency = 1,
		Font = Font or FONT,
		TextScaled = true,
		TextColor3 = Color or WHITE,
		RichText = true,
		ZIndex = 4
	}, Parent)

	make('UITextSizeConstraint', {MaxTextSize = Max or 40}, label)

	if Stroke ~= 0 then
		make('UIStroke', {Thickness = Stroke or 3, Color = INK, LineJoinMode = Enum.LineJoinMode.Round}, label)
	end

	return label
end

local function button(Parent: Instance, Label: string, Color: Color3, Size: UDim2, Position: UDim2, Callback: () -> ()): TextButton
	local new = make('TextButton', {Name = 'Button', Text = '', AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0), Size = Size, Position = Position, ZIndex = 5}, Parent)

	style(new, Color, 16, 4)
	text(new, Label, UDim2.new(1, -16, 1, -14), UDim2.fromOffset(8, 8), WHITE, BIG, 30, 3).ZIndex = 6
	INT_UTILS.Bounce(new)

	new.Activated:Connect(function()
		if os.clock() - lastPress > 0.3 then
			lastPress = os.clock()
			Callback()
		end
	end)

	return new
end

local function card(Body: ScrollingFrame, Height: number, Color: Color3, Order: number): Frame
	local new = make('Frame', {Name = 'Card', Size = UDim2.new(1, -18, 0, Height), LayoutOrder = Order, ZIndex = 2}, Body)

	style(new, Color, 18, 4)

	return new
end

local function bubble(Parent: Instance, Text: string, Size: UDim2, Position: UDim2): Frame
	local frame = make('Frame', {Name = 'Bubble', Size = Size, Position = Position, ZIndex = 3}, Parent)

	style(frame, WHITE, 16, 3)
	make('Frame', {Name = 'Tail', AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 0, 0.5, 0), Rotation = 45, BackgroundColor3 = WHITE, BorderSizePixel = 0, ZIndex = 3}, frame)
	text(frame, Text, UDim2.new(1, -20, 1, -12), UDim2.fromOffset(10, 6), INK, BIG, 26, 0)

	return frame
end

local function portrait(Parent: Instance, Name: string, StyleId: string?, Size: number, Position: UDim2)
	local holder = make('Frame', {Name = 'Face', Size = UDim2.fromOffset(Size, Size), Position = Position, BackgroundTransparency = 1, ZIndex = 3}, Parent)
	local face = POR_UTILS.Draw(holder, Name, StyleId, 3)

	face.Size = UDim2.fromScale(1, 1)
end

local function isMine(Lot: Instance): boolean
	local plot = PLT_Client:GetPlot()

	return plot ~= nil and Lot:IsDescendantOf(plot)
end

local function getBoard(Lot: Instance): BasePart?
	return Lot:FindFirstChild('Board') :: BasePart?
end

local function buildGui(Lot: Instance, Board: BasePart): SurfaceGui
	local gui = make('SurfaceGui', {
		Name = Lot.Name,
		Adornee = Board,
		Face = Enum.NormalId.Front,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
		PixelsPerStud = PIXELS,
		LightInfluence = 0,
		MaxDistance = 90,
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	}, nil)

	local width = Board.Size.X * PIXELS
	local paper = make('Frame', {Name = 'Paper', Size = UDim2.fromScale(1, 1), BackgroundColor3 = CREAM, BorderSizePixel = 0, ZIndex = 1}, gui)

	make('UIGradient', {Rotation = 90, Color = ColorSequence.new(Color3.fromRGB(255, 252, 240), Color3.fromRGB(255, 232, 200))}, paper)

	local title = make('Frame', {Name = 'Title', AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 12), Size = UDim2.fromOffset(width - 140, 76), ZIndex = 2}, gui)

	style(title, ORANGE, 24, 5)
	text(title, 'JOB BOARD', UDim2.new(1, -40, 1, -18), UDim2.fromOffset(20, 10), WHITE, BIG, 56, 4).Name = 'Label'
	text(gui, '', UDim2.fromOffset(width - 120, 30), UDim2.fromOffset(60, 94), PURPLE, BIG, 28, 0).Name = 'Sub'

	local body = make('ScrollingFrame', {
		Name = 'Body',
		Position = UDim2.fromOffset(16, 132),
		Size = UDim2.new(1, -32, 1, -214),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 14,
		ScrollBarImageColor3 = INK,
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ZIndex = 2
	}, gui)

	make('UIListLayout', {Padding = UDim.new(0, 12), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder}, body)
	make('UIPadding', {PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10)}, body)

	local footer = make('Frame', {Name = 'Footer', AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 16, 1, -10), Size = UDim2.new(1, -32, 0, 66), ZIndex = 2}, gui)

	style(footer, PURPLE, 20, 4)
	text(footer, '', UDim2.new(0.45, -20, 1, -16), UDim2.fromOffset(16, 8), WHITE, BIG, 34, 3).Name = 'Yard'

	gui.Parent = plrGui:FindFirstChild('Boards')

	return gui
end

local function clearBody(Body: ScrollingFrame)
	for _, child in Body:GetChildren() do
		if child:IsA('GuiObject') then
			child:Destroy()
		end
	end
end

local function needsText(JobType: {[string]: any}, Wishes: {string}): string
	local parts = {}

	for _, kind in RMS_CONFIGS.Kinds do
		local count = JobType.Rooms[kind.Id]

		if count then
			table.insert(parts, count..' '..string.upper(kind.Name)..(if count > 1 then 'S' else ''))
		end
	end

	if JobType.Stories > 1 then
		table.insert(parts, JobType.Stories..' FLOORS')
	end

	for _, id in Wishes do
		local wish = JOB_CONFIGS.Wishes[id]

		if wish then
			table.insert(parts, wish.Text)
		end
	end

	return if #parts > 0 then table.concat(parts, '  \u{2022}  ') else 'JUST A COZY LITTLE HOME'
end

local function renderOffers(Lot: Instance, Body: ScrollingFrame, Mine: boolean)
	local free = card(Body, 150, Color3.fromRGB(255, 236, 150), 0)

	text(free, 'FREE BUILD!', UDim2.fromOffset(300, 46), UDim2.fromOffset(20, 12), WHITE, BIG, 44, 4).TextXAlignment = Enum.TextXAlignment.Left
	text(free, 'BUILD ANYTHING YOU WANT! WE RATE IT FAIRLY AND A BUYER PAYS FOR IT.', UDim2.new(1, if Mine then -230 else -40, 0, 70), UDim2.fromOffset(20, 64), PURPLE, BIG, 28, 0).TextXAlignment = Enum.TextXAlignment.Left

	if Mine then
		button(free, 'LET\'S GO!', ORANGE, UDim2.fromOffset(180, 80), UDim2.new(1, -16, 0, 35), function()
			remotes.Accept:FireServer(Lot.Name, 0)
			SDS.Notification.Accept:Play()
		end):SetAttribute('Tutorial', 'Go')
	end

	for index, offer in JOB_UTILS.GetOffers(Lot) do
		local offerStyle = STL_CONFIGS.Styles[offer.Style]
		local jobType = JOB_CONFIGS.Types[offer.Type]

		if not offerStyle or not jobType then
			continue
		end

		local new = card(Body, 210, WHITE, index)
		local houseName = string.upper(offerStyle.Name..' '..jobType.Name)
		local wishes = if offer.Wishes and offer.Wishes ~= '' then string.split(offer.Wishes, ',') else {}

		new.BackgroundColor3 = offerStyle.Colors[1]:Lerp(WHITE, 0.75)
		portrait(new, offer.Client, offer.Style, 146, UDim2.fromOffset(14, 14))
		text(new, string.upper(offer.Client), UDim2.fromOffset(240, 40), UDim2.fromOffset(176, 10), WHITE, BIG, 38, 3).TextXAlignment = Enum.TextXAlignment.Left
		bubble(new, if jobType.Renovation then 'PLEASE FIX MY OLD '..string.upper(offerStyle.Name)..' HOUSE!' else 'I WANT A '..houseName..'!', UDim2.fromOffset(Mine and 270 or 440, 70), UDim2.fromOffset(182, 54))

		local tier = PRO_CONFIGS.Tiers[offer.Tier or 1]
		local badge = if offer.Vip then 'CELEBRITY x2' elseif tier and tier.Bonus > 1 then tier.Name else nil

		if badge then
			local label = text(new, badge, UDim2.fromOffset(170, 30), UDim2.fromOffset(10, 4), WHITE, BIG, 22, 3)
			label.BackgroundColor3 = if offer.Vip then Color3.fromRGB(255, 180, 40) else Color3.fromRGB(150, 100, 255)
			label.BackgroundTransparency = 0
			label.ZIndex = 7
			make('UICorner', {CornerRadius = UDim.new(0, 10)}, label)
		end
		local low, high = JOB_UTILS.EstimatePay(Lot, offer.Type, offer.Style, offer.Tier, offer.Vip)
		local money = jobType.Tiles..' TILES  \u{2022}  COSTS ~'..INT_UTILS.FormatNumber(JOB_UTILS.EstimateCost(offer.Type, offer.Style))..'  \u{2022}  PAYS '..INT_UTILS.FormatNumber(low)..' - '..INT_UTILS.FormatNumber(high)..' DH'
		local moneyLabel = text(new, money, UDim2.new(1, Mine and -350 or -190, 0, 30), UDim2.fromOffset(176, 132), PURPLE, BIG, 24, 0)

		moneyLabel.TextXAlignment = Enum.TextXAlignment.Left
		moneyLabel.TextScaled = true
		moneyLabel.TextWrapped = false
		text(new, needsText(jobType, wishes), UDim2.new(1, Mine and -350 or -190, 0, 40), UDim2.fromOffset(176, 164), Color3.fromRGB(60, 150, 70), BIG, 22, 0).TextXAlignment = Enum.TextXAlignment.Left

		local tagInfo = SLOT_TAGS[index] or SLOT_TAGS[2]
		local tag = text(new, tagInfo.Text, UDim2.fromOffset(136, 34), UDim2.fromOffset(18, 128), WHITE, BIG, 26, 3)

		tag.BackgroundColor3 = tagInfo.Color
		tag.BackgroundTransparency = 0
		tag.Rotation = 4
		make('UICorner', {CornerRadius = UDim.new(0, 12)}, tag)

		if Mine then
			button(new, 'YES!', GREEN, UDim2.fromOffset(150, 70), UDim2.new(1, -14, 0, 30), function()
				remotes.Accept:FireServer(Lot.Name, index)
				SDS.Notification.Accept:Play()
			end)

			button(new, 'NO THANKS', RED, UDim2.fromOffset(150, 56), UDim2.new(1, -14, 0, 116), function()
				remotes.Reject:FireServer(Lot.Name, index)
				SDS.Notification.Reject:Play()
			end)
		end
	end
end

local function starsText(Stars: number): string
	return '<font color="#FFC828">'..string.rep('\u{2605}', Stars)..'</font><font color="#D2CDDC">'..string.rep('\u{2605}', 5 - Stars)..'</font>'
end

local function renderTabs(Lot: Instance, Body: ScrollingFrame, Current: string)
	local bar = make('Frame', {Name = 'Tabs', Size = UDim2.new(1, -18, 0, 64), BackgroundTransparency = 1, LayoutOrder = -1, ZIndex = 2}, Body)

	for index, info in {{Id = 'Todo', Text = 'TO DO'}, {Id = 'Rating', Text = 'RATING'}} do
		button(bar, info.Text, if Current == info.Id then ORANGE else Color3.fromRGB(175, 165, 200), UDim2.new(0.5, -6, 1, -6), UDim2.new(index * 0.5, if index == 1 then -6 else 0, 0, 3), function()
			tabs[Lot] = info.Id
			rerender(Lot)
		end)
	end
end

local function renderRating(Body: ScrollingFrame, Report: JOB_UTILS.Report, Value: number, Stars: number, Tip: string)
	local summary = card(Body, 160, Color3.fromRGB(255, 248, 215), 1)

	text(summary, starsText(Stars), UDim2.new(0.5, -20, 0, 60), UDim2.fromOffset(20, 10), GOLD, FONT, 56, 0)
	text(summary, Report.Score..' / 100', UDim2.new(0.5, -20, 0, 60), UDim2.new(0.5, 0, 0, 10), PURPLE, BIG, 54, 0)
	text(summary, 'SELLS FOR '..INT_UTILS.FormatNumber(Value)..' DH', UDim2.new(1, -40, 0, 38), UDim2.fromOffset(20, 76), Color3.fromRGB(60, 160, 70), BIG, 34, 0)
	text(summary, Tip, UDim2.new(1, -40, 0, 34), UDim2.fromOffset(20, 118), ORANGE, BIG, 26, 0)

	for index, aspect in Report.Aspects do
		local row = card(Body, 88, WHITE, index + 1)
		local share = aspect.Score / 10
		local color = if share >= 0.7 then GREEN elseif share >= 0.4 then GOLD else RED

		text(row, aspect.Name, UDim2.fromOffset(240, 34), UDim2.fromOffset(16, 8), INK, BIG, 30, 0).TextXAlignment = Enum.TextXAlignment.Left
		text(row, aspect.Score..'/10', UDim2.fromOffset(100, 34), UDim2.fromOffset(256, 8), color, BIG, 30, 2)

		local meter = make('Frame', {Name = 'Meter', Size = UDim2.fromOffset(340, 20), Position = UDim2.fromOffset(16, 54), BackgroundColor3 = Color3.fromRGB(225, 220, 235), ZIndex = 3}, row)
		local fill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(math.max(share, 0.03), 1), BackgroundColor3 = color, ZIndex = 4}, meter)

		make('UICorner', {CornerRadius = UDim.new(1, 0)}, meter)
		make('UICorner', {CornerRadius = UDim.new(1, 0)}, fill)
		make('UIStroke', {Thickness = 2, Color = INK}, meter)

		text(row, aspect.Reason, UDim2.new(1, -390, 1, -16), UDim2.fromOffset(374, 8), PURPLE, BIG, 24, 0).TextXAlignment = Enum.TextXAlignment.Left
	end

	local bonuses = Report.Bonuses or {}

	if #bonuses > 0 then
		local extra = card(Body, 56 + #bonuses * 36, Color3.fromRGB(225, 255, 225), #Report.Aspects + 2)

		text(extra, 'BONUSES', UDim2.new(1, -32, 0, 40), UDim2.fromOffset(16, 8), GREEN, BIG, 32, 2).TextXAlignment = Enum.TextXAlignment.Left

		for index, info in bonuses do
			local label = text(extra, '+'..math.floor((info.Value - 1) * 100 + 0.5)..'%  '..info.Text, UDim2.new(1, -32, 0, 32), UDim2.fromOffset(16, 14 + index * 36), INK, BIG, 26, 0)
			label.TextXAlignment = Enum.TextXAlignment.Left
		end
	end
end

local function renderJob(Lot: Instance, Body: ScrollingFrame, Mine: boolean)
	local jobStyle = JOB_UTILS.GetStyle(Lot) :: {[string]: any}
	local jobType = JOB_UTILS.GetType(Lot) :: {[string]: any}
	local lines, complete, value, _, _, stars, tip, report = JOB_UTILS.Evaluate(Lot)
	local client = Lot:GetAttribute('JobClient') or 'Client'
	local free = JOB_UTILS.IsFree(Lot)
	local tab = tabs[Lot] or 'Todo'
	local done = 0

	renderTabs(Lot, Body, tab)

	if tab == 'Rating' and report then
		renderRating(Body, report, value, stars, tip)
		return
	end

	for _, line in lines do
		if line.Done then
			done += 1
		end
	end

	local header = card(Body, 176, jobStyle.Colors[1]:Lerp(WHITE, 0.75), 0)
	local saying = if complete then 'WOW! I LOVE IT! THANK YOU!' elseif free then 'BUILD ANYTHING! I\'LL BUY IT WHEN IT\'S READY!' else 'PLEASE BUILD ME A '..string.upper(jobStyle.Name..' '..jobType.Name)..'!'

	portrait(header, client, Lot:GetAttribute('JobStyle'), 146, UDim2.fromOffset(14, 14))
	text(header, string.upper(client), UDim2.fromOffset(300, 40), UDim2.fromOffset(176, 10), WHITE, BIG, 38, 3).TextXAlignment = Enum.TextXAlignment.Left
	bubble(header, saying, UDim2.fromOffset(440, 70), UDim2.fromOffset(182, 54))

	local bar = make('Frame', {Name = 'Bar', Size = UDim2.fromOffset(440, 32), Position = UDim2.fromOffset(182, 132), BackgroundColor3 = Color3.fromRGB(70, 55, 130), ZIndex = 3}, header)

	make('UICorner', {CornerRadius = UDim.new(1, 0)}, bar)
	make('UIStroke', {Thickness = 3, Color = INK}, bar)

	local fill = make('Frame', {Name = 'Fill', Size = UDim2.fromScale(math.max(done / math.max(#lines, 1), 0.06), 1), BackgroundColor3 = if complete then GOLD else GREEN, ZIndex = 4}, bar)

	make('UICorner', {CornerRadius = UDim.new(1, 0)}, fill)
	text(bar, if complete then 'ALL DONE!' else done..' / '..#lines..' DONE', UDim2.new(1, -20, 1, -6), UDim2.fromOffset(10, 3), WHITE, BIG, 26, 3).ZIndex = 5

	for index, line in lines do
		local row = card(Body, 64, if line.Done then Color3.fromRGB(215, 250, 205) else WHITE, index)
		local mark = make('Frame', {Name = 'Mark', AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = if line.Done then GREEN else WHITE, ZIndex = 3}, row)

		make('UICorner', {CornerRadius = UDim.new(1, 0)}, mark)
		make('UIStroke', {Thickness = 4, Color = INK}, mark)

		if line.Done then
			text(mark, '\u{2714}', UDim2.new(1, -10, 1, -10), UDim2.fromOffset(5, 5), WHITE, FONT, 34, 2)
		end

		local label = text(row, if line.Done then '<s>'..line.Text..'</s>' else line.Text, UDim2.new(1, -90, 1, -14), UDim2.fromOffset(72, 7), if line.Done then Color3.fromRGB(60, 160, 70) else INK, BIG, 34, 0)
		label.TextXAlignment = Enum.TextXAlignment.Left
	end

	if not Mine then
		return
	end

	local actions = card(Body, 130, if complete then GOLD:Lerp(WHITE, 0.6) else WHITE, #lines + 1)

	text(actions, starsText(stars)..'  <font color="#7A5ADC">'..(if report then report.Score else 0)..'/100  \u{2022}  SEE THE RATING TAB</font>', UDim2.new(1, -40, 0, 34), UDim2.fromOffset(20, 8), GOLD, BIG, 30, 0)

	if complete then
		button(actions, 'SELL +'..INT_UTILS.FormatNumber(value), GREEN, UDim2.fromOffset(300, 70), UDim2.new(0.5, -10, 0, 50), function()
			remotes.Sell:FireServer(Lot.Name)
			SDS.Notification.ClaimReward:Play()
		end):SetAttribute('Tutorial', 'Sell')

		button(actions, 'RENT +'..INT_UTILS.FormatNumber(JOB_UTILS.GetRent(value))..'/'..JOB_CONFIGS.RentInterval..'s', SKY, UDim2.fromOffset(300, 70), UDim2.new(1, -14, 0, 50), function()
			remotes.Rent:FireServer(Lot.Name)
			SDS.Notification.ClaimReward:Play()
		end)
	else
		text(actions, 'FINISH THE LIST TO SELL! WORTH ABOUT '..INT_UTILS.FormatNumber(value)..' DH NOW', UDim2.new(1, -40, 0, 60), UDim2.fromOffset(20, 56), PURPLE, BIG, 28, 0)
	end

	local cancel = card(Body, 80, WHITE, #lines + 2)
	local cancelStroke = cancel:FindFirstChildOfClass('UIStroke')

	cancel.BackgroundTransparency = 1

	if cancelStroke then
		cancelStroke:Destroy()
	end

	button(cancel, if free then 'STOP FREE BUILD' else 'PICK ANOTHER CLIENT', RED, UDim2.fromOffset(360, 60), UDim2.new(0.5, 180, 0, 10), function()
		remotes.Cancel:FireServer(Lot.Name)
		SDS.Notification.Reject:Play()
	end)
end

local function renderRented(Lot: Instance, Body: ScrollingFrame, Mine: boolean)
	local family = Lot:GetAttribute('Family') or 'Happy'
	local jobStyle = JOB_UTILS.GetStyle(Lot)
	local styleId = Lot:GetAttribute('JobStyle')
	local rent = Lot:GetAttribute('Rent') or 0
	local value = Lot:GetAttribute('Value') or 0
	local header = card(Body, 200, if jobStyle then jobStyle.Colors[1]:Lerp(WHITE, 0.75) else WHITE, 0)

	for index, role in {'Mom', 'Dad', 'Kid'} do
		portrait(header, family..role, styleId, if role == 'Kid' then 96 else 120, UDim2.fromOffset(14 + (index - 1) * 116, if role == 'Kid' then 80 else 14))
	end

	text(header, 'THE '..string.upper(family)..' FAMILY LIVES HERE!', UDim2.fromOffset(280, 90), UDim2.fromOffset(370, 14), WHITE, BIG, 36, 3)
	text(header, '+'..INT_UTILS.FormatNumber(rent)..' DH EVERY '..JOB_CONFIGS.RentInterval..'s', UDim2.fromOffset(280, 40), UDim2.fromOffset(370, 120), Color3.fromRGB(60, 160, 70), BIG, 32, 0)

	if not Mine then
		return
	end

	local actions = card(Body, 96, WHITE, 1)

	button(actions, 'END RENT', ORANGE, UDim2.fromOffset(300, 70), UDim2.new(0.5, -10, 0, 13), function()
		remotes.Rent:FireServer(Lot.Name)
		SDS.Notification.Reject:Play()
	end)

	button(actions, 'SELL +'..INT_UTILS.FormatNumber(value), GREEN, UDim2.fromOffset(300, 70), UDim2.new(1, -14, 0, 13), function()
		remotes.Sell:FireServer(Lot.Name)
		SDS.Notification.ClaimReward:Play()
	end)
end

local function renderFooter(Lot: Instance, Footer: Frame, Mine: boolean)
	local level = Lot:GetAttribute('Level') or 1
	local cells = PLT_CONFIGS.Lots[level].Cells
	local nextLot = PLT_CONFIGS.Lots[level + 1]
	local yard = Footer:FindFirstChild('Yard') :: TextLabel
	local old = Footer:FindFirstChild('Button')

	if old then
		old:Destroy()
	end

	yard.Text = 'YARD '..cells..' x '..cells

	if not Mine then
		return
	end

	if nextLot then
		button(Footer, 'BIGGER YARD  '..INT_UTILS.FormatNumber(nextLot.Cost)..' DH', GREEN, UDim2.fromOffset(340, 52), UDim2.new(1, -8, 0, 7), function()
			plotRemotes.UpgradeLot:FireServer(Lot.Name)
		end)
	else
		text(Footer, 'BIGGEST YARD EVER!', UDim2.fromOffset(330, 44), UDim2.new(1, -340, 0, 11), GOLD, BIG, 32, 3)
	end
end

local function render(Lot: Instance)
	local board = getBoard(Lot)
	local gui = boards[Lot]

	if not board or not gui then
		return
	end

	local mine = isMine(Lot)
	local jobStyle = JOB_UTILS.GetStyle(Lot)
	local jobType = JOB_UTILS.GetType(Lot)
	local rented = Lot:GetAttribute('State') == 'Rented'
	local title = gui:FindFirstChild('Title') :: Frame
	local titleLabel = title:FindFirstChild('Label') :: TextLabel
	local sub = gui:FindFirstChild('Sub') :: TextLabel
	local body = gui:FindFirstChild('Body') :: ScrollingFrame
	local footer = gui:FindFirstChild('Footer') :: Frame
	local alert = board:FindFirstChild('Alert') :: BillboardGui?
	local scroll = body.CanvasPosition

	gui.Enabled = Lot:GetAttribute('Unlocked') == true
	clearBody(body)

	if rented and jobStyle then
		title.BackgroundColor3 = jobStyle.Colors[1]
		titleLabel.Text = 'HOME SWEET HOME!'
		sub.Text = 'A HAPPY FAMILY PAYS YOU RENT'
		renderRented(Lot, body, mine)
	elseif jobStyle and jobType then
		title.BackgroundColor3 = jobStyle.Colors[1]
		titleLabel.Text = if JOB_UTILS.IsFree(Lot) then 'FREE BUILD' else string.upper(jobStyle.Name..' '..jobType.Name)
		sub.Text = if tabs[Lot] == 'Rating' then 'HOW YOUR HOUSE SCORES, AND WHY' else 'YOUR TO DO LIST. CHECK THE RATING TAB TO EARN MORE!'
		renderJob(Lot, body, mine)
	else
		title.BackgroundColor3 = ORANGE
		titleLabel.Text = 'PICK A CLIENT!'
		sub.Text = if mine then 'FREE BUILD, OR SAY YES TO A CLIENT!' else 'THESE PEOPLE WANT A NEW HOME!'
		renderOffers(Lot, body, mine)
	end

	task.defer(function()
		body.CanvasPosition = scroll
	end)

	renderFooter(Lot, footer, mine)

	if alert then
		alert.Enabled = mine and Lot:GetAttribute('Complete') == true and not rented and gui.Enabled
	end
end

local function queue(Lot: Instance)
	if pending[Lot] then
		return
	end

	pending[Lot] = true

	task.delay(0.25, function()
		pending[Lot] = nil
		render(Lot)
	end)
end

rerender = queue

local function setupLot(Lot: Instance)
	local board = Lot:WaitForChild('Board') :: BasePart

	boards[Lot] = buildGui(Lot, board)

	local prompt = board:WaitForChild('LookPoint'):WaitForChild('Look') :: ProximityPrompt

	prompt.Triggered:Connect(function()
		BoardServiceClient:Focus(Lot)
	end)

	Lot.AttributeChanged:Connect(function()
		queue(Lot)
	end)

	Lot:GetAttributeChangedSignal('JobType'):Connect(function()
		tabs[Lot] = nil
	end)

	Lot.DescendantAdded:Connect(function()
		queue(Lot)
	end)

	Lot.DescendantRemoving:Connect(function()
		queue(Lot)
	end)

	render(Lot)
end

local VIEW_FOV = 50
local VIEW_GAP = 12

-- where the camera must sit so the whole board fits on screen and stays clear of the BACK button
local function getViewSpot(Board: BasePart): CFrame
	local camera = WKS.CurrentCamera
	local screen = camera.ViewportSize
	local inset = GUI:GetGuiInset()
	local hud = plrGui:FindFirstChild('HUD')
	local exit = hud and hud:FindFirstChild('BoardExit') :: GuiObject?
	local reserve = if exit then exit.AbsoluteSize.X + VIEW_GAP * 2 else 0

	-- free area: below the top bar, left of the BACK button
	local left = VIEW_GAP
	local top = inset.Y + VIEW_GAP
	local width = math.max(screen.X - reserve - left, screen.X * 0.5)
	local height = math.max(screen.Y - top - VIEW_GAP, screen.Y * 0.5)

	local tall = math.tan(math.rad(VIEW_FOV / 2))
	local wide = tall * screen.X / screen.Y
	local distance = math.max(Board.Size.Y / 2 / tall * screen.Y / height, Board.Size.X / 2 / wide * screen.X / width, VIEW_DISTANCE * 0.6)

	-- move the camera so the board sits in the middle of the free area
	local perPixel = 2 * distance * tall / screen.Y
	local shiftX = (left + width / 2) - screen.X / 2
	local shiftY = (top + height / 2) - screen.Y / 2
	local spot = Board.CFrame * CFrame.new(0, 0, -distance)

	return CFrame.lookAt(spot.Position, Board.Position) * CFrame.new(-shiftX * perPixel, shiftY * perPixel, 0)
end

-- your own character stands in front of the board, so it is hidden (only for you) while reading
local function setSelfHidden(Hidden: boolean)
	local character = plr.Character

	if not character then
		return
	end

	for _, part in character:GetDescendants() do
		if part:IsA('BasePart') or part:IsA('Decal') then
			part.LocalTransparencyModifier = if Hidden then 1 else 0
		end
	end
end

function BoardServiceClient:Focus(Lot: Instance)
	local board = getBoard(Lot)
	local camera = WKS.CurrentCamera

	if not board then
		return
	end

	focused = Lot
	camera.CameraType = Enum.CameraType.Scriptable

	TWS:Create(camera, VIEW, {CFrame = getViewSpot(board), FieldOfView = VIEW_FOV}):Play()

	-- every frame, because Roblox's camera scripts also set this
	RNS:BindToRenderStep('Board Hide Self', Enum.RenderPriority.Camera.Value + 2, function()
		setSelfHidden(true)
	end)

	CAS:BindAction('Board Exit', function(Action: string, State: Enum.UserInputState)
		if State == Enum.UserInputState.Begin then
			BoardServiceClient:Unfocus()
		end

		return Enum.ContextActionResult.Sink
	end, false, Enum.KeyCode.Q, Enum.KeyCode.ButtonB)

	BRD_CSignals.Focused:Fire(Lot)
end

function BoardServiceClient:Unfocus()
	if not focused then
		return
	end

	local camera = WKS.CurrentCamera

	focused = nil
	camera.CameraType = Enum.CameraType.Custom
	camera.FieldOfView = 70

	CAS:UnbindAction('Board Exit')
	RNS:UnbindFromRenderStep('Board Hide Self')
	setSelfHidden(false)
	BRD_CSignals.Focused:Fire(nil)
end

function BoardServiceClient:GetFocused(): Instance?
	return focused
end

function BoardServiceClient:Init()
	-- the screen changed size (rotation, split view): fit the board again
	WKS.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(function()
		local board = focused and getBoard(focused)

		if board then
			WKS.CurrentCamera.CFrame = getViewSpot(board)
		end
	end)

	if not plrGui:FindFirstChild('Boards') then
		make('Folder', {Name = 'Boards'}, plrGui)
	end

	for _, plot in WKS:WaitForChild('Plots'):GetChildren() do
		for _, lot in plot:WaitForChild('Lots'):GetChildren() do
			task.spawn(setupLot, lot)
		end

		plot:GetAttributeChangedSignal('Owner'):Connect(function()
			for _, lot in plot:WaitForChild('Lots'):GetChildren() do
				queue(lot)
			end
		end)
	end

	BRD_CSignals.ExitRequested:Connect(function()
		BoardServiceClient:Unfocus()
	end)

	RNS.Heartbeat:Connect(function()
		local lot = focused
		local char = plr.Character
		local root = char and char:FindFirstChild('HumanoidRootPart') :: BasePart?
		local board = lot and getBoard(lot)

		if lot and (not root or not board or (root.Position - board.Position).Magnitude > LEAVE_DISTANCE) then
			BoardServiceClient:Unfocus()
		end
	end)
end

return BoardServiceClient

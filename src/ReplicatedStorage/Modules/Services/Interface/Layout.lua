--!strict
local Layout = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local STG = game:GetService('StarterGui')
local WKS = game:GetService('Workspace')
local GUI = game:GetService('GuiService')

local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

type Spot = {Size: Vector2, Position: Vector2, Anchor: Vector2}
type Box = {X: number, Y: number, W: number, H: number}

local PAGE = Vector2.new(1280, 720)
local GAP = 10
local MONEY_LIP = 0.23
local PLAYER_LIST = 330
local TABLET_SIDE = 500
local SIZES = {Phone = 1, Tablet = 0.72, Desktop = 0.9}
local WINDOW_LEAST = 0.85
local WINDOWS = {'Career', 'Daily', 'Gifts', 'Settings', 'Store', 'Streets', 'HouseDone'}
local PLAIN = {'StaffMoney', 'BoardExit', 'PadHint'}
local CENTRED = {'Catalogue', 'Jobs'}

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD') :: ScreenGui

local spots: {[GuiObject]: Spot} = {}

local function getScreen(): Vector2
	local size = hud.AbsoluteSize

	if size.X < 2 or size.Y < 2 then
		size = WKS.CurrentCamera.ViewportSize
	end

	return size
end

local function getKind(): string
	if not INP_UTILS.IsTouch() then
		return 'Desktop'
	end

	local size = getScreen()

	return if math.min(size.X, size.Y) > TABLET_SIDE then 'Tablet' else 'Phone'
end

local function getUnit(): number
	local size = getScreen()
	local base = math.min(size.X / PAGE.X, size.Y / PAGE.Y)

	return math.clamp(base * SIZES[getKind()], 0.3, 3)
end

local function overlaps(A: Box, B: Box): boolean
	return A.X < B.X + B.W and B.X < A.X + A.W and A.Y < B.Y + B.H and B.Y < A.Y + A.H
end

local function fitShape(Object: GuiObject, Size: Vector2): Vector2
	local shape = Object:FindFirstChildOfClass('UIAspectRatioConstraint')

	if not shape then
		return Size
	end

	local ratio = shape.AspectRatio

	if shape.AspectType == Enum.AspectType.ScaleWithParentSize then
		return if shape.DominantAxis == Enum.DominantAxis.Width then Vector2.new(Size.X, Size.X / ratio) else Vector2.new(Size.Y * ratio, Size.Y)
	end

	return if Size.X / math.max(Size.Y, 1) > ratio then Vector2.new(Size.Y * ratio, Size.Y) else Vector2.new(Size.X, Size.X / ratio)
end

local function remember(Object: GuiObject): Spot
	local spot = spots[Object]

	if spot then
		return spot
	end

	local size = Object.Size
	local position = Object.Position

	spot = {
		Size = fitShape(Object, Vector2.new(size.X.Scale * PAGE.X + size.X.Offset, size.Y.Scale * PAGE.Y + size.Y.Offset)),
		Position = Vector2.new(position.X.Scale * PAGE.X + position.X.Offset, position.Y.Scale * PAGE.Y + position.Y.Offset),
		Anchor = Object.AnchorPoint
	}

	spots[Object] = spot

	return spot
end

local function along(Value: number, Page: number, Screen: number, Unit: number): number
	if Value <= Page * 0.34 then
		return Value * Unit
	elseif Value >= Page * 0.66 then
		return Screen - (Page - Value) * Unit
	end

	return Screen / 2 + (Value - Page / 2) * Unit
end

local function standard(Object: GuiObject, Unit: number, Screen: Vector2, Fit: number?): Box
	local spot = remember(Object)
	local size = spot.Size * Unit * (Fit or 1)
	local x = along(spot.Position.X, PAGE.X, Screen.X, Unit)
	local y = along(spot.Position.Y, PAGE.Y, Screen.Y, Unit)

	return {X = x - spot.Anchor.X * size.X, Y = y - spot.Anchor.Y * size.Y, W = size.X, H = size.Y}
end

local function overhang(Object: GuiObject): number
	local most = 0

	for _, child in Object:GetChildren() do
		if child:IsA('GuiObject') and child.Visible then
			most = math.max(most, child.AnchorPoint.X * child.Size.X.Scale - child.Position.X.Scale)
		end
	end

	return most
end

-- how far (as a share of the height) children stick out above the top, e.g. a header or close button
local function overhangTop(Object: GuiObject): number
	local most = 0

	for _, child in Object:GetChildren() do
		if child:IsA('GuiObject') and child.Visible then
			most = math.max(most, child.AnchorPoint.Y * child.Size.Y.Scale - child.Position.Y.Scale)
		end
	end

	return most
end

local function keepIn(Box: Box, Object: GuiObject, Edge: number): Box
	local left = Box.X - overhang(Object) * Box.W

	if left < Edge then
		Box.X += Edge - left
	end

	return Box
end

local function apply(Object: GuiObject, Box: Box, SizeOnly: boolean?)
	local anchor = Object.AnchorPoint
	local size = UDim2.fromOffset(math.floor(Box.W + 0.5), math.floor(Box.H + 0.5))

	if Object.Size ~= size then
		Object.Size = size
	end

	if SizeOnly then
		return
	end

	local position = UDim2.fromOffset(math.floor(Box.X + anchor.X * Box.W + 0.5), math.floor(Box.Y + anchor.Y * Box.H + 0.5))

	if Object.Position ~= position then
		Object.Position = position
	end
end

local function intoScreen(Object: GuiObject, Unit: number, Screen: Vector2): Box
	local spot = remember(Object)
	local full = spot.Size * Unit
	local fit = math.min(1, (Screen.X - GAP * 2) / math.max(full.X, 1), (Screen.Y - GAP * 2) / math.max(full.Y, 1))

	return standard(Object, Unit, Screen, fit)
end

local function getJump(): Box?
	local touch = plrGui:FindFirstChild('TouchGui')
	local frame = touch and touch:FindFirstChild('TouchControlFrame')
	local jump = frame and frame:FindFirstChild('JumpButton')

	if not (jump and jump:IsA('GuiObject') and jump.Visible and jump.AbsoluteSize.X > 0) then
		return nil
	end

	local corner = jump.AbsolutePosition - hud.AbsolutePosition

	return {X = corner.X, Y = corner.Y, W = jump.AbsoluteSize.X, H = jump.AbsoluteSize.Y}
end

local function shrinkDown(Box: Box, Bottom: number): Box
	if Box.Y + Box.H <= Bottom then
		return Box
	end

	local fit = math.clamp((Bottom - Box.Y) / math.max(Box.H, 1), 0.45, 1)
	local w = Box.W * fit

	return {X = Box.X + Box.W - w, Y = Box.Y, W = w, H = Box.H * fit}
end

local function topAbove(Bar: GuiObject): number
	local top = 0

	for _, child in Bar:GetChildren() do
		if child:IsA('GuiObject') and child.Visible then
			local y = child.Position.Y.Scale - child.AnchorPoint.Y * child.Size.Y.Scale
			top = math.min(top, y)
		end
	end

	return top
end

local function contentShare(Panel: GuiObject): number
	local left, right = math.huge, -math.huge

	for _, child in Panel:GetChildren() do
		if child:IsA('GuiObject') and child.Visible and child.AbsoluteSize.X > 1 then
			left = math.min(left, child.AbsolutePosition.X)
			right = math.max(right, child.AbsolutePosition.X + child.AbsoluteSize.X)
		end
	end

	if right <= left or Panel.AbsoluteSize.X < 2 then
		return 1
	end

	return math.clamp((right - left) / Panel.AbsoluteSize.X, 0.3, 1)
end

-- The Free Gift / Group / event pills sit in Roblox's top bar. TopbarSafeInsets sometimes reports a huge
-- area after the screen changes size, which blew the pills up over everything, so the bar is placed by hand.
local function layTopBar()
	local pills = plrGui:FindFirstChild('TopPills') :: ScreenGui?
	local bar = pills and pills:FindFirstChild('TopBar') :: GuiObject?
	local inset = GUI.TopbarInset

	if not pills or not bar or inset.Width < 2 or inset.Height < 2 then
		return
	end

	if pills.ScreenInsets ~= Enum.ScreenInsets.None then
		pills.ScreenInsets = Enum.ScreenInsets.None
	end

	local size = UDim2.fromOffset(math.floor(inset.Width), math.floor(inset.Height * 0.86))
	local position = UDim2.fromOffset(math.floor(inset.Min.X + inset.Width / 2), math.floor(inset.Min.Y + inset.Height / 2))

	if bar.AnchorPoint ~= Vector2.new(0.5, 0.5) then
		bar.AnchorPoint = Vector2.new(0.5, 0.5)
	end

	if bar.Size ~= size then
		bar.Size = size
	end

	if bar.Position ~= position then
		bar.Position = position
	end
end

local function lay()
	layTopBar()

	local screen = hud.AbsoluteSize

	if screen.X < 2 or screen.Y < 2 then
		return
	end

	local unit = getUnit()
	local touch = INP_UTILS.IsTouch()
	local jump = if touch then getJump() else nil
	local gap = GAP * unit
	local windowUnit = math.max(unit, unit / SIZES[getKind()] * WINDOW_LEAST)

	local profile = hud:FindFirstChild('Profile') :: GuiObject?
	local menu = hud:FindFirstChild('Menu') :: GuiObject?
	local money = hud:FindFirstChild('Money') :: GuiObject?
	local chips = hud:FindFirstChild('Chips') :: GuiObject?
	local side = hud:FindFirstChild('SideBar') :: GuiObject?
	local controls = hud:FindFirstChild('Controls') :: GuiObject?
	local bar = hud:FindFirstChild('BuildBar') :: GuiObject?
	local banner = hud:FindFirstChild('Banner') :: GuiObject?
	local colour = hud:FindFirstChild('PlaceColour') :: GuiObject?
	local notes = hud:FindFirstChild('Notifications') :: GuiObject?
	local tools = plrGui:FindFirstChild('HouseTools')
	local panel = tools and tools:FindFirstChild('Panel') :: GuiObject?

	local leftBoxes: {Box} = {}
	-- the row along the top-left (profile, and on touch the money and chips beside it)
	local topRow: {Box} = {}
	local rightBoxes: {Box} = {}
	local topRight = 0
	local profileBox: Box? = nil

	if profile then
		local box = keepIn(standard(profile, unit, screen), profile, gap * 0.4)
		apply(profile, box)
		table.insert(leftBoxes, box)
		table.insert(topRow, box)
		profileBox = box
		topRight = box.X + box.W
	end

	if menu then
		local box = standard(menu, unit, screen)
		apply(menu, box)
		table.insert(leftBoxes, box)
	end

	if money and chips then
		local moneyBox = standard(money, unit, screen)
		local chipsBox = standard(chips, unit, screen)

		if touch and profileBox then
			moneyBox.X = profileBox.X + profileBox.W + gap
			moneyBox.Y = profileBox.Y
			chipsBox.X = moneyBox.X
			chipsBox.Y = moneyBox.Y + moneyBox.H * (1 + MONEY_LIP) + gap * 0.4
			topRight = math.max(moneyBox.X + moneyBox.W, chipsBox.X + chipsBox.W)
		else
			keepIn(moneyBox, money, gap * 0.4)
			keepIn(chipsBox, chips, gap * 0.4)
		end

		apply(money, moneyBox)
		apply(chips, chipsBox)
		table.insert(leftBoxes, moneyBox)
		table.insert(leftBoxes, chipsBox)

		if touch and profileBox then
			table.insert(topRow, moneyBox)
			table.insert(topRow, chipsBox)
		end
	end

	local floor = if jump then jump.Y - gap else screen.Y - gap
	local controlsBox: Box? = nil

	if side then
		local box = standard(side, unit, screen)
		local staff = hud:FindFirstChild('StaffMoney') :: GuiObject?

		if touch and profileBox then
			box.Y = profileBox.Y

			if staff and staff.Visible then
				local staffBox = standard(staff, unit, screen)
				box.Y = staffBox.Y + staffBox.H + gap
			end
		end

		box = shrinkDown(box, floor)
		apply(side, box)

		if side.Visible then
			table.insert(rightBoxes, box)
		end
	end

	if controls then
		local box = shrinkDown(standard(controls, unit, screen), floor)
		apply(controls, box)

		if controls.Visible then
			controlsBox = box
			table.insert(rightBoxes, box)
		end
	end

	local left = gap
	local right = screen.X - gap

	if jump then
		right = math.min(right, jump.X - gap)
	end

	if touch then
		left = math.max(left, INP_UTILS.GetSmallStickWidth(screen.X) + gap)
	end

	local barBox: Box? = nil
	local barTop = screen.Y - gap

	if bar then
		local spot = remember(bar)
		local full = spot.Size * unit
		local bottom = screen.Y - (PAGE.Y - spot.Position.Y) * unit
		local above = -topAbove(bar)
		local toolsHeight = if panel then remember(panel).Size.Y * unit else 0
		local top = bottom - full.Y * (1 + above) - toolsHeight - gap

		for _, box in leftBoxes do
			if box.Y + box.H > top then
				left = math.max(left, box.X + box.W + gap)
			end
		end

		local reach = right
		local fit = math.clamp((reach - left) / math.max(full.X, 1), 0.45, 1)

		if controlsBox and controlsBox.Y + controlsBox.H > top and (left + reach) / 2 + full.X * fit / 2 > controlsBox.X - gap then
			reach = math.min(reach, controlsBox.X - gap)
			fit = math.clamp((reach - left) / math.max(full.X, 1), 0.45, 1)
		end

		local size = full * fit

		barBox = {X = (left + reach) / 2 - size.X / 2, Y = bottom - size.Y, W = size.X, H = size.Y}
		apply(bar, barBox :: Box)

		if bar.Visible then
			barTop = barBox.Y + topAbove(bar) * barBox.H
			right = reach
		else
			barBox = nil
		end
	end

	if panel then
		local spot = remember(panel)
		local full = spot.Size * unit
		local share = contentShare(panel)
		local fit = math.clamp((right - left) / math.max(full.X * share, 1), 0.45, 1)

		if barBox then
			fit = math.min(fit, barBox.W / math.max(remember(bar :: GuiObject).Size.X * unit, 1))
		end

		local size = full * fit
		local middle = if barBox then barBox.X + barBox.W / 2 else (left + right) / 2
		local bottom = barTop - gap * 0.6

		local low, high = left + size.X * share / 2, right - size.X * share / 2
		middle = if low <= high then math.clamp(middle, low, high) else (left + right) / 2

		apply(panel, {X = middle - size.X / 2, Y = bottom - size.Y, W = size.X, H = size.Y})
	end

	if notes then
		local box = standard(notes, unit, screen)

		for _, other in leftBoxes do
			if overlaps(box, other) then
				box.Y = math.max(box.Y, other.Y + other.H * (1 + MONEY_LIP) + gap)
			end
		end

		apply(notes, box)
	end

	if colour then
		apply(colour, standard(colour, unit, screen), true)
	end

	if banner then
		local box = standard(banner, unit, screen)
		local reserve = if STG:GetCoreGuiEnabled(Enum.CoreGuiType.PlayerList) and math.min(screen.X, screen.Y) > 500 then PLAYER_LIST else 0
		local from = topRight + gap
		local to = screen.X - gap - reserve
		local staff = hud:FindFirstChild('StaffMoney') :: GuiObject?

		if staff and staff.Visible then
			table.insert(rightBoxes, standard(staff, unit, screen))
		end

		for _, other in rightBoxes do
			if other.Y < box.Y + box.H then
				to = math.min(to, other.X - gap)
			end
		end

		local fit = math.clamp((to - from) / math.max(box.W, 1), 0.45, 1)
		local w, h = box.W * fit, box.H * fit

		apply(banner, {X = (from + to) / 2 - w / 2, Y = box.Y, W = w, H = h})
	end

	for _, name in PLAIN do
		local object = hud:FindFirstChild(name)

		if object and object:IsA('GuiObject') then
			apply(object, standard(object, unit, screen))
		end
	end

	-- the shop and job list sit in the free space: right of the left buttons, under the money row,
	-- left of the side buttons, so they never cover the money or the menu
	local areaRight = screen.X - gap
	local areaTop = gap
	local areaBottom = screen.Y - gap

	-- top row (profile, and on touch the money and chips beside it): the area starts under it
	for _, box in topRow do
		areaTop = math.max(areaTop, box.Y + box.H + gap * 0.5)
	end

	-- boxes low on the left (money on PC): the area ends above them
	for _, box in leftBoxes do
		if box.Y > screen.Y * 0.6 then
			areaBottom = math.min(areaBottom, box.Y - gap)
		end
	end

	-- the menu column reaching below the top row: the area starts right of it
	local areaLeft = gap

	for _, box in leftBoxes do
		if not table.find(topRow, box) and box.Y + box.H > areaTop and box.Y <= screen.Y * 0.6 then
			areaLeft = math.max(areaLeft, box.X + box.W + gap)
		end
	end

	for _, box in rightBoxes do
		areaRight = math.min(areaRight, box.X - gap)
	end

	-- the side buttons' icons stick out to the left of their frame
	for _, object in {side, controls} do
		if object and object.Visible then
			local edge = object.AbsolutePosition.X

			for _, child in object:GetDescendants() do
				if child:IsA('GuiObject') and child.Visible and child.AbsoluteSize.X > 0 then
					edge = math.min(edge, child.AbsolutePosition.X)
				end
			end

			areaRight = math.min(areaRight, edge - hud.AbsolutePosition.X - gap)
		end
	end

	if jump then
		areaRight = math.min(areaRight, jump.X - gap)
	end

	local function placeInArea(Object: GuiObject)
		local spot = remember(Object)
		local full = spot.Size * windowUnit
		local above = overhangTop(Object)
		local width = areaRight - areaLeft
		local height = (areaBottom - areaTop) / (1 + above)

		-- not enough room beside the buttons (very small screen): fall back to the middle of the screen
		if width < full.X * 0.6 or height < full.Y * 0.6 then
			apply(Object, intoScreen(Object, windowUnit, screen))
			return
		end

		local fit = math.min(1, width / math.max(full.X, 1), height / math.max(full.Y, 1))
		local w, h = full.X * fit, full.Y * fit
		local spare = (areaBottom - areaTop) - h * (1 + above)

		apply(Object, {X = areaLeft + (width - w) / 2, Y = areaTop + above * h + spare / 2, W = w, H = h})
	end

	for _, name in CENTRED do
		local object = hud:FindFirstChild(name)

		if object and object:IsA('GuiObject') then
			placeInArea(object)
		end
	end

	for _, name in WINDOWS do
		local gui = plrGui:FindFirstChild(name)
		local window = gui and gui:FindFirstChild('Window')

		if window and window:IsA('GuiObject') then
			placeInArea(window)
		end
	end
end

function Layout.GetUnit(): number
	return getUnit()
end

function Layout:Init()
	for _, name in {'Profile', 'Menu', 'Money', 'Chips', 'SideBar', 'Controls', 'BuildBar', 'Banner', 'PlaceColour'} do
		local object = hud:WaitForChild(name, 10)

		if object and object:IsA('GuiObject') then
			remember(object)

			local fit = object:FindFirstChild('TouchFit')

			if fit and fit:IsA('UIScale') then
				fit.Scale = 1
			end
		end
	end

	local bar = hud:FindFirstChild('BuildBar')

	if bar then
		bar:SetAttribute('Fit', 1)
	end

	local panel = plrGui:WaitForChild('HouseTools'):WaitForChild('Panel', 10)

	if panel and panel:IsA('GuiObject') then
		remember(panel)
	end

	RNS.RenderStepped:Connect(lay)
	lay()
end

return Layout

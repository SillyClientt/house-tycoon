--!strict
local Devices = {}

local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local WKS = game:GetService('Workspace')

local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local CAM_CSignals = require(RPS.Modules.Services.CameraService.CameraClientSignals)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local money = hud:WaitForChild('Money') :: GuiObject
local chips = hud:WaitForChild('Chips') :: GuiObject
local controls = hud:WaitForChild('Controls') :: Frame
local exitBtn = hud:WaitForChild('BoardExit') :: GuiObject
local buildBar = hud:WaitForChild('BuildBar') :: Frame

local DEAD_ZONE = 0.18
local SPEED = 0.9

local LABELS: {[string]: {[string]: string}} = {
	Spin = {Keyboard = 'SPIN [R]', Gamepad = 'SPIN (Y)', Touch = 'SPIN'},
	Stop = {Keyboard = 'STOP [Q]', Gamepad = 'STOP (B)', Touch = 'STOP'},
	Exit = {Keyboard = 'BACK  [Q]', Gamepad = 'BACK  (B)', Touch = 'BACK'}
}

local HINTS = {
	Build = '(A) BUILD   (B) EXIT   (LB/RB) TOOL   (X) VIEW   (Y) MIRROR   D-PAD: FLOORS & TURN   VIEW BUTTON: MENU',
	Place = '(A) PLACE   (Y) SPIN   (B) STOP   (X) VIEW   D-PAD: FLOORS & TURN   VIEW BUTTON: MENU'
}

local MONEY_TOUCH = UDim2.fromScale(0.013, 0.529)
local CHIPS_TOUCH = UDim2.fromScale(0.211, 0.453)

local MONEY_SPOT = {Anchor = money.AnchorPoint, Position = money.Position}
local CHIPS_SPOT = {Anchor = chips.AnchorPoint, Position = chips.Position}
local BAR_SPOT = buildBar.Position

local building = false
local placing = false
local topView = false
local stick = Vector2.zero
local spot: Vector2? = nil

local reticle: Frame
local padHint: TextLabel

local function setLabel(Parent: Instance, Name: string, Text: string)
	local holder = Parent:FindFirstChild(Name)
	local label = if holder then holder:FindFirstChild('Label') else nil

	if label and label:IsA('TextLabel') then
		label.Text = Text
	end
end

local function getJump(): GuiObject?
	local touch = plrGui:FindFirstChild('TouchGui')
	local frame = touch and touch:FindFirstChild('TouchControlFrame')
	local jump = frame and frame:FindFirstChild('JumpButton')

	if jump and jump:IsA('GuiObject') and jump.Visible and jump.AbsoluteSize.X > 0 then
		return jump
	end

	return nil
end

local function fitAbove(Object: GuiObject, Jump: GuiObject?)
	local scale = Object:FindFirstChild('TouchFit') :: UIScale?

	if not scale then
		return
	end

	if not Jump or not Object.Visible then
		scale.Scale = 1
		return
	end

	local full = Object.AbsoluteSize.Y / math.max(scale.Scale, 0.01)
	local room = Jump.AbsolutePosition.Y - 8 - Object.AbsolutePosition.Y

	scale.Scale = math.clamp(room / math.max(full, 1), 0.55, 1)
end

local function fitBar()
	local jump = getJump()
	local scale = buildBar:FindFirstChild('UIScale') :: UIScale?

	if not scale then
		return
	end

	if not jump then
		buildBar.Position = BAR_SPOT
		buildBar:SetAttribute('Fit', 1)
		scale.Scale = 1
		return
	end

	local left = money.AbsolutePosition.X + money.AbsoluteSize.X + 8
	local right = jump.AbsolutePosition.X - 8
	local full = buildBar.AbsoluteSize.X / math.max(scale.Scale, 0.01)
	local fit = math.clamp((right - left) / math.max(full, 1), 0.6, 1)
	local middle = (left + right) / 2

	buildBar.Position = UDim2.new(middle / hud.AbsoluteSize.X, 0, BAR_SPOT.Y.Scale, BAR_SPOT.Y.Offset)
	buildBar:SetAttribute('Fit', fit)
	scale.Scale = fit
end

local function fitSides()
	local jump = getJump()

	fitAbove(hud:WaitForChild('SideBar') :: GuiObject, jump)
	fitAbove(controls, jump)
end

local function placeMoney()
	if getJump() then
		money.AnchorPoint = Vector2.zero
		money.Position = MONEY_TOUCH
		chips.AnchorPoint = Vector2.zero

		local top = money.AbsolutePosition.Y - hud.AbsolutePosition.Y + money.AbsoluteSize.Y + 4

		if top + chips.AbsoluteSize.Y <= hud.AbsoluteSize.Y * 0.74 then
			chips.Position = UDim2.new(MONEY_TOUCH.X.Scale, 0, 0, top)
		else
			chips.Position = CHIPS_TOUCH
		end
	else
		money.AnchorPoint = MONEY_SPOT.Anchor
		money.Position = MONEY_SPOT.Position
		chips.AnchorPoint = CHIPS_SPOT.Anchor
		chips.Position = CHIPS_SPOT.Position
	end
end

local function refreshLabels()
	local device = INP_UTILS.GetDevice()

	setLabel(controls, 'Spin', LABELS.Spin[device])
	setLabel(controls, 'Stop', LABELS.Stop[device])

	local exitLabel = exitBtn:FindFirstChild('Label')

	if exitLabel and exitLabel:IsA('TextLabel') then
		exitLabel.Text = LABELS.Exit[device]
	end
end

local function refreshPointer()
	local active = INP_UTILS.GetDevice() == 'Gamepad' and (building or placing)

	reticle.Visible = active
	padHint.Visible = active
	padHint.Text = if placing then HINTS.Place else HINTS.Build

	if not active then
		spot = nil
		INP_UTILS.SetPointer(nil)
	end
end

local function refreshAll()
	refreshLabels()
	refreshPointer()
	placeMoney()
	fitSides()
end

local function hookPointer()
	reticle = plrGui:WaitForChild('Pointer'):WaitForChild('Reticle') :: Frame
	padHint = hud:WaitForChild('PadHint') :: TextLabel
end

local function movePointer(Delta: number)
	if not reticle.Visible then
		return
	end

	local view = WKS.CurrentCamera.ViewportSize
	local middle = view / 2

	if not topView then
		spot = middle
	else
		local current = spot or middle
		local push = Vector2.zero

		if stick.Magnitude > DEAD_ZONE then
			local strength = (stick.Magnitude - DEAD_ZONE) / (1 - DEAD_ZONE)
			push = stick.Unit * strength * strength * view.Y * SPEED * Delta
		end

		local moved = current + Vector2.new(push.X, -push.Y)
		spot = Vector2.new(math.clamp(moved.X, 0, view.X), math.clamp(moved.Y, 0, view.Y))
	end

	local position = spot :: Vector2

	reticle.Position = UDim2.fromOffset(position.X, position.Y)
	INP_UTILS.SetPointer(position)
end

function Devices:Init()
	hookPointer()

	INP_UTILS.DeviceChanged:Connect(refreshAll)

	BLD_CSignals.ModeChanged:Connect(function(Mode)
		building = Mode ~= 'None'
		refreshPointer()
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		placing = Id ~= nil
		refreshPointer()
	end)

	CAM_CSignals.ViewChanged:Connect(function(On)
		topView = On
	end)

	UIS.InputChanged:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.Thumbstick2 then
			stick = Vector2.new(Input.Position.X, Input.Position.Y)
		end
	end)

	UIS.InputEnded:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.Thumbstick2 then
			stick = Vector2.zero
		end
	end)

	RNS.RenderStepped:Connect(movePointer)

	WKS.CurrentCamera:GetPropertyChangedSignal('ViewportSize'):Connect(fitSides)
	controls:GetPropertyChangedSignal('Visible'):Connect(fitSides)

	task.spawn(function()
		while true do
			placeMoney()
			fitSides()
			fitBar()
			task.wait(1)
		end
	end)

	refreshAll()
end

return Devices

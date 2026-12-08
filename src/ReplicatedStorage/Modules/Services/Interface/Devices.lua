--!strict
local Devices = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local RNS = game:GetService('RunService')
local UIS = game:GetService('UserInputService')
local WKS = game:GetService('Workspace')

--// Modules
local BLD_CSignals = require(RPS.Modules.Services.BuildService.BuildClientSignals)
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local CAM_CSignals = require(RPS.Modules.Services.CameraService.CameraClientSignals)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local plr = PLS.LocalPlayer :: Player
local plrGui = plr.PlayerGui

local hud = plrGui:WaitForChild('HUD')
local controls = hud:WaitForChild('Controls') :: Frame
local exitBtn = hud:WaitForChild('BoardExit') :: GuiObject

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

local function refreshLabels()
	local device = INP_UTILS.GetDevice()

	setLabel(controls, 'Spin', LABELS.Spin[device])
	setLabel(controls, 'Stop', LABELS.Stop[device])

	local exitLabel = exitBtn:FindFirstChild('Label')

	if exitLabel and exitLabel:IsA('TextLabel') then
		exitLabel.Text = LABELS.Exit[device]
	end
end

local function refreshStick()
	INP_UTILS.SetSmallStick(INP_UTILS.GetDevice() == 'Touch' and (building or placing))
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
	refreshStick()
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
		refreshStick()
	end)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		placing = Id ~= nil
		refreshPointer()
		refreshStick()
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

	task.spawn(function()
		while true do
			task.wait(1)
			refreshStick()
		end
	end)

	refreshAll()
end

return Devices

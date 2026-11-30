--!strict
local InputUtils = {}

local PLS = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local WKS = game:GetService('Workspace')

local GAMEPADS = {
	[Enum.UserInputType.Gamepad1] = true,
	[Enum.UserInputType.Gamepad2] = true,
	[Enum.UserInputType.Gamepad3] = true,
	[Enum.UserInputType.Gamepad4] = true,
	[Enum.UserInputType.Gamepad5] = true,
	[Enum.UserInputType.Gamepad6] = true,
	[Enum.UserInputType.Gamepad7] = true,
	[Enum.UserInputType.Gamepad8] = true
}

local KEYBOARD = {
	[Enum.UserInputType.Keyboard] = true,
	[Enum.UserInputType.MouseMovement] = true,
	[Enum.UserInputType.MouseButton1] = true,
	[Enum.UserInputType.MouseButton2] = true,
	[Enum.UserInputType.MouseButton3] = true,
	[Enum.UserInputType.MouseWheel] = true
}

local STICKS = {'DynamicThumbstickFrame', 'ThumbstickFrame'}
local SMALL_STICK = {Width = 0.24, Height = 0.3, Least = 150}

local changed = Instance.new('BindableEvent')

local lastTouch: Vector3? = nil
local pointer: Vector2? = nil
local device = 'Keyboard'
local tracking = false
local touches: {[InputObject]: boolean} = {}
local stickSpots: {[GuiObject]: {Size: UDim2, Position: UDim2}} = {}
local smallStick = false

InputUtils.DeviceChanged = changed.Event

local function setDevice(Device: string)
	if Device ~= device then
		device = Device
		changed:Fire(Device)
	end
end

local function read(InputType: Enum.UserInputType)
	if InputType == Enum.UserInputType.Touch then
		setDevice('Touch')
	elseif GAMEPADS[InputType] then
		setDevice('Gamepad')
	elseif KEYBOARD[InputType] then
		setDevice('Keyboard')
	end
end

local function getControls(): Instance?
	local plr = PLS.LocalPlayer
	local gui = plr and plr:FindFirstChild('PlayerGui')
	local touch = gui and gui:FindFirstChild('TouchGui')

	return touch and touch:FindFirstChild('TouchControlFrame')
end

local function inside(Object: Instance?, Position: Vector3): boolean
	if not Object or not Object:IsA('GuiObject') or not Object.Visible then
		return false
	end

	local corner = Object.AbsolutePosition
	local far = corner + Object.AbsoluteSize

	return Position.X >= corner.X and Position.Y >= corner.Y and Position.X <= far.X and Position.Y <= far.Y
end

local function isControl(Input: InputObject): boolean
	local controls = getControls()

	if not controls then
		return false
	end

	if inside(controls:FindFirstChild('JumpButton'), Input.Position) then
		return true
	end

	for _, name in STICKS do
		if inside(controls:FindFirstChild(name), Input.Position) then
			return true
		end
	end

	return false
end

local function track()
	if tracking then
		return
	end

	tracking = true

	if UIS.TouchEnabled and not UIS.MouseEnabled then
		device = 'Touch'
	elseif UIS.GamepadEnabled and not UIS.KeyboardEnabled then
		device = 'Gamepad'
	end

	read(UIS:GetLastInputType())

	UIS.LastInputTypeChanged:Connect(read)

	UIS.TouchStarted:Connect(function(Input, Processed)
		if not Processed and not isControl(Input) then
			lastTouch = Input.Position
			touches[Input] = true
		end
	end)

	UIS.TouchEnded:Connect(function(Input)
		touches[Input] = nil
	end)

	UIS.TouchMoved:Connect(function(Input)
		if touches[Input] then
			lastTouch = Input.Position
		end
	end)
end

function InputUtils.GetDevice(): string
	track()

	return device
end

function InputUtils.IsGamepadKey(Input: InputObject): boolean
	return GAMEPADS[Input.UserInputType] == true
end

function InputUtils.SetTouch(Input: InputObject)
	track()

	if Input.UserInputType == Enum.UserInputType.Touch then
		lastTouch = Input.Position
		setDevice('Touch')
	end
end

-- point the touch ray at a screen spot (used to start a drag where the finger first landed)
function InputUtils.SetTouchAt(Position: Vector3)
	track()
	lastTouch = Position
end

function InputUtils.IsTouch(): boolean
	track()

	return device == 'Touch'
end

function InputUtils.HasOtherTouch(Input: InputObject): boolean
	track()

	for touch in touches do
		if touch ~= Input then
			return true
		end
	end

	return false
end

function InputUtils.IsControlTouch(Input: InputObject): boolean
	return isControl(Input)
end

function InputUtils.GetSmallStickWidth(ScreenWidth: number): number
	return math.max(ScreenWidth * SMALL_STICK.Width, SMALL_STICK.Least)
end

function InputUtils.SetSmallStick(On: boolean)
	smallStick = On

	local controls = getControls()

	for _, name in STICKS do
		local frame = controls and controls:FindFirstChild(name)

		if frame and frame:IsA('GuiObject') then
			local spot = stickSpots[frame]

			if not spot then
				spot = {Size = frame.Size, Position = frame.Position}
				stickSpots[frame] = spot
			end

			if smallStick and name == 'DynamicThumbstickFrame' then
				local parent = frame.Parent :: GuiObject
				local width = math.max(SMALL_STICK.Width, SMALL_STICK.Least / math.max(parent.AbsoluteSize.X, 1))
				local size = UDim2.fromScale(width, SMALL_STICK.Height)
				local position = UDim2.fromScale(0, 1 - SMALL_STICK.Height)

				if frame.Size ~= size then
					frame.Size = size
				end

				if frame.Position ~= position then
					frame.Position = position
				end
			elseif frame.Size ~= spot.Size or frame.Position ~= spot.Position then
				frame.Size = spot.Size
				frame.Position = spot.Position
			end
		end
	end
end

function InputUtils.SetPointer(Position: Vector2?)
	pointer = Position
end

function InputUtils.GetRay(): Ray
	track()

	local camera = WKS.CurrentCamera

	if device == 'Touch' and lastTouch then
		return camera:ScreenPointToRay(lastTouch.X, lastTouch.Y)
	end

	if device == 'Gamepad' then
		local spot = pointer or camera.ViewportSize / 2

		return camera:ViewportPointToRay(spot.X, spot.Y)
	end

	local mouse = UIS:GetMouseLocation()

	return camera:ViewportPointToRay(mouse.X, mouse.Y)
end

return InputUtils

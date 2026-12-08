--!strict
local PlaceColour = {}

--// Services
local PLS = game:GetService('Players')
local RPS = game:GetService('ReplicatedStorage')
local UIS = game:GetService('UserInputService')

--// Modules
local FRN_CSignals = require(RPS.Modules.Services.FurnitureService.FurnitureClientSignals)
local FRN_Client = require(RPS.Modules.Services.FurnitureService.FurnitureServiceClient)
local BLD_CONFIGS = require(RPS.Modules.Configs.BuildConfigs)
local INT_UTILS = require(RPS.Modules.Utils.InterfaceUtils)

local plrGui = (PLS.LocalPlayer :: Player).PlayerGui

local TOUCH_WIDTH = 260

local hue, saturation, value = 0, 1, 1

local function drag(Area: GuiButton, Callback: (number, number) -> ())
	local held = false

	local function use(Position: Vector3)
		Callback(
			math.clamp((Position.X - Area.AbsolutePosition.X) / math.max(Area.AbsoluteSize.X, 1), 0, 1),
			math.clamp((Position.Y - Area.AbsolutePosition.Y) / math.max(Area.AbsoluteSize.Y, 1), 0, 1)
		)
	end

	Area.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			held = true
			use(Input.Position)
		end
	end)

	UIS.InputChanged:Connect(function(Input)
		if held and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			use(Input.Position)
		end
	end)

	UIS.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			held = false
		end
	end)
end

function PlaceColour:Init()
	local panel = plrGui:WaitForChild('HUD'):WaitForChild('PlaceColour') :: Frame
	local inner = panel:WaitForChild('Inner')
	local main = inner:WaitForChild('Main') :: Frame
	local title = inner:WaitForChild('Title') :: TextLabel
	local palette = main:WaitForChild('Palette')
	local swatch = palette:WaitForChild('Swatch') :: TextButton
	local actions = main:WaitForChild('Actions')
	local custom = actions:WaitForChild('Custom') :: TextButton
	local reset = actions:WaitForChild('Reset') :: TextButton
	local picker = inner:WaitForChild('Picker') :: Frame
	local square = picker:WaitForChild('Square') :: TextButton
	local dot = square:WaitForChild('Dot') :: Frame
	local strip = picker:WaitForChild('Hue') :: TextButton
	local marker = strip:WaitForChild('Marker') :: Frame
	local preview = picker:WaitForChild('Preview') :: Frame
	local apply = picker:WaitForChild('Apply') :: TextButton
	local back = picker:WaitForChild('Back') :: TextButton

	local function pick(Color: Color3?)
		FRN_Client:SetTint(Color)
		title.Text = if Color then 'NICE COLOUR!' else 'PICK A COLOUR!'
		INT_UTILS.Sound('Click')
	end

	local function show()
		square.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		dot.Position = UDim2.fromScale(saturation, 1 - value)
		marker.Position = UDim2.fromScale(0.5, hue)
		preview.BackgroundColor3 = Color3.fromHSV(hue, saturation, value)
	end

	swatch.Visible = false

	for index, color in BLD_CONFIGS.Palette do
		local new = swatch:Clone()

		new.Name = 'Swatch'..index
		new.BackgroundColor3 = color
		new.LayoutOrder = index
		new.Visible = true
		new.Parent = palette

		INT_UTILS.Bounce(new)

		new.Activated:Connect(function()
			pick(color)
		end)
	end

	for _, button in {custom, reset, apply, back} do
		INT_UTILS.Bounce(button)
	end

	custom.Activated:Connect(function()
		main.Visible = false
		picker.Visible = true
	end)

	back.Activated:Connect(function()
		picker.Visible = false
		main.Visible = true
	end)

	reset.Activated:Connect(function()
		pick(nil)
	end)

	apply.Activated:Connect(function()
		pick(Color3.fromHSV(hue, saturation, value))
		picker.Visible = false
		main.Visible = true
	end)

	drag(square, function(X, Y)
		saturation, value = X, 1 - Y
		show()
	end)

	drag(strip, function(_, Y)
		hue = math.min(Y, 0.999)
		show()
	end)

	show()

	local hud = panel.Parent :: ScreenGui
	local tools = plrGui:WaitForChild('HouseTools'):WaitForChild('Panel') :: GuiObject
	local fit = panel:FindFirstChildOfClass('UIScale') or Instance.new('UIScale')

	fit.Parent = panel

	local close = (hud:WaitForChild('Catalogue') :: Frame):WaitForChild('Close'):Clone() :: TextButton

	close.Name = 'Close'
	close.AnchorPoint = Vector2.new(0.5, 0.5)
	close.Position = UDim2.fromScale(0.93, 0.1)
	close.Size = UDim2.fromScale(0.13, 0.195)
	close.Parent = panel

	INT_UTILS.Bounce(close)

	close.Activated:Connect(function()
		panel.Visible = false
	end)

	local function place()
		if not panel.Visible then
			return
		end

		local bottom = hud.AbsoluteSize.Y * 0.985

		if tools.Visible then
			bottom = tools.AbsolutePosition.Y - hud.AbsolutePosition.Y - 8
		end

		local base = panel.AbsoluteSize / math.max(fit.Scale, 0.01)
		local wanted = math.max(1, TOUCH_WIDTH / math.max(base.X, 1))
		local tallest = (bottom - 70) / math.max(base.Y, 1)
		local widest = hud.AbsoluteSize.X * 0.6 / math.max(base.X, 1)
		local goal = math.clamp(math.min(wanted, tallest, widest), 0.5, 2)

		panel:SetAttribute('Fit', goal)
		fit.Scale = goal
		panel.Position = UDim2.new(0.5, 0, 0, bottom)
	end

	for _, name in {'AbsolutePosition', 'AbsoluteSize', 'Visible'} do
		tools:GetPropertyChangedSignal(name):Connect(place)
	end

	hud:GetPropertyChangedSignal('AbsoluteSize'):Connect(place)

	FRN_CSignals.PlacingChanged:Connect(function(Id)
		panel.Visible = Id ~= nil
		picker.Visible = false
		main.Visible = true

		if Id then
			place()
			INT_UTILS.Pop(panel)
		end
	end)
end

return PlaceColour

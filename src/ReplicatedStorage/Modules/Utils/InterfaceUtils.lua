--!strict
local InterfaceUtils = {}

--// Services
local TWS = game:GetService('TweenService')
local RNS = game:GetService('RunService')
local RPS = game:GetService('ReplicatedStorage')
local PLS = game:GetService('Players')
local UIS = game:GetService('UserInputService')
local GUS = game:GetService('GuiService')

--// Modules
local ICN_CONFIGS = require(RPS.Modules.Configs.IconConfigs)
local THEME = require(RPS.Modules.Configs.ThemeConfigs)
local INP_UTILS = require(RPS.Modules.Utils.InputUtils)

local DECOR = {Lip = true, Pattern = true, Gloss = true, Rim = true}

local soundPlayer: ((string) -> ())? = nil

local column: Frame? = nil

local BOUNCE = TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
local SQUISH = TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

local function getScale(Object: GuiObject): UIScale
	local scale = Object:FindFirstChildOfClass('UIScale')

	if not scale then
		scale = Instance.new('UIScale')
		scale.Parent = Object
	end

	return scale :: UIScale
end

function InterfaceUtils.Bounce(Button: GuiButton)
	local scale = getScale(Button)
	local rotation = Button.Rotation

	Button.MouseEnter:Connect(function()
		TWS:Create(scale, BOUNCE, {Scale = 1.1}):Play()
		TWS:Create(Button, BOUNCE, {Rotation = rotation + math.random(-4, 4)}):Play()
	end)

	Button.MouseLeave:Connect(function()
		TWS:Create(scale, BOUNCE, {Scale = 1}):Play()
		TWS:Create(Button, BOUNCE, {Rotation = rotation}):Play()
	end)

	Button.SelectionGained:Connect(function()
		TWS:Create(scale, BOUNCE, {Scale = 1.1}):Play()
	end)

	Button.SelectionLost:Connect(function()
		TWS:Create(scale, BOUNCE, {Scale = 1}):Play()
	end)

	Button.MouseButton1Down:Connect(function()
		TWS:Create(scale, SQUISH, {Scale = 0.9}):Play()
		InterfaceUtils.Sound('Click')
	end)

	Button.MouseButton1Up:Connect(function()
		TWS:Create(scale, BOUNCE, {Scale = 1.1}):Play()
	end)
end

function InterfaceUtils.Pop(Object: GuiObject)
	local scale = getScale(Object)

	local goal = Object:GetAttribute('Fit') or 1

	scale.Scale = goal * 0.5
	TWS:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Scale = goal}):Play()
end

function InterfaceUtils.Wobble(Object: GuiObject, Amount: number, Speed: number)
	local start = os.clock() + math.random() * 10

	RNS.RenderStepped:Connect(function()
		Object.Rotation = math.sin((os.clock() - start) * Speed) * Amount
	end)
end

function InterfaceUtils.SetPicked(Button: GuiObject, Picked: boolean)
	local stroke = Button:FindFirstChildOfClass('UIStroke')

	if stroke then
		local size = InterfaceUtils.GetRefSize(Button)
		local thickness = if Picked then 5 else 3

		stroke.Color = Picked and Color3.fromRGB(255, 215, 0) or THEME.Ink
		stroke.Thickness = if stroke.StrokeSizingMode == Enum.StrokeSizingMode.ScaledSize then thickness / math.min(size.X, size.Y) else thickness
	end
end

local function decor(Object: GuiObject, ClassName: string, Name: string): any
	local found = Object:FindFirstChild(Name)

	if found and found.ClassName ~= ClassName then
		found:Destroy()
		found = nil
	end

	if not found then
		found = Instance.new(ClassName)
		found.Name = Name
		found.Parent = Object
	end

	return found
end

local function single(Object: GuiObject, ClassName: string): any
	local found = Object:FindFirstChildOfClass(ClassName)

	if not found then
		found = Instance.new(ClassName)
		found.Parent = Object
	end

	return found
end

function InterfaceUtils.GetRefSize(Object: GuiObject): Vector2
	local stored = Object:GetAttribute('RefSize')

	if typeof(stored) == 'Vector2' then
		return stored
	end

	return if Object.AbsoluteSize.X > 0 then Object.AbsoluteSize else Vector2.new(120, 60)
end

local function corner(Holder: GuiObject, Radius: number, Short: number)
	single(Holder, 'UICorner').CornerRadius = UDim.new(Radius / math.max(Short, 1), 0)
end

local function line(Holder: GuiObject, Thickness: number, Short: number): UIStroke
	local stroke = single(Holder, 'UIStroke')
	stroke.StrokeSizingMode = Enum.StrokeSizingMode.ScaledSize
	stroke.Thickness = Thickness / math.max(Short, 1)

	return stroke
end

function InterfaceUtils.Skin(Object: GuiObject, Color: Color3, Radius: number, Lip: number?)
	local size = InterfaceUtils.GetRefSize(Object)
	local short = math.min(size.X, size.Y)
	local lipSize = Lip or math.clamp(math.floor(size.Y * 0.2), 6, 20)
	local inner = math.max(Radius - 4, 4)
	local patternSize = Vector2.new(size.X - Radius, size.Y - math.min(Radius, size.Y // 2))
	local glossSize = Vector2.new(size.X - 14, size.Y * 0.34)
	local rimSize = size - Vector2.new(6, 6)

	Object.BackgroundColor3 = Color
	Object.BackgroundTransparency = 0
	Object.BorderSizePixel = 0

	corner(Object, Radius, short)

	local stroke = line(Object, if size.Y < 48 then 3 else 4, short)
	stroke.Color = THEME.Ink
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.LineJoinMode = Enum.LineJoinMode.Round

	local gradient = single(Object, 'UIGradient')
	gradient.Color = THEME.Shade
	gradient.Transparency = NumberSequence.new(0)
	gradient.Rotation = 90

	local lip = decor(Object, 'Frame', 'Lip')
	lip.AnchorPoint = Vector2.new(0, 1)
	lip.Position = UDim2.fromScale(0, 1)
	lip.Size = UDim2.fromScale(1, lipSize / size.Y)
	lip.BackgroundColor3 = Color:Lerp(THEME.Ink, 0.4)
	lip.BorderSizePixel = 0
	lip.ZIndex = Object.ZIndex
	corner(lip, Radius, math.min(size.X, lipSize))

	local pattern = decor(Object, 'ImageLabel', 'Pattern')
	pattern.AnchorPoint = Vector2.new(0.5, 0.5)
	pattern.Position = UDim2.fromScale(0.5, 0.5)
	pattern.Size = UDim2.fromScale(patternSize.X / size.X, patternSize.Y / size.Y)
	pattern.BackgroundTransparency = 1
	pattern.Image = ICN_CONFIGS.Stripes
	pattern.ScaleType = Enum.ScaleType.Tile
	pattern.TileSize = UDim2.fromScale(34 / math.max(patternSize.X, 1), 34 / math.max(patternSize.Y, 1))
	pattern.ImageTransparency = 0.91
	pattern.ZIndex = Object.ZIndex

	local gloss = decor(Object, 'Frame', 'Gloss')
	gloss.Position = UDim2.fromScale(7 / size.X, 5 / size.Y)
	gloss.Size = UDim2.fromScale(glossSize.X / size.X, 0.34)
	gloss.BackgroundColor3 = Color3.new(1, 1, 1)
	gloss.BackgroundTransparency = 0.72
	gloss.BorderSizePixel = 0
	gloss.ZIndex = Object.ZIndex
	corner(gloss, inner, math.min(glossSize.X, glossSize.Y))
	single(gloss, 'UIGradient').Transparency = NumberSequence.new(0, 1)
	gloss:FindFirstChildOfClass('UIGradient').Rotation = 90

	local rim = decor(Object, 'Frame', 'Rim')
	rim.AnchorPoint = Vector2.new(0.5, 0.5)
	rim.Position = UDim2.fromScale(0.5, 0.5)
	rim.Size = UDim2.fromScale(rimSize.X / size.X, rimSize.Y / size.Y)
	rim.BackgroundTransparency = 1
	rim.ZIndex = Object.ZIndex
	corner(rim, math.max(Radius - 3, 3), math.min(rimSize.X, rimSize.Y))

	local rimStroke = line(rim, 2, math.min(rimSize.X, rimSize.Y))
	rimStroke.Color = Color3.new(1, 1, 1)
	rimStroke.Transparency = 0.6

	for _, child in Object:GetChildren() do
		if child:IsA('GuiObject') and not DECOR[child.Name] and child.ZIndex <= Object.ZIndex then
			child.ZIndex = Object.ZIndex + 1
		end
	end
end

function InterfaceUtils.Icon(Parent: Instance, Name: string, Size: UDim2, Position: UDim2, Rotation: number?): ImageLabel
	local art = Instance.new('ImageLabel')
	art.Name = 'Art'
	art.BackgroundTransparency = 1
	art.Image = ICN_CONFIGS[Name] or ''
	art.ScaleType = Enum.ScaleType.Fit
	art.Size = Size
	art.Position = Position
	art.Rotation = Rotation or 0
	art.ZIndex = if Parent:IsA('GuiObject') then Parent.ZIndex + 2 else 3
	art.Parent = Parent

	return art
end

function InterfaceUtils.Label(Parent: Instance, Text: string, Size: UDim2, Position: UDim2, Max: number, Color: Color3?, Big: boolean?): TextLabel
	local label = Instance.new('TextLabel')
	label.BackgroundTransparency = 1
	label.Text = Text
	label.Size = Size
	label.Position = Position
	label.Font = if Big then Enum.Font.LuckiestGuy else Enum.Font.FredokaOne
	label.TextScaled = true
	label.TextWrapped = true
	label.TextColor3 = Color or Color3.new(1, 1, 1)
	label.ZIndex = if Parent:IsA('GuiObject') then Parent.ZIndex + 2 else 3

	local limit = Instance.new('UITextSizeConstraint')
	limit.MaxTextSize = Max
	limit.Parent = label

	if not Color then
		local stroke = Instance.new('UIStroke')
		stroke.Thickness = if Big then 2.5 else 2
		stroke.Color = THEME.Ink
		stroke.Parent = label
	end

	label.Parent = Parent

	return label
end

function InterfaceUtils.SelectFirst(Root: GuiObject)
	if INP_UTILS.GetDevice() ~= 'Gamepad' then
		return
	end

	local best: GuiObject? = nil
	local bestScore = math.huge

	for _, object in Root:GetDescendants() do
		if object:IsA('GuiButton') and object.Selectable and object.Visible and object.Name ~= 'Close' then
			local spot = object.AbsolutePosition
			local score = spot.Y * 10000 + spot.X

			if score < bestScore then
				best = object
				bestScore = score
			end
		end
	end

	GUS.SelectedObject = best or Root:FindFirstChild('Close', true) :: GuiObject?
end

function InterfaceUtils.ClearSelection(Root: GuiObject)
	local selected = GUS.SelectedObject

	if selected and selected:IsDescendantOf(Root) then
		GUS.SelectedObject = nil
	end
end

function InterfaceUtils.GetColumn(): Frame
	if column then
		return column
	end

	local hud = (PLS.LocalPlayer :: Player):WaitForChild('PlayerGui'):WaitForChild('HUD')
	local side = hud:WaitForChild('SideBar') :: Frame
	local hidden = {'Controls', 'BoardExit', 'Catalogue', 'Jobs'}

	local function refresh()
		local blocked = false

		for _, name in hidden do
			local object = hud:FindFirstChild(name)

			if object and object:IsA('GuiObject') and object.Visible then
				blocked = true
			end
		end

		side.Visible = not blocked
	end

	for _, name in hidden do
		local object = hud:WaitForChild(name, 5)

		if object then
			object:GetPropertyChangedSignal('Visible'):Connect(refresh)
		end
	end

	refresh()

	column = side

	return side
end

function InterfaceUtils.GetSideButton(Name: string): TextButton
	local button = InterfaceUtils.GetColumn():WaitForChild(Name) :: TextButton

	InterfaceUtils.Bounce(button)

	return button
end

function InterfaceUtils.HookSlider(Row: Frame, Value: number, Changed: (number) -> ())
	local track = Row:WaitForChild('Track') :: TextButton
	local fill = track:WaitForChild('Fill') :: Frame
	local knob = track:WaitForChild('Knob') :: Frame
	local amount = Row:WaitForChild('Amount') :: TextLabel
	local dragging = false
	local current = Value

	local function show(NewValue: number)
		current = NewValue
		fill.Size = UDim2.fromScale(NewValue, 1)
		knob.Position = UDim2.fromScale(NewValue, 0.5)
		amount.Text = math.round(NewValue * 100)..'%'
	end

	local function set(NewValue: number)
		local value = math.round(math.clamp(NewValue, 0, 1) * 20) / 20
		show(value)
		Changed(value)
	end

	local function pick(X: number)
		set((X - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1))
	end

	for name, sign in {Less = -1, More = 1} do
		local step = Row:WaitForChild(name) :: TextButton

		InterfaceUtils.Bounce(step)

		step.Activated:Connect(function()
			set(current + sign * 0.05)
		end)
	end

	track.InputBegan:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			pick(Input.Position.X)
		end
	end)

	UIS.InputChanged:Connect(function(Input)
		if dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
			pick(Input.Position.X)
		end
	end)

	UIS.InputEnded:Connect(function(Input)
		if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	show(Value)
end

function InterfaceUtils.HookToggle(Row: Frame, Value: boolean, Changed: (boolean) -> ())
	local switch = Row:WaitForChild('Switch') :: TextButton
	local label = switch:WaitForChild('Label') :: TextLabel
	local state = Value

	local function show()
		InterfaceUtils.Skin(switch, if state then THEME.Colors.Leaf else THEME.Colors.Cherry, 14, 9)
		label.Text = if state then 'ON' else 'OFF'
	end

	InterfaceUtils.Bounce(switch)

	switch.Activated:Connect(function()
		state = not state
		show()
		Changed(state)
	end)

	show()
end

function InterfaceUtils.HookWindow(Window: Frame): Frame
	local close = Window:WaitForChild('Close') :: TextButton

	InterfaceUtils.Bounce(close)

	close.Activated:Connect(function()
		Window.Visible = false
	end)

	Window:GetPropertyChangedSignal('Visible'):Connect(function()
		if not Window.Visible then
			InterfaceUtils.ClearSelection(Window)
		end
	end)

	UIS.InputBegan:Connect(function(Input)
		if Input.KeyCode == Enum.KeyCode.ButtonB and Window.Visible then
			Window.Visible = false
		end
	end)

	return Window:WaitForChild('Body') :: Frame
end

function InterfaceUtils.Open(Window: GuiObject)
	local parent = Window.Parent

	if parent and parent.Parent then
		for _, gui in parent.Parent:GetChildren() do
			local other = gui:FindFirstChild('Window')

			if other and other ~= Window and other:IsA('GuiObject') then
				other.Visible = false
			end
		end
	end

	Window.Visible = true
	InterfaceUtils.Pop(Window)
	InterfaceUtils.Sound('Open')

	task.defer(InterfaceUtils.SelectFirst, Window)
end

function InterfaceUtils.SetSounds(Player: (string) -> ())
	soundPlayer = Player
end

function InterfaceUtils.Sound(Name: string)
	if soundPlayer then
		soundPlayer(Name)
	end
end

function InterfaceUtils.FormatNumber(Number: number): string
	local text = tostring(math.floor(Number))
	local formatted = string.reverse((string.gsub(string.reverse(text), '(%d%d%d)', '%1,')))

	if string.sub(formatted, 1, 1) == ',' then
		formatted = string.sub(formatted, 2)
	end

	return formatted
end

return InterfaceUtils

--!strict
local Canvas = {}

local PLS = game:GetService('Players')

local plrGui = (PLS.LocalPlayer :: Player).PlayerGui

local fitted: {[ScrollingFrame]: boolean} = {}

local function getScale(Object: Instance): number
	local scale = 1
	local current: Instance? = Object

	while current and current ~= plrGui do
		local modifier = current:FindFirstChildOfClass('UIScale')

		if modifier then
			scale *= modifier.Scale
		end

		current = current.Parent
	end

	return math.max(scale, 0.01)
end

local function padding(Pad: UIPadding?, Length: number, Horizontal: boolean): number
	if not Pad then
		return 0
	end

	local first = if Horizontal then Pad.PaddingLeft else Pad.PaddingTop
	local second = if Horizontal then Pad.PaddingRight else Pad.PaddingBottom

	return (first.Scale + second.Scale) * Length + first.Offset + second.Offset
end

local function pinned(Holder: Instance, Key: string, Value: UDim, Length: number): UDim?
	if Value.Scale ~= 0 then
		Holder:SetAttribute(Key..'Scale', Value.Scale)
		Holder:SetAttribute(Key..'Offset', Value.Offset)
	end

	local scale = Holder:GetAttribute(Key..'Scale')

	if typeof(scale) ~= 'number' then
		return nil
	end

	local offset = Holder:GetAttribute(Key..'Offset')

	return UDim.new(0, math.floor(scale * Length + (if typeof(offset) == 'number' then offset else 0) + 0.5))
end

local function pinSize(Object: GuiObject, Horizontal: boolean, Length: number)
	local size = Object.Size
	local value = pinned(Object, 'Axis', if Horizontal then size.X else size.Y, Length)

	if not value then
		return
	end

	local new = if Horizontal then UDim2.new(value, size.Y) else UDim2.new(size.X, value)

	if new ~= size then
		Object.Size = new
	end
end

local function pinLayout(Layout: UIGridStyleLayout, Horizontal: boolean, Length: number)
	if Layout:IsA('UIGridLayout') then
		local cell = Layout.CellSize
		local gap = Layout.CellPadding
		local cellAxis = pinned(Layout, 'Cell', if Horizontal then cell.X else cell.Y, Length)
		local gapAxis = pinned(Layout, 'Gap', if Horizontal then gap.X else gap.Y, Length)

		if cellAxis then
			local new = if Horizontal then UDim2.new(cellAxis, cell.Y) else UDim2.new(cell.X, cellAxis)

			if new ~= cell then
				Layout.CellSize = new
			end
		end

		if gapAxis then
			local new = if Horizontal then UDim2.new(gapAxis, gap.Y) else UDim2.new(gap.X, gapAxis)

			if new ~= gap then
				Layout.CellPadding = new
			end
		end
	elseif Layout:IsA('UIListLayout') then
		local along = (Layout.FillDirection == Enum.FillDirection.Horizontal) == Horizontal
		local gap = if along then pinned(Layout, 'Gap', Layout.Padding, Length) else nil

		if gap and gap ~= Layout.Padding then
			Layout.Padding = gap
		end
	end
end

-- UIPadding scale inside a ScrollingFrame is measured against the whole canvas, not the visible window,
-- so a long list got more and more padding and its last row was pushed out of reach. Turn it into pixels.
local function pinPadding(Pad: UIPadding, Horizontal: boolean, Length: number)
	local first = if Horizontal then 'PaddingLeft' else 'PaddingTop'
	local second = if Horizontal then 'PaddingRight' else 'PaddingBottom'

	for _, side in {first, second} do
		local value = pinned(Pad, side, (Pad :: any)[side], Length)

		if value and (Pad :: any)[side] ~= value then
			(Pad :: any)[side] = value
		end
	end
end

local function fit(Scroll: ScrollingFrame)
	local auto = Scroll.AutomaticCanvasSize

	if fitted[Scroll] or auto == Enum.AutomaticSize.None then
		return
	end

	local layout = Scroll:FindFirstChildWhichIsA('UIGridStyleLayout')

	if not layout then
		return
	end

	fitted[Scroll] = true
	Scroll.AutomaticCanvasSize = Enum.AutomaticSize.None

	local pad = Scroll:FindFirstChildOfClass('UIPadding')
	local wide = auto == Enum.AutomaticSize.X or auto == Enum.AutomaticSize.XY
	local tall = auto == Enum.AutomaticSize.Y or auto == Enum.AutomaticSize.XY

	local function pin()
		local window = Scroll.AbsoluteWindowSize / getScale(Scroll)

		for _, horizontal in {true, false} do
			if (horizontal and wide) or (not horizontal and tall) then
				local length = if horizontal then window.X else window.Y

				pinLayout(layout, horizontal, length)

				if pad then
					pinPadding(pad, horizontal, length)
				end

				if layout:IsA('UIListLayout') then
					for _, child in Scroll:GetChildren() do
						if child:IsA('GuiObject') then
							pinSize(child, horizontal, length)
						end
					end
				end
			end
		end
	end

	local function update()
		pin()

		local scale = getScale(Scroll)
		local content = layout.AbsoluteContentSize / scale
		local size = Scroll.AbsoluteSize / scale
		local width = if wide then math.ceil(content.X + padding(pad, size.X, true)) + 2 else 0
		local height = if tall then math.ceil(content.Y + padding(pad, size.Y, false)) + 2 else 0

		Scroll.CanvasSize = UDim2.fromOffset(width, height)
	end

	layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(update)
	Scroll:GetPropertyChangedSignal('AbsoluteSize'):Connect(update)
	Scroll.ChildAdded:Connect(function()
		task.defer(update)
	end)
	Scroll.Destroying:Connect(function()
		fitted[Scroll] = nil
	end)

	update()
end

function Canvas:Init()
	for _, object in plrGui:GetDescendants() do
		if object:IsA('ScrollingFrame') then
			task.defer(fit, object)
		end
	end

	plrGui.DescendantAdded:Connect(function(Object)
		if Object:IsA('ScrollingFrame') then
			task.defer(fit, Object)
		end
	end)
end

return Canvas

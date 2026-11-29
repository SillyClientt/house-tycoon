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

	local function update()
		local scale = getScale(Scroll)
		local content = layout.AbsoluteContentSize / scale
		local size = Scroll.AbsoluteSize / scale
		local width = if wide then math.ceil(content.X + padding(pad, size.X, true)) + 2 else 0
		local height = if tall then math.ceil(content.Y + padding(pad, size.Y, false)) + 2 else 0

		Scroll.CanvasSize = UDim2.fromOffset(width, height)
	end

	layout:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(update)
	Scroll:GetPropertyChangedSignal('AbsoluteSize'):Connect(update)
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
